# CHANGELOG (Backend)

----- CTUALIXAR CHANGELOG -----

## [4.17.0] - 2026-12-18 - Nivel rápido con vidas

### Added
- Intentos del nivel rápido (`QuickAttemptService`, `QuickLevelController`): `GET` y `POST
  /api/learning/levels/{levelId}/quick/intentos` → `{ remaining, max, exercises, lives }`. El `POST` cuenta el intento
  (máximo 3 por nivel al día, hora de México); sin intentos → 429. Tabla `ta_quick_attempts` (37 tablas).
- Memorama con recompensa (`MemoramaService`, `MemoramaController`): `POST /api/practica/memorama/terminado` →
  `{ tominEarned, tomin, attemptEarned, tominLeft }`. Tomīn (`tomin.memorama`, 2) en los primeros
  `tomin.memorama_por_dia` (3) del día; el primero del día da un intento extra de nivel rápido (cualquier nivel).
  Tabla `ta_practice_days` (38 tablas). Los intentos (`/quick/intentos`) suman el extra y traen `bonusEarned`.
- Tests: `QuickAttemptServiceTest`, `badges` en `PlanServiceTest`.

### Changed
- Nivel rápido: 8 ejercicios (`count` por defecto). Aprobado lo decide el back con aciertos y total: menos de 3 errores y
  al menos 4 aciertos (antes `performance >= 0.8` enviado por el front). Lecciones y palabras solo suman si aprueba.
- EXP del nivel rápido limitada a 100 (`QuickAttemptService.MAX_EXP`).
- Insignias del perfil: `badges` en `/api/marcos` y `/api/marcos/de` (support para siempre a quien dio Support; plus
  mientras esté activa).

## [4.16.0] - 2026-12-14 - Marcos, repaso de errores y apoyo en Ko-fi

### Added
- Planes de apoyo (`PlanService`, `PlanController`): `GET /api/plan`; `POST /api/kofi/webhook` (público, valida
  `KOFI_VERIFICATION_TOKEN`, sin repetir por `message_id`). Donation → support (`plan.support_dias`), Subscription → plus
  (`plan.plus_dias`; «Support…» en el nombre del nivel = support). Se liga por correo; pendientes en
  `GET /api/admin/kofi` y `POST /api/admin/kofi/{messageId}/asignar`.
- Energía según el plan: support recupera cada `plan.support_energia_min` minutos; plus = ilimitada (no baja).
  `EnergyResponse` agrega `recoveryMinutes` y `unlimited`. La recuperación pasiva ya no pierde los minutos sobrantes.
- Plus: `plan.plus_tomin` tomīn al día (al abrir el Tianquiz o `GET /api/plan`, una vez por día).
- Marcos del perfil (`FrameService`, `/api/marcos`): catálogo, elegir y `GET /api/marcos/de?u=` para los
  avatares de las listas. Logros, planes y eventos: cempasúchil en oct–nov (`evento.cempasuchil_lecciones`) y navidad en
  diciembre (`evento.navidad_lecciones`). La compra con tomīn queda lista (`PRICE_KEY`) pero sin marcos a la venta.
- Repaso de errores (`MistakeService`, `/api/repaso/errores`): fallos y aciertos por palabra y lección; repaso con las
  más falladas; `tomin.repaso_errores` una vez al día.
- Tablas `ta_supporters`, `ta_kofi_events`, `ta_user_frames`, `ta_word_mistakes`; columna `ta_users.frame` (36 tablas).
- Ajustes nuevos en el monitor (grupo «Apoyo (Ko-fi) y marcos»).
- Monitor: pestaña «Ko-fi» con los avisos del webhook (los sin asignar primero, con contador en el menú) y
  «Asignar» para ligar a una cuenta los que llegaron con otro correo. `GET /api/admin/kofi` ahora trae `plan` y `pending`.
- Sentry (`sentry-spring-boot-starter-jakarta` + `sentry-logback`), apagado sin `SENTRY_DSN`; solo errores, sin PII.
- Tests: `PlanServiceTest`, `FrameServiceTest`, plus/support en `EnergyServiceTest`.

## [4.15.0] - 2026-12-13 - La app en inglés

### Added
- Idioma de la app por cuenta: `ta_users.ui_lang` (es | en, por defecto es) y `PUT /api/account/lang {lang}`.
  `UserResponse` trae `uiLang`; `POST /api/users` acepta `uiLang` al registrarse. `util/UiLang` normaliza.
- Avisos push en el idioma de cada dispositivo: `ta_push_subs.lang` (se copia de la cuenta al suscribirse y se
  actualiza en todos sus dispositivos al cambiar el idioma). `SocialNotifier` y `FollowNotifier` arman el texto por
  dispositivo. El recordatorio diario lo escribe el service worker (`public/sw-push.js`) con el idioma que le manda la app.
