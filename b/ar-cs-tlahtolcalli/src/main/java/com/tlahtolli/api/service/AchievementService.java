package com.tlahtolli.api.service;

import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.tlahtolli.api.entity.*;
import com.tlahtolli.api.repository.*;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.Objects;

@Service
public class AchievementService {

	private static final Logger log = LoggerFactory.getLogger(AchievementService.class);

	private final AchievementRepository achievementRepo;
	private final UserAchievementRepository userAchievementRepo;
	private final UserStatsRepository statsRepo;
	private final UserRepository userRepo;
	private final LanguageRepository languageRepo;
	private final UserLevelService levels;
	private final org.springframework.jdbc.core.JdbcTemplate jdbc;
	private final ObjectMapper mapper = new ObjectMapper();

	/** «Costal lleno»: tomīn ganados en total (aunque se hayan gastado). */
	static final int FULL_BAG = 500;

	public AchievementService(AchievementRepository achievementRepo, UserAchievementRepository userAchievementRepo,
	                          UserStatsRepository statsRepo, UserRepository userRepo, LanguageRepository languageRepo,
	                          UserLevelService levels, org.springframework.jdbc.core.JdbcTemplate jdbc) {
		this.levels = levels;
		this.jdbc = jdbc;
		this.achievementRepo = achievementRepo;
		this.userAchievementRepo = userAchievementRepo;
		this.statsRepo = statsRepo;
		this.userRepo = userRepo;
		this.languageRepo = languageRepo;
	}

	/**
	 * Verifica todos los logros pendientes y desbloquea los que corresponda,
	 * para el idioma con el que el usuario está trabajando en este momento.
	 * Un mismo logro se puede ganar una vez por idioma.
	 * Devuelve la lista de logros recién desbloqueados en esta llamada.
	 */
	@Transactional
	public List<UserAchievement> checkAndUnlock(Integer userId, Integer languageId) {
		String languageTag = languageRepo.findById(Long.valueOf(languageId)).map(Language::getCode).orElse(null);
		log.debug("Checking achievements for userId={}, languageId={}, languageTag={}", userId, languageId, languageTag);

		List<Achievement> all = achievementRepo.findAll();
		List<UserAchievement> earned = userAchievementRepo.findByUserId(userId);
		UserStats stats = statsRepo.findByUserIdAndLanguageId(userId, languageId).orElse(null);
		User user = userRepo.findById(userId).orElse(null);

		List<UserAchievement> newlyUnlocked = new ArrayList<>();

		for (Achievement a : all) {
			boolean alreadyEarned = earned.stream()
					.anyMatch(ua -> ua.getAchieveId().equals(a.getId()) && Objects.equals(ua.getLanguageTag(), languageTag));
			if (alreadyEarned)
				continue;

			if (isMet(a, stats, user)) {
				UserAchievement ua = new UserAchievement();
				ua.setUserId(userId);
				ua.setAchieveId(a.getId());
				ua.setEarnedAt(com.tlahtolli.api.util.AppTime.today());
				ua.setLanguageTag(languageTag);
				userAchievementRepo.save(ua);
				newlyUnlocked.add(ua);
				log.info("Achievement unlocked for userId={}: achievementId={}, languageTag={}", userId, a.getId(), languageTag);

				if (user != null && a.getXpReward() != null && a.getXpReward() > 0) {
					user.setXp(user.getXp() + a.getXpReward());
					user.setTotalXp(user.getTotalXp() + a.getXpReward());
					levels.apply(user);
					userRepo.save(user);
					log.debug("XP reward granted for userId={}: +{} xp", userId, a.getXpReward());
				}
			}
		}
		log.debug("Achievement check done for userId={}: {} newly unlocked", userId, newlyUnlocked.size());
		return newlyUnlocked;
	}

	/** Devuelve los logros visibles para el idioma actual, con flag de si el usuario los tiene EN ESE IDIOMA. */
	public List<AchievementWithStatus> getAllWithStatus(Integer userId, String languageTag) {
		log.debug("Getting achievements for userId={}, languageTag={}", userId, languageTag);
		List<Achievement> all = achievementRepo.findAll();
		List<UserAchievement> earned = userAchievementRepo.findByUserId(userId);
		UserStats stats = statsRepo.findByUserIdAndLanguageId(userId,
				languageRepo.findAll().stream()
						.filter(l -> l.getCode().equals(languageTag))
						.findFirst().map(l -> l.getId().intValue()).orElse(0))
				.orElse(null);
		User user = userRepo.findById(userId).orElse(null);

		return all.stream()
				.filter(a -> isVisibleForLanguage(a, languageTag))
				.map(a -> {
					// Sin idioma (monitor → Logros Usuario): cuenta el logro ganado en cualquier idioma, el más antiguo
					UserAchievement ua = earned.stream()
							.filter(x -> x.getAchieveId().equals(a.getId())
									&& (languageTag == null || Objects.equals(x.getLanguageTag(), languageTag)))
							.min(java.util.Comparator.comparing(UserAchievement::getEarnedAt,
									java.util.Comparator.nullsLast(java.util.Comparator.naturalOrder())))
							.orElse(null);
					double percentage = ua != null ? 100.0 : calculateProgress(a, stats, user);
					return new AchievementWithStatus(a, ua != null, ua != null ? ua.getEarnedAt() : null, percentage);
				}).toList();
	}

