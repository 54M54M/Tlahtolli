package com.tlahtolli.api.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.anyInt;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import java.time.LocalDate;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.Set;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.web.server.ResponseStatusException;

import com.tlahtolli.api.entity.User;
import com.tlahtolli.api.push.SocialNotifier;
import com.tlahtolli.api.repository.UserRepository;
import com.tlahtolli.api.support.FakeJdbc;

/** Novedades: tabla de la semana, rachas con amigos y choques de mano (FriendsService). */
class FriendsServiceTest {

    private static final int ME = 1;
    private static final int ANA = 2;
    private static final LocalDate TODAY = LocalDate.of(2026, 12, 12);   // sábado

    private FakeJdbc jdbc;
    private UserRepository users;
    private SocialNotifier notifier;
    private FriendsService service;

    @BeforeEach
    void setUp() {
        jdbc = new FakeJdbc();
        users = mock(UserRepository.class);
        notifier = mock(SocialNotifier.class);
        AppSettings settings = mock(AppSettings.class);
        when(settings.getInt(anyString(), anyInt())).thenAnswer(inv -> inv.getArgument(1));
        service = new FriendsService(jdbc, users, new RateLimits(settings), notifier, mock(ProfileService.class));
        user(ME, "samuel", true);
        user(ANA, "ana", true);
    }

    private void user(int id, String name, boolean notify) {
        User u = new User();
        u.setId(id);
        u.setUsername(name);
        u.setNotifyFollows(notify);
        when(users.findById(id)).thenReturn(Optional.of(u));
        when(users.findByUsernameIgnoreCase(name)).thenReturn(Optional.of(u));
    }

    @Test
    @DisplayName("la semana empieza el lunes")
    void monday() {
        assertThat(FriendsService.monday(TODAY)).isEqualTo(LocalDate.of(2026, 12, 7));
        assertThat(FriendsService.monday(LocalDate.of(2026, 12, 7))).isEqualTo(LocalDate.of(2026, 12, 7));
    }

    @Test
    @DisplayName("tabla: ordena por EXP, empates comparten lugar y marca mi renglón")
    void rank() {
        List<Map<String, Object>> rows = FriendsService.rank(ME, List.of(
                Map.of("id", 3, "username", "xochi", "xp", 120L),
                Map.of("id", ME, "username", "samuel", "xp", 298L),
                Map.of("id", ANA, "username", "ana", "xp", 298L),
                Map.of("id", 4, "username", "itzcuin", "xp", 412L)));
        assertThat(rows).extracting(r -> r.get("username")).containsExactly("itzcuin", "ana", "samuel", "xochi");
        assertThat(rows).extracting(r -> r.get("rank")).containsExactly(1, 2, 2, 4);
        assertThat(rows.get(2)).containsEntry("me", true);
        assertThat(rows.get(1)).containsEntry("me", false);
    }

    @Test
    @DisplayName("racha con amigo: días seguidos que estudiaron los dos, hasta hoy o ayer")
    void runLength() {
        Set<LocalDate> both = Set.of(TODAY.minusDays(1), TODAY.minusDays(2), TODAY.minusDays(3), TODAY.minusDays(5));
        assertThat(FriendsService.runLength(both, TODAY)).isEqualTo(3);          // hoy todavía no: sigue viva
        assertThat(FriendsService.runLength(Set.of(TODAY, TODAY.minusDays(1)), TODAY)).isEqualTo(2);
        assertThat(FriendsService.runLength(Set.of(TODAY.minusDays(2)), TODAY)).isZero();   // se apagó
        assertThat(FriendsService.runLength(Set.of(), TODAY)).isZero();
    }

    @Test
    @DisplayName("invitar: solo a amigos mutuos, y avisa si tiene los avisos encendidos")
    void invite() {
        jdbc.on("from ta_follows f join ta_follows g", 1);
        jdbc.on("select id from ta_friend_streaks where user_a", 7);
        Map<String, Object> r = service.invite(ME, "ana");
        assertThat(r).containsEntry("status", "pending");
        assertThat(jdbc.calls("insert into ta_friend_streaks")).hasSize(1);
        assertThat(jdbc.calls("insert into ta_friend_streaks").get(0).args()).containsExactly(ME, ANA, ME);
        verify(notifier).notify(ANA, ME, "samuel", SocialNotifier.Kind.INVITE);
    }

