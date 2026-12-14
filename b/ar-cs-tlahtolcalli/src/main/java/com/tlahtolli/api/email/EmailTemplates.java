package com.tlahtolli.api.email;

/** Plantillas de correo (HTML sencillo, compatible con clientes de correo, y versión de texto). */
public final class EmailTemplates {

    private EmailTemplates() {}

    public record Mail(String subject, String html, String text) {}

    public static Mail verify(String name, String link, boolean changingEmail) {
        return verify(name, link, changingEmail, false);
    }

    /** en = la cuenta usa la app en inglés. */
    public static Mail verify(String name, String link, boolean changingEmail, boolean en) {
        String subject = en
                ? (changingEmail ? "Confirm your new email · Tlahtolcalli" : "Confirm your email · Tlahtolcalli")
                : (changingEmail ? "Confirma tu nuevo correo · Tlahtolcalli" : "Confirma tu correo · Tlahtolcalli");
        String intro = en
                ? (changingEmail
                    ? "You asked to use this email on your Tlahtolcalli account. Confirm it to finish the change."
                    : "Thanks for creating your Tlahtolcalli account. Confirm your email to protect your account.")
                : (changingEmail
                    ? "Pediste usar este correo en tu cuenta de Tlahtolcalli. Confírmalo para terminar el cambio."
                    : "Gracias por crear tu cuenta en Tlahtolcalli. Confirma tu correo para proteger tu cuenta.");
        String hello = en ? "Hi" : "Hola";
        String button = en ? "Confirm my email" : "Confirmar mi correo";
        String foot = en ? "The link expires in 24 hours. If you didn't ask for it, ignore this email.<br><br>If the button doesn't work, copy this link:"
                : "El enlace vence en 24 horas. Si tú no lo pediste, ignora este correo.<br><br>Si el botón no funciona, copia este enlace:";
        String html = """
            <!doctype html><html lang="%s"><body style="margin:0;padding:24px;background:#0e1517;font-family:Arial,Helvetica,sans-serif;color:#ece6da">
              <table role="presentation" width="100%%" cellspacing="0" cellpadding="0"><tr><td align="center">
                <table role="presentation" width="100%%" style="max-width:480px;background:#1f2d32;border-radius:12px;padding:28px" cellspacing="0" cellpadding="0">
                  <tr><td style="font-size:13px;letter-spacing:2px;text-transform:uppercase;color:#2bb59a;font-weight:bold">Tlahtolcalli</td></tr>
                  <tr><td style="padding-top:12px;font-size:20px;font-weight:bold">%s, %s</td></tr>
                  <tr><td style="padding-top:10px;font-size:15px;line-height:1.5;color:#a3ada9">%s</td></tr>
                  <tr><td style="padding:24px 0"><a href="%s" style="display:inline-block;background:#146b5b;color:#ffffff;text-decoration:none;font-weight:bold;padding:12px 22px;border-radius:8px">%s</a></td></tr>
                  <tr><td style="font-size:12px;line-height:1.5;color:#a3ada9">%s<br><span style="color:#2bb59a;word-break:break-all">%s</span></td></tr>
                </table>
              </td></tr></table>
            </body></html>
            """.formatted(en ? "en" : "es", hello, escape(name), intro, link, button, foot, link);
        String text = en
                ? "Hi, " + name + "\n\n" + intro + "\n\nConfirm here (expires in 24 hours):\n" + link
                    + "\n\nIf you didn't ask for it, ignore this email.\n\nTlahtolcalli"
                : "Hola, " + name + "\n\n" + intro + "\n\nConfirma aquí (vence en 24 horas):\n" + link
                    + "\n\nSi tú no lo pediste, ignora este correo.\n\nTlahtolcalli";
        return new Mail(subject, html, text);
    }

    public static Mail emailChangedNotice(String name, String newEmail) {
        return emailChangedNotice(name, newEmail, false);
    }

    public static Mail emailChangedNotice(String name, String newEmail, boolean en) {
        if (en) {
            String text = "Hi, " + name + "\n\nYour Tlahtolcalli account email was changed to " + newEmail
                    + ".\n\nIf it wasn't you, write to us at contacto.tlahtolcalli@gmail.com.\n\nTlahtolcalli";
            String html = "<p>Hi, " + escape(name) + "</p><p>Your Tlahtolcalli account email was changed to <b>"
                    + escape(newEmail) + "</b>.</p><p>If it wasn't you, write to us at contacto.tlahtolcalli@gmail.com.</p>";
            return new Mail("Your account email was changed · Tlahtolcalli", html, text);
        }
        String subject = "Se cambió el correo de tu cuenta · Tlahtolcalli";
        String text = "Hola, " + name + "\n\nEl correo de tu cuenta de Tlahtolcalli se cambió a " + newEmail
                + ".\n\nSi no fuiste tú, escríbenos a contacto.tlahtolcalli@gmail.com.\n\nTlahtolcalli";
        String html = "<p>Hola, " + escape(name) + "</p><p>El correo de tu cuenta de Tlahtolcalli se cambió a <b>"
                + escape(newEmail) + "</b>.</p><p>Si no fuiste tú, escríbenos a contacto.tlahtolcalli@gmail.com.</p>";
        return new Mail(subject, html, text);
    }

