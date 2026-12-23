package com.tlahtolli.api.metrics;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.Statement;
import java.time.Duration;
import java.time.Instant;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;

/**
 * Cambio de la base de prod desde el monitor (tarjeta «Base de datos de prod» en Resumen).
 *
 * Hay dos bases: Principal y Respaldo. El back siempre usa DB_URL / DB_USERNAME / DB_PASSWORD; cambiar de base
 * es escribir ahí los datos de la otra con la API de Render y volver a desplegar (unos 3 minutos; mientras tanto
 * sigue la instancia anterior). El back nunca tiene las dos abiertas para la app.
 *
 *   DB_PRIMARY_URL / DB_PRIMARY_USERNAME / DB_PRIMARY_PASSWORD / DB_PRIMARY_NEON_PROJECT_ID
 *   DB_BACKUP_URL  / DB_BACKUP_USERNAME  / DB_BACKUP_PASSWORD  / DB_BACKUP_NEON_PROJECT_ID
 *   RENDER_SWITCH_API_KEY  llave propia para el cambio (variables de entorno: lectura y escritura; deploys: correr).
 *                          Aparte de RENDER_API_KEY, que el monitor usa solo para leer los despliegues.
 *   RENDER_SERVICE_ID      srv-… del servicio de prod
 *   DB_SWITCHED        lo escribe el cambio: «2026-12-23T18:45:00Z|primary>backup» (no se pone a mano)
 *   DB_LAST_BACKUP     lo escribe el respaldo nocturno: «fecha|primary>backup|tablas|filas» (no se pone a mano)
 *   DB_SWITCH_THRESHOLD  % de CU-h de la base en uso para el cambio automático (95 por defecto)
 *
 * Al cambiar también se escribe NEON_PROJECT_ID, para que el consumo y el aviso de Ambiente sean de la base en uso.
 * Sin todas las variables responde { configured: false, missing: [...] } y la tarjeta dice qué falta.
 */
@Service
public class DatabaseSwitchService {

    private static final Logger log = LoggerFactory.getLogger(DatabaseSwitchService.class);
    private static final String RENDER = "https://api.render.com/v1/services/";
    private static final Duration TIMEOUT = Duration.ofSeconds(10);
    private static final Duration DEPLOY_CACHE = Duration.ofSeconds(15);
    /** Estados de un deploy de Render que ya terminaron */
    private static final Set<String> FINISHED = Set.of("live", "deactivated", "build_failed", "update_failed",
            "pre_deploy_failed", "canceled");

    public record Target(String key, String label, String url, String username, String password, String neonProject) {
        boolean complete() {
            return !url.isBlank() && !username.isBlank() && !password.isBlank();
        }
    }

