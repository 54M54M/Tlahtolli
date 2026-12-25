package com.tlahtolli.api.service;

import java.sql.Date;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Random;
import java.util.Set;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.support.TransactionTemplate;

import com.tlahtolli.api.util.AppTime;

/**
 * Tabla de la semana: grupos de hasta 13 personas de todos los idiomas, al azar, sin divisiones.
 *
 *   Grupos       Se arman una vez por semana (el primer momento en que se necesitan desde el lunes 00:00: la tarea de
 *                los lunes o la primera persona que abre la tabla o termina una lección). Entran todos, también con
 *                0 EXP, menos los que están en pausa. Dos personas que se bloquearon no caen en el mismo grupo; si no
 *                queda otro lugar, cada una ve a la otra con avatar y nombre genérico.
 *   Pausa        Sin EXP las dos semanas anteriores (y con cuenta de más de 2 semanas): no entra a la tabla ni le
 *                llegan los avisos. En cuanto gana EXP vuelve a entrar, a un grupo de esa misma semana.
 *   Lugares      Por EXP de la semana (ta_lesson_history); con la misma EXP va arriba quien llegó primero a ella.
 *   Cierre       Al armar la semana nueva se guardan la EXP y el lugar finales de la anterior, y los amigos que quedaron
 *                en 1.º, 2.º o 3.er lugar (con EXP) salen en Novedades.
 *   Zonas        Primeros puestos (felicitación) y últimos puestos (motivación): 5 y 3 de 13, en proporción en grupos
 *                más chicos (ver {@link #zones(int)}).
 */
@Service
public class LeagueService {

    private static final Logger LOGGER = LoggerFactory.getLogger(LeagueService.class);

    /** Personas por grupo. */
    public static final int GROUP_SIZE = 13;
    /** Semanas seguidas sin EXP para quedar en pausa. */
    static final int PAUSE_WEEKS = 2;
    /** Llave del candado de postgres para armar y cerrar semanas (una sola instancia a la vez). */
    static final long LOCK_KEY = 4_210_001L;

    /** Primeros y últimos puestos de un grupo. */
    public record Zones(int top, int bottom) {}

    /** Resultado final de una persona en la semana que cerró (para los avisos). */
    public record Result(int userId, int rank, int xp, int groupSize, boolean paused) {}

    private final JdbcTemplate jdbc;
    private final TransactionTemplate tx;
    private final FriendsService friends;
    private final Random random = new Random();

    /** Semana que ya se sabe armada (para no consultar la base cada vez). */
    private volatile LocalDate formed;

    public LeagueService(JdbcTemplate jdbc, PlatformTransactionManager txManager, FriendsService friends) {
        this.jdbc = jdbc;
        this.tx = new TransactionTemplate(txManager);
        this.friends = friends;
    }

    // ── Reglas (funciones puras, se prueban solas) ───────────────────────────

    public static LocalDate monday(LocalDate day) {
        return FriendsService.monday(day);
    }

    /**
     * Primeros puestos = 5/13 del grupo y últimos = 3/13, redondeado; al menos 1 primero; con 2 personas o menos no hay
     * últimos. 13 → 5 y 3 · 10 → 4 y 2 · 6 → 2 y 1 · 3 → 1 y 1 · 2 → 1 y 0.
     */
    public static Zones zones(int n) {
        if (n <= 0) return new Zones(0, 0);
        int top = Math.max(1, Math.round(n * 5f / GROUP_SIZE));
        int bottom = n <= 2 ? 0 : Math.max(1, Math.round(n * 3f / GROUP_SIZE));
        if (top + bottom > n) bottom = Math.max(0, n - top);
        return new Zones(top, bottom);
    }

    /**
     * Orden de un grupo: más EXP arriba; con la misma EXP, quien llegó primero a ella (su última lección con EXP es
     * más vieja: id menor); sin EXP, quien entró primero al grupo y luego por usuario. Cada quien con su propio lugar.
     */
    static final Comparator<Map<String, Object>> ORDER = Comparator
            .<Map<String, Object>>comparingLong(r -> -num(r.get("xp")))
            .thenComparingLong(r -> r.get("last_id") == null ? Long.MAX_VALUE : num(r.get("last_id")))
            .thenComparing(r -> String.valueOf(r.get("joined_at")))
            .thenComparing(r -> String.valueOf(r.get("username")).toLowerCase(Locale.ROOT));

