package com.tlahtolli.api.metrics;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

import com.tlahtolli.api.metrics.DatabaseSwitchService.Target;

class DatabaseSwitchServiceTest {

    private static final Target PRIMARY = new Target("primary", "Principal",
            "jdbc:postgresql://ep-jolly-bar-ay6hx1la-pooler.c-5.us-east-2.aws.neon.tech/neondb?sslmode=require", "u", "p", "sparkling");
    private static final Target BACKUP = new Target("backup", "Respaldo",
            "jdbc:postgresql://ep-quiet-sun-a1b2c3d4.us-east-2.aws.neon.tech/neondb?sslmode=require", "u", "p", "backup");

    @Test
    @DisplayName("la base en uso sale del host de DB_URL, con o sin pooler")
    void active() {
        assertThat(DatabaseSwitchService.activeOf(PRIMARY.url(), PRIMARY, BACKUP)).isEqualTo(PRIMARY);
        assertThat(DatabaseSwitchService.activeOf(
                "jdbc:postgresql://ep-jolly-bar-ay6hx1la.c-5.us-east-2.aws.neon.tech/neondb", PRIMARY, BACKUP)).isEqualTo(PRIMARY);
        assertThat(DatabaseSwitchService.activeOf(
                "jdbc:postgresql://ep-quiet-sun-a1b2c3d4-pooler.us-east-2.aws.neon.tech/neondb", PRIMARY, BACKUP)).isEqualTo(BACKUP);
        assertThat(DatabaseSwitchService.activeOf("jdbc:postgresql://localhost:5432/tlahtolcalli", PRIMARY, BACKUP)).isNull();
        assertThat(DatabaseSwitchService.activeOf("", PRIMARY, BACKUP)).isNull();
    }

    @Test
    @DisplayName("DB_SWITCHED: fecha y de qué base a cuál; vacío = nunca se cambió")
    void lastSwitch() {
        var m = DatabaseSwitchService.lastSwitch("2026-12-23T18:45:00Z|primary>backup");
        assertThat(m).containsEntry("at", "2026-12-23T18:45:00Z").containsEntry("from", "primary").containsEntry("to", "backup");
        assertThat(DatabaseSwitchService.lastSwitch("")).isNull();
        assertThat(DatabaseSwitchService.lastSwitch(null)).isNull();
    }
}
