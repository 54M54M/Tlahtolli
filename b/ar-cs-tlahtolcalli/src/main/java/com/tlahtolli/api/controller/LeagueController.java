package com.tlahtolli.api.controller;

import java.util.Map;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.tlahtolli.api.security.CurrentUser;
import com.tlahtolli.api.service.LeagueService;

/** Vista Tabla de la semana. Siempre con el usuario del token. */
@RestController
@RequestMapping("/api/tabla-semana")
public class LeagueController {

    private final LeagueService league;

    public LeagueController(LeagueService league) {
        this.league = league;
    }

    /** { start, endsAt, status, rows, top, bottom, result } */
    @GetMapping
    public Map<String, Object> view() {
        return league.view(CurrentUser.get().userId());
    }

    /** Ya vio su lugar de la semana pasada. */
    @PostMapping("/resultado-visto")
    public ResponseEntity<Void> resultSeen() {
        league.markResultSeen(CurrentUser.get().userId());
        return ResponseEntity.noContent().build();
    }
}