    static List<Map<String, Object>> sort(List<Map<String, Object>> rows) {
        List<Map<String, Object>> out = new ArrayList<>(rows);
        out.sort(ORDER);
        return out;
    }

    /**
     * Reparte a las personas (ya revueltas) en ceil(n/13) grupos: cada una va al grupo más chico donde no haya alguien
     * con quien se bloqueó; si no hay, al más chico con lugar. @return número de grupo (desde 1) por persona.
     */
    static Map<Integer, Integer> assign(List<Integer> users, Set<Long> blocks) {
        Map<Integer, Integer> out = new LinkedHashMap<>();
        if (users.isEmpty()) return out;
        int groups = (users.size() + GROUP_SIZE - 1) / GROUP_SIZE;
        List<List<Integer>> g = new ArrayList<>();
        for (int i = 0; i < groups; i++) g.add(new ArrayList<>());
        for (Integer u : users) {
            int best = -1, fallback = -1;
            for (int i = 0; i < groups; i++) {
                List<Integer> members = g.get(i);
                if (members.size() >= GROUP_SIZE) continue;
                if (fallback < 0 || members.size() < g.get(fallback).size()) fallback = i;
                if (conflict(u, members, blocks)) continue;
                if (best < 0 || members.size() < g.get(best).size()) best = i;
            }
            int pick = best >= 0 ? best : fallback;
            g.get(pick).add(u);
            out.put(u, pick + 1);
        }
        return out;
    }

    static boolean conflict(Integer u, List<Integer> members, Set<Long> blocks) {
        for (Integer m : members) if (blocks.contains(pair(u, m))) return true;
        return false;
    }

    /** Llave de un par sin importar quién bloqueó a quién. */
    static long pair(int a, int b) {
        return ((long) Math.min(a, b) << 32) | (Math.max(a, b) & 0xffffffffL);
    }

    // ── Vista ────────────────────────────────────────────────────────────────

    /**
     * { start, endsAt, status: member | paused, rows: [{ rank, username (null si es genérico), generic, xp, me }],
     *   top, bottom, result: { rank, xp } | null (1.º, 2.º o 3.º de la semana pasada, si no lo ha visto) }
     */
    public Map<String, Object> view(Integer meId) {
        LocalDate week = monday(AppTime.today());
        ensureWeek(week);
        Integer group = join(meId, week);
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("start", week.toString());
        m.put("endsAt", week.plusWeeks(1).atStartOfDay(AppTime.zone()).toInstant().toString());
        m.put("result", pendingResult(meId, week.minusWeeks(1)));
        if (group == null) {
            m.put("status", "paused");
            m.put("rows", List.of());
            return m;
        }
        List<Map<String, Object>> rows = sort(groupRows(week, group));
        Set<Integer> hidden = blockedWith(meId);
        List<Map<String, Object>> out = new ArrayList<>();
        for (int i = 0; i < rows.size(); i++) {
            Map<String, Object> r = rows.get(i);
            int id = ((Number) r.get("user_id")).intValue();
            boolean generic = hidden.contains(id);
            Map<String, Object> row = new LinkedHashMap<>();
            row.put("rank", i + 1);
            row.put("username", generic ? null : r.get("username"));
            row.put("generic", generic);
            row.put("xp", num(r.get("xp")));
            row.put("me", meId.equals(id));
            out.add(row);
        }
        Zones z = zones(out.size());
        m.put("status", "member");
        m.put("rows", out);
        m.put("top", z.top());
        m.put("bottom", z.bottom());
        return m;
    }

    /** Ya vio el «¡Quedaste en 2.º lugar!» de la semana pasada. */
    public void markResultSeen(Integer meId) {
        LocalDate prev = monday(AppTime.today()).minusWeeks(1);
        jdbc.update("update ta_league_members set result_seen = true where week_start = ? and user_id = ?", Date.valueOf(prev), meId);
    }

