package com.tlahtolli.api.dto.request;

import jakarta.validation.constraints.NotNull;

/** Lección de bienvenida terminada (POST /api/user-progress/welcome). */
public record WelcomeRequest(@NotNull Integer userId, @NotNull Integer languageId) {
}
