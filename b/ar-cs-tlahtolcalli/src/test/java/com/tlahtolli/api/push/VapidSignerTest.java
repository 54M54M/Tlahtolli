package com.tlahtolli.api.push;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.math.BigInteger;
import java.nio.charset.StandardCharsets;
import java.security.KeyPairGenerator;
import java.security.interfaces.ECPrivateKey;
import java.security.interfaces.ECPublicKey;
import java.security.spec.ECGenParameterSpec;
import java.time.Instant;
import java.util.Arrays;
import java.util.Base64;

import org.junit.jupiter.api.Test;

class VapidSignerTest {

    private static final Base64.Encoder B64 = Base64.getUrlEncoder().withoutPadding();

    /** Genera un par en el formato de `web-push generate-vapid-keys`: {pública 65 bytes, privada 32 bytes}. */
    private static String[] keys() throws Exception {
        KeyPairGenerator g = KeyPairGenerator.getInstance("EC");
        g.initialize(new ECGenParameterSpec("secp256r1"));
        var kp = g.generateKeyPair();
        ECPublicKey pub = (ECPublicKey) kp.getPublic();
        byte[] raw = new byte[65];
        raw[0] = 4;
        System.arraycopy(fixed(pub.getW().getAffineX()), 0, raw, 1, 32);
        System.arraycopy(fixed(pub.getW().getAffineY()), 0, raw, 33, 32);
        return new String[] { B64.encodeToString(raw), B64.encodeToString(fixed(((ECPrivateKey) kp.getPrivate()).getS())), };
    }

    private static byte[] fixed(BigInteger n) {
        byte[] b = n.toByteArray();
        if (b.length == 32) return b;
        byte[] out = new byte[32];
        if (b.length > 32) System.arraycopy(b, b.length - 32, out, 0, 32);
        else System.arraycopy(b, 0, out, 32 - b.length, b.length);
        return out;
    }

    @Test
    void firmaJwtConAudienciaDelServicio() throws Exception {
        String[] k = keys();
        VapidSigner v = new VapidSigner(k[0], k[1], "mailto:contacto.tlahtolcalli@gmail.com");
        String auth = v.authorization("https://fcm.googleapis.com/fcm/send/abc", Instant.ofEpochSecond(1_000));

        assertThat(auth).startsWith("vapid t=").endsWith(", k=" + k[0]);
        String[] jwt = auth.substring(8, auth.indexOf(',')).split("\\.");
        String claims = new String(Base64.getUrlDecoder().decode(jwt[1]), StandardCharsets.UTF_8);
        assertThat(claims).contains("\"aud\":\"https://fcm.googleapis.com\"", "\"exp\":44200");
        assertThat(Base64.getUrlDecoder().decode(jwt[2])).hasSize(64);   // r||s, no DER
    }

    @Test
    void rechazaLlavesQueNoSonPareja() throws Exception {
        String[] a = keys();
        String[] b = keys();
        assertThatThrownBy(() -> new VapidSigner(a[0], b[1], "mailto:x@y.z"))
                .isInstanceOf(IllegalArgumentException.class).hasMessageContaining("pareja");
    }

    @Test
    void rechazaFormatoIncorrecto() {
        assertThatThrownBy(() -> new VapidSigner(B64.encodeToString(new byte[10]), B64.encodeToString(new byte[32]), "mailto:x@y.z"))
                .isInstanceOf(IllegalArgumentException.class);
        assertThat(Arrays.asList(VapidSigner.audience("https://updates.push.services.mozilla.com/wpush/v2/x"),
                VapidSigner.audience("https://web.push.apple.com:443/abc")))
                .containsExactly("https://updates.push.services.mozilla.com", "https://web.push.apple.com:443");
    }
}
