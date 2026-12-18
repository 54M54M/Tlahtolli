package com.tlahtolli.api.service;

import java.time.LocalDate;
import java.util.List;
import java.util.Map;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import com.tlahtolli.api.util.AppTime;

/**
 * Nivel rápido (prueba para saltar al siguiente nivel): 8 ejercicios, 3 vidas y máximo 3 intentos por nivel al día.
 * No gasta energía. El intento se cuenta al empezar; el día es el de la app (hora de México).
 */
@Service
public class QuickAttemptService {

    private static final Logger LOGGER = LoggerFactory.getLogger(QuickAttemptService.class);

    public static final int EXERCISES = 8;
    public static final int LIVES = 3;
    public static final int MAX_PER_DAY = 3;
    /** EXP máxima de un nivel rápido aprobado sin errores. */
    public static final int MAX_EXP = 100;

    private final JdbcTemplate jdbc;
    private final LearningService learning;
    private final MemoramaService memorama;

    public QuickAttemptService(JdbcTemplate jdbc, LearningService learning, MemoramaService memorama) {
        this.jdbc = jdbc;
        this.learning = learning;
        this.memorama = memorama;
    }

    /** { remaining, max, exercises, lives, bonusEarned } sin gastar intento. remaining incluye el intento extra del memorama. */
    public Map<String, Object> status(Integer userId, Integer levelId) {
        requireAccess(userId, levelId);
        LocalDate today = AppTime.today();
        boolean[] bonus = memorama.quickBonus(userId, today);
        int extra = bonus[0] && !bonus[1] ? 1 : 0;
        return body(MAX_PER_DAY - used(userId, levelId, today) + extra, bonus[0]);
    }

    /** Cuenta un intento. Sin intentos de hoy → 429. */
    @Transactional
    public Map<String, Object> start(Integer userId, Integer levelId) {
        requireAccess(userId, levelId);
        LocalDate today = AppTime.today();
        // los días anteriores ya no sirven: se limpian al empezar uno nuevo
        jdbc.update("delete from ta_quick_attempts where user_id = ? and day < ?", userId, today);
        List<Integer> rows = jdbc.queryForList(
                "insert into ta_quick_attempts (user_id, level_id, day, attempts) values (?, ?, ?, 1) "
                        + "on conflict (user_id, level_id, day) do update set attempts = ta_quick_attempts.attempts + 1 "
                        + "where ta_quick_attempts.attempts < ? returning attempts",
                Integer.class, userId, levelId, today, MAX_PER_DAY);
        boolean[] bonus = memorama.quickBonus(userId, today);
        if (rows.isEmpty()) {
            // Sin intentos del nivel: usa el intento extra ganado en el memorama (sirve para cualquier nivel)
            if (memorama.useQuickBonus(userId, today)) {
                jdbc.update("update ta_quick_attempts set attempts = attempts + 1 where user_id = ? and level_id = ? and day = ?",
                        userId, levelId, today);
                LOGGER.info("[nivel-rapido] userId={} usó el intento extra del memorama en el nivel {}", userId, levelId);
                return body(0, true);
            }
            LOGGER.warn("[nivel-rapido] userId={} sin intentos hoy para el nivel {}", userId, levelId);
            throw new ResponseStatusException(HttpStatus.TOO_MANY_REQUESTS, "Ya usaste tus intentos de hoy. Vuelve mañana.");
        }
        int used = rows.get(0);
        LOGGER.info("[nivel-rapido] userId={} empezó el intento {} de {} del nivel {}", userId, used, MAX_PER_DAY, levelId);
        return body(MAX_PER_DAY - used + (bonus[0] && !bonus[1] ? 1 : 0), bonus[0]);
    }

    /** Aprobado: menos de 3 errores (las 3 vidas) y al menos la mitad de los ejercicios bien. */
    public static boolean passed(int correctAns, int totalExerc) {
        int errors = totalExerc - correctAns;
        return correctAns >= EXERCISES / 2 && errors >= 0 && errors < LIVES;
    }

    private int used(Integer userId, Integer levelId, LocalDate day) {
        List<Integer> rows = jdbc.queryForList(
                "select attempts from ta_quick_attempts where user_id = ? and level_id = ? and day = ?",
                Integer.class, userId, levelId, day);
        return rows.isEmpty() ? 0 : Math.min(MAX_PER_DAY, rows.get(0));
    }

    private void requireAccess(Integer userId, Integer levelId) {
        if (!learning.isLevelAccessible(userId, levelId)) {
            throw new ResponseStatusException(HttpStatus.FORBIDDEN, "Este nivel todavía está bloqueado");
        }
    }

    private static Map<String, Object> body(int remaining, boolean bonusEarned) {
        return Map.of("remaining", Math.max(0, remaining), "max", MAX_PER_DAY, "exercises", EXERCISES, "lives", LIVES,
                "bonusEarned", bonusEarned);
    }
}
