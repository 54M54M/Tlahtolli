package com.tlahtolli.api.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.atomic.AtomicInteger;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;

/** Cursos de la landing: una consulta por idioma de la app y luego desde memoria. */
class LanguageSummaryServiceTest {

    @Test
    @DisplayName("'en' y 'pt' cambian el idioma; cualquier otro valor es español")
    void locale() {
        assertThat(LanguageSummaryService.locale("en")).isEqualTo("en");
        assertThat(LanguageSummaryService.locale("EN")).isEqualTo("en");
        assertThat(LanguageSummaryService.locale("pt")).isEqualTo("pt");
        assertThat(LanguageSummaryService.locale("pt-BR")).isEqualTo("pt");
        assertThat(LanguageSummaryService.locale("es")).isEqualTo("es");
        assertThat(LanguageSummaryService.locale("fr")).isEqualTo("es");
        assertThat(LanguageSummaryService.locale(null)).isEqualTo("es");
    }

    @Test
    @DisplayName("consulta la base una vez por idioma y después responde desde memoria")
    void cachesPerLocale() {
        AtomicInteger calls = new AtomicInteger();
        List<Object> args = new ArrayList<>();
        JdbcTemplate jdbc = new JdbcTemplate() {
            @Override
            public <T> List<T> query(String sql, RowMapper<T> rowMapper, Object... a) {
                calls.incrementAndGet();
                args.add(a[0]);
                return List.of();
            }
        };
        LanguageSummaryService s = new LanguageSummaryService(jdbc);
        s.summary("es");
        s.summary("es");
        s.summary("fr");
        s.summary("en");
        s.summary("en");
        assertThat(calls.get()).isEqualTo(2);
        assertThat(args).containsExactly("es", "en");
        s.clear();
        s.summary("es");
        assertThat(calls.get()).isEqualTo(3);
    }

    @Test
    @DisplayName("si la base falla y no hay nada en memoria, el error sube")
    void failsWithoutCache() {
        JdbcTemplate jdbc = new JdbcTemplate() {
            @Override
            public <T> List<T> query(String sql, RowMapper<T> rowMapper, Object... a) {
                throw new IllegalStateException("sin conexión");
            }
        };
        LanguageSummaryService s = new LanguageSummaryService(jdbc);
        assertThatThrownBy(() -> s.summary("es")).isInstanceOf(IllegalStateException.class);
    }
}
