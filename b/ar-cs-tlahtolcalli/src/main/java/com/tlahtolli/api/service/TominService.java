package com.tlahtolli.api.service;

import java.sql.Date;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;

import com.tlahtolli.api.dto.response.TominResult;

/**
 * Tomīn: la moneda de la app. Solo se gana jugando (nunca con dinero real) y se gasta en el Tianquiz.
 *
 *   ta_user_wallet  saldo, chimalli guardados y repasos rápidos del día (un renglón por usuario, se crea al usarse)
 *   ta_tomin_moves  cada movimiento; ref (único por usuario) evita pagar dos veces el mismo premio
 *
 * Premios y precios en ct_settings: se cambian desde el monitor (pestaña Tomīn), sin desplegar. Claves, valores por
 * defecto y rangos en TominSettings.
 */
@Service
public class TominService {

    private static final Logger LOGGER = LoggerFactory.getLogger(TominService.class);

    /** Retos de racha (los mismos que STREAK_GOALS en el front); su premio está en TominSettings (tomin.reto.N). */
    static final java.util.Set<Integer> GOALS = java.util.Set.of(3, 7, 14, 30, 50, 100, 200, 365, 500, 1000);
    /** Después de 1000 días: cada 1000 días. */
    static final int GOAL_EVERY = 1000;
    /** Etiqueta del premio del reto de racha («Reto de racha: 7 días»); Novedades la usa para saber qué reto se cumplió. */
    public static final String GOAL_LABEL = "Reto de racha: ";

    public record Wallet(int tomin, int chimalli, LocalDate chimalliWeek, LocalDate repasoDay, int repasoCount) {
        static final Wallet EMPTY = new Wallet(0, 0, null, null, 0);
    }

    private final JdbcTemplate jdbc;
    private final AppSettings settings;

    public TominService(JdbcTemplate jdbc, AppSettings settings) {
        this.jdbc = jdbc;
        this.settings = settings;
    }

    // ── cartera ──────────────────────────────────────────────────────────────

    /** Saldo y chimalli del usuario; si nunca ha tenido cartera, la crea en 0. */
    public Wallet wallet(Integer userId) {
        List<Wallet> rows = read(userId);
        if (!rows.isEmpty()) return rows.get(0);
        jdbc.update("insert into ta_user_wallet (user_id) values (?) on conflict do nothing", userId);
        rows = read(userId);
        return rows.isEmpty() ? Wallet.EMPTY : rows.get(0);
    }

    private List<Wallet> read(Integer userId) {
        return jdbc.query("""
                select tomin, chimalli, chimalli_week, repaso_day, repaso_count from ta_user_wallet where user_id = ?
                """, (rs, i) -> new Wallet(rs.getInt(1), rs.getInt(2), day(rs.getDate(3)), day(rs.getDate(4)), rs.getInt(5)),
                userId);
    }

    private static LocalDate day(Date d) {
        return d == null ? null : d.toLocalDate();
    }

    /** Asegura que exista el renglón de la cartera (para los update que no lo crean). */
    void ensureWallet(Integer userId) {
        jdbc.update("insert into ta_user_wallet (user_id) values (?) on conflict do nothing", userId);
    }

    // ── ganar y gastar ───────────────────────────────────────────────────────

    /**
     * Suma tomīn. Con ref, el mismo premio se paga una sola vez (si ya se pagó, no hace nada).
     * @return true si se sumaron
     */
    public boolean earn(Integer userId, int amount, String reason, String ref) {
        if (amount <= 0) return false;
        int added = jdbc.update("""
                insert into ta_tomin_moves (user_id, amount, reason, ref) values (?, ?, ?, ?)
                on conflict (user_id, ref) do nothing
                """, userId, amount, reason, ref);
        if (added == 0) return false;
        ensureWallet(userId);
        jdbc.update("update ta_user_wallet set tomin = tomin + ?, updated_at = now() where user_id = ?", amount, userId);
        return true;
    }

