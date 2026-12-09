package com.tlahtolli.api.push;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.time.LocalTime;
import java.time.ZonedDateTime;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.Iterator;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.tlahtolli.api.entity.PushSubscription;
import com.tlahtolli.api.repository.PushSubscriptionRepository;

/**
 * Avisos push de seguidores: «hernan empezó a seguirte» (perfil público) o «hernan quiere seguirte» (privado).
 *
 * · Agrupa: el primer seguidor abre una espera de 2 min; quien llegue en ese rato se suma al mismo aviso
 *   («hernan y 2 más empezaron a seguirte»).
 * · Horario: nunca entre 22:00 y 7:00 (hora del teléfono, la de su suscripción). Lo que llegue de noche se guarda y
 *   sale a las 7:00 si el servidor sigue despierto; si se durmió, queda el puntito rojo de Amigos.
 * · Sin repetir: la misma persona solo genera un aviso cada 24 h aunque deje de seguir y vuelva a seguir.
 * · Si deja de seguir (o cancela la solicitud) antes de que salga, se quita del aviso.
 *
 * Todo vive en memoria. Las suscripciones se leen al encolar (la base ya está despierta por el seguimiento) y la
 * revisión periódica no consulta la base, para que Neon pueda apagarse.
 */
@Component
public class FollowNotifier {

    private static final Logger LOGGER = LoggerFactory.getLogger(FollowNotifier.class);
    static final Duration GROUP = Duration.ofMinutes(2);
    static final Duration REPEAT = Duration.ofHours(24);
    static final int TTL_SECONDS = 12 * 3600;

    public enum Kind { FOLLOW, REQUEST }

    /** Aviso pendiente para una persona (uno por tipo). */
    static final class Pending {
        final int recipient;
        final Kind kind;
        final Map<Integer, String> names = new LinkedHashMap<>();
        final List<PushSubscription> subs;
        Instant dueAt;

        Pending(int recipient, Kind kind, List<PushSubscription> subs, Instant dueAt) {
            this.recipient = recipient;
            this.kind = kind;
            this.subs = subs;
            this.dueAt = dueAt;
        }
    }

    private final PushSubscriptionRepository subsRepo;
    private final WebPushService push;
    private final Clock clock;
    private final ObjectMapper json = new ObjectMapper();
    private final Map<String, Pending> pending = new HashMap<>();
    private final Map<String, Instant> recent = new HashMap<>();

    @Autowired
    public FollowNotifier(PushSubscriptionRepository subsRepo, WebPushService push) {
        this(subsRepo, push, Clock.systemUTC());
    }

    FollowNotifier(PushSubscriptionRepository subsRepo, WebPushService push, Clock clock) {
        this.subsRepo = subsRepo;
        this.push = push;
        this.clock = clock;
    }

    /** Alguien siguió (o pidió seguir) a recipient. */
    public void followed(int recipient, int follower, String followerName, Kind kind) {
        if (!push.enabled() || followerName == null) return;
        Instant now = clock.instant();
        String pair = follower + "|" + recipient;
        synchronized (this) {
            Instant last = recent.get(pair);
            if (last != null && last.plus(REPEAT).isAfter(now)) return;
        }
        List<PushSubscription> subs = subsRepo.findByUserId(recipient);
        if (subs.isEmpty()) return;
        synchronized (this) {
            recent.put(pair, now);
            Pending p = pending.computeIfAbsent(key(recipient, kind),
                    k -> new Pending(recipient, kind, new ArrayList<>(subs), now.plus(GROUP)));
            p.names.put(follower, followerName);
        }
    }

    /** Dejó de seguir o canceló la solicitud: si el aviso no ha salido, se quita de él. */
    public synchronized void cancelled(int recipient, int follower) {
        for (Kind k : Kind.values()) {
            Pending p = pending.get(key(recipient, k));
            if (p == null) continue;
            p.names.remove(follower);
            if (p.names.isEmpty()) pending.remove(key(recipient, k));
        }
    }

    /** Cada 30 s: manda los avisos cuya espera terminó. Sin pendientes no hace nada (ni consulta la base). */
    @Scheduled(fixedDelay = 30_000L, initialDelay = 30_000L)
    public void tick() {
        List<Pending> ready = new ArrayList<>();
        Instant now = clock.instant();
        synchronized (this) {
            recent.values().removeIf(t -> t.plus(REPEAT).isBefore(now));
            for (Iterator<Pending> it = pending.values().iterator(); it.hasNext(); ) {
                Pending p = it.next();
                if (p.dueAt.isAfter(now)) continue;
                Instant morning = quietUntil(p, now);
                if (morning != null) { p.dueAt = morning; continue; }
                it.remove();
                ready.add(p);
            }
        }
        for (Pending p : ready) send(p);
    }

    private void send(Pending p) {
        String body;
        try {
            body = json.writeValueAsString(Map.of(
                    "title", "Tlahtolcalli",
                    "body", text(p.kind, new ArrayList<>(p.names.values())),
                    "tag", topic(p.kind),
                    "url", p.kind == Kind.FOLLOW ? "/app/perfil?amigos=seguidores" : "/app/perfil?amigos=solicitudes"));
        } catch (JsonProcessingException e) {
            LOGGER.error("[seguidores] no se pudo armar el aviso: {}", e.getMessage());
            return;
        }
        int sent = 0;
        for (PushSubscription s : p.subs) {
            switch (push.send(s.getEndpoint(), s.getP256dh(), s.getAuthKey(), topic(p.kind), body, TTL_SECONDS)) {
                case SENT -> sent++;
                case GONE -> {
                    try { subsRepo.delete(s); } catch (Exception e) { LOGGER.warn("[seguidores] no se pudo borrar una suscripción vencida: {}", e.getMessage()); }
                }
                case FAILED -> { /* no se reintenta: queda el puntito rojo */ }
            }
        }
        if (sent > 0) LOGGER.info("[seguidores] aviso {} a userId={} ({} personas)", p.kind, p.recipient, p.names.size());
    }

    /** null si ya se puede mandar; si es de noche en el teléfono, las 7:00 siguientes. */
    static Instant quietUntil(Pending p, Instant now) {
        ZonedDateTime local = now.atZone(ReminderJob.zone(p.subs.get(0).getTimeZone()));
        LocalTime t = local.toLocalTime();
        if (!t.isBefore(ReminderJob.FIRST) && t.isBefore(ReminderJob.LAST)) return null;
        ZonedDateTime seven = local.with(ReminderJob.FIRST);
        if (!t.isBefore(ReminderJob.LAST)) seven = seven.plusDays(1);
        return seven.toInstant();
    }

    /** «hernan empezó a seguirte» · «hernan y 2 más empezaron a seguirte» · «hernan quiere seguirte» … */
    static String text(Kind kind, List<String> names) {
        String who = names.size() == 1 ? names.get(0) : names.get(0) + " y " + (names.size() - 1) + " más";
        if (kind == Kind.FOLLOW) return who + (names.size() == 1 ? " empezó a seguirte" : " empezaron a seguirte");
        return who + (names.size() == 1 ? " quiere seguirte" : " quieren seguirte");
    }

    static String topic(Kind kind) {
        return kind == Kind.FOLLOW ? "seguidores" : "solicitudes";
    }

    private static String key(int recipient, Kind kind) {
        return recipient + "|" + kind;
    }

    synchronized int pendingCount() {
        return pending.size();
    }
}
