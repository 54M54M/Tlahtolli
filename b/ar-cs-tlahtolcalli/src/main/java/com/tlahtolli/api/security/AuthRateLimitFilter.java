package com.tlahtolli.api.security;

import java.io.IOException;
import java.util.ArrayDeque;
import java.util.Deque;
import java.util.Iterator;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.concurrent.ConcurrentHashMap;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

import com.tlahtolli.api.service.AppSettings;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

/**
 * Límite de intentos en los endpoints públicos de cuenta (contra fuerza bruta y spam). En memoria, por IP.
 *
 * Valores por defecto (máximo · ventana · bloqueo):
 *   POST /api/auth/login            10 fallos (4xx) en 15 min · bloqueo 15 min
 *   POST /api/auth/password/reset   10 fallos (4xx) en 15 min · bloqueo 15 min
 *   POST /api/users  (registro)      5 cuentas en 60 min     · bloqueo 60 min
 *   POST /api/auth/password/forgot   5 correos en 60 min     · bloqueo 60 min
 *   POST /api/auth/google           30 intentos en 15 min    · bloqueo 15 min
 *   POST /api/auth/email/confirm    20 intentos en 15 min    · bloqueo 15 min
 *
 * Se cambian desde el monitor (pestaña Límites) en ct_settings: auth.<nombre>.max, .window_min y .lock_min.
 * Los ajustes se leen de AppSettings (en memoria, se refrescan como máximo cada minuto y solo cuando pasa una petición
 * que de todos modos llegará a la base); una IP bloqueada se responde sin leer ajustes ni consultar la base,
 * para que un ataque no mantenga Neon encendido.
 *
 * Al llegar al máximo dentro de la ventana, la IP queda bloqueada «bloqueo» minutos: responde 429 con Retry-After.
 * Un inicio de sesión correcto no cuenta. La IP es la última de X-Forwarded-For (la agrega el proxy de Render;
 * las anteriores las puede inventar el cliente). Se registra dentro de la cadena de seguridad (SecurityConfig),
 * después de CORS, para que el 429 llegue al front.
 */
@Component
public class AuthRateLimitFilter extends OncePerRequestFilter {

    private static final Logger LOGGER = LoggerFactory.getLogger(AuthRateLimitFilter.class);
    private static final long MIN = 60_000L;

    /** Qué se cuenta: todas las peticiones o solo las que fallan. */
    public enum Count { ALL, FAILURES }

    /** Regla con sus valores por defecto. */
    public record Rule(String name, String label, String path, int max, int windowMin, int lockMin, Count count) {}

    public static final List<Rule> RULES = List.of(
            new Rule("login",     "Inicio de sesión (fallos)",           "/api/auth/login",           10, 15, 15, Count.FAILURES),
            new Rule("reset",     "Nueva contraseña (fallos)",           "/api/auth/password/reset",  10, 15, 15, Count.FAILURES),
            new Rule("registro",  "Registro de cuentas",                 "/api/users",                 5, 60, 60, Count.ALL),
            new Rule("olvido",    "Correo de recuperación",              "/api/auth/password/forgot",  5, 60, 60, Count.ALL),
            new Rule("google",    "Entrar con Google",                   "/api/auth/google",          30, 15, 15, Count.ALL),
            new Rule("confirmar", "Confirmar correo",                    "/api/auth/email/confirm",   20, 15, 15, Count.ALL));

    private static final Map<String, Rule> BY_PATH = Map.copyOf(
            RULES.stream().collect(java.util.stream.Collectors.toMap(Rule::path, r -> r)));

    private final AppSettings settings;
    private final Map<String, Deque<Long>> hits = new ConcurrentHashMap<>();
    private final Map<String, Long> lockedUntil = new ConcurrentHashMap<>();
    private volatile long lastPrune = System.currentTimeMillis();

    public AuthRateLimitFilter(AppSettings settings) {
        this.settings = settings;
    }

    @Override
    protected boolean shouldNotFilter(HttpServletRequest req) {
        return !"POST".equalsIgnoreCase(req.getMethod()) || !BY_PATH.containsKey(path(req));
    }

    @Override
    protected void doFilterInternal(HttpServletRequest req, HttpServletResponse res, FilterChain chain)
            throws ServletException, IOException {
        Rule rule = BY_PATH.get(path(req));
        String key = rule.name() + "|" + clientIp(req);
        long now = System.currentTimeMillis();
        prune(now);

        // 1) Bloqueada: se responde sin leer ajustes (no toca la base).
        Long until = lockedUntil.get(key);
        if (until != null && until > now) {
            tooMany(res, rule, key, until - now);
            return;
        }
        if (until != null) lockedUntil.remove(key, until);

        // 2) Pasa: se leen los valores actuales (la petición irá a la base de todos modos).
        int max = max(rule);
        long windowMs = windowMin(rule) * MIN;
        long lockMs = lockMin(rule) * MIN;

        Deque<Long> times = hits.computeIfAbsent(key, k -> new ArrayDeque<>());
        if (rule.count() == Count.ALL) count(key, times, now, max, windowMs, lockMs);

        chain.doFilter(req, res);

        if (rule.count() == Count.FAILURES && res.getStatus() >= 400 && res.getStatus() < 500) {
            count(key, times, System.currentTimeMillis(), max, windowMs, lockMs);
        }
    }

