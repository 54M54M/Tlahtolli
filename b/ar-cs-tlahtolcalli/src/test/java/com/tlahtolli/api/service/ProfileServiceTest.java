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

import java.time.Instant;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.Set;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Nested;
import org.junit.jupiter.api.Test;
import org.springframework.test.util.ReflectionTestUtils;
import org.springframework.web.server.ResponseStatusException;

import com.tlahtolli.api.entity.User;
import com.tlahtolli.api.push.FollowNotifier;
import com.tlahtolli.api.repository.UserRepository;
import com.tlahtolli.api.support.FakeJdbc;

/** Perfiles: seguir, bloquear, buscar, sugerencias y avisos (ProfileService). */
class ProfileServiceTest {

    private static final int ME = 1;

    private FakeJdbc jdbc;
    private UserRepository users;
    private AppSettings settings;
    private FollowNotifier notifier;
    private ProfileService service;
    /** Pares bloqueador→bloqueado */
    private final Set<String> blocks = new HashSet<>();

    @BeforeEach
    void setUp() {
        jdbc = new FakeJdbc();
        users = mock(UserRepository.class);
        CourseAccess courses = mock(CourseAccess.class);
        when(courses.visibleLanguages()).thenReturn(List.of());
        settings = mock(AppSettings.class);
        when(settings.getInt(anyString(), anyInt())).thenAnswer(inv -> inv.getArgument(1));
        notifier = mock(FollowNotifier.class);
        service = new ProfileService(jdbc, users, courses, new RateLimits(settings), notifier);

        blocks.clear();
        jdbc.on("from ta_blocks where blocker_id = ? and blocked_id = ?",
                args -> blocks.contains(args[0] + ">" + args[1]) ? 1 : 0);
        user(ME, "me");
    }

    private User user(int id, String name) {
        User u = new User();
        u.setId(id);
        u.setUsername(name);
        when(users.findByUsernameIgnoreCase(name)).thenReturn(Optional.of(u));
        when(users.findById(id)).thenReturn(Optional.of(u));
        return u;
    }

    private void privateProfile(int id) {
        jdbc.on("select profile_public from ta_users where id = ?", args -> !Integer.valueOf(id).equals(args[0]));
    }

    private static int status(Throwable t) {
        return ((ResponseStatusException) t).getStatusCode().value();
    }

    @Nested
    @DisplayName("seguir")
    class Follow {

        @Test
        @DisplayName("perfil público: queda aceptado")
        void publicAccepted() {
            user(2, "nftl");
            assertThat(service.follow(ME, "nftl")).isEqualTo("accepted");
            assertThat(jdbc.calls("insert into ta_follows")).singleElement()
                    .satisfies(c -> assertThat(c.args()).containsExactly(ME, 2, "accepted"));
            verify(notifier).followed(2, ME, "me", FollowNotifier.Kind.FOLLOW);
        }

        @Test
        @DisplayName("perfil privado: queda como solicitud")
        void privatePending() {
            user(3, "priv");
            privateProfile(3);
            assertThat(service.follow(ME, "priv")).isEqualTo("pending");
            verify(notifier).followed(3, ME, "me", FollowNotifier.Kind.REQUEST);
        }

        @Test
        @DisplayName("con los avisos de seguidores apagados sigue, pero no avisa")
        void followsOff() {
            user(2, "nftl").setNotifyFollows(false);
            assertThat(service.follow(ME, "nftl")).isEqualTo("accepted");
            verify(notifier, never()).followed(anyInt(), anyInt(), anyString(), org.mockito.ArgumentMatchers.any());
        }

        @Test
        @DisplayName("si no se insertó nada (ya existía) no avisa")
        void noInsertNoNotice() {
            user(2, "nftl");
            jdbc.on("insert into ta_follows", 0);
            service.follow(ME, "nftl");
            verify(notifier, never()).followed(anyInt(), anyInt(), anyString(), org.mockito.ArgumentMatchers.any());
        }

        @Test
        @DisplayName("dejar de seguir quita a la persona del aviso pendiente")
        void unfollowCancels() {
            user(2, "nftl");
            service.unfollow(ME, "nftl");
            verify(notifier).cancelled(2, ME);
        }

        @Test
        @DisplayName("si ya lo sigue no inserta otra vez")
        void alreadyFollowing() {
            user(2, "nftl");
            jdbc.on("select status from ta_follows where follower_id = ? and followed_id = ?", List.of("accepted"));
            assertThat(service.follow(ME, "nftl")).isEqualTo("accepted");
            assertThat(jdbc.calls("insert into ta_follows")).isEmpty();
        }

        @Test
        @DisplayName("no puede seguirse a sí mismo")
        void notSelf() {
            assertThatThrownBy(() -> service.follow(ME, "me")).isInstanceOf(IllegalArgumentException.class);
        }

