package com.tlahtolli.api.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.lenient;
import static org.mockito.Mockito.when;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;
import java.util.Optional;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import com.tlahtolli.api.entity.UserEnergy;
import com.tlahtolli.api.repository.UserEnergyRepository;

@ExtendWith(MockitoExtension.class)
class EnergyServiceTest {

    @Mock
    private UserEnergyRepository repo;

    private EnergyService service;

    @BeforeEach
    void setUp() {
        service = new EnergyService(repo);
        // lenient: no todas las pruebas guardan (p. ej. setEnergy falla antes)
        lenient().when(repo.save(any(UserEnergy.class))).thenAnswer(inv -> inv.getArgument(0));
    }

    private UserEnergy energy(int current, int streak, LocalDateTime lastUpdate) {
        UserEnergy e = new UserEnergy();
        e.setUserId(1);
        e.setMaxEnergy((short) 15);
        e.setCurrentEnergy((short) current);
        e.setStreakCount((short) streak);
        e.setDailyUsage((short) 0);
        e.setLastUpdate(lastUpdate);
        return e;
    }

    @Test
    @DisplayName("usuario sin registro: se crea con 15 de energía")
    void createsDefault() {
        when(repo.findByUserId(1)).thenReturn(Optional.empty());
        UserEnergy e = service.getOrCreate(1);
        assertThat(e.getCurrentEnergy()).isEqualTo((short) 15);
        assertThat(e.getStreakCount()).isEqualTo((short) 0);
    }

    @Test
    @DisplayName("respuesta incorrecta: -1 y la racha vuelve a 0")
    void wrongAnswer() {
        when(repo.findByUserId(1)).thenReturn(Optional.of(energy(10, 4, LocalDateTime.now())));
        Map<String, Object> out = service.consume(1, false);
        assertThat(out).containsEntry("energyChange", -1).containsEntry("newEnergy", 9).containsEntry("streak", (short) 0);
    }

    @Test
    @DisplayName("respuesta correcta sin racha: -1 +1/+2")
    void rightAnswer() {
        when(repo.findByUserId(1)).thenReturn(Optional.of(energy(5, 0, LocalDateTime.now())));
        int change = (int) service.consume(1, true).get("energyChange");
        assertThat(change).isBetween(0, 1);
    }

    @Test
    @DisplayName("con racha de 3 o más se suma el bono de racha (+3/+4)")
    void streakBonus() {
        when(repo.findByUserId(1)).thenReturn(Optional.of(energy(0, 2, LocalDateTime.now())));
        int change = (int) service.consume(1, true).get("energyChange");
        assertThat(change).isBetween(3, 5);
    }

    @Test
    @DisplayName("la energía no pasa de 15 ni baja de 0")
    void clamped() {
        when(repo.findByUserId(1)).thenReturn(Optional.of(energy(15, 5, LocalDateTime.now())));
        assertThat(service.consume(1, true)).containsEntry("newEnergy", 15);

        when(repo.findByUserId(2)).thenReturn(Optional.of(energy(0, 0, LocalDateTime.now())));
        assertThat(service.consume(2, false)).containsEntry("newEnergy", 0);
    }

    @Test
    @DisplayName("sincronización sin conexión: aplica las respuestas en orden")
    void syncAppliesInOrder() {
        when(repo.findByUserId(1)).thenReturn(Optional.of(energy(10, 0, LocalDateTime.now())));
        UserEnergy e = service.sync(1, List.of(true, true, false));
        assertThat(e.getStreakCount()).isEqualTo((short) 0);
        assertThat(e.getDailyUsage()).isEqualTo((short) 3);
    }

    @Test
    @DisplayName("recupera 1 de energía cada 20 minutos")
    void passiveRecovery() {
        when(repo.findByUserId(1)).thenReturn(Optional.of(energy(5, 0, LocalDateTime.now().minusMinutes(65))));
        assertThat(service.getOrCreate(1).getCurrentEnergy()).isEqualTo((short) 8);
    }

    @Test
    @DisplayName("setEnergy no acepta más del máximo")
    void setEnergyAboveMax() {
        when(repo.findByUserId(1)).thenReturn(Optional.of(energy(5, 0, LocalDateTime.now())));
        assertThatThrownBy(() -> service.setEnergy(1, 20)).isInstanceOf(IllegalArgumentException.class);
    }
}
