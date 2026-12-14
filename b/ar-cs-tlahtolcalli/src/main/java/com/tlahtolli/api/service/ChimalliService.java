package com.tlahtolli.api.service;

import java.sql.Date;
import java.time.DayOfWeek;
import java.time.LocalDate;
import java.time.temporal.TemporalAdjusters;
import java.util.ArrayList;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.tlahtolli.api.entity.User;
import com.tlahtolli.api.repository.UserRepository;
import com.tlahtolli.api.util.AppTime;

/**
 * Chimalli: protector de racha. Se guardan hasta 2; cada lunes llega uno gratis y se compran en el Tianquiz.
 *
 * Todo se calcula al momento, sin tareas programadas (Neon no debe despertar solo):
 *   · la recarga semanal, cuando se lee la cartera (Tianquiz) o se usa un chimalli
 *   · el uso, al abrir la app (GET /api/users/{id} del propio usuario) o al terminar una lección: si entre el último
 *     día de la racha y hoy hay días sin estudiar y alcanzan los chimalli, cada uno cuida un día (ta_streak_freezes)
 *     y la racha sigue, sin sumar (con 3 días y un día cuidado sigue en 3). Si no alcanzan, no se gasta ninguno y la
 *     racha se apaga como siempre.
 */
@Service
public class ChimalliService {

    private static final Logger LOGGER = LoggerFactory.getLogger(ChimalliService.class);

    public static final int MAX = 2;

    private final JdbcTemplate jdbc;
    private final TominService tomin;
    private final StudyStreakService streaks;
    private final UserRepository users;

    public ChimalliService(JdbcTemplate jdbc, TominService tomin, StudyStreakService streaks, UserRepository users) {
        this.jdbc = jdbc;
        this.tomin = tomin;
        this.streaks = streaks;
        this.users = users;
    }

    /** Lunes de la semana de {@code day} (la recarga gratis es una por semana, de lunes a domingo). */
    static LocalDate monday(LocalDate day) {
        return day.with(TemporalAdjusters.previousOrSame(DayOfWeek.MONDAY));
    }

    /** Próximo lunes después de {@code day} (cuándo llega el siguiente gratis). */
    public static LocalDate nextFree(LocalDate day) {
        return monday(day).plusWeeks(1);
    }

    /** Recarga gratis de la semana (una sola vez por semana; no pasa de MAX). */
    public void refill(Integer userId, LocalDate today) {
        tomin.ensureWallet(userId);
        LocalDate mon = monday(today);
        jdbc.update("""
                update ta_user_wallet set chimalli = least(?, chimalli + 1), chimalli_week = ?, updated_at = now()
                where user_id = ? and (chimalli_week is null or chimalli_week < ?)
                """, MAX, Date.valueOf(mon), userId, Date.valueOf(mon));
    }

    /** Días sin estudiar entre el último día de la racha y hoy (sin contar hoy). Vacío si la racha está al día. */
    static List<LocalDate> missedDays(LocalDate lastDay, int streak, LocalDate today) {
        List<LocalDate> out = new ArrayList<>();
        if (lastDay == null || streak <= 0) return out;
        for (LocalDate d = lastDay.plusDays(1); d.isBefore(today); d = d.plusDays(1)) out.add(d);
        return out;
    }

    /**
     * Usa chimalli para los días sin estudiar, si alcanzan. Cambia streak y lastStudyDate del usuario (quien llama lo guarda).
     * @return días que cuidó (vacío si no hizo falta o no alcanzaron)
     */
    public List<LocalDate> protect(User u, LocalDate today) {
        List<LocalDate> missed = missedDays(u.getLastStudyDate(), u.getStreak() == null ? 0 : u.getStreak(), today);
        if (missed.isEmpty() || missed.size() > MAX) return List.of();
        Integer userId = u.getId();
        refill(userId, today);
        int n = jdbc.update("""
                update ta_user_wallet set chimalli = chimalli - ?, updated_at = now() where user_id = ? and chimalli >= ?
                """, missed.size(), userId, missed.size());
        if (n == 0) return List.of();
        streaks.addFreezes(userId, missed);
        StudyStreakService.Run run = streaks.currentRun(userId);
        u.setStreak((short) Math.min(Short.MAX_VALUE, run.length()));
        u.setLastStudyDate(run.lastDay());
        LOGGER.info("[chimalli] userId={} cuidó la racha {} día(s): {} (racha {})", userId, missed.size(), missed, run.length());
        return missed;
    }

    /** Al abrir la app: si hace falta, usa chimalli y guarda al usuario. */
    @Transactional
    public void guard(User u) {
        if (!protect(u, AppTime.today()).isEmpty()) users.save(u);
    }
}
