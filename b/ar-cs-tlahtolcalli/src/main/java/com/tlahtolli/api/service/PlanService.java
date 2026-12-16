package com.tlahtolli.api.service;

import java.math.BigDecimal;
import java.sql.Timestamp;
import java.time.Instant;
import java.time.LocalDate;
import java.time.temporal.ChronoUnit;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.fasterxml.jackson.databind.JsonNode;
import com.tlahtolli.api.util.AppTime;

/**
 * Planes de apoyo (Ko-fi):
 *   free    → como siempre
 *   support → un aporte en Ko-fi: energía se recupera más rápido (plan.support_energia_min) por plan.support_dias días;
 *             el marco Corazón y la insignia de apoyo se quedan para siempre
 *   plus    → membresía mensual en Ko-fi: energía ilimitada, tomīn diarios (plan.plus_tomin) y marco Tonatiuh
 *             mientras esté activa (plan.plus_dias por cada pago)
 * Nadie aprende más rápido por pagar: las lecciones son iguales para todos.
 */
@Service
public class PlanService {

    private static final Logger LOGGER = LoggerFactory.getLogger(PlanService.class);

    public static final String FREE = "free";
    public static final String SUPPORT = "support";
    public static final String PLUS = "plus";

    /** Plan vigente de un usuario. supporter: apoyó alguna vez (marco Corazón). */
    public record Plan(String id, Instant until, boolean supporter) {
        public static final Plan NONE = new Plan(FREE, null, false);
        public boolean plus() { return PLUS.equals(id); }
        public boolean support() { return SUPPORT.equals(id); }
    }

    private final JdbcTemplate jdbc;
    private final TominService tomin;

    public PlanService(JdbcTemplate jdbc, TominService tomin) {
        this.jdbc = jdbc;
        this.tomin = tomin;
    }

    // ── consulta ─────────────────────────────────────────────────────────────

    public Plan of(Integer userId) {
        if (userId == null) return Plan.NONE;
        List<Plan> rows = jdbc.query("""
                select support_until, plus_until from ta_supporters where user_id = ?
                """, (rs, i) -> resolve(instant(rs.getTimestamp(1)), instant(rs.getTimestamp(2)), Instant.now()), userId);
        return rows.isEmpty() ? Plan.NONE : rows.get(0);
    }

    /** Plus gana sobre support; si ninguno sigue vigente, free (pero ya apoyó). */
    static Plan resolve(Instant supportUntil, Instant plusUntil, Instant now) {
        if (plusUntil != null && plusUntil.isAfter(now)) return new Plan(PLUS, plusUntil, true);
        if (supportUntil != null && supportUntil.isAfter(now)) return new Plan(SUPPORT, supportUntil, true);
        return new Plan(FREE, null, true);
    }

    /**
     * Insignias del perfil: support para siempre a quien dio Support alguna vez (support_until con fecha, aunque ya
     * venció); plus mientras la membresía esté activa. Si tiene las dos, van juntas.
     */
    static List<String> badges(Instant supportUntil, Instant plusUntil, Instant now) {
        List<String> out = new ArrayList<>();
        if (supportUntil != null) out.add(SUPPORT);
        if (plusUntil != null && plusUntil.isAfter(now)) out.add(PLUS);
        return out;
    }

    public List<String> badges(Integer userId) {
        if (userId == null) return List.of();
        List<List<String>> rows = jdbc.query("select support_until, plus_until from ta_supporters where user_id = ?",
                (rs, i) -> badges(instant(rs.getTimestamp(1)), instant(rs.getTimestamp(2)), Instant.now()), userId);
        return rows.isEmpty() ? List.of() : rows.get(0);
    }

    private static Instant instant(Timestamp t) {
        return t == null ? null : t.toInstant();
    }

    /** Minutos por punto de energía: más rápido con support. */
    public int recoveryMinutes(Plan plan) {
        return plan.support() ? Math.max(1, tomin.value("plan.support_energia_min")) : EnergyService.RECOVERY_MINUTES;
    }

