package com.tlahtolli.api.push;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.time.ZoneId;
import java.time.ZonedDateTime;

import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;

import com.tlahtolli.api.entity.PushSubscription;

class ReminderJobTest {

    private static final ZoneId MX = ZoneId.of("America/Mexico_City");

    @ParameterizedTest(name = "ahora {0}, último aviso {1} → {2}")
    @CsvSource({
            "06:30, ,                 false",   // nunca antes de las 7:00
            "08:59, ,                 false",   // antes del primer aviso
            "09:00, ,                 true",
            "13:00, 2026-12-01T09:00, false",   // el de las 9 ya salió
            "15:00, 2026-12-01T09:00, true",
            "15:30, 2026-12-01T15:00, false",
            "20:10, 2026-12-01T15:00, true",
            "21:59, 2026-12-01T20:00, false",
            "22:00, 2026-12-01T15:00, false",   // después de las 22:00 nunca
            "16:00, 2026-12-01T14:30, false",   // el servidor despertó tarde: al menos 2 h entre avisos
            "16:40, 2026-12-01T14:30, true",
            "09:05, 2026-11-30T20:00, true",    // día nuevo
    })
    void due(String now, String last, boolean expected) {
        PushSubscription s = new PushSubscription();
        s.setLastSentAt(last == null ? null : LocalDateTime.parse(last).atZone(MX).toInstant());
        ZonedDateTime t = ZonedDateTime.of(LocalDate.of(2026, 12, 1), LocalTime.parse(now), MX);
        assertThat(ReminderJob.due(s, t)).isEqualTo(expected);
    }

    @ParameterizedTest(name = "hora elegida {0}: ahora {1}, último aviso {2} → {3}")
    @CsvSource({
            "11, 10:50, ,                 false",   // antes de su hora
            "11, 11:00, ,                 true",
            "11, 15:00, 2026-12-01T11:00, false",   // con hora elegida, uno solo al día
            "11, 09:00, ,                 false",   // las 9 ya no son suyas
    })
    void chosenHour(short hour, String now, String last, boolean expected) {
        PushSubscription s = new PushSubscription();
        s.setLastSentAt(last == null ? null : LocalDateTime.parse(last).atZone(MX).toInstant());
        ZonedDateTime t = ZonedDateTime.of(LocalDate.of(2026, 12, 1), LocalTime.parse(now), MX);
        assertThat(ReminderJob.due(s, t, ReminderJob.slots(hour))).isEqualTo(expected);
    }

    @org.junit.jupiter.api.Test
    void slots() {
        assertThat(ReminderJob.slots(null)).hasSize(3);
        assertThat(ReminderJob.slots((short) 6)).hasSize(3);      // fuera de horario: automático
        assertThat(ReminderJob.slots((short) 21)).containsExactly(LocalTime.of(21, 0));
        assertThat(ReminderJob.ALL_HOURS).first().isEqualTo(LocalTime.of(7, 0));
        assertThat(ReminderJob.ALL_HOURS).last().isEqualTo(LocalTime.of(21, 0));
    }

    @ParameterizedTest
    @CsvSource({ "America/Bogota, America/Bogota", "no/existe, America/Mexico_City", "'', America/Mexico_City" })
    void zone(String id, String expected) {
        assertThat(ReminderJob.zone(id).getId()).isEqualTo(expected);
    }
}
