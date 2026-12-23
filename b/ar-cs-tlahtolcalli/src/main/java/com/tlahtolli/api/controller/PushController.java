package com.tlahtolli.api.controller;

import java.time.LocalTime;
import java.time.ZoneId;
import java.time.format.DateTimeParseException;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

import com.tlahtolli.api.entity.PushSubscription;
import com.tlahtolli.api.entity.User;
import com.tlahtolli.api.push.ReminderJob;
import com.tlahtolli.api.push.ReminderSubscriptions;
import com.tlahtolli.api.repository.UserRepository;
import com.tlahtolli.api.push.WebPushService;
import com.tlahtolli.api.repository.PushSubscriptionRepository;
import com.tlahtolli.api.security.CurrentUser;
import com.tlahtolli.api.util.UiLang;

/** Recordatorio diario. Siempre usa el usuario del token. */
@RestController
@RequestMapping("/api/push")
public class PushController {

    public record Keys(String p256dh, String auth) {}
    public record SubscribeRequest(String endpoint, Keys keys, String remindAt, String timeZone) {}
    public record EndpointRequest(String endpoint) {}
    /** Preferencias de la cuenta: reminder (recordatorio diario), follows (seguidores), remindHour (7–21 o null = automático). */
    public record PrefsRequest(Boolean reminder, Boolean follows, Integer remindHour) {}

    private static final int MAX_DEVICES = 10;

    private final PushSubscriptionRepository subs;
    private final WebPushService push;
    private final UserRepository users;
    private final ReminderSubscriptions reminders;

    public PushController(PushSubscriptionRepository subs, WebPushService push, UserRepository users,
                          ReminderSubscriptions reminders) {
        this.subs = subs;
        this.push = push;
        this.users = users;
        this.reminders = reminders;
    }

    private Integer me() { return CurrentUser.get().userId(); }

    /** Llave pública VAPID; enabled=false si el servidor no tiene llaves (el front oculta la opción). */
    @GetMapping("/key")
    public Map<String, Object> key() {
        Map<String, Object> m = new HashMap<>();
        m.put("enabled", push.enabled());
        m.put("publicKey", push.publicKey());
        return m;
    }

    /**
     * Alta, o actualizar la hora (el front manda la hora local de la última lección). La hora se ajusta a 7:00–21:30.
     * Si el endpoint era de otra cuenta en el mismo navegador, pasa a esta.
     */
    @PostMapping("/subscribe")
    public Map<String, Object> subscribe(@RequestBody SubscribeRequest body) {
        if (!push.enabled()) throw new ResponseStatusException(HttpStatus.SERVICE_UNAVAILABLE, "Los recordatorios no están disponibles");
        if (body == null || body.endpoint() == null || !WebPushService.validEndpoint(body.endpoint())
                || body.keys() == null || blank(body.keys().p256dh()) || blank(body.keys().auth()))
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Suscripción inválida");

        Integer userId = me();
        PushSubscription s = subs.findByEndpoint(body.endpoint()).orElse(null);
        if (s == null) {
            List<PushSubscription> mine = subs.findByUserId(userId);
            if (mine.size() >= MAX_DEVICES) subs.delete(mine.get(0));   // el más viejo
            s = new PushSubscription();
            s.setEndpoint(body.endpoint());
        }
        s.setUserId(userId);
        s.setP256dh(cut(body.keys().p256dh()));
        s.setAuthKey(cut(body.keys().auth()));
        boolean isNew = s.getId() == null;
        s.setRemindAt(time(body.remindAt()));
        s.setTimeZone(zone(body.timeZone()));
        if (isNew) s.setLastSent(null);
        s.setLang(users.findById(userId).map(User::getUiLang).orElse(UiLang.ES));
        subs.save(s);
        reminders.reload();   // la base ya está despierta por esta petición
        return Map.of("remindAt", s.getRemindAt().toString(), "timeZone", s.getTimeZone());
    }

    /** ¿Este dispositivo (endpoint) tiene el recordatorio activo para esta cuenta? */
    @PostMapping("/status")
    public Map<String, Object> status(@RequestBody EndpointRequest body) {
        boolean on = body != null && body.endpoint() != null && subs.findByEndpoint(body.endpoint())
                .map(s -> s.getUserId().equals(me())).orElse(false);
        return Map.of("subscribed", on);
    }

    @PostMapping("/unsubscribe")
    public ResponseEntity<Void> unsubscribe(@RequestBody EndpointRequest body) {
        if (body != null && body.endpoint() != null && subs.deleteByEndpointAndUserId(body.endpoint(), me()) > 0)
            reminders.reload();
        return ResponseEntity.noContent().build();
    }

    /** Manda uno de prueba a este dispositivo. */
    @PostMapping("/test")
    public Map<String, Object> test(@RequestBody EndpointRequest body) {
        PushSubscription s = body == null || body.endpoint() == null ? null : subs.findByEndpoint(body.endpoint()).orElse(null);
        if (s == null || !s.getUserId().equals(me()))
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Activa el recordatorio en este dispositivo");
        WebPushService.Result r = push.send(s.getEndpoint());
        if (r == WebPushService.Result.GONE) {
            subs.delete(s);
            reminders.forget(s);
        }
        return Map.of("sent", r == WebPushService.Result.SENT);
    }

    /** Qué avisos recibe la cuenta (en todos sus dispositivos). */
    @GetMapping("/prefs")
    public Map<String, Object> prefs() {
        return prefsOf(user());
    }

    @PutMapping("/prefs")
    public Map<String, Object> savePrefs(@RequestBody PrefsRequest body) {
        if (body == null) throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Sin datos");
        User u = user();
        if (body.reminder() != null) u.setNotifyReminder(body.reminder());
        if (body.follows() != null) u.setNotifyFollows(body.follows());
        u.setRemindHour(hour(body.remindHour()));
        users.save(u);
        reminders.userChanged(u.getId());   // el recordatorio se vuelve a revisar con las preferencias nuevas
        return prefsOf(u);
    }

    private User user() {
        return users.findById(me()).orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Usuario no encontrado"));
    }

    private static Map<String, Object> prefsOf(User u) {
        Map<String, Object> m = new HashMap<>();
        m.put("reminder", u.isNotifyReminder());
        m.put("follows", u.isNotifyFollows());
        m.put("remindHour", u.getRemindHour());
        return m;
    }

    /** Hora elegida: null = automático; fuera de 7–21 no se acepta. */
    static Short hour(Integer h) {
        if (h == null) return null;
        if (h < ReminderJob.FIRST.getHour() || h >= ReminderJob.LAST.getHour())
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Elige una hora entre las 7 y las 21");
        return h.shortValue();
    }

    static LocalTime time(String v) {
        try {
            return ReminderJob.clamp(blank(v) ? null : LocalTime.parse(v.trim()).withSecond(0).withNano(0));
        } catch (DateTimeParseException e) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Hora inválida");
        }
    }

    static String zone(String v) {
        try {
            return blank(v) || v.length() > 64 ? "America/Mexico_City" : ZoneId.of(v.trim()).getId();
        } catch (Exception e) {
            return "America/Mexico_City";
        }
    }

    private static boolean blank(String v) { return v == null || v.isBlank(); }

    private static String cut(String v) { return v.length() > 255 ? v.substring(0, 255) : v; }
}
