package com.tlahtolli.api.service;

import java.sql.Date;
import java.time.LocalDate;
import java.util.List;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;

/**
 * Días de estudio y rachas (ta_study_days: una fila por usuario, idioma y día con al menos una lección).
 *
 *   Racha actual (ta_users.streak + last_study_date): días seguidos, en cualquier idioma, que terminan en el último
 *   día estudiado. Al leerla, si ese día no es hoy ni ayer, vale 0 (User.currentStreak).
 *   Días estudiados y mejor racha (ta_user_stats): por idioma.
 *
 * Se recalcula desde ta_study_days en cada lección (pocos cientos de filas por usuario), así una lección enviada
 * tarde (hecha sin conexión) cuenta en su día real y el conteo se corrige solo.
 *
 * Chimalli (ta_streak_freezes, ver ChimalliService): un día que no se estudió pero lo cuidó un protector mantiene la
 * racha (no la rompe) pero no suma: con 3 días y un día cuidado, la racha sigue en 3. No cuenta en días estudiados ni
 * en la mejor racha por idioma.
 */
@Service
public class StudyStreakService {

    /**
     * Racha: días estudiados (length), el último día que cuenta (lastDay: estudiado o cuidado) y el primero (firstDay).
     * Un día cuidado por un chimalli mantiene la racha pero no la hace crecer.
     */
    public record Run(int length, LocalDate lastDay, LocalDate firstDay) {}

    private final JdbcTemplate jdbc;

    public StudyStreakService(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    /** Marca el día como estudiado en ese idioma (si ya estaba, no hace nada). */
    public void markDay(Integer userId, Integer languageId, LocalDate day) {
        jdbc.update("insert into ta_study_days (user_id, language_id, study_date) values (?, ?, ?) on conflict do nothing",
                userId, languageId, Date.valueOf(day));
    }

    /** Días estudiados (cualquier idioma) desde {@code from} inclusive, en orden. Para la semana de la racha. */
    public java.util.List<LocalDate> daysSince(Integer userId, LocalDate from) {
        return jdbc.queryForList(
                "select distinct study_date from ta_study_days where user_id = ? and study_date >= ? order by study_date",
                Date.class, userId, Date.valueOf(from)).stream().map(Date::toLocalDate).toList();
    }

    public int daysStudied(Integer userId, Integer languageId) {
        Integer n = jdbc.queryForObject("select count(1) from ta_study_days where user_id = ? and language_id = ?",
                Integer.class, userId, languageId);
        return n == null ? 0 : n;
    }

    /** Mejor racha en ese idioma. */
    public int bestRun(Integer userId, Integer languageId) {
        List<LocalDate> days = jdbc.queryForList(
                "select study_date from ta_study_days where user_id = ? and language_id = ? order by study_date",
                Date.class, userId, languageId).stream().map(Date::toLocalDate).toList();
        int best = 0, run = 0;
        LocalDate prev = null;
        for (LocalDate d : days) {
            run = prev != null && d.equals(prev.plusDays(1)) ? run + 1 : 1;
            best = Math.max(best, run);
            prev = d;
        }
        return best;
    }

    /** Días cuidados por un chimalli desde {@code from} inclusive, en orden. */
    public List<LocalDate> freezesSince(Integer userId, LocalDate from) {
        return jdbc.queryForList(
                "select freeze_date from ta_streak_freezes where user_id = ? and freeze_date >= ? order by freeze_date",
                Date.class, userId, Date.valueOf(from)).stream().map(Date::toLocalDate).toList();
    }

    /** Marca días como cuidados por un chimalli (si ya estaban, no hace nada). */
    public void addFreezes(Integer userId, List<LocalDate> days) {
        for (LocalDate d : days)
            jdbc.update("insert into ta_streak_freezes (user_id, freeze_date) values (?, ?) on conflict do nothing",
                    userId, Date.valueOf(d));
    }

    /**
     * Racha que termina en el último día que cuenta (estudiado en cualquier idioma o cuidado por un chimalli).
     * Solo los días estudiados suman; los cuidados solo unen la racha.
     */
    public Run currentRun(Integer userId) {
        List<LocalDate> studied = jdbc.queryForList(
                "select distinct study_date from ta_study_days where user_id = ? order by study_date desc limit 400",
                Date.class, userId).stream().map(Date::toLocalDate).toList();
        List<LocalDate> frozen = jdbc.queryForList(
                "select freeze_date from ta_streak_freezes where user_id = ? order by freeze_date desc limit 400",
                Date.class, userId).stream().map(Date::toLocalDate).toList();
        return runOf(studied, frozen);
    }

    /** Racha al inicio de la lista: días seguidos (estudiados o cuidados); el largo cuenta solo los estudiados. */
    static Run runOf(List<LocalDate> studied, java.util.Collection<LocalDate> frozen) {
        java.util.TreeSet<LocalDate> all = new java.util.TreeSet<>(java.util.Comparator.reverseOrder());
        all.addAll(studied);
        all.addAll(frozen);
        if (all.isEmpty()) return new Run(0, null, null);
        java.util.Set<LocalDate> isStudied = new java.util.HashSet<>(studied);
        int length = 0;
        LocalDate prev = null, first = null;
        for (LocalDate d : all) {
            if (prev != null && !d.equals(prev.minusDays(1))) break;
            if (isStudied.contains(d)) length++;
            first = d;
            prev = d;
        }
        return new Run(length, all.first(), first);
    }
}