- Correos (`EmailTemplates`) en inglés para cuentas con la app en inglés: verificación, cambio de correo,
  restablecer y cambio de contraseña.
- Tests: `UiLangTest`, `EmailTemplatesLangTest`, textos en inglés en `SocialNotifierTest` y `FollowNotifierTest`.

### Front
- vue-i18n con `src/i18n/locales/{es,en}.json` (~1,000 textos). Selector ES / EN al iniciar sesión o registrarse y en
  Ajustes › Preferencias. Los errores del back se traducen en el front (`src/i18n/backErrors.js`).
- Las lecciones, el aviso de privacidad, los términos y las notas de versión siguen en español (con aviso en inglés).

## [4.14.1] - 2026-12-13 - Sonidos del alfabeto

### Changed
- Glosario: `pronunciation` de cada letra es su sonido (x → sh, hu → w, a' → a + pausa; vocales largas → aa en todos los idiomas) y `hint` una pista
  opcional. Diidxazá (zai) en `pruebas/curso_zai.sql` y maya (yua, vocales largas) en `pruebas/curso_yua.sql`.
- `pruebas/alfabetos_sonidos.sql` (una vez, re-ejecutable): actualiza ambos en una base existente; sustituye a
  `curso_zai_alfabeto.sql`.
- `2.-datos_generales.sql`: el usuario demo se omite si ya existe el usuario o el correo.

## [4.14.0] - 2026-12-12 - Novedades: amigos, rachas juntos y choques de mano

### Added
- Novedades (`controller/NovedadesController`, `service/FriendsService`), siempre con el usuario del token:
  `GET /api/novedades` (solicitudes, invitaciones, rachas, tabla de la semana, novedades), `GET /novedades/invitables`,
  `POST /novedades/rachas`, `POST /novedades/rachas/{id}/aceptar`, `DELETE /novedades/rachas/{id}`,
  `POST /novedades/eventos/{id}/chocar`. Amigos = se siguen entre sí (aceptados los dos).
  - Tabla de la semana: EXP desde el lunes (`ta_lesson_history`), calculada al abrir; se reinicia sola.
  - Rachas con amigos (`ta_friend_streaks`, por invitación): crece cada día que estudian los dos desde que se aceptó,
    calculada al abrir con `ta_study_days` (un día cuidado por chimalli no cuenta).
  - Novedades (`ta_friend_events`): subir de nivel, cumplir un reto de racha o desbloquear un logro; las guarda
    `LessonCompletionFacade` al terminar la lección. Choques de mano (`ta_high_fives`), uno por persona y novedad.
    Lo de más de 7 días se borra al abrir Novedades. Sin tareas programadas.
  - Avisos push (`push/SocialNotifier`): invitación, racha aceptada y «te chocó la mano 🙌»; respetan `notify_follows`.
- `GET /api/profiles/me/notice` cuenta también invitaciones a racha pendientes y choques de mano nuevos.
- «Tu chimalli cuidó tu racha»: `GET /api/tianquiz/cuidado` (días cuidados sin ver) y `POST /api/tianquiz/cuidado/visto`
  (`ta_streak_freezes.seen`; los días cuidados antes de este cambio quedan como vistos).
- Logros «Racha salvada», «Primera compra» (Tianquiz) y «Costal lleno» (500 tomīn ganados, sin contar ajustes) en
  `2.-datos_generales.sql`; se revisan al terminar una lección (`AchievementService`).
- Límites por usuario configurables en el monitor (pestaña Límites): `tianquiz` (compras y repaso) y `social`
  (invitar y chocar).
- Monitor › Tomīn › Cartera de una cuenta: buscar por usuario o correo, saldo y últimos 30 movimientos, y dar o quitar
  tomīn con motivo (`GET /api/admin/tomin/cuentas`, `/cuentas/{id}`, `POST /cuentas/{id}/ajuste`; `ta_tomin_moves.note`).
- Esquema: 32 tablas. `reiniciar_bd.sql` borra las nuevas. Descargar mis datos incluye rachas con amigos y novedades.
- Tests: `FriendsServiceTest`, `SocialNotifierTest`, ajustes en `AdminTominControllerTest` y `ProfileServiceTest`.

## [4.13.0] - 2026-12-11 - Tomīn, chimalli, Tianquiz y avisos por tipo

### Added
- Tomīn (`service/TominService`): moneda que solo se gana jugando. Al terminar una lección (+5, repaso +2), nivel
  rápido (+5), sin errores (+3) y retos de racha (3→10 … 1000→300; luego cada 1000 días). Se paga en la misma
  transacción que la lección; `POST /user-progress/complete` devuelve `tomin { earned, balance, items }`.
  Los retos se pagan una vez por racha (`ref` única por usuario: `reto-<días>-<inicio de la racha>`).
- Chimalli (`service/ChimalliService`): protector de racha, máximo 2, uno gratis cada lunes. Sin tareas programadas:
  la recarga se aplica al leer la cartera o al usarse; el uso, al abrir la app (`GET /users/{id}` del propio usuario)
  o al terminar una lección: si entre el último día de la racha y hoy hay días sin estudiar y alcanzan, cada uno cuida
  un día (`ta_streak_freezes`) y la racha sigue, sin sumar: con 3 días y un día cuidado, sigue en 3 (tampoco cuentan en
  días estudiados ni en la mejor racha por idioma). `last_study_date` pasa a ser el último día que cuenta en la racha
  (estudiado o cuidado). `mantenimiento/recalcular_progreso.sql` también los toma en cuenta.
- Tomīn por subir de nivel (+10 por nivel ganado, una vez por nivel: `ref nivel-N`) y por logros desbloqueados
  (10 % de su EXP, una vez por logro e idioma). Los paga `LessonCompletionFacade` después de la lección y sus logros, y
  se suman al desglose del costal (`TominService.rewardProgress`). Ajustes `tomin.nivel` y `tomin.logro_porcentaje`.
- Tianquiz (`controller/TianquizController`, `service/TianquizService`): `GET /api/tianquiz` (saldo, chimalli,
  precios, premios), `POST /api/tianquiz/comprar` (`chimalli` 30 · `energia1` 10 · `energia3` 25) y
  `POST /api/tianquiz/repaso` (repaso rápido: +2 de energía, hasta 3 al día).
- Premios y precios en `ct_settings` (sin desplegar), con claves, valores por defecto y rangos en `TominSettings`:
  `tomin.leccion`, `tomin.repaso_leccion`, `tomin.sin_errores`, `tomin.nivel_rapido`, `tomin.reto.<días>`,
  `tianquiz.chimalli`, `tianquiz.energia1`, `tianquiz.energia3`, `tianquiz.repaso_diario`, `tianquiz.repaso_energia`.
- Monitor: pestaña Tomīn (`GET/PUT /api/admin/tomin`, `AdminTominController`) para editar premios y precios, con
  resumen de tomīn en circulación, chimalli guardados y lo ganado y gastado en 30 días.
- `EnergyService.add` / `isFull`; `EnergyResponse.nextPointSeconds` (segundos para el siguiente punto, calculados en
  el servidor porque `last_update` está en UTC en Render).
- Avisos por tipo y hora: `ta_users.notify_reminder`, `notify_follows`, `remind_hour` (7–21; null = automático).
  `GET/PUT /api/push/prefs`. `ReminderJob`: sin recordatorio no manda; con hora elegida, uno solo a esa hora; los
  dueños de las suscripciones se leen en una sola consulta por vuelta. `ProfileService.follow` no avisa si apagó los
  avisos de seguidores.
- `GET /api/streak/days` devuelve también `frozen` (días que cuidó un chimalli).
- Esquema: `ta_user_wallet`, `ta_tomin_moves`, `ta_streak_freezes` (29 tablas) y columnas nuevas en `ta_users`;
  `reiniciar_bd.sql` las borra. Descargar mis datos incluye tomīn, sus movimientos, días cuidados y avisos.
- Tests: `TominServiceTest`, `ChimalliServiceTest`, `StudyStreakRunTest`, `EnergyResponseTest`,
  `AdminTominControllerTest`, hora elegida en `ReminderJobTest` y avisos de seguidores apagados en `ProfileServiceTest`.

### Changed
- Monitor separado: `templates/index.html` solo con el HTML (≈950 líneas, antes ≈3000); estilos en
  `static/monitor/assets/monitor.css` y JavaScript por secciones en `static/monitor/assets/js/` (base, metricas,
  resumen, usuarios, comunidad, limites, tomin, contenido y app, que va al final).

## [4.12.0] - 2026-12-09 - Avisos de seguidores y personajes

### Added
- Avisos push de seguidores (`push/FollowNotifier`): «X empezó a seguirte» (perfil público) o «X quiere seguirte»
  (privado). El primero sale al momento; quien siga en los 10 min siguientes se junta en el mismo aviso, que se
  actualiza como mucho cada 2 min («X y 2 más…»); nunca entre 22:00 y 7:00 en la zona del
  teléfono (sale a las 7:00 si el servidor sigue despierto); una sola vez cada 24 h por persona; si deja de seguir,
  lo bloquean o lo quitan antes de que salga, se quita del aviso. Todo en memoria: la revisión (cada 30 s) no
  consulta la base.
- Contenido cifrado en Web Push (`push/WebPushCrypto`, RFC 8291 `aes128gcm`, solo JDK) y
  `WebPushService.send(endpoint, p256dh, auth, topic, json, ttl)`. El recordatorio sigue sin contenido.
- Zapoteco del Istmo, nivel 2 «Tu familia» (6 unidades, 94 palabras y frases, 36 ejercicios) en `pruebas/curso_zai.sql`,
  con el contenido del hablante, y `pruebas/curso_zai_nivel2.sql` para agregarlo a una base que ya tiene el nivel 1
  (desbloquea la unidad 1 del nivel 2 a quien ya terminó el nivel 1).
- `mantenimiento/personajes_ejercicios.sql`: reparte los 7 personajes (con Aquetzalli y Yohualli) en los ejercicios
  que ya existen, por idioma y en orden de carga.
- Tests: `WebPushCryptoTest` (vector del apéndice A del RFC 8291 e ida y vuelta), `FollowNotifierTest` y avisos en
  `ProfileServiceTest`.
- Reportes con Reply-To: el correo de quien reporta (`EmailSender.send(..., replyTo)`, `replyTo` en Brevo). «Responder»
  en Gmail le escribe directo al usuario. Si no se encuentra el correo, el reporte sale sin él.
- `doc/gmail/borradores`: Apps Script que deja en Borradores de Gmail la respuesta con plantilla (banner de Toch y datos
  del reporte) para Revisar, Reportar y Proponer; no envía nada ni consulta la base. Banners en el front (`public/mail/`).

### Fixed
- Reportes: muestran el usuario actual de quien reporta (antes, el del token: el que tenía al iniciar sesión, p. ej.
  el que pone Google antes de elegir uno). `GET /users/by-username` compara por id por la misma razón.

### Changed
- Scripts de cursos (`3.-curso_nhn`, `4.-curso_hus`, `pruebas/curso_yua`, `pruebas/curso_zai`): personajes de los
  ejercicios en rotación de 7 (citlali, coltzin, neza, tonatiuh, xochitl, aquetzalli, yohualli).

## [4.11.0] - 2026-12-08 - Limpieza y límites de cuenta

### Added
- Límites de cuenta por IP configurables desde la pestaña Límites del monitor: inicio de sesión, nueva contraseña,
  registro, correo de recuperación, Google y confirmar correo. Máximo, ventana y tiempo de bloqueo
  (`ct_settings`: `auth.<nombre>.max`, `.window_min`, `.lock_min`); se ven las IP bloqueadas y «Reiniciar contadores
  ahora» también las desbloquea. Una IP bloqueada se responde sin leer ajustes ni consultar la base.
- Tests: valores del monitor, bloqueo sin consultas y reinicio en `AuthRateLimitFilterTest`; límites de cuenta en
  `AdminLimitsControllerTest`.

### Changed
- `AuthRateLimitFilter`: al llegar al máximo bloquea la IP el tiempo configurado (antes, hasta que vencía el intento
  más antiguo). Valores por defecto iguales a los de antes.
- Logs con `info`, `warn` y `error` según el caso: límite alcanzado, ajustes no leídos y sección omitida en la
  exportación pasan a `warn`; reporte no guardado pasa a `error`.
- `@Builder.Default` en los campos con valor inicial de las entidades (sin avisos de Lombok; los objetos creados con
  `builder()` ya traen esos valores).
- `spring.jpa.open-in-view=false`: las entidades no tienen relaciones perezosas.

## [4.10.0] - 2026-12-05 - Sugerencias, reportes y límites

### Added
- `GET /api/profiles/me/suggestions?offset=`: personas que quizá conozcas, de 10 en 10 (`{ items, hasMore }`). Quien te
  sigue, amigos de amigos ordenados por cuántos de tus seguidos lo siguen (solo listas de perfiles públicos) y, de
  relleno, quien estudia tu mismo idioma y estudió en los últimos 30 días. Nunca tú, seguidos, solicitudes, bloqueos
  ni suspendidos. Las filas de usuario traen `isPublic`.
- Puntito rojo: `GET /api/profiles/me/notice` (`requests`, `newFollowers`, `total` desde `ta_users.social_seen_at`) y
  `POST /api/profiles/me/notice/seen`.
- Reportes guardados en `ta_reports` (además del correo). Monitor: pestaña Reportes (`GET /api/admin/reports`,
  `PUT /api/admin/reports/{id}`) con accesos a Acceso y Suspender.
- Suspender cuentas: `ta_users.suspended_at`, `POST /api/admin/users/{id}/suspend`. No inicia sesión (403), se cierran
  sus sesiones (versión -1 en `SessionVersions`), se borran sus recordatorios y deja de aparecer en perfiles, listas,
  búsquedas y sugerencias.
- Límites de uso configurables (`ct_settings`, `AppSettings`, `RateLimits`): búsquedas, seguimientos, reportes y
  descargas de datos. Máximo, ventana y reinicio periódico de contadores desde la pestaña Límites
  (`/api/admin/limits`), sin reiniciar el servicio.
- Mis cursos: `GET /api/account/courses` (idioma actual primero y los que ya empezó) y
  `DELETE /api/account/courses/{languageId}`, que borra el avance de ese idioma (historial, unidades, días estudiados y
  estadísticas). No permite quitar el idioma actual y siempre deja al menos uno (`UserCoursesService`).
- `GET /api/account/export`: «Descargar mis datos» en JSON (sin contraseña, tokens ni llaves de avisos).
- Tests: `ProfileServiceTest` (seguir, bloquear, buscar, sugerencias, avisos), `RateLimitsTest`, `AppSettingsTest`,
  `DataExportServiceTest`, `AdminLimitsControllerTest` y reportes guardados en `ReportServiceTest` (`support/FakeJdbc`).

### Changed
- `RateLimits.tick` (cada minuto) ya no consulta `ct_settings`: usa el valor en memoria (`AppSettings.getCachedInt`).
  Con una consulta por minuto Neon nunca se suspendía.
- Seguir ya no cuenta en la base los seguimientos de la última hora: usa `RateLimits` («follow»).

## [4.9.0] - 2026-12-03 - Perfiles y seguidores

### Added
- `ta_follows` (seguir; `pending` mientras un perfil privado no acepta), `ta_users.profile_public` y `ct_credits.user_id`
  (insignia de colaborador). `1.-esquema.sql` los agrega también en bases existentes.
- `/api/profiles`: `GET /me`, `PUT /me/privacy`, `GET /me/requests`, `POST /me/requests/{u}` (aceptar),
  `DELETE /me/followers/{u}` (rechazar o quitar), `GET /{u}`, `POST|DELETE /{u}/follow`, `GET /{u}/followers|following`.
  Nunca devuelve nombre completo ni correo; los cursos en pruebas solo a quien puede verlos; máx. 60 seguimientos por hora.
- `GET /api/credits` devuelve el usuario ligado; el monitor liga un crédito a una cuenta por nombre de usuario.
- Bloquear: `ta_blocks`, `POST|DELETE /api/profiles/{u}/block`, `GET /api/profiles/me/blocks`. Bloquear borra el
  seguimiento en ambos sentidos; quien te bloqueó recibe 404 en tu perfil y no te ve en listas ni búsquedas.
- Reportar perfil: `POST /api/profiles/{u}/report` (motivos + comentario) llega por correo como
  `[Reportar] Perfil · @usuario`; mismo límite por hora que los reportes de ejercicios.
- Buscar: `GET /api/profiles?q=` por usuario que empieza con el texto (mín. 3 letras, 20 resultados, 30 búsquedas
  por minuto); índice `idx_users_username_lower`.
- Catálogo de usuarios no permitidos `ct_blocked_words` (`exact` por palabra o `contains`) y `UsernamePolicy`: ignora
  acentos, mayúsculas, números/símbolos tipo leet y letras repetidas. Registro, cambio de usuario y Google responden
  «Ese usuario ya está ocupado». Semilla en `mantenimiento/palabras_bloqueadas.sql`; caché de 5 min.
- Perfil: `courses` incluye el idioma seleccionado (`current_lang`) aunque no tenga lecciones, primero, y después los
  idiomas con avance.
- Monitor: pestaña «Palabras bloqueadas» (`/api/admin/blocked-words`, con los usuarios existentes que ya no
  pasarían el filtro) y, en Usuarios → Acceso, renombrar al usuario y ver seguidores, seguidos y bloqueos.

## [4.8.0] - 2026-12-01 - Semana de la racha

### Added
- Monitor: rol (user/tester/admin), correo verificado y cursos en pruebas de cada usuario (Usuarios → Acceso,
  `GET/PUT /api/admin/users/{id}/access`; al cambiar el rol se cierran sus sesiones); pestaña Créditos
  (`/api/admin/credits`, también los ocultos) y pestaña Recordatorios (`/api/admin/push`: ver, probar y quitar).
- `GET /api/streak/days?days=14`: días estudiados recientes del usuario (cualquier idioma, máx. 62) para la semana de la
  racha; los que no son de la racha actual se ven con el fuego apagado.
- `POST /api/push/status`: si el dispositivo tiene el recordatorio activo con esta cuenta.
- Créditos de los cursos: tabla `ct_credits` (solo se muestra con `consent = true`), `GET /api/credits` público con la
  misma visibilidad que los cursos y `mantenimiento/creditos.sql`.

### Changed
- Recordatorio: hasta 3 avisos al día (9:00, 15:00 y 20:00 locales) mientras no se haya estudiado en ningún idioma;
  nunca antes de 7:00 ni después de 22:00 y al menos 2 h entre avisos. Nueva columna `ta_push_subs.last_sent_at`.

## [4.7.0] - 2026-12-01 - Recordatorio diario

### Added
- Recordatorio diario con Web Push: `ta_push_subs`, `/api/push` (`key`, `subscribe`, `unsubscribe`, `test`),
  `ReminderJob` cada 10 min y firma VAPID con el JDK (`VapidSigner`, sin librerías). Variables `VAPID_PUBLIC_KEY`,
  `VAPID_PRIVATE_KEY`, `VAPID_SUBJECT`; sin llaves queda desactivado.

### Fixed
- Logro «Estudiante comprometido»: las lecciones normales no sumaban minutos (solo el nivel rápido). Ahora cuentan
  todas, también los repasos, con tope de 20 min por lección (60 en nivel rápido). `recalcular_progreso.sql` rellena
  `total_mins` con el historial.

## [4.6.2] - 2026-11-24 - Desglose de palabras

### Changed
- Scripts SQL consolidados (`sql_postgres/`): `1.-esquema.sql` (estructura completa, re-ejecutable), `2.-datos_generales.sql`,
  `3.-curso_nhn.sql`, `4.-curso_hus.sql`, `pruebas/` y `mantenimiento/`. Sustituyen a los scripts numerados 1–16.
- `chk_users_role` acepta `tester` (antes la base solo aceptaba `user` y `admin`).
- Desglose en todas las palabras de nhn (195) y hus (175). Cursos yua (213 palabras) y zai (219) ampliados a 6 niveles,
  36 unidades y 216 ejercicios cada uno, con desglose; siguen en pruebas.

### Fixed
- Nivel del perfil calculado con la XP total al leer (antes la barra podía quedar llena, p. ej. 540/540, sin subir de nivel).
- XP por nivel se calcula al arrancar; antes el perfil usaba el respaldo (540) hasta que alguien terminaba una lección.

### Added
- Límite de intentos por IP en login, registro y contraseña (`AuthRateLimitFilter`): responde 429 con `Retry-After`.
- Cursos en pruebas asignados por tester (`ta_user_course_access`): un tester con asignaciones solo ve esos cursos en pruebas
  en el front de desarrollo (p. ej. un hablante revisando su curso); sin asignaciones ve todos. Los publicados, siempre.
- `POST /api/reports`: «Reportar un problema» en un ejercicio. Se envía por correo a `REPORT_EMAIL`
  (por defecto contacto.tlahtolcalli@gmail.com), en segundo plano; 10 por hora por usuario.
- `ct_vocabulary.breakdown` (script `16.-Desglose_Palabras.sql`): desglose de la palabra para la pista
  (`"no- = mi; tōka = nombre"`). `GET /api/learning/units/{id}/vocabulary` lo incluye cuando existe.

### Fixed
- Al repasar una unidad, la siguiente ya completada volvía a marcarse como actual (`is_current`). `unlockNextUnit` y el
  desbloqueo de nivel solo la marcan si no está completada; el script 16 limpia los registros existentes.

## [4.6.0] - 2026-11-24 - Armar frases

### Added
- Tipo de ejercicio `word-bank` (armar la frase con fichas): `correct_ans` = respuestas aceptadas (JSON o texto),
  `options` = fichas (JSON, opcional: si no hay, se arman con la respuesta + 3 palabras del vocabulario).
  La API lo entrega como `accepted` y `tiles`. Disponible en el monitor (Ejercicios → Tipo).

## [4.5.0] - 2026-11-22 - Racha y cierre de sesiones

### Added
- Racha de días: `ta_study_days` (script `13.-Racha_Dias_Estudio.sql`) y `StudyStreakService`. Cada lección o nivel
  rápido marca el día (en `APP_TIMEZONE`) y recalcula `ta_users.streak` + `last_study_date` (días seguidos en cualquier
  idioma) y, por idioma, `days_studied` y `best_streak`. `UserResponse` trae `streak` vigente (0 si el último día no es
  hoy ni ayer), `lastStudyDate` y `studiedToday`. Los logros de racha de 7 y 30 días ya pueden desbloquearse.
- Cierre de sesiones al restablecer la contraseña: `ta_users.token_version` (script `14.-Cerrar_Sesiones.sql`), claim
  `tv` en el JWT y `SessionVersions` (caché de 10 min) en `JwtAuthFilter`. El correo de aviso lo menciona.
- Nivel del usuario: `UserLevelService` actualiza `ta_users.user_level` cada vez que se gana XP (lecciones, niveles
  rápidos, logros). XP por nivel = suma de los puntos de los ejercicios de un nivel del curso (promedio de los cursos
  publicados, hoy ≈ 36 × 15 = 540), con caché de 1 h; el nivel nunca baja. `UserResponse` y el login traen
  `xpInLevel` y `xpToNextLevel` para la barra del perfil. Script `15.-Nivel_Usuario.sql` recalcula los niveles.
- `util/AppTime`: zona horaria única de la app (día de lecciones, racha, fecha de alta y de logros).

### Fixed
- `days_studied` sumaba 1 por lección; ahora son días distintos.
- Repetir una lección ya completada también cuenta para la racha del día.

## [4.4.1] - 2026-11-22 - Neon puede dormir

### Changed
- Pool de conexiones (`SQLConfig`): `minimumIdle` 0 (antes 1), conexiones inactivas se cierran al minuto (antes 5),
  sin keepalive. Neon se apaga 5 min después de la última consulta aunque el back siga despierto (UptimeRobot).
  Configurable: `DB_MIN_IDLE`, `DB_IDLE_TIMEOUT_MS`. Antes la base estaba encendida 24/7 (~6 CU-h al día).
- Monitor: el health check (cada 60 s) solo corre con la pestaña/app a la vista.

### Added
- `GET /api/admin/neon-usage` (`NeonUsageService`): CU-h del mes, ritmo por día, proyección y fecha en que se acabarían,
  leído de la API de Neon (no despierta la base; caché de 5 min). Tarjeta "Consumo de Neon" en el Overview del monitor,
  en ámbar desde 70 % y rojo desde 90 %. Variables: `NEON_API_KEY`, `NEON_PROJECT_ID`, `NEON_CU_HOURS_LIMIT` (100).

## [4.4.0] - 2026-11-22 - Sin conexión

### Added
- `ta_sync_ops` (script `12.-Sincronizacion_Sin_Conexion.sql`) y `SyncOpService`: cada envío hecho sin conexión trae un
  `clientId` (UUID); si llega dos veces, el segundo se ignora. Si aplicarlo falla, se libera para el reintento.
- `POST /api/energy/user/{userId}/sync` (`{ clientId, answers: [bool…] }`): respuestas contestadas sin conexión,
  aplicadas en orden con las mismas reglas que `consume`. Solo el propio usuario o admin.
- `CompleteLessonRequest.clientId` y `completedAt` (opcionales; el front viejo sigue funcionando).

### Changed
- El día de una lección (`ta_lesson_history.completed_at`, `ta_user_progress.completed_at`) es el de `completedAt`
  en `APP_TIMEZONE` (por defecto `America/Mexico_City`), acotado a los últimos 7 días y nunca en el futuro.
  Antes era `LocalDate.now()` del servidor (UTC en Render: de 6 pm en adelante contaba como el día siguiente).
- Monitor: las URLs del ícono llevan `?v=<huella>`; al cambiar `icon.png` Chrome/Android ya no reutilizan el viejo.
  Ícono también `maskable`; manifest sin caché.

## [4.2.0] - 2026-11-21 - Olvidé mi contraseña

### Added
- `PasswordResetService`: `POST /api/auth/password/forgot` (usuario o correo; responde lo mismo exista o no la cuenta)
  y `POST /api/auth/password/reset` (token del correo + contraseña nueva). Token de 32 bytes, solo su hash SHA-256,
  un uso, 1 hora; 1 envío por minuto y 5 por hora por cuenta. Al restablecer, el correo queda verificado y se avisa por correo.
- `ta_email_tokens.purpose = 'reset'` — script `11.-Restablecer_Contrasena.sql`.

### Changed
- La verificación de correo ya no invalida los enlaces de restablecer (y al revés); un enlace de contraseña no verifica correos.
- Registro con usuario o correo existente: mensajes en español que sugieren recuperar la contraseña.

## [4.1.0] - 2026-11-19 - Cursos en pruebas

### Added
- `ct_languages.status` (`draft` | `published`) — script `8.-Estado_Cursos.sql`.
- `CourseAccess`: un curso `draft` solo es visible con el encabezado `X-Tlahtolcalli-Env: dev` y rol `tester`/`admin`.
  Filtra `/api/languages` y responde 404 en niveles, unidades, ejercicios, vocabulario, nivel rápido,
  completar lección, registro y cambio de idioma.

- Monitor → Idiomas: columnas Contenido y Estado, botón Publicar / A pruebas (`GET /api/admin/courses`, `PUT /api/admin/courses/{id}/status`).
  El monitor manda `X-Tlahtolcalli-Env: monitor` y, como admin, ve también los cursos en pruebas.

### Changed
- CORS: solo los orígenes de `CORS_ORIGINS` (por defecto prod y `dev-tlahtolcalli`) y localhost; antes `*`.
- Incluye la validación de niveles/lecciones bloqueados de 4.0.1 (`LearningService`, `LessonCompletionFacade`).

## [0.0.4] - 2026-03-15 - Correcciones de Compilación

### Fixed

- **Exercise.java**
  - Agregados campos `CORRECT_ANS` y `OPTIONS` faltantes en la entidad
  - Manejo de respuestas y opciones en formato JSON desde la base de datos

- **LessonHistory.java**
  - Agregado campo `LESSON_ID` que faltaba en la entidad

- **ProgressService.java, AchievementService.java, EnergyService.java**
  - Reemplazado `.builder()` por `new` + setters para compatibilidad con Lombok
  - Eliminada dependencia circular en `UserService`

### Changed

- **LearningService.java**
  - Lógica de prioridad para opciones y respuestas correctas
  - Deserialización de JSON con `ObjectMapper`

## [0.0.3] - 2026-03-15 - Capa de Servicios

### Added

- **Nuevas Entidades JPA**
  - `UserProgress.java`: estado de progreso (locked/completed/current) por usuario y unidad
  - `UserEnergy.java`: sistema de energía del usuario
  - `UserAchievement.java`: relación usuario-logro con fecha de desbloqueo
  - `WritingSystem.java`: sistemas de escritura para cada idioma
  - `UnitVocab.java`: relación de vocabulario por unidad

- **Repositories**
  - `UserProgressRepository`, `UserEnergyRepository`, `UserAchievementRepository`
  - `WritingSystemRepository`, `UnitVocabRepository`
  - Métodos extendidos en repositorios existentes para filtros y búsquedas

- **Services (Capa de Negocio)**
  - `EnergyService`: inicialización y consumo de energía
  - `ProgressService`: actualización de progreso con transacciones
  - `AchievementService`: verificación y desbloqueo de logros
  - `UserService`: CRUD de usuarios con validación
  - `LearningService`: datos enriquecidos para el frontend

- **Controllers**
  - `EnergyController`, `LearningController`, `UserProgressController`, `UserAchievementController`
  - Controllers actualizados con filtros y nuevos endpoints

### Changed

- Arquitectura refactorizada: controllers → services → repositories
- Operaciones transaccionales para múltiples tablas con `@Transactional`

## [0.0.2] - 2026-03-15 - Sistemas Completos de Ejercicios

### Added

- **ExerciseController.java**
  - Controlador REST que maneja todas las operaciones de ejercicios
  - Puedes obtener todos los ejercicios o buscar por tipo específico
  - Acceso rápido al conteo total de ejercicios disponibles
  - Creación, actualización y eliminación de ejercicios sin complicaciones
  - Protección de datos: al actualizar un ejercicio, preservamos la unidad a la que pertenece

- **Exercise.java**
  - Modelo que representa cada ejercicio en la plataforma
  - Almacena desde la pregunta hasta la explicación de la respuesta
  - Include información de dificultad y puntos para gamificación
  - Vinculación con lecciones y unidades para mejor organización

- **Tlahtolli_Database_Script**
  - Base de datos lista para gestionar todos los ejercicios
  - Tabla EXERCISES con toda la estructura necesaria
  - Vinculación segura con las unidades de aprendizaje

## [0.0.1] - 2026-01-31 - Componentes Base y Estructura Inicial

### Added

- **ApiTlahtolliAdminDasboardApplication.java**
  - Clase principal de Spring Boot para inicialización de la aplicación
  - Configuración básica de la aplicación

- **Configuración CORS**
  - CorsConfig.java para manejo de solicitudes cross-origin
  - Configuración de orígenes, métodos y headers permitidos

- **Controladores REST**
  - UserController.java: CRUD completo para gestión de usuarios
  - AchievementController.java: Endpoints para logros
  - ExerciseController.java: Gestión de ejercicios
  - LanguageController.java: Administración de idiomas
  - LessonController.java: Control de lecciones
  - LessonHistoryController.java: Historial de lecciones
  - LevelController.java: Niveles de aprendizaje
  - UnitController.java: Unidades de contenido
  - UserStatsController.java: Estadísticas de usuario
  - VocabularyController.java: Vocabulario

- **Entidades JPA**
  - User.java: Modelo de usuario con campos de perfil y progreso
  - Achievement.java: Logros del sistema
  - Exercise.java: Ejercicios de aprendizaje
  - Language.java: Idiomas disponibles
  - Lesson.java: Lecciones
  - LessonHistory.java: Registro histórico
  - Level.java: Niveles
  - Unit.java: Unidades
  - UserStats.java: Estadísticas
  - Vocabulary.java: Vocabulario

- **Repositorios JPA**
  - Interfaces de repositorio para todas las entidades
  - Métodos de consulta básicos y personalizados

- **Configuración de Base de Datos**
  - application.yml con configuración Oracle
  - application.properties para propiedades básicas
  - Script de base de datos en static/Tlahtolli_Database_Script

- **Template Thymeleaf**
  - tlahtolli-dashboard.html para interfaz administrativa

### Changed

- **Dependencias Maven**
  - Spring Boot 3.5.11 con Java 21
  - Oracle JDBC para conectividad de base de datos
  - Lombok para reducción de código boilerplate
  - H2 para pruebas

### Fixed

- Configuración inicial de JPA con dialecto Oracle
- Puerto del servidor configurado en 7575
- CORS habilitado para desarrollo

---

**Nota de versionado**:  
Se sigue el formato `MAYOR.MENOR.PARCHE` donde:

- **MAYOR**: Cambios incompatibles con versiones anteriores
- **MENOR**: Nuevas funcionalidades compatibles
- **PARCHE**: Correcciones de errores