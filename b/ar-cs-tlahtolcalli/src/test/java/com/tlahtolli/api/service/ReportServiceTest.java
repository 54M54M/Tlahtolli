package com.tlahtolli.api.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.timeout;
import static org.mockito.Mockito.verify;

import java.util.List;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.mockito.ArgumentCaptor;
import org.springframework.mock.env.MockEnvironment;
import org.springframework.web.server.ResponseStatusException;

import com.tlahtolli.api.controller.ReportController.ReportRequest;
import com.tlahtolli.api.email.EmailSender;

class ReportServiceTest {

    private EmailSender sender;
    private ReportService service;

    @BeforeEach
    void setUp() {
        sender = mock(EmailSender.class);
        service = new ReportService(sender, new MockEnvironment().withProperty("REPORT_EMAIL", "reportes@test.mx"));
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
        verify(sender, timeout(2000)).send(eq("reportes@test.mx"), eq("Tlahtolcalli"), subject.capture(), html.capture(), anyString());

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
}
