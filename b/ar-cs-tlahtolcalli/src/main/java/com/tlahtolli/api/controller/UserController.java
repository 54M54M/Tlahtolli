package com.tlahtolli.api.controller;

import com.tlahtolli.api.dto.request.UserRequest;
import com.tlahtolli.api.dto.request.SwitchLanguageRequest;
import com.tlahtolli.api.dto.request.UpdateUserRequest;
import com.tlahtolli.api.security.CurrentUser;
import com.tlahtolli.api.dto.response.UserResponse;
import com.tlahtolli.api.entity.User;
import com.tlahtolli.api.service.ChimalliService;
import com.tlahtolli.api.service.CourseAccess;
import com.tlahtolli.api.service.EmailVerificationService;
import com.tlahtolli.api.service.UserService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/users")
public class UserController {

    private final UserService userService;
    private final EmailVerificationService verification;
    private final CourseAccess courses;
    private final ChimalliService chimalli;

    public UserController(UserService userService, EmailVerificationService verification, CourseAccess courses,
                          ChimalliService chimalli) {
        this.userService = userService;
        this.verification = verification;
        this.courses = courses;
        this.chimalli = chimalli;
    }

    @GetMapping
    public List<UserResponse> getAll() {
        return userService.getAll().stream().map(UserResponse::from).toList();
    }

    @GetMapping("/count")
    public Map<String, Long> count() {
        return Map.of("count", (long) userService.getAll().size());
    }

    /** El propio usuario al abrir la app: antes de responder, un chimalli cuida la racha si hace falta. */
    @GetMapping("/{id}")
    public ResponseEntity<UserResponse> getById(@PathVariable Integer id) {
        var found = userService.getById(id);
        found.filter(u -> u.getId().equals(CurrentUser.get().userId())).ifPresent(chimalli::guard);
        return found.map(UserResponse::from).map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    @GetMapping("/by-username/{username}")
    public ResponseEntity<UserResponse> getByUsername(@PathVariable String username) {
        // Por id, no por el usuario del token: el token trae el usuario que tenía al iniciar sesión
        var found = userService.getByUsername(username);
        if (!CurrentUser.isAdmin() && found.map(u -> !u.getId().equals(CurrentUser.get().userId())).orElse(true))
            return ResponseEntity.status(403).build();
        return found.map(UserResponse::from).map(ResponseEntity::ok).orElse(ResponseEntity.notFound().build());
    }

    @PostMapping
    public ResponseEntity<?> create(@Valid @RequestBody UserRequest dto) {
        try {
            User user = new User();
            user.setUsername(dto.username());
            user.setFullName(dto.fullName());
            user.setEmail(dto.email());
            user.setPasswordHash(dto.password());
            user.setUiLang(dto.uiLang());
            if (dto.currentLang() != null) {
                courses.requireLanguage(Math.toIntExact(dto.currentLang()));
                user.setCurrentLang(Math.toIntExact(dto.currentLang()));
            }
            User saved = userService.create(user);
            verification.sendQuietly(saved);   // si el proveedor falla, la cuenta se crea igual y puede reenviarlo
            return ResponseEntity.status(HttpStatus.CREATED).body(UserResponse.from(saved));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(Map.of("error", e.getMessage()));
        }
    }

    @PutMapping("/{id}")
    public ResponseEntity<UserResponse> update(@PathVariable Integer id, @Valid @RequestBody UpdateUserRequest dto) {
        User body = new User();
        body.setUsername(dto.username());
        body.setFullName(dto.fullName());
        body.setEmail(dto.email());
        if (dto.currentLang() != null) {
            courses.requireLanguage(Math.toIntExact(dto.currentLang()));
            body.setCurrentLang(Math.toIntExact(dto.currentLang()));
        }
        return userService.update(id, body).map(UserResponse::from).map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    @PutMapping("/{id}/language")
    public ResponseEntity<?> switchLanguage(@PathVariable Integer id,
            @Valid @RequestBody SwitchLanguageRequest body) {
        courses.requireLanguage(body.languageId());
        return userService.switchLanguage(id, body.languageId()).map(UserResponse::from).map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> delete(@PathVariable Integer id) {
        return userService.delete(id) ? ResponseEntity.noContent().build() : ResponseEntity.notFound().build();
    }
}
