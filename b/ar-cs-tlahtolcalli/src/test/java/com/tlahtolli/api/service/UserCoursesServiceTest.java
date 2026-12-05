package com.tlahtolli.api.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.web.server.ResponseStatusException;

import com.tlahtolli.api.entity.Language;
import com.tlahtolli.api.support.FakeJdbc;

/** «Mis cursos»: listar y quitar idiomas (UserCoursesService). */
class UserCoursesServiceTest {

    private static final int ME = 1, NHN = 1, TUS = 2, ZAI = 3;

    private FakeJdbc jdbc;
    private UserCoursesService service;

    @BeforeEach
    void setUp() {
        jdbc = new FakeJdbc();
        CourseAccess courses = mock(CourseAccess.class);
        // Los idiomas se arman antes del when(...): stubbear un mock dentro de otro stubbing deja el primero sin terminar
        List<Language> visible = List.of(lang(NHN, "nhn"), lang(TUS, "tus"), lang(ZAI, "zai"));
        when(courses.visibleLanguages()).thenReturn(visible);
        service = new UserCoursesService(jdbc, courses);
        jdbc.on("select current_lang from ta_users where id = ?", List.of(NHN));
        jdbc.on("select language_id from ta_user_stats", List.of(TUS, NHN, ZAI));
        Map<String, Object> units = new LinkedHashMap<>();
        units.put("language_id", TUS);
        units.put("count", 4);
        jdbc.on("from ta_user_progress p", List.of(units));
    }

    private static Language lang(int id, String code) {
        Language l = mock(Language.class);
        when(l.getId()).thenReturn(id);
        when(l.getCode()).thenReturn(code);
        when(l.getLangName()).thenReturn(code.toUpperCase());
        return l;
    }

    @Test
    @DisplayName("el idioma seleccionado va primero y marcado como actual, sin repetir")
    void list() {
        List<Map<String, Object>> r = service.list(ME);
        assertThat(r).extracting(m -> m.get("code")).containsExactly("nhn", "tus", "zai");
        assertThat(r.get(0)).containsEntry("current", true);
        assertThat(r.get(1)).containsEntry("current", false).containsEntry("unitsCompleted", 4);
    }

    @Test
    @DisplayName("quitar borra el avance de ese idioma (historial, unidades, días y estadísticas)")
    void removes() {
        service.remove(ME, TUS);
        assertThat(jdbc.calls("delete from ta_lesson_history")).singleElement()
                .satisfies(c -> assertThat(c.args()).containsExactly(ME, TUS));
        assertThat(jdbc.calls("delete from ta_user_progress")).singleElement()
                .satisfies(c -> assertThat(c.sql()).contains("lv.language_id = ?"));
        assertThat(jdbc.calls("delete from ta_study_days")).hasSize(1);
        assertThat(jdbc.calls("delete from ta_user_stats")).singleElement()
                .satisfies(c -> assertThat(c.args()).containsExactly(ME, TUS));
        assertThat(jdbc.calls("delete from ta_users")).isEmpty();
    }

    @Test
    @DisplayName("el idioma actual no se puede quitar")
    void notCurrent() {
        assertThatThrownBy(() -> service.remove(ME, NHN))
                .isInstanceOf(IllegalArgumentException.class).hasMessageContaining("Cambia de idioma");
        assertThat(jdbc.calls("delete from")).isEmpty();
    }

    @Test
    @DisplayName("siempre queda al menos un idioma")
    void atLeastOne() {
        jdbc.on("select current_lang from ta_users where id = ?", new ArrayList<>(java.util.Collections.singletonList((Integer) null)));
        jdbc.on("select language_id from ta_user_stats", List.of(TUS));
        assertThatThrownBy(() -> service.remove(ME, TUS))
                .isInstanceOf(IllegalArgumentException.class).hasMessageContaining("al menos un idioma");
        assertThat(jdbc.calls("delete from")).isEmpty();
    }

    @Test
    @DisplayName("un idioma que no está en sus cursos: 404")
    void notMine() {
        jdbc.on("select language_id from ta_user_stats", List.of(TUS));
        assertThatThrownBy(() -> service.remove(ME, ZAI))
                .isInstanceOf(ResponseStatusException.class).hasMessageContaining("404");
    }
}