        @Test
        @DisplayName("con un bloqueo en cualquier sentido: 404")
        void blocked() {
            user(2, "nftl");
            blocks.add("2>" + ME);
            assertThatThrownBy(() -> service.follow(ME, "nftl")).satisfies(t -> assertThat(status(t)).isEqualTo(404));
            blocks.clear();
            blocks.add(ME + ">2");
            assertThatThrownBy(() -> service.follow(ME, "nftl")).satisfies(t -> assertThat(status(t)).isEqualTo(404));
        }

        @Test
        @DisplayName("respeta el límite de seguimientos del monitor")
        void rateLimited() {
            when(settings.getInt(eq("limit.follow.max"), anyInt())).thenReturn(1);
            user(2, "a");
            user(3, "b");
            service.follow(ME, "a");
            assertThatThrownBy(() -> service.follow(ME, "b")).satisfies(t -> assertThat(status(t)).isEqualTo(429));
        }

        @Test
        @DisplayName("una cuenta suspendida no existe para los demás")
        void suspended() {
            User u = user(2, "susp");
            ReflectionTestUtils.setField(u, "suspendedAt", Instant.now());
            assertThatThrownBy(() -> service.follow(ME, "susp")).satisfies(t -> assertThat(status(t)).isEqualTo(404));
            assertThatThrownBy(() -> service.profile(ME, "susp")).satisfies(t -> assertThat(status(t)).isEqualTo(404));
        }
    }

    @Nested
    @DisplayName("bloquear")
    class Block {

        @Test
        @DisplayName("bloquea y borra el seguimiento en ambos sentidos")
        void blocksAndUnfollows() {
            user(2, "nftl");
            service.block(ME, "nftl");
            assertThat(jdbc.calls("insert into ta_blocks")).singleElement()
                    .satisfies(c -> assertThat(c.args()).containsExactly(ME, 2));
            assertThat(jdbc.calls("delete from ta_follows")).singleElement()
                    .satisfies(c -> assertThat(c.args()).containsExactly(ME, 2, 2, ME));
        }

        @Test
        @DisplayName("no puede bloquearse a sí mismo")
        void notSelf() {
            assertThatThrownBy(() -> service.block(ME, "me")).isInstanceOf(IllegalArgumentException.class);
        }

        @Test
        @DisplayName("quien me bloqueó no existe para mí")
        void blockedMe() {
            user(2, "nftl");
            blocks.add("2>" + ME);
            assertThatThrownBy(() -> service.profile(ME, "nftl")).satisfies(t -> assertThat(status(t)).isEqualTo(404));
        }

        @Test
        @DisplayName("a quien bloqueé solo lo puedo desbloquear")
        void iBlocked() {
            user(2, "nftl");
            blocks.add(ME + ">2");
            Map<String, Object> p = service.profile(ME, "nftl");
            assertThat(p).containsEntry("blockedByMe", true).containsEntry("username", "nftl").doesNotContainKey("streak");
        }

        @Test
        @DisplayName("no se puede reportar a uno mismo ni a quien me bloqueó")
        void reportable() {
            user(2, "nftl");
            assertThat(service.reportable(ME, "nftl")).isEqualTo(2);
            assertThatThrownBy(() -> service.reportable(ME, "me")).satisfies(t -> assertThat(status(t)).isEqualTo(404));
            blocks.add("2>" + ME);
            assertThatThrownBy(() -> service.reportable(ME, "nftl")).satisfies(t -> assertThat(status(t)).isEqualTo(404));
        }
    }

    @Nested
    @DisplayName("buscar")
    class Search {

        @Test
        @DisplayName("menos de 3 letras: no consulta")
        void tooShort() {
            assertThat(service.search(ME, "ab")).isEmpty();
            assertThat(service.search(ME, "@ab")).isEmpty();
            assertThat(jdbc.calls).isEmpty();
        }

        @Test
        @DisplayName("empieza con…, sin mí ni suspendidos, y escapa % y _")
        void escapesLike() {
            service.search(ME, "@Te_t%");
            assertThat(jdbc.calls("from ta_users where lower(username) like ?")).singleElement().satisfies(c -> {
                assertThat(c.sql()).contains("suspended_at is null");
                assertThat(c.args()).containsExactly("te\\_t\\%%", ME, "te_t%");
            });
        }

        @Test
        @DisplayName("oculta a quien está bloqueado en cualquier sentido")
        void hidesBlocked() {
            jdbc.on("from ta_users where lower(username) like ?", List.of(2, 3));
            jdbc.on("union select blocker_id from ta_blocks where blocked_id = ?", List.of(3));
            jdbc.on("from ta_users u", List.of(row(2, "nftl", false), row(3, "blk", false)));
            List<Map<String, Object>> r = service.search(ME, "abc");
            assertThat(r).extracting(m -> m.get("username")).containsExactly("nftl");
            assertThat(r.get(0)).doesNotContainKey("id");
        }

