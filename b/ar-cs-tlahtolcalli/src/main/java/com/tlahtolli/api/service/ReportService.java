package com.tlahtolli.api.service;

import java.time.ZoneId;
import java.time.ZonedDateTime;
import java.time.format.DateTimeFormatter;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.CompletableFuture;

import com.fasterxml.jackson.databind.ObjectMapper;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.core.env.Environment;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.web.server.ResponseStatusException;

import com.tlahtolli.api.controller.ReportController.ReportRequest;
import com.tlahtolli.api.email.EmailSender;

/**
 * Reportes de ejercicios y de perfiles: se guardan en ta_reports (pestaña Reportes del monitor) y además
 * se envían por correo en segundo plano.
 *   REPORT_EMAIL  destino de los reportes (por defecto contacto.tlahtolcalli@gmail.com)
 * Límite: RateLimits «report» (10 por hora por usuario por defecto; se cambia desde el monitor).
 * Asunto con [Revisar] para el filtro de Gmail (doc/gmail/filtros_gmail.xml).
 * Reply-To con el correo de quien reporta: «Responder» en Gmail y el script de borradores
 * (doc/gmail/borradores) le escriben directo al usuario.
 */
@Service
public class ReportService {

    private static final Logger log = LoggerFactory.getLogger(ReportService.class);
    private static final int MAX_TEXT = 500;
    private static final int MAX_COMMENT = 1000;
    private static final DateTimeFormatter WHEN = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm");

    private static final ObjectMapper JSON = new ObjectMapper();

    private final EmailSender sender;
    private final String to;
    private final JdbcTemplate jdbc;
    private final RateLimits limits;

    public ReportService(EmailSender sender, Environment env, JdbcTemplate jdbc, RateLimits limits) {
        this.sender = sender;
        this.to = env.getProperty("REPORT_EMAIL", "contacto.tlahtolcalli@gmail.com").trim();
        this.jdbc = jdbc;
        this.limits = limits;
    }

    public void send(Integer userId, String tokenUsername, ReportRequest r) {
        String username = currentUsername(userId, tokenUsername);
        List<String> reasons = r.reasons() == null ? List.of()
                : r.reasons().stream().filter(s -> s != null && !s.isBlank()).limit(6).map(s -> cut(s, 200)).toList();
        String comment = cut(r.comment(), MAX_COMMENT);
        if (reasons.isEmpty() && comment.isEmpty())
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Marca un motivo o escribe un comentario");
        limit(userId);

        Map<String, String> rows = new LinkedHashMap<>();
        rows.put("Usuario", cut(username, 100) + " (id " + userId + ")");
        rows.put("Idioma", cut(r.language(), 20));
        rows.put("Pantalla", cut(r.screen(), 60));
        rows.put("Nivel", r.levelId() == null ? "" : r.levelId().toString());
        rows.put("Unidad", r.unitId() == null ? "" : r.unitId().toString());
        rows.put("Ejercicio", (r.exerciseId() == null ? "generado" : "id " + r.exerciseId())
                + " · " + cut(r.exerciseType(), 30));
        rows.put("Instrucción", cut(r.question(), MAX_TEXT));
        rows.put("Frase", cut(r.prompt(), MAX_TEXT));
        rows.put("Opciones", r.options() == null ? ""
                : String.join(" | ", r.options().stream().limit(8).map(s -> cut(s, 120)).toList()));
        rows.put("Respuesta del usuario", cut(r.userAnswer(), MAX_TEXT));
        rows.put("Respuesta correcta", cut(r.correctAnswer(), MAX_TEXT));
        rows.put("Se tomó como", r.wasCorrect() == null ? "" : r.wasCorrect() ? "correcta" : "incorrecta");
        rows.put("Versión", cut(r.appVersion(), 30));
        rows.put("Fecha", ZonedDateTime.now(ZoneId.of("America/Mexico_City")).format(WHEN));

        String subject = "[Revisar] Ejercicio · " + (r.language() == null || r.language().isBlank() ? "app" : cut(r.language(), 20))
                + " · " + (reasons.isEmpty() ? "comentario" : reasons.get(0));
        save("exercise", userId, null, subject, reasons, comment, rows);
        String html = html("Reporte de un ejercicio", reasons, comment, rows);
        String text = text("Reporte de un ejercicio", reasons, comment, rows);
        String replyTo = emailOf(userId);

        CompletableFuture.runAsync(() -> {
            try {
                sender.send(to, "Tlahtolcalli", subject, html, text, replyTo);
            } catch (Exception e) {
                log.warn("[reportes] no se pudo enviar el reporte de {}: {}", userId, e.getMessage());
            }
        });
    }

