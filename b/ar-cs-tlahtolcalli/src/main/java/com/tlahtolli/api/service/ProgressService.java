package com.tlahtolli.api.service;

import com.tlahtolli.api.entity.*;
import com.tlahtolli.api.repository.*;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import com.tlahtolli.api.util.AppTime;

import java.time.LocalDate;
import java.math.BigDecimal;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;

@Service
public class ProgressService {

	private static final Logger log = LoggerFactory.getLogger(ProgressService.class);

	private final UserProgressRepository progressRepo;
	private final UserStatsRepository statsRepo;
	private final LessonHistoryRepository historyRepo;
	private final UserRepository userRepo;
	private final UnitRepository unitRepo;
	private final UnitVocabRepository unitVocabRepo;
	private final LevelRepository levelRepo;
	private final StudyStreakService streaks;
	private final UserLevelService levels;
	private final ChimalliService chimalli;
	private final TominService tomin;

	public ProgressService(UserProgressRepository progressRepo, UserStatsRepository statsRepo,
			LessonHistoryRepository historyRepo, UserRepository userRepo, UnitRepository unitRepo,
			UnitVocabRepository unitVocabRepo, LevelRepository levelRepo, StudyStreakService streaks,
			UserLevelService levels, ChimalliService chimalli, TominService tomin) {
		this.progressRepo = progressRepo;
		this.statsRepo = statsRepo;
		this.historyRepo = historyRepo;
		this.userRepo = userRepo;
		this.unitRepo = unitRepo;
		this.unitVocabRepo = unitVocabRepo;
		this.levelRepo = levelRepo;
		this.streaks = streaks;
		this.levels = levels;
		this.chimalli = chimalli;
		this.tomin = tomin;
	}

	/**
	 * Marca el día como estudiado y recalcula: días estudiados y mejor racha del idioma (stats),
	 * racha actual y último día del usuario. Cuenta también al repetir una lección.
	 */
	private StudyStreakService.Run applyStudyDay(User user, UserStats stats, Integer languageId, LocalDate day) {
		// Días sin estudiar desde la última vez: si alcanzan los chimalli, la racha sigue (ChimalliService)
		chimalli.protect(user, AppTime.today());
		streaks.markDay(user.getId(), languageId, day);
		stats.setDaysStudied(streaks.daysStudied(user.getId(), languageId));
		short best = stats.getBestStreak() == null ? 0 : stats.getBestStreak();
		stats.setBestStreak((short) Math.min(Short.MAX_VALUE, Math.max(best, streaks.bestRun(user.getId(), languageId))));
		StudyStreakService.Run run = streaks.currentRun(user.getId());
		user.setStreak((short) Math.min(Short.MAX_VALUE, run.length()));
		user.setLastStudyDate(run.lastDay());
		return run;
	}

	/**
	 * Tomīn de la lección o nivel rápido. Los retos de racha solo se revisan si esta lección agregó un día a la racha
	 * (el último día de la racha pasó a ser el de la lección).
	 */
	private com.tlahtolli.api.dto.response.TominResult reward(User user, StudyStreakService.Run run, LocalDate prevLast,
			LocalDate day, boolean quick, boolean repeat, boolean perfect) {
		LocalDate last = user.getLastStudyDate();
		int streak = user.getStreak() == null ? 0 : user.getStreak();
		boolean extended = run != null && last != null && last.equals(day) && (prevLast == null || prevLast.isBefore(day));
		LocalDate start = run == null || streak <= 0 ? null : run.firstDay();
		return tomin.rewardCompletion(user.getId(), quick, repeat, perfect, streak, start, extended);
	}

	/** Tope por partida: una lección abierta en otra pestaña no debe sumar horas. */
	static final int LESSON_MAX_SECONDS = 20 * 60;
	static final int QUICK_MAX_SECONDS = 60 * 60;

	/** Segundos → minutos redondeando (30 s o más cuentan como 1), sin negativos y con tope. */
	static int studyMinutes(int seconds, int maxSeconds) {
		int s = Math.max(0, Math.min(seconds, maxSeconds));
		return (s + 30) / 60;
	}

