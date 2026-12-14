package com.tlahtolli.api.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.anyInt;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

import java.util.Map;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.web.server.ResponseStatusException;

import com.fasterxml.jackson.databind.JsonNode;
import com.tlahtolli.api.support.FakeJdbc;

/** «Descargar mis datos» (DataExportService). */
class DataExportServiceTest {

    private FakeJdbc jdbc;
    private AppSettings settings;
    private DataExportService service;

    @BeforeEach
    void setUp() {
        jdbc = new FakeJdbc();
        settings = mock(AppSettings.class);
        when(settings.getInt(anyString(), anyInt())).thenAnswer(inv -> inv.getArgument(1));
        service = new DataExportService(jdbc, new RateLimits(settings));
    }

    @Test
    @DisplayName("arma todas las secciones con los datos de la cuenta")
    void sections() {
        jdbc.on("from ta_users u left join ct_languages", "{\"usuario\":\"me\",\"tiene_contrasena\":true}");
        jdbc.on("from ta_follows f join ta_users u on u.id = f.followed_id", "[{\"usuario\":\"nftl\",\"estado\":\"accepted\"}]");
        Map<String, Object> out = service.export(1);
        assertThat(out).containsKeys("generado", "cuenta", "estadisticas", "progreso", "historial_lecciones", "logros",
                "dias_estudiados", "energia", "tomin", "movimientos_tomin", "dias_cuidados_chimalli", "recordatorios", "sigues", "te_siguen", "bloqueados", "reportes_enviados", "creditos");
        assertThat(((JsonNode) out.get("cuenta")).get("usuario").asText()).isEqualTo("me");
        assertThat(((JsonNode) out.get("sigues")).get(0).get("usuario").asText()).isEqualTo("nftl");
    }

    @Test
    @DisplayName("nunca pide la contraseña, tokens ni las llaves de los avisos")
    void noSecrets() {
        service.export(1);
        String all = String.join("\n", jdbc.calls.stream().map(FakeJdbc.Call::sql).toList());
        assertThat(all).doesNotContain("ta_email_tokens").doesNotContain("p256dh").doesNotContain("auth_key")
                .doesNotContain("endpoint").doesNotContain("token_version");
        assertThat(all.replace("(u.password_hash is not null)", "")).doesNotContain("password_hash");
        assertThat(all.replace("(u.google_sub is not null)", "")).doesNotContain("google_sub");
    }

    @Test
    @DisplayName("una sección que falla sale vacía y no tumba la descarga")
    void sectionFails() {
        jdbc.on("from ta_user_energy", args -> { throw new IllegalStateException("sin tabla"); });
        Map<String, Object> out = service.export(1);
        assertThat(((JsonNode) out.get("energia")).isEmpty()).isTrue();
    }

    @Test
    @DisplayName("tiene su propio límite por hora")
    void rateLimited() {
        when(settings.getInt(eq("limit.export.max"), anyInt())).thenReturn(1);
        service.export(1);
        assertThatThrownBy(() -> service.export(1)).isInstanceOf(ResponseStatusException.class).hasMessageContaining("429");
    }
}
