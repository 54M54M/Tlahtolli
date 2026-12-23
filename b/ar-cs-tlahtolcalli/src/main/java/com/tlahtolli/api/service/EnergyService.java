package com.tlahtolli.api.service;

import com.tlahtolli.api.dto.response.EnergyResponse;
import com.tlahtolli.api.entity.UserEnergy;
import com.tlahtolli.api.repository.UserEnergyRepository;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.security.SecureRandom;
import java.time.LocalDateTime;
import java.time.temporal.ChronoUnit;
import java.util.List;
import java.util.Map;

@Service
public class EnergyService {

	private static final Logger log = LoggerFactory.getLogger(EnergyService.class);

	/** Minutos por cada punto de energía que se recupera solo. */
	public static final int RECOVERY_MINUTES = 20;
	private static final SecureRandom RANDOM = new SecureRandom();

	private final UserEnergyRepository energyRepo;
	private final PlanService plans;

	/** Registros de energía (monitor → Overview), en una sola consulta. */
	public long count() {
		return energyRepo.count();
	}

	public EnergyService(UserEnergyRepository energyRepo, PlanService plans) {
		this.energyRepo = energyRepo;
		this.plans = plans;
	}

	/** Respuesta con las reglas del plan del usuario (minutos por punto, ilimitada). */
	public EnergyResponse response(UserEnergy e) {
		PlanService.Plan plan = plans.of(e.getUserId());
		return EnergyResponse.from(e, plans.recoveryMinutes(plan), plan.plus());
	}

	/** Obtiene o crea la energía del usuario, aplicando recuperación pasiva. */
	@Transactional
	public UserEnergy getOrCreate(Integer userId) {
		log.debug("Getting or creating energy for userId={}", userId);
		PlanService.Plan plan = plans.of(userId);
		UserEnergy e = energyRepo.findByUserId(userId).map(x -> applyPassiveRecovery(x, plans.recoveryMinutes(plan)))
				.orElseGet(() -> createDefault(userId));
		return plan.plus() ? fill(e) : e;
	}

	/** Plus: energía ilimitada (siempre llena). */
	private UserEnergy fill(UserEnergy e) {
		if (e.getCurrentEnergy() < e.getMaxEnergy()) {
			e.setCurrentEnergy(e.getMaxEnergy());
			e.setLastUpdate(LocalDateTime.now());
			return energyRepo.save(e);
		}
		return e;
	}

	@Transactional
	public Map<String, Object> consume(Integer userId, boolean isCorrect) {
		log.debug("Consuming energy for userId={}, isCorrect={}", userId, isCorrect);
		UserEnergy e = getOrCreate(userId);
		boolean unlimited = plans.of(userId).plus();
		int change = applyAnswer(e, isCorrect);
		if (unlimited) {
			// Plus: la respuesta cuenta para la racha de aciertos, pero la energía no baja
			change = Math.max(0, change);
			e.setCurrentEnergy(e.getMaxEnergy());
		}
		energyRepo.save(e);
		log.info("Energy consumed for userId={}: newEnergy={}, change={}, streak={}", userId, e.getCurrentEnergy(), change, e.getStreakCount());

		return Map.of("newEnergy", e.getCurrentEnergy().intValue(), "energyChange", change, "streak", e.getStreakCount(), "maxEnergy",
				e.getMaxEnergy());
	}

	/**
	 * Respuestas contestadas sin conexión, aplicadas en orden con las mismas reglas que consume().
	 * La recuperación pasiva se aplica antes (al leer la energía), así que el tiempo sin conexión también cuenta.
	 */
	@Transactional
	public UserEnergy sync(Integer userId, List<Boolean> answers) {
		UserEnergy e = getOrCreate(userId);
		int total = 0;
		for (Boolean correct : answers) total += applyAnswer(e, Boolean.TRUE.equals(correct));
		if (plans.of(userId).plus()) e.setCurrentEnergy(e.getMaxEnergy());
		UserEnergy saved = energyRepo.save(e);
		log.info("Energy synced for userId={}: {} respuestas sin conexión, change={}, newEnergy={}", userId,
				answers.size(), total, saved.getCurrentEnergy());
		return saved;
	}

