package com.tlahtolli.api.service;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;

import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.node.ArrayNode;
import com.fasterxml.jackson.databind.node.ObjectNode;
import com.tlahtolli.api.entity.Achievement;
import com.tlahtolli.api.entity.WritingSystem;
import com.tlahtolli.api.util.UiLang;

/**
 * Logros y glosario en el idioma de la app (en | pt): ct_achievement_desc y ct_writing_system_desc.
 * Sin texto en ese idioma (o en español) se queda el original.
 *
 * Las dos tablas son pequeñas: se leen completas una vez y se guardan en memoria {@link #TTL_MS}. Sin tarea programada:
 * al vencer no consulta nada; la siguiente petición las vuelve a leer.
 */
@Service
public class CatalogTexts {

    private static final Logger LOGGER = LoggerFactory.getLogger(CatalogTexts.class);

    /** 12 horas */
    static final long TTL_MS = 12 * 60 * 60 * 1000L;

    record AchText(String title, String description, String requirement) {}

    record WsText(String systemName, String description, String notes, String hints) {}

    private record Snapshot(Map<String, Map<Integer, AchText>> achievements, Map<String, Map<Integer, WsText>> writing,
            Map<Integer, Achievement> base, long loadedAt) {}

    private final JdbcTemplate jdbc;
    private final ObjectMapper json = new ObjectMapper();
    private volatile Snapshot snap;

