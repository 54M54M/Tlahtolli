package com.tlahtolli.api.service;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

import com.tlahtolli.api.entity.Achievement;
import com.tlahtolli.api.entity.WritingSystem;

/** Logros y glosario en el idioma de la app. */
class CatalogTextsTest {

    private final CatalogTexts texts = new CatalogTexts(null);   // en español no consulta la base

    @Test
    @DisplayName("en español se queda el original, sin consultar la base")
    void spanishIsOriginal() {
        Achievement a = new Achievement();
        a.setId(1);
        a.setTitle("Primer Día");
        assertThat(texts.localize(a, "es")).isSameAs(a);
        WritingSystem w = new WritingSystem();
        w.setId(3);
        assertThat(texts.localize(w, null)).isSameAs(w);
        assertThat(texts.achievementLabel(1, "🎉 Primer Día", "es")).isEqualTo("🎉 Primer Día");
    }

    @Test
    @DisplayName("cambia la explicación de cada letra y deja las demás igual")
    void hints() {
        String out = texts.withHints("[{\"letter\":\"x\",\"hint\":\"Como sh\"},{\"letter\":\"a\"}]", "{\"x\":\"Like sh\"}");
        assertThat(out).contains("\"hint\":\"Like sh\"").contains("{\"letter\":\"a\"}");
        assertThat(texts.withHints("[]", null)).isEqualTo("[]");
        assertThat(texts.withHints("no es json", "{\"x\":\"y\"}")).isEqualTo("no es json");
    }
}
