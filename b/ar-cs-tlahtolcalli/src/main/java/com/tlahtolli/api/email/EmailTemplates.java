package com.tlahtolli.api.email;

import com.tlahtolli.api.util.UiLang;

/** Plantillas de correo (HTML sencillo, compatible con clientes de correo, y versión de texto), en es | en | pt. */
public final class EmailTemplates {

    private EmailTemplates() {}

    public record Mail(String subject, String html, String text) {}

    /** Idioma de la plantilla: el de la app de la cuenta (es | en | pt). */
    private static String l(boolean en) {
        return en ? UiLang.EN : UiLang.ES;
    }

    /** Elige el texto según el idioma: es, en, pt. */
    private static String pick(String lang, String es, String en, String pt) {
        return switch (UiLang.of(lang)) {
            case UiLang.EN -> en;
            case UiLang.PT -> pt;
            default -> es;
        };
    }

    private static final String SUPPORT = "contacto.tlahtolcalli@gmail.com";

    private static String layout(String lang, String hello, String name, String intro, String link, String button, String foot) {
        return """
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
            """.formatted(UiLang.of(lang), hello, escape(name), intro, link, button, foot, link);
    }

    // ── Confirmar correo ──

    public static Mail verify(String name, String link, boolean changingEmail) {
        return verify(name, link, changingEmail, UiLang.ES);
    }

    /** en = la cuenta usa la app en inglés. */
    public static Mail verify(String name, String link, boolean changingEmail, boolean en) {
        return verify(name, link, changingEmail, l(en));
    }

    public static Mail verify(String name, String link, boolean changingEmail, String lang) {
        String subject = changingEmail
                ? pick(lang, "Confirma tu nuevo correo · Tlahtolcalli", "Confirm your new email · Tlahtolcalli", "Confirme seu novo e-mail · Tlahtolcalli")
                : pick(lang, "Confirma tu correo · Tlahtolcalli", "Confirm your email · Tlahtolcalli", "Confirme seu e-mail · Tlahtolcalli");
        String intro = changingEmail
                ? pick(lang, "Pediste usar este correo en tu cuenta de Tlahtolcalli. Confírmalo para terminar el cambio.",
                        "You asked to use this email on your Tlahtolcalli account. Confirm it to finish the change.",
                        "Você pediu para usar este e-mail na sua conta do Tlahtolcalli. Confirme-o para concluir a alteração.")
                : pick(lang, "Gracias por crear tu cuenta en Tlahtolcalli. Confirma tu correo para proteger tu cuenta.",
                        "Thanks for creating your Tlahtolcalli account. Confirm your email to protect your account.",
                        "Obrigado por criar sua conta no Tlahtolcalli. Confirme seu e-mail para proteger sua conta.");
        String hello = pick(lang, "Hola", "Hi", "Olá");
        String button = pick(lang, "Confirmar mi correo", "Confirm my email", "Confirmar meu e-mail");
        String foot = pick(lang,
                "El enlace vence en 24 horas. Si tú no lo pediste, ignora este correo.<br><br>Si el botón no funciona, copia este enlace:",
                "The link expires in 24 hours. If you didn't ask for it, ignore this email.<br><br>If the button doesn't work, copy this link:",
                "O link expira em 24 horas. Se não foi você quem pediu, ignore este e-mail.<br><br>Se o botão não funcionar, copie este link:");
        String text = hello + ", " + name + "\n\n" + intro + "\n\n"
                + pick(lang, "Confirma aquí (vence en 24 horas):", "Confirm here (expires in 24 hours):", "Confirme aqui (expira em 24 horas):")
                + "\n" + link + "\n\n"
                + pick(lang, "Si tú no lo pediste, ignora este correo.", "If you didn't ask for it, ignore this email.",
                        "Se não foi você quem pediu, ignore este e-mail.")
                + "\n\nTlahtolcalli";
        return new Mail(subject, layout(lang, hello, name, intro, link, button, foot), text);
    }

    // ── Aviso: se cambió el correo ──

    public static Mail emailChangedNotice(String name, String newEmail) {
        return emailChangedNotice(name, newEmail, UiLang.ES);
    }

    public static Mail emailChangedNotice(String name, String newEmail, boolean en) {
        return emailChangedNotice(name, newEmail, l(en));
    }

