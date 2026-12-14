package com.tlahtolli.api.service;

import static org.assertj.core.api.Assertions.assertThat;

import java.util.List;
import java.util.Set;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

class FrameServiceTest {

    private static FrameService.Facts facts(boolean lesson, int streak, boolean saved, Set<String> stored, boolean supporter, boolean plus) {
        return new FrameService.Facts(lesson, streak, saved, stored, 0, false, supporter, plus);
    }

    @Test
    @DisplayName("cada marco con su condición")
    void owns() {
        FrameService.Facts nuevo = facts(false, 0, false, Set.of(), false, false);
        assertThat(FrameService.ORDER.stream().filter(id -> FrameService.owns(id, nuevo)).toList()).isEqualTo(List.of("none"));

        FrameService.Facts f = facts(true, 12, true, Set.of("cacao"), true, false);
        assertThat(FrameService.owns("jade", f)).isTrue();
        assertThat(FrameService.owns("greca", f)).isTrue();
        assertThat(FrameService.owns("fuego", f)).isFalse();
        assertThat(FrameService.owns("chimalli", f)).isTrue();
        assertThat(FrameService.owns("cacao", f)).isTrue();
        assertThat(FrameService.owns("cempasuchil", f)).isFalse();
        assertThat(FrameService.owns("corazon", f)).isTrue();
        assertThat(FrameService.owns("tonatiuh", f)).isFalse();
    }

    @Test
    @DisplayName("Tonatiuh deja de verse al vencer Plus; los demás se quedan")
    void effective() {
        assertThat(FrameService.effective("tonatiuh", true)).isEqualTo("tonatiuh");
        assertThat(FrameService.effective("tonatiuh", false)).isNull();
        assertThat(FrameService.effective("corazon", false)).isEqualTo("corazon");
        assertThat(FrameService.effective("none", true)).isNull();
        assertThat(FrameService.effective("raro", true)).isNull();
        assertThat(FrameService.effective(null, true)).isNull();
    }

    @Test
    @DisplayName("repaso de errores: limpia, sin repetidos y con tope")
    void cleanWords() {
        assertThat(MistakeService.clean(java.util.Arrays.asList(" xa ", "xa", "", null, "nuu"))).containsExactly("xa", "nuu");
        assertThat(MistakeService.clean(java.util.stream.IntStream.range(0, 100).mapToObj(i -> "w" + i).toList())).hasSize(MistakeService.MAX_WORDS);
    }
}
