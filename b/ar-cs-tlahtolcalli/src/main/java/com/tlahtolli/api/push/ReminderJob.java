package com.tlahtolli.api.push;

import java.time.DateTimeException;
import java.time.Duration;
import java.time.Instant;
import java.time.LocalDate;
import java.time.LocalTime;
import java.time.ZoneId;
import java.time.ZonedDateTime;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.ArrayList;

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
 * Cada 10 minutos revisa a quién le toca un recordatorio. Mientras ese día no haya estudiado (en ningún idioma)
 * recibe hasta 3 avisos: 9:00, 15:00 y 20:00 (hora local de su dispositivo), nunca antes de las 7:00 ni después de
 * las 22:00. Si el servidor estaba dormido a la hora, el aviso sale al despertar, con al menos 2 h entre uno y otro.
 * En cuanto termina una lección ese día, ya no recibe más.
 *
 * Preferencias de la cuenta (Ajustes → Notificaciones): con el recordatorio apagado no recibe ninguno; con una hora
 * elegida (remind_hour) recibe uno solo a esa hora en vez de los 3.
 */
@Component
public class ReminderJob {

    private static final Logger log = LoggerFactory.getLogger(ReminderJob.class);

    /** Horario permitido (hora local). */
    public static final LocalTime FIRST = LocalTime.of(7, 0);
    public static final LocalTime LAST = LocalTime.of(22, 0);
    /** Horas de los avisos del día. */
    static final List<LocalTime> SLOTS = List.of(LocalTime.of(9, 0), LocalTime.of(15, 0), LocalTime.of(20, 0));
    /** Separación mínima entre dos avisos (cuando uno salió tarde porque el servidor dormía). */
    static final Duration MIN_GAP = Duration.ofHours(2);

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
        // Primer filtro sin leer usuarios: dentro del horario y sin aviso en esta hora
        List<PushSubscription> candidates = new ArrayList<>();
        for (PushSubscription s : subs.findAll())
            if (due(s, ZonedDateTime.now(zone(s.getTimeZone())), ALL_HOURS)) candidates.add(s);
        if (candidates.isEmpty()) return;
        // Sus dueños, en una sola consulta: preferencias de avisos y último día estudiado
        Map<Integer, User> owners = new HashMap<>();
        users.findAllById(candidates.stream().map(PushSubscription::getUserId).distinct().toList())
                .forEach(u -> owners.put(u.getId(), u));
        int sent = 0;
        for (PushSubscription s : candidates) {
            ZonedDateTime now = ZonedDateTime.now(zone(s.getTimeZone()));
            User u = owners.get(s.getUserId());
            if (u == null || !u.isNotifyReminder()) continue;            // apagó el recordatorio
            if (!due(s, now, slots(u.getRemindHour()))) continue;         // sus horas (las 3 automáticas o la elegida)
            LocalDate studied = u.getLastStudyDate();
            LocalDate today = now.toLocalDate();
            if (studied != null && !studied.isBefore(today)) continue;   // ya estudió hoy

            switch (push.send(s.getEndpoint())) {
                case SENT -> {
                    s.setLastSent(today);
                    s.setLastSentAt(now.toInstant());
                    subs.save(s);
                    sent++;
                }
                case GONE -> subs.delete(s);                         // desinstaló o quitó el permiso
                case FAILED -> { /* se reintenta en la siguiente vuelta */ }
            }
        }
        if (sent > 0) log.info("Recordatorios enviados: {}", sent);
    }

    /** Horas de aviso: la elegida (una sola) o las 3 automáticas. */
    static List<LocalTime> slots(Short remindHour) {
        if (remindHour == null || remindHour < FIRST.getHour() || remindHour >= LAST.getHour()) return SLOTS;
        return List.of(LocalTime.of(remindHour, 0));
    }

    /** ¿Le toca ahora con las 3 horas automáticas? */
    static boolean due(PushSubscription s, ZonedDateTime now) {
        return due(s, now, SLOTS);
    }

    /** Cualquier hora en punto del horario permitido (primer filtro, antes de saber qué hora eligió cada quien). */
    static final List<LocalTime> ALL_HOURS = java.util.stream.IntStream
            .range(FIRST.getHour(), LAST.getHour()).mapToObj(h -> LocalTime.of(h, 0)).toList();

    /** ¿Le toca ahora? Ya pasó una de las horas del día, el aviso de esa hora no ha salido y van 2 h del anterior. */
    static boolean due(PushSubscription s, ZonedDateTime now, List<LocalTime> slots) {
        LocalTime t = now.toLocalTime();
        if (t.isBefore(FIRST) || !t.isBefore(LAST)) return false;
        LocalTime slot = null;
        for (LocalTime x : slots) if (!t.isBefore(x)) slot = x;
        if (slot == null) return false;                                   // antes del primer aviso
        Instant last = s.getLastSentAt();
        if (last == null) return true;
        if (!last.isBefore(now.with(slot).toInstant())) return false;    // el de esta hora ya salió
        return Duration.between(last, now.toInstant()).compareTo(MIN_GAP) >= 0;
    }

    /** Hora dentro del horario permitido (remind_at ya no decide los avisos; se guarda por compatibilidad). */
    public static LocalTime clamp(LocalTime at) {
        if (at == null) return SLOTS.get(SLOTS.size() - 1);
        if (at.isBefore(FIRST)) return FIRST;
        return at.isBefore(LAST) ? at : LAST.minusHours(1);
    }

    static ZoneId zone(String id) {
        try {
            return id == null || id.isBlank() ? AppTime.zone() : ZoneId.of(id);
        } catch (DateTimeException e) {
            return AppTime.zone();
        }
    }
}
