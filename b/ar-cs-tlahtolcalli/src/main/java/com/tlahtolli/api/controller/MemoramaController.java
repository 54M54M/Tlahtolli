package com.tlahtolli.api.controller;

import java.util.Map;

import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.tlahtolli.api.security.CurrentUser;
import com.tlahtolli.api.service.MemoramaService;
import com.tlahtolli.api.service.RateLimits;

/** Memorama del Centro de práctica. Siempre con el usuario del token. */
@RestController
@RequestMapping("/api/practica/memorama")
public class MemoramaController {

    private final MemoramaService memorama;
    private final RateLimits limits;

    public MemoramaController(MemoramaService memorama, RateLimits limits) {
        this.memorama = memorama;
        this.limits = limits;
    }

    /** Memorama terminado: { tominEarned, tomin, attemptEarned, tominLeft } */
    @PostMapping("/terminado")
    public Map<String, Object> finish() {
        Integer me = CurrentUser.get().userId();
        limits.check("tianquiz", me);
        return memorama.finish(me);
    }
}
