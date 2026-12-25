package com.tlahtolli.api.push;

import java.time.DayOfWeek;
import java.time.LocalDate;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

import com.tlahtolli.api.service.LeagueService;
import com.tlahtolli.api.util.AppTime;

/**
 * Tabla de la semana: cada hora de 9:00 a 21:00 (CDMX) revisa si ya se armó la semana y si ya salieron los avisos de
 * la anterior. Una vez hecho, ya no consulta la base hasta la semana siguiente (lo recuerda en memoria), así que Neon
 * solo despierta por esto una vez a la semana. Si el servidor dormía el lunes a las 9, lo hace en la primera vuelta
 * en que esté despierto; los avisos solo salen lunes o martes (después ya no tienen caso).
 */
@Component
public class LeagueJob {

    private static final Logger LOGGER = LoggerFactory.getLogger(LeagueJob.class);

    private final LeagueService league;
    private final LeagueNotifier notifier;
    private volatile LocalDate done;

    public LeagueJob(LeagueService league, LeagueNotifier notifier) {
        this.league = league;
        this.notifier = notifier;
    }

    @Scheduled(cron = "0 0 9-21 * * *", zone = "America/Mexico_City")
    public void run() {
        LocalDate today = AppTime.today();
        LocalDate week = LeagueService.monday(today);
        if (week.equals(done)) return;
        try {
            league.ensureWeek(week);
            var results = league.takeResultsToNotify(week.minusWeeks(1));
            if (!results.isEmpty() && today.getDayOfWeek().getValue() <= DayOfWeek.TUESDAY.getValue()) notifier.send(results);
            done = week;
        } catch (Exception e) {
            LOGGER.warn("[tabla] no se pudo revisar la tabla de la semana: {}", e.getMessage());
        }
    }
}
