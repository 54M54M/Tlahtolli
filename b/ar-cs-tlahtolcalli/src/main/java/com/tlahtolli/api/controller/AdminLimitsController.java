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

import com.tlahtolli.api.security.AuthRateLimitFilter;
import com.tlahtolli.api.service.AppSettings;
import com.tlahtolli.api.service.RateLimits;

/**
 * Monitor · límites de uso por usuario (búsquedas, seguimientos, reportes, descargas) y límites de cuenta por IP
 * (inicio de sesión, registro, recuperación de contraseña…). Se guardan en ct_settings y valen desde ya,
 * sin reiniciar el servicio. Solo administradores.
 */
@RestController
@RequestMapping("/api/admin/limits")
public class AdminLimitsController {

    public record LimitValue(String name, Integer max, Integer windowMin) {}
    public record AuthLimitValue(String name, Integer max, Integer windowMin, Integer lockMin) {}
    public record LimitsRequest(List<LimitValue> limits, Integer resetMin, List<AuthLimitValue> auth) {
        public LimitsRequest(List<LimitValue> limits, Integer resetMin) {
            this(limits, resetMin, null);
        }
    }

    private final RateLimits limits;
    private final AuthRateLimitFilter authLimits;
    private final AppSettings settings;

    public AdminLimitsController(RateLimits limits, AuthRateLimitFilter authLimits, AppSettings settings) {
        this.limits = limits;
        this.authLimits = authLimits;
        this.settings = settings;
    }

    @GetMapping
    public Map<String, Object> get() {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("limits", limits.status());
        m.put("auth", authLimits.status());
        m.put("resetMin", limits.resetMin());
        m.put("lastReset", limits.lastReset());
        m.put("nextReset", limits.resetMin() == 0 ? null : limits.lastReset().plusSeconds(limits.resetMin() * 60L));
        return m;
    }

    @PutMapping
    public Map<String, Object> put(@RequestBody LimitsRequest body) {
        if (body == null) throw new IllegalArgumentException("Sin datos");
        validate(body);
        if (body.limits() != null) {
            for (LimitValue v : body.limits()) {
                RateLimits.Bucket b = RateLimits.bucket(v.name());
                if (v.max() != null) settings.put("limit." + b.name() + ".max", v.max().toString());
                if (v.windowMin() != null) settings.put("limit." + b.name() + ".window_min", v.windowMin().toString());
            }
        }
        if (body.resetMin() != null) {
            settings.put("limit.reset_min", body.resetMin().toString());
        }
        if (body.auth() != null) {
            for (AuthLimitValue v : body.auth()) {
                AuthRateLimitFilter.Rule r = authRule(v.name());
                if (v.max() != null) settings.put("auth." + r.name() + ".max", v.max().toString());
                if (v.windowMin() != null) settings.put("auth." + r.name() + ".window_min", v.windowMin().toString());
                if (v.lockMin() != null) settings.put("auth." + r.name() + ".lock_min", v.lockMin().toString());
            }
        }
        return get();
    }

    /** Revisa todo antes de guardar: si algo está fuera de rango no se guarda nada. */
    private static void validate(LimitsRequest body) {
        if (body.limits() != null) {
            for (LimitValue v : body.limits()) {
                RateLimits.Bucket b = RateLimits.bucket(v.name());
                if (v.max() != null && (v.max() < 1 || v.max() > 10_000)) throw new IllegalArgumentException(b.label() + ": máximo de 1 a 10000");
                if (v.windowMin() != null && (v.windowMin() < 1 || v.windowMin() > 1440)) throw new IllegalArgumentException(b.label() + ": ventana de 1 a 1440 min");
            }
        }
        if (body.resetMin() != null && (body.resetMin() < 0 || body.resetMin() > 43_200)) {
            throw new IllegalArgumentException("Reinicio: de 0 a 43200 min (0 = nunca)");
        }
        if (body.auth() != null) {
            for (AuthLimitValue v : body.auth()) {
                AuthRateLimitFilter.Rule r = authRule(v.name());
                if (v.max() != null && (v.max() < 1 || v.max() > 10_000)) throw new IllegalArgumentException(r.label() + ": máximo de 1 a 10000");
                if (v.windowMin() != null && (v.windowMin() < 1 || v.windowMin() > 1440)) throw new IllegalArgumentException(r.label() + ": ventana de 1 a 1440 min");
                if (v.lockMin() != null && (v.lockMin() < 1 || v.lockMin() > 1440)) throw new IllegalArgumentException(r.label() + ": bloqueo de 1 a 1440 min");
            }
        }
    }

    private static AuthRateLimitFilter.Rule authRule(String name) {
        return AuthRateLimitFilter.rule(name).orElseThrow(() -> new IllegalArgumentException("Límite desconocido: " + name));
    }

    /** Borra todos los contadores ahora (p. ej. alguien quedó bloqueado por error). */
    @PostMapping("/reset")
    public Map<String, Object> reset() {
        limits.reset();
        authLimits.reset();
        return get();
    }
}