    /** { plan, until, supporter } para el front */
    public Map<String, Object> describe(Integer userId) {
        Plan p = of(userId);
        Map<String, Object> m = new HashMap<>();
        m.put("plan", p.id());
        m.put("until", p.until() == null ? null : p.until().toString());
        m.put("supporter", p.supporter());
        m.put("recoveryMinutes", recoveryMinutes(p));
        m.put("plusTomin", tomin.value("plan.plus_tomin"));
        return m;
    }

    // ── beneficios diarios ───────────────────────────────────────────────────

    /** Plus: tomīn del día (una vez al día; se paga al abrir el Tianquiz o terminar una lección). @return tomīn pagados */
    public int dailyBonus(Integer userId) {
        if (!of(userId).plus()) return 0;
        int amount = tomin.value("plan.plus_tomin");
        LocalDate today = AppTime.today();
        boolean paid = tomin.earn(userId, amount, "plus", "plus:" + today);
        if (paid) LOGGER.info("[plan] userId={} recibió {} tomīn diarios de plus", userId, amount);
        return paid ? amount : 0;
    }

    // ── ko-fi ────────────────────────────────────────────────────────────────

    /**
     * Aviso del webhook de Ko-fi (ya verificado el token). Se guarda una sola vez por message_id.
     * Aporte suelto → support. Membresía → plus (o support si el nivel se llama «Support»).
     * Se liga por el correo: si no hay cuenta con ese correo queda pendiente para asignarlo desde el monitor.
     * @return lo que pasó: applied · pending · repeated · ignored
     */
    @Transactional
    public String applyKofi(JsonNode d) {
        String messageId = text(d, "message_id");
        if (messageId.isEmpty()) messageId = text(d, "kofi_transaction_id");
        if (messageId.isEmpty()) throw new IllegalArgumentException("Aviso de Ko-fi sin message_id");
        String kind = text(d, "type");
        String email = text(d, "email").toLowerCase(Locale.ROOT);
        boolean isSub = d.path("is_subscription_payment").asBoolean(false);
        String tier = text(d, "tier_name");
        BigDecimal amount = parseAmount(text(d, "amount"));

        Integer userId = email.isEmpty() ? null : jdbc.query("select id from ta_users where lower(email) = ?",
                (rs, i) -> rs.getInt(1), email).stream().findFirst().orElse(null);

        int added = jdbc.update("""
                insert into ta_kofi_events (message_id, kind, email, from_name, tier_name, amount, currency, is_sub, user_id)
                values (?, ?, ?, ?, ?, ?, ?, ?, ?) on conflict (message_id) do nothing
                """, messageId, cut(kind, 30), cut(email, 150), cut(text(d, "from_name"), 120), cut(tier, 80), amount,
                cut(text(d, "currency"), 10), isSub, userId);
        if (added == 0) {
            LOGGER.warn("[kofi] aviso repetido {}", messageId);
            return "repeated";
        }
        if (!"Donation".equalsIgnoreCase(kind) && !"Subscription".equalsIgnoreCase(kind)) {
            LOGGER.info("[kofi] aviso {} de tipo {}: no da beneficios", messageId, kind);
            return "ignored";
        }
        if (userId == null) {
            LOGGER.warn("[kofi] aviso {} sin cuenta para el correo; queda pendiente en el monitor", messageId);
            return "pending";
        }
        grant(userId, planFor(kind, isSub, tier));
        jdbc.update("update ta_kofi_events set applied = true where message_id = ?", messageId);
        return "applied";
    }

