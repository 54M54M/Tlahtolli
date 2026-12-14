package com.tlahtolli.api.service;

import java.sql.Date;
import java.sql.Timestamp;
import java.time.DayOfWeek;
import java.time.Instant;
import java.time.LocalDate;
import java.time.temporal.TemporalAdjusters;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.stream.Collectors;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import com.tlahtolli.api.entity.User;
import com.tlahtolli.api.push.SocialNotifier;
import com.tlahtolli.api.repository.UserRepository;
import com.tlahtolli.api.util.AppTime;

/**
 * Novedades: lo de los amigos (personas que se siguen entre sí).
 *
 *   Tabla de la semana  EXP de cada quien desde el lunes (ta_lesson_history), calculada al abrir; se reinicia sola.
 *   Rachas con amigos   ta_friend_streaks: por invitación. Crece cada día que estudian los dos (ta_study_days),
 *                       desde que se aceptó; se calcula al abrir, como la racha propia (un día cuidado por chimalli no cuenta).
 *   Novedades           ta_friend_events: subir de nivel, cumplir un reto de racha o desbloquear un logro. Se pueden
 *                       chocar una vez por persona (ta_high_fives). Lo de más de 7 días se borra al leer o escribir.
 *
 * Sin tareas programadas (Neon no debe despertar solo).
 */
@Service
public class FriendsService {

    private static final Logger LOGGER = LoggerFactory.getLogger(FriendsService.class);

    /** Días que se guardan las novedades. */
    static final int KEEP_DAYS = 7;
    /** Tope de amigos en la tabla y de renglones en la lista de novedades. */
    static final int MAX_FRIENDS = 100;
    static final int FEED_LIMIT = 60;

    public enum EventKind {
        LEVEL("level"), STREAK("streak"), ACHIEVEMENT("achievement");
        public final String code;
        EventKind(String code) { this.code = code; }
    }

    private final JdbcTemplate jdbc;
    private final UserRepository users;
    private final RateLimits limits;
    private final SocialNotifier notifier;
    private final ProfileService profiles;

    public FriendsService(JdbcTemplate jdbc, UserRepository users, RateLimits limits, SocialNotifier notifier,
                          ProfileService profiles) {
        this.jdbc = jdbc;
        this.users = users;
        this.limits = limits;
        this.notifier = notifier;
        this.profiles = profiles;
    }

    // ── Todo junto (vista Novedades) ─────────────────────────────────────────

    /** { requests, invites, streaks, week, feed } */
    public Map<String, Object> overview(Integer meId) {
        LocalDate today = AppTime.today();
        purge();
        List<Integer> friends = mutualIds(meId);
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("requests", profiles.requests(meId));
        List<Map<String, Object>> all = streaks(meId, today);
        m.put("invites", all.stream().filter(s -> "pending".equals(s.get("status")) && !Boolean.TRUE.equals(s.get("mine"))).toList());
        m.put("streaks", all.stream().filter(s -> !"pending".equals(s.get("status")) || Boolean.TRUE.equals(s.get("mine"))).toList());
        m.put("week", week(meId, friends, today));
        m.put("feed", feed(meId, friends));
        m.put("friends", friends.size());
        return m;
    }

    // ── Amigos ───────────────────────────────────────────────────────────────

    /** Personas que sigo y me siguen (aceptados los dos), sin suspendidos. */
    List<Integer> mutualIds(Integer meId) {
        return jdbc.queryForList("""
                select f.followed_id
                  from ta_follows f
                  join ta_follows g on g.follower_id = f.followed_id and g.followed_id = f.follower_id and g.status = 'accepted'
                  join ta_users u on u.id = f.followed_id and u.suspended_at is null
                 where f.follower_id = ? and f.status = 'accepted'
                 limit ?
                """, Integer.class, meId, MAX_FRIENDS);
    }

    boolean areFriends(Integer a, Integer b) {
        Integer n = jdbc.queryForObject("""
                select count(1) from ta_follows f
                  join ta_follows g on g.follower_id = f.followed_id and g.followed_id = f.follower_id and g.status = 'accepted'
                 where f.follower_id = ? and f.followed_id = ? and f.status = 'accepted'
                """, Integer.class, a, b);
        return n != null && n > 0;
    }

