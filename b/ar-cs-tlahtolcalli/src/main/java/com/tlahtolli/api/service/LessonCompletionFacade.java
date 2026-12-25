package com.tlahtolli.api.service;

import com.tlahtolli.api.dto.request.CompleteLessonRequest;
import com.tlahtolli.api.dto.response.LessonCompletionResponse;
import com.tlahtolli.api.dto.response.TominResult;
import com.tlahtolli.api.entity.UserAchievement;
import com.tlahtolli.api.repository.AchievementRepository;
import com.tlahtolli.api.repository.UserRepository;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;

import java.time.Duration;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneId;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.function.Supplier;

import com.tlahtolli.api.util.AppTime;
import com.tlahtolli.api.util.RequestLang;

/**
 * Orquestador sin @Transactional propio.
 *
 * Flujo para completeLesson / completeQuickLevel:
 *   1. progressService.completeLesson() — transacción propia, guarda progreso + stats + XP.
 *   2. achievementService.checkAndUnlock() — transacción propia, separada.
 *      Si falla, la lección ya está guardada; solo se registra el error.
 *   3. Tomīn por subir de nivel y por los logros recién desbloqueados (se suman al costal de la lección).
 *   4. Novedades para los amigos: subió de nivel, cumplió un reto de racha, desbloqueó un logro, terminó su primera
 *      lección de un idioma o sacó un perfecto. Si no estaba en la tabla de la semana (nuevo o en pausa), entra.
 *   5. Arma LessonCompletionResponse con el conteo de logros desbloqueados.
 *
 * Sin conexión: el teléfono guarda la lección y la envía al reconectar, con un clientId (si llega dos veces se
 * ignora, ver SyncOpService) y con completedAt (el día que cuenta es el día en que la terminó, en APP_TIMEZONE, ver AppTime).
 */
@Service
public class LessonCompletionFacade {

    private static final Logger log = LoggerFactory.getLogger(LessonCompletionFacade.class);

    private final ProgressService progressService;
    private final AchievementService achievementService;
    private final LearningService learningService;
    private final CourseAccess courses;
    private final SyncOpService syncOps;
    private final TominService tomin;
    private final UserRepository users;
    private final AchievementRepository achievements;
    private final FriendsService friends;
    private final CatalogTexts texts;
    private final LeagueService league;
    private final ZoneId zone;

    /** Una lección hecha sin conexión cuenta en su día real, pero no se aceptan fechas futuras ni muy viejas. */
    private static final Duration MAX_OFFLINE_AGE = Duration.ofDays(7);
    private static final Duration CLOCK_SKEW = Duration.ofMinutes(5);

    public LessonCompletionFacade(ProgressService progressService, AchievementService achievementService,
                                  LearningService learningService, CourseAccess courses, SyncOpService syncOps,
                                  TominService tomin, UserRepository users, AchievementRepository achievements,
                                  FriendsService friends, CatalogTexts texts, LeagueService league) {
        this.friends = friends;
        this.league = league;
        this.texts = texts;
        this.progressService = progressService;
        this.achievementService = achievementService;
        this.learningService = learningService;
        this.courses = courses;
        this.syncOps = syncOps;
        this.tomin = tomin;
        this.users = users;
        this.achievements = achievements;
        this.zone = AppTime.zone();
    }

    /** Lección de bienvenida terminada: racha del día (y su reto), novedad para amigos si cumplió un reto. */
    public Map<String, Object> completeWelcome(Integer userId, Integer languageId) {
        courses.requireLanguage(languageId);
        Map<String, Object> progress = progressService.recordWelcome(userId, languageId);
        recordNewsSafely(userId, progress, List.of());
        return progress;
    }

    public LessonCompletionResponse completeLesson(CompleteLessonRequest req) {
        return once(req, SyncOpService.LESSON, () -> doCompleteLesson(req));
    }

    public LessonCompletionResponse completeQuickLevel(CompleteLessonRequest req) {
        return once(req, SyncOpService.QUICK, () -> doCompleteQuickLevel(req));
    }

