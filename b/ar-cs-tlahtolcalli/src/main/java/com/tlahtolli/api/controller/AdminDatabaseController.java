package com.tlahtolli.api.controller;

import java.util.Map;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.tlahtolli.api.metrics.DatabaseSwitchService;

/**
 * Tarjeta «Base de datos de prod» del monitor: qué base usa el back y el cambio a la otra (DatabaseSwitchService).
 * Solo administradores (regla /api/admin/** en SecurityConfig).
 */
@RestController
@RequestMapping("/api/admin/database")
public class AdminDatabaseController {

    private final DatabaseSwitchService sw;

    public AdminDatabaseController(DatabaseSwitchService sw) {
        this.sw = sw;
    }

    @GetMapping
    public Map<String, Object> status() {
        return sw.status();
    }

    /** { "target": "primary" | "backup" } → cambia DB_URL en Render y lanza el deploy. */
    @PostMapping("/switch")
    public ResponseEntity<Map<String, Object>> switchTo(@RequestBody Map<String, String> body) {
        try {
            return ResponseEntity.ok(sw.switchTo(body == null ? null : body.get("target")));
        } catch (IllegalStateException e) {
            return ResponseEntity.status(HttpStatus.CONFLICT).body(Map.of("error", e.getMessage()));
        }
    }
}
