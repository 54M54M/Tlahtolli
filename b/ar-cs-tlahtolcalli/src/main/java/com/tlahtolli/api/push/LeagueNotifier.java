package com.tlahtolli.api.push;

import java.time.Clock;
import java.time.Instant;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Random;
import java.util.concurrent.Executor;
import java.util.concurrent.Executors;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.tlahtolli.api.entity.PushSubscription;
import com.tlahtolli.api.entity.User;
import com.tlahtolli.api.repository.PushSubscriptionRepository;
import com.tlahtolli.api.repository.UserRepository;
import com.tlahtolli.api.service.LeagueService;
import com.tlahtolli.api.util.UiLang;

/**
 * Avisos de la tabla de la semana (los lunes, al cerrar la semana anterior): felicitación a los primeros puestos
 * (con EXP) y un mensaje de ánimo a los últimos (menos a los que quedaron en pausa). Solo a quien tiene encendidos
 * los avisos de seguidores (notify_follows), como los demás avisos de Novedades; de noche no salen.
 */
@Component
public class LeagueNotifier {

    private static final Logger LOGGER = LoggerFactory.getLogger(LeagueNotifier.class);
    static final int TTL_SECONDS = 12 * 3600;
    static final String URL = "/app/tabla-semana";

    private final PushSubscriptionRepository subsRepo;
    private final UserRepository users;
    private final WebPushService push;
    private final Clock clock;
    private final Executor executor;
    private final ObjectMapper json = new ObjectMapper();
    private final Random random = new Random();

    @Autowired
    public LeagueNotifier(PushSubscriptionRepository subsRepo, UserRepository users, WebPushService push) {
        this(subsRepo, users, push, Clock.systemUTC(), Executors.newSingleThreadExecutor(r -> {
            Thread t = new Thread(r, "league-push");
            t.setDaemon(true);
            return t;
        }));
    }

    LeagueNotifier(PushSubscriptionRepository subsRepo, UserRepository users, WebPushService push, Clock clock, Executor executor) {
        this.subsRepo = subsRepo;
        this.users = users;
        this.push = push;
        this.clock = clock;
        this.executor = executor;
    }

    public boolean enabled() {
        return push.enabled();
    }

    /** Manda los avisos que tocan, en segundo plano. */
    public void send(List<LeagueService.Result> results) {
        if (!push.enabled() || results.isEmpty()) return;
        executor.execute(() -> {
            Map<Integer, User> owners = new HashMap<>();
            users.findAllById(results.stream().map(LeagueService.Result::userId).toList()).forEach(u -> owners.put(u.getId(), u));
            int sent = 0;
            for (LeagueService.Result r : results) {
                String notice = LeagueService.notice(r);
                User u = owners.get(r.userId());
                if (notice == null || u == null || !u.isNotifyFollows()) continue;
                int variant = random.nextInt(2);
                if (deliver(r.userId(), lang -> text(notice, r.rank(), variant, lang))) sent++;
            }
            LOGGER.info("[tabla] avisos de la semana enviados a {} personas", sent);
        });
    }

    private boolean deliver(int userId, java.util.function.Function<String, String> text) {
        try {
            List<PushSubscription> subs = subsRepo.findByUserId(userId);
            if (subs.isEmpty()) return false;
            Instant now = clock.instant();
            if (FollowNotifier.quietUntil(subs.get(0).getTimeZone(), now) != null) return false;
            boolean any = false;
            for (PushSubscription s : subs) {
                String body = json.writeValueAsString(Map.of("title", "Tlahtolcalli", "body", text.apply(s.getLang()), "tag", "tabla", "url", URL));
                switch (push.send(s.getEndpoint(), s.getP256dh(), s.getAuthKey(), "tabla", body, TTL_SECONDS)) {
                    case SENT -> any = true;
                    case GONE -> {
                        try { subsRepo.delete(s); } catch (Exception e) { LOGGER.warn("[tabla] no se pudo borrar una suscripción vencida: {}", e.getMessage()); }
                    }
                    case FAILED -> LOGGER.warn("[tabla] el servicio de push rechazó el aviso para userId={}", userId);
                }
            }
            return any;
        } catch (Exception e) {
            LOGGER.warn("[tabla] no se pudo mandar el aviso a userId={}: {}", userId, e.getMessage());
            return false;
        }
    }

    /** Texto del aviso: notice = top | bottom; variant (0 o 1) elige uno de los dos mensajes de ánimo. */
    static String text(String notice, int rank, int variant, String lang) {
        if ("top".equals(notice)) {
            String medal = rank == 1 ? " 🥇" : rank == 2 ? " 🥈" : rank == 3 ? " 🥉" : "";
            if (UiLang.isPt(lang)) return rank <= 3
                    ? "Parabéns! Você ficou em " + rank + "º lugar na sua tabela da semana" + medal
                    : "Parabéns! Você ficou em " + rank + "º lugar nesta semana. Você está quase no pódio!";
            if (UiLang.isEn(lang)) return rank <= 3
                    ? "Congratulations! You finished " + ordinalEn(rank) + " in your weekly table" + medal
                    : "Congratulations! You finished " + ordinalEn(rank) + " this week. You're almost on the podium!";
            return rank <= 3
                    ? "¡Felicidades! Quedaste en " + ordinalEs(rank) + " lugar de tu tabla de la semana" + medal
                    : "¡Felicidades! Quedaste en " + ordinalEs(rank) + " lugar esta semana. ¡Ya casi llegas al podio!";
        }
        if (UiLang.isPt(lang)) return variant == 0
                ? "Esta semana não foi tão boa… mas não desanime! O importante não é uma sequência perfeita, e sim tentar de novo. Estou te esperando quando você estiver pronto."
                : "Esta semana não foi tão boa… e tudo bem. Todos temos dias difíceis; descanse um pouco e nesta semana retomamos o ritmo juntos.";
        if (UiLang.isEn(lang)) return variant == 0
                ? "This week didn't go so well… but don't give up! What matters isn't a perfect streak, it's trying again. I'll be here when you're ready."
                : "This week didn't go so well… and that's okay. We all have tough days; rest a little and this week we'll get back in rhythm together.";
        return variant == 0
                ? "Esta semana no te fue tan bien… ¡pero no te desanimes! Lo importante no es una racha perfecta, sino volverlo a intentar. Aquí te espero cuando estés listo."
                : "Esta semana no te fue tan bien… y no pasa nada. Todos tenemos días difíciles; descansa un poco y esta semana retomamos el ritmo juntos.";
    }

    /** 1.er · 2.º · 3.er · 4.º … */
    static String ordinalEs(int n) {
        return n == 1 || n == 3 ? n + ".er" : n + ".º";
    }

    /** 1st · 2nd · 3rd · 4th … (11th, 12th, 13th) */
    static String ordinalEn(int n) {
        int m100 = n % 100;
        if (m100 >= 11 && m100 <= 13) return n + "th";
        return switch (n % 10) {
            case 1 -> n + "st";
            case 2 -> n + "nd";
            case 3 -> n + "rd";
            default -> n + "th";
        };
    }
}