    public static Mail passwordReset(String name, String username, String link) {
        return passwordReset(name, username, link, false);
    }

    public static Mail passwordReset(String name, String username, String link, boolean en) {
        String subject = en ? "Create a new password · Tlahtolcalli" : "Crea una contraseña nueva · Tlahtolcalli";
        String intro = en
                ? "You asked to reset the password of your Tlahtolcalli account. Your username is <b>" + escape(username) + "</b>."
                : "Pediste restablecer la contraseña de tu cuenta de Tlahtolcalli. Tu usuario es <b>" + escape(username) + "</b>.";
        String hello = en ? "Hi" : "Hola";
        String button = en ? "Create new password" : "Crear contraseña nueva";
        String foot = en ? "The link expires in 1 hour and can only be used once. If you didn't ask for it, ignore this email: your password doesn't change.<br><br>If the button doesn't work, copy this link:"
                : "El enlace vence en 1 hora y solo se puede usar una vez. Si tú no lo pediste, ignora este correo: tu contraseña no cambia.<br><br>Si el botón no funciona, copia este enlace:";
        String html = """
            <!doctype html><html lang="%s"><body style="margin:0;padding:24px;background:#0e1517;font-family:Arial,Helvetica,sans-serif;color:#ece6da">
              <table role="presentation" width="100%%" cellspacing="0" cellpadding="0"><tr><td align="center">
                <table role="presentation" width="100%%" style="max-width:480px;background:#1f2d32;border-radius:12px;padding:28px" cellspacing="0" cellpadding="0">
                  <tr><td style="font-size:13px;letter-spacing:2px;text-transform:uppercase;color:#2bb59a;font-weight:bold">Tlahtolcalli</td></tr>
                  <tr><td style="padding-top:12px;font-size:20px;font-weight:bold">%s, %s</td></tr>
                  <tr><td style="padding-top:10px;font-size:15px;line-height:1.5;color:#a3ada9">%s</td></tr>
                  <tr><td style="padding:24px 0"><a href="%s" style="display:inline-block;background:#146b5b;color:#ffffff;text-decoration:none;font-weight:bold;padding:12px 22px;border-radius:8px">%s</a></td></tr>
                  <tr><td style="font-size:12px;line-height:1.5;color:#a3ada9">%s<br><span style="color:#2bb59a;word-break:break-all">%s</span></td></tr>
                </table>
              </td></tr></table>
            </body></html>
            """.formatted(en ? "en" : "es", hello, escape(name), intro, link, button, foot, link);
        String text = en
                ? "Hi, " + name + "\n\nYou asked to reset the password of your Tlahtolcalli account. Your username is "
                    + username + ".\n\nCreate a new password here (expires in 1 hour):\n" + link
                    + "\n\nIf you didn't ask for it, ignore this email: your password doesn't change.\n\nTlahtolcalli"
                : "Hola, " + name + "\n\nPediste restablecer la contraseña de tu cuenta de Tlahtolcalli. Tu usuario es "
                    + username + ".\n\nCrea una contraseña nueva aquí (vence en 1 hora):\n" + link
                    + "\n\nSi tú no lo pediste, ignora este correo: tu contraseña no cambia.\n\nTlahtolcalli";
        return new Mail(subject, html, text);
    }

    public static Mail passwordChangedNotice(String name) {
        return passwordChangedNotice(name, false);
    }

    public static Mail passwordChangedNotice(String name, boolean en) {
        if (en) {
            String text = "Hi, " + name + "\n\nThe password of your Tlahtolcalli account was changed."
                    + " For your security we signed you out on every device; sign in again with the new password."
                    + "\n\nIf it wasn't you, write to us at contacto.tlahtolcalli@gmail.com.\n\nTlahtolcalli";
            String html = "<p>Hi, " + escape(name) + "</p><p>The password of your Tlahtolcalli account was changed.</p>"
                    + "<p>For your security we signed you out on every device; sign in again with the new password.</p>"
                    + "<p>If it wasn't you, write to us at contacto.tlahtolcalli@gmail.com.</p>";
            return new Mail("Your password was changed · Tlahtolcalli", html, text);
        }
        String subject = "Se cambió tu contraseña · Tlahtolcalli";
        String text = "Hola, " + name + "\n\nLa contraseña de tu cuenta de Tlahtolcalli se cambió."
                + " Por seguridad cerramos tu sesión en todos los dispositivos; entra de nuevo con la contraseña nueva."
                + "\n\nSi no fuiste tú, escríbenos a contacto.tlahtolcalli@gmail.com.\n\nTlahtolcalli";
        String html = "<p>Hola, " + escape(name) + "</p><p>La contraseña de tu cuenta de Tlahtolcalli se cambió.</p>"
                + "<p>Por seguridad cerramos tu sesión en todos los dispositivos; entra de nuevo con la contraseña nueva.</p>"
                + "<p>Si no fuiste tú, escríbenos a contacto.tlahtolcalli@gmail.com.</p>";
        return new Mail(subject, html, text);
    }

    private static String escape(String s) {
        return s == null ? "" : s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;");
    }
}
