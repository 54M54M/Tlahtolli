package com.tlahtolli.api.push;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.LocalDate;
import java.time.LocalTime;
import java.time.ZoneId;
import java.time.ZonedDateTime;

import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;

import com.tlahtolli.api.entity.PushSubscription;

class ReminderJobTest {

    private static final ZoneId MX = ZoneId.of("America/Mexico_City");

    @ParameterizedTest(name = "hora {0}, ahora {1}, último {2} → {3}")
    @CsvSource({
            "19:00, 18:59, ,           false",   // todavía no
            "19:00, 19:00, ,           true",
            "19:00, 21:50, ,           true",
            "19:00, 22:00, ,           false",   // fuera de la ventana de 3 h
            "19:00, 19:30, 2026-12-01, false",   // ya se mandó hoy
            "19:00, 19:30, 2026-11-30, true",
            "22:30, 23:59, ,           true",    // la ventana cruza la medianoche
    })
    void due(String at, String now, String last, boolean expected) {
        PushSubscription s = new PushSubscription();
        s.setRemindAt(LocalTime.parse(at));
        s.setLastSent(last == null ? null : LocalDate.parse(last));
        ZonedDateTime t = ZonedDateTime.of(LocalDate.of(2026, 12, 1), LocalTime.parse(now), MX);
        assertThat(ReminderJob.due(s, t)).isEqualTo(expected);
    }

    @ParameterizedTest
    @CsvSource({ "America/Bogota, America/Bogota", "no/existe, America/Mexico_City", "'', America/Mexico_City" })
    void zone(String id, String expected) {
        assertThat(ReminderJob.zone(id).getId()).isEqualTo(expected);
    }
}
