package com.tlahtolli.api.service;

import java.sql.Date;
import java.sql.Timestamp;
import java.time.Instant;
import java.time.LocalDate;
import java.time.Month;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.tlahtolli.api.util.AppTime;

/**
 * Marcos del perfil (se ven alrededor del avatar en el perfil, la tabla de la semana y Novedades).
 *   logro    → jade (primera lección), greca (racha de 7), fuego (racha de 30), chimalli (logro «Racha salvada»)
 *   tianquiz → cacao (se compra con tomīn)
 *   evento   → cempasúchil (lecciones en diciembre; solo ese mes)
 *   support  → corazón (apoyó en Ko-fi; para siempre)
 *   plus     → tonatiuh (mientras la membresía esté activa)
 * Los de logros y planes se calculan al vuelo; los comprados y de evento se guardan en ta_user_frames.
 * Todo es visual: no da ventajas en las lecciones.
 */
@Service
public class FrameService {

    private static final Logger LOGGER = LoggerFactory.getLogger(FrameService.class);

    public static final List<String> ORDER =
            List.of("none", "jade", "greca", "fuego", "chimalli", "cacao", "cempasuchil", "corazon", "tonatiuh");
    private static final Map<String, String> KIND = Map.of(
            "none", "base", "jade", "logro", "greca", "logro", "fuego", "logro", "chimalli", "logro",
            "cacao", "tianquiz", "cempasuchil", "evento", "corazon", "support", "tonatiuh", "plus");
    static final String STREAK_ACHIEVEMENT = "Racha salvada";
    private static final int MAX_LOOKUP = 60;

    private final JdbcTemplate jdbc;
    private final TominService tomin;
    private final PlanService plans;

    public FrameService(JdbcTemplate jdbc, TominService tomin, PlanService plans) {
        this.jdbc = jdbc;
        this.tomin = tomin;
        this.plans = plans;
    }

    /** Datos del usuario con los que se decide qué marcos tiene. */
    record Facts(boolean lessonDone, int bestStreak, boolean savedStreak, Set<String> stored, int decemberLessons,
                 boolean december, boolean supporter, boolean plus) {}

    /** { selected, tomin, frames: [{ id, kind, owned, progress, goal, price, available }] } */
    @Transactional
    public Map<String, Object> catalog(Integer userId) {
        Facts f = facts(userId);
        int eventGoal = tomin.value("evento.cempasuchil_lecciones");
        if (f.december() && f.decemberLessons() >= eventGoal && !f.stored().contains("cempasuchil")) {
            jdbc.update("insert into ta_user_frames (user_id, frame) values (?, 'cempasuchil') on conflict do nothing", userId);
            LOGGER.info("[marcos] userId={} ganó el marco cempasúchil", userId);
            f = facts(userId);
        }
        List<Map<String, Object>> frames = new ArrayList<>();
        for (String id : ORDER) frames.add(describe(id, f, eventGoal));
        Map<String, Object> m = new HashMap<>();
        m.put("selected", effective(selected(userId), f.plus()));
        m.put("tomin", tomin.wallet(userId).tomin());
        m.put("frames", frames);
        return m;
    }

    private Map<String, Object> describe(String id, Facts f, int eventGoal) {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("id", id);
        m.put("kind", KIND.get(id));
        m.put("owned", owns(id, f));
        switch (id) {
            case "greca" -> { m.put("progress", Math.min(f.bestStreak(), 7)); m.put("goal", 7); }
            case "fuego" -> { m.put("progress", Math.min(f.bestStreak(), 30)); m.put("goal", 30); }
            case "cacao" -> m.put("price", tomin.value("tianquiz.marco_cacao"));
            case "cempasuchil" -> {
                m.put("progress", Math.min(f.decemberLessons(), eventGoal));
                m.put("goal", eventGoal);
                m.put("available", f.december());
            }
            default -> { }
        }
        return m;
    }

    static boolean owns(String id, Facts f) {
        return switch (id) {
            case "none" -> true;
            case "jade" -> f.lessonDone();
            case "greca" -> f.bestStreak() >= 7;
            case "fuego" -> f.bestStreak() >= 30;
            case "chimalli" -> f.savedStreak();
            case "cacao", "cempasuchil" -> f.stored().contains(id);
            case "corazon" -> f.supporter();
            case "tonatiuh" -> f.plus();
            default -> false;
        };
    }

    /** Marco que se ve: el elegido, salvo Tonatiuh cuando ya no tiene Plus. null = sin marco. */
    static String effective(String selected, boolean plus) {
        if (selected == null || selected.isBlank() || "none".equals(selected)) return null;
        if ("tonatiuh".equals(selected) && !plus) return null;
        return ORDER.contains(selected) ? selected : null;
    }

