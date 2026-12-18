package com.tlahtolli.api.service;

import java.util.List;
import java.util.Optional;

/**
 * Premios y precios de tomīn (ct_settings). Un solo lugar para la clave, su etiqueta en el monitor, el valor por
 * defecto y el rango permitido; lo usan TominService, TianquizService y el monitor (AdminTominController).
 */
public final class TominSettings {

    public record Setting(String key, String group, String label, int def, int min, int max) {}

    public static final String PREMIOS = "Premios por jugar";
    public static final String RETOS = "Retos de racha";
    public static final String PRECIOS = "Precios del Tianquiz";
    public static final String REPASO = "Repaso rápido";
    public static final String NIVELES = "Niveles y logros";
    public static final String PLANES = "Apoyo (Ko-fi) y marcos";

    public static final List<Setting> ALL = List.of(
            new Setting("tomin.leccion", PREMIOS, "Lección terminada", 5, 0, 1000),
            new Setting("tomin.repaso_leccion", PREMIOS, "Lección repasada", 2, 0, 1000),
            new Setting("tomin.sin_errores", PREMIOS, "Sin errores (extra)", 3, 0, 1000),
            new Setting("tomin.nivel_rapido", PREMIOS, "Nivel rápido", 5, 0, 1000),
            new Setting("tomin.nivel", NIVELES, "Subir de nivel (cada nivel)", 10, 0, 1000),
            new Setting("tomin.logro_porcentaje", NIVELES, "Logro desbloqueado (% de su EXP)", 10, 0, 100),
            new Setting("tomin.reto.3", RETOS, "Reto de 3 días", 10, 0, 10_000),
            new Setting("tomin.reto.7", RETOS, "Reto de 7 días", 20, 0, 10_000),
            new Setting("tomin.reto.14", RETOS, "Reto de 14 días", 30, 0, 10_000),
            new Setting("tomin.reto.30", RETOS, "Reto de 30 días", 50, 0, 10_000),
            new Setting("tomin.reto.50", RETOS, "Reto de 50 días", 80, 0, 10_000),
            new Setting("tomin.reto.100", RETOS, "Reto de 100 días", 100, 0, 10_000),
            new Setting("tomin.reto.200", RETOS, "Reto de 200 días", 150, 0, 10_000),
            new Setting("tomin.reto.365", RETOS, "Reto de 365 días", 200, 0, 10_000),
            new Setting("tomin.reto.500", RETOS, "Reto de 500 días", 250, 0, 10_000),
            new Setting("tomin.reto.1000", RETOS, "Reto de 1000 días (y cada 1000 después)", 300, 0, 10_000),
            new Setting("tianquiz.chimalli", PRECIOS, "Chimalli", 30, 1, 10_000),
            new Setting("tianquiz.energia1", PRECIOS, "+1 de energía", 10, 1, 10_000),
            new Setting("tianquiz.energia3", PRECIOS, "+3 de energía", 25, 1, 10_000),
            new Setting("tianquiz.repaso_diario", REPASO, "Repasos rápidos al día", 3, 0, 20),
            new Setting("tianquiz.repaso_energia", REPASO, "Energía por repaso rápido", 2, 1, 15),
            new Setting("tomin.repaso_errores", REPASO, "Repaso de errores (una vez al día)", 3, 0, 1000),
            new Setting("tomin.memorama", REPASO, "Memorama terminado", 2, 0, 1000),
            new Setting("tomin.memorama_por_dia", REPASO, "Memoramas al día que dan tomīn", 3, 0, 20),
            new Setting("plan.support_dias", PLANES, "Support: días de beneficios por aporte", 30, 1, 365),
            new Setting("plan.support_energia_min", PLANES, "Support: minutos por punto de energía", 10, 1, 20),
            new Setting("plan.plus_dias", PLANES, "Plus: días por pago de membresía", 35, 1, 400),
            new Setting("plan.plus_tomin", PLANES, "Plus: tomīn diarios", 10, 0, 1000),
            new Setting("evento.cempasuchil_lecciones", PLANES, "Marco Cempasúchil: lecciones en octubre y noviembre", 20, 1, 500),
            new Setting("evento.navidad_lecciones", PLANES, "Marco Navidad: lecciones en diciembre", 20, 1, 500));

    private TominSettings() {}

    public static Optional<Setting> find(String key) {
        return ALL.stream().filter(s -> s.key().equals(key)).findFirst();
    }

    /** Valor por defecto de la clave (0 si no existe). */
    public static int def(String key) {
        return find(key).map(Setting::def).orElse(0);
    }
}