    /** Al terminar una lección: si no está en la tabla de esta semana (nuevo o en pausa que ganó EXP), entra. */
    public void joinAfterLesson(Integer userId) {
        try {
            LocalDate week = monday(AppTime.today());
            ensureWeek(week);
            join(userId, week);
        } catch (Exception e) {
            LOGGER.warn("[tabla] no se pudo meter a userId={} a la tabla de la semana: {}", userId, e.getMessage());
        }
    }

    private Map<String, Object> pendingResult(Integer meId, LocalDate prev) {
        List<Map<String, Object>> r = jdbc.queryForList("""
                select final_rank, final_xp from ta_league_members
                 where week_start = ? and user_id = ? and final_rank between 1 and 3 and final_xp > 0 and not result_seen
                """, Date.valueOf(prev), meId);
        if (r.isEmpty()) return null;
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("rank", ((Number) r.get(0).get("final_rank")).intValue());
        m.put("xp", ((Number) r.get(0).get("final_xp")).intValue());
        return m;
    }

    /** Integrantes de un grupo con su EXP de la semana y el id de su última lección con EXP (desempates). */
    private List<Map<String, Object>> groupRows(LocalDate week, int group) {
        return jdbc.queryForList("""
                select m.user_id, u.username, m.joined_at,
                       coalesce(sum(h.earned_exp), 0) as xp,
                       max(h.id) filter (where h.earned_exp > 0) as last_id
                  from ta_league_members m
                  join ta_users u on u.id = m.user_id
                  left join ta_lesson_history h on h.user_id = m.user_id and h.completed_at >= ? and h.completed_at < ?
                 where m.week_start = ? and m.group_no = ?
                 group by m.user_id, u.username, m.joined_at
                """, Date.valueOf(week), Date.valueOf(week.plusWeeks(1)), Date.valueOf(week), group);
    }

    /** Con quién nos bloqueamos (cualquiera de los dos). */
    private Set<Integer> blockedWith(Integer meId) {
        return new HashSet<>(jdbc.queryForList("""
                select blocked_id from ta_blocks where blocker_id = ?
                union select blocker_id from ta_blocks where blocked_id = ?
                """, Integer.class, meId, meId));
    }

    // ── Armar, cerrar y entrar ───────────────────────────────────────────────

    /** Arma la semana si todavía no está (y antes cierra la anterior). Varias llamadas a la vez: solo una la arma. */
    public void ensureWeek(LocalDate week) {
        if (week.equals(formed)) return;
        List<int[]> podium = tx.execute(s -> {
            jdbc.queryForList("select pg_advisory_xact_lock(?)", LOCK_KEY);
            Integer exists = jdbc.queryForObject("select count(1) from ta_league_weeks where week_start = ?", Integer.class, Date.valueOf(week));
            if (exists != null && exists > 0) return List.<int[]>of();
            List<int[]> top = close(week.minusWeeks(1));
            form(week);
            return top;
        });
        formed = week;
        // Fuera de la transacción: si una novedad falla, no deshace el cierre
        if (podium != null) for (int[] p : podium) friends.record(p[0], FriendsService.EventKind.PODIUM, p[1], null);
    }

