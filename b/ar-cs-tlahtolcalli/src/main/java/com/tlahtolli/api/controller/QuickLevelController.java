package com.tlahtolli.api.controller;

import java.util.Map;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.tlahtolli.api.security.CurrentUser;
import com.tlahtolli.api.service.CourseAccess;
import com.tlahtolli.api.service.QuickAttemptService;

/** Intentos del nivel rápido (3 por nivel al día). Siempre con el usuario del token. */
@RestController
@RequestMapping("/api/learning/levels/{levelId}/quick/intentos")
public class QuickLevelController {

    private final QuickAttemptService attempts;
    private final CourseAccess courses;

    public QuickLevelController(QuickAttemptService attempts, CourseAccess courses) {
        this.attempts = attempts;
        this.courses = courses;
    }

    private Integer me() { return CurrentUser.get().userId(); }

    /** { remaining, max, exercises, lives } */
    @GetMapping
    public Map<String, Object> status(@PathVariable Integer levelId) {
        courses.requireLevel(levelId);
        return attempts.status(me(), levelId);
    }

    /** Empieza un intento (lo cuenta). Sin intentos → 429. */
    @PostMapping
    public Map<String, Object> start(@PathVariable Integer levelId) {
        courses.requireLevel(levelId);
        return attempts.start(me(), levelId);
    }
}
