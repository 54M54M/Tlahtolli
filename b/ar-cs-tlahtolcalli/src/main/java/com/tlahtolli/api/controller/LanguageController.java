package com.tlahtolli.api.controller;

import org.springframework.cache.annotation.CacheEvict;
import com.tlahtolli.api.config.CacheConfig;
import java.util.List;
import java.util.Map;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.tlahtolli.api.entity.Language;
import com.tlahtolli.api.repository.LanguageRepository;
import com.tlahtolli.api.service.CourseAccess;
import com.tlahtolli.api.service.LanguageSummaryService;
import java.util.concurrent.TimeUnit;
import org.springframework.http.CacheControl;
import org.springframework.web.bind.annotation.RequestParam;

@RestController
@RequestMapping("/api/languages")
public class LanguageController {

	private final LanguageRepository repo;
	private final CourseAccess courses;
	private final LanguageSummaryService summary;

	public LanguageController(LanguageRepository repo, CourseAccess courses, LanguageSummaryService summary) {
		super();
		this.repo = repo;
		this.courses = courses;
		this.summary = summary;
	}

	/**
	 * Cursos publicados para la landing (pública): nombre, familia, descripción, variante y conteos.
	 * En memoria 12 h en el back y 1 h en el navegador; nunca incluye cursos en pruebas.
	 */
	@GetMapping("/resumen")
	public ResponseEntity<List<Map<String, Object>>> resumen(@RequestParam(defaultValue = "es") String lang) {
		return ResponseEntity.ok()
				.cacheControl(CacheControl.maxAge(1, TimeUnit.HOURS).cachePublic())
				.body(summary.summary(lang));
	}

	/** Solo los cursos publicados; los que están en pruebas, únicamente para el front de desarrollo (tester/admin). */
	@GetMapping
	public List<Language> getAll() {
		return courses.visibleLanguages();
	}

	@GetMapping("/count")
	public Map<String, Long> count() {
		return Map.of("count", (long) courses.visibleLanguages().size());
	}

	@GetMapping("/{id}")
	public ResponseEntity<Language> getById(@PathVariable Long id) {
		if (!courses.isLanguageVisible(Math.toIntExact(id))) return ResponseEntity.notFound().build();
		return repo.findById(id).map(ResponseEntity::ok).orElse(ResponseEntity.notFound().build());
	}

	@CacheEvict(cacheNames = CacheConfig.CATALOGO, allEntries = true)
	@PostMapping
	public ResponseEntity<Language> create(@RequestBody Language body) {
		return ResponseEntity.status(HttpStatus.CREATED).body(repo.save(body));
	}

	@CacheEvict(cacheNames = CacheConfig.CATALOGO, allEntries = true)
	@PutMapping("/{id}")
	public ResponseEntity<Language> update(@PathVariable Long id, @RequestBody Language body) {
		return repo.findById(id).map(existing -> {
			body.setId(existing.getId());
			if (body.getStatus() == null) body.setStatus(existing.getStatus());
			return ResponseEntity.ok(repo.save(body));
		}).orElse(ResponseEntity.notFound().build());
	}

	@CacheEvict(cacheNames = CacheConfig.CATALOGO, allEntries = true)
	@DeleteMapping("/{id}")
	public ResponseEntity<Void> delete(@PathVariable Long id) {
		if (!repo.existsById(id))
			return ResponseEntity.notFound().build();
		repo.deleteById(id);
		return ResponseEntity.noContent().build();
	}
}
