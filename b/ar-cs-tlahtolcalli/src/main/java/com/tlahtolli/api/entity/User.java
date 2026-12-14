package com.tlahtolli.api.entity;

import jakarta.persistence.*;
import lombok.*;
import java.time.LocalDate;
import java.time.LocalDateTime;

@Data 
@NoArgsConstructor 
@AllArgsConstructor
@Builder
@Entity
@Table(name = "TA_USERS")
public class User {
 
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;
 
    @Column(name = "USERNAME", nullable = false, unique = true, length = 50)
    private String username;
 
    @Column(name = "FULL_NAME", nullable = false, length = 100)
    private String fullName;
 
    @Column(name = "EMAIL", nullable = false, unique = true, length = 150)
    private String email;
 
    @Column(name = "USER_LEVEL")
    @Builder.Default
    private Short userLevel = 1;
 
    @Column(name = "XP")
    @Builder.Default
    private Integer xp = 0;
 
    @Column(name = "TOTAL_XP")
    @Builder.Default
    private Integer totalXp = 0;
 
    @Column(name = "STREAK")
    @Builder.Default
    private Short streak = 0;

    /** Último día (APP_TIMEZONE) con al menos una lección; si no es hoy ni ayer, la racha ya se rompió. */
    @Column(name = "LAST_STUDY_DATE")
    private LocalDate lastStudyDate;

    /** Sube al restablecer la contraseña: los tokens con una versión anterior dejan de valer (cierra sesiones). */
    @Column(name = "TOKEN_VERSION", nullable = false)
    @Builder.Default
    private Integer tokenVersion = 0;

    /** Cuenta suspendida desde el monitor. Solo lectura aquí: se cambia con SQL (AdminReportController). */
    @Column(name = "SUSPENDED_AT", insertable = false, updatable = false)
    private java.time.Instant suspendedAt;
 
    @Column(name = "JOIN_DATE")
    private LocalDate joinDate;
 
    @Column(name = "CURRENT_LANG")
    private Integer currentLang;

    /** null en cuentas creadas con Google que aún no tienen contraseña. */
    @Column(name = "PASSWORD_HASH", length = 255)
    private String passwordHash;

    /** 'user' o 'admin'. Solo se cambia desde la base de datos, nunca desde la API. */
    @Column(name = "ROLE", nullable = false, length = 20)
    @Builder.Default
    private String role = "user";

    /** El correo actual está verificado. */
    @Column(name = "EMAIL_VERIFIED", nullable = false)
    @Builder.Default
    private Boolean emailVerified = false;

    @Column(name = "EMAIL_VERIFIED_AT")
    private LocalDateTime emailVerifiedAt;

    /** Correo nuevo pedido en "editar perfil"; se vuelve el correo de la cuenta al verificarlo. */
    @Column(name = "PENDING_EMAIL", length = 150)
    private String pendingEmail;

    /** Último cambio de nombre de usuario (tiempo de espera entre cambios). */
    @Column(name = "USERNAME_CHANGED_AT")
    private LocalDateTime usernameChangedAt;

    /** Id estable de la cuenta de Google (claim "sub"); null si nunca entró con Google. */
    @Column(name = "GOOGLE_SUB", unique = true, length = 255)
    private String googleSub;

    /** Cuenta creada con Google: debe confirmar o cambiar su usuario generado (sin tiempo de espera). */
    @Column(name = "MUST_PICK_USERNAME", nullable = false)
    @Builder.Default
    private Boolean mustPickUsername = false;

    /** Avisos: recordatorio diario (ReminderJob). */
    @Column(name = "NOTIFY_REMINDER", nullable = false)
    @Builder.Default
    private Boolean notifyReminder = true;

    /** Avisos: alguien te sigue o te pide seguirte (FollowNotifier). */
    @Column(name = "NOTIFY_FOLLOWS", nullable = false)
    @Builder.Default
    private Boolean notifyFollows = true;

    /** Hora del recordatorio (7 a 21, hora local del dispositivo); null = automático (9, 15 y 20 h). */
    @Column(name = "REMIND_HOUR")
    private Short remindHour;

    /** Idioma de la interfaz: es | en (correos y avisos salen en este idioma). */
    @Column(name = "UI_LANG", nullable = false, length = 2)
    @Builder.Default
    private String uiLang = "es";

	public Integer getId() {
		return id;
	}

	public void setId(Integer id) {
		this.id = id;
	}

	public String getUsername() {
		return username;
	}

