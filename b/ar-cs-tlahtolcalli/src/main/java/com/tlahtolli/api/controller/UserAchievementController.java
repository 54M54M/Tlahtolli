package com.tlahtolli.api.controller;

import com.tlahtolli.api.service.AchievementService;
import com.tlahtolli.api.service.AchievementService.AchievementWithStatus;
import com.tlahtolli.api.service.CatalogTexts;
import com.tlahtolli.api.util.RequestLang;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/user-achievements")
public class UserAchievementController {

	private final AchievementService achievementService;
	private final CatalogTexts texts;

	public UserAchievementController(AchievementService achievementService, CatalogTexts texts) {
		this.achievementService = achievementService;
		this.texts = texts;
	}

	/**
	 * Todos los logros con estado earned/pending para un usuario. GET
	 * /api/user-achievements?userId=1 Reemplaza getAllAchievementsWithProgress()
	 * del frontend.
	 */
	@GetMapping
	public ResponseEntity<List<AchievementWithStatus>> getAll(
			@RequestParam Integer userId,
			@RequestParam(required = false) String languageTag) {
		String lang = RequestLang.current();
		// título, descripción y requisito en el idioma de la app
		return ResponseEntity.ok(achievementService.getAllWithStatus(userId, languageTag).stream()
				.map(s -> new AchievementWithStatus(texts.localize(s.achievement(), lang), s.earned(), s.earnedAt(), s.progressPercentage()))
				.toList());
	}
}