package com.tlahtolli.api.controller;

import java.util.List;
import java.util.Map;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.tlahtolli.api.service.UsernamePolicy;

/**
 * Monitor · palabras no permitidas en nombres de usuario (ct_blocked_words). Solo administradores.
 * Los cambios se aplican de inmediato (UsernamePolicy.reload) y no afectan a usuarios que ya existen.
 */
@RestController
@RequestMapping("/api/admin/blocked-words")
public class AdminBlockedWordsController {

    public record WordRequest(String word, String match) {}

    private final JdbcTemplate jdbc;
    private final UsernamePolicy policy;

    public AdminBlockedWordsController(JdbcTemplate jdbc, UsernamePolicy policy) {
        this.jdbc = jdbc;
        this.policy = policy;
    }

    @GetMapping
    public List<Map<String, Object>> list() {
        return jdbc.queryForList("select id, word, match, created_at from ct_blocked_words order by word");
    }

    /** Usuarios que ya existen y hoy no pasarían el filtro (para cambiarlos a mano). */
    @GetMapping("/matches")
    public List<Map<String, Object>> matches() {
        return jdbc.queryForList("select id, username from ta_users order by id").stream()
                .filter(u -> !policy.allowed(String.valueOf(u.get("username")))).toList();
    }

    @PostMapping
    public ResponseEntity<Map<String, Object>> create(@RequestBody WordRequest b) {
        String w = b == null || b.word() == null ? "" : b.word().trim().toLowerCase();
        if (w.length() < 2 || w.length() > 60) throw new IllegalArgumentException("Escribe una palabra de 2 a 60 letras");
        String m = b.match() == null ? "exact" : b.match().trim().toLowerCase();
        if (!m.equals("exact") && !m.equals("contains")) throw new IllegalArgumentException("Tipo inválido");
        Integer id = jdbc.queryForObject("""
                insert into ct_blocked_words (word, match) values (?, ?)
                on conflict (word) do update set match = excluded.match
                returning id
                """, Integer.class, w, m);
        policy.reload();
        return ResponseEntity.status(HttpStatus.CREATED).body(Map.of("id", id));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> delete(@PathVariable Integer id) {
        int n = jdbc.update("delete from ct_blocked_words where id = ?", id);
        policy.reload();
        return n > 0 ? ResponseEntity.noContent().build() : ResponseEntity.notFound().build();
    }
}
