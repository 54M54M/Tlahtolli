package com.tlahtolli.api.service;

import com.tlahtolli.api.entity.User;
import com.tlahtolli.api.repository.UserRepository;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

@Service
public class UserService {

	private static final Logger log = LoggerFactory.getLogger(UserService.class);

	private final UserRepository userRepo;
	private final EnergyService energyService;
	private final UsernamePolicy usernames;
	private final ProgressService progress;
	private final BCryptPasswordEncoder passwordEncoder = new BCryptPasswordEncoder();

	public UserService(UserRepository userRepo, EnergyService energyService, UsernamePolicy usernames,
			ProgressService progress) {
		this.userRepo = userRepo;
		this.progress = progress;
		this.usernames = usernames;
		this.energyService = energyService;
	}

	public List<User> getAll() {
		log.debug("Fetching all users");
		return userRepo.findAll();
	}

	public Optional<User> getById(Integer id) {
		log.debug("Fetching user by id={}", id);
		return userRepo.findById(id);
	}

	public Optional<User> getByUsername(String username) {
		log.debug("Fetching user by username={}", username);
		return userRepo.findByUsername(username);
	}

	/** Crea un usuario e inicializa su energía. */
	@Transactional
	public User create(User user) {
		log.info("Creating user username={}", user.getUsername());
		// Ocupado o no permitido (ofensivo/reservado): para quien se registra es lo mismo
		if (!usernames.allowed(user.getUsername())) {
			throw new IllegalArgumentException("Ese usuario ya está ocupado");
		}
		if (userRepo.existsByUsername(user.getUsername())) {
			log.warn("Username already exists: {}", user.getUsername());
			throw new IllegalArgumentException("Ese usuario ya está en uso. Si es tuyo, inicia sesión o recupera tu contraseña.");
		}
		if (userRepo.existsByEmail(user.getEmail())) {
			log.warn("Email already exists: {}", user.getEmail());
			throw new IllegalArgumentException("Ya hay una cuenta con ese correo. Si es tuya, inicia sesión o recupera tu contraseña.");
		}

		user.setJoinDate(com.tlahtolli.api.util.AppTime.today());
		user.setUserLevel((short) 1);
		user.setXp(0);
		user.setTotalXp(0);
		user.setStreak((short) 0);
		user.setPasswordHash(passwordEncoder.encode(user.getPasswordHash()));
		user.setRole("user");   // el registro nunca crea administradores
		User saved = userRepo.save(user);
		log.info("User created id={}", saved.getId());

		energyService.getOrCreate(saved.getId());
		return saved;
	}

	@Transactional
	public Optional<User> update(Integer id, User body) {
		log.info("Updating user id={}", id);
		return userRepo.findById(id).map(existing -> {
			// Solo nombre e idioma. El usuario (con tiempo de espera) y el correo (con verificación)
			// se cambian en /api/account; aquí se ignoran.
			if (body.getFullName() != null && !body.getFullName().isBlank()) existing.setFullName(body.getFullName().trim());
			if (body.getCurrentLang() != null) existing.setCurrentLang(body.getCurrentLang());
			User updated = userRepo.save(existing);
			log.debug("User updated id={}", id);
			return updated;
		});
	}

	@Transactional
	public boolean delete(Integer id) {
		log.info("Deleting user id={}", id);
		if (!userRepo.existsById(id)) {
			log.warn("User not found for deletion id={}", id);
			return false;
		}
		userRepo.deleteById(id);
		log.info("User deleted id={}", id);
		return true;
	}

	/** Verifica credenciales y devuelve el usuario si son correctas. */
	public Optional<User> login(String username, String password) {
		log.info("Login attempt for username={}", username);
		return userRepo.findByUsername(username)
				.filter(User::hasPassword)   // cuentas solo-Google no entran con contraseña
				.filter(u -> passwordEncoder.matches(password, u.getPasswordHash()));
	}

	/** Cambia el idioma activo del usuario. */
	@Transactional
	public Optional<User> switchLanguage(Integer userId, Integer languageId) {
		log.info("Switching language for userId={} to languageId={}", userId, languageId);
		return userRepo.findById(userId).map(u -> {
			u.setCurrentLang(languageId);
			progress.getOrCreateStats(userId, languageId);   // el curso aparece en «Mis cursos» desde que se elige
			return userRepo.save(u);
		});
	}
}