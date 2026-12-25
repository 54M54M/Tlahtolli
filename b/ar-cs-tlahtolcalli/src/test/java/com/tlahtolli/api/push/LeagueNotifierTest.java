package com.tlahtolli.api.push;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

/** Textos de los avisos de la tabla de la semana (LeagueNotifier). */
class LeagueNotifierTest {

    @Test
    @DisplayName("felicitación del podio y del 4.º y 5.º lugar")
    void top() {
        assertThat(LeagueNotifier.text("top", 1, 0, "es")).isEqualTo("¡Felicidades! Quedaste en 1.er lugar de tu tabla de la semana 🥇");
        assertThat(LeagueNotifier.text("top", 2, 0, "es")).isEqualTo("¡Felicidades! Quedaste en 2.º lugar de tu tabla de la semana 🥈");
        assertThat(LeagueNotifier.text("top", 4, 0, "es")).isEqualTo("¡Felicidades! Quedaste en 4.º lugar esta semana. ¡Ya casi llegas al podio!");
        assertThat(LeagueNotifier.text("top", 3, 0, "en")).isEqualTo("Congratulations! You finished 3rd in your weekly table 🥉");
        assertThat(LeagueNotifier.text("top", 2, 0, "pt")).startsWith("Parabéns! Você ficou em 2º lugar");
    }

    @Test
    @DisplayName("los dos mensajes de ánimo")
    void bottom() {
        assertThat(LeagueNotifier.text("bottom", 12, 0, "es")).startsWith("Esta semana no te fue tan bien… ¡pero no te desanimes!");
        assertThat(LeagueNotifier.text("bottom", 12, 1, "es")).startsWith("Esta semana no te fue tan bien… y no pasa nada.");
    }

    @Test
    @DisplayName("ordinales")
    void ordinals() {
        assertThat(LeagueNotifier.ordinalEs(1)).isEqualTo("1.er");
        assertThat(LeagueNotifier.ordinalEs(3)).isEqualTo("3.er");
        assertThat(LeagueNotifier.ordinalEs(5)).isEqualTo("5.º");
        assertThat(LeagueNotifier.ordinalEn(1)).isEqualTo("1st");
        assertThat(LeagueNotifier.ordinalEn(12)).isEqualTo("12th");
        assertThat(LeagueNotifier.ordinalEn(22)).isEqualTo("22nd");
    }
}
