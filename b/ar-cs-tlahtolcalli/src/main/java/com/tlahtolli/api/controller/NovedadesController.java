package com.tlahtolli.api.controller;

import java.util.List;
import java.util.Map;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.tlahtolli.api.security.CurrentUser;
import com.tlahtolli.api.service.FriendsService;

/** Vista Novedades: tabla de la semana, rachas con amigos y choques de mano. Siempre con el usuario del token. */
@RestController
@RequestMapping("/api/novedades")
public class NovedadesController {

    public record InviteRequest(String username) {}

    private final FriendsService friends;

    public NovedadesController(FriendsService friends) {
        this.friends = friends;
    }

    private Integer me() { return CurrentUser.get().userId(); }

    /** { requests, invites, streaks, week, feed, friends } */
    @GetMapping
    public Map<String, Object> overview() {
        return friends.overview(me());
    }

    /** Amigos mutuos sin racha conmigo: [{ username }] */
    @GetMapping("/invitables")
    public List<Map<String, Object>> invitable() {
        return friends.invitable(me());
    }

    @PostMapping("/rachas")
    public Map<String, Object> invite(@RequestBody InviteRequest body) {
        return friends.invite(me(), body == null ? null : body.username());
    }

    @PostMapping("/rachas/{id}/aceptar")
    public Map<String, Object> accept(@PathVariable int id) {
        return friends.accept(me(), id);
    }

    /** Rechaza, cancela o termina la racha. */
    @DeleteMapping("/rachas/{id}")
    public ResponseEntity<Void> remove(@PathVariable int id) {
        friends.remove(me(), id);
        return ResponseEntity.noContent().build();
    }

    /** Chocar la mano: { fives, mine } */
    @PostMapping("/eventos/{id}/chocar")
    public Map<String, Object> highFive(@PathVariable int id) {
        return friends.highFive(me(), id);
    }
}
