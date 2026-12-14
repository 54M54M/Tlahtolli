package com.tlahtolli.api.service;

import java.time.Instant;
import java.util.LinkedHashMap;
import java.util.Map;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;

/**
 * «Descargar mis datos»: todo lo que la app guarda de la cuenta, en un JSON (derecho de acceso).
 * Nunca incluye la contraseña (ni su hash), tokens, ni las llaves de los avisos del navegador.
 * De otras personas solo sale su usuario (a quién sigues, quién te sigue, a quién bloqueaste).
 */
@Service
public class DataExportService {

    private static final Logger LOGGER = LoggerFactory.getLogger(DataExportService.class);
    private static final ObjectMapper JSON = new ObjectMapper();

    private final JdbcTemplate jdbc;
    private final RateLimits limits;

    public DataExportService(JdbcTemplate jdbc, RateLimits limits) {
        this.jdbc = jdbc;
        this.limits = limits;
    }

    public Map<String, Object> export(Integer userId) {
        limits.check("export", userId);
        Map<String, Object> out = new LinkedHashMap<>();
        out.put("generado", Instant.now().toString());
        out.put("app", "Tlahtolcalli");
        out.put("cuenta", one("""
                select u.id, u.username as usuario, u.full_name as nombre, u.email as correo, u.pending_email as correo_pendiente,
                       u.email_verified as correo_verificado, u.email_verified_at as correo_verificado_el,
                       u.join_date as fecha_registro, u.username_changed_at as usuario_cambiado_el,
                       l.lang_name as idioma_actual, u.role as rol, u.profile_public as perfil_publico,
                       (u.google_sub is not null) as google_vinculado, (u.password_hash is not null) as tiene_contrasena,
                       u.user_level as nivel, u.total_xp as xp_total, u.streak as racha, u.last_study_date as ultimo_dia_estudio,
                       u.notify_reminder as aviso_recordatorio, u.notify_follows as aviso_seguidores, u.remind_hour as hora_recordatorio
                  from ta_users u left join ct_languages l on l.id = u.current_lang
                 where u.id = ?
                """, userId));
        out.put("estadisticas", rows("ta_user_stats", userId, "id"));
        out.put("progreso", rows("ta_user_progress", userId, "id"));
        out.put("historial_lecciones", rows("ta_lesson_history", userId, "id"));
        out.put("logros", rows("ta_user_achievements", userId, "id"));
        out.put("dias_estudiados", rows("ta_study_days", userId));
        out.put("energia", rows("ta_user_energy", userId, "id"));
        out.put("tomin", rows("ta_user_wallet", userId));
        out.put("movimientos_tomin", rows("ta_tomin_moves", userId, "id"));
        out.put("dias_cuidados_chimalli", rows("ta_streak_freezes", userId));
        out.put("cursos_en_pruebas", rows("ta_user_course_access", userId));
        out.put("recordatorios", list("""
                select coalesce(jsonb_agg(jsonb_build_object('zona_horaria', time_zone, 'ultimo_aviso', last_sent_at,
                       'activado_el', created_at) order by created_at), '[]')::text
                  from ta_push_subs where user_id = ?
                """, userId));
        out.put("sigues", list("""
                select coalesce(jsonb_agg(jsonb_build_object('usuario', u.username, 'estado', f.status, 'desde', f.created_at)
                       order by f.created_at), '[]')::text
                  from ta_follows f join ta_users u on u.id = f.followed_id where f.follower_id = ?
                """, userId));
        out.put("te_siguen", list("""
                select coalesce(jsonb_agg(jsonb_build_object('usuario', u.username, 'estado', f.status, 'desde', f.created_at)
                       order by f.created_at), '[]')::text
                  from ta_follows f join ta_users u on u.id = f.follower_id where f.followed_id = ?
                """, userId));
        out.put("bloqueados", list("""
                select coalesce(jsonb_agg(jsonb_build_object('usuario', u.username, 'desde', b.created_at)
                       order by b.created_at), '[]')::text
                  from ta_blocks b join ta_users u on u.id = b.blocked_id where b.blocker_id = ?
                """, userId));
        out.put("rachas_con_amigos", list("""
                select coalesce(jsonb_agg(jsonb_build_object('con', o.username, 'estado', s.status,
                       'invitaste', s.inviter_id = ?, 'aceptada_el', s.accepted_on, 'desde', s.created_at) order by s.created_at), '[]')::text
                  from ta_friend_streaks s join ta_users o on o.id = case when s.user_a = ? then s.user_b else s.user_a end
                 where s.user_a = ? or s.user_b = ?
                """, userId, userId, userId, userId));
        out.put("novedades", list("""
                select coalesce(jsonb_agg(jsonb_build_object('tipo', kind, 'valor', value, 'texto', label, 'fecha', created_at)
                       order by created_at), '[]')::text
                  from ta_friend_events where user_id = ?
                """, userId));
        out.put("choques_de_mano_dados", list("""
                select coalesce(jsonb_agg(jsonb_build_object('a', u.username, 'fecha', h.created_at) order by h.created_at), '[]')::text
                  from ta_high_fives h join ta_friend_events e on e.id = h.event_id join ta_users u on u.id = e.user_id
                 where h.from_id = ?
                """, userId));
        out.put("reportes_enviados", list("""
                select coalesce(jsonb_agg(jsonb_build_object('tipo', kind, 'asunto', subject, 'motivos', reasons,
                       'comentario', comment, 'estado', status, 'fecha', created_at) order by created_at), '[]')::text
                  from ta_reports where reporter_id = ?
                """, userId));
        out.put("creditos", list("""
                select coalesce(jsonb_agg(to_jsonb(c) - 'user_id' - 'id'), '[]')::text from ct_credits c where c.user_id = ?
                """, userId));
        LOGGER.info("[cuenta] exportación de datos del usuario {}", userId);
        return out;
    }

    /** Todas las filas de la tabla del usuario, sin user_id ni las columnas internas indicadas. */
    private JsonNode rows(String table, Integer userId, String... drop) {
        StringBuilder minus = new StringBuilder(" - 'user_id'");
        for (String d : drop) minus.append(" - '").append(d).append("'");
        return list("select coalesce(jsonb_agg(to_jsonb(t)" + minus + "), '[]')::text from " + table + " t where t.user_id = ?", userId);
    }

    private JsonNode one(String sql, Integer userId) {
        return list("select coalesce((select to_jsonb(x) from (" + sql + ") x), '{}')::text", userId);
    }

    /** Ejecuta una consulta que devuelve un JSON como texto; si la tabla no existe, devuelve vacío. */
    private JsonNode list(String sql, Integer userId) {
        return list(sql, new Object[] { userId });
    }

    private JsonNode list(String sql, Object... args) {
        try {
            String raw = jdbc.queryForObject(sql, String.class, args);
            return JSON.readTree(raw == null ? "[]" : raw);
        } catch (Exception e) {
            LOGGER.warn("[cuenta] exportación: se omitió una sección ({})", e.getMessage());
            return JSON.createArrayNode();
        }
    }
}