    /** Guarda EXP y lugar finales de cada grupo de esa semana. @return [userId, lugar] de los 3 primeros con EXP (Novedades). */
    List<int[]> close(LocalDate week) {
        List<Map<String, Object>> w = jdbc.queryForList("select closed_at from ta_league_weeks where week_start = ?", Date.valueOf(week));
        if (w.isEmpty() || w.get(0).get("closed_at") != null) return List.of();
        List<Map<String, Object>> rows = jdbc.queryForList("""
                select m.user_id, m.group_no, u.username, m.joined_at,
                       coalesce(sum(h.earned_exp), 0) as xp,
                       max(h.id) filter (where h.earned_exp > 0) as last_id
                  from ta_league_members m
                  join ta_users u on u.id = m.user_id
                  left join ta_lesson_history h on h.user_id = m.user_id and h.completed_at >= ? and h.completed_at < ?
                 where m.week_start = ?
                 group by m.user_id, m.group_no, u.username, m.joined_at
                """, Date.valueOf(week), Date.valueOf(week.plusWeeks(1)), Date.valueOf(week));
        Map<Integer, List<Map<String, Object>>> byGroup = new HashMap<>();
        for (Map<String, Object> r : rows) byGroup.computeIfAbsent(((Number) r.get("group_no")).intValue(), k -> new ArrayList<>()).add(r);
        List<Object[]> updates = new ArrayList<>();
        List<int[]> podium = new ArrayList<>();
        for (List<Map<String, Object>> g : byGroup.values()) {
            List<Map<String, Object>> sorted = sort(g);
            for (int i = 0; i < sorted.size(); i++) {
                Map<String, Object> r = sorted.get(i);
                int userId = ((Number) r.get("user_id")).intValue();
                int xp = (int) num(r.get("xp"));
                updates.add(new Object[] { xp, i + 1, sorted.size(), Date.valueOf(week), userId });
                if (i < 3 && xp > 0) podium.add(new int[] { userId, i + 1 });
            }
        }
        if (!updates.isEmpty())
            jdbc.batchUpdate("update ta_league_members set final_xp = ?, final_rank = ?, group_size = ? where week_start = ? and user_id = ?", updates);
        jdbc.update("update ta_league_weeks set closed_at = now() where week_start = ?", Date.valueOf(week));
        LOGGER.info("[tabla] semana {} cerrada: {} personas en {} grupos, {} en el podio", week, rows.size(), byGroup.size(), podium.size());
        return podium;
    }

    /** Arma los grupos de la semana con todos los que no están en pausa. */
    void form(LocalDate week) {
        jdbc.update("insert into ta_league_weeks (week_start) values (?) on conflict do nothing", Date.valueOf(week));
        List<Integer> users = new ArrayList<>(jdbc.queryForList(ELIGIBLE + " order by u.id", Integer.class,
                Date.valueOf(pauseFrom(week)), Date.valueOf(pauseFrom(week))));
        Collections.shuffle(users, random);
        Map<Integer, Integer> groups = assign(users, allBlocks());
        List<Object[]> rows = new ArrayList<>();
        groups.forEach((u, g) -> rows.add(new Object[] { Date.valueOf(week), u, g }));
        if (!rows.isEmpty())
            jdbc.batchUpdate("insert into ta_league_members (week_start, user_id, group_no) values (?, ?, ?) on conflict do nothing", rows);
        LOGGER.info("[tabla] semana {} armada: {} personas en {} grupos", week, users.size(),
                groups.values().stream().distinct().count());
    }

    /**
     * Mete a la persona a un grupo de la semana si no está y no está en pausa: al más chico sin nadie con quien se
     * bloqueó; si no hay, al más chico con lugar; si todos están llenos, a uno nuevo. @return su grupo, o null (pausa).
     */
    Integer join(Integer userId, LocalDate week) {
        Integer g = groupOf(userId, week);
        if (g != null) return g;
        Integer eligible = jdbc.queryForObject("select count(1) from (" + ELIGIBLE + " and u.id = ?) x", Integer.class,
                Date.valueOf(pauseFrom(week)), Date.valueOf(pauseFrom(week)), userId);
        if (eligible == null || eligible == 0) return null;
        return tx.execute(s -> {
            jdbc.queryForList("select pg_advisory_xact_lock(?)", LOCK_KEY);
            Integer again = groupOf(userId, week);
            if (again != null) return again;
            Set<Integer> mine = blockedWith(userId);
            List<Map<String, Object>> sizes = jdbc.queryForList("""
                    select group_no, count(1) as n, array_agg(user_id) as ids from ta_league_members
                     where week_start = ? group by group_no order by count(1), group_no
                    """, Date.valueOf(week));
            Integer best = null, fallback = null, max = 0;
            for (Map<String, Object> r : sizes) {
                int no = ((Number) r.get("group_no")).intValue();
                max = Math.max(max, no);
                if (num(r.get("n")) >= GROUP_SIZE) continue;
                if (fallback == null) fallback = no;
                if (best == null && !anyIn(r.get("ids"), mine)) best = no;
            }
            int pick = best != null ? best : fallback != null ? fallback : max + 1;
            jdbc.update("insert into ta_league_members (week_start, user_id, group_no) values (?, ?, ?) on conflict do nothing",
                    Date.valueOf(week), userId, pick);
            LOGGER.info("[tabla] userId={} entró al grupo {} de la semana {}", userId, pick, week);
            return pick;
        });
    }

