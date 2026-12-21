package com.tlahtolli.api.service;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;

/**
 * Cursos publicados para la landing: nombre, familia, descripción, variante y conteos.
 *
 * Se lee de Neon una vez y se guarda en memoria {@link #TTL_MS} (por idioma de la app). No tiene tarea
 * programada: al vencer no consulta nada; la siguiente visita a la landing lo vuelve a leer. Así Neon solo se
 * despierta por esto como mucho una vez cada 12 horas, y solo si alguien entra.
 * Un curso recién publicado aparece al vencer o al reiniciar el servicio en Render.
 */
@Service
public class LanguageSummaryService {

    private static final Logger LOGGER = LoggerFactory.getLogger(LanguageSummaryService.class);

    /** 12 horas */
    static final long TTL_MS = 12 * 60 * 60 * 1000L;

    private static final String SQL = """
            select l.code, coalesce(d.name, de.name, l.lang_name) as name, l.native_name, l.family,
                   case ? when 'en' then f.name_en when 'pt' then coalesce(f.name_pt, f.name_es) else f.name_es end as family_name,
                   coalesce(d.description, de.description) as description,
                   coalesce(d.variant, de.variant) as variant,
                   (select count(1) from ct_levels lv where lv.language_id = l.id) as levels,
                   (select count(1) from ct_units u join ct_levels lv on lv.id = u.level_id
                     where lv.language_id = l.id) as units,
                   (select count(1) from ct_vocabulary v where v.language_id = l.id) as words,
                   (select count(1) from ct_exercises e join ct_units u on u.id = e.unit_id
                      join ct_levels lv on lv.id = u.level_id where lv.language_id = l.id) as exercises
              from ct_languages l
              left join ct_families f on f.code = l.family
              left join ct_language_desc d on d.language_id = l.id and d.locale = ?
              left join ct_language_desc de on de.language_id = l.id and de.locale = 'es'
             where l.status = 'published'
             order by l.id
            """;

    private record Entry(List<Map<String, Object>> rows, long loadedAt) {}

    private final JdbcTemplate jdbc;
    private final Map<String, Entry> cache = new ConcurrentHashMap<>();

    public LanguageSummaryService(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    /** Idioma de la app: 'es', 'en' o 'pt' (cualquier otro valor = 'es'). */
    static String locale(String lang) {
        return com.tlahtolli.api.util.UiLang.of(lang);
    }

    public List<Map<String, Object>> summary(String lang) {
        String loc = locale(lang);
        Entry e = cache.get(loc);
        long now = System.currentTimeMillis();
        if (e != null && now - e.loadedAt() < TTL_MS) return e.rows();
        try {
            List<Map<String, Object>> rows = jdbc.query(SQL, (rs, i) -> {
                Map<String, Object> m = new LinkedHashMap<>();
                m.put("code", rs.getString("code"));
                m.put("name", rs.getString("name"));
                m.put("nativeName", rs.getString("native_name"));
                m.put("family", rs.getString("family"));
                m.put("familyName", rs.getString("family_name"));
                m.put("description", rs.getString("description"));
                m.put("variant", rs.getString("variant"));
                m.put("levels", rs.getInt("levels"));
                m.put("units", rs.getInt("units"));
                m.put("words", rs.getInt("words"));
                m.put("exercises", rs.getInt("exercises"));
                return m;
            }, loc, loc);
            rows = List.copyOf(rows);
            cache.put(loc, new Entry(rows, now));
            LOGGER.info("[landing] resumen de cursos cargado ({}): {} cursos", loc, rows.size());
            return rows;
        } catch (RuntimeException ex) {
            // si la base falla, se sirve lo último que había (aunque esté vencido)
            if (e != null) {
                LOGGER.warn("[landing] no se pudo recargar el resumen ({}); se usa el anterior: {}", loc, ex.getMessage());
                return e.rows();
            }
            LOGGER.error("[landing] no se pudo cargar el resumen ({}): {}", loc, ex.getMessage());
            throw ex;
        }
    }

    /** Para pruebas o para forzar la recarga. */
    public void clear() {
        cache.clear();
    }
}
