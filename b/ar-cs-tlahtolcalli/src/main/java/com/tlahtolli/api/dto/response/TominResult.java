package com.tlahtolli.api.dto.response;

import java.util.List;

/**
 * Tomīn ganados al terminar una lección o nivel rápido (pantalla del costal).
 * earned → total ganado ahora · balance → saldo después · items → desglose (Lección terminada +5, Sin errores +3…)
 */
public record TominResult(int earned, int balance, List<Item> items) {

    public record Item(String label, int amount) {}
}
