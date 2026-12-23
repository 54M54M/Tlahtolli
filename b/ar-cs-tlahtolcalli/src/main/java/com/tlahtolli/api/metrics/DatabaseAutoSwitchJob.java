package com.tlahtolli.api.metrics;

import java.util.Map;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

/**
 * Cambio automático de la base de prod: cada hora revisa el consumo de las dos bases con la API de Neon (no las
 * despierta). Si la base en uso llega a DB_SWITCH_THRESHOLD (95%) y la otra va abajo del 5%:
 *   1. pone en pausa las escrituras de la app (MaintenanceWriteFilter: 503; la app guarda en el teléfono),
 *   2. copia la base en uso a la otra (DatabaseBackupJob),
 *   3. cambia las variables en Render y despliega; si el deploy no queda en línea, regresa las variables.
 * Si la copia o el cambio fallan, quita la pausa y se queda con la base actual. Solo con todas las variables
 * de DatabaseSwitchService (es decir, en prod).
 */
@Component
public class DatabaseAutoSwitchJob {

    private static final Logger log = LoggerFactory.getLogger(DatabaseAutoSwitchJob.class);

    private final DatabaseSwitchService sw;
    private final DatabaseBackupJob backupJob;
    private final NeonUsageService neon;

    public DatabaseAutoSwitchJob(DatabaseSwitchService sw, DatabaseBackupJob backupJob, NeonUsageService neon) {
        this.sw = sw;
        this.backupJob = backupJob;
        this.neon = neon;
    }

    @Scheduled(cron = "0 7 * * * *", zone = "America/Mexico_City")
    public void hourly() {
        if (!sw.configured() || sw.isSwitching()) return;
        DatabaseSwitchService.Target active = sw.active();
        if (active == null) return;
        DatabaseSwitchService.Target other = "primary".equals(active.key()) ? sw.backup() : sw.primary();
        Double activePct = percent(active), otherPct = percent(other);
        if (activePct == null || otherPct == null) return;
        if (!shouldSwitch(activePct, otherPct, sw.threshold(), DatabaseSwitchService.OTHER_MAX_PERCENT)) return;

        String reason = "Automático: " + active.label() + " llegó al " + Math.round(activePct) + "%";
        log.warn("[base] {}; se cambia a {} ({}%)", reason, other.label(), Math.round(otherPct));
        sw.beginWriteBlock(reason);
        try {
            Thread.sleep(3_000);   // que terminen las escrituras que ya estaban en curso
            backupJob.run();
            sw.switchAndWatch(other.key());   // la pausa la quita el vigilante del deploy
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
            sw.endWriteBlock();
        } catch (Exception e) {
            log.error("[base] el cambio automático no se hizo: {}", e.getMessage());
            sw.endWriteBlock();
        }
    }

    static boolean shouldSwitch(double activePct, double otherPct, double threshold, double otherMax) {
        return activePct >= threshold && otherPct < otherMax;
    }

    private Double percent(DatabaseSwitchService.Target t) {
        if (t.neonProject().isEmpty()) return null;
        Map<String, Object> u = neon.usageOf(t.neonProject(), true);
        return u.get("percent") instanceof Number n ? n.doubleValue() : null;
    }
}