    private final Environment env;
    private final NeonUsageService neon;
    private final ObjectMapper json = new ObjectMapper();
    private final HttpClient http = HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(5)).build();

    private volatile Map<String, Object> deployCached;
    private volatile Instant deployAt = Instant.EPOCH;

    /** Cambio automático en curso: mientras dura, MaintenanceWriteFilter rechaza las escrituras de la app (503). */
    private volatile boolean switching;
    private volatile String switchReason;
    private volatile Instant switchStartedAt;
    /** Último respaldo hecho por este proceso (si no, el de DB_LAST_BACKUP al arrancar) */
    private volatile String lastBackup;

    /** % de la base en uso para cambiar sola (DB_SWITCH_THRESHOLD) */
    public double threshold() {
        return env.getProperty("DB_SWITCH_THRESHOLD", Double.class, 95.0);
    }

    /** La otra base debe ir abajo de este % para cambiarse a ella */
    public static final double OTHER_MAX_PERCENT = 5.0;

    public boolean isSwitching() {
        return switching;
    }

    public void beginWriteBlock(String reason) {
        switchReason = reason;
        switchStartedAt = Instant.now();
        switching = true;
        log.warn("[base] escrituras en pausa: {}", reason);
    }

    public void endWriteBlock() {
        if (switching) log.warn("[base] escrituras de nuevo activas");
        switching = false;
        switchReason = null;
        switchStartedAt = null;
    }

    /** Lo llama DatabaseBackupJob: «fecha|from>to|tablas|filas»; también se guarda en Render para sobrevivir reinicios. */
    public void recordBackup(String from, String to, int tables, long rows) {
        lastBackup = Instant.now().toString().replaceFirst("\\.\\d+Z$", "Z") + "|" + from + ">" + to + "|" + tables + "|" + rows;
        try {
            putEnv("DB_LAST_BACKUP", lastBackup);
        } catch (Exception e) {
            log.warn("[respaldo] no se pudo guardar DB_LAST_BACKUP en Render: {}", e.getMessage());
        }
    }

    static Map<String, Object> parseBackup(String raw) {
        if (raw == null || raw.isBlank()) return null;
        String[] p = raw.split("\\|");
        if (p.length < 2) return null;
        String[] ft = p[1].split(">", 2);
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("at", p[0]);
        m.put("from", ft[0]);
        m.put("to", ft.length > 1 ? ft[1] : null);
        if (p.length > 3) {
            m.put("tables", Integer.parseInt(p[2]));
            m.put("rows", Long.parseLong(p[3]));
        }
        return m;
    }

    public DatabaseSwitchService(Environment env, NeonUsageService neon) {
        this.env = env;
        this.neon = neon;
    }

    private String prop(String key) {
        return env.getProperty(key, "").trim();
    }

    public Target primary() {
        return new Target("primary", "Principal", prop("DB_PRIMARY_URL"), prop("DB_PRIMARY_USERNAME"),
                prop("DB_PRIMARY_PASSWORD"), prop("DB_PRIMARY_NEON_PROJECT_ID"));
    }

    public Target backup() {
        return new Target("backup", "Respaldo", prop("DB_BACKUP_URL"), prop("DB_BACKUP_USERNAME"),
                prop("DB_BACKUP_PASSWORD"), prop("DB_BACKUP_NEON_PROJECT_ID"));
    }

    /** Variables que faltan para poder cambiar de base (vacío = listo). */
    public List<String> missing() {
        List<String> m = new ArrayList<>();
        for (String k : List.of("DB_PRIMARY_URL", "DB_PRIMARY_USERNAME", "DB_PRIMARY_PASSWORD",
                "DB_BACKUP_URL", "DB_BACKUP_USERNAME", "DB_BACKUP_PASSWORD", "RENDER_SWITCH_API_KEY", "RENDER_SERVICE_ID"))
            if (prop(k).isEmpty()) m.add(k);
        return m;
    }

    public boolean configured() {
        return missing().isEmpty();
    }

    /** La base que usa el back ahora (por el host de DB_URL); null si no es ninguna de las dos. */
    public Target active() {
        return activeOf(prop("DB_URL"), primary(), backup());
    }

    static Target activeOf(String dbUrl, Target primary, Target backup) {
        String host = EnvironmentService.dbHost(dbUrl);
        if (host == null) return null;
        if (sameHost(host, primary.url())) return primary;
        if (sameHost(host, backup.url())) return backup;
        return null;
    }

    /** Mismo endpoint de Neon aunque uno use el pooler y el otro no. */
    static boolean sameHost(String host, String otherUrl) {
        String other = EnvironmentService.dbHost(otherUrl);
        if (other == null) return false;
        String a = EnvironmentService.endpointId(host), b = EnvironmentService.endpointId(other);
        return host.equals(other) || (a != null && a.equals(b) && host.endsWith(".neon.tech"));
    }

    public Map<String, Object> status() {
        Map<String, Object> m = new LinkedHashMap<>();
        List<String> missing = missing();
        m.put("configured", missing.isEmpty());
        if (!missing.isEmpty()) {
            m.put("missing", missing);
            return m;
        }
        Target active = active();
        Target primary = primary(), backup = backup();
        m.put("active", active == null ? null : active.key());
        m.put("bases", List.of(base(primary), base(backup)));
        m.put("lastSwitch", lastSwitch(prop("DB_SWITCHED")));
        m.put("deploy", deploy());
        m.put("auto", Map.of("threshold", threshold(), "otherMax", OTHER_MAX_PERCENT));
        m.put("lastBackup", parseBackup(lastBackup != null ? lastBackup : prop("DB_LAST_BACKUP")));
        if (switching) {
            Map<String, Object> s = new LinkedHashMap<>();
            s.put("reason", switchReason);
            s.put("startedAt", switchStartedAt);
            m.put("switching", s);
        }
        return m;
    }

    private Map<String, Object> base(Target t) {
        Map<String, Object> b = new LinkedHashMap<>();
        b.put("key", t.key());
        b.put("label", t.label());
        Map<String, Object> usage = t.neonProject().isEmpty() ? Map.of() : neon.usageOf(t.neonProject(), false);
        String host = EnvironmentService.dbHost(t.url());
        Object project = usage.get("project");
        b.put("detail", (project != null ? project + " · " : "") + (host == null ? "—" : EnvironmentService.endpointId(host)));
        if (usage.get("cuHours") != null) {
            b.put("cuHours", usage.get("cuHours"));
            b.put("limitHours", usage.get("limitHours"));
        }
        return b;
    }

    /** «2026-12-23T18:45:00Z|primary>backup» → { at, from, to }; null si nunca se cambió. */
    static Map<String, Object> lastSwitch(String raw) {
        if (raw == null || raw.isBlank() || !raw.contains("|")) return null;
        String[] p = raw.split("\\|", 2);
        String[] ft = p[1].split(">", 2);
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("at", p[0]);
        m.put("from", ft[0]);
        m.put("to", ft.length > 1 ? ft[1] : null);
        return m;
    }

    /** Último deploy del servicio en Render: { status, finished, startedAt }; null si no se pudo leer. */
    private Map<String, Object> deploy() {
        if (deployCached != null && deployAt.plus(DEPLOY_CACHE).isAfter(Instant.now())) return deployCached;
        try {
            JsonNode arr = render("GET", "/deploys?limit=1", null);
            JsonNode d = arr.path(0).path("deploy");
            if (d.isMissingNode()) return null;
            Map<String, Object> m = new LinkedHashMap<>();
            String status = d.path("status").asText("");
            m.put("status", status);
            m.put("finished", FINISHED.contains(status));
            m.put("startedAt", d.path("createdAt").asText(null));
            deployCached = m;
            deployAt = Instant.now();
            return m;
        } catch (Exception e) {
            log.warn("[base] no se pudo leer el último deploy de Render: {}", e.getMessage());
            return null;
        }
    }

    /**
     * Cambia el back de prod a la otra base: escribe DB_URL / DB_USERNAME / DB_PASSWORD / NEON_PROJECT_ID y DB_SWITCHED
     * en Render y lanza un deploy. Devuelve el estado nuevo.
     */
    public Map<String, Object> switchTo(String targetKey) {
        doSwitch(targetKey);
        return status();
    }

    /**
     * Cambio automático (DatabaseAutoSwitchJob), ya con las escrituras en pausa y los datos copiados: cambia y vigila el
     * deploy. Si Render no logra desplegar, regresa las variables a la base actual y quita la pausa.
     */
    public void switchAndWatch(String targetKey) {
        Target previous = active();
        String previousSwitched = prop("DB_SWITCHED");
        doSwitch(targetKey);
        Thread t = new Thread(() -> watchDeploy(previous, previousSwitched), "db-switch-watch");
        t.setDaemon(true);
        t.start();
    }

    private void watchDeploy(Target previous, String previousSwitched) {
        Instant limit = Instant.now().plus(Duration.ofMinutes(12));
        try {
            Thread.sleep(20_000);
            while (Instant.now().isBefore(limit)) {
                deployAt = Instant.EPOCH;
                Map<String, Object> d = deploy();
                if (d != null && Boolean.TRUE.equals(d.get("finished"))) {
                    if ("live".equals(d.get("status"))) return;   // la instancia nueva ya atiende; esta se apaga sola
                    break;
                }
                Thread.sleep(15_000);
            }
            log.error("[base] el deploy del cambio no quedó en línea; se regresan las variables a {}",
                    previous == null ? "?" : previous.label());
            if (previous != null) {
                putEnv("DB_URL", previous.url());
                putEnv("DB_USERNAME", previous.username());
                putEnv("DB_PASSWORD", previous.password());
                if (!previous.neonProject().isEmpty()) putEnv("NEON_PROJECT_ID", previous.neonProject());
                if (!previousSwitched.isBlank()) putEnv("DB_SWITCHED", previousSwitched);
            }
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        } catch (Exception e) {
            log.error("[base] no se pudieron regresar las variables: {}", e.getMessage());
        } finally {
            endWriteBlock();
        }
    }

    private void doSwitch(String targetKey) {
        if (!configured()) throw new IllegalStateException("Faltan variables: " + String.join(", ", missing()));
        Target active = active();
        Target target = "primary".equals(targetKey) ? primary() : "backup".equals(targetKey) ? backup() : null;
        if (target == null) throw new IllegalArgumentException("Base desconocida: " + targetKey);
        if (active != null && active.key().equals(target.key()))
            throw new IllegalArgumentException("El back ya usa " + target.label());
        Map<String, Object> dep = deploy();
        if (dep != null && Boolean.FALSE.equals(dep.get("finished")))
            throw new IllegalStateException("Hay un deploy en curso en Render; espera a que termine");
        // Antes de tocar Render: si el back no podría conectarse a la otra base, no se cambia nada
        checkConnection(target);
        try {
            putEnv("DB_URL", target.url());
            putEnv("DB_USERNAME", target.username());
            putEnv("DB_PASSWORD", target.password());
            if (!target.neonProject().isEmpty()) putEnv("NEON_PROJECT_ID", target.neonProject());
            putEnv("DB_SWITCHED", Instant.now().toString().replaceFirst("\\.\\d+Z$", "Z") + "|"
                    + (active == null ? "?" : active.key()) + ">" + target.key());
            render("POST", "/deploys", "{\"clearCache\":\"do_not_clear\"}");
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
            throw new IllegalStateException("Se interrumpió el cambio de base");
        } catch (IllegalStateException e) {
            throw e;
        } catch (Exception e) {
            log.error("[base] falló el cambio a {}: {}", target.label(), e.getMessage());
            throw new IllegalStateException("No se pudo cambiar la base en Render: " + e.getMessage());
        }
        log.warn("[base] cambio de base de prod: {} → {}; Render vuelve a desplegar el back",
                active == null ? "?" : active.label(), target.label());
        deployAt = Instant.EPOCH;
    }

    /** Se conecta a la base destino con sus datos (select 1); si falla, el cambio no se hace. */
    private static void checkConnection(Target t) {
        try (Connection c = DriverManager.getConnection(t.url(), t.username(), t.password());
             Statement st = c.createStatement()) {
            st.execute("select 1");
        } catch (Exception e) {
            log.warn("[base] no se pudo conectar a {}: {}", t.label(), e.getMessage());
            throw new IllegalStateException("No se pudo conectar a " + t.label() + " con sus variables (" + e.getMessage()
                    + "). Revisa DB_" + ("primary".equals(t.key()) ? "PRIMARY" : "BACKUP") + "_URL, _USERNAME y _PASSWORD; no se cambió nada.");
        }
    }

    private void putEnv(String key, String value) throws Exception {
        render("PUT", "/env-vars/" + key, json.writeValueAsString(Map.of("value", value)));
    }

    private JsonNode render(String method, String path, String body) throws Exception {
        HttpRequest.Builder b = HttpRequest.newBuilder(URI.create(RENDER + prop("RENDER_SERVICE_ID") + path))
                .timeout(TIMEOUT)
                .header("Authorization", "Bearer " + prop("RENDER_SWITCH_API_KEY"))
                .header("Accept", "application/json");
        if (body != null) b.header("Content-Type", "application/json");
        b.method(method, body == null ? HttpRequest.BodyPublishers.noBody() : HttpRequest.BodyPublishers.ofString(body));
        HttpResponse<String> res = http.send(b.build(), HttpResponse.BodyHandlers.ofString());
        if (res.statusCode() >= 400) {
            String hint = res.statusCode() == 401 ? " (revisa RENDER_SWITCH_API_KEY)" : res.statusCode() == 404 ? " (revisa RENDER_SERVICE_ID)" : "";
            throw new IllegalStateException("Render respondió " + res.statusCode() + hint);
        }
        return res.body() == null || res.body().isBlank() ? json.createObjectNode() : json.readTree(res.body());
    }
}