    // ── Tabla de la semana ───────────────────────────────────────────────────

    static LocalDate monday(LocalDate day) {
        return day.with(TemporalAdjusters.previousOrSame(DayOfWeek.MONDAY));
    }

    /** { start, endsAt (instante del próximo lunes 00:00), rows: [{ rank, username, xp, me }] } */
    Map<String, Object> week(Integer meId, List<Integer> friends, LocalDate today) {
        LocalDate start = monday(today);
        List<Integer> ids = new ArrayList<>(friends);
        ids.add(meId);
        String in = ids.stream().map(i -> "?").collect(Collectors.joining(","));
        List<Object> args = new ArrayList<>();
        args.add(Date.valueOf(start));
        args.addAll(ids);
        List<Map<String, Object>> rows = jdbc.queryForList("""
                select u.id, u.username, coalesce(sum(h.earned_exp), 0) as xp
                  from ta_users u
                  left join ta_lesson_history h on h.user_id = u.id and h.completed_at >= ?
                 where u.id in (%s)
                 group by u.id, u.username
                """.formatted(in), args.toArray());
        List<Map<String, Object>> out = rank(meId, rows);
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("start", start.toString());
        m.put("endsAt", start.plusWeeks(1).atStartOfDay(AppTime.zone()).toInstant().toString());
        m.put("rows", out);
        return m;
    }

    /** Ordena por EXP (empates: por usuario) y numera; mismo lugar para la misma EXP. */
    static List<Map<String, Object>> rank(Integer meId, List<Map<String, Object>> rows) {
        List<Map<String, Object>> sorted = new ArrayList<>(rows);
        sorted.sort(Comparator.<Map<String, Object>>comparingLong(r -> -num(r.get("xp")))
                .thenComparing(r -> String.valueOf(r.get("username")).toLowerCase(java.util.Locale.ROOT)));
        List<Map<String, Object>> out = new ArrayList<>();
        long prevXp = Long.MIN_VALUE;
        int rank = 0;
        for (int i = 0; i < sorted.size(); i++) {
            Map<String, Object> r = sorted.get(i);
            long xp = num(r.get("xp"));
            if (xp != prevXp) rank = i + 1;
            prevXp = xp;
            Map<String, Object> row = new LinkedHashMap<>();
            row.put("rank", rank);
            row.put("username", r.get("username"));
            row.put("xp", xp);
            row.put("me", meId.equals(((Number) r.get("id")).intValue()));
            out.add(row);
        }
        return out;
    }

    // ── Rachas con amigos ────────────────────────────────────────────────────

    /** Las mías: [{ id, username, status, mine (yo invité), length, meToday, friendToday }] */
    List<Map<String, Object>> streaks(Integer meId, LocalDate today) {
        List<Map<String, Object>> rows = jdbc.queryForList("""
                select s.id, s.status, s.inviter_id, s.accepted_on, o.id as other_id, o.username
                  from ta_friend_streaks s
                  join ta_users o on o.id = case when s.user_a = ? then s.user_b else s.user_a end and o.suspended_at is null
                 where s.user_a = ? or s.user_b = ?
                 order by s.created_at
                """, meId, meId, meId);
        List<Map<String, Object>> out = new ArrayList<>();
        Set<LocalDate> mine = rows.isEmpty() ? Set.of() : studied(meId, today.minusDays(400));
        for (Map<String, Object> r : rows) {
            Map<String, Object> m = new LinkedHashMap<>();
            int otherId = ((Number) r.get("other_id")).intValue();
            m.put("id", ((Number) r.get("id")).intValue());
            m.put("username", r.get("username"));
            m.put("status", r.get("status"));
            m.put("mine", meId.equals(((Number) r.get("inviter_id")).intValue()));
            if ("active".equals(r.get("status"))) {
                LocalDate accepted = toDate(r.get("accepted_on"));
                final LocalDate from = accepted == null ? today : accepted;
                Set<LocalDate> theirs = studied(otherId, from);
                Set<LocalDate> both = new HashSet<>(theirs);
                both.retainAll(mine);
                both.removeIf(d -> d.isBefore(from));
                m.put("length", runLength(both, today));
                m.put("meToday", mine.contains(today));
                m.put("friendToday", theirs.contains(today));
            }
            out.add(m);
        }
        return out;
    }

