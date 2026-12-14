package com.tlahtolli.api.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatCode;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.anyInt;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import java.time.Instant;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.test.util.ReflectionTestUtils;
import org.springframework.web.server.ResponseStatusException;

/** Límites de uso configurables desde el monitor (ct_settings). */
class RateLimitsTest {

    private AppSettings settings;
    private RateLimits limits;

    @BeforeEach
    void setUp() {
        settings = mock(AppSettings.class);
        when(settings.getInt(anyString(), anyInt())).thenAnswer(inv -> inv.getArgument(1));   // valores por defecto
        when(settings.getCachedInt(anyString(), anyInt())).thenAnswer(inv -> inv.getArgument(1));
        limits = new RateLimits(settings);
    }

    @Test
    @DisplayName("deja pasar hasta el máximo y luego responde 429 con el mensaje del límite")
    void blocksOverMax() {
        when(settings.getInt(eq("limit.search.max"), anyInt())).thenReturn(3);
        for (int i = 0; i < 3; i++) limits.check("search", 7);
        assertThatThrownBy(() -> limits.check("search", 7))
                .isInstanceOf(ResponseStatusException.class)
                .hasMessageContaining("429")
                .hasMessageContaining("Demasiadas búsquedas");
    }

    @Test
    @DisplayName("cada usuario y cada límite llevan su propia cuenta")
    void separateCounters() {
        when(settings.getInt(eq("limit.follow.max"), anyInt())).thenReturn(1);
        limits.check("follow", 1);
        assertThatCode(() -> limits.check("follow", 2)).doesNotThrowAnyException();
        assertThatCode(() -> limits.check("search", 1)).doesNotThrowAnyException();
        assertThatThrownBy(() -> limits.check("follow", 1)).isInstanceOf(ResponseStatusException.class);
    }

    @Test
    @DisplayName("el nuevo máximo vale sin reiniciar el servicio")
    void appliesNewMaxRightAway() {
        when(settings.getInt(eq("limit.report.max"), anyInt())).thenReturn(1);
        limits.check("report", 5);
        assertThatThrownBy(() -> limits.check("report", 5)).isInstanceOf(ResponseStatusException.class);
        when(settings.getInt(eq("limit.report.max"), anyInt())).thenReturn(5);
        assertThatCode(() -> limits.check("report", 5)).doesNotThrowAnyException();
    }

    @Test
    @DisplayName("reiniciar borra los contadores")
    void resetClears() {
        when(settings.getInt(eq("limit.export.max"), anyInt())).thenReturn(1);
        limits.check("export", 9);
        limits.reset();
        assertThatCode(() -> limits.check("export", 9)).doesNotThrowAnyException();
    }

    @Test
    @DisplayName("el reinicio periódico usa el intervalo del monitor (0 = nunca)")
    void periodicReset() {
        when(settings.getInt(eq("limit.search.max"), anyInt())).thenReturn(1);
        limits.check("search", 3);
        ReflectionTestUtils.setField(limits, "lastReset", Instant.now().minusSeconds(3600));

        when(settings.getCachedInt(eq("limit.reset_min"), anyInt())).thenReturn(0);
        limits.tick();
        assertThatThrownBy(() -> limits.check("search", 3)).isInstanceOf(ResponseStatusException.class);

        when(settings.getCachedInt(eq("limit.reset_min"), anyInt())).thenReturn(30);
        limits.tick();
        assertThatCode(() -> limits.check("search", 3)).doesNotThrowAnyException();
    }

    @Test
    @DisplayName("la revisión de cada minuto no consulta la base (Neon debe poder apagarse)")
    void tickDoesNotQuery() {
        limits.tick();
        limits.tick();
        verify(settings, never()).getInt(anyString(), anyInt());
        verify(settings, never()).all();
        verify(settings, never()).reload();
    }

    @Test
    @DisplayName("valores inválidos en ct_settings no dejan el límite en 0")
    void neverBelowOne() {
        when(settings.getInt(eq("limit.search.max"), anyInt())).thenReturn(0);
        when(settings.getInt(eq("limit.search.window_min"), anyInt())).thenReturn(-5);
        RateLimits.Bucket b = RateLimits.bucket("search");
        assertThat(limits.max(b)).isEqualTo(1);
        assertThat(limits.windowMin(b)).isEqualTo(1);
    }

    @Test
    @DisplayName("un límite desconocido es un error de programación")
    void unknownBucket() {
        assertThatThrownBy(() -> limits.check("nada", 1)).isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    @DisplayName("el estado para el monitor trae los seis límites con sus valores por defecto")
    void status() {
        assertThat(limits.status()).extracting(m -> m.get("name"))
                .containsExactly("search", "follow", "report", "export", "tianquiz", "social");
        assertThat(limits.status().get(0)).containsEntry("max", 30).containsEntry("windowMin", 1);
    }
}
