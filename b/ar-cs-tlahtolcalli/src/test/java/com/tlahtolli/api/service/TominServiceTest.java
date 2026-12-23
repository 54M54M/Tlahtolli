package com.tlahtolli.api.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.anyInt;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

import java.time.LocalDate;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

import com.tlahtolli.api.dto.response.TominResult;
import com.tlahtolli.api.support.FakeJdbc;

/** Tomīn: premios al terminar, retos de racha y gastos. */
class TominServiceTest {

    private FakeJdbc jdbc;
    private TominService service;

    @BeforeEach
    void setUp() {
        jdbc = new FakeJdbc();
        AppSettings settings = mock(AppSettings.class);
        when(settings.getInt(anyString(), anyInt())).thenAnswer(inv -> inv.getArgument(1));
        service = new TominService(jdbc, settings);
        Map<String, Object> row = new LinkedHashMap<>();
        // las 5 columnas de la cartera, en orden (se leen por posición)
        row.put("tomin", 50);
        row.put("chimalli", 1);
        row.put("chimalli_week", null);
        row.put("repaso_day", null);
        row.put("repaso_count", 0);
        jdbc.on("select tomin, chimalli", List.of(row));
    }

    @Test
    @DisplayName("lección nueva sin errores: +5 y +3, con el saldo después")
    void lessonPerfect() {
        TominResult r = service.rewardCompletion(1, false, false, true, 4, LocalDate.of(2026, 12, 1), true);
        assertThat(r.items()).extracting(TominResult.Item::label).containsExactly("Lección terminada", "Sin errores");
        assertThat(r.earned()).isEqualTo(8);
        assertThat(r.balance()).isEqualTo(50);
        assertThat(jdbc.calls("insert into ta_tomin_moves")).hasSize(2);
    }

    @Test
    @DisplayName("repaso de una lección: +2; nivel rápido: +5")
    void repeatAndQuick() {
        assertThat(service.rewardCompletion(1, false, true, false, 0, null, false).earned()).isEqualTo(2);
        assertThat(service.rewardCompletion(1, true, false, false, 0, null, false).earned()).isEqualTo(5);
    }

    @Test
    @DisplayName("reto de racha: se paga al llegar a la meta, con ref por racha")
    void streakGoal() {
        TominResult r = service.rewardCompletion(1, false, false, false, 7, LocalDate.of(2026, 12, 1), true);
        assertThat(r.items()).extracting(TominResult.Item::label).contains("Reto de racha: 7 días");
        assertThat(r.earned()).isEqualTo(5 + 20);
        assertThat(jdbc.calls("insert into ta_tomin_moves").get(1).args()).contains("reto-7-2026-12-01");
    }

    @Test
    @DisplayName("lección de bienvenida: solo el reto de racha si alargó la racha, sin tomīn de lección")
    void welcomeStreakGoal() {
        TominResult r = service.rewardStreakGoal(1, 7, LocalDate.of(2026, 12, 1), true);
        assertThat(r.items()).extracting(TominResult.Item::kind).containsExactly("reto");
        assertThat(r.earned()).isEqualTo(20);
        assertThat(service.rewardStreakGoal(1, 1, LocalDate.of(2026, 12, 7), true).earned()).isZero();
        assertThat(service.rewardStreakGoal(1, 7, LocalDate.of(2026, 12, 1), false).earned()).isZero();
    }

    @Test
    @DisplayName("el reto ya pagado (ref repetida) no se vuelve a pagar")
    void goalOnce() {
        jdbc.on("insert into ta_tomin_moves", args -> "reto".equals(args[2]) ? 0 : 1);
        TominResult r = service.rewardCompletion(1, false, false, false, 7, LocalDate.of(2026, 12, 1), true);
        assertThat(r.earned()).isEqualTo(5);
        assertThat(jdbc.calls("update ta_user_wallet set tomin = tomin +")).hasSize(1);
    }

    @Test
    @DisplayName("sin agregar un día a la racha no se revisan los retos")
    void goalOnlyWhenExtended() {
        assertThat(service.rewardCompletion(1, false, false, false, 7, LocalDate.of(2026, 12, 1), false).earned()).isEqualTo(5);
    }

    @Test
    @DisplayName("premios de los retos: metas conocidas, cada 1000 después de 1000, 0 en los demás días")
    void goalRewards() {
        assertThat(service.goalReward(3)).isEqualTo(10);
        assertThat(service.goalReward(365)).isEqualTo(200);
        assertThat(service.goalReward(2000)).isEqualTo(300);
        assertThat(service.goalReward(8)).isZero();
        assertThat(service.goalReward(1500)).isZero();
    }

    @Test
    @DisplayName("gastar: si no alcanzan, error y no registra movimiento")
    void spendNotEnough() {
        jdbc.on("update ta_user_wallet set tomin = tomin -", 0);
        assertThatThrownBy(() -> service.spend(1, 30, "chimalli")).hasMessageContaining("No te alcanzan");
        assertThat(jdbc.calls("insert into ta_tomin_moves")).isEmpty();
    }

    @Test
    @DisplayName("gastar: resta y registra el movimiento en negativo")
    void spend() {
        service.spend(1, 30, "chimalli");
        assertThat(jdbc.calls("insert into ta_tomin_moves").get(0).args()).containsExactly(1, -30, "chimalli");
    }

    @Test
    @DisplayName("subir de nivel: +10 por cada nivel ganado, una vez por nivel")
    void levels() {
        List<TominResult.Item> items = service.rewardProgress(1, 4, 6, List.of());
        assertThat(items).extracting(TominResult.Item::label).containsExactly("Subiste al nivel 5", "Subiste al nivel 6");
        assertThat(items).extracting(TominResult.Item::kind, TominResult.Item::value)
                .containsExactly(org.assertj.core.groups.Tuple.tuple("nivel", 5), org.assertj.core.groups.Tuple.tuple("nivel", 6));
        assertThat(jdbc.calls("insert into ta_tomin_moves").get(1).args()).contains("nivel-6");
        assertThat(service.rewardProgress(1, 6, 6, List.of())).isEmpty();
    }

    @Test
    @DisplayName("logro: 10 % de su EXP, una vez por logro e idioma")
    void achievements() {
        List<TominResult.Item> items = service.rewardProgress(1, 3, 3, List.of(
                new TominService.Unlocked(4, "Vocabulario Básico", 150, "nhn"),
                new TominService.Unlocked(9, "Sin premio", 0, null)));
        assertThat(items).containsExactly(new TominResult.Item("Logro: Vocabulario Básico", 15, "logro", 4, "Vocabulario Básico"));
        assertThat(jdbc.calls("insert into ta_tomin_moves").get(0).args()).contains("logro-4-nhn");
    }
}
