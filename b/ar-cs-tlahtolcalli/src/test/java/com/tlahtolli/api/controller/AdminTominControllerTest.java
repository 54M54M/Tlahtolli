package com.tlahtolli.api.controller;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.anyInt;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import java.util.List;
import java.util.Map;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

import com.tlahtolli.api.service.AppSettings;
import com.tlahtolli.api.service.TominService;
import com.tlahtolli.api.service.TominSettings;
import com.tlahtolli.api.support.FakeJdbc;

/** Monitor · premios y precios de tomīn. */
class AdminTominControllerTest {

    private AppSettings settings;
    private AdminTominController controller;
    private FakeJdbc jdbc;

    @BeforeEach
    void setUp() {
        settings = mock(AppSettings.class);
        when(settings.getInt(anyString(), anyInt())).thenAnswer(inv -> inv.getArgument(1));
        jdbc = new FakeJdbc();
        controller = new AdminTominController(settings, new TominService(jdbc, settings), jdbc);
    }

    @Test
    @DisplayName("lista todos los ajustes con su valor por defecto")
    @SuppressWarnings("unchecked")
    void lists() {
        List<Map<String, Object>> rows = (List<Map<String, Object>>) controller.get().get("settings");
        assertThat(rows).hasSize(TominSettings.ALL.size());
        assertThat(rows.get(0)).containsEntry("key", "tomin.leccion").containsEntry("value", 5);
    }

    @Test
    @DisplayName("guarda los valores dentro de rango")
    void saves() {
        controller.put(new AdminTominController.TominRequest(List.of(new AdminTominController.SettingValue("tianquiz.chimalli", 40))));
        verify(settings).put("tianquiz.chimalli", "40");
    }

    @Test
    @DisplayName("fuera de rango o clave desconocida: no guarda nada")
    void rejects() {
        assertThatThrownBy(() -> controller.put(new AdminTominController.TominRequest(List.of(
                new AdminTominController.SettingValue("tomin.leccion", 6),
                new AdminTominController.SettingValue("tianquiz.chimalli", 0)))))
                .hasMessageContaining("Chimalli");
        assertThatThrownBy(() -> controller.put(new AdminTominController.TominRequest(List.of(
                new AdminTominController.SettingValue("otra.cosa", 1))))).hasMessageContaining("desconocido");
        verify(settings, never()).put(anyString(), anyString());
    }

    @Test
    @DisplayName("ajuste manual: guarda el movimiento con su motivo")
    void adjust() {
        jdbc.on("select id from ta_users where id = ?", List.of(Map.of("id", 5)));
        jdbc.on("select id, username, email from ta_users where id = ?", List.of(Map.of("id", 5, "username", "ana", "email", "a@x")));
        controller.adjust(5, new AdminTominController.AdjustRequest(-20, "  devolución por error  "));
        assertThat(jdbc.calls("update ta_user_wallet set tomin = tomin + ?")).hasSize(1);
        Object[] args = jdbc.calls("insert into ta_tomin_moves (user_id, amount, reason, note)").get(0).args();
        assertThat(args).containsExactly(5, -20, "devolución por error");
    }

    @Test
    @DisplayName("ajuste manual: pide motivo, no deja el saldo negativo y no acepta 0")
    void adjustRules() {
        jdbc.on("select id from ta_users where id = ?", List.of(Map.of("id", 5)));
        assertThatThrownBy(() -> controller.adjust(5, new AdminTominController.AdjustRequest(10, " "))).hasMessageContaining("motivo");
        assertThatThrownBy(() -> controller.adjust(5, new AdminTominController.AdjustRequest(0, "x"))).hasMessageContaining("0");
        jdbc.on("update ta_user_wallet set tomin = tomin + ?", 0);
        assertThatThrownBy(() -> controller.adjust(5, new AdminTominController.AdjustRequest(-999, "x"))).hasMessageContaining("No tiene");
        jdbc.on("select id from ta_users where id = ?", List.of());
        assertThatThrownBy(() -> controller.adjust(6, new AdminTominController.AdjustRequest(5, "x"))).hasMessageContaining("no existe");
    }

    @Test
    @DisplayName("buscar cuentas: desde 2 letras")
    void search() {
        assertThat(controller.search("a")).isEmpty();
        controller.search("@An");
        Object[] args = jdbc.calls("from ta_users u left join ta_user_wallet w").get(0).args();
        assertThat(args).containsExactly("%an%", "%an%", "an");
    }
}
