package com.tlahtolli.api.service;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;

class QuickAttemptServiceTest {

    @Test
    void aprobadoConMenosDeTresErrores() {
        assertThat(QuickAttemptService.passed(8, 8)).isTrue();
        assertThat(QuickAttemptService.passed(6, 8)).isTrue();
        assertThat(QuickAttemptService.passed(5, 8)).isFalse();   // 3 errores = sin vidas
    }

    @Test
    void conEjerciciosDeEscribirSaltadosPideAlMenosLaMitadBien() {
        assertThat(QuickAttemptService.passed(4, 5)).isTrue();
        assertThat(QuickAttemptService.passed(3, 3)).isFalse();
        assertThat(QuickAttemptService.passed(0, 0)).isFalse();
    }
}
