package com.tlahtolli.api.push;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.time.Duration;
import java.nio.charset.StandardCharsets;
import java.time.Instant;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;

/**
 * Manda Web Push. El recordatorio va sin contenido (el service worker elige el texto por la hora); los avisos de
 * seguidores llevan título y texto cifrados (WebPushCrypto, RFC 8291). Se activa solo si existen
 * VAPID_PUBLIC_KEY y VAPID_PRIVATE_KEY; sin ellas la app sigue igual y el front oculta el recordatorio.
 */
@Service
public class WebPushService {

    private static final Logger log = LoggerFactory.getLogger(WebPushService.class);

    /** Resultado de un envío: entregado, la suscripción ya no existe (hay que borrarla) o falló por otra cosa. */
    public enum Result { SENT, GONE, FAILED }

    private final VapidSigner signer;
    private final HttpClient http = HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(10)).build();

    public WebPushService() {
        String pub = env("VAPID_PUBLIC_KEY");
        String priv = env("VAPID_PRIVATE_KEY");
        String subject = env("VAPID_SUBJECT");
        VapidSigner s = null;
        if (pub != null && priv != null) {
            try {
                s = new VapidSigner(pub, priv, subject != null ? subject : "mailto:contacto.tlahtolcalli@gmail.com");
                log.info("Web Push activo (recordatorio diario)");
            } catch (IllegalArgumentException e) {
                log.error("Web Push desactivado: {}", e.getMessage());
            }
        } else {
            log.info("Web Push desactivado: faltan VAPID_PUBLIC_KEY / VAPID_PRIVATE_KEY");
        }
        this.signer = s;
    }

    public boolean enabled() {
        return signer != null;
    }

    public String publicKey() {
        return signer == null ? null : signer.publicKey();
    }

    /** Solo se aceptan servicios de push por https (evita que el back haga peticiones a cualquier url). */
    public static boolean validEndpoint(String endpoint) {
        try {
            URI u = URI.create(endpoint);
            return "https".equals(u.getScheme()) && u.getHost() != null && endpoint.length() <= 1000;
        } catch (RuntimeException e) {
            return false;
        }
    }

    /** Recordatorio diario: sin contenido. */
    public Result send(String endpoint) {
        if (signer == null || !validEndpoint(endpoint)) return Result.FAILED;
        HttpRequest req = HttpRequest.newBuilder(URI.create(endpoint))
                .timeout(Duration.ofSeconds(15))
                .header("Authorization", signer.authorization(endpoint, Instant.now()))
                .header("TTL", String.valueOf(6 * 3600))   // si el teléfono está apagado, hasta 6 h
                .header("Urgency", "normal")
                .header("Topic", "recordatorio")            // uno nuevo reemplaza al pendiente
                .POST(HttpRequest.BodyPublishers.noBody())
                .build();
        return post(req, endpoint);
    }

    /**
     * Aviso con contenido (JSON que lee sw-push.js), cifrado para esa suscripción.
     * topic: los avisos pendientes con el mismo topic se reemplazan (máx. 32 caracteres base64url).
     */
    public Result send(String endpoint, String p256dh, String auth, String topic, String json, int ttlSeconds) {
        if (signer == null || !validEndpoint(endpoint)) return Result.FAILED;
        byte[] body;
        try {
            body = WebPushCrypto.encrypt(json.getBytes(StandardCharsets.UTF_8), p256dh, auth);
        } catch (Exception e) {
            log.warn("No se pudo cifrar el aviso (llaves de la suscripción inválidas): {}", e.getMessage());
            return Result.FAILED;
        }
        HttpRequest req = HttpRequest.newBuilder(URI.create(endpoint))
                .timeout(Duration.ofSeconds(15))
                .header("Authorization", signer.authorization(endpoint, Instant.now()))
                .header("TTL", String.valueOf(ttlSeconds))
                .header("Urgency", "normal")
                .header("Topic", topic)
                .header("Content-Encoding", "aes128gcm")
                .header("Content-Type", "application/octet-stream")
                .POST(HttpRequest.BodyPublishers.ofByteArray(body))
                .build();
        return post(req, endpoint);
    }

    private Result post(HttpRequest req, String endpoint) {
        try {
            int code = http.send(req, HttpResponse.BodyHandlers.discarding()).statusCode();
            if (code == 404 || code == 410) return Result.GONE;
            if (code >= 200 && code < 300) return Result.SENT;
            log.warn("Push rechazado por {} con {}", URI.create(endpoint).getHost(), code);
            return Result.FAILED;
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
            return Result.FAILED;
        } catch (Exception e) {
            log.warn("Push falló: {}", e.getMessage());
            return Result.FAILED;
        }
    }

    private static String env(String key) {
        String v = System.getenv(key);
        if (v == null || v.isBlank()) v = System.getProperty(key);
        return v == null || v.isBlank() ? null : v.trim();
    }
}
