package com.tlahtolli.api.push;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.time.LocalTime;
import java.time.ZonedDateTime;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.Executor;
import java.util.concurrent.Executors;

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
 * · Al momento: el primer seguidor se avisa en cuanto pasa (en segundo plano, sin frenar la petición).
 * · Agrupa: quien siga en los 10 min siguientes se junta en el mismo aviso, que se reemplaza en el teléfono
 *   (mismo tag) como mucho cada 2 min: «hernan y 2 más empezaron a seguirte».
 * · Horario: nunca entre 22:00 y 7:00 (hora del teléfono, la de su suscripción). Lo de la noche sale a las 7:00 si el
 *   servidor sigue despierto; si no, queda el puntito rojo de Novedades.
 * · Sin repetir: la misma persona solo genera un aviso cada 24 h aunque deje de seguir y vuelva a seguir.
 * · Si deja de seguir (o lo bloquean) antes de que salga, se quita del aviso.
 *
 * Todo vive en memoria. Las suscripciones se leen al seguir (la base ya está despierta) y la revisión periódica no
 * consulta la base, para que Neon pueda apagarse.
 */
@Component
public class FollowNotifier {

    private static final Logger LOGGER = LoggerFactory.getLogger(FollowNotifier.class);
    /** Ventana en la que los nuevos seguidores se juntan en el mismo aviso. */
    static final Duration WINDOW = Duration.ofMinutes(10);
    /** Mínimo entre dos actualizaciones del mismo aviso. */
    static final Duration GAP = Duration.ofMinutes(2);
    static final Duration REPEAT = Duration.ofHours(24);
    static final int TTL_SECONDS = 12 * 3600;

    public enum Kind { FOLLOW, REQUEST }

    /** Aviso de una persona (uno por tipo) dentro de su ventana. */
    static final class Group {
        final int recipient;
        final Kind kind;
        final Instant opened;
        final Map<Integer, String> names = new LinkedHashMap<>();
        final java.util.Set<Integer> sent = new java.util.HashSet<>();   // quiénes ya salieron en el aviso
        final List<PushSubscription> subs;
        Instant dueAt;
        Instant lastSent;
        boolean dirty = true;

        Group(int recipient, Kind kind, List<PushSubscription> subs, Instant now) {
            this.recipient = recipient;
            this.kind = kind;
            this.subs = subs;
            this.opened = now;
            this.dueAt = now;
        }
    }

    /** Lo que se manda (copia, fuera del candado). */
    record Batch(int recipient, Kind kind, List<String> names, List<PushSubscription> subs) {}

    private final PushSubscriptionRepository subsRepo;
    private final WebPushService push;
    private final Clock clock;
    private final Executor executor;
    private final ObjectMapper json = new ObjectMapper();
    private final Map<String, Group> groups = new HashMap<>();
    private final Map<String, Instant> recent = new HashMap<>();

    @Autowired
    public FollowNotifier(PushSubscriptionRepository subsRepo, WebPushService push) {
        this(subsRepo, push, Clock.systemUTC(), Executors.newSingleThreadExecutor(r -> {
            Thread t = new Thread(r, "follow-push");
            t.setDaemon(true);
            return t;
        }));
    }

