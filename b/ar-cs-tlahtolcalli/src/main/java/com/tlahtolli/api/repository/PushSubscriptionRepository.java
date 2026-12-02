package com.tlahtolli.api.repository;

import java.util.List;
import java.util.Optional;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.transaction.annotation.Transactional;

import com.tlahtolli.api.entity.PushSubscription;

public interface PushSubscriptionRepository extends JpaRepository<PushSubscription, Integer> {

	Optional<PushSubscription> findByEndpoint(String endpoint);

	List<PushSubscription> findByUserId(Integer userId);

	@Transactional
	long deleteByEndpointAndUserId(String endpoint, Integer userId);
}
