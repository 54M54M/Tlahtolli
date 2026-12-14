package com.tlahtolli.api.service;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.function.Function;
import java.util.stream.Collectors;

import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import com.tlahtolli.api.entity.Language;
import com.tlahtolli.api.entity.User;
import com.tlahtolli.api.push.FollowNotifier;
import com.tlahtolli.api.repository.UserRepository;
import com.tlahtolli.api.util.AppTime;

/**
 * Perfiles de otros usuarios y seguidores (ta_follows).
 * · Perfil público: cualquiera con sesión ve su progreso y lo sigue sin pedir permiso.
 * · Perfil privado: solo él y sus seguidores aceptados ven su progreso; seguirlo deja una solicitud (pending).
 * · Nunca se muestran nombre completo ni correo. Los cursos en pruebas solo salen a quien puede verlos.
 */
@Service
public class ProfileService {

    static final int PAGE = 30;
    static final int SUGGESTIONS_PAGE = 10;
    /** Para «estudia tu mismo idioma»: activo en los últimos N días. */
    static final int ACTIVE_DAYS = 30;

    private final JdbcTemplate jdbc;
    private final UserRepository users;
    private final CourseAccess courses;
    private final RateLimits limits;
    private final FollowNotifier notifier;

    public ProfileService(JdbcTemplate jdbc, UserRepository users, CourseAccess courses, RateLimits limits,
            FollowNotifier notifier) {
        this.jdbc = jdbc;
        this.users = users;
        this.courses = courses;
        this.limits = limits;
        this.notifier = notifier;
    }

    // ── Perfil ───────────────────────────────────────────────────────────────

    public Map<String, Object> profile(Integer viewerId, String username) {
        User u = find(username);
        if (!u.getId().equals(viewerId)) {
            if (blocks(u.getId(), viewerId)) throw notFound();            // me bloqueó: para mí no existe
            if (blocks(viewerId, u.getId())) {                            // lo bloqueé: solo puedo desbloquear
                Map<String, Object> m = new LinkedHashMap<>();
                m.put("username", u.getUsername());
                m.put("isMe", false);
                m.put("blockedByMe", true);
                return m;
            }
        }
        return build(viewerId, u);
    }

    public Map<String, Object> me(Integer viewerId) {
        User u = users.findById(viewerId).orElseThrow(() -> notFound());
        Map<String, Object> m = build(viewerId, u);
        m.put("pendingRequests", count("select count(1) from ta_follows where followed_id = ? and status = 'pending'", u.getId()));
        return m;
    }

    private Map<String, Object> build(Integer viewerId, User u) {
        boolean isMe = u.getId().equals(viewerId);
        boolean isPublic = isPublic(u.getId());
        String relation = isMe ? "self" : relation(viewerId, u.getId());
        boolean canView = isMe || isPublic || "accepted".equals(relation);
        Map<Integer, Language> visible = visibleLanguages();

        Map<String, Object> m = new LinkedHashMap<>();
        m.put("username", u.getUsername());
        m.put("joinDate", u.getJoinDate());
        m.put("isMe", isMe);
        m.put("isPublic", isPublic);
        m.put("canView", canView);
        m.put("relation", relation);                       // self · none · accepted · pending
        m.put("followsMe", !isMe && following(u.getId(), viewerId));
        m.put("followers", count("select count(1) from ta_follows where followed_id = ? and status = 'accepted'", u.getId()));
        m.put("following", count("select count(1) from ta_follows where follower_id = ? and status = 'accepted'", u.getId()));
        m.put("collaborator", collaborator(u.getId(), visible));
        if (!canView) return m;

        int perLevel = UserLevelService.currentXpPerLevel();
        m.put("level", UserLevelService.displayLevel(u.getTotalXp(), u.getUserLevel(), perLevel));
        m.put("totalXp", u.getTotalXp() == null ? 0 : u.getTotalXp());
        m.put("streak", u.currentStreak(AppTime.today()));
        m.put("bestStreak", count("select coalesce(max(best_streak), 0) from ta_user_stats where user_id = ?", u.getId()));
        m.put("achievements", count("select count(1) from ta_user_achievements where user_id = ?", u.getId()));
        // Cursos: el idioma que tiene seleccionado (aunque aún no haga lecciones) y los que ya empezó
        java.util.Set<Integer> ids = new java.util.LinkedHashSet<>();
        if (u.getCurrentLang() != null) ids.add(u.getCurrentLang());
        ids.addAll(jdbc.queryForList("""
                select language_id from ta_user_stats where user_id = ? order by lessons_done desc, language_id
                """, Integer.class, u.getId()));
        m.put("courses", ids.stream().map(visible::get).filter(l -> l != null).map(ProfileService::lang).toList());
        return m;
    }