    /** Resta tomīn si alcanzan; si no, IllegalArgumentException (400 con el mensaje). */
    public void spend(Integer userId, int price, String reason) {
        ensureWallet(userId);
        int n = jdbc.update("""
                update ta_user_wallet set tomin = tomin - ?, updated_at = now() where user_id = ? and tomin >= ?
                """, price, userId, price);
        if (n == 0) throw new IllegalArgumentException("No te alcanzan los tomīn");
        jdbc.update("insert into ta_tomin_moves (user_id, amount, reason) values (?, ?, ?)", userId, -price, reason);
        LOGGER.info("[tomin] userId={} gastó {} en {}", userId, price, reason);
    }

    /**
     * Ajuste manual desde el monitor: suma (amount > 0) o quita (amount < 0) tomīn con un motivo.
     * No deja el saldo en negativo. @return saldo nuevo
     */
    public int adjust(Integer userId, int amount, String note) {
        if (amount == 0) throw new IllegalArgumentException("La cantidad no puede ser 0");
        String why = note == null ? "" : note.trim();
        if (why.isEmpty()) throw new IllegalArgumentException("Escribe el motivo");
        if (why.length() > 200) why = why.substring(0, 200);
        ensureWallet(userId);
        int n = jdbc.update("""
                update ta_user_wallet set tomin = tomin + ?, updated_at = now() where user_id = ? and tomin + ? >= 0
                """, amount, userId, amount);
        if (n == 0) throw new IllegalArgumentException("No tiene tantos tomīn para quitar");
        jdbc.update("insert into ta_tomin_moves (user_id, amount, reason, note) values (?, ?, 'ajuste', ?)", userId, amount, why);
        LOGGER.warn("[tomin] ajuste manual a userId={}: {} ({})", userId, amount, why);
        return wallet(userId).tomin();
    }

    // ── premios al terminar ──────────────────────────────────────────────────

    /**
     * Premios de una lección o nivel rápido terminado (se paga dentro de la misma transacción que la lección).
     *
     * @param quick       nivel rápido (si no, lección)
     * @param repeat      lección que ya se había completado (repaso)
     * @param perfect     sin errores
     * @param streak      racha después de la lección
     * @param streakStart primer día de esa racha
     * @param extended    esta lección agregó un día a la racha (si no, no se revisan los retos)
     */
    public TominResult rewardCompletion(Integer userId, boolean quick, boolean repeat, boolean perfect,
                                        int streak, LocalDate streakStart, boolean extended) {
        List<TominResult.Item> items = new ArrayList<>();
        if (quick) pay(userId, items, "nivel_rapido", new TominResult.Item("Nivel rápido", 0, "nivel_rapido", null, null), value("tomin.nivel_rapido"), null);
        else if (repeat) pay(userId, items, "leccion", new TominResult.Item("Lección repasada", 0, "repaso", null, null), value("tomin.repaso_leccion"), null);
        else pay(userId, items, "leccion", new TominResult.Item("Lección terminada", 0, "leccion", null, null), value("tomin.leccion"), null);
        if (perfect) pay(userId, items, "sin_errores", new TominResult.Item("Sin errores", 0, "sin_errores", null, null), value("tomin.sin_errores"), null);

        payGoal(userId, items, streak, streakStart, extended);
        return result(userId, items);
    }

    /** Lección de bienvenida: no paga la lección, solo el reto de racha si ese día alargó la racha. */
    public TominResult rewardStreakGoal(Integer userId, int streak, LocalDate streakStart, boolean extended) {
        List<TominResult.Item> items = new ArrayList<>();
        payGoal(userId, items, streak, streakStart, extended);
        return result(userId, items);
    }

    private void payGoal(Integer userId, List<TominResult.Item> items, int streak, LocalDate streakStart, boolean extended) {
        int goal = extended ? goalReward(streak) : 0;
        if (goal > 0 && streakStart != null) {
            // Una vez por reto y por racha: si la racha se apaga y vuelve a llegar, se paga de nuevo
            pay(userId, items, "reto", new TominResult.Item(GOAL_LABEL + streak + " días", 0, "reto", streak, null), goal,
                    "reto-" + streak + "-" + streakStart);
        }
    }

