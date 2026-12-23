package com.tlahtolli.api.metrics;

import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import java.time.Duration;
import java.time.Instant;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

import javax.sql.DataSource;

import org.postgresql.PGConnection;
import org.postgresql.copy.CopyManager;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

/**
 * Respaldo nocturno: copia todas las tablas de la base en uso a la otra (Principal → Respaldo o al revés), para que
 * el cambio de base (DatabaseSwitchService / DatabaseAutoSwitchJob) encuentre los datos al día.
 *
 * - Corre a las 3:00 (America/Mexico_City; BACKUP_CRON para cambiarlo). El cambio automático también lo corre
 *   justo antes de cambiar, con las escrituras en pausa.
 * - Lee la base en uso en una sola transacción de solo lectura (REPEATABLE READ): una foto consistente.
 * - En la otra vacía las tablas y las llena con COPY, en orden de llaves foráneas, y ajusta las secuencias.
 *   Todo va en una transacción: si algo falla, la otra base se queda como estaba.
 * - Solo copia las tablas y columnas que existen en las dos bases; si al respaldo le falta alguna lo avisa en el log.
 * Despierta las dos bases unos minutos al día.
 */
@Component
public class DatabaseBackupJob {

    private static final Logger log = LoggerFactory.getLogger(DatabaseBackupJob.class);

    private final DatabaseSwitchService sw;
    private final DataSource dataSource;

    public DatabaseBackupJob(DatabaseSwitchService sw, DataSource dataSource) {
        this.sw = sw;
        this.dataSource = dataSource;
    }

    @Scheduled(cron = "${BACKUP_CRON:0 0 3 * * *}", zone = "America/Mexico_City")
    public void nightly() {
        if (!sw.configured()) return;
        if (sw.isSwitching()) return;   // el cambio automático ya copió
        if (sw.active() == null) {
            log.warn("[respaldo] no se copia: DB_URL no es ninguna de las dos bases");
            return;
        }
        try {
            run();
        } catch (Exception e) {
            log.error("[respaldo] falló la copia: {}", e.getMessage());
        }
    }

    /** Copia la base en uso (la de la app) → la otra. Devuelve { tables, rows, seconds }. */
    public synchronized Map<String, Object> run() throws Exception {
        Instant start = Instant.now();
        DatabaseSwitchService.Target active = sw.active();
        if (active == null) throw new IllegalStateException("DB_URL no es ninguna de las dos bases");
        DatabaseSwitchService.Target backup = "primary".equals(active.key()) ? sw.backup() : sw.primary();
        long rows = 0;
        List<String> order;
        try (Connection src = dataSource.getConnection();
             Connection dst = DriverManager.getConnection(backup.url(), backup.username(), backup.password())) {
            src.setAutoCommit(false);
            src.setTransactionIsolation(Connection.TRANSACTION_REPEATABLE_READ);
            src.setReadOnly(true);
            dst.setAutoCommit(false);
            try {
                Map<String, List<String>> srcCols = columns(src);
                Map<String, List<String>> dstCols = columns(dst);
                Set<String> missing = new LinkedHashSet<>(srcCols.keySet());
                missing.removeAll(dstCols.keySet());
                if (!missing.isEmpty()) log.warn("[respaldo] tablas que no existen en Respaldo (no se copian): {}", missing);

                order = fkOrder(dst, dstCols.keySet());
                order.retainAll(srcCols.keySet());
                if (!order.isEmpty()) {
                    try (Statement st = dst.createStatement()) {
                        st.execute("truncate table " + String.join(", ", order.stream().map(DatabaseBackupJob::q).toList())
                                + " cascade");
                    }
                }
                CopyManager out = src.unwrap(PGConnection.class).getCopyAPI();
                CopyManager in = dst.unwrap(PGConnection.class).getCopyAPI();
                for (String t : order) {
                    List<String> cols = new ArrayList<>(srcCols.get(t));
                    cols.retainAll(dstCols.get(t));
                    if (cols.size() < dstCols.get(t).size() || cols.size() < srcCols.get(t).size())
                        log.warn("[respaldo] {}: las columnas no son iguales en las dos bases; se copian {}", t, cols);
                    String list = String.join(", ", cols.stream().map(DatabaseBackupJob::q).toList());
                    ByteArrayOutputStream buf = new ByteArrayOutputStream();
                    out.copyOut("copy " + q(t) + " (" + list + ") to stdout with (format csv)", buf);
                    rows += in.copyIn("copy " + q(t) + " (" + list + ") from stdin with (format csv)",
                            new ByteArrayInputStream(buf.toByteArray()));
                }
                resetSequences(dst, order);
                dst.commit();
                src.commit();
            } catch (Exception e) {
                dst.rollback();
                src.rollback();
                throw e;
            }
        }
        long seconds = Duration.between(start, Instant.now()).toSeconds();
        log.info("[respaldo] {} → {}: {} tablas, {} filas en {} s", active.label(), backup.label(), order.size(), rows, seconds);
        sw.recordBackup(active.key(), backup.key(), order.size(), rows);
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("tables", order.size());
        m.put("rows", rows);
        m.put("seconds", seconds);
        return m;
    }

