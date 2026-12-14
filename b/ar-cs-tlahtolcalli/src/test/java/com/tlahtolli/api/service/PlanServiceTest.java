package com.tlahtolli.api.service;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.Instant;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

class PlanServiceTest {

    @Test
    @DisplayName("plus gana sobre support y al vencer queda free (pero ya apoyó)")
    void resolve() {
        Instant now = Instant.now();
        assertThat(PlanService.resolve(now.plusSeconds(60), now.plusSeconds(60), now).id()).isEqualTo(PlanService.PLUS);
        assertThat(PlanService.resolve(now.plusSeconds(60), now.minusSeconds(60), now).id()).isEqualTo(PlanService.SUPPORT);
        PlanService.Plan expired = PlanService.resolve(now.minusSeconds(60), null, now);
        assertThat(expired.id()).isEqualTo(PlanService.FREE);
        assertThat(expired.supporter()).isTrue();
        assertThat(PlanService.Plan.NONE.supporter()).isFalse();
    }

    @Test
    @DisplayName("aporte suelto = support; membresía = plus, salvo el nivel «Support»")
    void planFor() {
        assertThat(PlanService.planFor("Donation", false, null)).isEqualTo(PlanService.SUPPORT);
        assertThat(PlanService.planFor("Subscription", true, "Plus")).isEqualTo(PlanService.PLUS);
        assertThat(PlanService.planFor("Subscription", true, null)).isEqualTo(PlanService.PLUS);
        assertThat(PlanService.planFor("Subscription", true, "Tlahtolcalli Support")).isEqualTo(PlanService.SUPPORT);
    }
}
