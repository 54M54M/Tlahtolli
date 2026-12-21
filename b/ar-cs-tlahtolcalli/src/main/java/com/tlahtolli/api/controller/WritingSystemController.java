package com.tlahtolli.api.controller;

import org.springframework.cache.annotation.CacheEvict;
import com.tlahtolli.api.config.CacheConfig;
import org.springframework.cache.annotation.Cacheable;
import com.tlahtolli.api.entity.WritingSystem;
import com.tlahtolli.api.repository.WritingSystemRepository;
import com.tlahtolli.api.service.CatalogTexts;
import com.tlahtolli.api.util.RequestLang;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/writing-systems")
public class WritingSystemController {

	private final WritingSystemRepository repo;
	private final CatalogTexts texts;

	public WritingSystemController(WritingSystemRepository repo, CatalogTexts texts) {
		this.repo = repo;
		this.texts = texts;
	}

	/**
	 * GET /api/writing-systems → todos GET /api/writing-systems?languageId=1 → por
	 * idioma GET /api/writing-systems?languageId=1&type=syllabary → específico
	 * Usado por SyllabaryRepository del frontend (GlossaryView / SyllabaryContent).
	 * Nombre, descripción, notas y explicación de cada letra en el idioma de la app (encabezado X-Tlahtolcalli-Lang).
	 */
	@GetMapping
	@Cacheable(cacheNames = CacheConfig.CATALOGO, key = "'escritura:' + #p0 + ':' + #p1 + ':' + T(com.tlahtolli.api.util.RequestLang).current()")
	public ResponseEntity<?> getAll(@RequestParam(required = false) Long languageId,
			@RequestParam(required = false) String type) {
		String lang = RequestLang.current();
		if (languageId != null && type != null) {
			return repo.findByLanguageIdAndSystemType(languageId, type).map(w -> texts.localize(w, lang)).map(ResponseEntity::ok)
					.orElse(ResponseEntity.notFound().build());
		}
		if (languageId != null) {
			return ResponseEntity.ok(repo.findByLanguageId(languageId).stream().map(w -> texts.localize(w, lang)).toList());
		}
		return ResponseEntity.ok(repo.findAll().stream().map(w -> texts.localize(w, lang)).toList());
	}

	@GetMapping("/{id}")
	public ResponseEntity<WritingSystem> getById(@PathVariable Long id) {
		return repo.findById(id).map(ResponseEntity::ok).orElse(ResponseEntity.notFound().build());
	}

	@CacheEvict(cacheNames = CacheConfig.CATALOGO, allEntries = true)
	@PostMapping
	public ResponseEntity<WritingSystem> create(@RequestBody WritingSystem ws) {
		return ResponseEntity.status(HttpStatus.CREATED).body(repo.save(ws));
	}

	@CacheEvict(cacheNames = CacheConfig.CATALOGO, allEntries = true)
	@PutMapping("/{id}")
	public ResponseEntity<WritingSystem> update(@PathVariable Long id, @RequestBody WritingSystem ws) {
		return repo.findById(id).map(existing -> {
			ws.setId(existing.getId());
			return ResponseEntity.ok(repo.save(ws));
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