package com.tlahtolli.api.service;

import java.time.Instant;
import java.util.ArrayDeque;
import java.util.Deque;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpStatus;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;
import org.springframework.web.server.ResponseStatusException;

/**
 * Límites de uso por usuario (en memoria): búsquedas, seguimientos, reportes, descargas de datos, Tianquiz y Novedades.
 * Máximo y ventana de cada uno, y cada cuánto se reinician todos los contadores, se cambian desde el monitor
 * (ct_settings) sin reiniciar el servicio:
 *   limit.<nombre>.max         peticiones permitidas en la ventana
 *   limit.<nombre>.window_min  tamaño de la ventana en minutos
 *   limit.reset_min            cada cuántos minutos se borran todos los contadores (0 = nunca)
 */
@Service
public class RateLimits {

    private static final Logger LOGGER = LoggerFactory.getLogger(RateLimits.class);
    private static final long MIN = 60_000L;
    static final int DEFAULT_RESET_MIN = 1440;

    /** Valores por defecto (los de antes de poder cambiarlos desde el monitor). */
    public record Bucket(String name, String label, int max, int windowMin, String message) {}

    public static final List<Bucket> BUCKETS = List.of(
            new Bucket("search", "Búsquedas de usuarios", 30, 1, "Demasiadas búsquedas; espera un momento"),
            new Bucket("follow", "Seguir a alguien", 60, 60, "Demasiados seguimientos; intenta más tarde"),
            new Bucket("report", "Reportes (ejercicios y perfiles)", 10, 60, "Demasiados reportes, inténtalo más tarde"),
            new Bucket("export", "Descargar mis datos", 5, 60, "Ya descargaste tus datos varias veces; intenta más tarde"),
            new Bucket("tianquiz", "Tianquiz (compras y repaso rápido)", 20, 60, "Demasiadas compras seguidas; intenta en un rato"),
            new Bucket("social", "Novedades (invitar a racha y chocar la mano)", 60, 60, "Vas muy rápido; intenta en un rato"));

    private final AppSettings settings;
    private final Map<String, Deque<Long>> hits = new ConcurrentHashMap<>();
    private volatile Instant lastReset = Instant.now();

    public RateLimits(AppSettings settings) {
        this.settings = settings;
    }

    /** Cuenta una petición; si ya se pasó del límite responde 429 y no la cuenta. */
    public void check(String bucket, Object who) {
        Bucket b = bucket(bucket);
        int max = max(b);
        long window = windowMin(b) * MIN;
        long now = System.currentTimeMillis();
        Deque<Long> times = hits.computeIfAbsent(b.name() + "|" + who, k -> new ArrayDeque<>());
        synchronized (times) {
            while (!times.isEmpty() && now - times.peekFirst() > window) times.pollFirst();
            if (times.size() >= max) {
                LOGGER.warn("[límite] {} alcanzado por {}", b.name(), who);
                throw new ResponseStatusException(HttpStatus.TOO_MANY_REQUESTS, b.message());
            }
            times.addLast(now);
        }
    }

    public int max(Bucket b) {
        return Math.max(1, settings.getInt("limit." + b.name() + ".max", b.max()));
    }

    public int windowMin(Bucket b) {
        return Math.max(1, settings.getInt("limit." + b.name() + ".window_min", b.windowMin()));
    }

    public int resetMin() {
        return Math.max(0, settings.getInt("limit.reset_min", DEFAULT_RESET_MIN));
    }

    public Instant lastReset() {
        return lastReset;
    }

    /** Borra todos los contadores. */
    public void reset() {
        hits.clear();
        lastReset = Instant.now();
        LOGGER.info("[límite] contadores reiniciados");
    }

    /**
     * Cada minuto: reinicio periódico (intervalo del monitor) y limpieza de contadores vacíos.
     * No consulta la base: usa el intervalo ya leído (se actualiza cuando hay peticiones o se cambia en el monitor).
     * Una consulta por minuto mantendría Neon encendido todo el día.
     */
    @Scheduled(fixedDelay = 60_000L, initialDelay = 60_000L)
    public void tick() {
        int every = Math.max(0, settings.getCachedInt("limit.reset_min", DEFAULT_RESET_MIN));
        if (every > 0 && lastReset.plusSeconds(every * 60L).isBefore(Instant.now())) {
            reset();
            return;
        }
        long now = System.currentTimeMillis();
        hits.entrySet().removeIf(e -> {
            Deque<Long> d = e.getValue();
            synchronized (d) {
                return d.isEmpty() || now - d.peekLast() > 24 * 60 * MIN;
            }
        });
    }

    /** Para el monitor: cada límite con sus valores actuales y cuántos usuarios llevan cuenta. */
    public List<Map<String, Object>> status() {
        return BUCKETS.stream().map(b -> {
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("name", b.name());
            m.put("label", b.label());
            m.put("max", max(b));
            m.put("windowMin", windowMin(b));
            m.put("defaultMax", b.max());
            m.put("defaultWindowMin", b.windowMin());
            m.put("tracked", hits.keySet().stream().filter(k -> k.startsWith(b.name() + "|")).count());
            return m;
        }).toList();
    }

    public static Bucket bucket(String name) {
        return BUCKETS.stream().filter(b -> b.name().equals(name)).findFirst()
                .orElseThrow(() -> new IllegalArgumentException("Límite desconocido: " + name));
    }
}
