package com.tlahtolli.api.controller;

import java.util.Arrays;
import java.util.List;
import java.util.Map;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import com.tlahtolli.api.security.CurrentUser;
import com.tlahtolli.api.service.FrameService;
import com.tlahtolli.api.service.RateLimits;

/** Marcos del perfil. Siempre con el usuario del token. */
@RestController
@RequestMapping("/api/marcos")
public class FrameController {

    public record FrameRequest(String frame) {}

    private final FrameService frames;
    private final RateLimits limits;

    public FrameController(FrameService frames, RateLimits limits) {
        this.frames = frames;
        this.limits = limits;
    }

    private Integer me() { return CurrentUser.get().userId(); }

    /** { selected, tomin, frames } */
    @GetMapping
    public Map<String, Object> catalog() {
        return frames.catalog(me());
    }

    @PutMapping
    public Map<String, Object> select(@RequestBody FrameRequest body) {
        return frames.select(me(), body == null ? null : body.frame());
    }

    @PostMapping("/comprar")
    public Map<String, Object> buy(@RequestBody FrameRequest body) {
        limits.check("tianquiz", me());
        return frames.buy(me(), body == null ? null : body.frame());
    }

    /** ?u=ana,beto → { ana: { frame, plan }, … } (nombres en minúsculas) */
    @GetMapping("/de")
    public Map<String, Map<String, Object>> of(@RequestParam("u") String users) {
        List<String> names = Arrays.asList(users.split(","));
        return frames.lookup(names);
    }
}