    // ── Seguir ───────────────────────────────────────────────────────────────

    /** @return accepted (ya lo sigue) o pending (perfil privado: solicitud enviada) */
    @Transactional
    public String follow(Integer viewerId, String username) {
        User u = find(username);
        if (u.getId().equals(viewerId)) throw new IllegalArgumentException("No puedes seguirte a ti mismo");
        if (blockedEither(viewerId, u.getId())) throw notFound();
        String current = relation(viewerId, u.getId());
        if (!"none".equals(current)) return current;
        limits.check("follow", viewerId);
        String status = isPublic(u.getId()) ? "accepted" : "pending";
        int added = jdbc.update("""
                insert into ta_follows (follower_id, followed_id, status) values (?, ?, ?)
                on conflict (follower_id, followed_id) do nothing
                """, viewerId, u.getId(), status);
        // Aviso «X empezó a seguirte», salvo que lo haya apagado en Ajustes → Notificaciones
        if (added > 0 && u.isNotifyFollows()) {
            String name = users.findById(viewerId).map(User::getUsername).orElse(null);
            notifier.followed(u.getId(), viewerId, name,
                    "accepted".equals(status) ? FollowNotifier.Kind.FOLLOW : FollowNotifier.Kind.REQUEST);
        }
        return status;
    }

    /** Deja de seguir o cancela la solicitud. */
    public void unfollow(Integer viewerId, String username) {
        User u = find(username);
        jdbc.update("delete from ta_follows where follower_id = ? and followed_id = ?", viewerId, u.getId());
        notifier.cancelled(u.getId(), viewerId);
    }

    // ── Listas ───────────────────────────────────────────────────────────────

    public List<Map<String, Object>> followers(Integer viewerId, String username, int offset) {
        User u = viewable(viewerId, username);
        return list(viewerId, """
                select f.follower_id as id from ta_follows f
                 where f.followed_id = ? and f.status = 'accepted'
                 order by f.created_at desc limit ? offset ?
                """, u.getId(), offset);
    }

    public List<Map<String, Object>> following(Integer viewerId, String username, int offset) {
        User u = viewable(viewerId, username);
        return list(viewerId, """
                select f.followed_id as id from ta_follows f
                 where f.follower_id = ? and f.status = 'accepted'
                 order by f.created_at desc limit ? offset ?
                """, u.getId(), offset);
    }

    /** Solicitudes que me llegaron (perfil privado). */
    public List<Map<String, Object>> requests(Integer meId) {
        return list(meId, """
                select f.follower_id as id from ta_follows f
                 where f.followed_id = ? and f.status = 'pending'
                 order by f.created_at desc limit ? offset ?
                """, meId, 0);
    }

    public void accept(Integer meId, String username) {
        User u = find(username);
        jdbc.update("update ta_follows set status = 'accepted' where follower_id = ? and followed_id = ? and status = 'pending'",
                u.getId(), meId);
    }

    /** Rechaza una solicitud o quita a un seguidor. */
    public void removeFollower(Integer meId, String username) {
        User u = find(username);
        jdbc.update("delete from ta_follows where follower_id = ? and followed_id = ?", u.getId(), meId);
        notifier.cancelled(meId, u.getId());
    }

    /** Al hacer público el perfil se aceptan las solicitudes pendientes. */
    @Transactional
    public boolean setPublic(Integer meId, boolean value) {
        jdbc.update("update ta_users set profile_public = ? where id = ?", value, meId);
        if (value) jdbc.update("update ta_follows set status = 'accepted' where followed_id = ? and status = 'pending'", meId);
        return value;
    }

    // ── Bloquear ─────────────────────────────────────────────────────────────

    /** Bloquea: se borran los seguimientos en ambos sentidos y ya no se ven, ni se siguen, ni se encuentran. */
    @Transactional
    public void block(Integer meId, String username) {
        User u = find(username);
        if (u.getId().equals(meId)) throw new IllegalArgumentException("No puedes bloquearte a ti mismo");
        jdbc.update("insert into ta_blocks (blocker_id, blocked_id) values (?, ?) on conflict do nothing", meId, u.getId());
        jdbc.update("""
                delete from ta_follows
                 where (follower_id = ? and followed_id = ?) or (follower_id = ? and followed_id = ?)
                """, meId, u.getId(), u.getId(), meId);
        notifier.cancelled(meId, u.getId());
        notifier.cancelled(u.getId(), meId);
    }

