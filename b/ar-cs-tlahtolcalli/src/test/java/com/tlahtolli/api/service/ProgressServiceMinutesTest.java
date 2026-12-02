package com.tlahtolli.api.service;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;

/** Minutos de estudio del logro "Estudiante comprometido". */
class ProgressServiceMinutesTest {

    @ParameterizedTest(name = "{0} s (tope {1}) → {2} min")
    @CsvSource({
            "0,     1200, 0",
            "29,    1200, 0",
            "30,    1200, 1",
            "89,    1200, 1",
            "90,    1200, 2",
            "-50,   1200, 0",    // reloj del dispositivo raro
            "99999, 1200, 20",   // lección olvidada en otra pestaña
            "99999, 3600, 60",
    })
    void studyMinutes(int seconds, int max, int expected) {
        assertThat(ProgressService.studyMinutes(seconds, max)).isEqualTo(expected);
    }
}
