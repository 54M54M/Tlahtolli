package com.tlahtolli.api.push;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.anyInt;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.times;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import java.time.Clock;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.List;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

import com.tlahtolli.api.entity.PushSubscription;
import com.tlahtolli.api.repository.PushSubscriptionRepository;

/** Avisos de Novedades: invitaciones a racha y choques de mano. */
class SocialNotifierTest {

    @Test
    @DisplayName("textos de los avisos")
    void texts() {
        assertThat(SocialNotifier.text(SocialNotifier.Kind.INVITE, "ana")).isEqualTo("ana te invitó a una racha juntos");
        assertThat(SocialNotifier.text(SocialNotifier.Kind.HIGH_FIVE, "ana")).isEqualTo("ana te chocó la mano 🙌");
        assertThat(SocialNotifier.text(SocialNotifier.Kind.ACCEPTED, "ana")).contains("aceptó");
        // En inglés si el dispositivo tiene la app en inglés
        assertThat(SocialNotifier.text(SocialNotifier.Kind.HIGH_FIVE, "ana", "en")).isEqualTo("ana gave you a high five 🙌");
        // En portugués si el dispositivo tiene la app en portugués
        assertThat(SocialNotifier.text(SocialNotifier.Kind.HIGH_FIVE, "ana", "pt")).isEqualTo("ana bateu na sua mão 🙌");
    }

    @Test
    @DisplayName("varios choques seguidos de la misma persona mandan un solo aviso")
    void noRepeat() {
        PushSubscriptionRepository subs = mock(PushSubscriptionRepository.class);
        WebPushService push = mock(WebPushService.class);
        when(push.enabled()).thenReturn(true);
        PushSubscription s = mock(PushSubscription.class);
        when(s.getTimeZone()).thenReturn("America/Mexico_City");
        when(subs.findByUserId(2)).thenReturn(List.of(s));
        when(push.send(any(), any(), any(), anyString(), anyString(), anyInt())).thenReturn(WebPushService.Result.SENT);
        // 18:00 UTC = 12:00 en CDMX (no es de noche)
        Clock clock = Clock.fixed(Instant.parse("2026-12-12T18:00:00Z"), ZoneOffset.UTC);
        SocialNotifier n = new SocialNotifier(subs, push, clock, Runnable::run);
        n.notify(2, 1, "samuel", SocialNotifier.Kind.HIGH_FIVE);
        n.notify(2, 1, "samuel", SocialNotifier.Kind.HIGH_FIVE);
        n.notify(2, 1, "samuel", SocialNotifier.Kind.INVITE);
        verify(subs, times(2)).findByUserId(2);
    }

    @Test
    @DisplayName("de noche no sale")
    void quiet() {
        PushSubscriptionRepository subs = mock(PushSubscriptionRepository.class);
        WebPushService push = mock(WebPushService.class);
        when(push.enabled()).thenReturn(true);
        PushSubscription s = mock(PushSubscription.class);
        when(s.getTimeZone()).thenReturn("America/Mexico_City");
        when(subs.findByUserId(2)).thenReturn(List.of(s));
        Clock clock = Clock.fixed(Instant.parse("2026-12-12T08:00:00Z"), ZoneOffset.UTC);   // 2:00 en CDMX
        new SocialNotifier(subs, push, clock, Runnable::run).notify(2, 1, "samuel", SocialNotifier.Kind.HIGH_FIVE);
        verify(push, never()).send(any(), any(), any(), anyString(), anyString(), anyInt());
    }

    private static <T> T any() {
        return org.mockito.ArgumentMatchers.any();
    }
}
