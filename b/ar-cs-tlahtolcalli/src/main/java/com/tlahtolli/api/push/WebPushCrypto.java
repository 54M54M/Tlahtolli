package com.tlahtolli.api.push;

import java.math.BigInteger;
import java.nio.ByteBuffer;
import java.nio.charset.StandardCharsets;
import java.security.AlgorithmParameters;
import java.security.GeneralSecurityException;
import java.security.KeyFactory;
import java.security.KeyPair;
import java.security.KeyPairGenerator;
import java.security.SecureRandom;
import java.security.interfaces.ECPublicKey;
import java.security.spec.ECGenParameterSpec;
import java.security.spec.ECParameterSpec;
import java.security.spec.ECPoint;
import java.security.spec.ECPublicKeySpec;
import java.util.Arrays;
import java.util.Base64;

import javax.crypto.Cipher;
import javax.crypto.KeyAgreement;
import javax.crypto.Mac;
import javax.crypto.spec.GCMParameterSpec;
import javax.crypto.spec.SecretKeySpec;

/**
 * Cifrado del contenido de un Web Push (RFC 8291 con «Content-Encoding: aes128gcm», RFC 8188), solo con el JDK.
 * Con las llaves que da el navegador al suscribirse (p256dh y auth) solo ese navegador puede leer el mensaje;
 * el servicio de push (Google, Mozilla, Apple) lo transporta sin poder leerlo.
 *
 * Cuerpo resultante: salt (16) · rs (4) · idlen (1) · llave pública efímera (65) · texto cifrado + etiqueta GCM.
 */
public final class WebPushCrypto {

    private static final SecureRandom RNG = new SecureRandom();
    private static final Base64.Decoder B64D = Base64.getUrlDecoder();
    /** Tamaño de registro: los mensajes son cortos, todo cabe en uno solo. */
    static final int RS = 4096;

    private WebPushCrypto() {}

    /** Cifra el contenido para la suscripción (p256dh y auth en base64url, tal como los guarda ta_push_subs). */
    public static byte[] encrypt(byte[] plaintext, String p256dhB64, String authB64) throws GeneralSecurityException {
        KeyPairGenerator g = KeyPairGenerator.getInstance("EC");
        g.initialize(new ECGenParameterSpec("secp256r1"), RNG);
        byte[] salt = new byte[16];
        RNG.nextBytes(salt);
        return encrypt(plaintext, decode(p256dhB64), decode(authB64), g.generateKeyPair(), salt);
    }

    static byte[] encrypt(byte[] plaintext, byte[] uaPublic, byte[] authSecret, KeyPair as, byte[] salt)
            throws GeneralSecurityException {
        if (uaPublic.length != 65 || uaPublic[0] != 4) throw new GeneralSecurityException("p256dh no es una llave P-256 sin comprimir");
        if (authSecret.length != 16) throw new GeneralSecurityException("auth debe medir 16 bytes");
        if (plaintext.length > RS - 17 - 86) throw new GeneralSecurityException("Mensaje demasiado largo");

        byte[] asPublic = encodePoint((ECPublicKey) as.getPublic());
        KeyAgreement ka = KeyAgreement.getInstance("ECDH");
        ka.init(as.getPrivate());
        ka.doPhase(publicKey(uaPublic), true);
        byte[] ecdhSecret = ka.generateSecret();

        byte[][] keys = deriveKeys(ecdhSecret, authSecret, uaPublic, asPublic, salt);

        byte[] padded = Arrays.copyOf(plaintext, plaintext.length + 1);
        padded[plaintext.length] = 0x02;                                  // delimitador: último registro
        Cipher c = Cipher.getInstance("AES/GCM/NoPadding");
        c.init(Cipher.ENCRYPT_MODE, new SecretKeySpec(keys[0], "AES"), new GCMParameterSpec(128, keys[1]));
        byte[] cipher = c.doFinal(padded);

        return ByteBuffer.allocate(16 + 4 + 1 + asPublic.length + cipher.length)
                .put(salt).putInt(RS).put((byte) asPublic.length).put(asPublic).put(cipher).array();
    }

    /** Llave de contenido (16 bytes) y nonce (12 bytes), iguales del lado del servidor y del navegador. */
    static byte[][] deriveKeys(byte[] ecdhSecret, byte[] authSecret, byte[] uaPublic, byte[] asPublic, byte[] salt)
            throws GeneralSecurityException {
        byte[] prkKey = hmac(authSecret, ecdhSecret);
        byte[] keyInfo = concat("WebPush: info\0".getBytes(StandardCharsets.US_ASCII), uaPublic, asPublic, new byte[] { 1 });
        byte[] ikm = hmac(prkKey, keyInfo);
        byte[] prk = hmac(salt, ikm);
        byte[] cek = Arrays.copyOf(hmac(prk, concat("Content-Encoding: aes128gcm\0".getBytes(StandardCharsets.US_ASCII), new byte[] { 1 })), 16);
        byte[] nonce = Arrays.copyOf(hmac(prk, concat("Content-Encoding: nonce\0".getBytes(StandardCharsets.US_ASCII), new byte[] { 1 })), 12);
        return new byte[][] { cek, nonce };
    }

    static ECPublicKey publicKey(byte[] point) throws GeneralSecurityException {
        AlgorithmParameters params = AlgorithmParameters.getInstance("EC");
        params.init(new ECGenParameterSpec("secp256r1"));
        ECParameterSpec spec = params.getParameterSpec(ECParameterSpec.class);
        return (ECPublicKey) KeyFactory.getInstance("EC").generatePublic(new ECPublicKeySpec(new ECPoint(
                new BigInteger(1, Arrays.copyOfRange(point, 1, 33)),
                new BigInteger(1, Arrays.copyOfRange(point, 33, 65))), spec));
    }

    /** Punto sin comprimir: 0x04 · x (32) · y (32). */
    static byte[] encodePoint(ECPublicKey key) {
        byte[] out = new byte[65];
        out[0] = 4;
        copy32(key.getW().getAffineX(), out, 1);
        copy32(key.getW().getAffineY(), out, 33);
        return out;
    }

    private static void copy32(BigInteger v, byte[] out, int at) {
        byte[] b = v.toByteArray();
        int len = Math.min(b.length, 32);
        System.arraycopy(b, b.length - len, out, at + 32 - len, len);
    }

    static byte[] hmac(byte[] key, byte[] data) throws GeneralSecurityException {
        Mac mac = Mac.getInstance("HmacSHA256");
        mac.init(new SecretKeySpec(key, "HmacSHA256"));
        return mac.doFinal(data);
    }

    private static byte[] concat(byte[]... parts) {
        int n = 0;
        for (byte[] p : parts) n += p.length;
        ByteBuffer b = ByteBuffer.allocate(n);
        for (byte[] p : parts) b.put(p);
        return b.array();
    }

    private static byte[] decode(String b64) throws GeneralSecurityException {
        try {
            return B64D.decode(b64.trim().replace('+', '-').replace('/', '_').replace("=", ""));
        } catch (IllegalArgumentException | NullPointerException e) {
            throw new GeneralSecurityException("Llave de la suscripción inválida");
        }
    }
}
