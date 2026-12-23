package com.tlahtolli.api.push;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.times;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import java.time.Clock;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.ZoneId;
import java.time.ZoneOffset;
import java.util.List;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

import com.tlahtolli.api.entity.PushSubscription;
import com.tlahtolli.api.entity.User;
import com.tlahtolli.api.repository.PushSubscriptionRepository;
import com.tlahtolli.api.repository.UserRepository;

/** Recordatorios en memoria: la revisión de cada 10 minutos no debe despertar la base sin necesidad. */
class ReminderJobRunTest {

    private static final ZoneId MX = ZoneId.of("America/Mexico_City");

    private PushSubscriptionRepository subs;
    private UserRepository users;
    private WebPushService push;
    private User user;

    @BeforeEach
    void setUp() {
        subs = mock(PushSubscriptionRepository.class);
        users = mock(UserRepository.class);
        push = mock(WebPushService.class);
        when(push.enabled()).thenReturn(true);
        when(push.send(anyString())).thenReturn(WebPushService.Result.SENT);
        PushSubscription s = new PushSubscription();
        s.setId(1);
        s.setUserId(7);
        s.setEndpoint("https://push.example/1");
        s.setTimeZone("America/Mexico_City");
        when(subs.findAll()).thenReturn(List.of(s));
        user = new User();
        user.setId(7);
        when(users.findAllById(any())).thenReturn(List.of(user));
    }

    private static Clock at(String localDateTime) {
        return Clock.fixed(LocalDateTime.parse(localDateTime).atZone(MX).toInstant(), ZoneOffset.UTC);
    }

    private ReminderJob job(ReminderSubscriptions cache, String localDateTime) {
        return new ReminderJob(subs, users, push, cache, at(localDateTime));
    }

    @Test
    @DisplayName("de madrugada no se consulta la base, aunque la lista no esté cargada")
    void nightNoQueries() {
        ReminderSubscriptions cache = new ReminderSubscriptions(subs, at("2026-12-01T03:00"));
        job(cache, "2026-12-01T03:00").run();
        verify(subs, never()).findAll();
        verify(users, never()).findAllById(any());
    }

    @Test
    @DisplayName("antes de su hora se lee una vez y las vueltas siguientes no tocan la base")
    void cachedNoQueries() {
        ReminderSubscriptions cache = new ReminderSubscriptions(subs, at("2026-12-01T08:00"));
        cache.reload();
        job(cache, "2026-12-01T08:00").run();
        job(cache, "2026-12-01T08:10").run();
        job(cache, "2026-12-01T08:50").run();
        verify(subs, times(1)).findAll();
        verify(users, times(1)).findAllById(any());
        verify(push, never()).send(anyString());
    }

    @Test
    @DisplayName("si ya estudió hoy se lee una vez y no se vuelve a revisar hasta mañana")
    void studiedTodaySkipsDay() {
        user.setLastStudyDate(LocalDate.of(2026, 12, 1));
        ReminderSubscriptions cache = new ReminderSubscriptions(subs, at("2026-12-01T09:00"));
        cache.reload();
        job(cache, "2026-12-01T09:00").run();
        job(cache, "2026-12-01T15:00").run();
        job(cache, "2026-12-01T20:00").run();
        verify(users, times(1)).findAllById(any());
        verify(push, never()).send(anyString());
    }

    @Test
    @DisplayName("aviso enviado: se guarda solo la hora del envío y la siguiente vuelta no consulta")
    void sentMarksOnly() {
        ReminderSubscriptions cache = new ReminderSubscriptions(subs, at("2026-12-01T09:00"));
        cache.reload();
        job(cache, "2026-12-01T09:00").run();
        job(cache, "2026-12-01T09:10").run();
        verify(push, times(1)).send(anyString());
        verify(subs, times(1)).markSent(any(), any(), any());
        verify(users, times(1)).findAllById(any());
        assertThat(cache.all().get(0).getLastSent()).isEqualTo(LocalDate.of(2026, 12, 1));
    }

    @Test
    @DisplayName("cambió sus preferencias: se vuelve a revisar en la siguiente vuelta")
    void prefsChangedRechecks() {
        user.setNotifyReminder(false);
        ReminderSubscriptions cache = new ReminderSubscriptions(subs, at("2026-12-01T09:00"));
        cache.reload();
        job(cache, "2026-12-01T09:00").run();
        user.setNotifyReminder(true);
        cache.userChanged(7);
        job(cache, "2026-12-01T09:10").run();
        verify(users, times(2)).findAllById(any());
        verify(push, times(1)).send(anyString());
    }
}
