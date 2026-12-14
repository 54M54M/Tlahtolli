package com.tlahtolli.api.controller;

import java.time.LocalDate;
import java.util.List;
import java.util.Map;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import com.tlahtolli.api.security.CurrentUser;
import com.tlahtolli.api.service.StudyStreakService;
import com.tlahtolli.api.util.AppTime;

/** Días estudiados (y cuidados por un chimalli) recientes del usuario del token (semana de la racha en Estadísticas y al terminar una lección). */
@RestController
@RequestMapping("/api/streak")
public class StreakController {

    private final StudyStreakService streaks;

    public StreakController(StudyStreakService streaks) {
        this.streaks = streaks;
    }

    /**
     * Últimos {@code days} días (máx. 62), en cualquier idioma:
     * { today, days: ["2026-11-29", …], frozen: [días que cuidó un chimalli] }.
     */
    @GetMapping("/days")
    public Map<String, Object> days(@RequestParam(defaultValue = "14") int days) {
        int n = Math.max(1, Math.min(days, 62));
        LocalDate today = AppTime.today();
        Integer userId = CurrentUser.get().userId();
        LocalDate from = today.minusDays(n - 1);
        List<String> list = streaks.daysSince(userId, from).stream().map(LocalDate::toString).toList();
        List<String> frozen = streaks.freezesSince(userId, from).stream().map(LocalDate::toString).toList();
        return Map.of("today", today.toString(), "days", list, "frozen", frozen);
    }
}
