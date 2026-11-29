package com.tlahtolli.api.security;

import java.io.IOException;
import java.util.ArrayDeque;
import java.util.Deque;
import java.util.Iterator;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

/**
 * Límite de intentos en los endpoints públicos de cuenta (contra fuerza bruta y spam). En memoria, por IP.
 *
 *   POST /api/auth/login            10 intentos fallidos (401) cada 15 min
 *   POST /api/auth/password/reset   10 intentos fallidos (4xx) cada 15 min
 *   POST /api/users  (registro)      5 cuentas por hora
 *   POST /api/auth/password/forgot   5 correos por hora
 *   POST /api/auth/google           30 intentos cada 15 min
 *   POST /api/auth/email/confirm    20 intentos cada 15 min
 *
 * Al pasarse responde 429 con Retry-After (segundos). Un inicio de sesión correcto no cuenta.
 * La IP es la última de X-Forwarded-For (la agrega el proxy de Render; las anteriores las puede inventar el cliente).
 * Se registra dentro de la cadena de seguridad (SecurityConfig), después de CORS, para que el 429 llegue al front.
 */
@Component
public class AuthRateLimitFilter extends OncePerRequestFilter {

    private static final Logger log = LoggerFactory.getLogger(AuthRateLimitFilter.class);
    private static final long MIN = 60_000L;

    /** Qué se cuenta: todas las peticiones o solo las que fallan. */
    private enum Count { ALL, FAILURES }
    private record Rule(String name, int max, long windowMs, Count count) {}

    private static final Map<String, Rule> RULES = Map.of(
            "/api/auth/login",           new Rule("login",    10, 15 * MIN, Count.FAILURES),
            "/api/auth/password/reset",  new Rule("reset",    10, 15 * MIN, Count.FAILURES),
            "/api/users",                new Rule("registro",  5, 60 * MIN, Count.ALL),
            "/api/auth/password/forgot", new Rule("olvido",    5, 60 * MIN, Count.ALL),
            "/api/auth/google",          new Rule("google",   30, 15 * MIN, Count.ALL),
            "/api/auth/email/confirm",   new Rule("confirmar", 20, 15 * MIN, Count.ALL));

    private final Map<String, Deque<Long>> hits = new ConcurrentHashMap<>();
    private volatile long lastPrune = System.currentTimeMillis();

    @Override
    protected boolean shouldNotFilter(HttpServletRequest req) {
        return !"POST".equalsIgnoreCase(req.getMethod()) || !RULES.containsKey(path(req));
    }

    @Override
    protected void doFilterInternal(HttpServletRequest req, HttpServletResponse res, FilterChain chain)
            throws ServletException, IOException {
        Rule rule = RULES.get(path(req));
        String key = rule.name() + "|" + clientIp(req);
        long now = System.currentTimeMillis();
        prune(now);

        Deque<Long> times = hits.computeIfAbsent(key, k -> new ArrayDeque<>());
        long retryMs;
        synchronized (times) {
            while (!times.isEmpty() && now - times.peekFirst() > rule.windowMs()) times.pollFirst();
            retryMs = times.size() >= rule.max() ? rule.windowMs() - (now - times.peekFirst()) : 0;
            if (retryMs == 0 && rule.count() == Count.ALL) times.addLast(now);
        }
        if (retryMs > 0) {
            long seconds = Math.max(1, (retryMs + 999) / 1000);
            log.warn("[límite] {} bloqueado {} s ({})", rule.name(), seconds, key);
            res.setStatus(429);
            res.setHeader("Retry-After", String.valueOf(seconds));
            res.setContentType("application/json;charset=UTF-8");
            res.getWriter().write("{\"error\":\"Demasiados intentos. Espera " + minutes(seconds)
                    + " e inténtalo de nuevo.\",\"retryAfter\":" + seconds + "}");
            return;
        }

        chain.doFilter(req, res);

        if (rule.count() == Count.FAILURES && res.getStatus() >= 400 && res.getStatus() < 500) {
            synchronized (times) { times.addLast(System.currentTimeMillis()); }
        }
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

    /** Cada 10 min se olvidan las IP sin intentos recientes (la ventana más larga es 1 h). */
    private void prune(long now) {
        if (now - lastPrune < 10 * MIN) return;
        lastPrune = now;
        for (Iterator<Map.Entry<String, Deque<Long>>> it = hits.entrySet().iterator(); it.hasNext(); ) {
            Deque<Long> d = it.next().getValue();
            synchronized (d) {
                if (d.isEmpty() || now - d.peekLast() > 60 * MIN) it.remove();
            }
        }
    }
}
