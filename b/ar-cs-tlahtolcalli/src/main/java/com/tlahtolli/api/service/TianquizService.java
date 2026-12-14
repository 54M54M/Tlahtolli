package com.tlahtolli.api.service;

import java.sql.Date;
import java.time.LocalDate;
import java.util.HashMap;
import java.util.Map;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.tlahtolli.api.dto.response.EnergyResponse;
import com.tlahtolli.api.entity.UserEnergy;
import com.tlahtolli.api.util.AppTime;

/**
 * Tianquiz (de tianquiztli): donde se gastan los tomīn.
 *   chimalli  → un protector de racha (máximo 2 guardados)
 *   energia1  → +1 de energía · energia3 → +3 de energía
 * Repaso rápido: unos ejercicios de lo ya visto que regalan energía, sin gastar tomīn (tianquiz.repaso_energia, 2),
 * hasta tianquiz.repaso_diario (3) veces al día.
 */
@Service
public class TianquizService {

    private static final Logger LOGGER = LoggerFactory.getLogger(TianquizService.class);

    private final JdbcTemplate jdbc;
    private final TominService tomin;
    private final ChimalliService chimalli;
    private final EnergyService energy;
    private final AppSettings settings;
    private final RateLimits limits;
    private final PlanService plans;

    public TianquizService(JdbcTemplate jdbc, TominService tomin, ChimalliService chimalli, EnergyService energy,
                           AppSettings settings, RateLimits limits, PlanService plans) {
        this.limits = limits;
        this.plans = plans;
        this.jdbc = jdbc;
        this.tomin = tomin;
        this.chimalli = chimalli;
        this.energy = energy;
        this.settings = settings;
    }

    int repasoDaily() { return tomin.value("tianquiz.repaso_diario"); }
    int repasoEnergy() { return tomin.value("tianquiz.repaso_energia"); }

    /** Saldo, chimalli, precios y premios (aplica antes la recarga gratis de la semana). */
    @Transactional
    public Map<String, Object> state(Integer userId) {
        LocalDate today = AppTime.today();
        chimalli.refill(userId, today);
        int plusBonus = plans.dailyBonus(userId);
        TominService.Wallet w = tomin.wallet(userId);
        int repasosHoy = today.equals(w.repasoDay()) ? w.repasoCount() : 0;

        Map<String, Object> m = new HashMap<>();
        m.put("tomin", w.tomin());
        m.put("chimalli", w.chimalli());
        m.put("chimalliMax", ChimalliService.MAX);
        m.put("nextFree", ChimalliService.nextFree(today).toString());
        m.put("prices", Map.of("chimalli", tomin.chimalliPrice(), "energia1", tomin.energy1Price(), "energia3", tomin.energy3Price()));
        m.put("earnings", tomin.earnings());
        m.put("goals", tomin.goalRewards());
        m.put("repasoLeft", Math.max(0, repasoDaily() - repasosHoy));
        m.put("repasoEnergy", repasoEnergy());
        m.put("plan", plans.describe(userId));
        m.put("plusBonus", plusBonus);
        m.put("framePrice", tomin.value("tianquiz.marco_cacao"));
        m.put("errorsReward", tomin.value("tomin.repaso_errores"));
        return m;
    }

    /** Compra en el Tianquiz. Devuelve el estado nuevo (y la energía, si se compró energía). */
    @Transactional
    public Map<String, Object> buy(Integer userId, String item) {
        limits.check("tianquiz", userId);
        LocalDate today = AppTime.today();
        chimalli.refill(userId, today);
        UserEnergy e = null;
        switch (item == null ? "" : item) {
            case "chimalli" -> {
                if (tomin.wallet(userId).chimalli() >= ChimalliService.MAX)
                    throw new IllegalArgumentException("Ya tienes " + ChimalliService.MAX + " chimalli, es lo máximo");
                tomin.spend(userId, tomin.chimalliPrice(), "chimalli");
                int n = jdbc.update("""
                        update ta_user_wallet set chimalli = chimalli + 1, updated_at = now() where user_id = ? and chimalli < ?
                        """, userId, ChimalliService.MAX);
                if (n == 0) throw new IllegalArgumentException("Ya tienes " + ChimalliService.MAX + " chimalli, es lo máximo");
            }
            case "energia1", "energia3" -> {
                if (energy.isFull(userId)) throw new IllegalArgumentException("Tu energía ya está llena");
                boolean three = "energia3".equals(item);
                tomin.spend(userId, three ? tomin.energy3Price() : tomin.energy1Price(), item);
                e = energy.add(userId, three ? 3 : 1);
            }
            default -> throw new IllegalArgumentException("Ese artículo no existe");
        }
        LOGGER.info("[tianquiz] userId={} compró {}", userId, item);
        Map<String, Object> m = state(userId);
        if (e != null) m.put("energy", energy.response(e));
        return m;
    }

    /** Repaso rápido terminado: regala energía, hasta tianquiz.repaso_diario veces al día. */
    @Transactional
    public Map<String, Object> repaso(Integer userId) {
        limits.check("tianquiz", userId);
        LocalDate today = AppTime.today();
        if (energy.isFull(userId)) throw new IllegalArgumentException("Tu energía ya está llena");
        tomin.ensureWallet(userId);
        int n = jdbc.update("""
                update ta_user_wallet
                set repaso_count = case when repaso_day = ? then repaso_count + 1 else 1 end,
                    repaso_day = ?, updated_at = now()
                where user_id = ? and (repaso_day is null or repaso_day <> ? or repaso_count < ?)
                """, Date.valueOf(today), Date.valueOf(today), userId, Date.valueOf(today), repasoDaily());
        if (n == 0) throw new IllegalArgumentException("Ya hiciste los repasos rápidos de hoy. Vuelve mañana");
        UserEnergy e = energy.add(userId, repasoEnergy());
        LOGGER.info("[tianquiz] userId={} terminó un repaso rápido: +{} de energía", userId, repasoEnergy());
        Map<String, Object> m = state(userId);
        m.put("energy", energy.response(e));
        return m;
    }

    /**
     * Días que cuidó un chimalli y que el usuario todavía no ha visto (vista «Tu chimalli cuidó tu racha» al abrir la app).
     * @return { days: [fechas], streak, chimalli, nextFree }; days vacío si no hay nada nuevo
     */
    public Map<String, Object> care(Integer userId) {
        LocalDate today = AppTime.today();
        java.util.List<String> days = jdbc.queryForList(
                "select freeze_date from ta_streak_freezes where user_id = ? and seen = false order by freeze_date",
                Date.class, userId).stream().map(d -> d.toLocalDate().toString()).toList();
        Map<String, Object> m = new HashMap<>();
        m.put("days", days);
        if (!days.isEmpty()) {
            Integer streak = jdbc.queryForObject("select coalesce(streak, 0) from ta_users where id = ?", Integer.class, userId);
            m.put("streak", streak == null ? 0 : streak);
            m.put("chimalli", tomin.wallet(userId).chimalli());
            m.put("chimalliMax", ChimalliService.MAX);
            m.put("nextFree", ChimalliService.nextFree(today).toString());
        }
        return m;
    }

    /** Ya vio la vista del chimalli. */
    public void careSeen(Integer userId) {
        jdbc.update("update ta_streak_freezes set seen = true where user_id = ? and seen = false", userId);
    }
}