        @Test
        @DisplayName("respeta el límite de búsquedas del monitor")
        void rateLimited() {
            when(settings.getInt(eq("limit.search.max"), anyInt())).thenReturn(2);
            service.search(ME, "abc");
            service.search(ME, "abcd");
            assertThatThrownBy(() -> service.search(ME, "abcde")).satisfies(t -> assertThat(status(t)).isEqualTo(429));
        }
    }

    @Nested
    @DisplayName("sugerencias")
    class Suggestions {

        @Test
        @DisplayName("de 10 en 10, con amigos en común, «te sigue» y si es privado")
        void pageOfTen() {
            List<Map<String, Object>> ranked = new ArrayList<>();
            List<Map<String, Object>> rows = new ArrayList<>();
            for (int i = 0; i < 11; i++) {
                ranked.add(Map.of("id", 10 + i, "mutual", 11 - i));
                rows.add(row(10 + i, "u" + i, i == 0));
            }
            rows.set(1, Map.of("id", 11, "username", "u1", "total_xp", 0, "user_level", 1, "follows_me", false, "profile_public", false));
            // La regla más nueva se revisa primero: la de sugerencias va después porque su SQL también tiene «from ta_users u»
            jdbc.on("from ta_users u", rows);
            jdbc.on("with mine as", ranked);

            Map<String, Object> out = service.suggestions(ME, 0);
            @SuppressWarnings("unchecked")
            List<Map<String, Object>> items = (List<Map<String, Object>>) out.get("items");
            assertThat(out).containsEntry("hasMore", true);
            assertThat(items).hasSize(10);
            assertThat(items.get(0)).containsEntry("username", "u0").containsEntry("mutual", 11).containsEntry("followsMe", true)
                    .doesNotContainKey("id");
            assertThat(items.get(1)).containsEntry("isPublic", false);
        }

        @Test
        @DisplayName("la consulta excluye seguidos, bloqueos y suspendidos, y solo usa listas de perfiles públicos")
        void queryRules() {
            service.suggestions(ME, 0);
            assertThat(jdbc.calls("with mine as")).singleElement().satisfies(c -> {
                String sql = c.sql().replaceAll("\\s+", " ");
                assertThat(sql).contains("s.profile_public = true")
                        .contains("u.suspended_at is null")
                        .contains("not exists (select 1 from ta_follows x where x.follower_id = ? and x.followed_id = r.id)")
                        .contains("from ta_blocks b");
                Object[] a = c.args();
                assertThat(a[a.length - 2]).isEqualTo(11);   // 10 + 1 para saber si hay más
            });
        }

        @Test
        @DisplayName("el desplazamiento no baja de 0 ni pasa de 200")
        void clampsOffset() {
            service.suggestions(ME, -5);
            service.suggestions(ME, 9999);
            List<FakeJdbc.Call> calls = jdbc.calls("with mine as");
            assertThat(calls.get(0).args()[calls.get(0).args().length - 1]).isEqualTo(0);
            assertThat(calls.get(1).args()[calls.get(1).args().length - 1]).isEqualTo(200);
        }

        @Test
        @DisplayName("sin resultados: lista vacía y sin «ver más»")
        void empty() {
            assertThat(service.suggestions(ME, 0)).containsEntry("hasMore", false).containsEntry("items", List.of());
        }
    }

    @Test
    @DisplayName("puntito rojo: solicitudes + seguidores nuevos")
    void notice() {
        jdbc.on("count(1) filter (where f.status = 'pending')", Map.of("requests", 2L, "followers", 1L));
        assertThat(service.notice(ME)).containsEntry("requests", 2).containsEntry("newFollowers", 1).containsEntry("total", 3);
        service.seen(ME);
        assertThat(jdbc.calls("update ta_users set social_seen_at = now()")).hasSize(1);
    }

    @Test
    @DisplayName("puntito rojo: también invitaciones a racha y choques de mano")
    void noticeNovedades() {
        jdbc.on("count(1) filter (where f.status = 'pending')", Map.of("requests", 0L, "followers", 1L));
        jdbc.on("from ta_friend_streaks s", Map.of("invites", 1L, "fives", 2L));
        assertThat(service.notice(ME)).containsEntry("invites", 1).containsEntry("highFives", 2).containsEntry("total", 4);
    }

    private static Map<String, Object> row(int id, String name, boolean followsMe) {
        return Map.of("id", id, "username", name, "total_xp", 0, "user_level", 1, "follows_me", followsMe, "profile_public", true);
    }
}
