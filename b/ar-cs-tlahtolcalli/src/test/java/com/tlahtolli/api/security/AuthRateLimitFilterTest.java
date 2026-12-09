package com.tlahtolli.api.security;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.anyInt;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.clearInvocations;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.mock.web.MockHttpServletRequest;
import org.springframework.mock.web.MockHttpServletResponse;

import com.tlahtolli.api.service.AppSettings;

import jakarta.servlet.FilterChain;

class AuthRateLimitFilterTest {

    private AppSettings settings;
    private AuthRateLimitFilter filter;

    @BeforeEach
    void setUp() {
        settings = mock(AppSettings.class);
        when(settings.getInt(anyString(), anyInt())).thenAnswer(inv -> inv.getArgument(1));
        filter = new AuthRateLimitFilter(settings);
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

    @Test
    @DisplayName("usa los valores del monitor: máximo y tiempo de bloqueo")
    void configuredValues() throws Exception {
        when(settings.getInt(eq("auth.registro.max"), anyInt())).thenReturn(2);
        when(settings.getInt(eq("auth.registro.lock_min"), anyInt())).thenReturn(30);
        assertThat(call("POST", "/api/users", "3.3.3.3", 201).getStatus()).isEqualTo(201);
        assertThat(call("POST", "/api/users", "3.3.3.3", 201).getStatus()).isEqualTo(201);
        MockHttpServletResponse blocked = call("POST", "/api/users", "3.3.3.3", 201);
        assertThat(blocked.getStatus()).isEqualTo(429);
        long retry = Long.parseLong(blocked.getHeader("Retry-After"));
        assertThat(retry).isBetween(29 * 60L, 30 * 60L);
    }

    @Test
    @DisplayName("una IP bloqueada no lee ajustes (no despierta la base)")
    void blockedDoesNotReadSettings() throws Exception {
        for (int i = 0; i < 5; i++) call("POST", "/api/users", "2.2.2.2", 201);
        clearInvocations(settings);
        assertThat(call("POST", "/api/users", "2.2.2.2", 201).getStatus()).isEqualTo(429);
        verify(settings, never()).getInt(anyString(), anyInt());
    }

    @Test
    @DisplayName("reiniciar desde el monitor quita el bloqueo")
    void resetUnblocks() throws Exception {
        for (int i = 0; i < 5; i++) call("POST", "/api/users", "1.2.3.4", 201);
        assertThat(call("POST", "/api/users", "1.2.3.4", 201).getStatus()).isEqualTo(429);
        filter.reset();
        assertThat(call("POST", "/api/users", "1.2.3.4", 201).getStatus()).isEqualTo(201);
    }
}