	public void setUsername(String username) {
		this.username = username;
	}

	public String getFullName() {
		return fullName;
	}

	public void setFullName(String fullName) {
		this.fullName = fullName;
	}

	public String getEmail() {
		return email;
	}

	public void setEmail(String email) {
		this.email = email;
	}

	public Short getUserLevel() {
		return userLevel;
	}

	public void setUserLevel(Short userLevel) {
		this.userLevel = userLevel;
	}

	public Integer getXp() {
		return xp;
	}

	public void setXp(Integer xp) {
		this.xp = xp;
	}

	public Integer getTotalXp() {
		return totalXp;
	}

	public void setTotalXp(Integer totalXp) {
		this.totalXp = totalXp;
	}

	public Short getStreak() {
		return streak;
	}

	public void setStreak(Short streak) {
		this.streak = streak;
	}

	public LocalDate getJoinDate() {
		return joinDate;
	}

	public void setJoinDate(LocalDate joinDate) {
		this.joinDate = joinDate;
	}

	public Integer getCurrentLang() {
		return currentLang;
	}

	public void setCurrentLang(Integer currentLang) {
		this.currentLang = currentLang;
	}

	public String getPasswordHash() {
		return passwordHash;
	}

	public void setPasswordHash(String passwordHash) {
		this.passwordHash = passwordHash;
	}

	public String getRole() {
		return role;
	}

	public void setRole(String role) {
		this.role = role;
	}

	public boolean isAdmin() {
		return "admin".equalsIgnoreCase(role);
	}

	public Boolean getEmailVerified() { return emailVerified; }
	public void setEmailVerified(Boolean v) { this.emailVerified = v; }
	public LocalDateTime getEmailVerifiedAt() { return emailVerifiedAt; }
	public void setEmailVerifiedAt(LocalDateTime v) { this.emailVerifiedAt = v; }
	public String getPendingEmail() { return pendingEmail; }
	public void setPendingEmail(String v) { this.pendingEmail = v; }
	public LocalDateTime getUsernameChangedAt() { return usernameChangedAt; }
	public void setUsernameChangedAt(LocalDateTime v) { this.usernameChangedAt = v; }
	public boolean isEmailVerified() { return Boolean.TRUE.equals(emailVerified); }
	public String getGoogleSub() { return googleSub; }
	public void setGoogleSub(String v) { this.googleSub = v; }
	public Boolean getMustPickUsername() { return mustPickUsername; }
	public void setMustPickUsername(Boolean v) { this.mustPickUsername = v; }
	public boolean isMustPickUsername() { return Boolean.TRUE.equals(mustPickUsername); }
	public boolean hasPassword() { return passwordHash != null && !passwordHash.isBlank(); }
	public boolean isNotifyReminder() { return !Boolean.FALSE.equals(notifyReminder); }
	public void setNotifyReminder(Boolean v) { this.notifyReminder = v; }
	public boolean isNotifyFollows() { return !Boolean.FALSE.equals(notifyFollows); }
	public void setNotifyFollows(Boolean v) { this.notifyFollows = v; }
	public String getUiLang() { return com.tlahtolli.api.util.UiLang.of(uiLang); }
	public void setUiLang(String v) { this.uiLang = com.tlahtolli.api.util.UiLang.of(v); }
	public boolean isEnglish() { return com.tlahtolli.api.util.UiLang.isEn(uiLang); }
	public Short getRemindHour() { return remindHour; }
	public void setRemindHour(Short v) { this.remindHour = v; }
	public LocalDate getLastStudyDate() { return lastStudyDate; }
	public void setLastStudyDate(LocalDate v) { this.lastStudyDate = v; }
	public int getTokenVersion() { return tokenVersion == null ? 0 : tokenVersion; }

	@PrePersist
	void defaultTokenVersion() {
		if (tokenVersion == null) tokenVersion = 0;
	}
	public void setTokenVersion(Integer v) { this.tokenVersion = v; }
	public java.time.Instant getSuspendedAt() { return suspendedAt; }

	/**
	 * Racha vigente: la guardada si el último día de la racha es hoy o ayer; si no, 0.
	 * lastStudyDate es el último día que cuenta en la racha: estudiado o cuidado por un chimalli (ChimalliService).
	 */
	public short currentStreak(LocalDate today) {
		if (streak == null || lastStudyDate == null) return 0;
		return lastStudyDate.isBefore(today.minusDays(1)) ? 0 : streak;
	}
        
}