package com.tlahtolli.api.email;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;

class EmailTemplatesLangTest {

    @Test
    void verificacionEnInglesYEspanol() {
        var en = EmailTemplates.verify("Ana", "https://x/v", false, true);
        assertThat(en.subject()).isEqualTo("Confirm your email · Tlahtolcalli");
        assertThat(en.html()).contains("lang=\"en\"").contains("Hi, Ana").contains("Confirm my email");
        assertThat(en.text()).contains("expires in 24 hours");

        var es = EmailTemplates.verify("Ana", "https://x/v", false);
        assertThat(es.subject()).isEqualTo("Confirma tu correo · Tlahtolcalli");
        assertThat(es.html()).contains("lang=\"es\"").contains("Hola, Ana");
    }

    @Test
    void correosEnPortugues() {
        var pt = EmailTemplates.verify("Ana", "https://x/v", false, "pt");
        assertThat(pt.subject()).isEqualTo("Confirme seu e-mail · Tlahtolcalli");
        assertThat(pt.html()).contains("lang=\"pt\"").contains("Olá, Ana").contains("Confirmar meu e-mail");
        assertThat(pt.text()).contains("expira em 24 horas");
        assertThat(EmailTemplates.passwordReset("Ana", "ana", "https://l", "pt").html()).contains("Criar nova senha").contains("<b>ana</b>");
        assertThat(EmailTemplates.passwordChangedNotice("Ana", "pt").subject()).isEqualTo("Sua senha foi alterada · Tlahtolcalli");
        assertThat(EmailTemplates.emailChangedNotice("Ana", "b@x.mx", "pt").text()).contains("alterado para b@x.mx");
    }

    @Test
    void restablecerYAvisosEnIngles() {
        assertThat(EmailTemplates.passwordReset("Ana", "ana", "https://l", true).html()).contains("Create new password").contains("<b>ana</b>");
        assertThat(EmailTemplates.passwordChangedNotice("Ana", true).subject()).isEqualTo("Your password was changed · Tlahtolcalli");
        assertThat(EmailTemplates.emailChangedNotice("Ana", "b@x.mx", true).text()).contains("changed to b@x.mx");
    }
}
