package com.tlahtolli.api.config;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.jdbc.CannotGetJdbcConnectionException;
import org.springframework.transaction.CannotCreateTransactionException;

class GlobalExceptionHandlerTest {

    private final GlobalExceptionHandler handler = new GlobalExceptionHandler();

    @Test
    @DisplayName("la base no responde: 503 con maintenance para que el front muestre «En mantenimiento»")
    void databaseDown() {
        for (Exception e : new Exception[] {
                new CannotCreateTransactionException("Could not open JPA EntityManager"),
                new CannotGetJdbcConnectionException("Failed to obtain JDBC Connection") }) {
            var r = handler.handleDatabaseDown(e);
            assertThat(r.getStatusCode().value()).isEqualTo(503);
            assertThat(r.getBody()).containsEntry("maintenance", true);
        }
    }
}
