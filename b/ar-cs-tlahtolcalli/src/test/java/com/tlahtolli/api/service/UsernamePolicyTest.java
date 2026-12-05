package com.tlahtolli.api.service;

import static org.assertj.core.api.Assertions.assertThat;

import java.util.List;

import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;

/** Nombres de usuario no permitidos (ct_blocked_words). */
class UsernamePolicyTest {

    private static final List<UsernamePolicy.Word> WORDS = List.of(
            new UsernamePolicy.Word("puto", false), new UsernamePolicy.Word("verga", false),
            new UsernamePolicy.Word(UsernamePolicy.squash("pendej"), true), new UsernamePolicy.Word("admin", false),
            new UsernamePolicy.Word(UsernamePolicy.squash("tlahtolcalli"), true));

    @ParameterizedTest(name = "{0} → {1}")
    @CsvSource({
            "puto, puto",
            "P.u.u.t0_99, puto",          // signos, letras repetidas y leet
            "el_puto, puto",              // una de sus partes
            "computadora, ",              // «puto» dentro de una palabra normal: sí se permite
            "vergara, ",                  // apellido
            "verga22, verga",
            "p3nd3j0, pendej",            // contains
            "Admin_mx, admin",
            "tlahtolcalli_oficial, tlahtolcali",
            "Ternurabbit, ",
            "54M54M, ",
    })
    void bloqueo(String username, String expected) {
        assertThat(UsernamePolicy.blockedBy(username, WORDS)).isEqualTo(expected);
    }
}
