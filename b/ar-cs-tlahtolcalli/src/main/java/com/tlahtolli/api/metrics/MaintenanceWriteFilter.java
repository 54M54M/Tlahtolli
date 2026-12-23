package com.tlahtolli.api.metrics;

import java.io.IOException;

import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

/**
 * Durante el cambio automático de base (DatabaseSwitchService.isSwitching) la app solo lee: cualquier escritura de
 * /api/** responde 503 { maintenance, switching } y el front la guarda en el teléfono (lecciones) o avisa.
 * El monitor (/api/admin/**) y las lecturas siguen normal. Corre después de la cadena de seguridad (CORS incluido).
 */
@Component
public class MaintenanceWriteFilter extends OncePerRequestFilter {

    private final DatabaseSwitchService sw;

    public MaintenanceWriteFilter(DatabaseSwitchService sw) {
        this.sw = sw;
    }

    @Override
    protected void doFilterInternal(HttpServletRequest req, HttpServletResponse res, FilterChain chain)
            throws ServletException, IOException {
        if (sw.isSwitching() && blocks(req.getMethod(), req.getRequestURI())) {
            res.setStatus(503);
            res.setContentType("application/json");
            res.getWriter().write("{\"error\":\"maintenance\",\"maintenance\":true,\"switching\":true}");
            return;
        }
        chain.doFilter(req, res);
    }

    static boolean blocks(String method, String path) {
        if (path == null || !path.startsWith("/api/") || path.startsWith("/api/admin")) return false;
        return !("GET".equals(method) || "HEAD".equals(method) || "OPTIONS".equals(method));
    }
}