    /** Monitor: liga un aviso pendiente a una cuenta y da sus beneficios. */
    @Transactional
    public void assignKofi(String messageId, Integer userId) {
        List<Map<String, Object>> rows = jdbc.queryForList(
                "select kind, is_sub, tier_name, applied from ta_kofi_events where message_id = ?", messageId);
        if (rows.isEmpty()) throw new IllegalArgumentException("Ese aviso de Ko-fi no existe");
        Map<String, Object> r = rows.get(0);
        if (Boolean.TRUE.equals(r.get("applied"))) throw new IllegalArgumentException("Ese aviso ya se aplicó");
        String kind = String.valueOf(r.get("kind"));
        if (!"Donation".equalsIgnoreCase(kind) && !"Subscription".equalsIgnoreCase(kind))
            throw new IllegalArgumentException("Ese aviso no da beneficios");
        grant(userId, planFor(kind, Boolean.TRUE.equals(r.get("is_sub")), (String) r.get("tier_name")));
        jdbc.update("update ta_kofi_events set user_id = ?, applied = true where message_id = ?", userId, messageId);
        LOGGER.warn("[kofi] aviso {} asignado a mano a userId={}", messageId, userId);
    }

    /**
     * Monitor: avisos de Ko-fi recientes (los pendientes primero). plan = el que da el aviso (null si no da
     * beneficios, p. ej. una compra en la tienda); pending = da beneficios y todavía no se liga a una cuenta.
     */
    public List<Map<String, Object>> recentKofi() {
        List<Map<String, Object>> rows = jdbc.queryForList("""
                select k.message_id, k.kind, k.email, k.from_name, k.tier_name, k.amount, k.currency, k.is_sub,
                       k.applied, k.received_at, u.username
                  from ta_kofi_events k left join ta_users u on u.id = k.user_id
                 order by k.applied, k.received_at desc
                 limit 100
                """);
        for (Map<String, Object> r : rows) {
            String kind = String.valueOf(r.get("kind"));
            boolean benefits = "Donation".equalsIgnoreCase(kind) || "Subscription".equalsIgnoreCase(kind);
            r.put("plan", benefits ? planFor(kind, Boolean.TRUE.equals(r.get("is_sub")), (String) r.get("tier_name")) : null);
            r.put("pending", benefits && !Boolean.TRUE.equals(r.get("applied")));
        }
        return rows;
    }

    static String planFor(String kind, boolean isSub, String tier) {
        boolean subscription = isSub || "Subscription".equalsIgnoreCase(kind);
        if (!subscription) return SUPPORT;
        return tier != null && tier.toLowerCase(Locale.ROOT).contains("support") ? SUPPORT : PLUS;
    }

    /** Suma días al plan desde hoy o desde que vence (lo que sea más tarde). */
    void grant(Integer userId, String plan) {
        int days = tomin.value(PLUS.equals(plan) ? "plan.plus_dias" : "plan.support_dias");
        String column = PLUS.equals(plan) ? "plus_until" : "support_until";
        Timestamp now = Timestamp.from(Instant.now());
        jdbc.update("insert into ta_supporters (user_id) values (?) on conflict do nothing", userId);
        jdbc.update("update ta_supporters set " + column + " = greatest(coalesce(" + column + ", ?), ?) + make_interval(days => ?),"
                + " updated_at = now() where user_id = ?", now, now, days, userId);
        LOGGER.info("[plan] userId={} → {} por {} días más", userId, plan, days);
    }

    private static String text(JsonNode d, String field) {
        JsonNode n = d.path(field);
        return n.isMissingNode() || n.isNull() ? "" : n.asText("").trim();
    }

    private static String cut(String s, int max) {
        if (s == null || s.isEmpty()) return null;
        return s.length() > max ? s.substring(0, max) : s;
    }

    private static BigDecimal parseAmount(String s) {
        try { return s.isEmpty() ? null : new BigDecimal(s); } catch (NumberFormatException e) { return null; }
    }

    /** Días que faltan (para mensajes), 0 si ya venció. */
    public static long daysLeft(Instant until) {
        return until == null ? 0 : Math.max(0, ChronoUnit.DAYS.between(Instant.now(), until));
    }
}
