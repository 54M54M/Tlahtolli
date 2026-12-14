package com.tlahtolli.api.controller;

import java.util.List;
import java.util.Map;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import com.tlahtolli.api.security.CurrentUser;

import com.tlahtolli.api.service.AccountService;
import com.tlahtolli.api.service.DataExportService;
import com.tlahtolli.api.service.UserCoursesService;
import com.tlahtolli.api.service.EmailVerificationService;

/** Cuenta propia. Siempre usa el usuario del token, nunca un id del cliente. */
@RestController
@RequestMapping("/api/account")
public class AccountController {

    public record ProfileRequest(String fullName, String username) {}
    public record PasswordRequest(String currentPassword, String newPassword) {}
    public record EmailRequest(String email, String password) {}
    public record DeleteRequest(String password) {}
    public record LangRequest(String lang) {}

    private final AccountService account;
    private final EmailVerificationService verification;

    private final DataExportService exports;
    private final UserCoursesService courses;

    public AccountController(AccountService account, EmailVerificationService verification, DataExportService exports,
                             UserCoursesService courses) {
        this.account = account;
        this.verification = verification;
        this.exports = exports;
        this.courses = courses;
    }

    /** «Mis cursos»: idioma seleccionado primero y los que ya empezó. */
    @GetMapping("/courses")
    public List<Map<String, Object>> courses() {
        return courses.list(me());
    }

    /** Quitar un idioma: borra su avance. No el seleccionado, y siempre queda al menos uno. */
    @DeleteMapping("/courses/{languageId}")
    public List<Map<String, Object>> removeCourse(@PathVariable Integer languageId) {
        return courses.remove(me(), languageId);
    }

    /** «Descargar mis datos»: JSON con todo lo que guarda la app de la cuenta (como archivo adjunto). */
    @GetMapping("/export")
    public ResponseEntity<Map<String, Object>> export() {
        Map<String, Object> data = exports.export(me());
        String day = java.time.LocalDate.now().toString();
        return ResponseEntity.ok()
                .header("Content-Disposition", "attachment; filename=\"tlahtolcalli-mis-datos-" + day + ".json\"")
                .header("Cache-Control", "no-store")
                .body(data);
    }

    private Integer me() { return CurrentUser.get().userId(); }

    @GetMapping
    public Map<String, Object> info() {
        return account.info(account.get(me()));
    }

    @GetMapping("/username-available")
    public Map<String, Object> usernameAvailable(@RequestParam String username) {
        String problem = account.usernameProblem(username == null ? null : username.trim(), me());
        return problem == null ? Map.of("available", true) : Map.of("available", false, "reason", problem);
    }

    /** Idioma de la interfaz (es | en): lo usan los correos y los avisos de todos sus dispositivos. */
    @PutMapping("/lang")
    public Map<String, Object> lang(@RequestBody LangRequest body) {
        return Map.of("uiLang", account.setUiLang(me(), body == null ? null : body.lang()));
    }

    @PutMapping("/profile")
    public Map<String, Object> profile(@RequestBody ProfileRequest body) {
        return account.info(account.updateProfile(me(), body.fullName(), body.username()));
    }

    @PutMapping("/password")
    public ResponseEntity<Void> password(@RequestBody PasswordRequest body) {
        account.changePassword(me(), body.currentPassword(), body.newPassword());
        return ResponseEntity.noContent().build();
    }

    @PostMapping("/email")
    public Map<String, Object> changeEmail(@RequestBody EmailRequest body) {
        return account.info(account.requestEmailChange(me(), body.email(), body.password()));
    }

    @DeleteMapping("/email")
    public Map<String, Object> cancelEmailChange() {
        return account.info(account.cancelEmailChange(me()));
    }

    /** Reenvía la verificación (del correo pendiente si hay uno; si no, del actual). */
    @PostMapping("/email/resend")
    public ResponseEntity<Void> resend() {
        verification.send(account.get(me()));
        return ResponseEntity.noContent().build();
    }

    @PostMapping("/delete")
    public ResponseEntity<Void> delete(@RequestBody DeleteRequest body) {
        account.delete(me(), body.password());
        return ResponseEntity.noContent().build();
    }
}
