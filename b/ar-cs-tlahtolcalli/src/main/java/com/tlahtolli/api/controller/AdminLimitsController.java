package com.tlahtolli.api.controller;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.tlahtolli.api.service.AppSettings;
import com.tlahtolli.api.service.RateLimits;

/**
 * Monitor · límites de uso (búsquedas, seguimientos, reportes). Se guardan en ct_settings y valen desde ya,
 * sin reiniciar el servicio. Solo administradores.
 */
@RestController
@RequestMapping("/api/admin/limits")
public class AdminLimitsController {

    public record LimitValue(String name, Integer max, Integer windowMin) {}
    public record LimitsRequest(List<LimitValue> limits, Integer resetMin) {}

    private final RateLimits limits;
    private final AppSettings settings;

    public AdminLimitsController(RateLimits limits, AppSettings settings) {
        this.limits = limits;
        this.settings = settings;
    }

    @GetMapping
    public Map<String, Object> get() {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("limits", limits.status());
        m.put("resetMin", limits.resetMin());
        m.put("lastReset", limits.lastReset());
        m.put("nextReset", limits.resetMin() == 0 ? null : limits.lastReset().plusSeconds(limits.resetMin() * 60L));
        return m;
    }

    @PutMapping
    public Map<String, Object> put(@RequestBody LimitsRequest body) {
        if (body == null) throw new IllegalArgumentException("Sin datos");
        if (body.limits() != null) {
            for (LimitValue v : body.limits()) {
                RateLimits.Bucket b = RateLimits.bucket(v.name());
                if (v.max() != null) {
                    if (v.max() < 1 || v.max() > 10_000) throw new IllegalArgumentException(b.label() + ": máximo de 1 a 10000");
                    settings.put("limit." + b.name() + ".max", v.max().toString());
                }
                if (v.windowMin() != null) {
                    if (v.windowMin() < 1 || v.windowMin() > 1440) throw new IllegalArgumentException(b.label() + ": ventana de 1 a 1440 min");
                    settings.put("limit." + b.name() + ".window_min", v.windowMin().toString());
                }
            }
        }
        if (body.resetMin() != null) {
            if (body.resetMin() < 0 || body.resetMin() > 43_200) throw new IllegalArgumentException("Reinicio: de 0 a 43200 min (0 = nunca)");
            settings.put("limit.reset_min", body.resetMin().toString());
        }
        return get();
    }

    /** Borra todos los contadores ahora (p. ej. alguien quedó bloqueado por error). */
    @PostMapping("/reset")
    public Map<String, Object> reset() {
        limits.reset();
        return get();
    }
}
