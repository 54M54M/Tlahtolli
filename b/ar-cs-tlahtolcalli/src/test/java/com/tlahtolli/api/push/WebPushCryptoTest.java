package com.tlahtolli.api.push;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.math.BigInteger;
import java.nio.ByteBuffer;
import java.nio.charset.StandardCharsets;
import java.security.GeneralSecurityException;
import java.security.AlgorithmParameters;
import java.security.KeyFactory;
import java.security.KeyPair;
import java.security.KeyPairGenerator;
import java.security.SecureRandom;
import java.security.interfaces.ECPublicKey;
import java.security.spec.ECGenParameterSpec;
import java.security.spec.ECParameterSpec;
import java.security.spec.ECPrivateKeySpec;
import java.util.Arrays;
import java.util.Base64;

import javax.crypto.Cipher;
import javax.crypto.KeyAgreement;
import javax.crypto.spec.GCMParameterSpec;
import javax.crypto.spec.SecretKeySpec;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

/** Cifrado de Web Push (RFC 8291): lo que cifra el servidor lo descifra el navegador. */
class WebPushCryptoTest {

    private static final Base64.Encoder B64 = Base64.getUrlEncoder().withoutPadding();

    /** Del lado del navegador: llave de la suscripción y secreto auth. */
    private static KeyPair browserKeys() throws GeneralSecurityException {
        KeyPairGenerator g = KeyPairGenerator.getInstance("EC");
        g.initialize(new ECGenParameterSpec("secp256r1"));
        return g.generateKeyPair();
    }

    /** Descifra como lo haría el navegador. */
    private static byte[] decrypt(byte[] body, KeyPair ua, byte[] auth) throws GeneralSecurityException {
        ByteBuffer b = ByteBuffer.wrap(body);
        byte[] salt = new byte[16];
        b.get(salt);
        int rs = b.getInt();
        assertThat(rs).isEqualTo(WebPushCrypto.RS);
        byte[] asPublic = new byte[b.get()];
        b.get(asPublic);
        byte[] cipher = new byte[b.remaining()];
        b.get(cipher);

        KeyAgreement ka = KeyAgreement.getInstance("ECDH");
        ka.init(ua.getPrivate());
        ka.doPhase(WebPushCrypto.publicKey(asPublic), true);
        byte[] uaPublic = WebPushCrypto.encodePoint((ECPublicKey) ua.getPublic());
        byte[][] keys = WebPushCrypto.deriveKeys(ka.generateSecret(), auth, uaPublic, asPublic, salt);

        Cipher c = Cipher.getInstance("AES/GCM/NoPadding");
        c.init(Cipher.DECRYPT_MODE, new SecretKeySpec(keys[0], "AES"), new GCMParameterSpec(128, keys[1]));
        byte[] padded = c.doFinal(cipher);
        assertThat(padded[padded.length - 1]).isEqualTo((byte) 2);
        return Arrays.copyOf(padded, padded.length - 1);
    }

    @Test
    @DisplayName("vector de prueba del RFC 8291 (apéndice A)")
    void rfcVector() throws Exception {
        Base64.Decoder d = Base64.getUrlDecoder();
        AlgorithmParameters p = AlgorithmParameters.getInstance("EC");
        p.init(new ECGenParameterSpec("secp256r1"));
        ECParameterSpec spec = p.getParameterSpec(ECParameterSpec.class);
        KeyPair as = new KeyPair(
                WebPushCrypto.publicKey(d.decode("BP4z9KsN6nGRTbVYI_c7VJSPQTBtkgcy27mlmlMoZIIgDll6e3vCYLocInmYWAmS6TlzAC8wEqKK6PBru3jl7A8")),
                KeyFactory.getInstance("EC").generatePrivate(new ECPrivateKeySpec(
                        new BigInteger(1, d.decode("yfWPiYE-n46HLnH0KqZOF1fJJU3MYrct3AELtAQ-oRw")), spec)));

        byte[] body = WebPushCrypto.encrypt(
                d.decode("V2hlbiBJIGdyb3cgdXAsIEkgd2FudCB0byBiZSBhIHdhdGVybWVsb24"),
                d.decode("BCVxsr7N_eNgVRqvHtD0zTZsEc6-VV-JvLexhqUzORcxaOzi6-AYWXvTBHm4bjyPjs7Vd8pZGH6SRpkNtoIAiw4"),
                d.decode("BTBZMqHH6r4Tts7J_aSIgg"), as, d.decode("DGv6ra1nlYgDCS1FRnbzlw"));

        assertThat(B64.encodeToString(body)).isEqualTo(
                "DGv6ra1nlYgDCS1FRnbzlwAAEABBBP4z9KsN6nGRTbVYI_c7VJSPQTBtkgcy27mlmlMoZIIgDll6e3vCYLocInmYWAmS6TlzAC8wEqKK6PBru3jl7A_"
                + "yl95bQpu6cVPTpK4Mqgkf1CXztLVBSt2Ks3oZwbuwXPXLWyouBWLVWGNWQexSgSxsj_Qulcy4a-fN");
    }

    @Test
    @DisplayName("el navegador recupera el mismo texto")
    void roundTrip() throws Exception {
        KeyPair ua = browserKeys();
        byte[] auth = new byte[16];
        new SecureRandom().nextBytes(auth);
        String msg = "{\"title\":\"Tlahtolcalli\",\"body\":\"hernán y 2 más empezaron a seguirte\"}";

        byte[] body = WebPushCrypto.encrypt(msg.getBytes(StandardCharsets.UTF_8),
                B64.encodeToString(WebPushCrypto.encodePoint((ECPublicKey) ua.getPublic())), B64.encodeToString(auth));

        assertThat(new String(decrypt(body, ua, auth), StandardCharsets.UTF_8)).isEqualTo(msg);
    }

    @Test
    @DisplayName("cada envío usa llave y salt nuevos")
    void freshEachTime() throws Exception {
        KeyPair ua = browserKeys();
        String p256dh = B64.encodeToString(WebPushCrypto.encodePoint((ECPublicKey) ua.getPublic()));
        String auth = B64.encodeToString(new byte[16]);
        byte[] a = WebPushCrypto.encrypt("hola".getBytes(StandardCharsets.UTF_8), p256dh, auth);
        byte[] b = WebPushCrypto.encrypt("hola".getBytes(StandardCharsets.UTF_8), p256dh, auth);
        assertThat(a).isNotEqualTo(b);
    }

    @Test
    @DisplayName("llaves de suscripción inválidas")
    void invalidKeys() {
        assertThatThrownBy(() -> WebPushCrypto.encrypt(new byte[1], B64.encodeToString(new byte[10]), B64.encodeToString(new byte[16])))
                .isInstanceOf(GeneralSecurityException.class);
        assertThatThrownBy(() -> WebPushCrypto.encrypt(new byte[1], "%%%", "x"))
                .isInstanceOf(GeneralSecurityException.class);
    }
}
