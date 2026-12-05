package com.tlahtolli.api.controller;

import java.util.List;
import java.util.Map;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.server.ResponseStatusException;

import com.tlahtolli.api.security.CurrentUser;
import com.tlahtolli.api.security.SessionVersions;

/**
 * Monitor · reportes de ejercicios y de perfiles (ta_reports) y suspensión de cuentas. Solo administradores.
 * Suspender: la cuenta no puede iniciar sesión, se cierran sus sesiones y deja de aparecer en perfiles,
 * listas, búsquedas y sugerencias. Reactivar lo revierte (tiene que volver a iniciar sesión).
 */
@RestController
@RequestMapping("/api/admin")
public class AdminReportController {

    private static final Logger LOGGER = LoggerFactory.getLogger(AdminReportController.class);

    public record StatusRequest(String status) {}
    public record SuspendRequest(Boolean suspended) {}

    private final JdbcTemplate jdbc;
    private final SessionVersions sessions;

    public AdminReportController(JdbcTemplate jdbc, SessionVersions sessions) {
        this.jdbc = jdbc;
        this.sessions = sessions;
    }

    /** status: pending (por defecto) · resolved · all. Máx. 200, los más recientes primero. */
    @GetMapping("/reports")
    public Map<String, Object> list(@RequestParam(defaultValue = "pending") String status,
                                    @RequestParam(defaultValue = "all") String kind) {
        String st = List.of("pending", "resolved", "all").contains(status) ? status : "pending";
        String kd = List.of("exercise", "profile", "all").contains(kind) ? kind : "all";
        List<Map<String, Object>> rows = jdbc.queryForList("""
                select r.id, r.kind, r.subject, r.reasons, r.comment, r.details::text as details, r.status,
                       r.created_at, r.resolved_at,
                       r.reporter_id, rep.username as reporter,
                       r.reported_id, tgt.username as reported, tgt.suspended_at as reported_suspended_at,
                       (select count(1) from ta_reports x where x.reported_id = r.reported_id) as reported_total
                  from ta_reports r
                  left join ta_users rep on rep.id = r.reporter_id
                  left join ta_users tgt on tgt.id = r.reported_id
                 where (? = 'all' or r.status = ?) and (? = 'all' or r.kind = ?)
                 order by r.created_at desc
                 limit 200
                """, st, st, kd, kd);
        Integer pending = jdbc.queryForObject("select count(1) from ta_reports where status = 'pending'", Integer.class);
        return Map.of("items", rows, "pending", pending == null ? 0 : pending);
    }

    @PutMapping("/reports/{id}")
    public Map<String, Object> status(@PathVariable Integer id, @RequestBody StatusRequest body) {
        String st = body == null ? null : body.status();
        if (!"pending".equals(st) && !"resolved".equals(st)) throw new IllegalArgumentException("Estado inválido");
        int n = jdbc.update("""
                update ta_reports set status = ?, resolved_at = case when ? = 'resolved' then now() else null end where id = ?
                """, st, st, id);
        if (n == 0) throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Reporte no encontrado");
        return Map.of("id", id, "status", st);
    }

    /** { suspended: true | false } */
    @PostMapping("/users/{id}/suspend")
    @Transactional
    public Map<String, Object> suspend(@PathVariable Integer id, @RequestBody SuspendRequest body) {
        boolean on = body != null && Boolean.TRUE.equals(body.suspended());
        if (on && id.equals(CurrentUser.get().userId())) throw new IllegalArgumentException("No puedes suspender tu propia cuenta");
        List<String> roles = jdbc.queryForList("select role from ta_users where id = ?", String.class, id);
        if (roles.isEmpty()) throw new ResponseStatusException(HttpStatus.NOT_FOUND, "Usuario no encontrado");
        if (on && "admin".equals(roles.get(0))) throw new IllegalArgumentException("Quítale el rol de administrador antes de suspenderlo");
        jdbc.update("""
                update ta_users
                   set suspended_at = case when ?::boolean then coalesce(suspended_at, now()) else null end,
                       token_version = token_version + 1
                 where id = ?
                """, on, id);
        if (on) jdbc.update("delete from ta_push_subs where user_id = ?", id);   // sin recordatorios mientras esté suspendida
        sessions.forget(id);
        LOGGER.info("[monitor] usuario {} {} por {}", id, on ? "suspendido" : "reactivado", CurrentUser.get().username());
        return Map.of("id", id, "suspended", on);
    }
}
