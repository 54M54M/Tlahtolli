package com.tlahtolli.api.push;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.Executor;
import java.util.concurrent.Executors;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.tlahtolli.api.entity.PushSubscription;
import com.tlahtolli.api.repository.PushSubscriptionRepository;

/**
 * Avisos push de Novedades: invitaciones a racha y choques de mano. Quien llama revisa antes que la persona tenga
 * encendidos los avisos de seguidores (notify_follows).
 *
 * · Salen al momento, en segundo plano (sin frenar la petición).
 * · De noche (22:00 a 7:00 en el teléfono) no salen: queda el puntito rojo de Novedades.
 * · Sin repetir: la misma persona solo genera un aviso del mismo tipo cada 30 min para el mismo destinatario
 *   (chocar la mano a 3 novedades seguidas manda un solo aviso).
 *
 * No tiene tareas programadas: nada consulta la base si nadie usa la app.
 */
@Component
public class SocialNotifier {

    private static final Logger LOGGER = LoggerFactory.getLogger(SocialNotifier.class);
    static final Duration REPEAT = Duration.ofMinutes(30);
    static final int TTL_SECONDS = 12 * 3600;
    static final String URL = "/app/novedades";

    public enum Kind { INVITE, ACCEPTED, HIGH_FIVE }

    private final PushSubscriptionRepository subsRepo;
    private final WebPushService push;
    private final Clock clock;
    private final Executor executor;
    private final ObjectMapper json = new ObjectMapper();
    private final Map<String, Instant> recent = new HashMap<>();

    @Autowired
    public SocialNotifier(PushSubscriptionRepository subsRepo, WebPushService push) {
        this(subsRepo, push, Clock.systemUTC(), Executors.newSingleThreadExecutor(r -> {
            Thread t = new Thread(r, "social-push");
            t.setDaemon(true);
            return t;
        }));
    }

    SocialNotifier(PushSubscriptionRepository subsRepo, WebPushService push, Clock clock, Executor executor) {
        this.subsRepo = subsRepo;
        this.push = push;
        this.clock = clock;
        this.executor = executor;
    }

    /** Avisa a recipient de lo que hizo fromName. */
    public void notify(int recipient, int from, String fromName, Kind kind) {
        if (!push.enabled() || fromName == null || recipient == from) return;
        Instant now = clock.instant();
        String key = kind + "|" + from + "|" + recipient;
        synchronized (this) {
            recent.values().removeIf(t -> t.plus(REPEAT).isBefore(now));
            Instant last = recent.get(key);
            if (last != null && last.plus(REPEAT).isAfter(now)) return;
            recent.put(key, now);
        }
        executor.execute(() -> send(recipient, lang -> text(kind, fromName, lang), now));
    }

    private void send(int recipient, java.util.function.Function<String, String> text, Instant now) {
        try {
            List<PushSubscription> subs = subsRepo.findByUserId(recipient);
            if (subs.isEmpty()) return;
            if (FollowNotifier.quietUntil(subs.get(0).getTimeZone(), now) != null) {
                LOGGER.info("[novedades] aviso a userId={} no sale de noche; queda el puntito", recipient);
                return;
            }
            int sent = 0;
            for (PushSubscription s : subs) {
                // Cada dispositivo en el idioma de la app de su cuenta
                String body = json.writeValueAsString(Map.of("title", "Tlahtolcalli", "body", text.apply(s.getLang()), "tag", "novedades", "url", URL));
                switch (push.send(s.getEndpoint(), s.getP256dh(), s.getAuthKey(), "novedades", body, TTL_SECONDS)) {
                    case SENT -> sent++;
                    case GONE -> {
                        try { subsRepo.delete(s); } catch (Exception e) { LOGGER.warn("[novedades] no se pudo borrar una suscripción vencida: {}", e.getMessage()); }
                    }
                    case FAILED -> LOGGER.warn("[novedades] el servicio de push rechazó el aviso para userId={}", recipient);
                }
            }
            LOGGER.info("[novedades] aviso a userId={} ({} de {} dispositivos)", recipient, sent, subs.size());
        } catch (JsonProcessingException e) {
            LOGGER.error("[novedades] no se pudo armar el aviso: {}", e.getMessage());
        } catch (Exception e) {
            LOGGER.warn("[novedades] no se pudo mandar el aviso a userId={}: {}", recipient, e.getMessage());
        }
    }

    /** «hernan te invitó a una racha juntos» · «hernan aceptó tu racha» · «hernan te chocó la mano 🙌» */
    static String text(Kind kind, String name) {
        return text(kind, name, com.tlahtolli.api.util.UiLang.ES);
    }

    /** Igual, en el idioma del dispositivo (es | en | pt). */
    static String text(Kind kind, String name, String lang) {
        if (com.tlahtolli.api.util.UiLang.isPt(lang)) return switch (kind) {
            case INVITE -> name + " convidou você para uma sequência juntos";
            case ACCEPTED -> name + " aceitou sua sequência juntos 🔥";
            case HIGH_FIVE -> name + " bateu na sua mão 🙌";
        };
        if (com.tlahtolli.api.util.UiLang.isEn(lang)) return switch (kind) {
            case INVITE -> name + " invited you to a streak together";
            case ACCEPTED -> name + " accepted your streak together 🔥";
            case HIGH_FIVE -> name + " gave you a high five 🙌";
        };
        return switch (kind) {
            case INVITE -> name + " te invitó a una racha juntos";
            case ACCEPTED -> name + " aceptó tu racha juntos 🔥";
            case HIGH_FIVE -> name + " te chocó la mano 🙌";
        };
    }
}