	/** Visibilidad de CATÁLOGO: para qué idiomas existe/aplica este logro (independiente de si el usuario ya lo ganó). */
	private boolean isVisibleForLanguage(Achievement a, String languageTag) {
		String tagJson = a.getLanguageTag();
		if (tagJson == null || tagJson.isBlank() || languageTag == null) {
			return true; // logro global, o no se especificó idioma en la request
		}
		try {
			List<String> tags = mapper.readValue(tagJson, new TypeReference<List<String>>() {});
			return tags.isEmpty() || tags.contains(languageTag);
		} catch (com.fasterxml.jackson.core.JsonProcessingException e) {
			log.warn("LANGUAGE_TAG mal formado en achievement id={}: {}", a.getId(), e.getMessage());
			return true; // ante un dato corrupto, no ocultamos el logro
		}
	}

	// ── privados ──────────────────────────────────────────────────────────────

	private boolean isMet(Achievement a, UserStats stats, User user) {
		if (a.getRequirement() == null || stats == null || user == null)
			return false;
		String req = a.getRequirement().toLowerCase(Locale.ROOT);
		return isLessonReq(req, stats) || isStreakReq(req, user) || isStatReq(req, stats) || isTominReq(req, user.getId());
	}

	/**
	 * Logros del Tianquiz y del chimalli (se revisan al terminar una lección, como los demás):
	 *   «chimalli cuida tu racha»  un chimalli cuidó al menos un día
	 *   «primera compra»           compró algo en el Tianquiz
	 *   «500 tomīn»                juntó 500 tomīn ganados en total
	 */
	private boolean isTominReq(String req, Integer userId) {
		try {
			if (req.contains("chimalli"))
				return count("select count(1) from ta_streak_freezes where user_id = ?", userId) > 0;
			if (req.contains("primera compra"))
				return count("select count(1) from ta_tomin_moves where user_id = ? and amount < 0 and reason <> 'ajuste'", userId) > 0;
			if (req.contains(FULL_BAG + " tomīn") || req.contains(FULL_BAG + " tomin"))
				return earnedTomin(userId) >= FULL_BAG;
		} catch (Exception e) {
			log.warn("No se pudo revisar el logro «{}» de userId={}: {}", req, userId, e.getMessage());
		}
		return false;
	}

	private long earnedTomin(Integer userId) {
		return count("select coalesce(sum(amount), 0) from ta_tomin_moves where user_id = ? and amount > 0 and reason <> 'ajuste'", userId);
	}

	private long count(String sql, Object... args) {
		Long n = jdbc.queryForObject(sql, Long.class, args);
		return n == null ? 0 : n;
	}

	private boolean isLessonReq(String req, UserStats stats) {
		if (req.contains("completar 1 lección") || req.contains("primera lección"))
			return stats.getLessonsDone() >= 1;
		if (req.contains("10 lecciones perfectas"))
			return stats.getPerfectLess() >= 10;
		return false;
	}

	private boolean isStreakReq(String req, User user) {
		if (req.contains("7 días"))
			return user.getStreak() >= 7;
		if (req.contains("30 días"))
			return user.getStreak() >= 30;
		return false;
	}

	private boolean isStatReq(String req, UserStats stats) {
		if (req.contains("50 palabras"))
			return stats.getWordsLearned() >= 50;
		if (req.contains("1000 minutos"))
			return stats.getTotalMins() >= 1000;
		return false;
	}

	private double calculateProgress(Achievement a, UserStats stats, User user) {
		if (a.getRequirement() == null || stats == null) return 0.0;
		String req = a.getRequirement().toLowerCase(Locale.ROOT);

		if (req.contains("primera lección") || req.contains("completar 1 lección"))
			return Math.min(100.0, stats.getLessonsDone() * 100.0);
		if (req.contains("10 lecciones perfectas"))
			return Math.min(100.0, stats.getPerfectLess() * 10.0);
		if (req.contains("50 palabras"))
			return Math.min(100.0, stats.getWordsLearned() * 2.0);
		if (req.contains("1000 minutos"))
			return Math.min(100.0, stats.getTotalMins() / 10.0);
		if (req.contains("7 días") && user != null)
			return Math.min(100.0, user.getStreak() / 7.0 * 100.0);
		if (req.contains("30 días") && user != null)
			return Math.min(100.0, user.getStreak() / 30.0 * 100.0);
		if ((req.contains(FULL_BAG + " tomīn") || req.contains(FULL_BAG + " tomin")) && user != null) {
			try {
				return Math.min(100.0, earnedTomin(user.getId()) * 100.0 / FULL_BAG);
			} catch (Exception e) {
				return 0.0;
			}
		}
		return 0.0;
	}

	// ── DTO interno ───────────────────────────────────────────────────────────
	public record AchievementWithStatus(Achievement achievement, boolean earned, LocalDate earnedAt, double progressPercentage) {
	}
}