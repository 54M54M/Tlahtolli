package com.tlahtolli.api.entity;

import java.time.Instant;
import java.time.LocalDate;
import java.time.LocalTime;
import java.time.OffsetDateTime;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

/** Suscripción de Web Push de un navegador o teléfono para el recordatorio diario. */
@Entity
@Table(name = "TA_PUSH_SUBS")
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class PushSubscription {

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	private Integer id;

	@Column(name = "USER_ID", nullable = false)
	private Integer userId;

	@Column(name = "ENDPOINT", nullable = false, unique = true, columnDefinition = "text")
	private String endpoint;

	@Column(name = "P256DH", nullable = false)
	private String p256dh;

	@Column(name = "AUTH_KEY", nullable = false)
	private String authKey;

	@Column(name = "REMIND_AT", nullable = false)
	private LocalTime remindAt;

	@Column(name = "TIME_ZONE", nullable = false)
	private String timeZone;

	@Column(name = "LAST_SENT")
	private LocalDate lastSent;

	/** Idioma de los avisos en este dispositivo (el de la cuenta al suscribirse o al cambiarlo): es | en. */
	@Column(name = "LANG", nullable = false, length = 2)
	@lombok.Builder.Default
	private String lang = "es";

	/** Momento del último recordatorio (hay varios al día). */
	@Column(name = "LAST_SENT_AT")
	private Instant lastSentAt;

	@Column(name = "CREATED_AT", insertable = false, updatable = false)
	private OffsetDateTime createdAt;
}
