package com.tlahtolli.api.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.anyInt;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

import java.sql.Date;
import java.time.LocalDate;
import java.util.List;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

import com.tlahtolli.api.entity.User;
import com.tlahtolli.api.repository.UserRepository;
import com.tlahtolli.api.support.FakeJdbc;

/** Chimalli: recarga semanal y protección de la racha. */
class ChimalliServiceTest {

    private static final LocalDate THU = LocalDate.of(2026, 12, 10);   // jueves

    private FakeJdbc jdbc;
    private ChimalliService service;

    @BeforeEach
    void setUp() {
        jdbc = new FakeJdbc();
        AppSettings settings = mock(AppSettings.class);
        when(settings.getInt(anyString(), anyInt())).thenAnswer(inv -> inv.getArgument(1));
        service = new ChimalliService(jdbc, new TominService(jdbc, settings), new StudyStreakService(jdbc),
                mock(UserRepository.class));
    }

    private static User user(int streak, LocalDate last) {
        User u = new User();
        u.setId(7);
        u.setStreak((short) streak);
        u.setLastStudyDate(last);
        return u;
    }

    @Test
    @DisplayName("lunes de la semana y siguiente recarga")
    void weeks() {
        assertThat(ChimalliService.monday(THU)).isEqualTo(LocalDate.of(2026, 12, 7));
        assertThat(ChimalliService.monday(LocalDate.of(2026, 12, 7))).isEqualTo(LocalDate.of(2026, 12, 7));
        assertThat(ChimalliService.nextFree(THU)).isEqualTo(LocalDate.of(2026, 12, 14));
    }

    @Test
    @DisplayName("días sin estudiar entre la racha y hoy (sin contar hoy)")
    void missed() {
        assertThat(ChimalliService.missedDays(THU.minusDays(1), 5, THU)).isEmpty();           // estudió ayer
        assertThat(ChimalliService.missedDays(THU, 5, THU)).isEmpty();                        // estudió hoy
        assertThat(ChimalliService.missedDays(THU.minusDays(3), 5, THU))
                .containsExactly(THU.minusDays(2), THU.minusDays(1));
        assertThat(ChimalliService.missedDays(THU.minusDays(3), 0, THU)).isEmpty();           // sin racha
    }

    @Test
    @DisplayName("con chimalli suficientes: cuida los días y la racha sigue igual (no suma)")
    void protects() {
        jdbc.on("order by study_date desc", List.of(Date.valueOf(THU.minusDays(3)), Date.valueOf(THU.minusDays(4))));
        jdbc.on("order by freeze_date desc", List.of(Date.valueOf(THU.minusDays(1)), Date.valueOf(THU.minusDays(2))));
        User u = user(2, THU.minusDays(3));
        List<LocalDate> cared = service.protect(u, THU);
        assertThat(cared).containsExactly(THU.minusDays(2), THU.minusDays(1));
        assertThat(jdbc.calls("insert into ta_streak_freezes")).hasSize(2);
        // La racha sigue, pero no suma: los días cuidados no cuentan
        assertThat(u.getStreak()).isEqualTo((short) 2);
        assertThat(u.getLastStudyDate()).isEqualTo(THU.minusDays(1));
        assertThat(u.currentStreak(THU)).isEqualTo((short) 2);
    }

    @Test
    @DisplayName("si no alcanzan los chimalli no gasta ninguno y la racha se apaga")
    void notEnough() {
        jdbc.on("update ta_user_wallet set chimalli = chimalli -", 0);
        User u = user(5, THU.minusDays(2));
        assertThat(service.protect(u, THU)).isEmpty();
        assertThat(jdbc.calls("insert into ta_streak_freezes")).isEmpty();
        assertThat(u.currentStreak(THU)).isZero();
    }

    @Test
    @DisplayName("más de 2 días sin estudiar: ni lo intenta")
    void tooManyDays() {
        User u = user(5, THU.minusDays(4));
        assertThat(service.protect(u, THU)).isEmpty();
        assertThat(jdbc.calls("ta_user_wallet")).isEmpty();
    }

    @Test
    @DisplayName("racha al día: no consulta la base")
    void upToDate() {
        assertThat(service.protect(user(5, THU.minusDays(1)), THU)).isEmpty();
        assertThat(jdbc.calls).isEmpty();
    }
}
