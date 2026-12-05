package com.tlahtolli.api.service;

import java.time.Duration;
import java.time.Instant;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;

/**
 * Ajustes que se cambian desde el monitor sin reiniciar el servicio (ct_settings: key → value).
 * Se leen de la base cada minuto como máximo y SOLO cuando una petición los pide (getInt): las tareas programadas
 * usan getCachedInt, que nunca consulta, para no mantener encendida la base (Neon se suspende sin consultas).
 * Si la tabla aún no existe se usan los valores por defecto.
 */
@Service
public class AppSettings {

    private static final Logger LOGGER = LoggerFactory.getLogger(AppSettings.class);
    private static final Duration TTL = Duration.ofMinutes(1);

    private final JdbcTemplate jdbc;
    private volatile Map<String, String> values = Map.of();
    private volatile Instant loadedAt = Instant.EPOCH;

    public AppSettings(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    public int getInt(String key, int fallback) {
        String v = all().get(key);
        if (v == null) return fallback;
        try {
            return Integer.parseInt(v.trim());
        } catch (NumberFormatException e) {
            return fallback;
        }
    }

    /** Lo último que se leyó, sin consultar la base (para tareas programadas). */
    public int getCachedInt(String key, int fallback) {
        String v = values.get(key);
        if (v == null) return fallback;
        try {
            return Integer.parseInt(v.trim());
        } catch (NumberFormatException e) {
            return fallback;
        }
    }

    /** Guarda (o reemplaza) un ajuste; vale desde ya. */
    public void put(String key, String value) {
        jdbc.update("""
                insert into ct_settings (key, value) values (?, ?)
                on conflict (key) do update set value = excluded.value, updated_at = now()
                """, key, value);
        reload();
    }

    public Map<String, String> all() {
        if (loadedAt.plus(TTL).isBefore(Instant.now())) reload();
        return values;
    }

    public synchronized void reload() {
        try {
            Map<String, String> m = new ConcurrentHashMap<>();
            jdbc.query("select key, value from ct_settings", rs -> { m.put(rs.getString(1), rs.getString(2)); });
            values = Map.copyOf(m);
        } catch (Exception e) {
            LOGGER.info("[ajustes] no se pudo leer ct_settings, se usan los valores por defecto: {}", e.getMessage());
        }
        loadedAt = Instant.now();
    }
}
