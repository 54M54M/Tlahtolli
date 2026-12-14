package com.tlahtolli.api.util;

/** Idioma de la interfaz de una cuenta o dispositivo: «es» (por defecto) o «en». */
public final class UiLang {

    public static final String ES = "es";
    public static final String EN = "en";

    private UiLang() {}

    /** Normaliza: cualquier cosa que no sea «en» es español. */
    public static String of(String lang) {
        return lang != null && lang.trim().toLowerCase().startsWith(EN) ? EN : ES;
    }

    public static boolean isEn(String lang) {
        return EN.equals(of(lang));
    }
}