    /** Reporte de un perfil (usuario ofensivo, suplantación, spam…). Mismo correo y mismo límite por hora. */
    public void sendProfile(Integer userId, String tokenUsername, Integer reportedId, String reportedUsername,
                            List<String> reasonsIn, String commentIn, String appVersion) {
        String username = currentUsername(userId, tokenUsername);
        List<String> reasons = reasonsIn == null ? List.of()
                : reasonsIn.stream().filter(x -> x != null && !x.isBlank()).limit(6).map(x -> cut(x, 200)).toList();
        String comment = cut(commentIn, MAX_COMMENT);
        if (reasons.isEmpty() && comment.isEmpty())
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Marca un motivo o escribe un comentario");
        limit(userId);

        Map<String, String> rows = new LinkedHashMap<>();
        rows.put("Perfil reportado", "@" + cut(reportedUsername, 100) + " (id " + reportedId + ")");
        rows.put("Reporta", cut(username, 100) + " (id " + userId + ")");
        rows.put("Versión", cut(appVersion, 30));
        rows.put("Fecha", ZonedDateTime.now(ZoneId.of("America/Mexico_City")).format(WHEN));
        String subject = "[Reportar] Perfil · @" + cut(reportedUsername, 40) + " · " + (reasons.isEmpty() ? "comentario" : reasons.get(0));
        save("profile", userId, reportedId, subject, reasons, comment, rows);
        String html = html("Reporte de un perfil", reasons, comment, rows);
        String text = text("Reporte de un perfil", reasons, comment, rows);
        String replyTo = emailOf(userId);
        CompletableFuture.runAsync(() -> {
            try {
                sender.send(to, "Tlahtolcalli", subject, html, text, replyTo);
            } catch (Exception e) {
                log.warn("[reportes] no se pudo enviar el reporte de perfil de {}: {}", userId, e.getMessage());
            }
        });
    }

    /** Correo de quien reporta (para el Reply-To); si no se encuentra, el reporte se envía sin él. */
    private String emailOf(Integer userId) {
        try {
            List<String> found = jdbc.queryForList("select email from ta_users where id = ?", String.class, userId);
            return found.isEmpty() ? null : found.get(0);
        } catch (Exception e) {
            log.warn("[reportes] no se pudo leer el correo de userId={}: {}", userId, e.getMessage());
            return null;
        }
    }

    private void limit(Integer userId) {
        limits.check("report", userId);
    }

    /** Lo guarda para el monitor; si falla (p. ej. falta la tabla) el correo se envía de todos modos. */
    private void save(String kind, Integer reporterId, Integer reportedId, String subject,
                      List<String> reasons, String comment, Map<String, String> rows) {
        try {
            Map<String, String> details = new LinkedHashMap<>();
            rows.forEach((k, v) -> { if (v != null && !v.isBlank()) details.put(k, v); });
            jdbc.update("""
                    insert into ta_reports (kind, reporter_id, reported_id, subject, reasons, comment, details)
                    values (?, ?, ?, ?, ?, ?, ?::jsonb)
                    """, kind, reporterId, reportedId, cut(subject, 200), String.join(" | ", reasons), comment,
                    JSON.writeValueAsString(details));
        } catch (Exception e) {
            log.error("[reportes] no se pudo guardar el reporte de {}: {}", reporterId, e.getMessage());
        }
    }

    private static String html(String title, List<String> reasons, String comment, Map<String, String> rows) {
        StringBuilder b = new StringBuilder("<h2 style=\"margin:0 0 12px\">" + esc(title) + "</h2>");
        b.append("<p><b>Motivos</b></p><ul>");
        if (reasons.isEmpty()) b.append("<li>(ninguno)</li>");
        reasons.forEach(s -> b.append("<li>").append(esc(s)).append("</li>"));
        b.append("</ul><p><b>Comentario</b></p><p style=\"white-space:pre-wrap\">")
                .append(comment.isEmpty() ? "(sin comentario)" : esc(comment)).append("</p>");
        b.append("<table cellpadding=\"6\" style=\"border-collapse:collapse;font-size:14px\">");
        rows.forEach((k, v) -> {
            if (v == null || v.isBlank()) return;
            b.append("<tr><td style=\"border:1px solid #ddd;color:#555\"><b>").append(esc(k))
                    .append("</b></td><td style=\"border:1px solid #ddd\">").append(esc(v)).append("</td></tr>");
        });
        return b.append("</table>").toString();
    }

    private static String text(String title, List<String> reasons, String comment, Map<String, String> rows) {
        StringBuilder b = new StringBuilder(title + "\n\nMotivos:\n");
        if (reasons.isEmpty()) b.append("- (ninguno)\n");
        reasons.forEach(s -> b.append("- ").append(s).append('\n'));
        b.append("\nComentario:\n").append(comment.isEmpty() ? "(sin comentario)" : comment).append("\n\n");
        rows.forEach((k, v) -> { if (v != null && !v.isBlank()) b.append(k).append(": ").append(v).append('\n'); });
        return b.toString();
    }

    private static String cut(String s, int max) {
        if (s == null) return "";
        String t = s.strip();
        return t.length() > max ? t.substring(0, max) + "…" : t;
    }

    private static String esc(String s) {
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
    }

    /**
     * Usuario actual de quien reporta. El del token es el que tenía al iniciar sesión: si después lo cambió
     * (p. ej. al entrar con Google y elegir su usuario) el token trae el viejo. Si la consulta falla, se usa el del token.
     */
    private String currentUsername(Integer userId, String fallback) {
        try {
            List<String> r = jdbc.queryForList("select username from ta_users where id = ?", String.class, userId);
            return r.isEmpty() || r.get(0) == null ? fallback : r.get(0);
        } catch (Exception e) {
            log.warn("[reportes] no se pudo leer el usuario actual de userId={}: {}", userId, e.getMessage());
            return fallback;
        }
    }
}
