package com.tlahtolli.api.util;

import org.springframework.web.context.request.RequestContextHolder;
import org.springframework.web.context.request.ServletRequestAttributes;

/**
 * Idioma de la app de quien hace la petición: el front lo manda en el encabezado {@value #HEADER} (es | en | pt).
 * Sin encabezado (o fuera de una petición) es español.
 */
public final class RequestLang {

    public static final String HEADER = "X-Tlahtolcalli-Lang";

    private RequestLang() {}

    public static String current() {
        if (RequestContextHolder.getRequestAttributes() instanceof ServletRequestAttributes attrs) {
            return UiLang.of(attrs.getRequest().getHeader(HEADER));
        }
        return UiLang.ES;
    }
}
