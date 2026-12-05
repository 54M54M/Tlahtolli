package com.tlahtolli.api.controller;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.server.ResponseStatusException;

import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.ObjectMapper;

/**
 * Monitor · créditos de los cursos (ct_credits): todos, también los que aún no aceptan aparecer (consent = false).
 * Solo administradores (regla /api/admin/** en SecurityConfig). La página pública usa GET /api/credits.
 */
@RestController
@RequestMapping("/api/admin/credits")
public class AdminCreditController {

    private static final ObjectMapper JSON = new ObjectMapper();
    private static final int MAX_LINKS = 6;

    private final JdbcTemplate jdbc;

    public AdminCreditController(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    public record CreditRequest(Integer languageId, String displayName, String role, String variant,
            List<CreditController.Link> links, Integer sortOrder, Boolean consent, String username) {}

    @GetMapping
    public List<Map<String, Object>> list() {
        return jdbc.query("""
                select c.id, c.language_id, l.code, c.display_name, c.role, c.variant, c.links::text as links,
                       c.sort_order, c.consent, c.created_at, u.username
                  from ct_credits c
                  join ct_languages l on l.id = c.language_id
                  left join ta_users u on u.id = c.user_id
                 order by l.code, c.sort_order, c.id
                """, (rs, i) -> {
                    Map<String, Object> m = new java.util.LinkedHashMap<>();
                    m.put("id", rs.getInt("id"));
                    m.put("languageId", rs.getInt("language_id"));
                    m.put("code", rs.getString("code"));
                    m.put("displayName", rs.getString("display_name"));
                    m.put("role", rs.getString("role"));
                    m.put("variant", rs.getString("variant"));
                    m.put("links", CreditController.links(rs.getString("links")));
                    m.put("sortOrder", rs.getInt("sort_order"));
                    m.put("consent", rs.getBoolean("consent"));
                    m.put("createdAt", rs.getTimestamp("created_at"));
                    m.put("username", rs.getString("username"));
                    return m;
                });
    }

    @PostMapping
    public ResponseEntity<Map<String, Object>> create(@RequestBody CreditRequest b) {
        Valid v = validate(b);
        Integer id = jdbc.queryForObject("""
                insert into ct_credits (language_id, display_name, role, variant, links, sort_order, consent, user_id)
                values (?, ?, ?, ?, ?::jsonb, ?, ?, ?) returning id
                """, Integer.class, b.languageId(), v.name, v.role, v.variant, v.links, v.sort, v.consent, v.userId);
        return ResponseEntity.status(HttpStatus.CREATED).body(Map.of("id", id));
    }

    @PutMapping("/{id}")
    public Map<String, Object> update(@PathVariable Integer id, @RequestBody CreditRequest b) {
        Valid v = validate(b);
        int n = jdbc.update("""
                update ct_credits
                   set language_id = ?, display_name = ?, role = ?, variant = ?, links = ?::jsonb,
                       sort_order = ?, consent = ?, user_id = ?
                 where id = ?
                """, b.languageId(), v.name, v.role, v.variant, v.links, v.sort, v.consent, v.userId, id);
        if (n == 0) throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Crédito no encontrado");
        return Map.of("id", id);
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> delete(@PathVariable Integer id) {
        return jdbc.update("delete from ct_credits where id = ?", id) > 0
                ? ResponseEntity.noContent().build() : ResponseEntity.notFound().build();
    }

    private record Valid(String name, String role, String variant, String links, int sort, boolean consent, Integer userId) {}

    private Valid validate(CreditRequest b) {
        if (b == null || b.languageId() == null) throw bad("Elige el idioma");
        String name = trim(b.displayName(), 120);
        String role = trim(b.role(), 200);
        if (name == null) throw bad("Falta el nombre");
        if (role == null) throw bad("Falta en qué ayudó");
        List<CreditController.Link> links = new ArrayList<>();
        if (b.links() != null) for (CreditController.Link l : b.links()) {
            if (l == null || l.url() == null || l.url().isBlank()) continue;
            String url = l.url().trim();
            if (!url.startsWith("https://") || url.length() > 300) throw bad("Los enlaces deben empezar con https://");
            String label = trim(l.label(), 40);
            links.add(new CreditController.Link(label == null ? "Perfil" : label, url));
        }
        if (links.size() > MAX_LINKS) throw bad("Máximo " + MAX_LINKS + " enlaces");
        // Cuenta ligada (opcional), por nombre de usuario: insignia de colaborador en su perfil
        Integer userId = null;
        String username = trim(b.username(), 51);
        if (username != null) {
            String clean = username.startsWith("@") ? username.substring(1) : username;
            List<Integer> ids = jdbc.queryForList("select id from ta_users where lower(username) = lower(?)", Integer.class, clean);
            if (ids.isEmpty()) throw bad("No existe el usuario " + clean);
            userId = ids.get(0);
        }
        try {
            return new Valid(name, role, trim(b.variant(), 120), JSON.writeValueAsString(links),
                    b.sortOrder() == null ? 0 : b.sortOrder(), Boolean.TRUE.equals(b.consent()), userId);
        } catch (JsonProcessingException e) {
            throw bad("Enlaces inválidos");
        }
    }

    private static String trim(String v, int max) {
        if (v == null || v.isBlank()) return null;
        String t = v.trim();
        return t.length() > max ? t.substring(0, max) : t;
    }

    /** IllegalArgumentException → 400 { error } (GlobalExceptionHandler): el monitor muestra el mensaje. */
    private static IllegalArgumentException bad(String msg) {
        return new IllegalArgumentException(msg);
    }
}
