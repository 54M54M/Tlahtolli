package com.tlahtolli.api.controller;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;

/** Ayudantes del monitor: nombre del servicio de push y enlaces de los créditos. */
class AdminMonitorHelpersTest {

    @ParameterizedTest
    @CsvSource({
            "https://fcm.googleapis.com/fcm/send/abc, Chrome / Android",
            "https://updates.push.services.mozilla.com/wpush/v2/x, Firefox",
            "https://web.push.apple.com/abc, Safari / iPhone",
            "no es url, —",
    })
    void servicio(String endpoint, String expected) {
        assertThat(AdminPushController.service(endpoint)).isEqualTo(expected);
    }

    @Test
    void enlacesSoloHttps() {
        var links = CreditController.links("""
                [{"label": "Instagram", "url": "https://www.instagram.com/x"},
                 {"label": "Raro", "url": "javascript:alert(1)"},
                 {"label": "", "url": "https://sitio.mx"}]
                """);
        assertThat(links).extracting(CreditController.Link::url)
                .containsExactly("https://www.instagram.com/x", "https://sitio.mx");
        assertThat(CreditController.links("no es json")).isEmpty();
    }
}
