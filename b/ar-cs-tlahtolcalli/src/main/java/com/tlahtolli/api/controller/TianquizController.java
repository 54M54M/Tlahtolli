package com.tlahtolli.api.controller;

import java.util.Map;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.tlahtolli.api.security.CurrentUser;
import com.tlahtolli.api.service.TianquizService;

/** Tianquiz: tomīn, chimalli y energía. Siempre usa el usuario del token. */
@RestController
@RequestMapping("/api/tianquiz")
public class TianquizController {

    public record BuyRequest(String item) {}

    private final TianquizService tianquiz;

    public TianquizController(TianquizService tianquiz) {
        this.tianquiz = tianquiz;
    }

    private Integer me() { return CurrentUser.get().userId(); }

    @GetMapping
    public Map<String, Object> state() {
        return tianquiz.state(me());
    }

    /** item: chimalli · energia1 · energia3 */
    @PostMapping("/comprar")
    public Map<String, Object> buy(@RequestBody BuyRequest body) {
        return tianquiz.buy(me(), body == null ? null : body.item());
    }

    /** Repaso rápido terminado: regala energía. */
    @PostMapping("/repaso")
    public Map<String, Object> repaso() {
        return tianquiz.repaso(me());
    }

    /** Días que cuidó un chimalli sin que el usuario lo haya visto: { days, streak, chimalli, chimalliMax, nextFree } */
    @GetMapping("/cuidado")
    public Map<String, Object> care() {
        return tianquiz.care(me());
    }

    @PostMapping("/cuidado/visto")
    public org.springframework.http.ResponseEntity<Void> careSeen() {
        tianquiz.careSeen(me());
        return org.springframework.http.ResponseEntity.noContent().build();
    }
}
