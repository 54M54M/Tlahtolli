package com.tlahtolli.api.dto.response;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.LocalDateTime;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

import com.tlahtolli.api.entity.UserEnergy;

/** Segundos para el siguiente punto de energía. */
class EnergyResponseTest {

    private static final LocalDateTime NOW = LocalDateTime.of(2026, 12, 10, 12, 0);

    private static UserEnergy energy(int current, LocalDateTime last) {
        UserEnergy e = new UserEnergy();
        e.setCurrentEnergy((short) current);
        e.setMaxEnergy((short) 15);
        e.setLastUpdate(last);
        return e;
    }

    @Test
    @DisplayName("faltan 20 min menos lo que ya pasó")
    void nextPoint() {
        assertThat(EnergyResponse.nextPointSeconds(energy(3, NOW.minusMinutes(5)), NOW)).isEqualTo(15 * 60);
        assertThat(EnergyResponse.nextPointSeconds(energy(3, NOW), NOW)).isEqualTo(20 * 60);
    }

    @Test
    @DisplayName("llena: 0")
    void full() {
        assertThat(EnergyResponse.nextPointSeconds(energy(15, NOW.minusMinutes(5)), NOW)).isZero();
    }
}