    public void unblock(Integer meId, String username) {
        User u = find(username);
        jdbc.update("delete from ta_blocks where blocker_id = ? and blocked_id = ?", meId, u.getId());
    }

    /** A quién bloqueé: [{ username }] */
    public List<Map<String, Object>> blocked(Integer meId) {
        return jdbc.queryForList("""
                select u.username from ta_blocks b join ta_users u on u.id = b.blocked_id
                 where b.blocker_id = ? order by b.created_at desc
                """, meId);
    }

    /** Para reportar un perfil: el usuario debe existir y no haberme bloqueado. */
    public Integer reportable(Integer viewerId, String username) {
        User u = find(username);
        if (u.getId().equals(viewerId) || blocks(u.getId(), viewerId)) throw notFound();
        return u.getId();
    }

    // ── Buscar ───────────────────────────────────────────────────────────────

    /** Por usuario (desde 3 letras; empieza con…); nunca por nombre ni correo. Sin mí ni bloqueados. */
    public List<Map<String, Object>> search(Integer viewerId, String q) {
        String term = q == null ? "" : q.trim().replaceFirst("^@", "");
        if (term.length() < 3) return List.of();
        limits.check("search", viewerId);
        String like = term.toLowerCase(java.util.Locale.ROOT).replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_") + "%";
        List<Integer> ids = jdbc.queryForList("""
                select id from ta_users
                 where lower(username) like ? and id <> ? and suspended_at is null
                 order by (lower(username) = ?) desc, length(username), lower(username)
                 limit 20
                """, Integer.class, like, viewerId, term.toLowerCase(java.util.Locale.ROOT));
        return render(viewerId, ids);
    }

    // ── Sugerencias ──────────────────────────────────────────────────────────

    /**
     * «Personas que quizá conozcas», de 10 en 10:
     *  1. quien me sigue y yo no sigo («Te sigue»);
     *  2. amigos de amigos: a quién siguen las personas que sigo, ordenado por cuántas de ellas lo siguen.
     *     Solo se usan las listas de perfiles públicos (la de un perfil privado no se comparte);
     *  3. de relleno (o si aún no sigo a nadie): quien estudia mi mismo idioma y estuvo activo hace poco.
     * Nunca: yo, a quien ya sigo o le pedí seguir, cuentas suspendidas, ni bloqueos en cualquier sentido.
     * Un perfil privado sí puede salir; el botón dice «Solicitar».
     * @return { items: [fila + mutual], hasMore }
     */
    public Map<String, Object> suggestions(Integer viewerId, int offset) {
        int from = Math.max(0, Math.min(offset, 200));
        List<Map<String, Object>> rows = jdbc.queryForList("""
                with mine as (
                    select followed_id as id from ta_follows where follower_id = ? and status = 'accepted'
                ), cand as (
                    select f.follower_id as id, 0 as mutual, 1 as follows_me
                      from ta_follows f
                     where f.followed_id = ? and f.status = 'accepted'
                    union all
                    select f.followed_id, 1, 0
                      from ta_follows f
                      join mine m on m.id = f.follower_id
                      join ta_users s on s.id = f.follower_id and s.profile_public = true
                     where f.status = 'accepted'
                    union all
                    select u.id, 0, 0
                      from ta_users u, ta_users me
                     where me.id = ? and me.current_lang is not null and u.current_lang = me.current_lang
                       and u.last_study_date >= current_date - ?
                ), ranked as (
                    select id, sum(mutual) as mutual, max(follows_me) as follows_me from cand group by id
                )
                select r.id, r.mutual
                  from ranked r
                  join ta_users u on u.id = r.id
                 where r.id <> ?
                   and u.suspended_at is null
                   and not exists (select 1 from ta_follows x where x.follower_id = ? and x.followed_id = r.id)
                   and not exists (select 1 from ta_blocks b
                                    where (b.blocker_id = ? and b.blocked_id = r.id) or (b.blocker_id = r.id and b.blocked_id = ?))
                 order by r.follows_me desc, r.mutual desc, u.last_study_date desc nulls last, r.id
                 limit ? offset ?
                """, viewerId, viewerId, viewerId, ACTIVE_DAYS, viewerId, viewerId, viewerId, viewerId,
                SUGGESTIONS_PAGE + 1, from);
        boolean hasMore = rows.size() > SUGGESTIONS_PAGE;
        List<Map<String, Object>> page = hasMore ? rows.subList(0, SUGGESTIONS_PAGE) : rows;
        Map<Integer, Integer> mutual = new LinkedHashMap<>();
        page.forEach(r -> mutual.put(((Number) r.get("id")).intValue(), ((Number) r.get("mutual")).intValue()));
        List<Map<String, Object>> items = renderWithIds(viewerId, new ArrayList<>(mutual.keySet())).stream()
                .peek(m -> m.put("mutual", mutual.getOrDefault((Integer) m.remove("id"), 0)))
                .toList();
        Map<String, Object> out = new LinkedHashMap<>();
        out.put("items", items);
        out.put("hasMore", hasMore);
        return out;
    }