    private Integer groupOf(Integer userId, LocalDate week) {
        List<Integer> g = jdbc.queryForList("select group_no from ta_league_members where week_start = ? and user_id = ?",
                Integer.class, Date.valueOf(week), userId);
        return g.isEmpty() ? null : g.get(0);
    }

    /** Cuentas activas con usuario elegido que no están en pausa: cuenta de menos de 2 semanas o con EXP desde entonces. */
    static final String ELIGIBLE = """
            select u.id from ta_users u
             where u.suspended_at is null and not u.must_pick_username
               and (u.join_date >= ?
                    or exists (select 1 from ta_lesson_history h where h.user_id = u.id and h.earned_exp > 0 and h.completed_at >= ?))
            """;

    /** Desde cuándo se buscan lecciones con EXP para no estar en pausa (las 2 semanas anteriores y la actual). */
    static LocalDate pauseFrom(LocalDate week) {
        return week.minusWeeks(PAUSE_WEEKS);
    }

    private Set<Long> allBlocks() {
        Set<Long> out = new HashSet<>();
        jdbc.query("select blocker_id, blocked_id from ta_blocks", rs -> {
            out.add(pair(rs.getInt(1), rs.getInt(2)));
        });
        return out;
    }

    private static boolean anyIn(Object array, Set<Integer> ids) {
        if (ids.isEmpty() || array == null) return false;
        try {
            Object[] values = array instanceof java.sql.Array a ? (Object[]) a.getArray() : (Object[]) array;
            for (Object v : values) if (v instanceof Number n && ids.contains(n.intValue())) return true;
        } catch (Exception e) {
            LOGGER.warn("[tabla] no se pudo leer el grupo: {}", e.getMessage());
        }
        return false;
    }

    // ── Avisos del lunes ─────────────────────────────────────────────────────

    /**
     * Resultados de la semana que cerró, si sus avisos no han salido (los marca como enviados: salen una sola vez).
     * Vacío si ya salieron o si la semana no ha cerrado.
     */
    public List<Result> takeResultsToNotify(LocalDate week) {
        int n = jdbc.update("""
                update ta_league_weeks set notified_at = now()
                 where week_start = ? and closed_at is not null and notified_at is null
                """, Date.valueOf(week));
        if (n == 0) return List.of();
        LocalDate next = week.plusWeeks(1);
        List<Result> out = new ArrayList<>();
        for (Map<String, Object> r : jdbc.queryForList("""
                select m.user_id, m.final_rank, m.final_xp, m.group_size,
                       not exists (select 1 from ta_league_members x where x.week_start = ? and x.user_id = m.user_id) as paused
                  from ta_league_members m
                 where m.week_start = ? and m.final_rank is not null
                """, Date.valueOf(next), Date.valueOf(week))) {
            out.add(new Result(((Number) r.get("user_id")).intValue(), ((Number) r.get("final_rank")).intValue(),
                    ((Number) r.get("final_xp")).intValue(), ((Number) r.get("group_size")).intValue(),
                    Boolean.TRUE.equals(r.get("paused"))));
        }
        return out;
    }

    /** Qué aviso le toca: «top» (felicitación, con EXP), «bottom» (motivación, si no está en pausa) o null. */
    public static String notice(Result r) {
        Zones z = zones(r.groupSize());
        if (r.rank() <= z.top() && r.xp() > 0) return "top";
        if (z.bottom() > 0 && r.rank() > r.groupSize() - z.bottom() && !r.paused()) return "bottom";
        return null;
    }

    private static long num(Object v) {
        return v == null ? 0 : ((Number) v).longValue();
    }
}
