package com.tlahtolli.api.util;

/** Idioma de la interfaz de una cuenta o dispositivo: «es» (por defecto), «en» o «pt» (portugués de Brasil). */
public final class UiLang {

    public static final String ES = "es";
    public static final String EN = "en";
    public static final String PT = "pt";

    private UiLang() {}

    /** Normaliza: «en…» es inglés, «pt…» es portugués y cualquier otra cosa es español. */
    public static String of(String lang) {
        if (lang == null) return ES;
        String l = lang.trim().toLowerCase();
        if (l.startsWith(EN)) return EN;
        if (l.startsWith(PT)) return PT;
        return ES;
    }

    public static boolean isEn(String lang) {
        return EN.equals(of(lang));
    }

    public static boolean isPt(String lang) {
        return PT.equals(of(lang));
    }
}