    // ── Avisos (puntito rojo) ────────────────────────────────────────────────

    /** Puntito rojo de Novedades: solicitudes, seguidores nuevos y choques de mano desde la última vez que la abrió; invitaciones a racha pendientes. */
    public Map<String, Object> notice(Integer meId) {
        Map<String, Object> m = jdbc.queryForMap("""
                select count(1) filter (where f.status = 'pending')  as requests,
                       count(1) filter (where f.status = 'accepted') as followers
                  from ta_follows f
                  join ta_users me on me.id = f.followed_id
                  join ta_users u on u.id = f.follower_id and u.suspended_at is null
                 where f.followed_id = ? and (me.social_seen_at is null or f.created_at > me.social_seen_at)
                """, meId);
        int requests = ((Number) m.get("requests")).intValue();
        int followers = ((Number) m.get("followers")).intValue();
        int invites = 0, fives = 0;
        try {
            Map<String, Object> n = jdbc.queryForMap("""
                    select (select count(1) from ta_friend_streaks s
                             where (s.user_a = ? or s.user_b = ?) and s.status = 'pending' and s.inviter_id <> ?) as invites,
                           (select count(1) from ta_high_fives h
                              join ta_friend_events e on e.id = h.event_id
                              join ta_users me on me.id = e.user_id
                             where e.user_id = ? and (me.social_seen_at is null or h.created_at > me.social_seen_at)) as fives
                    """, meId, meId, meId, meId);
            invites = n == null || n.get("invites") == null ? 0 : ((Number) n.get("invites")).intValue();
            fives = n == null || n.get("fives") == null ? 0 : ((Number) n.get("fives")).intValue();
        } catch (Exception e) {
            // Sin las tablas de Novedades (falta correr 1.-esquema.sql): solo seguidores
        }
        return Map.of("requests", requests, "newFollowers", followers, "invites", invites, "highFives", fives,
                "total", requests + followers + invites + fives);
    }

    public void seen(Integer meId) {
        jdbc.update("update ta_users set social_seen_at = now() where id = ?", meId);
    }

    // ── Ayudantes ────────────────────────────────────────────────────────────

    /** a bloqueó a b */
    private boolean blocks(Integer a, Integer b) {
        return count("select count(1) from ta_blocks where blocker_id = ? and blocked_id = ?", a, b) > 0;
    }

    private boolean blockedEither(Integer a, Integer b) {
        return blocks(a, b) || blocks(b, a);
    }

    private List<Map<String, Object>> list(Integer viewerId, String idsSql, Integer ownerId, int offset) {
        return render(viewerId, jdbc.queryForList(idsSql, Integer.class, ownerId, PAGE, Math.max(0, offset)));
    }

    /** Filas de usuario (usuario, nivel, bandera, relación conmigo); sin los bloqueados en cualquier sentido. */
    private List<Map<String, Object>> render(Integer viewerId, List<Integer> all) {
        return renderWithIds(viewerId, all).stream().peek(m -> m.remove("id")).toList();
    }

