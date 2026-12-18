package com.tlahtolli.api.service;

import java.time.LocalDate;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.tlahtolli.api.util.AppTime;

/**
 * Memorama terminado (Centro de práctica): tomīn en los primeros memoramas del día (tomin.memorama ×
 * tomin.memorama_por_dia) y, una vez al día, un intento extra de nivel rápido que sirve para cualquier nivel.
 * La cuenta del día vive en ta_practice_days (el día es el de la app, hora de México).
 */
@Service
public class MemoramaService {

    private static final Logger LOGGER = LoggerFactory.getLogger(MemoramaService.class);

    private final JdbcTemplate jdbc;
    private final TominService tomin;

    public MemoramaService(JdbcTemplate jdbc, TominService tomin) {
        this.jdbc = jdbc;
        this.tomin = tomin;
    }

    /** { tominEarned, tomin, attemptEarned, tominLeft } */
    @Transactional
    public Map<String, Object> finish(Integer userId) {
        LocalDate today = AppTime.today();
        // los días anteriores ya no sirven
        jdbc.update("delete from ta_practice_days where user_id = ? and day < ?", userId, today);
        int n = jdbc.queryForObject(
                "insert into ta_practice_days (user_id, day, memoramas) values (?, ?, 1) "
                        + "on conflict (user_id, day) do update set memoramas = ta_practice_days.memoramas + 1 "
                        + "returning memoramas",
                Integer.class, userId, today);

        int perDay = tomin.value("tomin.memorama_por_dia");
        int amount = tomin.value("tomin.memorama");
        boolean paid = n <= perDay && tomin.earn(userId, amount, "memorama", "memorama:" + today + ":" + n);

        // intento extra de nivel rápido: solo el primero del día
        boolean attempt = jdbc.update(
                "update ta_practice_days set quick_bonus = true where user_id = ? and day = ? and not quick_bonus",
                userId, today) > 0;

        LOGGER.info("[memorama] userId={} memorama {} de hoy: tomīn={} intento extra={}", userId, n, paid ? amount : 0, attempt);
        Map<String, Object> m = new HashMap<>();
        m.put("tominEarned", paid ? amount : 0);
        m.put("tomin", tomin.wallet(userId).tomin());
        m.put("attemptEarned", attempt ? 1 : 0);
        m.put("tominLeft", Math.max(0, perDay - n));
        return m;
    }

    /** Intento extra de hoy: { earned, used } (sin fila = ninguno). */
    public boolean[] quickBonus(Integer userId, LocalDate day) {
        List<boolean[]> rows = jdbc.query(
                "select quick_bonus, quick_bonus_used from ta_practice_days where user_id = ? and day = ?",
                (rs, i) -> new boolean[] { rs.getBoolean(1), rs.getBoolean(2) }, userId, day);
        return rows.isEmpty() ? new boolean[] { false, false } : rows.get(0);
    }

    /** Usa el intento extra de hoy si lo ganó y no lo ha usado. */
    public boolean useQuickBonus(Integer userId, LocalDate day) {
        return jdbc.update(
                "update ta_practice_days set quick_bonus_used = true where user_id = ? and day = ? and quick_bonus and not quick_bonus_used",
                userId, day) > 0;
    }
}