    /** Suma un intento; si llega al máximo dentro de la ventana, bloquea la IP. */
    private void count(String key, Deque<Long> times, long now, int max, long windowMs, long lockMs) {
        synchronized (times) {
            while (!times.isEmpty() && now - times.peekFirst() > windowMs) times.pollFirst();
            times.addLast(now);
            if (times.size() >= max) {
                times.clear();
                lockedUntil.put(key, now + lockMs);
                LOGGER.warn("[límite] {} bloqueado {} min", key, lockMs / MIN);
            }
        }
    }

    private static void tooMany(HttpServletResponse res, Rule rule, String key, long retryMs) throws IOException {
        long seconds = Math.max(1, (retryMs + 999) / 1000);
        LOGGER.warn("[límite] {} rechazado, faltan {} s", key, seconds);
        res.setStatus(429);
        res.setHeader("Retry-After", String.valueOf(seconds));
        res.setContentType("application/json;charset=UTF-8");
        res.getWriter().write("{\"error\":\"Demasiados intentos. Espera " + minutes(seconds)
                + " e inténtalo de nuevo.\",\"retryAfter\":" + seconds + "}");
    }

    public int max(Rule r) {
        return clamp(settings.getInt("auth." + r.name() + ".max", r.max()), 1, 10_000);
    }

    public int windowMin(Rule r) {
        return clamp(settings.getInt("auth." + r.name() + ".window_min", r.windowMin()), 1, 1440);
    }

    public int lockMin(Rule r) {
        return clamp(settings.getInt("auth." + r.name() + ".lock_min", r.lockMin()), 1, 1440);
    }

    private static int clamp(int v, int min, int max) {
        return Math.max(min, Math.min(max, v));
    }

    public static Optional<Rule> rule(String name) {
        return RULES.stream().filter(r -> r.name().equals(name)).findFirst();
    }

    /** Para el monitor: cada regla con sus valores actuales y cuántas IP están bloqueadas ahora. */
    public List<Map<String, Object>> status() {
        long now = System.currentTimeMillis();
        return RULES.stream().map(r -> {
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("name", r.name());
            m.put("label", r.label());
            m.put("counts", r.count() == Count.FAILURES ? "fallos" : "intentos");
            m.put("max", max(r));
            m.put("windowMin", windowMin(r));
            m.put("lockMin", lockMin(r));
            m.put("defaultMax", r.max());
            m.put("defaultWindowMin", r.windowMin());
            m.put("defaultLockMin", r.lockMin());
            m.put("blocked", lockedUntil.entrySet().stream()
                    .filter(e -> e.getKey().startsWith(r.name() + "|") && e.getValue() > now).count());
            return m;
        }).toList();
    }

    /** Borra contadores y bloqueos (botón «Reiniciar contadores ahora» del monitor). */
    public void reset() {
        hits.clear();
        lockedUntil.clear();
        LOGGER.info("[límite] contadores de cuenta reiniciados");
    }

    private static String path(HttpServletRequest req) {
        String uri = req.getRequestURI();
        String ctx = req.getContextPath();
        if (ctx != null && !ctx.isEmpty() && uri.startsWith(ctx)) uri = uri.substring(ctx.length());
        return uri.endsWith("/") && uri.length() > 1 ? uri.substring(0, uri.length() - 1) : uri;
    }

    private static String clientIp(HttpServletRequest req) {
        String xff = req.getHeader("X-Forwarded-For");
        if (xff != null && !xff.isBlank()) {
            String[] parts = xff.split(",");
            String last = parts[parts.length - 1].trim();
            if (!last.isEmpty()) return last;
        }
        return req.getRemoteAddr();
    }

    private static String minutes(long seconds) {
        long m = (seconds + 59) / 60;
        return m <= 1 ? "un minuto" : m + " minutos";
    }

    /** Cada 10 min se olvidan las IP sin intentos en 24 h y los bloqueos vencidos. Sin consultas a la base. */
    private void prune(long now) {
        if (now - lastPrune < 10 * MIN) return;
        lastPrune = now;
        lockedUntil.entrySet().removeIf(e -> e.getValue() <= now);
        for (Iterator<Map.Entry<String, Deque<Long>>> it = hits.entrySet().iterator(); it.hasNext(); ) {
            Deque<Long> d = it.next().getValue();
            synchronized (d) {
                if (d.isEmpty() || now - d.peekLast() > 24 * 60 * MIN) it.remove();
            }
        }
    }
}
