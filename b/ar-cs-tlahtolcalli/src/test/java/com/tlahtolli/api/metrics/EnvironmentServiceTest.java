package com.tlahtolli.api.metrics;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

/** Ambiente del back (local, dev o prod) y avisos cuando no está con la base de su ambiente. */
class EnvironmentServiceTest {

    @Test
    @DisplayName("APP_ENV manda; sin ella, fuera de Render es local y en Render depende del nombre del servicio")
    void appEnv() {
        assertThat(EnvironmentService.appEnv("DEV", true, "ar-cs-tlahtolcalli")).isEqualTo("dev");
        assertThat(EnvironmentService.appEnv(null, false, null)).isEqualTo("local");
        assertThat(EnvironmentService.appEnv("", true, "ar-cs-dev-tlahtolcalli")).isEqualTo("dev");
        assertThat(EnvironmentService.appEnv("otro", true, "ar-cs-tlahtolcalli")).isEqualTo("prod");
    }

    @Test
    @DisplayName("lee el host y la base de DB_URL")
    void parsesDbUrl() {
        String neon = "jdbc:postgresql://ep-lucky-lab-bo9lz288.c-11.us-east-2.aws.neon.tech/neondb?sslmode=require&channel_binding=require";
        assertThat(EnvironmentService.dbHost(neon)).isEqualTo("ep-lucky-lab-bo9lz288.c-11.us-east-2.aws.neon.tech");
        assertThat(EnvironmentService.dbName(neon)).isEqualTo("neondb");
        assertThat(EnvironmentService.dbHost("jdbc:postgresql://localhost:5432/tlahtolcalli")).isEqualTo("localhost");
        assertThat(EnvironmentService.dbName("jdbc:postgresql://localhost:5432/tlahtolcalli")).isEqualTo("tlahtolcalli");
        assertThat(EnvironmentService.dbHost("")).isNull();
    }

    @Test
    @DisplayName("el host con pooler es el mismo compute que el directo")
    void sameEndpoint() {
        assertThat(EnvironmentService.sameEndpoint("ep-lucky-lab-bo9lz288.c-11.us-east-2.aws.neon.tech",
                "ep-lucky-lab-bo9lz288-pooler.c-11.us-east-2.aws.neon.tech")).isTrue();
        assertThat(EnvironmentService.sameEndpoint("ep-lucky-lab-bo9lz288.c-11.us-east-2.aws.neon.tech",
                "ep-otro-host-123.c-5.us-east-2.aws.neon.tech")).isFalse();
    }

    @Test
    @DisplayName("avisa si el back no está con la base de su ambiente")
    void warnings() {
        var prod = new EnvironmentService.NeonProject("tlahtolcalli", true);
        assertThat(EnvironmentService.warning("local", "localhost", true, null)).isNull();
        assertThat(EnvironmentService.warning("local", "ep-a.c-5.us-east-2.aws.neon.tech", false, prod))
                .contains("back local").contains("«tlahtolcalli»");
        assertThat(EnvironmentService.warning("dev", "localhost", true, null)).contains("dev").contains("base local");
        assertThat(EnvironmentService.warning("dev", "ep-a.neon.tech", false, new EnvironmentService.NeonProject("dev-tlahtolcalli", false)))
                .contains("NEON_PROJECT_ID");
        assertThat(EnvironmentService.warning("prod", "ep-a.neon.tech", false, prod)).isNull();
        assertThat(EnvironmentService.warning("prod", null, false, null)).contains("DB_URL");
    }
}
