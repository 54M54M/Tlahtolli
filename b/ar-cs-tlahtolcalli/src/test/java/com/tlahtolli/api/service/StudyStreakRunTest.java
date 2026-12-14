package com.tlahtolli.api.service;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.LocalDate;
import java.util.List;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

/** Largo de la racha: días estudiados seguidos; los cuidados por un chimalli la unen pero no suman. */
class StudyStreakRunTest {

    private static final LocalDate D = LocalDate.of(2026, 12, 10);

    @Test
    @DisplayName("cuenta los días seguidos desde el más reciente")
    void run() {
        StudyStreakService.Run r = StudyStreakService.runOf(List.of(D, D.minusDays(1), D.minusDays(2), D.minusDays(4)), List.of());
        assertThat(r.length()).isEqualTo(3);
        assertThat(r.lastDay()).isEqualTo(D);
        assertThat(r.firstDay()).isEqualTo(D.minusDays(2));
    }

    @Test
    @DisplayName("3 días de racha y uno cuidado: sigue en 3")
    void frozenDoesNotAdd() {
        StudyStreakService.Run r = StudyStreakService.runOf(
                List.of(D.minusDays(2), D.minusDays(3), D.minusDays(4)), List.of(D.minusDays(1)));
        assertThat(r.length()).isEqualTo(3);
        assertThat(r.lastDay()).isEqualTo(D.minusDays(1));     // la racha sigue viva hoy
        assertThat(r.firstDay()).isEqualTo(D.minusDays(4));
    }

    @Test
    @DisplayName("un día cuidado une dos tramos estudiados")
    void frozenJoins() {
        StudyStreakService.Run r = StudyStreakService.runOf(List.of(D, D.minusDays(2)), List.of(D.minusDays(1)));
        assertThat(r.length()).isEqualTo(2);
    }

    @Test
    @DisplayName("sin días: racha 0")
    void empty() {
        assertThat(StudyStreakService.runOf(List.of(), List.of()).length()).isZero();
    }
}
