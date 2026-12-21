package com.tlahtolli.api.metrics;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.time.Duration;
import java.time.Instant;
import java.util.LinkedHashMap;
import java.util.Locale;
import java.util.Map;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;

/**
 * Ambiente del back que responde (local, dev o prod) y a qué base, back y front está conectado.
 * Lo muestra el monitor (etiqueta arriba y tarjeta «Ambiente» en Overview).
 *
 *   APP_ENV   local | dev | prod. Sin ella: fuera de Render es local; en Render es dev si el
 *             nombre del servicio lleva «dev», si no, prod.
 *   DB_URL    de aquí sale el host de la base (localhost = base local; *.neon.tech = Neon).
 *   APP_URL   el front al que apuntan los correos.
 *   NEON_API_KEY + NEON_PROJECT_ID   nombre del proyecto y si la base conectada es de ese proyecto.
 *
 * La respuesta se guarda 5 minutos. Si Neon no respondió (Render gratis recién despierto suele tardar),
 * no se guarda: la siguiente vez que se abra el monitor se vuelve a intentar.
 */
@Service
public class EnvironmentService {

    private static final Logger log = LoggerFactory.getLogger(EnvironmentService.class);
    private static final Duration CACHE = Duration.ofMinutes(5);
    private static final Duration TIMEOUT = Duration.ofSeconds(10);
    private static final String NEON_API = "https://console.neon.tech/api/v2/projects/";

    private final Environment env;
    private final ObjectMapper json = new ObjectMapper();
    private final HttpClient http = HttpClient.newBuilder().connectTimeout(TIMEOUT).build();

    private volatile Map<String, Object> cached;
    private volatile Instant cachedAt = Instant.EPOCH;
    private volatile boolean neonFailed;

    /** Proyecto de Neon configurado: nombre y si la base conectada es suya (null = no se pudo saber). */
    record NeonProject(String name, Boolean matches) {}

    public EnvironmentService(Environment env) {
        this.env = env;
    }

    public Map<String, Object> info() {
        if (cached != null && cachedAt.plus(CACHE).isAfter(Instant.now())) return cached;
        neonFailed = false;
        Map<String, Object> m = build();
        if (!neonFailed) {
            cached = m;
            cachedAt = Instant.now();
        }
        return m;
    }

    private Map<String, Object> build() {
        boolean onRender = "true".equalsIgnoreCase(System.getenv("RENDER"));
        String serviceName = System.getenv("RENDER_SERVICE_NAME");
        String appEnv = appEnv(env.getProperty("APP_ENV"), onRender, serviceName);

        String dbHost = dbHost(env.getProperty("DB_URL", ""));
        String dbName = dbName(env.getProperty("DB_URL", ""));
        boolean dbLocal = isLocalHost(dbHost);
        boolean dbNeon = dbHost != null && dbHost.endsWith(".neon.tech");
        NeonProject neon = dbNeon ? neonProject(dbHost) : null;

        Map<String, Object> db = new LinkedHashMap<>();
        db.put("label", dbLocal ? "PostgreSQL local"
                : dbNeon ? "Neon · " + (neon != null && neon.name() != null && Boolean.TRUE.equals(neon.matches()) ? neon.name() : endpointId(dbHost))
                : dbHost == null ? "—" : "PostgreSQL · " + dbHost);
        db.put("detail", dbHost == null ? "DB_URL sin configurar" : dbHost.replace(".aws.neon.tech", "") + (dbName != null ? " · " + dbName : ""));

        Map<String, Object> back = new LinkedHashMap<>();
        back.put("label", onRender ? "Render · " + nvl(serviceName, "—") : "Local · " + System.getenv().getOrDefault("COMPUTERNAME", "este equipo"));
        back.put("detail", onRender ? host(System.getenv("RENDER_EXTERNAL_URL")) : "localhost:" + env.getProperty("server.port", "8080"));

        String appUrl = env.getProperty("APP_URL", "").trim();
        String frontHost = host(appUrl);
        Map<String, Object> front = new LinkedHashMap<>();
        front.put("label", appUrl.isEmpty() ? "—"
                : isLocalHost(frontHost == null ? null : frontHost.split(":")[0]) ? "Local"
                : frontHost != null && frontHost.endsWith(".netlify.app") ? "Netlify · " + frontHost.substring(0, frontHost.length() - ".netlify.app".length())
                : frontHost);
        front.put("detail", appUrl.isEmpty() ? "APP_URL sin configurar" : frontHost);

        Map<String, Object> m = new LinkedHashMap<>();
        m.put("env", appEnv);
        m.put("db", db);
        m.put("back", back);
        m.put("front", front);
        m.put("neonProject", neon != null ? neon.name() : null);
        m.put("warning", warning(appEnv, dbHost, dbLocal, neon));
        return m;
    }