    private TominResult result(Integer userId, List<TominResult.Item> items) {
        int earned = items.stream().mapToInt(TominResult.Item::amount).sum();
        int balance = wallet(userId).tomin();
        if (earned > 0) LOGGER.info("[tomin] userId={} ganó {} (saldo {})", userId, earned, balance);
        return new TominResult(earned, balance, items);
    }

    /** Logro recién desbloqueado (para su premio en tomīn). shownTitle: su título en el idioma de la app (null = title). */
    public record Unlocked(Integer achievementId, String title, int xpReward, String languageTag, String shownTitle) {
        public Unlocked(Integer achievementId, String title, int xpReward, String languageTag) {
            this(achievementId, title, xpReward, languageTag, null);
        }
    }

    /**
     * Premios por subir de nivel (cada nivel ganado, una sola vez en la vida: ref nivel-N) y por logros recién
     * desbloqueados (un porcentaje de su EXP, una vez por logro e idioma). Se llama después de la lección y sus logros.
     */
    public List<TominResult.Item> rewardProgress(Integer userId, int levelBefore, int levelAfter, List<Unlocked> unlocked) {
        List<TominResult.Item> items = new ArrayList<>();
        int perLevel = value("tomin.nivel");
        for (int n = Math.max(2, levelBefore + 1); n <= levelAfter; n++)
            pay(userId, items, "nivel", new TominResult.Item("Subiste al nivel " + n, 0, "nivel", n, null), perLevel, "nivel-" + n);
        int pct = value("tomin.logro_porcentaje");
        for (Unlocked a : unlocked == null ? List.<Unlocked>of() : unlocked) {
            int amount = (int) Math.round(a.xpReward() * pct / 100.0);
            pay(userId, items, "logro", new TominResult.Item("Logro: " + a.title(), 0, "logro", a.achievementId(),
                            a.shownTitle() != null ? a.shownTitle() : a.title()), amount,
                    "logro-" + a.achievementId() + "-" + (a.languageTag() == null ? "global" : a.languageTag()));
        }
        if (!items.isEmpty())
            LOGGER.info("[tomin] userId={} ganó {} por niveles y logros", userId, items.stream().mapToInt(TominResult.Item::amount).sum());
        return items;
    }

    /** Paga y agrega la línea al desglose; it trae el texto y su tipo (el monto se toma de amount). */
    private void pay(Integer userId, List<TominResult.Item> items, String reason, TominResult.Item it, int amount, String ref) {
        if (earn(userId, amount, reason, ref))
            items.add(new TominResult.Item(it.label(), amount, it.kind(), it.value(), it.name()));
    }

    /** Premio del reto de racha al llegar a {@code days} días (0 si ese día no es un reto). */
    int goalReward(int days) {
        boolean isGoal = GOALS.contains(days) || (days > GOAL_EVERY && days % GOAL_EVERY == 0);
        return isGoal ? value("tomin.reto." + Math.min(days, GOAL_EVERY)) : 0;
    }

    /** Premios configurados de los retos (para mostrarlos en Racha y en el Tianquiz). */
    public Map<Integer, Integer> goalRewards() {
        Map<Integer, Integer> m = new java.util.TreeMap<>();
        GOALS.forEach(d -> m.put(d, goalReward(d)));
        return m;
    }

    // ── precios ──────────────────────────────────────────────────────────────

    /** Valor del ajuste (ct_settings) o su valor por defecto (TominSettings). */
    public int value(String key) {
        return settings.getInt(key, TominSettings.def(key));
    }

    public int chimalliPrice() { return value("tianquiz.chimalli"); }
    public int energy1Price() { return value("tianquiz.energia1"); }
    public int energy3Price() { return value("tianquiz.energia3"); }

    /** Lo que se gana por actividad (tabla «¿Cómo gano tomīn?» del Tianquiz). */
    public Map<String, Integer> earnings() {
        return Map.of(
                "leccion", value("tomin.leccion"),
                "repasoLeccion", value("tomin.repaso_leccion"),
                "sinErrores", value("tomin.sin_errores"),
                "nivelRapido", value("tomin.nivel_rapido"),
                "nivel", value("tomin.nivel"),
                "logroPorcentaje", value("tomin.logro_porcentaje"));
    }
}