    FollowNotifier(PushSubscriptionRepository subsRepo, WebPushService push, Clock clock, Executor executor) {
        this.subsRepo = subsRepo;
        this.push = push;
        this.clock = clock;
        this.executor = executor;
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
            String key = key(recipient, kind);
            Group g = groups.get(key);
            if (g == null || g.opened.plus(WINDOW).isBefore(now)) {
                g = new Group(recipient, kind, new ArrayList<>(subs), now);      // nuevo: sale al momento
                groups.put(key, g);
            } else {
                g.dirty = true;                                                // se suma al aviso abierto
                if (g.lastSent != null) g.dueAt = g.lastSent.plus(GAP);
            }
            g.names.put(follower, followerName);
        }
        executor.execute(this::tick);
    }

    /** Dejó de seguir, canceló la solicitud o lo bloquearon: si el aviso no ha salido, se quita de él. */
    public synchronized void cancelled(int recipient, int follower) {
        for (Kind k : Kind.values()) {
            Group g = groups.get(key(recipient, k));
            if (g == null || g.names.remove(follower) == null) continue;
            if (g.names.isEmpty()) groups.remove(key(recipient, k));
            else if (g.sent.containsAll(g.names.keySet())) g.dirty = false;   // no queda nadie nuevo que avisar
        }
    }

    /** Cada 30 s (y al momento de cada seguimiento): manda lo pendiente. Sin pendientes no hace nada ni consulta la base. */
    @Scheduled(fixedDelay = 30_000L, initialDelay = 30_000L)
    public void tick() {
        List<Batch> ready = new ArrayList<>();
        Instant now = clock.instant();
        synchronized (this) {
            recent.values().removeIf(t -> t.plus(REPEAT).isBefore(now));
            groups.values().removeIf(g -> !g.dirty && g.opened.plus(WINDOW).isBefore(now));
            for (Group g : groups.values()) {
                if (!g.dirty || g.dueAt.isAfter(now)) continue;
                Instant morning = quietUntil(g.subs.get(0).getTimeZone(), now);
                if (morning != null) { g.dueAt = morning; continue; }
                g.dirty = false;
                g.lastSent = now;
                g.sent.addAll(g.names.keySet());
                ready.add(new Batch(g.recipient, g.kind, new ArrayList<>(g.names.values()), g.subs));
            }
        }
        for (Batch b : ready) send(b);
    }

    private void send(Batch b) {
        int sent = 0;
        for (PushSubscription s : b.subs()) {
            // Cada dispositivo en el idioma de la app de su cuenta
            String body;
            try {
                body = json.writeValueAsString(Map.of(
                        "title", "Tlahtolcalli",
                        "body", text(b.kind(), b.names(), s.getLang()),
                        "tag", topic(b.kind()),
                        "url", "/app/novedades"));
            } catch (JsonProcessingException e) {
                LOGGER.error("[seguidores] no se pudo armar el aviso: {}", e.getMessage());
                return;
            }
            switch (push.send(s.getEndpoint(), s.getP256dh(), s.getAuthKey(), topic(b.kind()), body, TTL_SECONDS)) {
                case SENT -> sent++;
                case GONE -> {
                    try { subsRepo.delete(s); } catch (Exception e) { LOGGER.warn("[seguidores] no se pudo borrar una suscripción vencida: {}", e.getMessage()); }
                }
                case FAILED -> LOGGER.warn("[seguidores] el servicio de push rechazó el aviso para userId={}", b.recipient());
            }
        }
        LOGGER.info("[seguidores] aviso {} a userId={} ({} personas, {} de {} dispositivos)",
                b.kind(), b.recipient(), b.names().size(), sent, b.subs().size());
    }

    /** null si ya se puede mandar; si es de noche en el teléfono, las 7:00 siguientes. */
    static Instant quietUntil(String timeZone, Instant now) {
        ZonedDateTime local = now.atZone(ReminderJob.zone(timeZone));
        LocalTime t = local.toLocalTime();
        if (!t.isBefore(ReminderJob.FIRST) && t.isBefore(ReminderJob.LAST)) return null;
        ZonedDateTime seven = local.with(ReminderJob.FIRST);
        if (!t.isBefore(ReminderJob.LAST)) seven = seven.plusDays(1);
        return seven.toInstant();
    }

    /** «hernan empezó a seguirte» · «hernan y 2 más empezaron a seguirte» · «hernan quiere seguirte» … */
    static String text(Kind kind, List<String> names) {
        return text(kind, names, com.tlahtolli.api.util.UiLang.ES);
    }

    /** Igual, en el idioma del dispositivo (es | en | pt). */
    static String text(Kind kind, List<String> names, String lang) {
        if (com.tlahtolli.api.util.UiLang.isPt(lang)) {
            String who = names.size() == 1 ? names.get(0) : names.get(0) + " e mais " + (names.size() - 1);
            if (kind == Kind.FOLLOW) return who + (names.size() == 1 ? " começou a seguir você" : " começaram a seguir você");
            return who + (names.size() == 1 ? " quer seguir você" : " querem seguir você");
        }
        if (com.tlahtolli.api.util.UiLang.isEn(lang)) {
            String who = names.size() == 1 ? names.get(0) : names.get(0) + " and " + (names.size() - 1) + " more";
            if (kind == Kind.FOLLOW) return who + (names.size() == 1 ? " started following you" : " started following you");
            return who + (names.size() == 1 ? " wants to follow you" : " want to follow you");
        }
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
        return (int) groups.values().stream().filter(g -> g.dirty).count();
    }
}
