package com.tlahtolli.api.controller;

import java.util.List;
import java.util.Map;

import org.springframework.http.ResponseEntity;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.tlahtolli.api.service.PlanService;

/** Monitor · avisos de Ko-fi: ver los recientes y ligar a una cuenta los que llegaron con otro correo. */
@RestController
@RequestMapping("/api/admin/kofi")
public class AdminKofiController {

    public record AssignRequest(String username) {}

    private final PlanService plans;
    private final JdbcTemplate jdbc;

    public AdminKofiController(PlanService plans, JdbcTemplate jdbc) {
        this.plans = plans;
        this.jdbc = jdbc;
    }

    @GetMapping
    public List<Map<String, Object>> recent() {
        return plans.recentKofi();
    }

    @PostMapping("/{messageId}/asignar")
    public ResponseEntity<Map<String, Object>> assign(@PathVariable String messageId, @RequestBody AssignRequest body) {
        String username = body == null || body.username() == null ? "" : body.username().trim().replaceFirst("^@", "");
        Integer userId = jdbc.query("select id from ta_users where lower(username) = lower(?)", (rs, i) -> rs.getInt(1), username)
                .stream().findFirst().orElseThrow(() -> new IllegalArgumentException("No existe ese usuario"));
        plans.assignKofi(messageId, userId);
        return ResponseEntity.ok(Map.of("ok", true));
    }
}