    /** Igual que render, pero cada fila conserva su "id" (para unir datos extra antes de quitarlo). */
    private List<Map<String, Object>> renderWithIds(Integer viewerId, List<Integer> all) {
        java.util.Set<Integer> hidden = new java.util.HashSet<>(jdbc.queryForList("""
                select blocked_id from ta_blocks where blocker_id = ?
                union select blocker_id from ta_blocks where blocked_id = ?
                """, Integer.class, viewerId, viewerId));
        List<Integer> ids = all.stream().filter(i -> !hidden.contains(i)).toList();
        if (ids.isEmpty()) return List.of();
        Map<Integer, Language> visible = visibleLanguages();
        int perLevel = UserLevelService.currentXpPerLevel();
        String in = ids.stream().map(i -> "?").collect(Collectors.joining(","));
        List<Object> args = new ArrayList<>();
        args.add(viewerId);
        args.add(viewerId);
        args.addAll(ids);
        Map<Integer, Map<String, Object>> byId = jdbc.query("""
                select u.id, u.username, u.total_xp, u.user_level, u.current_lang, u.profile_public,
                       (select status from ta_follows x where x.follower_id = ? and x.followed_id = u.id) as relation,
                       exists (select 1 from ta_follows y where y.follower_id = u.id and y.followed_id = ? and y.status = 'accepted') as follows_me
                  from ta_users u
                 where u.id in (%s) and u.suspended_at is null
                """.formatted(in), (rs, i) -> {
                    Map<String, Object> m = new LinkedHashMap<>();
                    int id = rs.getInt("id");
                    m.put("id", id);
                    m.put("username", rs.getString("username"));
                    short level = UserLevelService.displayLevel(rs.getInt("total_xp"), rs.getShort("user_level"), perLevel);
                    m.put("level", level);
                    Language l = visible.get((Integer) rs.getObject("current_lang"));
                    m.put("flag", l == null ? null : l.getFlag());
                    String rel = rs.getString("relation");
                    m.put("relation", id == viewerId ? "self" : rel == null ? "none" : rel);
                    m.put("followsMe", rs.getBoolean("follows_me"));
                    m.put("isPublic", rs.getBoolean("profile_public"));
                    return m;
                }, args.toArray()).stream().collect(Collectors.toMap(m -> (Integer) m.get("id"), Function.identity()));
        // En el orden de la lista (más recientes primero)
        return ids.stream().map(byId::get).filter(m -> m != null).toList();
    }

    private User viewable(Integer viewerId, String username) {
        User u = find(username);
        if (!u.getId().equals(viewerId) && blockedEither(viewerId, u.getId())) throw notFound();
        boolean ok = u.getId().equals(viewerId) || isPublic(u.getId()) || "accepted".equals(relation(viewerId, u.getId()));
        if (!ok) throw new ResponseStatusException(HttpStatus.FORBIDDEN, "Perfil privado");
        return u;
    }

    private User find(String username) {
        if (username == null || username.isBlank()) throw notFound();
        User u = users.findByUsernameIgnoreCase(username.trim()).orElseThrow(ProfileService::notFound);
        if (u.getSuspendedAt() != null) throw notFound();          // suspendida desde el monitor: para los demás no existe
        return u;
    }

    private boolean isPublic(Integer userId) {
        Boolean v = jdbc.queryForObject("select profile_public from ta_users where id = ?", Boolean.class, userId);
        return !Boolean.FALSE.equals(v);
    }

    private String relation(Integer followerId, Integer followedId) {
        List<String> r = jdbc.queryForList("select status from ta_follows where follower_id = ? and followed_id = ?",
                String.class, followerId, followedId);
        return r.isEmpty() ? "none" : r.get(0);
    }

    private boolean following(Integer followerId, Integer followedId) {
        return "accepted".equals(relation(followerId, followedId));
    }

    private int count(String sql, Object... args) {
        Integer n = jdbc.queryForObject(sql, Integer.class, args);
        return n == null ? 0 : n;
    }

    private Map<Integer, Language> visibleLanguages() {
        return courses.visibleLanguages().stream().collect(Collectors.toMap(Language::getId, Function.identity(), (a, b) -> a));
    }

    /** Créditos aceptados ligados a la cuenta (insignia «Colaborador»). */
    private List<Map<String, Object>> collaborator(Integer userId, Map<Integer, Language> visible) {
        return jdbc.queryForList("""
                select language_id, role from ct_credits where user_id = ? and consent = true order by sort_order, id
                """, userId).stream()
                .filter(r -> visible.containsKey(((Number) r.get("language_id")).intValue()))
                .map(r -> {
                    Map<String, Object> m = lang(visible.get(((Number) r.get("language_id")).intValue()));
                    m.put("role", r.get("role"));
                    return m;
                }).toList();
    }

    private static Map<String, Object> lang(Language l) {
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("code", l.getCode());
        m.put("name", l.getLangName());
        m.put("flag", l.getFlag());
        return m;
    }

    private static ResponseStatusException notFound() {
        return new ResponseStatusException(HttpStatus.NOT_FOUND, "Usuario no encontrado");
    }
}
