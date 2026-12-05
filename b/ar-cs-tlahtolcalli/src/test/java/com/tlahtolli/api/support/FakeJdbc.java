package com.tlahtolli.api.support;

import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.function.Function;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowCallbackHandler;
import org.springframework.jdbc.core.RowMapper;

/**
 * JdbcTemplate de prueba: responde según un fragmento del SQL y guarda cada llamada.
 * La última regla registrada para un fragmento gana. Sin regla: 0 / true / null / lista vacía.
 */
public class FakeJdbc extends JdbcTemplate {

    public record Call(String sql, Object[] args) {}

    private final Map<String, Function<Object[], Object>> rules = new LinkedHashMap<>();
    public final List<Call> calls = new ArrayList<>();

    public FakeJdbc on(String fragment, Function<Object[], Object> answer) {
        rules.remove(fragment);
        rules.put(fragment, answer);
        return this;
    }

    public FakeJdbc on(String fragment, Object value) {
        return on(fragment, args -> value);
    }

    /** Llamadas cuyo SQL contiene el fragmento. */
    public List<Call> calls(String fragment) {
        return calls.stream().filter(c -> norm(c.sql()).contains(norm(fragment))).toList();
    }

    private Object answer(String sql, Object[] args) {
        calls.add(new Call(sql, args));
        List<String> keys = new ArrayList<>(rules.keySet());
        for (int i = keys.size() - 1; i >= 0; i--)
            if (norm(sql).contains(norm(keys.get(i)))) return rules.get(keys.get(i)).apply(args);
        return null;
    }

    private static String norm(String s) {
        return s.replaceAll("\\s+", " ").trim();
    }

    @Override
    @SuppressWarnings("unchecked")
    public <T> T queryForObject(String sql, Class<T> type, Object... args) {
        Object v = answer(sql, args);
        if (v != null) return (T) v;
        if (type == Integer.class) return (T) Integer.valueOf(0);
        if (type == Boolean.class) return (T) Boolean.TRUE;
        return null;
    }

    @Override
    @SuppressWarnings("unchecked")
    public <T> List<T> queryForList(String sql, Class<T> type, Object... args) {
        Object v = answer(sql, args);
        return v == null ? List.of() : (List<T>) v;
    }

    @Override
    @SuppressWarnings("unchecked")
    public List<Map<String, Object>> queryForList(String sql, Object... args) {
        Object v = answer(sql, args);
        return v == null ? List.of() : (List<Map<String, Object>>) v;
    }

    @Override
    @SuppressWarnings("unchecked")
    public Map<String, Object> queryForMap(String sql, Object... args) {
        Object v = answer(sql, args);
        return v == null ? Map.of() : (Map<String, Object>) v;
    }

    @Override
    public int update(String sql, Object... args) {
        Object v = answer(sql, args);
        return v instanceof Integer n ? n : 1;
    }

    /** La regla devuelve List<Map<columna, valor>>; cada fila pasa por el RowMapper con un ResultSet simulado. */
    @Override
    @SuppressWarnings("unchecked")
    public <T> List<T> query(String sql, RowMapper<T> mapper, Object... args) {
        Object v = answer(sql, args);
        if (v == null) return List.of();
        List<T> out = new ArrayList<>();
        int i = 0;
        for (Map<String, Object> row : (List<Map<String, Object>>) v) {
            try {
                out.add(mapper.mapRow(resultSet(row), i++));
            } catch (SQLException e) {
                throw new IllegalStateException(e);
            }
        }
        return out;
    }

    /** La regla devuelve List<Map<columna, valor>> (en orden); también se leen por posición (getInt(1)…). */
    @Override
    @SuppressWarnings("unchecked")
    public void query(String sql, RowCallbackHandler handler, Object... args) {
        Object v = answer(sql, args);
        if (v == null) return;
        for (Map<String, Object> row : (List<Map<String, Object>>) v) {
            try {
                handler.processRow(resultSet(row));
            } catch (SQLException e) {
                throw new IllegalStateException(e);
            }
        }
    }

    private static ResultSet resultSet(Map<String, Object> row) throws SQLException {
        ResultSet rs = mock(ResultSet.class);
        List<Object> byIndex = new ArrayList<>(row.values());
        when(rs.getInt(org.mockito.ArgumentMatchers.anyInt())).thenAnswer(inv ->
                byIndex.get(inv.<Integer>getArgument(0) - 1) instanceof Number n ? n.intValue() : 0);
        when(rs.getString(org.mockito.ArgumentMatchers.anyInt())).thenAnswer(inv -> {
            Object o = byIndex.get(inv.<Integer>getArgument(0) - 1);
            return o == null ? null : o.toString();
        });
        when(rs.getObject(anyString())).thenAnswer(inv -> row.get(inv.<String>getArgument(0)));
        when(rs.getString(anyString())).thenAnswer(inv -> {
            Object o = row.get(inv.<String>getArgument(0));
            return o == null ? null : o.toString();
        });
        when(rs.getInt(anyString())).thenAnswer(inv -> row.get(inv.<String>getArgument(0)) instanceof Number n ? n.intValue() : 0);
        when(rs.getShort(anyString())).thenAnswer(inv -> row.get(inv.<String>getArgument(0)) instanceof Number n ? n.shortValue() : (short) 0);
        when(rs.getBoolean(anyString())).thenAnswer(inv -> Boolean.TRUE.equals(row.get(inv.<String>getArgument(0))));
        return rs;
    }
}