    /** Días estudiados (cualquier idioma) desde {@code from}. */
    private Set<LocalDate> studied(Integer userId, LocalDate from) {
        return jdbc.queryForList("select distinct study_date from ta_study_days where user_id = ? and study_date >= ?",
                Date.class, userId, Date.valueOf(from)).stream().map(Date::toLocalDate).collect(Collectors.toSet());
    }

    /**
     * Días seguidos que estudiaron los dos, terminando hoy o ayer (si hoy todavía no estudian los dos, la racha sigue
     * viva hasta que termine el día). 0 si el último día juntos fue antes de ayer.
     */
    static int runLength(Set<LocalDate> both, LocalDate today) {
        LocalDate d = both.contains(today) ? today : today.minusDays(1);
        int n = 0;
        while (both.contains(d)) {
            n++;
            d = d.minusDays(1);
        }
        return n;
    }

    /** Invita a un amigo a una racha. Si él ya me había invitado, se acepta. */
    @Transactional
    public Map<String, Object> invite(Integer meId, String username) {
        User other = friend(meId, username);
        limits.check("social", meId);
        int a = Math.min(meId, other.getId()), b = Math.max(meId, other.getId());
        List<Map<String, Object>> existing = jdbc.queryForList(
                "select id, status, inviter_id from ta_friend_streaks where user_a = ? and user_b = ?", a, b);
        if (!existing.isEmpty()) {
            Map<String, Object> s = existing.get(0);
            int id = ((Number) s.get("id")).intValue();
            if ("pending".equals(s.get("status")) && !meId.equals(((Number) s.get("inviter_id")).intValue()))
                return accept(meId, id);
            return Map.of("id", id, "status", s.get("status"));
        }
        jdbc.update("insert into ta_friend_streaks (user_a, user_b, inviter_id) values (?, ?, ?) on conflict do nothing", a, b, meId);
        LOGGER.info("[novedades] userId={} invitó a userId={} a una racha", meId, other.getId());
        if (other.isNotifyFollows()) notifier.notify(other.getId(), meId, name(meId), SocialNotifier.Kind.INVITE);
        Integer id = jdbc.queryForObject("select id from ta_friend_streaks where user_a = ? and user_b = ?", Integer.class, a, b);
        return Map.of("id", id == null ? 0 : id, "status", "pending");
    }

    /** Acepta una invitación que me hicieron. */
    @Transactional
    public Map<String, Object> accept(Integer meId, int streakId) {
        List<Map<String, Object>> rows = jdbc.queryForList("""
                select inviter_id from ta_friend_streaks
                 where id = ? and status = 'pending' and inviter_id <> ? and (user_a = ? or user_b = ?)
                """, streakId, meId, meId, meId);
        if (rows.isEmpty()) throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Esa invitación ya no existe");
        int inviter = ((Number) rows.get(0).get("inviter_id")).intValue();
        jdbc.update("update ta_friend_streaks set status = 'active', accepted_on = ? where id = ?",
                Date.valueOf(AppTime.today()), streakId);
        LOGGER.info("[novedades] userId={} aceptó la racha {}", meId, streakId);
        users.findById(inviter).filter(User::isNotifyFollows)
                .ifPresent(u -> notifier.notify(inviter, meId, name(meId), SocialNotifier.Kind.ACCEPTED));
        return Map.of("id", streakId, "status", "active");
    }

    /** Rechaza la invitación, la cancela (si yo invité) o termina la racha. */
    public void remove(Integer meId, int streakId) {
        int n = jdbc.update("delete from ta_friend_streaks where id = ? and (user_a = ? or user_b = ?)", streakId, meId, meId);
        if (n > 0) LOGGER.info("[novedades] userId={} quitó la racha {}", meId, streakId);
    }