    public static Mail emailChangedNotice(String name, String newEmail, String lang) {
        String hello = pick(lang, "Hola", "Hi", "Olá");
        String changed = pick(lang, "El correo de tu cuenta de Tlahtolcalli se cambió a ", "Your Tlahtolcalli account email was changed to ",
                "O e-mail da sua conta do Tlahtolcalli foi alterado para ");
        String notYou = pick(lang, "Si no fuiste tú, escríbenos a ", "If it wasn't you, write to us at ", "Se não foi você, escreva para ");
        String subject = pick(lang, "Se cambió el correo de tu cuenta · Tlahtolcalli", "Your account email was changed · Tlahtolcalli",
                "O e-mail da sua conta foi alterado · Tlahtolcalli");
        String text = hello + ", " + name + "\n\n" + changed + newEmail + ".\n\n" + notYou + SUPPORT + ".\n\nTlahtolcalli";
        String html = "<p>" + hello + ", " + escape(name) + "</p><p>" + changed + "<b>" + escape(newEmail) + "</b>.</p><p>"
                + notYou + SUPPORT + ".</p>";
        return new Mail(subject, html, text);
    }

    // ── Restablecer contraseña ──

    public static Mail passwordReset(String name, String username, String link) {
        return passwordReset(name, username, link, UiLang.ES);
    }

    public static Mail passwordReset(String name, String username, String link, boolean en) {
        return passwordReset(name, username, link, l(en));
    }

    public static Mail passwordReset(String name, String username, String link, String lang) {
        String subject = pick(lang, "Crea una contraseña nueva · Tlahtolcalli", "Create a new password · Tlahtolcalli", "Crie uma nova senha · Tlahtolcalli");
        String asked = pick(lang, "Pediste restablecer la contraseña de tu cuenta de Tlahtolcalli. Tu usuario es ",
                "You asked to reset the password of your Tlahtolcalli account. Your username is ",
                "Você pediu para redefinir a senha da sua conta do Tlahtolcalli. Seu usuário é ");
        String intro = asked + "<b>" + escape(username) + "</b>.";
        String hello = pick(lang, "Hola", "Hi", "Olá");
        String button = pick(lang, "Crear contraseña nueva", "Create new password", "Criar nova senha");
        String ignore = pick(lang, "Si tú no lo pediste, ignora este correo: tu contraseña no cambia.",
                "If you didn't ask for it, ignore this email: your password doesn't change.",
                "Se não foi você quem pediu, ignore este e-mail: sua senha não muda.");
        String foot = pick(lang, "El enlace vence en 1 hora y solo se puede usar una vez. ", "The link expires in 1 hour and can only be used once. ",
                "O link expira em 1 hora e só pode ser usado uma vez. ") + ignore + "<br><br>"
                + pick(lang, "Si el botón no funciona, copia este enlace:", "If the button doesn't work, copy this link:", "Se o botão não funcionar, copie este link:");
        String text = hello + ", " + name + "\n\n" + asked + username + ".\n\n"
                + pick(lang, "Crea una contraseña nueva aquí (vence en 1 hora):", "Create a new password here (expires in 1 hour):",
                        "Crie uma nova senha aqui (expira em 1 hora):")
                + "\n" + link + "\n\n" + ignore + "\n\nTlahtolcalli";
        return new Mail(subject, layout(lang, hello, name, intro, link, button, foot), text);
    }

    // ── Aviso: se cambió la contraseña ──

    public static Mail passwordChangedNotice(String name) {
        return passwordChangedNotice(name, UiLang.ES);
    }

    public static Mail passwordChangedNotice(String name, boolean en) {
        return passwordChangedNotice(name, l(en));
    }

    public static Mail passwordChangedNotice(String name, String lang) {
        String hello = pick(lang, "Hola", "Hi", "Olá");
        String changed = pick(lang, "La contraseña de tu cuenta de Tlahtolcalli se cambió.", "The password of your Tlahtolcalli account was changed.",
                "A senha da sua conta do Tlahtolcalli foi alterada.");
        String signedOut = pick(lang, "Por seguridad cerramos tu sesión en todos los dispositivos; entra de nuevo con la contraseña nueva.",
                "For your security we signed you out on every device; sign in again with the new password.",
                "Por segurança, encerramos sua sessão em todos os dispositivos; entre de novo com a nova senha.");
        String notYou = pick(lang, "Si no fuiste tú, escríbenos a ", "If it wasn't you, write to us at ", "Se não foi você, escreva para ");
        String subject = pick(lang, "Se cambió tu contraseña · Tlahtolcalli", "Your password was changed · Tlahtolcalli", "Sua senha foi alterada · Tlahtolcalli");
        String text = hello + ", " + name + "\n\n" + changed + " " + signedOut + "\n\n" + notYou + SUPPORT + ".\n\nTlahtolcalli";
        String html = "<p>" + hello + ", " + escape(name) + "</p><p>" + changed + "</p><p>" + signedOut + "</p><p>" + notYou + SUPPORT + ".</p>";
        return new Mail(subject, html, text);
    }

    private static String escape(String s) {
        return s == null ? "" : s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;");
    }
}
