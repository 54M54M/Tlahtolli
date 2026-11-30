package com.tlahtolli.api.security;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.mock.web.MockHttpServletRequest;
import org.springframework.mock.web.MockHttpServletResponse;

import jakarta.servlet.FilterChain;

class AuthRateLimitFilterTest {

    private AuthRateLimitFilter filter;

    @BeforeEach
    void setUp() {
        filter = new AuthRateLimitFilter();
    }

    /** Hace una petición; el "controlador" responde con el estado dado. */
    private MockHttpServletResponse call(String method, String path, String ip, int statusFromController) throws Exception {
        MockHttpServletRequest req = new MockHttpServletRequest(method, path);
        req.addHeader("X-Forwarded-For", "1.1.1.1, " + ip);
        MockHttpServletResponse res = new MockHttpServletResponse();
        FilterChain chain = (rq, rs) -> ((MockHttpServletResponse) rs).setStatus(statusFromController);
        filter.doFilter(req, res, chain);
        return res;
    }

    @Test
    @DisplayName("login: 10 fallos y el siguiente intento se bloquea con 429")
    void loginFailures() throws Exception {
        for (int i = 0; i < 10; i++) assertThat(call("POST", "/api/auth/login", "9.9.9.9", 401).getStatus()).isEqualTo(401);
        MockHttpServletResponse blocked = call("POST", "/api/auth/login", "9.9.9.9", 200);
        assertThat(blocked.getStatus()).isEqualTo(429);
        assertThat(blocked.getHeader("Retry-After")).isNotBlank();
        assertThat(blocked.getContentAsString()).contains("Demasiados intentos");
    }

    @Test
    @DisplayName("login correcto no cuenta como intento")
    void successfulLoginsDoNotCount() throws Exception {
        for (int i = 0; i < 30; i++) assertThat(call("POST", "/api/auth/login", "8.8.8.8", 200).getStatus()).isEqualTo(200);
    }

    @Test
    @DisplayName("registro: 5 por hora, cuenten o no")
    void registrationCountsAll() throws Exception {
        for (int i = 0; i < 5; i++) assertThat(call("POST", "/api/users", "7.7.7.7", 201).getStatus()).isEqualTo(201);
        assertThat(call("POST", "/api/users", "7.7.7.7", 201).getStatus()).isEqualTo(429);
    }

    @Test
    @DisplayName("el límite es por IP: la última de X-Forwarded-For")
    void perIp() throws Exception {
        for (int i = 0; i < 5; i++) call("POST", "/api/users", "6.6.6.6", 201);
        assertThat(call("POST", "/api/users", "6.6.6.6", 201).getStatus()).isEqualTo(429);
        assertThat(call("POST", "/api/users", "5.5.5.5", 201).getStatus()).isEqualTo(201);
    }

    @Test
    @DisplayName("otras rutas y métodos no se limitan")
    void otherRoutesUntouched() throws Exception {
        for (int i = 0; i < 20; i++) {
            assertThat(call("GET", "/api/users", "4.4.4.4", 200).getStatus()).isEqualTo(200);
            assertThat(call("POST", "/api/progress", "4.4.4.4", 401).getStatus()).isEqualTo(401);
        }
    }
}
