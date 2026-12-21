package com.tlahtolli.api.util;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;

class UiLangTest {

    @Test
    void normaliza() {
        assertThat(UiLang.of("en")).isEqualTo("en");
        assertThat(UiLang.of("EN-us")).isEqualTo("en");
        assertThat(UiLang.of("es")).isEqualTo("es");
        assertThat(UiLang.of(null)).isEqualTo("es");
        assertThat(UiLang.of("fr")).isEqualTo("es");
        assertThat(UiLang.isEn("en")).isTrue();
        assertThat(UiLang.of("pt")).isEqualTo("pt");
        assertThat(UiLang.of("pt-BR")).isEqualTo("pt");
        assertThat(UiLang.isPt("PT")).isTrue();
        assertThat(UiLang.isEn("pt")).isFalse();
    }
}
