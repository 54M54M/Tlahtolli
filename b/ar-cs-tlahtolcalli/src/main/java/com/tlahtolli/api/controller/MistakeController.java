package com.tlahtolli.api.controller;

import java.util.List;
import java.util.Map;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.tlahtolli.api.security.CurrentUser;
import com.tlahtolli.api.service.MistakeService;
import com.tlahtolli.api.service.RateLimits;

/** Repaso de errores. Siempre con el usuario del token y su idioma actual. */
@RestController
@RequestMapping("/api/repaso/errores")
public class MistakeController {

    public record WordsRequest(List<String> misses, List<String> hits) {}

    private final MistakeService mistakes;
    private final RateLimits limits;

    public MistakeController(MistakeService mistakes, RateLimits limits) {
        this.mistakes = mistakes;
        this.limits = limits;
    }

    private Integer me() { return CurrentUser.get().userId(); }

    /** [{ word, misses, hits }] */
    @GetMapping
    public List<Map<String, Object>> review() {
        return mistakes.review(me());
    }

    /** Fallos y aciertos de una lección terminada. */
    @PostMapping
    public ResponseEntity<Void> record(@RequestBody WordsRequest body) {
        if (body != null) mistakes.record(me(), body.misses(), body.hits());
        return ResponseEntity.noContent().build();
    }

    /** Repaso de errores terminado: { earned, tomin, left } */
    @PostMapping("/terminado")
    public Map<String, Object> finish(@RequestBody WordsRequest body) {
        limits.check("tianquiz", me());
        return mistakes.finish(me(), body == null ? null : body.misses(), body == null ? null : body.hits());
    }
}
