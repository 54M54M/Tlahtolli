package com.tlahtolli.api.security;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.mock.env.MockEnvironment;

import com.tlahtolli.api.entity.User;

class TokenServiceTest {

    private static final String SECRET = "una-clave-de-prueba-de-mas-de-32-caracteres";
    private TokenService tokens;
    private User user;

    @BeforeEach
    void setUp() {
        tokens = new TokenService(new MockEnvironment().withProperty("JWT_SECRET", SECRET));
        user = new User();
        user.setId(7);
        user.setUsername("tester");
        user.setRole("admin");
        user.setTokenVersion(3);
    }

    @Test
    @DisplayName("un token emitido se valida y conserva los datos")
    void roundTrip() {
        TokenService.Claims c = tokens.parse(tokens.issue(user).token()).orElseThrow();
        assertThat(c.userId()).isEqualTo(7);
        assertThat(c.username()).isEqualTo("tester");
        assertThat(c.isAdmin()).isTrue();
        assertThat(c.tokenVersion()).isEqualTo(3);
    }

    @Test
    @DisplayName("sin rol, el token sale como user")
    void defaultRole() {
        user.setRole(null);
        assertThat(tokens.parse(tokens.issue(user).token()).orElseThrow().role()).isEqualTo("user");
    }

    @Test
    @DisplayName("token alterado, vencido o de otra clave: inválido")
    void rejectsInvalid() {
        String token = tokens.issue(user).token();
        String[] p = token.split("\\.");
        String tampered = p[0] + "." + p[1] + "x." + p[2];
        assertThat(tokens.parse(tampered)).isEmpty();
        assertThat(tokens.parse(tokens.issue(user, -10).token())).isEmpty();
        assertThat(tokens.parse("no.es.token")).isEmpty();
        assertThat(tokens.parse("")).isEmpty();

        TokenService other = new TokenService(new MockEnvironment().withProperty("JWT_SECRET", SECRET + "-otra"));
        assertThat(other.parse(token)).isEmpty();
    }

    @Test
    @DisplayName("JWT_SECRET corto o ausente: no arranca")
    void requiresSecret() {
        assertThatThrownBy(() -> new TokenService(new MockEnvironment().withProperty("JWT_SECRET", "corta")))
                .isInstanceOf(IllegalStateException.class);
        assertThatThrownBy(() -> new TokenService(new MockEnvironment())).isInstanceOf(IllegalStateException.class);
    }
}
