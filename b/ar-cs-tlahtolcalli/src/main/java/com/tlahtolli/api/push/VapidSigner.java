package com.tlahtolli.api.push;

import java.math.BigInteger;
import java.net.URI;
import java.nio.charset.StandardCharsets;
import java.security.AlgorithmParameters;
import java.security.GeneralSecurityException;
import java.security.KeyFactory;
import java.security.Signature;
import java.security.interfaces.ECPrivateKey;
import java.security.interfaces.ECPublicKey;
import java.security.spec.ECGenParameterSpec;
import java.security.spec.ECParameterSpec;
import java.security.spec.ECPoint;
import java.security.spec.ECPrivateKeySpec;
import java.security.spec.ECPublicKeySpec;
import java.time.Instant;
import java.util.Arrays;
import java.util.Base64;

/**
 * Firma VAPID (RFC 8292) para Web Push, solo con el JDK: JWT ES256 en el encabezado Authorization.
 * Las llaves son las de `npx web-push generate-vapid-keys` (base64url):
 *   pública 65 bytes (punto sin comprimir, empieza con 0x04) · privada 32 bytes.
 * Los recordatorios se mandan sin contenido, así que no hace falta cifrar nada (RFC 8291).
 */
public final class VapidSigner {

    private static final Base64.Encoder B64 = Base64.getUrlEncoder().withoutPadding();
    private static final Base64.Decoder B64D = Base64.getUrlDecoder();
    private static final long TTL_SECONDS = 12 * 3600;

    private final ECPrivateKey privateKey;
    private final String publicKey;
    private final String subject;

    public VapidSigner(String publicKeyB64, String privateKeyB64, String subject) {
        try {
            byte[] pub = B64D.decode(publicKeyB64.trim());
            byte[] priv = B64D.decode(privateKeyB64.trim());
            if (pub.length != 65 || pub[0] != 4) throw new IllegalArgumentException("VAPID_PUBLIC_KEY no es una llave P-256 sin comprimir");
            if (priv.length != 32) throw new IllegalArgumentException("VAPID_PRIVATE_KEY debe medir 32 bytes");

            AlgorithmParameters params = AlgorithmParameters.getInstance("EC");
            params.init(new ECGenParameterSpec("secp256r1"));
            ECParameterSpec spec = params.getParameterSpec(ECParameterSpec.class);
            KeyFactory kf = KeyFactory.getInstance("EC");
            this.privateKey = (ECPrivateKey) kf.generatePrivate(new ECPrivateKeySpec(new BigInteger(1, priv), spec));
            ECPublicKey pubKey = (ECPublicKey) kf.generatePublic(new ECPublicKeySpec(new ECPoint(
                    new BigInteger(1, Arrays.copyOfRange(pub, 1, 33)),
                    new BigInteger(1, Arrays.copyOfRange(pub, 33, 65))), spec));

            // Las dos llaves deben ser pareja: se firma y se verifica una prueba al arrancar
            byte[] probe = "tlahtolcalli".getBytes(StandardCharsets.UTF_8);
            if (!verify(pubKey, probe, sign(privateKey, probe)))
                throw new IllegalArgumentException("VAPID_PUBLIC_KEY y VAPID_PRIVATE_KEY no son pareja");
        } catch (GeneralSecurityException e) {
            throw new IllegalArgumentException("Llaves VAPID inválidas: " + e.getMessage(), e);
        }
        this.publicKey = publicKeyB64.trim();
        this.subject = subject;
    }

    public String publicKey() {
        return publicKey;
    }

    /** Valor del encabezado Authorization para mandar un push a ese endpoint. */
    public String authorization(String endpoint, Instant now) {
        String header = B64.encodeToString("{\"typ\":\"JWT\",\"alg\":\"ES256\"}".getBytes(StandardCharsets.UTF_8));
        String claims = B64.encodeToString(("{\"aud\":\"" + audience(endpoint) + "\",\"exp\":"
                + (now.getEpochSecond() + TTL_SECONDS) + ",\"sub\":\"" + subject + "\"}").getBytes(StandardCharsets.UTF_8));
        String unsigned = header + "." + claims;
        try {
            String jwt = unsigned + "." + B64.encodeToString(sign(privateKey, unsigned.getBytes(StandardCharsets.US_ASCII)));
            return "vapid t=" + jwt + ", k=" + publicKey;
        } catch (GeneralSecurityException e) {
            throw new IllegalStateException("No se pudo firmar el JWT de VAPID", e);
        }
    }

    /** aud = origen del servicio de push (https://fcm.googleapis.com, https://updates.push.services.mozilla.com, …). */
    static String audience(String endpoint) {
        URI u = URI.create(endpoint);
        return u.getScheme() + "://" + u.getHost() + (u.getPort() > 0 ? ":" + u.getPort() : "");
    }

    /** ES256 en formato JWS: r || s de 32 bytes cada uno (no DER). */
    private static byte[] sign(ECPrivateKey key, byte[] data) throws GeneralSecurityException {
        Signature s = Signature.getInstance("SHA256withECDSAinP1363Format");
        s.initSign(key);
        s.update(data);
        return s.sign();
    }

    static boolean verify(ECPublicKey key, byte[] data, byte[] sig) throws GeneralSecurityException {
        Signature s = Signature.getInstance("SHA256withECDSAinP1363Format");
        s.initVerify(key);
        s.update(data);
        return s.verify(sig);
    }
}