	@Transactional
	public Map<String, Object> completeLesson(Integer userId, Integer unitId, Integer languageId, double performance,
			int earnedExp, int correctAns, int totalExerc, int timeSeconds, LocalDate day) {
		log.info("Completing lesson for userId={}, unitId={}, languageId={}, performance={}", userId, unitId, languageId, performance);

		if (unitId == null || unitId == 0) {
			log.debug("unitId is null/0, routing to completeQuickLevel for userId={}", userId);
			return completeQuickLevel(userId, null, languageId, performance, earnedExp, correctAns, totalExerc, timeSeconds, day);
		}
		if (day == null) day = AppTime.today();

		boolean wasAlreadyCompleted = historyRepo.existsByUserIdAndUnitId(userId, unitId);

		LessonHistory history = new LessonHistory();
		history.setUserId(userId);
		history.setUnitId(unitId);
		history.setCompletedAt(day);
		history.setPerformance(BigDecimal.valueOf(performance));
		history.setEarnedExp(earnedExp);
		history.setCorrectAns((short) correctAns);
		history.setTotalExerc((short) totalExerc);
		history.setTimeSeconds(timeSeconds);
		history.setWasPerfect((short) (performance >= 0.9 ? 1 : 0));
		historyRepo.save(history);

		UserProgress up = progressRepo.findByUserIdAndUnitId(userId, unitId).orElseGet(() -> {
			UserProgress p = new UserProgress();
			p.setUserId(userId);
			p.setUnitId(unitId);
			p.setIsLocked((short) 0);
			return p;
		});
		up.setCompleted((short) 1);
		up.setIsCurrent((short) 0);
		up.setCompletedAt(day);
		progressRepo.save(up);

		Integer nextUnitId = unlockNextUnit(userId, unitId);

		User user = userRepo.findById(userId).orElseThrow();
		short levelBefore = user.getUserLevel() == null ? 1 : user.getUserLevel();
		user.setXp(user.getXp() + earnedExp);
		user.setTotalXp(user.getTotalXp() + earnedExp);
		levels.apply(user);

		UserStats stats = getOrCreateStats(userId, languageId);
		if (!wasAlreadyCompleted) {
			stats.setLessonsDone(stats.getLessonsDone() + 1);

			int vocabCount = unitVocabRepo.findByUnitId(unitId).size();
			if (vocabCount > 0) {
				stats.setWordsLearned(stats.getWordsLearned() + vocabCount);
			}

			if (performance >= 0.9) {
				stats.setPerfectLess(stats.getPerfectLess() + 1);
			}
		}
		// Minutos de estudio (logro "Estudiante comprometido"): también cuentan los repasos
		stats.setTotalMins(stats.getTotalMins() + studyMinutes(timeSeconds, LESSON_MAX_SECONDS));
		LocalDate prevLast = user.getLastStudyDate();
		StudyStreakService.Run run = applyStudyDay(user, stats, languageId, day);
		statsRepo.save(stats);
		userRepo.save(user);
		boolean perfect = totalExerc > 0 && correctAns >= totalExerc;
		var tominResult = reward(user, run, prevLast, day, false, wasAlreadyCompleted, perfect);

		log.info("Lesson completed for userId={}, unitId={}: xpEarned={}", userId, unitId, earnedExp);

		Map<String, Object> result = new HashMap<>();
		result.put("xpEarned", earnedExp);
		result.put("wasAlreadyCompleted", wasAlreadyCompleted);
		result.put("perfectLesson", !wasAlreadyCompleted && performance >= 0.9);
		// Novedades para los amigos (LessonCompletionFacade): primera lección del idioma y perfecto (todo bien)
		result.put("firstOfLanguage", !wasAlreadyCompleted && stats.getLessonsDone() != null && stats.getLessonsDone() == 1);
		if (!wasAlreadyCompleted && perfect)
			result.put("perfectTitle", unitRepo.findById(unitId).map(u -> u.getTitle()).orElse(null));
		result.put("nextUnitId", nextUnitId);
		result.put("userXp", user.getXp());
		result.put("tomin", tominResult);
		result.put("levelBefore", (int) levelBefore);   // tomīn por subir de nivel (LessonCompletionFacade)
		return result;
	}

	private Map<String, Object> completeQuickLevel(Integer userId, Integer levelId, Integer languageId, double performance,
			int earnedExp, int correctAns, int totalExerc, int timeSeconds, LocalDate day) {
		return completeQuickLevelPublic(userId, levelId, languageId, performance, earnedExp, correctAns, totalExerc, timeSeconds, day);
	}

