package com.tlahtolli.api.controller;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

import org.springframework.jdbc.core.JdbcTemplate;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.tlahtolli.api.entity.Language;
import com.tlahtolli.api.service.CourseAccess;

/**
 * Créditos de cada curso (página pública /creditos). Solo las personas que aceptaron aparecer (consent) y solo de
 * los cursos que quien pregunta puede ver: los publicados; los que están en pruebas, para tester/admin.
 */
@RestController
@RequestMapping("/api/credits")
public class CreditController {

    private final JdbcTemplate jdbc;
    private final CourseAccess courses;

    public CreditController(JdbcTemplate jdbc, CourseAccess courses) {
        this.jdbc = jdbc;
        this.courses = courses;
    }

    public record Link(String label, String url) {}
    /** username: su cuenta en la app, si está ligada (la página enlaza a su perfil). */
    public record Credit(String name, String role, String variant, List<Link> links, String username) {}

    private static final ObjectMapper JSON = new ObjectMapper();

    /** Enlaces de la columna jsonb; solo https (nunca javascript: ni http:). */
    static List<Link> links(String json) {
        if (json == null || json.isBlank()) return List.of();
        try {
            List<Link> out = new ArrayList<>();
            for (JsonNode n : JSON.readTree(json)) {
                String url = n.path("url").asText("");
                String label = n.path("label").asText("");
                if (url.startsWith("https://") && url.length() <= 300) out.add(new Link(label.isBlank() ? "Perfil" : label, url));
            }
            return out;
        } catch (Exception e) {
            return List.of();
        }
    }

    /** [{ code, name, nativeName, flag, draft, credits: [...] }] en el orden de los cursos; también los que no tienen créditos. */
    @GetMapping
    public List<Map<String, Object>> all() {
        Map<Integer, List<Credit>> byLanguage = jdbc.query("""
                select c.language_id, c.display_name, c.role, c.variant, c.links::text as links, u.username
                  from ct_credits c
                  left join ta_users u on u.id = c.user_id
                 where c.consent = true
                 order by c.language_id, c.sort_order, c.id
                """, (rs, i) -> Map.entry(rs.getInt("language_id"), new Credit(
                        rs.getString("display_name"), rs.getString("role"), rs.getString("variant"),
                        links(rs.getString("links")), rs.getString("username"))))
                .stream()
                .collect(Collectors.groupingBy(Map.Entry::getKey, LinkedHashMap::new,
                        Collectors.mapping(Map.Entry::getValue, Collectors.toList())));

        List<Map<String, Object>> out = new ArrayList<>();
        for (Language l : courses.visibleLanguages()) {
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("code", l.getCode());
            m.put("name", l.getLangName());
            m.put("nativeName", l.getNativeName());
            m.put("flag", l.getFlag());
            m.put("draft", l.isDraft());
            m.put("credits", byLanguage.getOrDefault(l.getId(), List.of()));
            out.add(m);
        }
        return out;
    }
}
