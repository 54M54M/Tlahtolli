package com.tlahtolli.api.controller;

import java.util.List;
import java.util.Map;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import org.springframework.http.HttpStatus;

import com.tlahtolli.api.security.CurrentUser;
import com.tlahtolli.api.security.TokenService;
import com.tlahtolli.api.service.ReportService;
import com.tlahtolli.api.service.ProfileService;

/** Perfiles y seguidores. Siempre con sesión; el usuario que pregunta sale del token. */
@RestController
@RequestMapping("/api/profiles")
public class ProfileController {

    public record PrivacyRequest(Boolean profilePublic) {}
    public record ProfileReport(List<String> reasons, String comment, String appVersion) {}

    private final ProfileService profiles;
    private final ReportService reports;

    public ProfileController(ProfileService profiles, ReportService reports) {
        this.profiles = profiles;
        this.reports = reports;
    }

    private Integer me() { return CurrentUser.get().userId(); }

    // ── El mío ──
    @GetMapping("/me")
    public Map<String, Object> mine() { return profiles.me(me()); }

    @PutMapping("/me/privacy")
    public Map<String, Object> privacy(@RequestBody PrivacyRequest body) {
        if (body == null || body.profilePublic() == null) throw new IllegalArgumentException("Falta profilePublic");
        return Map.of("profilePublic", profiles.setPublic(me(), body.profilePublic()));
    }

    @GetMapping("/me/requests")
    public List<Map<String, Object>> requests() { return profiles.requests(me()); }

    @PostMapping("/me/requests/{username}")
    public ResponseEntity<Void> accept(@PathVariable String username) {
        profiles.accept(me(), username);
        return ResponseEntity.noContent().build();
    }

    /** Rechaza la solicitud o quita al seguidor. */
    @DeleteMapping("/me/followers/{username}")
    public ResponseEntity<Void> removeFollower(@PathVariable String username) {
        profiles.removeFollower(me(), username);
        return ResponseEntity.noContent().build();
    }

    /** Personas que quizá conozcas, de 10 en 10: { items, hasMore } */
    @GetMapping("/me/suggestions")
    public Map<String, Object> suggestions(@RequestParam(defaultValue = "0") int offset) {
        return profiles.suggestions(me(), offset);
    }

    /** Puntito rojo: { requests, newFollowers, total } desde la última vez que abrió Amigos */
    @GetMapping("/me/notice")
    public Map<String, Object> notice() { return profiles.notice(me()); }

    @PostMapping("/me/notice/seen")
    public ResponseEntity<Void> seen() {
        profiles.seen(me());
        return ResponseEntity.noContent().build();
    }

    @GetMapping("/me/blocks")
    public List<Map<String, Object>> blocks() { return profiles.blocked(me()); }

    /** Buscar por usuario: ?q= (desde 3 letras). */
    @GetMapping
    public List<Map<String, Object>> search(@RequestParam(defaultValue = "") String q) { return profiles.search(me(), q); }

    // ── De otros ──
    @GetMapping("/{username}")
    public Map<String, Object> profile(@PathVariable String username) { return profiles.profile(me(), username); }

    @PostMapping("/{username}/follow")
    public Map<String, Object> follow(@PathVariable String username) {
        return Map.of("relation", profiles.follow(me(), username));
    }

    @DeleteMapping("/{username}/follow")
    public Map<String, Object> unfollow(@PathVariable String username) {
        profiles.unfollow(me(), username);
        return Map.of("relation", "none");
    }

    @PostMapping("/{username}/block")
    public ResponseEntity<Void> block(@PathVariable String username) {
        profiles.block(me(), username);
        return ResponseEntity.noContent().build();
    }

    @DeleteMapping("/{username}/block")
    public ResponseEntity<Void> unblock(@PathVariable String username) {
        profiles.unblock(me(), username);
        return ResponseEntity.noContent().build();
    }

    /** Reportar perfil: llega al correo del proyecto como [Reportar] Perfil · @usuario. */
    @PostMapping("/{username}/report")
    public ResponseEntity<Map<String, Object>> report(@PathVariable String username, @RequestBody ProfileReport body) {
        TokenService.Claims c = CurrentUser.get();
        Integer reportedId = profiles.reportable(c.userId(), username);
        reports.sendProfile(c.userId(), c.username(), reportedId, username,
                body == null ? null : body.reasons(), body == null ? null : body.comment(), body == null ? null : body.appVersion());
        return ResponseEntity.status(HttpStatus.ACCEPTED).body(Map.of("ok", true));
    }

    @GetMapping("/{username}/followers")
    public List<Map<String, Object>> followers(@PathVariable String username, @RequestParam(defaultValue = "0") int offset) {
        return profiles.followers(me(), username, offset);
    }

    @GetMapping("/{username}/following")
    public List<Map<String, Object>> following(@PathVariable String username, @RequestParam(defaultValue = "0") int offset) {
        return profiles.following(me(), username, offset);
    }
}