    @Test
    @DisplayName("invitar a quien no me sigue de vuelta: error y sin aviso")
    void inviteNotFriend() {
        jdbc.on("from ta_follows f join ta_follows g", 0);
        assertThatThrownBy(() -> service.invite(ME, "ana")).hasMessageContaining("se siguen");
        verify(notifier, never()).notify(anyInt(), anyInt(), anyString(), org.mockito.ArgumentMatchers.any());
    }

    @Test
    @DisplayName("si él ya me había invitado, invitarlo acepta la racha")
    void inviteAcceptsPending() {
        jdbc.on("from ta_follows f join ta_follows g", 1);
        jdbc.on("select id, status, inviter_id from ta_friend_streaks", List.of(Map.of("id", 7, "status", "pending", "inviter_id", ANA)));
        jdbc.on("select inviter_id from ta_friend_streaks", List.of(Map.of("inviter_id", ANA)));
        assertThat(service.invite(ME, "ana")).containsEntry("status", "active");
        assertThat(jdbc.calls("update ta_friend_streaks set status = 'active'")).hasSize(1);
        verify(notifier).notify(ANA, ME, "samuel", SocialNotifier.Kind.ACCEPTED);
    }

    @Test
    @DisplayName("aceptar una invitación que no existe (o que yo mandé): 404")
    void acceptMissing() {
        assertThatThrownBy(() -> service.accept(ME, 9)).isInstanceOf(ResponseStatusException.class);
    }

    @Test
    @DisplayName("chocar la mano: una vez por novedad y avisa al dueño")
    void highFive() {
        jdbc.on("select user_id from ta_friend_events", List.of(ANA));
        jdbc.on("from ta_follows f join ta_follows g", 1);
        jdbc.on("select count(1) from ta_high_fives where event_id", 3);
        assertThat(service.highFive(ME, 50)).containsEntry("fives", 3).containsEntry("mine", true);
        verify(notifier).notify(ANA, ME, "samuel", SocialNotifier.Kind.HIGH_FIVE);

        // Repetido: el insert no agrega nada y no vuelve a avisar
        jdbc.on("insert into ta_high_fives", 0);
        service.highFive(ME, 50);
        verify(notifier).notify(eq(ANA), eq(ME), eq("samuel"), eq(SocialNotifier.Kind.HIGH_FIVE));
    }

    @Test
    @DisplayName("chocar la mano: no a mí mismo ni a quien no es amigo mutuo")
    void highFiveRules() {
        jdbc.on("select user_id from ta_friend_events", List.of(ME));
        assertThatThrownBy(() -> service.highFive(ME, 50)).hasMessageContaining("ti mismo");
        jdbc.on("select user_id from ta_friend_events", List.of(ANA));
        jdbc.on("from ta_follows f join ta_follows g", 0);
        assertThatThrownBy(() -> service.highFive(ME, 50)).isInstanceOf(ResponseStatusException.class);
        jdbc.on("select user_id from ta_friend_events", List.of());
        assertThatThrownBy(() -> service.highFive(ME, 50)).hasMessageContaining("ya no existe");
    }

    @Test
    @DisplayName("sin avisos de seguidores: choca la mano pero no manda push")
    void highFiveQuiet() {
        user(ANA, "ana", false);
        jdbc.on("select user_id from ta_friend_events", List.of(ANA));
        jdbc.on("from ta_follows f join ta_follows g", 1);
        service.highFive(ME, 50);
        verify(notifier, never()).notify(anyInt(), anyInt(), anyString(), org.mockito.ArgumentMatchers.any());
    }

    @Test
    @DisplayName("una novedad con nombre largo se corta a 200 letras")
    void recordTrims() {
        service.record(ME, FriendsService.EventKind.ACHIEVEMENT, 3, "x".repeat(250));
        Object[] args = jdbc.calls("insert into ta_friend_events").get(0).args();
        assertThat(args[1]).isEqualTo("achievement");
        assertThat(((String) args[3])).hasSize(200);
    }

    @Test
    @DisplayName("reto de racha cumplido: se lee de la etiqueta del premio")
    void goalDays() {
        assertThat(LessonCompletionFacade.goalDays(TominService.GOAL_LABEL + "30 días")).isEqualTo(30);
        assertThat(LessonCompletionFacade.goalDays("Lección terminada")).isNull();
        assertThat(LessonCompletionFacade.goalDays(null)).isNull();
    }
}