    public CatalogTexts(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    private Snapshot snap() {
        Snapshot s = snap;
        if (s != null && System.currentTimeMillis() - s.loadedAt() < TTL_MS) return s;
        try {
            Map<String, Map<Integer, AchText>> ach = new HashMap<>();
            jdbc.query("select achievement_id, locale, title, description, requirement from ct_achievement_desc", rs -> {
                ach.computeIfAbsent(rs.getString("locale"), k -> new HashMap<>()).put(rs.getInt("achievement_id"),
                        new AchText(rs.getString("title"), rs.getString("description"), rs.getString("requirement")));
            });
            Map<String, Map<Integer, WsText>> ws = new HashMap<>();
            jdbc.query("select writing_system_id, locale, system_name, description, notes, hints from ct_writing_system_desc", rs -> {
                ws.computeIfAbsent(rs.getString("locale"), k -> new HashMap<>()).put(rs.getInt("writing_system_id"),
                        new WsText(rs.getString("system_name"), rs.getString("description"), rs.getString("notes"), rs.getString("hints")));
            });
            Map<Integer, Achievement> base = new HashMap<>();
            jdbc.query("select id, title, icon from ct_achievements", rs -> {
                Achievement a = new Achievement();
                a.setId(rs.getInt("id"));
                a.setTitle(rs.getString("title"));
                a.setIcon(rs.getString("icon"));
                base.put(a.getId(), a);
            });
            snap = new Snapshot(ach, ws, base, System.currentTimeMillis());
            LOGGER.info("[textos] logros y glosario cargados: {} y {} idiomas", ach.size(), ws.size());
            return snap;
        } catch (RuntimeException e) {
            if (s != null) {
                LOGGER.warn("[textos] no se pudieron recargar; se usan los anteriores: {}", e.getMessage());
                return s;
            }
            LOGGER.error("[textos] no se pudieron cargar los textos de logros y glosario: {}", e.getMessage());
            return new Snapshot(Map.of(), Map.of(), Map.of(), 0);
        }
    }

    /** Copia del logro con título, descripción y requisito en ese idioma (el original si no hay texto). */
    public Achievement localize(Achievement a, String lang) {
        String l = UiLang.of(lang);
        if (a == null || UiLang.ES.equals(l)) return a;
        AchText t = snap().achievements().getOrDefault(l, Map.of()).get(a.getId());
        if (t == null) return a;
        Achievement c = new Achievement();
        c.setId(a.getId());
        c.setTitle(t.title());
        c.setDescription(t.description() != null ? t.description() : a.getDescription());
        c.setIcon(a.getIcon());
        c.setXpReward(a.getXpReward());
        c.setRequirement(t.requirement() != null ? t.requirement() : a.getRequirement());
        c.setCategory(a.getCategory());
        c.setRarity(a.getRarity());
        c.setLanguageTag(a.getLanguageTag());
        return c;
    }

    /** Etiqueta de una novedad de logro («🎉 Primer Día») en ese idioma; la guardada si no hay texto. */
    public String achievementLabel(Integer achievementId, String stored, String lang) {
        String l = UiLang.of(lang);
        if (achievementId == null || UiLang.ES.equals(l)) return stored;
        Snapshot s = snap();
        AchText t = s.achievements().getOrDefault(l, Map.of()).get(achievementId);
        if (t == null) return stored;
        Achievement a = s.base().get(achievementId);
        String icon = a == null || a.getIcon() == null ? "" : a.getIcon() + " ";
        return icon + t.title();
    }

    /** Copia del sistema de escritura con nombre, descripción, notas y explicación de cada letra en ese idioma. */
    public WritingSystem localize(WritingSystem w, String lang) {
        String l = UiLang.of(lang);
        if (w == null || UiLang.ES.equals(l)) return w;
        WsText t = snap().writing().getOrDefault(l, Map.of()).get(w.getId());
        if (t == null) return w;
        WritingSystem c = new WritingSystem();
        c.setId(w.getId());
        c.setLanguageId(w.getLanguageId());
        c.setSystemType(w.getSystemType());
        c.setSystemName(t.systemName() != null ? t.systemName() : w.getSystemName());
        c.setDescription(t.description() != null ? t.description() : w.getDescription());
        c.setCharacters(withHints(w.getCharacters(), t.hints()));
        c.setRules(w.getRules());
        c.setNotes(t.notes() != null ? t.notes() : w.getNotes());
        return c;
    }

    /** Cambia el «hint» de cada letra (characters: [{letter, hint, …}]) por el del idioma. */
    String withHints(String characters, String hints) {
        if (characters == null || hints == null || hints.isBlank()) return characters;
        try {
            Map<String, String> map = json.readValue(hints, new TypeReference<Map<String, String>>() {});
            ArrayNode arr = (ArrayNode) json.readTree(characters);
            arr.forEach(n -> {
                if (n instanceof ObjectNode o && o.hasNonNull("letter")) {
                    String h = map.get(o.get("letter").asText());
                    if (h != null) o.put("hint", h);
                }
            });
            return json.writeValueAsString(arr);
        } catch (Exception e) {
            LOGGER.warn("[textos] no se pudieron aplicar las explicaciones de letras: {}", e.getMessage());
            return characters;
        }
    }

    // Nombre de cada curso por idioma de la app (ct_language_desc; sin fila o sin nombre, ct_languages.lang_name)
    private record LangNames(Map<String, Map<Integer, String>> byLocale, Map<Integer, String> base, long loadedAt) {}
    private volatile LangNames langNames;

    /** Nombre del curso en ese idioma («Maya yucateco», «Yucatec Maya»); null si no existe. */
    public String languageName(Integer languageId, String lang) {
        if (languageId == null) return null;
        LangNames n = langNames();
        String name = n.byLocale().getOrDefault(UiLang.of(lang), Map.of()).get(languageId);
        if (name == null) name = n.byLocale().getOrDefault(UiLang.ES, Map.of()).get(languageId);
        return name != null ? name : n.base().get(languageId);
    }

    private LangNames langNames() {
        LangNames n = langNames;
        if (n != null && System.currentTimeMillis() - n.loadedAt() < TTL_MS) return n;
        try {
            Map<String, Map<Integer, String>> byLocale = new HashMap<>();
            jdbc.query("select language_id, locale, name from ct_language_desc where name is not null", rs -> {
                byLocale.computeIfAbsent(rs.getString("locale"), k -> new HashMap<>()).put(rs.getInt("language_id"), rs.getString("name"));
            });
            Map<Integer, String> base = new HashMap<>();
            jdbc.query("select id, lang_name from ct_languages", rs -> {
                base.put(rs.getInt("id"), rs.getString("lang_name"));
            });
            langNames = new LangNames(byLocale, base, System.currentTimeMillis());
            return langNames;
        } catch (RuntimeException e) {
            LOGGER.warn("[textos] no se pudieron cargar los nombres de los cursos: {}", e.getMessage());
            return n != null ? n : new LangNames(Map.of(), Map.of(), 0);
        }
    }

    /** Para pruebas o para forzar la recarga. */
    public void clear() {
        snap = null;
        langNames = null;
    }

    List<String> loadedLocales() {
        return List.copyOf(snap().achievements().keySet());
    }
}
