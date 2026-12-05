package com.tlahtolli.api.controller;

import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.anyInt;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import java.util.List;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

import com.tlahtolli.api.controller.AdminLimitsController.LimitValue;
import com.tlahtolli.api.controller.AdminLimitsController.LimitsRequest;
import com.tlahtolli.api.service.AppSettings;
import com.tlahtolli.api.service.RateLimits;

/** Monitor · límites de uso. */
class AdminLimitsControllerTest {

    private AppSettings settings;
    private AdminLimitsController controller;

    @BeforeEach
    void setUp() {
        settings = mock(AppSettings.class);
        when(settings.getInt(anyString(), anyInt())).thenAnswer(inv -> inv.getArgument(1));
        controller = new AdminLimitsController(new RateLimits(settings), settings);
    }

    @Test
    @DisplayName("guarda máximo, ventana y reinicio en ct_settings")
    void saves() {
        controller.put(new LimitsRequest(List.of(new LimitValue("search", 50, 2)), 720));
        verify(settings).put("limit.search.max", "50");
        verify(settings).put("limit.search.window_min", "2");
        verify(settings).put("limit.reset_min", "720");
    }

    @Test
    @DisplayName("rechaza valores fuera de rango sin guardar nada")
    void rejectsOutOfRange() {
        assertThatThrownBy(() -> controller.put(new LimitsRequest(List.of(new LimitValue("search", 0, null)), null)))
                .isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> controller.put(new LimitsRequest(List.of(new LimitValue("follow", null, 5000)), null)))
                .isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> controller.put(new LimitsRequest(null, -1))).isInstanceOf(IllegalArgumentException.class);
        verify(settings, never()).put(anyString(), anyString());
    }

    @Test
    @DisplayName("un límite que no existe es 400")
    void unknown() {
        assertThatThrownBy(() -> controller.put(new LimitsRequest(List.of(new LimitValue("nada", 1, 1)), null)))
                .isInstanceOf(IllegalArgumentException.class);
    }
}
