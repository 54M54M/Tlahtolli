package com.tlahtolli.api.service;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.function.Function;
import java.util.stream.Collectors;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import com.tlahtolli.api.entity.Language;

/**
 * «Mis cursos»: los idiomas de la cuenta (el seleccionado y los que ya empezó, igual que en el perfil) y quitar
 * los que ya no quiere. Quitar BORRA el avance de ese idioma (unidades, historial, días estudiados y estadísticas);
 * el XP total, el nivel y los logros se quedan. El idioma seleccionado no se puede quitar: primero hay que cambiar.
 */
@Service
public class UserCoursesService {

    private static final Logger LOGGER = LoggerFactory.getLogger(UserCoursesService.class);

    /** Unidades de un idioma (unidad → nivel → idioma). */
    private static final String UNITS_OF = """
            select un.id from ct_units un join ct_levels lv on lv.id = un.level_id where lv.language_id = ?
            """;

    private final JdbcTemplate jdbc;
    private final CourseAccess courses;

    public UserCoursesService(JdbcTemplate jdbc, CourseAccess courses) {
        this.jdbc = jdbc;
        this.courses = courses;
    }

    public List<Map<String, Object>> list(Integer userId) {
        Integer current = currentLang(userId);
        Map<Integer, Language> visible = courses.visibleLanguages().stream()
                .collect(Collectors.toMap(Language::getId, Function.identity(), (a, b) -> a));
        Set<Integer> ids = new LinkedHashSet<>();
        if (current != null) ids.add(current);
        ids.addAll(jdbc.queryForList("""
                select language_id from ta_user_stats where user_id = ? order by lessons_done desc, language_id
                """, Integer.class, userId));

        Map<Integer, Integer> units = new LinkedHashMap<>();
        jdbc.query("""
                select lv.language_id, count(1)
                  from ta_user_progress p
                  join ct_units un on un.id = p.unit_id
                  join ct_levels lv on lv.id = un.level_id
                 where p.user_id = ? and p.completed = 1
                 group by lv.language_id
                """, rs -> { units.put(rs.getInt(1), rs.getInt(2)); }, userId);

        List<Map<String, Object>> out = new ArrayList<>();
        for (Integer id : ids) {
            Language l = visible.get(id);
            if (l == null) continue;
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("id", l.getId());
            m.put("code", l.getCode());
            m.put("name", l.getLangName());
            m.put("nativeName", l.getNativeName());
            m.put("flag", l.getFlag());
            m.put("color", l.getColor());
            m.put("current", id.equals(current));
            m.put("unitsCompleted", units.getOrDefault(id, 0));
            out.add(m);
        }
        return out;
    }

    /** Quita el idioma y borra su avance. Devuelve la lista actualizada. */
    @Transactional
    public List<Map<String, Object>> remove(Integer userId, Integer languageId) {
        Integer current = currentLang(userId);
        if (languageId.equals(current))
            throw new IllegalArgumentException("Es tu idioma actual. Cambia de idioma para poder quitarlo.");
        List<Map<String, Object>> mine = list(userId);
        if (mine.stream().noneMatch(c -> languageId.equals(c.get("id"))))
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Ese idioma no está en tus cursos");
        if (mine.size() <= 1) throw new IllegalArgumentException("Debes quedarte con al menos un idioma.");

        int history = jdbc.update("delete from ta_lesson_history where user_id = ? and unit_id in (" + UNITS_OF + ")", userId, languageId);
        int progress = jdbc.update("delete from ta_user_progress where user_id = ? and unit_id in (" + UNITS_OF + ")", userId, languageId);
        jdbc.update("delete from ta_study_days where user_id = ? and language_id = ?", userId, languageId);
        jdbc.update("delete from ta_user_stats where user_id = ? and language_id = ?", userId, languageId);
        LOGGER.info("[cursos] usuario {} quitó el idioma {} ({} unidades, {} lecciones borradas)", userId, languageId, progress, history);
        return list(userId);
    }

    private Integer currentLang(Integer userId) {
        List<Integer> r = jdbc.queryForList("select current_lang from ta_users where id = ?", Integer.class, userId);
        if (r.isEmpty()) throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Usuario no encontrado");
        return r.get(0);
    }
}
