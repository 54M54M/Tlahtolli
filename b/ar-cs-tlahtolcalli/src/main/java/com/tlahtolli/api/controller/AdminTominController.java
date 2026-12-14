package com.tlahtolli.api.controller;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.tlahtolli.api.service.AppSettings;
import com.tlahtolli.api.service.TominService;
import com.tlahtolli.api.service.TominSettings;

/**
 * Monitor · premios y precios de tomīn (ct_settings, ver TominSettings). Valen desde ya, sin reiniciar.
 * También un resumen: tomīn en circulación y chimalli guardados, y la cartera de una cuenta (buscar por usuario o
 * correo) con sus últimos movimientos, para dar o quitar tomīn con un motivo. Solo administradores.
 */
@RestController
@RequestMapping("/api/admin/tomin")
public class AdminTominController {

    public record SettingValue(String key, Integer value) {}
    public record TominRequest(List<SettingValue> settings) {}
    public record AdjustRequest(Integer amount, String note) {}

    private final AppSettings settings;
    private final TominService tomin;
    private final JdbcTemplate jdbc;

    public AdminTominController(AppSettings settings, TominService tomin, JdbcTemplate jdbc) {
        this.settings = settings;
        this.tomin = tomin;
        this.jdbc = jdbc;
    }

    @GetMapping
    public Map<String, Object> get() {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("settings", TominSettings.ALL.stream().map(s -> {
            Map<String, Object> row = new LinkedHashMap<>();
            row.put("key", s.key());
            row.put("group", s.group());
            row.put("label", s.label());
            row.put("value", tomin.value(s.key()));
            row.put("def", s.def());
            row.put("min", s.min());
            row.put("max", s.max());
            return row;
        }).toList());
        m.put("summary", summary());
        return m;
    }

    /** Guarda los valores; si alguno está fuera de rango no se guarda nada. */
    @PutMapping
    public Map<String, Object> put(@RequestBody TominRequest body) {
        if (body == null || body.settings() == null) throw new IllegalArgumentException("Sin datos");
        for (SettingValue v : body.settings()) {
            TominSettings.Setting s = TominSettings.find(v.key())
                    .orElseThrow(() -> new IllegalArgumentException("Ajuste desconocido: " + v.key()));
            if (v.value() == null || v.value() < s.min() || v.value() > s.max())
                throw new IllegalArgumentException(s.label() + ": de " + s.min() + " a " + s.max());
        }
        for (SettingValue v : body.settings()) settings.put(v.key(), v.value().toString());
        return get();
    }

    private Map<String, Object> summary() {
        Map<String, Object> m = new LinkedHashMap<>();
        try {
            m.putAll(jdbc.queryForMap("""
                    select count(1) as wallets, coalesce(sum(tomin), 0) as tomin, coalesce(sum(chimalli), 0) as chimalli
                      from ta_user_wallet
                    """));
            m.put("earned30", jdbc.queryForObject(
                    "select coalesce(sum(amount), 0) from ta_tomin_moves where amount > 0 and created_at > now() - interval '30 days'",
                    Long.class));
            m.put("spent30", jdbc.queryForObject(
                    "select coalesce(-sum(amount), 0) from ta_tomin_moves where amount < 0 and created_at > now() - interval '30 days'",
                    Long.class));
        } catch (Exception e) {
            m.put("error", "Aún no existen las tablas de tomīn (corre 1.-esquema.sql)");
        }
        return m;
    }

    /** Cuentas que coinciden (usuario o correo, desde 2 letras): [{ id, username, email, tomin, chimalli }] */
    @GetMapping("/cuentas")
    public List<Map<String, Object>> search(@RequestParam(defaultValue = "") String q) {
        String term = q.trim().replaceFirst("^@", "").toLowerCase(java.util.Locale.ROOT);
        if (term.length() < 2) return List.of();
        String like = "%" + term.replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_") + "%";
        return jdbc.queryForList("""
                select u.id, u.username, u.email, coalesce(w.tomin, 0) as tomin, coalesce(w.chimalli, 0) as chimalli
                  from ta_users u left join ta_user_wallet w on w.user_id = u.id
                 where lower(u.username) like ? or lower(u.email) like ?
                 order by (lower(u.username) = ?) desc, length(u.username), lower(u.username)
                 limit 20
                """, like, like, term);
    }

    /** Cartera y últimos 30 movimientos de una cuenta. */
    @GetMapping("/cuentas/{id}")
    public Map<String, Object> account(@PathVariable Integer id) {
        List<Map<String, Object>> user = jdbc.queryForList("select id, username, email from ta_users where id = ?", id);
        if (user.isEmpty()) throw new IllegalArgumentException("La cuenta no existe");
        TominService.Wallet w = tomin.wallet(id);
        Map<String, Object> m = new LinkedHashMap<>(user.get(0));
        m.put("tomin", w.tomin());
        m.put("chimalli", w.chimalli());
        m.put("moves", jdbc.queryForList("""
                select amount, reason, ref, note, created_at from ta_tomin_moves
                 where user_id = ? order by created_at desc, id desc limit 30
                """, id));
        m.put("earned", jdbc.queryForObject(
                "select coalesce(sum(amount), 0) from ta_tomin_moves where user_id = ? and amount > 0 and reason <> 'ajuste'", Long.class, id));
        return m;
    }

    /** Dar (amount > 0) o quitar (amount < 0) tomīn, con motivo. Devuelve la cuenta actualizada. */
    @PostMapping("/cuentas/{id}/ajuste")
    public Map<String, Object> adjust(@PathVariable Integer id, @RequestBody AdjustRequest body) {
        if (body == null || body.amount() == null) throw new IllegalArgumentException("Falta la cantidad");
        if (Math.abs(body.amount()) > 100_000) throw new IllegalArgumentException("Máximo 100000 por ajuste");
        if (jdbc.queryForList("select id from ta_users where id = ?", id).isEmpty())
            throw new IllegalArgumentException("La cuenta no existe");
        tomin.adjust(id, body.amount(), body.note());
        return account(id);
    }
}