	@Transactional
	public Map<String, Object> completeQuickLevelPublic(Integer userId, Integer levelId, Integer languageId, double performance,
			int earnedExp, int correctAns, int totalExerc, int timeSeconds, LocalDate day) {
		log.info("Completing quick level for userId={}, levelId={}, correct={}/{}", userId, levelId, correctAns, totalExerc);
		// la EXP del nivel rápido nunca pasa de 100 (como una lección)
		earnedExp = Math.max(0, Math.min(QuickAttemptService.MAX_EXP, earnedExp));

		boolean nextLevelUnlocked = false;
		// regla del nivel rápido: menos de 3 errores (vidas), calculada aquí con aciertos y total
		boolean passed = QuickAttemptService.passed(correctAns, totalExerc);

		if (levelId != null && passed) {
			// Marcar todas las unidades del nivel actual como completadas y desbloqueadas
			List<Unit> currentUnits = unitRepo.findByLevelIdOrderByUnitNum(levelId);
			for (Unit unit : currentUnits) {
				UserProgress up = progressRepo.findByUserIdAndUnitId(userId, unit.getId()).orElseGet(() -> {
					UserProgress p = new UserProgress();
					p.setUserId(userId);
					p.setUnitId(unit.getId());
					return p;
				});
				up.setIsLocked((short) 0);
				up.setCompleted((short) 1);
				progressRepo.save(up);
			}

			// Desbloquear la primera unidad del siguiente nivel
			Level currentLevel = levelRepo.findById(levelId).orElse(null);
			if (currentLevel != null) {
				List<Level> levels = levelRepo.findByLanguageId(currentLevel.getLanguageId());
				Optional<Level> nextLevel = levels.stream()
						.filter(l -> l.getLevelNum() == currentLevel.getLevelNum() + 1)
						.findFirst();
				if (nextLevel.isPresent()) {
					List<Unit> nextUnits = unitRepo.findByLevelIdOrderByUnitNum(nextLevel.get().getId());
					if (!nextUnits.isEmpty()) {
						Unit firstUnit = nextUnits.get(0);
						UserProgress up = progressRepo.findByUserIdAndUnitId(userId, firstUnit.getId()).orElseGet(() -> {
							UserProgress p = new UserProgress();
							p.setUserId(userId);
							p.setUnitId(firstUnit.getId());
							p.setCompleted((short) 0);
							return p;
						});
						up.setIsLocked((short) 0);
						if (up.getCompleted() == null || up.getCompleted() != 1) {
							up.setIsCurrent((short) 1);
						}
						progressRepo.save(up);
						nextLevelUnlocked = true;
					}
				}
			}
		}

		User user = userRepo.findById(userId).orElseThrow();
		short levelBefore = user.getUserLevel() == null ? 1 : user.getUserLevel();
		user.setXp(user.getXp() + earnedExp);
		user.setTotalXp(user.getTotalXp() + earnedExp);
		levels.apply(user);
		LocalDate prevLast = user.getLastStudyDate();
		LocalDate studyDay = day != null ? day : AppTime.today();
		StudyStreakService.Run run = null;

		if (languageId != null) {
			UserStats stats = getOrCreateStats(userId, languageId);
			if (levelId != null && passed) {
				List<Unit> units = unitRepo.findByLevelIdOrderByUnitNum(levelId);
				stats.setLessonsDone(stats.getLessonsDone() + units.size());
				int totalVocab = units.stream().mapToInt(u -> unitVocabRepo.findByUnitId(u.getId()).size()).sum();
				if (totalVocab > 0) stats.setWordsLearned(stats.getWordsLearned() + totalVocab);
				if (performance >= 0.9) stats.setPerfectLess(stats.getPerfectLess() + 1);
			}
			stats.setTotalMins(stats.getTotalMins() + studyMinutes(timeSeconds, QUICK_MAX_SECONDS));
			run = applyStudyDay(user, stats, languageId, studyDay);
			statsRepo.save(stats);
		}
		userRepo.save(user);
		boolean perfect = totalExerc > 0 && correctAns >= totalExerc;
		var tominResult = reward(user, run, prevLast, studyDay, true, false, perfect);

		log.info("Quick level completed for userId={}: xpEarned={}, nextLevelUnlocked={}", userId, earnedExp, nextLevelUnlocked);

		Map<String, Object> result = new HashMap<>();
		result.put("xpEarned", earnedExp);
		result.put("wasAlreadyCompleted", false);
		result.put("perfectLesson", performance >= 0.9);
		result.put("nextUnitId", null);
		result.put("nextLevelUnlocked", nextLevelUnlocked);
		result.put("userXp", user.getXp());
		result.put("tomin", tominResult);
		result.put("levelBefore", (int) levelBefore);   // tomīn por subir de nivel (LessonCompletionFacade)
		return result;
	}