    // ── Neon: nombre del proyecto configurado y si la base conectada es una de sus computes ──
    private NeonProject neonProject(String dbHost) {
        String key = env.getProperty("NEON_API_KEY", "").trim(), project = env.getProperty("NEON_PROJECT_ID", "").trim();
        if (key.isEmpty() || project.isEmpty()) return null;
        try {
            String name = get(NEON_API + project, key).path("project").path("name").asText(null);
            Boolean matches = false;
            for (JsonNode ep : get(NEON_API + project + "/endpoints", key).path("endpoints"))
                if (sameEndpoint(ep.path("host").asText(""), dbHost)) matches = true;
            return new NeonProject(name, matches);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
            neonFailed = true;
            return null;
        } catch (Exception e) {
            log.warn("[ambiente] no se pudo consultar Neon: {}", e.getMessage());
            neonFailed = true;
            return null;
        }
    }

    private JsonNode get(String url, String key) throws Exception {
        HttpRequest req = HttpRequest.newBuilder(URI.create(url)).timeout(TIMEOUT)
                .header("Authorization", "Bearer " + key).header("Accept", "application/json").GET().build();
        HttpResponse<String> res = http.send(req, HttpResponse.BodyHandlers.ofString());
        if (res.statusCode() >= 400) throw new IllegalStateException("HTTP " + res.statusCode());
        return json.readTree(res.body());
    }

    // ── reglas (estáticas para poder probarlas) ──────────────────────────────

    /** local | dev | prod: APP_ENV si es válida; si no, fuera de Render local y en Render según el nombre del servicio. */
    static String appEnv(String appEnv, boolean onRender, String serviceName) {
        String v = appEnv == null ? "" : appEnv.trim().toLowerCase(Locale.ROOT);
        if (v.equals("local") || v.equals("dev") || v.equals("prod")) return v;
        if (!onRender) return "local";
        return serviceName != null && serviceName.toLowerCase(Locale.ROOT).contains("dev") ? "dev" : "prod";
    }

    /** jdbc:postgresql://host:5432/base?ssl… → host (sin puerto); null si no se puede leer. */
    static String dbHost(String jdbcUrl) {
        String rest = afterScheme(jdbcUrl);
        if (rest == null) return null;
        String hostPort = rest.split("[/?]", 2)[0];
        if (hostPort.contains("@")) hostPort = hostPort.substring(hostPort.lastIndexOf('@') + 1);
        String h = hostPort.split(":", 2)[0].trim().toLowerCase(Locale.ROOT);
        return h.isEmpty() ? null : h;
    }

    /** jdbc:postgresql://host:5432/base?ssl… → base; null si no viene. */
    static String dbName(String jdbcUrl) {
        String rest = afterScheme(jdbcUrl);
        if (rest == null || !rest.contains("/")) return null;
        String db = rest.substring(rest.indexOf('/') + 1).split("\\?", 2)[0].trim();
        return db.isEmpty() ? null : db;
    }

    static boolean isLocalHost(String host) {
        return host != null && (host.equals("localhost") || host.equals("127.0.0.1") || host.equals("::1") || host.equals("host.docker.internal"));
    }

    /** Mismo compute de Neon aunque uno use el pooler: ep-abc-123-pooler.c-5… y ep-abc-123.c-5… */
    static boolean sameEndpoint(String a, String b) {
        String x = endpointId(a), y = endpointId(b);
        return x != null && x.equals(y);
    }

    static String endpointId(String host) {
        if (host == null || host.isBlank()) return null;
        return host.toLowerCase(Locale.ROOT).split("\\.", 2)[0].replaceFirst("-pooler$", "");
    }

    /** Aviso cuando el back no está con la base de su ambiente; null si todo cuadra. */
    static String warning(String appEnv, String dbHost, boolean dbLocal, NeonProject neon) {
        if (dbHost == null) return "Falta DB_URL: no se sabe a qué base está conectado.";
        if (appEnv.equals("local") && !dbLocal) {
            String donde = neon != null && neon.name() != null && Boolean.TRUE.equals(neon.matches())
                    ? "la base de Neon «" + neon.name() + "»" : "una base en la nube (" + dbHost + ")";
            return "El back local está conectado a " + donde + ". Para probar usa la base local.";
        }
        if (!appEnv.equals("local") && dbLocal) return "El back de " + appEnv + " está conectado a una base local.";
        if (neon != null && Boolean.FALSE.equals(neon.matches()))
            return "La base conectada no es del proyecto de Neon configurado en NEON_PROJECT_ID"
                    + (neon.name() != null ? " («" + neon.name() + "»)" : "") + ": el consumo que se ve es de otro proyecto.";
        return null;
    }

    private static String afterScheme(String jdbcUrl) {
        if (jdbcUrl == null) return null;
        int i = jdbcUrl.indexOf("://");
        return i < 0 ? null : jdbcUrl.substring(i + 3);
    }

    private static String host(String url) {
        if (url == null || url.isBlank()) return null;
        try {
            URI u = URI.create(url.trim());
            return u.getHost() == null ? url : u.getHost() + (u.getPort() > 0 ? ":" + u.getPort() : "");
        } catch (Exception e) {
            return url;
        }
    }

    private static String nvl(String s, String def) { return s == null || s.isBlank() ? def : s; }
}
