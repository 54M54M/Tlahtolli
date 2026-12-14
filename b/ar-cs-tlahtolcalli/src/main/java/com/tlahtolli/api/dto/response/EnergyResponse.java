package com.tlahtolli.api.dto.response;

import java.time.LocalDateTime;
import java.time.temporal.ChronoUnit;

import com.tlahtolli.api.entity.UserEnergy;
import com.tlahtolli.api.service.EnergyService;

/**
 * Energía del usuario. nextPointSeconds: segundos para el siguiente punto (0 si está llena); lo calcula el servidor
 * porque last_update está en la hora del servidor (UTC en Render) y el teléfono no sabría compararla.
 * recoveryMinutes: minutos por punto (menos con Support); unlimited: energía ilimitada (Plus).
 */
public record EnergyResponse(
        Integer userId,
        int currentEnergy,
        int maxEnergy,
        int streakCount,
        int nextPointSeconds,
        int recoveryMinutes,
        boolean unlimited
) {
    public static EnergyResponse from(UserEnergy e) {
        return from(e, EnergyService.RECOVERY_MINUTES, false);
    }

    public static EnergyResponse from(UserEnergy e, int recoveryMinutes, boolean unlimited) {
        return new EnergyResponse(
                e.getUserId(),
                e.getCurrentEnergy(),
                e.getMaxEnergy(),
                e.getStreakCount(),
                unlimited ? 0 : nextPointSeconds(e, LocalDateTime.now(), recoveryMinutes),
                recoveryMinutes,
                unlimited
        );
    }

    static int nextPointSeconds(UserEnergy e, LocalDateTime now) {
        return nextPointSeconds(e, now, EnergyService.RECOVERY_MINUTES);
    }

    static int nextPointSeconds(UserEnergy e, LocalDateTime now, int recoveryMinutes) {
        if (e.getCurrentEnergy() >= e.getMaxEnergy() || e.getLastUpdate() == null) return 0;
        int cycle = Math.max(1, recoveryMinutes) * 60;
        long passed = Math.max(0, ChronoUnit.SECONDS.between(e.getLastUpdate(), now));
        return (int) (cycle - passed % cycle);
    }
}
