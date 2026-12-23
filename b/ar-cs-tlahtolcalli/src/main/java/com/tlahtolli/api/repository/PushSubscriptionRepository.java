package com.tlahtolli.api.repository;

import java.util.List;
import java.util.Optional;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.transaction.annotation.Transactional;

import com.tlahtolli.api.entity.PushSubscription;

public interface PushSubscriptionRepository extends JpaRepository<PushSubscription, Integer> {

	Optional<PushSubscription> findByEndpoint(String endpoint);

	List<PushSubscription> findByUserId(Integer userId);

	@Transactional
	long deleteByEndpointAndUserId(String endpoint, Integer userId);

	/** Idioma de los avisos de todos los dispositivos de una cuenta (al cambiar el idioma de la app). */
	@Transactional
	@Modifying
	@Query("update PushSubscription s set s.lang = :lang where s.userId = :userId")
	int updateLang(@Param("userId") Integer userId, @Param("lang") String lang);

	/** Aviso enviado (ReminderJob): solo estas columnas, sin pisar las demás con la copia en memoria. */
	@Transactional
	@Modifying
	@Query("update PushSubscription s set s.lastSent = :day, s.lastSentAt = :at where s.id = :id")
	int markSent(@Param("id") Integer id, @Param("day") java.time.LocalDate day, @Param("at") java.time.Instant at);
}
