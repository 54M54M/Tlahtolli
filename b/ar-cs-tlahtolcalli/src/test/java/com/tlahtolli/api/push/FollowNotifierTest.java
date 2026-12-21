package com.tlahtolli.api.push;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.anyInt;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.contains;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.times;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.time.ZoneId;
import java.time.ZoneOffset;
import java.util.List;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

import com.tlahtolli.api.entity.PushSubscription;
import com.tlahtolli.api.push.FollowNotifier.Kind;
import com.tlahtolli.api.repository.PushSubscriptionRepository;

/** Avisos push de seguidores: agrupación, horario, sin repetir y sin consultas en la revisión. */
class FollowNotifierTest {

    /** Reloj que se puede adelantar. */
    static final class MutableClock extends Clock {
        Instant now;
        MutableClock(Instant now) { this.now = now; }
        void plus(Duration d) { now = now.plus(d); }
        @Override public ZoneId getZone() { return ZoneOffset.UTC; }
        @Override public Clock withZone(ZoneId zone) { return this; }
        @Override public Instant instant() { return now; }
    }

    private PushSubscriptionRepository subs;
    private WebPushService push;
    private MutableClock clock;
    private FollowNotifier notifier;

    @BeforeEach
    void setUp() {
        subs = mock(PushSubscriptionRepository.class);
        push = mock(WebPushService.class);
        when(push.enabled()).thenReturn(true);
        when(push.send(anyString(), anyString(), anyString(), anyString(), anyString(), anyInt()))
                .thenReturn(WebPushService.Result.SENT);
        PushSubscription s = new PushSubscription();
        s.setEndpoint("https://push.example/abc");
        s.setP256dh("p");
        s.setAuthKey("a");
        s.setTimeZone("America/Mexico_City");
        when(subs.findByUserId(2)).thenReturn(List.of(s));
        clock = new MutableClock(Instant.parse("2026-12-09T18:00:00Z"));   // 12:00 en CDMX
        notifier = new FollowNotifier(subs, push, clock, Runnable::run);
    }

    @Test
    @DisplayName("textos: uno, varios y solicitudes")
    void texts() {
        assertThat(FollowNotifier.text(Kind.FOLLOW, List.of("hernan"))).isEqualTo("hernan empezó a seguirte");
        assertThat(FollowNotifier.text(Kind.FOLLOW, List.of("hernan", "a", "b"))).isEqualTo("hernan y 2 más empezaron a seguirte");
        assertThat(FollowNotifier.text(Kind.REQUEST, List.of("hernan"))).isEqualTo("hernan quiere seguirte");
        assertThat(FollowNotifier.text(Kind.REQUEST, List.of("hernan", "a"))).isEqualTo("hernan y 1 más quieren seguirte");
        assertThat(FollowNotifier.text(Kind.FOLLOW, List.of("hernan", "a", "b"), "en")).isEqualTo("hernan and 2 more started following you");
        assertThat(FollowNotifier.text(Kind.FOLLOW, List.of("hernan", "a", "b"), "pt")).isEqualTo("hernan e mais 2 começaram a seguir você");
    }

    @Test
    @DisplayName("el primero sale al momento; los siguientes se juntan y actualizan el aviso cada 2 min")
    void immediateThenGroups() {
        notifier.followed(2, 10, "hernan", Kind.FOLLOW);
        verify(push).send(eq("https://push.example/abc"), eq("p"), eq("a"), eq("seguidores"),
                contains("hernan empezó a seguirte"), anyInt());

        clock.plus(Duration.ofSeconds(40));
        notifier.followed(2, 11, "ana", Kind.FOLLOW);
        notifier.followed(2, 12, "luis", Kind.FOLLOW);
        verify(push, never()).send(anyString(), anyString(), anyString(), anyString(), contains("y 2 más"), anyInt());

        clock.plus(Duration.ofMinutes(2));
        notifier.tick();
        verify(push).send(anyString(), anyString(), anyString(), eq("seguidores"),
                contains("hernan y 2 más empezaron a seguirte"), anyInt());
        assertThat(notifier.pendingCount()).isZero();

        clock.plus(Duration.ofMinutes(15));                                // ventana cerrada: el siguiente es aviso nuevo
        notifier.followed(2, 13, "sofi", Kind.FOLLOW);
        verify(push).send(anyString(), anyString(), anyString(), anyString(), contains("sofi empezó a seguirte"), anyInt());
    }

    @Test
    @DisplayName("si deja de seguir antes de que salga la actualización, no se cuenta")
    void cancelled() {
        notifier.followed(2, 10, "hernan", Kind.FOLLOW);
        notifier.followed(2, 11, "ana", Kind.FOLLOW);
        notifier.cancelled(2, 11);
        clock.plus(Duration.ofMinutes(3));
        notifier.tick();
        verify(push, times(1)).send(anyString(), anyString(), anyString(), anyString(), anyString(), anyInt());
    }

    @Test
    @DisplayName("seguir, dejar y volver a seguir: un solo aviso en 24 h")
    void noRepeat() {
        notifier.followed(2, 10, "hernan", Kind.FOLLOW);
        clock.plus(Duration.ofMinutes(3));
        notifier.tick();
        notifier.followed(2, 10, "hernan", Kind.FOLLOW);
        clock.plus(Duration.ofMinutes(3));
        notifier.tick();
        verify(push, times(1)).send(anyString(), anyString(), anyString(), anyString(), anyString(), anyInt());
        verify(subs, times(1)).findByUserId(2);
    }

    @Test
    @DisplayName("la revisión periódica no consulta la base")
    void tickDoesNotQuery() {
        notifier.tick();
        notifier.followed(2, 10, "hernan", Kind.FOLLOW);
        clock.plus(Duration.ofMinutes(3));
        notifier.tick();
        clock.plus(Duration.ofMinutes(30));
        notifier.tick();
        verify(subs, times(1)).findByUserId(2);
        verify(subs, never()).findAll();
    }

    @Test
    @DisplayName("sin suscripción o sin push activo no guarda nada")
    void nothingToDo() {
        notifier.followed(3, 10, "hernan", Kind.FOLLOW);                   // userId 3 sin suscripción
        assertThat(notifier.pendingCount()).isZero();

        when(push.enabled()).thenReturn(false);
        FollowNotifier off = new FollowNotifier(subs, push, clock, Runnable::run);
        PushSubscriptionRepository other = mock(PushSubscriptionRepository.class);
        new FollowNotifier(other, push, clock, Runnable::run).followed(2, 10, "hernan", Kind.FOLLOW);
        verifyNoInteractions(other);
        assertThat(off.pendingCount()).isZero();
    }
}
