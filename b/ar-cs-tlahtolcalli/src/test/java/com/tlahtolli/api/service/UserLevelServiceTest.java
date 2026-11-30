package com.tlahtolli.api.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;
import org.springframework.jdbc.core.JdbcTemplate;

import com.tlahtolli.api.entity.User;

class UserLevelServiceTest {

    @ParameterizedTest(name = "{0} XP, nivel guardado {1}, {2} por nivel → nivel {3}")
    @CsvSource({
            "0,    1, 600, 1",
            "599,  1, 600, 1",
            "600,  1, 600, 2",
            "2250, 4, 540, 5",   // la barra 540/540 del bug: con 540 por nivel ya es nivel 5
            "100,  6, 600, 6",   // nunca baja del nivel guardado
            "1000, 1, 0,   2",   // XP por nivel inválida → respaldo (540)
    })
    void displayLevel(int total, short stored, int perLevel, int expected) {
        assertThat(UserLevelService.displayLevel(total, stored, perLevel)).isEqualTo((short) expected);
    }

    @Test
    @DisplayName("displayLevel con nulos: nivel 1")
    void displayLevelNulls() {
        assertThat(UserLevelService.displayLevel(null, null, 600)).isEqualTo((short) 1);
    }

    @ParameterizedTest(name = "{0} XP en nivel {1} → {3} en la barra")
    @CsvSource({
            "450,  1, 600, 450",
            "2250, 4, 600, 450",
            "2250, 5, 540, 90",
            "100,  6, 600, 0",     // nivel guardado mayor que la XP: barra vacía, no negativa
            "9999, 1, 600, 600",   // tope: barra llena
    })
    void xpInLevel(int total, short level, int perLevel, int expected) {
        assertThat(UserLevelService.xpInLevel(total, level, perLevel)).isEqualTo(expected);
    }

    @Test
    @DisplayName("apply sube el nivel con la XP por nivel de la base")
    void applyUsesDatabaseValue() {
        JdbcTemplate jdbc = mock(JdbcTemplate.class);
        when(jdbc.queryForObject(anyString(), eq(Integer.class))).thenReturn(500);
        UserLevelService service = new UserLevelService(jdbc);

        User user = new User();
        user.setTotalXp(1200);
        user.setUserLevel((short) 1);
        service.apply(user);

        assertThat(service.xpPerLevel()).isEqualTo(500);
        assertThat(user.getUserLevel()).isEqualTo((short) 3);
    }

    @Test
    @DisplayName("si la base falla se usa el respaldo")
    void fallbackWhenQueryFails() {
        JdbcTemplate jdbc = mock(JdbcTemplate.class);
        when(jdbc.queryForObject(anyString(), eq(Integer.class))).thenReturn(null);
        assertThat(new UserLevelService(jdbc).xpPerLevel()).isEqualTo(UserLevelService.FALLBACK_XP_PER_LEVEL);
    }
}