    /** Amigos mutuos que todavía no tienen racha conmigo (para «Invitar a una racha»). */
    public List<Map<String, Object>> invitable(Integer meId) {
        List<Integer> friends = mutualIds(meId);
        if (friends.isEmpty()) return List.of();
        String in = friends.stream().map(i -> "?").collect(Collectors.joining(","));
        List<Object> args = new ArrayList<>(friends);
        args.add(meId);
        args.add(meId);
        return jdbc.queryForList("""
                select u.username from ta_users u
                 where u.id in (%s)
                   and not exists (select 1 from ta_friend_streaks s
                                    where (s.user_a = ? and s.user_b = u.id) or (s.user_b = ? and s.user_a = u.id))
                 order by lower(u.username)
                """.formatted(in), args.toArray());
    }

    // ── Novedades y choques ──────────────────────────────────────────────────

    /** Guarda una novedad (al terminar una lección). Si falla, no frena nada. */
    public void record(Integer userId, EventKind kind, Integer value, String label) {
        try {
            jdbc.update("insert into ta_friend_events (user_id, kind, value, label) values (?, ?, ?, ?)",
                    userId, kind.code, value, label == null ? null : label.length() > 200 ? label.substring(0, 200) : label);
        } catch (Exception e) {
            LOGGER.warn("[novedades] no se pudo guardar la novedad {} de userId={}: {}", kind.code, userId, e.getMessage());
        }
    }

    /** Borra lo de más de 7 días (se llama al abrir Novedades). */
    void purge() {
        try {
            int n = jdbc.update("delete from ta_friend_events where created_at < now() - make_interval(days => ?)", KEEP_DAYS);
            if (n > 0) LOGGER.info("[novedades] {} novedades viejas borradas", n);
        } catch (Exception e) {
            LOGGER.warn("[novedades] no se pudieron borrar las novedades viejas: {}", e.getMessage());
        }
    }

    /**
     * Lo de mis amigos (últimos 7 días) más lo que me toca a mí: quién me chocó la mano y quién empezó a seguirme.
     * [{ type: event|highfive|follow, id?, username, kind?, value?, label?, at, fives?, mine? }] del más nuevo al más viejo.
     */
    List<Map<String, Object>> feed(Integer meId, List<Integer> friends) {
        List<Map<String, Object>> out = new ArrayList<>();
        if (!friends.isEmpty()) {
            String in = friends.stream().map(i -> "?").collect(Collectors.joining(","));
            List<Object> args = new ArrayList<>();
            args.add(meId);
            args.addAll(friends);
            args.add(KEEP_DAYS);
            args.add(FEED_LIMIT);
            for (Map<String, Object> r : jdbc.queryForList("""
                    select e.id, u.username, e.kind, e.value, e.label, e.created_at,
                           (select count(1) from ta_high_fives h where h.event_id = e.id) as fives,
                           exists (select 1 from ta_high_fives h where h.event_id = e.id and h.from_id = ?) as mine
                      from ta_friend_events e
                      join ta_users u on u.id = e.user_id
                     where e.user_id in (%s) and e.created_at > now() - make_interval(days => ?)
                     order by e.created_at desc
                     limit ?
                    """.formatted(in), args.toArray())) {
                Map<String, Object> m = new LinkedHashMap<>();
                m.put("type", "event");
                m.put("id", ((Number) r.get("id")).intValue());
                m.put("username", r.get("username"));
                m.put("kind", r.get("kind"));
                m.put("value", r.get("value"));
                m.put("label", r.get("label"));
                m.put("at", iso(r.get("created_at")));
                m.put("fives", ((Number) r.get("fives")).intValue());
                m.put("mine", Boolean.TRUE.equals(r.get("mine")));
                out.add(m);
            }
        }
        for (Map<String, Object> r : jdbc.queryForList("""
                select u.username, h.created_at, e.kind, e.value, e.label
                  from ta_high_fives h
                  join ta_friend_events e on e.id = h.event_id
                  join ta_users u on u.id = h.from_id and u.suspended_at is null
                 where e.user_id = ? and h.created_at > now() - make_interval(days => ?)
                 order by h.created_at desc limit ?
                """, meId, KEEP_DAYS, FEED_LIMIT)) {
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("type", "highfive");
            m.put("username", r.get("username"));
            m.put("kind", r.get("kind"));
            m.put("value", r.get("value"));
            m.put("label", r.get("label"));
            m.put("at", iso(r.get("created_at")));
            out.add(m);
        }
        for (Map<String, Object> r : jdbc.queryForList("""
                select u.username, f.created_at
                  from ta_follows f
                  join ta_users u on u.id = f.follower_id and u.suspended_at is null
                 where f.followed_id = ? and f.status = 'accepted' and f.created_at > now() - make_interval(days => ?)
                 order by f.created_at desc limit ?
                """, meId, KEEP_DAYS, FEED_LIMIT)) {
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("type", "follow");
            m.put("username", r.get("username"));
            m.put("at", iso(r.get("created_at")));
            out.add(m);
        }
        out.sort(Comparator.comparing((Map<String, Object> m) -> String.valueOf(m.get("at"))).reversed());
        return out.size() > FEED_LIMIT ? out.subList(0, FEED_LIMIT) : out;
    }