    /** Tablas del esquema public con sus columnas copiables (sin columnas generadas), en orden. */
    private static Map<String, List<String>> columns(Connection c) throws Exception {
        Map<String, List<String>> m = new LinkedHashMap<>();
        String sql = """
                select c.relname, a.attname
                  from pg_class c
                  join pg_namespace n on n.oid = c.relnamespace and n.nspname = 'public'
                  join pg_attribute a on a.attrelid = c.oid and a.attnum > 0 and not a.attisdropped and a.attgenerated = ''
                 where c.relkind in ('r', 'p')
                 order by c.relname, a.attnum
                """;
        try (Statement st = c.createStatement(); ResultSet rs = st.executeQuery(sql)) {
            while (rs.next()) m.computeIfAbsent(rs.getString(1), k -> new ArrayList<>()).add(rs.getString(2));
        }
        return m;
    }

    /** Orden para llenar: primero las tablas a las que otras apuntan (las autorreferencias no cuentan). */
    private static List<String> fkOrder(Connection c, Set<String> tables) throws Exception {
        Map<String, Set<String>> deps = new HashMap<>();
        for (String t : tables) deps.put(t, new HashSet<>());
        String sql = """
                select ch.relname, pa.relname
                  from pg_constraint k
                  join pg_class ch on ch.oid = k.conrelid
                  join pg_class pa on pa.oid = k.confrelid
                  join pg_namespace n on n.oid = ch.relnamespace and n.nspname = 'public'
                 where k.contype = 'f'
                """;
        try (Statement st = c.createStatement(); ResultSet rs = st.executeQuery(sql)) {
            while (rs.next()) {
                String child = rs.getString(1), parent = rs.getString(2);
                if (!child.equals(parent) && deps.containsKey(child) && deps.containsKey(parent)) deps.get(child).add(parent);
            }
        }
        List<String> order = new ArrayList<>();
        Set<String> done = new HashSet<>();
        while (order.size() < tables.size()) {
            boolean progress = false;
            for (String t : tables) {
                if (done.contains(t) || !done.containsAll(deps.get(t))) continue;
                order.add(t);
                done.add(t);
                progress = true;
            }
            if (!progress) {   // ciclo de llaves: se agregan como estén y lo dice el log
                for (String t : tables) if (done.add(t)) order.add(t);
                log.warn("[respaldo] hay llaves foráneas en ciclo; se copia en el orden que quedó");
            }
        }
        return order;
    }

    /** Cada secuencia (serial o identity) queda en el máximo de su columna, para que los ids nuevos no choquen. */
    private static void resetSequences(Connection c, List<String> tables) throws Exception {
        String sql = """
                select c.relname, a.attname, pg_get_serial_sequence(quote_ident(c.relname), a.attname)
                  from pg_class c
                  join pg_namespace n on n.oid = c.relnamespace and n.nspname = 'public'
                  join pg_attribute a on a.attrelid = c.oid and a.attnum > 0 and not a.attisdropped
                 where c.relkind in ('r', 'p') and pg_get_serial_sequence(quote_ident(c.relname), a.attname) is not null
                """;
        List<String[]> seqs = new ArrayList<>();
        try (Statement st = c.createStatement(); ResultSet rs = st.executeQuery(sql)) {
            while (rs.next()) if (tables.contains(rs.getString(1))) seqs.add(new String[] { rs.getString(1), rs.getString(2), rs.getString(3) });
        }
        for (String[] s : seqs) {
            try (PreparedStatement ps = c.prepareStatement("select setval(?, coalesce((select max(" + q(s[1]) + ") from "
                    + q(s[0]) + "), 1), (select max(" + q(s[1]) + ") from " + q(s[0]) + ") is not null)")) {
                ps.setString(1, s[2]);
                ps.execute();
            }
        }
    }

    private static String q(String ident) {
        return "\"" + ident.replace("\"", "\"\"") + "\"";
    }
}