	/** Una respuesta: -1 base; si es correcta +1/+2 y, con racha de 3 o más, +3/+4. Devuelve el cambio. */
	private int applyAnswer(UserEnergy e, boolean isCorrect) {
		int change = -1; // consumo base siempre

		if (isCorrect) {
			change += RANDOM.nextBoolean() ? 1 : 2; // bonus +1 o +2
			e.setStreakCount((short) (e.getStreakCount() + 1));
			if (e.getStreakCount() >= 3) {
				change += RANDOM.nextBoolean() ? 3 : 4; // bonus por racha
			}
		} else {
			e.setStreakCount((short) 0);
		}

		int newEnergy = Math.max(0, Math.min(e.getMaxEnergy(), e.getCurrentEnergy() + change));
		e.setCurrentEnergy((short) newEnergy);
		e.setDailyUsage((short) (e.getDailyUsage() + 1));
		e.setLastUpdate(LocalDateTime.now());
		return change;
	}

	/** ¿La energía ya está al máximo? (antes de cobrar tomīn por recargarla) */
	@Transactional
	public boolean isFull(Integer userId) {
		UserEnergy e = getOrCreate(userId);
		return e.getCurrentEnergy() >= e.getMaxEnergy();
	}

	/** Suma energía (Tianquiz y repaso rápido), sin pasar del máximo. */
	@Transactional
	public UserEnergy add(Integer userId, int amount) {
		UserEnergy e = getOrCreate(userId);
		if (e.getCurrentEnergy() >= e.getMaxEnergy()) throw new IllegalArgumentException("Tu energía ya está llena");
		e.setCurrentEnergy((short) Math.min(e.getMaxEnergy(), e.getCurrentEnergy() + Math.max(0, amount)));
		e.setLastUpdate(LocalDateTime.now());
		UserEnergy saved = energyRepo.save(e);
		log.info("Energy added for userId={}: +{} → {}", userId, amount, saved.getCurrentEnergy());
		return saved;
	}

	/** Sobrescribe la energía directamente (admin / debug). */
	@Transactional
	public UserEnergy setEnergy(Integer userId, int value) {
		log.info("Setting energy for userId={} to value={}", userId, value);
		UserEnergy e = getOrCreate(userId);
		if (value > e.getMaxEnergy()) {
			throw new IllegalArgumentException(
					"value " + value + " excede maxEnergy (" + e.getMaxEnergy() + ") para userId=" + userId);
		}
		e.setCurrentEnergy((short) value);
		e.setLastUpdate(LocalDateTime.now());
		return energyRepo.save(e);
	}

	// ── privados ──────────────────────────────────────────────────────────────

	private UserEnergy applyPassiveRecovery(UserEnergy e, int minutesPerPoint) {
		if (e.getLastUpdate() == null || e.getCurrentEnergy() >= e.getMaxEnergy())
			return e;
		int cycle = Math.max(1, minutesPerPoint);
		long minutesPassed = ChronoUnit.MINUTES.between(e.getLastUpdate(), LocalDateTime.now());
		int recovered = (int) (minutesPassed / cycle);
		if (recovered > 0) {
			log.debug("Passive recovery for userId={}: +{} energy", e.getUserId(), recovered);
			e.setCurrentEnergy((short) Math.min(e.getMaxEnergy(), e.getCurrentEnergy() + recovered));
			// Lo que sobra del ciclo no se pierde: el siguiente punto llega a su hora
			e.setLastUpdate(e.getLastUpdate().plusMinutes((long) recovered * cycle));
			energyRepo.save(e);
		}
		return e;
	}

	private UserEnergy createDefault(Integer userId) {
		log.info("Creating default energy for userId={}", userId);
		UserEnergy e = new UserEnergy();
		e.setUserId(userId);
		e.setMaxEnergy((short) 15);
		e.setCurrentEnergy((short) 15);
		e.setStreakCount((short) 0);
		e.setDailyUsage((short) 0);
		e.setLastUpdate(LocalDateTime.now());
		return energyRepo.save(e);
	}
}