package com.tlahtolli.api.controller;

import java.security.MessageDigest;
import java.nio.charset.StandardCharsets;
import java.util.Map;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.tlahtolli.api.security.CurrentUser;
import com.tlahtolli.api.service.PlanService;

/**
 * Planes de apoyo.
 *   GET  /api/plan          → plan del usuario del token (y paga los tomīn diarios de Plus)
 *   POST /api/kofi/webhook  → aviso de Ko-fi (público; se valida con KOFI_VERIFICATION_TOKEN)
 */
@RestController
public class PlanController {

    private static final Logger LOGGER = LoggerFactory.getLogger(PlanController.class);

    private final PlanService plans;
    private final ObjectMapper json = new ObjectMapper();
    private final String kofiToken;

    public PlanController(PlanService plans, @Value("${KOFI_VERIFICATION_TOKEN:}") String kofiToken) {
        this.plans = plans;
        this.kofiToken = kofiToken == null ? "" : kofiToken.trim();
    }

    @GetMapping("/api/plan")
    public Map<String, Object> mine() {
        Integer me = CurrentUser.get().userId();
        plans.dailyBonus(me);
        return plans.describe(me);
    }

    /**
     * Ko-fi manda un formulario con el campo «data» (JSON). Responde 200 aunque no dé beneficios, para que Ko-fi
     * no reintente; 401 solo si el token no coincide.
     */
    @PostMapping(value = "/api/kofi/webhook", consumes = MediaType.APPLICATION_FORM_URLENCODED_VALUE)
    public ResponseEntity<Map<String, Object>> kofi(@RequestParam("data") String data) {
        if (kofiToken.isEmpty()) {
            LOGGER.error("[kofi] llegó un aviso pero falta KOFI_VERIFICATION_TOKEN en el servidor");
            return ResponseEntity.status(503).body(Map.of("ok", false));
        }
        JsonNode d;
        try {
            d = json.readTree(data);
        } catch (Exception e) {
            LOGGER.warn("[kofi] aviso con JSON inválido");
            return ResponseEntity.badRequest().body(Map.of("ok", false));
        }
        if (!sameToken(d.path("verification_token").asText(""))) {
            LOGGER.warn("[kofi] aviso con token equivocado");
            return ResponseEntity.status(401).body(Map.of("ok", false));
        }
        String result = plans.applyKofi(d);
        LOGGER.info("[kofi] aviso {} → {}", d.path("message_id").asText(""), result);
        return ResponseEntity.ok(Map.of("ok", true, "result", result));
    }

    private boolean sameToken(String got) {
        return MessageDigest.isEqual(kofiToken.getBytes(StandardCharsets.UTF_8), got.getBytes(StandardCharsets.UTF_8));
    }
}
