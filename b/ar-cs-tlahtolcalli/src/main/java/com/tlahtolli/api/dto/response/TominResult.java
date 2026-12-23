package com.tlahtolli.api.dto.response;

import java.util.List;

/**
 * Tomīn ganados al terminar una lección o nivel rápido (pantalla del costal).
 * earned → total ganado ahora · balance → saldo después · items → desglose (Lección terminada +5, Sin errores +3…)
 */
public record TominResult(int earned, int balance, List<Item> items) {

    /**
     * Una línea del desglose. label va en español (registro y novedades); el front arma el texto en el idioma de la
     * app con kind: leccion, repaso, nivel_rapido, sin_errores, reto (value = días), nivel (value = nivel) y
     * logro (value = id del logro, name = su título en el idioma de la petición).
     */
    public record Item(String label, int amount, String kind, Integer value, String name) {
        public Item(String label, int amount) {
            this(label, amount, null, null, null);
        }
    }
}