    /** Choca la mano a una novedad de un amigo (una vez). @return { fives, mine } */
    @Transactional
    public Map<String, Object> highFive(Integer meId, int eventId) {
        List<Integer> owner = jdbc.queryForList(
                "select user_id from ta_friend_events where id = ? and created_at > now() - make_interval(days => ?)",
                Integer.class, eventId, KEEP_DAYS);
        if (owner.isEmpty()) throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Esa novedad ya no existe");
        int ownerId = owner.get(0);
        if (ownerId == meId) throw new IllegalArgumentException("No puedes chocarte la mano a ti mismo");
        if (!areFriends(meId, ownerId)) throw new ResponseStatusException(HttpStatus.FORBIDDEN, "Solo entre amigos que se siguen");
        limits.check("social", meId);
        int added = jdbc.update("insert into ta_high_fives (event_id, from_id) values (?, ?) on conflict do nothing", eventId, meId);
        if (added > 0) {
            LOGGER.info("[novedades] userId={} chocó la mano a la novedad {}", meId, eventId);
            users.findById(ownerId).filter(User::isNotifyFollows)
                    .ifPresent(u -> notifier.notify(ownerId, meId, name(meId), SocialNotifier.Kind.HIGH_FIVE));
        }
        Integer fives = jdbc.queryForObject("select count(1) from ta_high_fives where event_id = ?", Integer.class, eventId);
        return Map.of("fives", fives == null ? 0 : fives, "mine", true);
    }

    // ── Ayudantes ────────────────────────────────────────────────────────────

    private User friend(Integer meId, String username) {
        User u = username == null ? null
                : users.findByUsernameIgnoreCase(username.trim().replaceFirst("^@", "")).orElse(null);
        if (u == null || u.getSuspendedAt() != null || u.getId().equals(meId))
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Usuario no encontrado");
        if (!areFriends(meId, u.getId()))
            throw new IllegalArgumentException("Solo puedes invitar a amigos que se siguen entre sí");
        return u;
    }

    private String name(Integer userId) {
        return users.findById(userId).map(User::getUsername).orElse(null);
    }

    private static long num(Object v) {
        return v == null ? 0 : ((Number) v).longValue();
    }

    private static LocalDate toDate(Object v) {
        if (v instanceof Date d) return d.toLocalDate();
        if (v instanceof LocalDate d) return d;
        return v == null ? null : LocalDate.parse(v.toString());
    }

    private static String iso(Object v) {
        if (v instanceof Timestamp t) return t.toInstant().toString();
        if (v instanceof Instant i) return i.toString();
        if (v instanceof java.time.OffsetDateTime o) return o.toInstant().toString();
        return v == null ? null : v.toString();
    }
}
