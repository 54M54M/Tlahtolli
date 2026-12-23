package com.tlahtolli.api.push;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import com.tlahtolli.api.entity.PushSubscription;
import com.tlahtolli.api.repository.PushSubscriptionRepository;

/**
 * Suscripciones de los recordatorios en memoria (ReminderJob), para que la revisión de cada 10 minutos no despierte la
 * base: se leen al arrancar, al suscribirse o darse de baja (esa petición ya despertó la base) y, cada {@link #MAX_AGE},
 * solo cuando ya se iba a consultar la base para mandar avisos.
 *
 * También recuerda hasta cuándo no hace falta revisar a alguien (ya estudió hoy, apagó el recordatorio o su siguiente
 * hora aún no llega), para no leer sus datos en cada vuelta.
 */
@Component
public class ReminderSubscriptions {

    private static final Logger LOGGER = LoggerFactory.getLogger(ReminderSubscriptions.class);

    /** Antigüedad máxima de la lista; se refresca aprovechando una consulta que ya iba a despertar la base. */
    static final Duration MAX_AGE = Duration.ofHours(6);

    private final PushSubscriptionRepository repo;
    private final Clock clock;
    /** null = sin cargar (o falló la última carga). */
    private volatile Map<Integer, PushSubscription> byId;
    private volatile Instant loadedAt;
    private final Map<Integer, Instant> skipUntil = new ConcurrentHashMap<>();

    @Autowired   // dos constructores: Spring usa este; el del Clock es para pruebas
    public ReminderSubscriptions(PushSubscriptionRepository repo) {
        this(repo, Clock.systemUTC());
    }

    ReminderSubscriptions(PushSubscriptionRepository repo, Clock clock) {
        this.repo = repo;
        this.clock = clock;
    }

    public boolean loaded() {
        return byId != null;
    }

    public List<PushSubscription> all() {
        Map<Integer, PushSubscription> m = byId;
        return m == null ? List.of() : List.copyOf(m.values());
    }

    /** Vuelve a leer todas las suscripciones. Si falla, queda sin cargar y ReminderJob la lee en su horario. */
    public synchronized void reload() {
        try {
            Map<Integer, PushSubscription> m = new ConcurrentHashMap<>();
            for (PushSubscription s : repo.findAll()) m.put(s.getId(), s);
            byId = m;
            loadedAt = clock.instant();
            skipUntil.keySet().retainAll(m.keySet());
            LOGGER.info("[recordatorios] {} suscripciones en memoria", m.size());
        } catch (Exception e) {
            byId = null;
            LOGGER.warn("[recordatorios] no se pudieron leer las suscripciones: {}", e.getMessage());
        }
    }

    public boolean stale() {
        Instant t = loadedAt;
        return t == null || Duration.between(t, clock.instant()).compareTo(MAX_AGE) > 0;
    }

    /** Se borró (el navegador ya no la acepta o la cuenta ya no existe). */
    public void forget(PushSubscription s) {
        Map<Integer, PushSubscription> m = byId;
        if (m != null) m.remove(s.getId());
        skipUntil.remove(s.getId());
    }

    public boolean skipped(PushSubscription s, Instant now) {
        Instant t = skipUntil.get(s.getId());
        return t != null && now.isBefore(t);
    }

    public void skip(PushSubscription s, Instant until) {
        skipUntil.put(s.getId(), until);
    }

    /** Cambió sus preferencias de avisos: se vuelve a revisar en la siguiente vuelta. */
    public void userChanged(Integer userId) {
        Map<Integer, PushSubscription> m = byId;
        if (m == null) {
            skipUntil.clear();
            return;
        }
        m.values().stream().filter(s -> userId.equals(s.getUserId())).forEach(s -> skipUntil.remove(s.getId()));
    }
}
