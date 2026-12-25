package com.tlahtolli.api.service;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.LocalDate;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.stream.IntStream;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

/** Tabla de la semana: zonas, orden, reparto en grupos y avisos (LeagueService). */
class LeagueServiceTest {

    @Test
    @DisplayName("primeros y últimos puestos en proporción al tamaño del grupo")
    void zones() {
        assertThat(LeagueService.zones(13)).isEqualTo(new LeagueService.Zones(5, 3));
        assertThat(LeagueService.zones(10)).isEqualTo(new LeagueService.Zones(4, 2));
        assertThat(LeagueService.zones(6)).isEqualTo(new LeagueService.Zones(2, 1));
        assertThat(LeagueService.zones(3)).isEqualTo(new LeagueService.Zones(1, 1));
        assertThat(LeagueService.zones(2)).isEqualTo(new LeagueService.Zones(1, 0));
        assertThat(LeagueService.zones(1)).isEqualTo(new LeagueService.Zones(1, 0));
        assertThat(LeagueService.zones(0)).isEqualTo(new LeagueService.Zones(0, 0));
        for (int n = 1; n <= 13; n++) {
            LeagueService.Zones z = LeagueService.zones(n);
            assertThat(z.top() + z.bottom()).isLessThanOrEqualTo(n);
        }
    }

    @Test
    @DisplayName("orden: más EXP arriba; con la misma EXP, quien llegó primero; cada quien con su lugar")
    void order() {
        List<Map<String, Object>> rows = List.of(
                row("xochi", 120, 50L, "2026-12-14T10:00:00Z"),
                row("samuel", 298, 90L, "2026-12-14T10:00:00Z"),
                row("ana", 298, 40L, "2026-12-14T11:00:00Z"),       // llegó antes a 298
                row("itzcuin", 0, null, "2026-12-14T09:00:00Z"),
                row("bety", 0, null, "2026-12-14T08:00:00Z"));
        assertThat(LeagueService.sort(rows)).extracting(r -> r.get("username"))
                .containsExactly("ana", "samuel", "xochi", "bety", "itzcuin");
    }

    @Test
    @DisplayName("reparto: grupos de 13 como máximo y parejos")
    void assignSizes() {
        List<Integer> users = IntStream.rangeClosed(1, 30).boxed().toList();
        Map<Integer, Integer> g = LeagueService.assign(users, Set.of());
        Map<Integer, Integer> sizes = new HashMap<>();
        g.values().forEach(no -> sizes.merge(no, 1, Integer::sum));
        assertThat(sizes).hasSize(3);
        assertThat(sizes.values()).allMatch(n -> n == 10);
        assertThat(LeagueService.assign(IntStream.rangeClosed(1, 13).boxed().toList(), Set.of()).values()).containsOnly(1);
        assertThat(LeagueService.assign(IntStream.rangeClosed(1, 14).boxed().toList(), Set.of()).values()).containsOnly(1, 2);
    }

    @Test
    @DisplayName("reparto: dos que se bloquearon van a grupos distintos si se puede")
    void assignBlocks() {
        List<Integer> users = new ArrayList<>(IntStream.rangeClosed(1, 20).boxed().toList());
        Set<Long> blocks = Set.of(LeagueService.pair(1, 2), LeagueService.pair(3, 1));
        Map<Integer, Integer> g = LeagueService.assign(users, blocks);
        assertThat(g.get(1)).isNotEqualTo(g.get(2));
        assertThat(g.get(1)).isNotEqualTo(g.get(3));
    }

    @Test
    @DisplayName("reparto: con pocas personas, el bloqueado entra al mismo grupo (se ve genérico)")
    void assignFewUsers() {
        Map<Integer, Integer> g = LeagueService.assign(List.of(1, 2, 3), Set.of(LeagueService.pair(1, 2)));
        assertThat(g.values()).containsOnly(1);
    }

    @Test
    @DisplayName("avisos: felicitación a los primeros con EXP, ánimo a los últimos que no están en pausa")
    void notice() {
        assertThat(LeagueService.notice(new LeagueService.Result(1, 1, 300, 13, false))).isEqualTo("top");
        assertThat(LeagueService.notice(new LeagueService.Result(1, 5, 80, 13, false))).isEqualTo("top");
        assertThat(LeagueService.notice(new LeagueService.Result(1, 6, 70, 13, false))).isNull();
        assertThat(LeagueService.notice(new LeagueService.Result(1, 11, 10, 13, false))).isEqualTo("bottom");
        assertThat(LeagueService.notice(new LeagueService.Result(1, 13, 0, 13, false))).isEqualTo("bottom");
        assertThat(LeagueService.notice(new LeagueService.Result(1, 13, 0, 13, true))).isNull();     // en pausa
        assertThat(LeagueService.notice(new LeagueService.Result(1, 2, 0, 6, false))).isNull();      // sin EXP no se felicita
        assertThat(LeagueService.notice(new LeagueService.Result(1, 6, 0, 6, false))).isEqualTo("bottom");
        assertThat(LeagueService.notice(new LeagueService.Result(1, 2, 5, 2, false))).isNull();      // con 2 no hay últimos
    }

    @Test
    @DisplayName("la pausa mira las 2 semanas anteriores")
    void pauseFrom() {
        assertThat(LeagueService.pauseFrom(LocalDate.of(2026, 12, 28))).isEqualTo(LocalDate.of(2026, 12, 14));
    }

    private static Map<String, Object> row(String username, long xp, Long lastId, String joinedAt) {
        Map<String, Object> m = new HashMap<>();
        m.put("username", username);
        m.put("xp", xp);
        m.put("last_id", lastId);
        m.put("joined_at", joinedAt);
        return m;
    }
}