	public Map<String, Object> getUserProgress(Integer userId, Integer languageId) {
		log.debug("Getting progress for userId={}, languageId={}", userId, languageId);
		List<UserProgress> progressList = progressRepo.findByUserId(userId);
		UserStats stats = getOrCreateStats(userId, languageId);
		Map<String, Object> result = new HashMap<>();
		result.put("progress", progressList);
		result.put("stats", stats);
		return result;
	}

	@Transactional
	public void initializeProgress(Integer userId, Integer firstUnitId) {
		log.info("Initializing progress for userId={}, firstUnitId={}", userId, firstUnitId);
		boolean exists = progressRepo.findByUserIdAndUnitId(userId, firstUnitId).isPresent();
		if (!exists) {
			UserProgress first = new UserProgress();
			first.setUserId(userId);
			first.setUnitId(firstUnitId);
			first.setIsLocked((short) 0);
			first.setIsCurrent((short) 1);
			first.setCompleted((short) 0);
			progressRepo.save(first);
		}
	}

	private Integer unlockNextUnit(Integer userId, Integer completedUnitId) {
		Unit completed = unitRepo.findById(completedUnitId).orElse(null);
		if (completed == null) {
			log.warn("Unit not found for unlock: unitId={}", completedUnitId);
			return null;
		}

		List<Unit> siblings = unitRepo.findByLevelIdOrderByUnitNum(completed.getLevelId());
		for (int i = 0; i < siblings.size() - 1; i++) {
			if (siblings.get(i).getId().equals(completedUnitId)) {
				Unit next = siblings.get(i + 1);
				UserProgress nextUp = progressRepo.findByUserIdAndUnitId(userId, next.getId()).orElseGet(() -> {
					UserProgress p = new UserProgress();
					p.setUserId(userId);
					p.setUnitId(next.getId());
					p.setCompleted((short) 0);
					return p;
				});
				nextUp.setIsLocked((short) 0);
				// Al repasar una unidad ya hecha, la siguiente (si ya está completada) no vuelve a ser la actual
				if (nextUp.getCompleted() == null || nextUp.getCompleted() != 1) {
					nextUp.setIsCurrent((short) 1);
				}
				progressRepo.save(nextUp);
				return next.getId();
			}
		}
		return null;
	}

	/**
	 * Lección de bienvenida: el día cuenta para la racha (y el reto de racha si la alargó), sin EXP ni tomīn de lección.
	 */
	@Transactional
	public Map<String, Object> recordWelcome(Integer userId, Integer languageId) {
		User user = userRepo.findById(userId).orElseThrow();
		UserStats stats = getOrCreateStats(userId, languageId);
		LocalDate day = AppTime.today();
		LocalDate prevLast = user.getLastStudyDate();
		StudyStreakService.Run run = applyStudyDay(user, stats, languageId, day);
		statsRepo.save(stats);
		userRepo.save(user);
		int streak = user.getStreak() == null ? 0 : user.getStreak();
		LocalDate last = user.getLastStudyDate();
		boolean extended = last != null && last.equals(day) && (prevLast == null || prevLast.isBefore(day));
		var tominResult = tomin.rewardStreakGoal(userId, streak, streak <= 0 ? null : run.firstDay(), extended);
		log.info("Welcome lesson for userId={}, languageId={}: streak={}", userId, languageId, streak);

		Map<String, Object> result = new HashMap<>();
		result.put("streak", streak);
		result.put("tomin", tominResult);
		result.put("levelBefore", user.getUserLevel() == null ? 1 : (int) user.getUserLevel());
		return result;
	}

	/** Fila de estadísticas del idioma; se crea al entrar al curso para que aparezca en «Mis cursos». */
	public UserStats getOrCreateStats(Integer userId, Integer languageId) {
		return statsRepo.findByUserIdAndLanguageId(userId, languageId).orElseGet(() -> {
			UserStats s = new UserStats();
			s.setUserId(userId);
			s.setLanguageId(languageId);
			s.setWordsLearned(0);
			s.setLessonsDone(0);
			s.setPerfectLess(0);
			s.setDaysStudied(0);
			s.setBestStreak((short) 0);
			s.setTotalMins(0);
			return statsRepo.save(s);
		});
	}
}