    /** Aplica el envío una sola vez por clientId; si falla, lo libera para que el reintento pase. */
    private LessonCompletionResponse once(CompleteLessonRequest req, String kind, Supplier<LessonCompletionResponse> work) {
        if (!syncOps.claim(req.clientId(), req.userId(), kind)) {
            return new LessonCompletionResponse(0, 0, true, false, null, false, 0, null);
        }
        try {
            return work.get();
        } catch (RuntimeException e) {
            syncOps.release(req.clientId());
            throw e;
        }
    }

    /** Día en que cuenta la lección: el de completedAt (acotado a los últimos 7 días), o hoy. */
    LocalDate lessonDay(Instant completedAt) {
        Instant now = Instant.now();
        Instant at = completedAt == null ? now : completedAt;
        if (at.isAfter(now.plus(CLOCK_SKEW))) at = now;
        if (at.isBefore(now.minus(MAX_OFFLINE_AGE))) at = now.minus(MAX_OFFLINE_AGE);
        return LocalDate.ofInstant(at, zone);
    }

    private LessonCompletionResponse doCompleteLesson(CompleteLessonRequest req) {
        courses.requireUnit(req.unitId());   // curso en pruebas fuera del front de desarrollo
        // No se puede completar (ni ganar XP en) una lección bloqueada, aunque se llame a la API directo
        if (!learningService.isUnitAccessible(req.userId(), req.unitId())) {
            log.warn("[progreso] userId={} intentó completar la unidad bloqueada {}", req.userId(), req.unitId());
            throw new IllegalArgumentException("Esta lección todavía está bloqueada");
        }
        Map<String, Object> progress = progressService.completeLesson(
                req.userId(), req.unitId(), req.languageId(),
                req.performance(), req.earnedExp(),
                req.correctAns(), req.totalExerc(), req.timeSeconds(), lessonDay(req.completedAt())
        );
        List<UserAchievement> unlocked = unlockAchievementsSafely(req.userId(), req.languageId());
        rewardProgressSafely(req.userId(), progress, unlocked);
        recordNewsSafely(req.userId(), progress, unlocked);
        recordLessonNewsSafely(req.userId(), req.languageId(), progress);
        league.joinAfterLesson(req.userId());
        return buildResponse(progress, unlocked.size());
    }

    private LessonCompletionResponse doCompleteQuickLevel(CompleteLessonRequest req) {
        courses.requireLevel(req.levelId());
        if (!learningService.isLevelAccessible(req.userId(), req.levelId())) {
            log.warn("[progreso] userId={} intentó el nivel rápido bloqueado {}", req.userId(), req.levelId());
            throw new IllegalArgumentException("Este nivel todavía está bloqueado");
        }
        Map<String, Object> progress = progressService.completeQuickLevelPublic(
                req.userId(), req.levelId(), req.languageId(),
                req.performance(), req.earnedExp(),
                req.correctAns(), req.totalExerc(), req.timeSeconds(), lessonDay(req.completedAt())
        );
        List<UserAchievement> unlocked = unlockAchievementsSafely(req.userId(), req.languageId());
        rewardProgressSafely(req.userId(), progress, unlocked);
        recordNewsSafely(req.userId(), progress, unlocked);
        league.joinAfterLesson(req.userId());
        return buildResponse(progress, unlocked.size());
    }

    public void initializeProgress(Integer userId, Integer firstUnitId) {
        progressService.initializeProgress(userId, firstUnitId);
    }

    // ── privados ──────────────────────────────────────────────────────────────

    private List<UserAchievement> unlockAchievementsSafely(Integer userId, Integer languageId) {
        try {
            return achievementService.checkAndUnlock(userId, languageId);
        } catch (Exception e) {
            log.error("[LessonCompletionFacade] checkAndUnlock falló para userId={}, languageId={}",
                    userId, languageId, e);
            return List.of();
        }
    }

