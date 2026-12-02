package com.tlahtolli.api.push;

import java.time.DateTimeException;
import java.time.LocalDate;
import java.time.LocalTime;
import java.time.ZoneId;
import java.time.ZonedDateTime;
import java.util.HashMap;
import java.util.Map;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

import com.tlahtolli.api.entity.PushSubscription;
import com.tlahtolli.api.entity.User;
import com.tlahtolli.api.repository.PushSubscriptionRepository;
import com.tlahtolli.api.repository.UserRepository;
import com.tlahtolli.api.util.AppTime;

/**
 * Cada 10 minutos revisa a quién le toca el recordatorio: ya pasó su hora local (con 3 h de margen por si el
 * servidor estaba dormido), hoy no ha estudiado y hoy no se le ha mandado. Máximo uno al día por dispositivo.
 */
@Component
public class ReminderJob {

    private static final Logger log = LoggerFactory.getLogger(ReminderJob.class);
    static final int WINDOW_MINUTES = 180;

    private final PushSubscriptionRepository subs;
    private final UserRepository users;
    private final WebPushService push;

    public ReminderJob(PushSubscriptionRepository subs, UserRepository users, WebPushService push) {
        this.subs = subs;
        this.users = users;
        this.push = push;
    }

    @Scheduled(cron = "0 */10 * * * *")
    public void run() {
        if (!push.enabled()) return;
        Map<Integer, LocalDate> lastStudy = new HashMap<>();
        int sent = 0;
        for (PushSubscription s : subs.findAll()) {
            ZonedDateTime now = ZonedDateTime.now(zone(s.getTimeZone()));
            if (!due(s, now)) continue;
            LocalDate studied = lastStudy.computeIfAbsent(s.getUserId(),
                    id -> users.findById(id).map(User::getLastStudyDate).orElse(null));
            LocalDate today = now.toLocalDate();
            if (studied != null && !studied.isBefore(today)) continue;   // ya estudió hoy

            switch (push.send(s.getEndpoint())) {
                case SENT -> { s.setLastSent(today); subs.save(s); sent++; }
                case GONE -> subs.delete(s);                         // desinstaló o quitó el permiso
                case FAILED -> { /* se reintenta en la siguiente vuelta */ }
            }
        }
        if (sent > 0) log.info("Recordatorios enviados: {}", sent);
    }

    /** ¿Le toca ahora? Dentro de [hora, hora + 3 h) y hoy no se le ha mandado. */
    static boolean due(PushSubscription s, ZonedDateTime now) {
        LocalDate today = now.toLocalDate();
        if (today.equals(s.getLastSent())) return false;
        LocalTime at = s.getRemindAt() != null ? s.getRemindAt() : LocalTime.of(19, 0);
        LocalTime t = now.toLocalTime();
        if (t.isBefore(at)) return false;
        return t.isBefore(at.plusMinutes(WINDOW_MINUTES)) || at.plusMinutes(WINDOW_MINUTES).isBefore(at);
    }

    static ZoneId zone(String id) {
        try {
            return id == null || id.isBlank() ? AppTime.zone() : ZoneId.of(id);
        } catch (DateTimeException e) {
            return AppTime.zone();
        }
    }
}
