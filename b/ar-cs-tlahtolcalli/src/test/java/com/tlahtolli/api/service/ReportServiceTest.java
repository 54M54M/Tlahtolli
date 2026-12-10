package com.tlahtolli.api.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.ArgumentMatchers.isNull;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.timeout;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;
import static org.mockito.ArgumentMatchers.anyInt;

import java.util.List;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.mockito.ArgumentCaptor;
import org.springframework.mock.env.MockEnvironment;
import org.springframework.web.server.ResponseStatusException;

import com.tlahtolli.api.controller.ReportController.ReportRequest;
import com.tlahtolli.api.email.EmailSender;
import com.tlahtolli.api.support.FakeJdbc;

class ReportServiceTest {

    private EmailSender sender;
    private FakeJdbc jdbc;
    private ReportService service;

    @BeforeEach
    void setUp() {
        sender = mock(EmailSender.class);
        jdbc = new FakeJdbc();
        AppSettings settings = mock(AppSettings.class);
        when(settings.getInt(anyString(), anyInt())).thenAnswer(inv -> inv.getArgument(1));
        service = new ReportService(sender, new MockEnvironment().withProperty("REPORT_EMAIL", "reportes@test.mx"),
                jdbc, new RateLimits(settings));
    }

    @Test
    @DisplayName("usa el usuario actual, no el del token (si lo cambió después de iniciar sesión)")
    void usesCurrentUsername() {
        jdbc.on("select username from ta_users", List.of("Itzcuin_Tlatoani"));
        service.send(27, "anthony", request(List.of("Mi respuesta debió ser aceptada"), ""));

        ArgumentCaptor<String> html = ArgumentCaptor.forClass(String.class);
        verify(sender, timeout(2000)).send(anyString(), anyString(), anyString(), html.capture(), anyString(), isNull());
        assertThat(html.getValue()).contains("Itzcuin_Tlatoani (id 27)").doesNotContain("anthony");
    }

    private ReportRequest request(List<String> reasons, String comment) {
        return new ReportRequest(reasons, comment, "Leccion", 3, null, 12, "multiple-choice",
                "Selecciona", "hola", List.of("Padiuxi", "<b>Guixi</b>"), "Guixi", "Padiuxi", false, "zai", "4.6.2");
    }

    @Test
    @DisplayName("envía el reporte al correo configurado con asunto [Revisar]")
    void sendsEmail() {
        service.send(1, "tester", request(List.of("Mi respuesta debió ser aceptada"), ""));

        ArgumentCaptor<String> subject = ArgumentCaptor.forClass(String.class);
        ArgumentCaptor<String> html = ArgumentCaptor.forClass(String.class);
        verify(sender, timeout(2000)).send(eq("reportes@test.mx"), eq("Tlahtolcalli"), subject.capture(), html.capture(), anyString(), isNull());

        assertThat(subject.getValue()).startsWith("[Revisar] Ejercicio · zai");
        assertThat(html.getValue()).contains("tester (id 1)").contains("&lt;b&gt;Guixi&lt;/b&gt;").doesNotContain("<b>Guixi</b>");
    }

    @Test
    @DisplayName("sin motivo ni comentario: 400")
    void requiresReasonOrComment() {
        assertThatThrownBy(() -> service.send(1, "tester", request(List.of(), "  ")))
                .isInstanceOf(ResponseStatusException.class)
                .hasMessageContaining("400");
    }

    @Test
    @DisplayName("más de 10 reportes por hora: 429")
    void rateLimited() {
        ReportRequest r = request(List.of(), "comentario");
        for (int i = 0; i < 10; i++) service.send(2, "tester", r);
        assertThatThrownBy(() -> service.send(2, "tester", r))
                .isInstanceOf(ResponseStatusException.class)
                .hasMessageContaining("429");
    }

    @Test
    @DisplayName("guarda el reporte de ejercicio para el monitor")
    void savesExercise() {
        service.send(3, "tester", request(List.of("Error de escritura"), "falta acento"));
        assertThat(jdbc.calls("insert into ta_reports")).singleElement().satisfies(c -> {
            assertThat(c.args()[0]).isEqualTo("exercise");
            assertThat(c.args()[1]).isEqualTo(3);
            assertThat(c.args()[2]).isNull();
            assertThat((String) c.args()[3]).startsWith("[Revisar] Ejercicio");
            assertThat(c.args()[4]).isEqualTo("Error de escritura");
            assertThat((String) c.args()[6]).contains("\"Idioma\":\"zai\"");
        });
    }

    @Test
    @DisplayName("guarda el reporte de perfil con la cuenta reportada")
    void savesProfile() {
        service.sendProfile(3, "tester", 9, "ofensivo", List.of("Usuario ofensivo", "Spam o publicidad"), "", "4.10.0");
        assertThat(jdbc.calls("insert into ta_reports")).singleElement().satisfies(c -> {
            assertThat(c.args()[0]).isEqualTo("profile");
            assertThat(c.args()[2]).isEqualTo(9);
            assertThat(c.args()[4]).isEqualTo("Usuario ofensivo | Spam o publicidad");
        });
    }

    @Test
    @DisplayName("si no se puede guardar, el correo se envía de todos modos")
    void emailEvenIfSaveFails() {
        jdbc.on("insert into ta_reports", args -> { throw new IllegalStateException("sin tabla"); });
        service.send(4, "tester", request(List.of("Otro"), ""));
        verify(sender, timeout(2000)).send(eq("reportes@test.mx"), eq("Tlahtolcalli"), anyString(), anyString(), anyString(), isNull());
    }

    @Test
    @DisplayName("pone de Reply-To el correo de quien reporta")
    void replyToReporter() {
        jdbc.on("select email from ta_users", List.of("tester@test.mx"));
        service.send(5, "tester", request(List.of("Otro"), ""));
        verify(sender, timeout(2000)).send(eq("reportes@test.mx"), eq("Tlahtolcalli"), anyString(), anyString(), anyString(),
                eq("tester@test.mx"));
    }

    @Test
    @DisplayName("reporte de perfil también lleva Reply-To")
    void replyToReporterProfile() {
        jdbc.on("select email from ta_users", List.of("tester@test.mx"));
        service.sendProfile(6, "tester", 9, "ofensivo", List.of("Spam o publicidad"), "", "4.10.0");
        verify(sender, timeout(2000)).send(eq("reportes@test.mx"), eq("Tlahtolcalli"), anyString(), anyString(), anyString(),
                eq("tester@test.mx"));
    }
}
