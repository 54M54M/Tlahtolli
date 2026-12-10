package com.tlahtolli.api.email;

/**
 * Envío de correos. La implementación se elige con la variable EMAIL_PROVIDER:
 *   console (por defecto) → imprime el correo en el log, para desarrollo local
 *   brevo                 → API HTTP de Brevo (Render gratis bloquea SMTP)
 */
public interface EmailSender {
    void send(String toEmail, String toName, String subject, String html, String text);

    /**
     * Igual que {@link #send(String, String, String, String, String)} pero con Reply-To: al responder
     * en Gmail, la respuesta va a esa dirección (p. ej. el usuario que mandó un reporte).
     * Las implementaciones que no lo soportan lo ignoran.
     */
    default void send(String toEmail, String toName, String subject, String html, String text, String replyTo) {
        send(toEmail, toName, subject, html, text);
    }
}