    /**
     * Tomīn por los niveles ganados (la lección y los logros dan XP) y por los logros recién desbloqueados.
     * Se agregan al desglose del costal. Si falla, la lección ya está guardada; solo se registra.
     */
    private void rewardProgressSafely(Integer userId, Map<String, Object> progress, List<UserAchievement> unlocked) {
        if (!(progress.get("tomin") instanceof TominResult base)) return;
        try {
            int before = progress.get("levelBefore") == null ? 1 : toInt(progress.get("levelBefore"));
            int after = users.findById(userId).map(u -> u.getUserLevel() == null ? 1 : (int) u.getUserLevel()).orElse(before);
            List<TominService.Unlocked> list = new ArrayList<>();
            for (UserAchievement ua : unlocked) {
                achievements.findById(ua.getAchieveId()).ifPresent(a -> list.add(new TominService.Unlocked(
                        a.getId(), a.getTitle(), a.getXpReward() == null ? 0 : a.getXpReward(), ua.getLanguageTag(),
                        texts.localize(a, RequestLang.current()).getTitle())));
            }
            List<TominResult.Item> extra = tomin.rewardProgress(userId, before, after, list);
            if (extra.isEmpty()) return;
            List<TominResult.Item> items = new ArrayList<>(base.items());
            items.addAll(extra);
            int earned = items.stream().mapToInt(TominResult.Item::amount).sum();
            progress.put("tomin", new TominResult(earned, tomin.wallet(userId).tomin(), items));
        } catch (Exception e) {
            log.error("[LessonCompletionFacade] tomīn de niveles y logros falló para userId={}", userId, e);
        }
    }

    /**
     * Novedades para los amigos (vista Novedades): subió de nivel, cumplió un reto de racha, desbloqueó un logro.
     * Si falla, la lección ya está guardada; solo se registra.
     */
    private void recordNewsSafely(Integer userId, Map<String, Object> progress, List<UserAchievement> unlocked) {
        try {
            int before = progress.get("levelBefore") == null ? 1 : toInt(progress.get("levelBefore"));
            int after = users.findById(userId).map(u -> u.getUserLevel() == null ? 1 : (int) u.getUserLevel()).orElse(before);
            if (after > before) friends.record(userId, FriendsService.EventKind.LEVEL, after, null);
            if (progress.get("tomin") instanceof TominResult t) {
                for (TominResult.Item i : t.items()) {
                    Integer days = "reto".equals(i.kind()) && i.value() != null ? i.value() : goalDays(i.label());
                    if (days != null) friends.record(userId, FriendsService.EventKind.STREAK, days, null);
                }
            }
            for (UserAchievement ua : unlocked) {
                achievements.findById(ua.getAchieveId()).ifPresent(a -> friends.record(userId,
                        FriendsService.EventKind.ACHIEVEMENT, a.getId(), (a.getIcon() == null ? "" : a.getIcon() + " ") + a.getTitle()));
            }
        } catch (Exception e) {
            log.error("[LessonCompletionFacade] novedades para amigos fallaron para userId={}", userId, e);
        }
    }

    /** Novedades de la lección: primera del idioma y perfecto (sin errores, la primera vez). Si falla, solo se registra. */
    private void recordLessonNewsSafely(Integer userId, Integer languageId, Map<String, Object> progress) {
        try {
            if (Boolean.TRUE.equals(progress.get("firstOfLanguage")))
                friends.record(userId, FriendsService.EventKind.FIRST_LESSON, languageId, null);
            if (progress.get("perfectTitle") instanceof String title)
                friends.record(userId, FriendsService.EventKind.PERFECT, languageId, title);
        } catch (Exception e) {
            log.error("[LessonCompletionFacade] novedades de la lección fallaron para userId={}", userId, e);
        }
    }

    /** «Reto de racha: 7 días» → 7; cualquier otra etiqueta → null. */
    static Integer goalDays(String label) {
        if (label == null || !label.startsWith(TominService.GOAL_LABEL)) return null;
        String n = label.substring(TominService.GOAL_LABEL.length()).replaceAll("\\D.*$", "");
        return n.isEmpty() ? null : Integer.valueOf(n);
    }

    private LessonCompletionResponse buildResponse(Map<String, Object> progress, int newAchievements) {
        return new LessonCompletionResponse(
                toInt(progress.get("xpEarned")),
                toInt(progress.get("userXp")),
                Boolean.TRUE.equals(progress.get("wasAlreadyCompleted")),
                Boolean.TRUE.equals(progress.get("perfectLesson")),
                progress.get("nextUnitId") != null ? toInt(progress.get("nextUnitId")) : null,
                Boolean.TRUE.equals(progress.get("nextLevelUnlocked")),
                newAchievements,
                progress.get("tomin") instanceof TominResult t ? t : null
        );
    }

    private static int toInt(Object v) {
        return v == null ? 0 : Integer.parseInt(v.toString());
    }
}
