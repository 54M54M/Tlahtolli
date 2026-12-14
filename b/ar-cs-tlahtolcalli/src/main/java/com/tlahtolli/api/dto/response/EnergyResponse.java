package com.tlahtolli.api.dto.response;

import java.time.LocalDateTime;
import java.time.temporal.ChronoUnit;

import com.tlahtolli.api.entity.UserEnergy;
import com.tlahtolli.api.service.EnergyService;

/**
 * Energía del usuario. nextPointSeconds: segundos para el siguiente punto (0 si está llena); lo calcula el servidor
 * porque last_update está en la hora del servidor (UTC en Render) y el teléfono no sabría compararla.
 */
public record EnergyResponse(
        Integer userId,
        int currentEnergy,
        int maxEnergy,
        int streakCount,
        int nextPointSeconds
) {
    public static EnergyResponse from(UserEnergy e) {
        return new EnergyResponse(
                e.getUserId(),
                e.getCurrentEnergy(),
                e.getMaxEnergy(),
                e.getStreakCount(),
                nextPointSeconds(e, LocalDateTime.now())
        );
    }

    static int nextPointSeconds(UserEnergy e, LocalDateTime now) {
        if (e.getCurrentEnergy() >= e.getMaxEnergy() || e.getLastUpdate() == null) return 0;
        int cycle = EnergyService.RECOVERY_MINUTES * 60;
        long passed = Math.max(0, ChronoUnit.SECONDS.between(e.getLastUpdate(), now));
        return (int) (cycle - passed % cycle);
    }
}