    /** Elegir marco (debe tenerlo). "none" quita el marco. */
    @Transactional
    public Map<String, Object> select(Integer userId, String frame) {
        String id = frame == null ? "none" : frame.trim().toLowerCase(Locale.ROOT);
        if (!ORDER.contains(id)) throw new IllegalArgumentException("Ese marco no existe");
        if (!owns(id, facts(userId))) throw new IllegalArgumentException("Todavía no tienes ese marco");
        jdbc.update("update ta_users set frame = ? where id = ?", "none".equals(id) ? null : id, userId);
        LOGGER.info("[marcos] userId={} eligió el marco {}", userId, id);
        return catalog(userId);
    }

    /** Comprar un marco del Tianquiz (por ahora solo cacao). */
    @Transactional
    public Map<String, Object> buy(Integer userId, String frame) {
        if (!"cacao".equals(frame)) throw new IllegalArgumentException("Ese marco no se vende en el Tianquiz");
        if (facts(userId).stored().contains(frame)) throw new IllegalArgumentException("Ya tienes ese marco");
        tomin.spend(userId, tomin.value("tianquiz.marco_cacao"), "marco_" + frame);
        jdbc.update("insert into ta_user_frames (user_id, frame) values (?, ?) on conflict do nothing", userId, frame);
        LOGGER.info("[marcos] userId={} compró el marco {}", userId, frame);
        return catalog(userId);
    }

    /**
     * Marco e insignia de varias personas a la vez (avatares de listas): { username: { frame, plan } }.
     * Solo cuentas activas; hasta 60 nombres por llamada.
     */
    public Map<String, Map<String, Object>> lookup(List<String> usernames) {
        List<String> names = usernames == null ? List.of() : usernames.stream()
                .filter(n -> n != null && !n.isBlank()).map(n -> n.trim().toLowerCase(Locale.ROOT))
                .distinct().limit(MAX_LOOKUP).toList();
        if (names.isEmpty()) return Collections.emptyMap();
        String marks = String.join(",", Collections.nCopies(names.size(), "?"));
        Map<String, Map<String, Object>> out = new HashMap<>();
        Instant now = Instant.now();
        jdbc.query("""
                select u.username, u.frame, s.support_until, s.plus_until, s.user_id is not null as supporter
                  from ta_users u left join ta_supporters s on s.user_id = u.id
                 where lower(u.username) in (%s) and u.suspended_at is null
                """.formatted(marks), rs -> {
            PlanService.Plan p = rs.getBoolean("supporter")
                    ? PlanService.resolve(instant(rs.getTimestamp("support_until")), instant(rs.getTimestamp("plus_until")), now)
                    : PlanService.Plan.NONE;
            Map<String, Object> m = new HashMap<>();
            m.put("frame", effective(rs.getString("frame"), p.plus()));
            m.put("plan", p.id());
            out.put(rs.getString("username").toLowerCase(Locale.ROOT), m);
        }, names.toArray());
        return out;
    }

    private String selected(Integer userId) {
        return jdbc.query("select frame from ta_users where id = ?", (rs, i) -> rs.getString(1), userId)
                .stream().findFirst().orElse(null);
    }

    Facts facts(Integer userId) {
        LocalDate today = AppTime.today();
        boolean december = today.getMonth() == Month.DECEMBER;
        LocalDate decStart = LocalDate.of(today.getYear(), Month.DECEMBER, 1);
        Map<String, Object> r = jdbc.queryForMap("""
                select exists (select 1 from ta_lesson_history where user_id = ?) as lesson_done,
                       greatest(coalesce((select max(best_streak) from ta_user_stats where user_id = ?), 0),
                                coalesce((select streak from ta_users where id = ?), 0)) as best_streak,
                       exists (select 1 from ta_user_achievements ua join ct_achievements a on a.id = ua.achieve_id
                                where ua.user_id = ? and a.title = ?) as saved_streak,
                       (select count(1) from ta_lesson_history
                         where user_id = ? and completed_at >= ? and completed_at < ?) as december_lessons
                """, userId, userId, userId, userId, STREAK_ACHIEVEMENT, userId,
                Date.valueOf(decStart), Date.valueOf(decStart.plusMonths(1)));
        Set<String> stored = Set.copyOf(jdbc.queryForList("select frame from ta_user_frames where user_id = ?", String.class, userId));
        PlanService.Plan p = plans.of(userId);
        return new Facts(Boolean.TRUE.equals(r.get("lesson_done")), ((Number) r.get("best_streak")).intValue(),
                Boolean.TRUE.equals(r.get("saved_streak")), stored, ((Number) r.get("december_lessons")).intValue(),
                december, p.supporter(), p.plus());
    }

    private static Instant instant(Timestamp t) {
        return t == null ? null : t.toInstant();
    }
}
