package com.tlahtolli.api.controller;

import java.net.URI;
import java.util.List;
import java.util.Map;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.tlahtolli.api.entity.PushSubscription;
import com.tlahtolli.api.push.ReminderSubscriptions;
import com.tlahtolli.api.push.WebPushService;
import com.tlahtolli.api.repository.PushSubscriptionRepository;

/**
 * Monitor · dispositivos con el recordatorio activo (ta_push_subs). Ver, quitar y mandar un aviso de prueba.
 * No muestra el endpoint completo (es un identificador del navegador), solo el servicio.
 */
@RestController
@RequestMapping("/api/admin/push")
public class AdminPushController {

    private final PushSubscriptionRepository subs;
    private final WebPushService push;
    private final ReminderSubscriptions reminders;

    public AdminPushController(PushSubscriptionRepository subs, WebPushService push, ReminderSubscriptions reminders) {
        this.subs = subs;
        this.push = push;
        this.reminders = reminders;
    }

    @GetMapping
    public Map<String, Object> list() {
        List<Map<String, Object>> rows = subs.findAll().stream().map(s -> {
            Map<String, Object> m = new java.util.LinkedHashMap<>();
            m.put("id", s.getId());
            m.put("userId", s.getUserId());
            m.put("service", service(s.getEndpoint()));
            m.put("timeZone", s.getTimeZone());
            m.put("lastSentAt", s.getLastSentAt());
            m.put("createdAt", s.getCreatedAt());
            return m;
        }).toList();
        return Map.of("enabled", push.enabled(), "devices", rows);
    }

    @PostMapping("/{id}/test")
    public Map<String, Object> test(@PathVariable Integer id) {
        PushSubscription s = subs.findById(id).orElse(null);
        if (s == null) return Map.of("sent", false, "result", "NOT_FOUND");
        WebPushService.Result r = push.send(s.getEndpoint());
        if (r == WebPushService.Result.GONE) {
            subs.delete(s);
            reminders.forget(s);
        }
        return Map.of("sent", r == WebPushService.Result.SENT, "result", r.name());
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> delete(@PathVariable Integer id) {
        if (!subs.existsById(id)) return ResponseEntity.notFound().build();
        subs.deleteById(id);
        reminders.reload();
        return ResponseEntity.noContent().build();
    }

    /** fcm.googleapis.com → Chrome/Android · updates.push.services.mozilla.com → Firefox · web.push.apple.com → Safari */
    static String service(String endpoint) {
        try {
            String host = URI.create(endpoint).getHost();
            if (host == null) return "—";
            if (host.contains("googleapis")) return "Chrome / Android";
            if (host.contains("mozilla")) return "Firefox";
            if (host.contains("apple")) return "Safari / iPhone";
            if (host.contains("windows") || host.contains("notify")) return "Edge";
            return host;
        } catch (RuntimeException e) {
            return "—";
        }
    }
}
