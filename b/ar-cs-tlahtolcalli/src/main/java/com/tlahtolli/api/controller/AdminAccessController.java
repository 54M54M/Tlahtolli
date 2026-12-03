package com.tlahtolli.api.controller;

import java.util.ArrayList;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.server.ResponseStatusException;

import com.tlahtolli.api.security.CurrentUser;
import com.tlahtolli.api.security.SessionVersions;
import com.tlahtolli.api.service.CourseAccess;

/**
 * Monitor · rol y acceso a cursos de un usuario (ta_users.role, email_verified y ta_user_course_access).
 * Solo administradores (regla /api/admin/** en SecurityConfig).
 */
@RestController
@RequestMapping("/api/admin/users")
public class AdminAccessController {

    private static final Set<String> ROLES = Set.of("user", "tester", "admin");

    private final JdbcTemplate jdbc;
    private final CourseAccess courses;
    private final SessionVersions sessions;

    public AdminAccessController(JdbcTemplate jdbc, CourseAccess courses, SessionVersions sessions) {
        this.jdbc = jdbc;
        this.courses = courses;
        this.sessions = sessions;
    }

    public record AccessRequest(String role, Boolean emailVerified, List<Integer> languageIds) {}

    /** { role, emailVerified, languageIds } */
    @GetMapping("/{id}/access")
    public Map<String, Object> get(@PathVariable Integer id) {
        List<Map<String, Object>> rows = jdbc.queryForList(
                "select role, email_verified from ta_users where id = ?", id);
        if (rows.isEmpty()) throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Usuario no encontrado");
        List<Integer> langs = jdbc.queryForList(
                "select language_id from ta_user_course_access where user_id = ? order by language_id", Integer.class, id);
        return Map.of("role", rows.get(0).get("role"), "emailVerified", rows.get(0).get("email_verified"),
                "languageIds", langs);
    }

    /**
     * Cambia rol, correo verificado y cursos asignados. Los cursos solo cuentan para tester en el front de
     * desarrollo; sin cursos, el tester ve todos los que están en pruebas. Si cambia el rol se cierran sus
     * sesiones (el rol va dentro del token): tiene que volver a entrar para tomarlo.
     */
    @PutMapping("/{id}/access")
    @Transactional
    public Map<String, Object> put(@PathVariable Integer id, @RequestBody AccessRequest body) {
        if (body == null) throw new IllegalArgumentException("Sin datos");
        List<Map<String, Object>> rows = jdbc.queryForList("select role from ta_users where id = ?", id);
        if (rows.isEmpty()) throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Usuario no encontrado");
        String current = String.valueOf(rows.get(0).get("role"));

        String role = body.role() == null ? current : body.role().trim().toLowerCase();
        if (!ROLES.contains(role)) throw new IllegalArgumentException("Rol inválido");
        if (id.equals(CurrentUser.get().userId()) && !"admin".equals(role))
            throw new IllegalArgumentException("No puedes quitarte el rol de administrador");

        boolean roleChanged = !role.equals(current);
        if (roleChanged) {
            jdbc.update("update ta_users set role = ?, token_version = token_version + 1 where id = ?", role, id);
            Integer tv = jdbc.queryForObject("select token_version from ta_users where id = ?", Integer.class, id);
            sessions.update(id, tv == null ? 0 : tv);
        }
        if (body.emailVerified() != null) {
            jdbc.update("""
                    update ta_users
                       set email_verified = ?::boolean,
                           email_verified_at = case when ?::boolean then coalesce(email_verified_at, now()) else null end
                     where id = ?
                    """, body.emailVerified(), body.emailVerified(), id);
        }
        if (body.languageIds() != null) {
            Set<Integer> ids = new LinkedHashSet<>(body.languageIds());
            jdbc.update("delete from ta_user_course_access where user_id = ?", id);
            List<Object[]> batch = new ArrayList<>();
            for (Integer lang : ids) if (lang != null) batch.add(new Object[] { id, lang });
            if (!batch.isEmpty()) jdbc.batchUpdate("""
                    insert into ta_user_course_access (user_id, language_id)
                    select ?::integer, id from ct_languages where id = ?::integer
                    on conflict do nothing
                    """, batch);
            courses.forgetAssigned(id);
        }
        Map<String, Object> out = new java.util.LinkedHashMap<>(get(id));
        out.put("sessionsClosed", roleChanged);
        return out;
    }
}
