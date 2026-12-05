package com.tlahtolli.api.service;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowCallbackHandler;

/** Ajustes del monitor (ct_settings). */
class AppSettingsTest {

    @Test
    @DisplayName("lee los valores y usa el de respaldo si falta o no es número")
    void readsValues() {
        JdbcTemplate jdbc = new JdbcTemplate() {
            @Override
            public void query(String sql, RowCallbackHandler rch) {
                try {
                    java.sql.ResultSet rs = org.mockito.Mockito.mock(java.sql.ResultSet.class);
                    org.mockito.Mockito.when(rs.getString(1)).thenReturn("limit.search.max", "limit.follow.max");
                    org.mockito.Mockito.when(rs.getString(2)).thenReturn("12", "x");
                    rch.processRow(rs);
                    rch.processRow(rs);
                } catch (java.sql.SQLException e) {
                    throw new IllegalStateException(e);
                }
            }
        };
        AppSettings s = new AppSettings(jdbc);
        assertThat(s.getInt("limit.search.max", 30)).isEqualTo(12);
        assertThat(s.getInt("limit.follow.max", 60)).isEqualTo(60);
        assertThat(s.getInt("limit.reset_min", 1440)).isEqualTo(1440);
    }

    @Test
    @DisplayName("si la tabla no existe se usan los valores por defecto")
    void missingTable() {
        JdbcTemplate jdbc = new JdbcTemplate() {
            @Override
            public void query(String sql, RowCallbackHandler rch) {
                throw new org.springframework.jdbc.BadSqlGrammarException("ct_settings", sql, new java.sql.SQLException("no existe"));
            }
        };
        assertThat(new AppSettings(jdbc).getInt("limit.search.max", 30)).isEqualTo(30);
    }

    @Test
    @DisplayName("getCachedInt nunca consulta la base")
    void cachedDoesNotQuery() {
        int[] queries = { 0 };
        JdbcTemplate jdbc = new JdbcTemplate() {
            @Override
            public void query(String sql, RowCallbackHandler rch) {
                queries[0]++;
            }
        };
        AppSettings s = new AppSettings(jdbc);
        assertThat(s.getCachedInt("limit.reset_min", 1440)).isEqualTo(1440);
        assertThat(queries[0]).isZero();
        s.getInt("limit.reset_min", 1440);
        assertThat(queries[0]).isEqualTo(1);
    }
}
