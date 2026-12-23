# Manual de despliegue — Tlahtolli (desde cero)

Asume que ya tienes el repo en GitHub con `/f` (front), `/b` (back) y `/db` (scripts SQL).

Hay tres ambientes separados (local, dev y prod), cada uno con su base, su back y su front: ver la
[sección 5](#5-ambientes-local-dev-y-prod). Las secciones 1 a 3 sirven para montar cualquiera de los dos en la nube.

---

## 1. Base de datos — Neon (PostgreSQL)

1. Entra a [console.neon.tech](https://console.neon.tech) y crea un proyecto nuevo.
    - Región recomendada: **AWS US East 2 (Ohio)** — misma región que usarás en Render.
    - Servicios: deja solo **Postgres database** activado.
2. Una vez creado, ve a **Connect → Connection string**.
    - **Apaga el toggle "Connection pooling"** — para JPA/Hibernate necesitas la conexión directa, no la del pooler (evita conflictos con el pool de HikariCP del lado de la app).
    - Selecciona **Java** en el dropdown de formato para que te arme el JDBC URL completo.
    - Copia el string — lo necesitas para el paso 3.
3. Abre el **SQL Editor** del proyecto en Neon y corre los scripts de `sql_postgres/` en este orden
   (detalle y scripts de mantenimiento en `sql_postgres/LEEME.md`):
    1. `1.-esquema.sql` (todas las tablas, llaves e índices)
    2. `2.-datos_generales.sql` (usuario demo, logros, energía)
    3. `3.-curso_nhn.sql`
    4. `4.-curso_hus.sql`
    5. Opcional: `pruebas/curso_yua.sql`, `pruebas/curso_zai.sql` (cursos en pruebas)

---

## 2. Backend — Render (Docker + Spring Boot)

1. En tu repo, agrega un `Dockerfile` en la **raíz de la carpeta del backend** (`/b/<nombre-proyecto>/Dockerfile`, junto al `pom.xml` — no en subcarpetas, o Render no lo encuentra):

```dockerfile
# ============ Build stage ============
FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /app
COPY pom.xml .
COPY src ./src
RUN mvn clean package -DskipTests

# ============ Runtime stage ============
FROM eclipse-temurin:21-jre-alpine
EXPOSE 8080
ENV JAVA_OPTS="-Djava.io.tmpdir=/tmp"
WORKDIR /opt
RUN mkdir -p /tmp && chmod -R 777 /tmp
COPY --from=build /app/target/<artifactId>-<version>.jar /opt/app.jar
ENTRYPOINT ["java", "-Djava.awt.headless=true", "-jar", "/opt/app.jar"]
```
Ajusta el nombre del jar al patrón real de tu `pom.xml` (`artifactId-version.jar`).

2. Configura tu backend para leer la conexión desde **variables de entorno** (no hardcodeado) — ejemplo con `application.properties`:
```properties
spring.datasource.url=${DB_URL}
spring.datasource.username=${DB_USERNAME}
spring.datasource.password=${DB_PASSWORD}
spring.datasource.driver-class-name=org.postgresql.Driver
```

3. En [dashboard.render.com](https://dashboard.render.com):
    - **New → Web Service** → conecta el repo de GitHub.
    - **Language**: `Docker` (Render no tiene runtime nativo para Java).
    - **Root Directory**: ruta a la carpeta del backend (ej. `b/ar-cs-tlahtolcalli`).
    - **Region**: Ohio (misma que Neon).
    - **Instance Type**: **Free**.
    - **Environment Variables**:
        - `DB_URL` = tu JDBC URL directo de Neon (con `sslmode=require&channelBinding=require`)
        - `DB_USERNAME` = tu usuario de Neon
        - `DB_PASSWORD` = tu password de Neon
    - **Create Web Service**.
4. Ve al log del deploy. Si todo sale bien, verás `Your service is live 🎉` con una URL tipo `https://<tu-servicio>.onrender.com`.
5. Configura CORS en el backend para aceptar tu dominio de Netlify (en tu `CorsConfig.java`, agrega el dominio real, no dejes solo wildcards mezclados con listas específicas).

**Nota sobre el free tier de Render:** el servicio se "duerme" tras 15 min sin tráfico; el primer request después de inactividad tarda ~30-60s (cold start). No requiere Docker Desktop local — Render construye la imagen en la nube a partir del `Dockerfile` en tu repo.

---

## 3. Frontend — Netlify

1. El front vive en `f/mm-ui-tlahtolcalli` (como el back en `b/ar-cs-tlahtolcalli`). Su `netlify.toml`:
```toml
[build]
  command = "npm run build"
  publish = "dist"
  base = "f/mm-ui-tlahtolcalli"

[[redirects]]
  from = "/*"
  to = "/spa.html"
  status = 200
```
   En Netlify (**Project configuration → Developer settings → Build settings**), en prod y en dev:
   **Base directory** = `f/mm-ui-tlahtolcalli`, **Package directory** vacío, **Publish directory** vacío o
   `f/mm-ui-tlahtolcalli/dist`. Netlify lee el `netlify.toml` de la Base directory: si la base apunta a otra
   carpeta, no lo encuentra.
2. En tu código, apunta las llamadas API a una variable de entorno con fallback:
```javascript
const BASE_URL = import.meta.env.VITE_API_URL ?? 'https://<tu-backend>.onrender.com/api'
```
3. En Netlify:
    - **New site from Git** → selecciona el repo.
    - **Site configuration → Environment variables** → agrega:
        - `VITE_API_URL` = `https://<tu-backend>.onrender.com/api` (**no olvides el `/api` al final**)
    - **Site configuration → Build & deploy → Continuous deployment → Branches and deploy contexts** → confirma que la **Production branch** sea la correcta (main, o la rama donde vive el código final).
    - Dale **Save**, y luego **Deploys → Trigger deploy → Deploy site** para forzar un build fresco (las env vars de Vite se inyectan en build time, no basta con redeploy sin rebuild).

---

## 4. Verificación end-to-end

1. Abre tu sitio de Netlify → deberías poder hacer login/consultar datos sin errores de red.
2. Si ves errores de **CORS** en consola: primero revisa el status code real en la pestaña Network — casi siempre es un 404 por una ruta mal armada (falta `/api`, endpoint no existe), no un bloqueo real de CORS. Spring solo agrega headers CORS a las rutas que coincidan con el mapping configurado (`/api/**`), así que una petición fuera de ese prefijo parece "bloqueada por CORS" aunque el problema real sea la URL.
3. Si quieres una vista rápida de diagnóstico sin el front, puedes tener un endpoint tipo `/db-check` (Thymeleaf o JSON) que haga un `SELECT` simple para confirmar Render↔Neon sin depender del frontend.

---

## 5. Ambientes: local, dev y prod

Cada ambiente tiene su propia base, su propio back y su propio front. Nada se comparte.
Los cambios siempre van en orden **local → dev → prod**.

```
local   PostgreSQL local (tlahtolcalli) ──> back localhost:7575 ──────────────> front localhost:5173
dev     Neon dev-tlahtolcalli ──────────> Render ar-cs-dev-tlahtolcalli ─────> Netlify dev-tlahtolcalli
prod    Neon tlahtolcalli ──────────────> Render ar-cs-tlahtolcalli ─────────> Netlify tlahtolcalli
```

| | Local | Dev | Prod |
|---|---|---|---|
| Base | PostgreSQL en `localhost:5432`, base `tlahtolcalli` | Neon, proyecto `dev-tlahtolcalli` | Neon, proyecto `tlahtolcalli` |
| Back | `localhost:7575` | Render, workspace `dev-tlahtolcalli`, servicio `ar-cs-dev-tlahtolcalli` (`https://ar-cs-dev-tlahtolcalli.onrender.com`) | Render, workspace `tlahtolcalli`, servicio `ar-cs-tlahtolcalli` (`https://ar-cs-tlahtolcalli.onrender.com`) |
| Front | `localhost:5173` | Netlify `dev-tlahtolcalli` | Netlify `tlahtolcalli` |
| Rama | la de trabajo | `v4` | `v4` |
| Deploy | — | manual (back y front) | manual (back y front) |
| Datos | copia de prod (ver `respaldo-neon.md`) | copia de prod, sin suscripciones push | reales |
| UptimeRobot | no | no: se duerme a los 15 min y tarda 3–4 min en arrancar | sí |

Cuotas: Neon da 100 CU-h al mes **por proyecto** y Render 750 h al mes **por workspace**, así que dev no gasta lo de prod.
Prod está despierto todo el mes por UptimeRobot (~744 h): por eso dev vive en otro workspace de Render.

### Variables que cambian entre dev y prod

| Variable | Dev | Prod |
|---|---|---|
| `APP_ENV` | `dev` | `prod` |
| `DB_URL`, `DB_USERNAME`, `DB_PASSWORD` | Neon `dev-tlahtolcalli` | Neon `tlahtolcalli` |
| `JWT_SECRET` | propio (nunca el de prod) | propio |
| `APP_URL` | `https://dev-tlahtolcalli.netlify.app` | `https://tlahtolcalli.netlify.app` |
| `CORS_ORIGINS` | `https://dev-tlahtolcalli.netlify.app` | `https://tlahtolcalli.netlify.app` |
| `EMAIL_PROVIDER` | `console` (los datos son copia de prod: no mandar correos a usuarios reales) | `brevo` |
| `EMAIL_FROM_NAME` | `Tlahtolcalli Dev` | `Tlahtolcalli` |
| `NEON_PROJECT_ID` | el de `dev-tlahtolcalli` | el de `tlahtolcalli` |
| `RENDER_API_KEY`, `RENDER_SERVICE_ID` | del workspace y servicio dev | del workspace y servicio prod |
| `NETLIFY_SITE_ID` | el de `dev-tlahtolcalli` | el de `tlahtolcalli` |
| `UPTIMEROBOT_API_KEY`, `KOFI_VERIFICATION_TOKEN` | sin poner | los de prod |
| `VITE_API_URL` (Netlify) | `https://ar-cs-dev-tlahtolcalli.onrender.com/api` | `https://ar-cs-tlahtolcalli.onrender.com/api` |
| `VITE_APP_ENV` (Netlify) | `dev` (`noindex`, robots sin acceso, etiqueta **Desarrollo**, PWA «Tlahtolcalli Dev») | sin poner |
| `VITE_GOATCOUNTER_URL`, `VITE_SENTRY_DSN`, `TWA_SHA256_FINGERPRINTS` (Netlify) | sin poner | los de prod |

`GOOGLE_CLIENT_ID`, `VITE_GOOGLE_CLIENT_ID`, `BREVO_API_KEY`, `EMAIL_FROM` y las llaves `VAPID_*` pueden ser las mismas.
En local las variables van en las del sistema o en la configuración de ejecución del IDE, con la base local,
`APP_ENV=local` y `APP_URL=http://localhost:5173`.

El monitor de cada back muestra su ambiente (etiqueta arriba y tarjeta **Ambiente** en Overview): la base (sale de
`DB_URL`), el back y el front (sale de `APP_URL`). Avisa si el back no está con la base de su ambiente, por ejemplo un
back local conectado a Neon o una base que no es del proyecto de `NEON_PROJECT_ID`. Sin `APP_ENV`, fuera de Render es
local y en Render es dev si el nombre del servicio lleva «dev». Las insignias de UptimeRobot solo se ven en prod.

### Flujo de un cambio

1. **Local**: el SQL nuevo se corre en la base local, se prueba con front y back locales y se hace
   `make deploy "mensaje"` + `git push` a `v4`.
2. **Dev**:
   1. SQL en el editor de Neon `dev-tlahtolcalli`.
   2. Render dev → **Manual Deploy → Deploy latest commit**. Espera *Live* (el arranque tarda ~3–4 min).
   3. Netlify dev → **Trigger deploy → Deploy site** y **Publish deploy** (la publicación está bloqueada).
   4. Probar en `dev-tlahtolcalli.netlify.app`.
3. **Prod**: `checklist-deploy.md`.

### Refrescar los datos de dev

Respaldo de prod → base local → Neon dev (`respaldo-neon.md`, secciones 2, 3 y 6). Después, en Neon dev:
`delete from ta_push_subs;` para que el back de dev no mande recordatorios a teléfonos reales.

### Cursos en pruebas (draft)

```
                           ┌──> front prod: solo cursos published
back ──[filtro por curso]──┤
  ct_languages.status      └──> front dev (X-Tlahtolcalli-Env: dev) + cuenta tester/admin: published + draft
```

Un curso con `status = 'draft'` solo aparece en el front de dev **y** con una cuenta con rol `tester` o `admin`.
Para los demás no aparece en `/api/languages`, y sus niveles, unidades, ejercicios y vocabulario responden 404
(también al guardar progreso o al elegirlo como idioma). Cada base tiene sus propios roles: el rol se da en la
base del ambiente (`update ta_users set role = 'tester' where username = 'tu_usuario';`) y el rol va dentro del
token, así que hay que cerrar sesión y volver a entrar.

- Curso nuevo: insertarlo con `status = 'draft'` (ejemplos en `mantenimiento/publicar_curso.sql`), primero en local y en dev.
- Publicarlo: **Monitor → Idiomas → Publicar** (o **A pruebas** para regresarlo), en el monitor de cada ambiente.
  Por SQL también funciona (`update ct_languages set status = 'published' where code = 'xxx';`), pero la API guarda
  el catálogo en caché: aparece en máximo 30 min, o al instante reiniciando el servicio en Render.

### Crear un ambiente desde cero

1. Neon: proyecto nuevo (Ohio) y cargar un respaldo (`respaldo-neon.md`, sección 6) o los scripts (sección 1).
2. Render: workspace nuevo (Hobby) → **New → Web Service** con el mismo repo, rama `v4`, Docker, Root Directory
   `b/ar-cs-tlahtolcalli`, Dockerfile `Docker/Dockerfile`, Ohio, Free, **Auto-Deploy off**. El nombre del servicio
   decide la URL (`<nombre>.onrender.com`) y **no se puede cambiar después**: cambiar el nombre no cambia la URL.
3. Variables de entorno según la tabla de arriba.
4. Netlify: **Add new site → Import from Git**, mismo repo, rama `v4`, base `f/mm-ui-tlahtolcalli`, con su `VITE_API_URL`.
5. Google Cloud → credencial OAuth → **Orígenes de JavaScript autorizados**: agregar el dominio del front.

---

## 6. Olvidé mi contraseña

- Neon: ejecutar `1.-esquema.sql` (acepta `purpose = 'reset'` en `ta_email_tokens`). Se puede ejecutar más de una vez.
- Usa el mismo correo que la verificación (`EMAIL_PROVIDER=brevo`, `BREVO_API_KEY`, `EMAIL_FROM`) y `APP_URL` para armar el enlace
  `APP_URL/restablecer?token=…`. Sin Brevo el enlace solo sale en los logs de Render.
- Al restablecer se cierran **todas** las sesiones de la cuenta (script `1.-esquema.sql`, ver sección 10).

### Estadísticas de visitas (GoatCounter, sin cookies)

- Crea una cuenta gratis en goatcounter.com (código del sitio, p. ej. `tlahtolcalli`).
- En Netlify (solo producción): `VITE_GOATCOUNTER_URL` = `https://tlahtolcalli.goatcounter.com/count` y vuelve a construir.
- Sin la variable, en el sitio de desarrollo o en localhost no se carga nada. En `/app` se cuenta el patrón de la ruta
  (`/app/leccion/:unitId`), no ids. Las URL que no existen aparecen con título `NoEncontrada` (sirve para hallar enlaces rotos).

### Límite de intentos (API)

- `AuthRateLimitFilter`, en memoria y por IP: login 10 fallos/15 min, registro 5/hora, «olvidé mi contraseña» 5/hora,
  restablecer 10 fallos/15 min, Google 30/15 min, confirmar correo 20/15 min. Responde 429 con `Retry-After`.
- Un reinicio de Render lo pone en cero.

### Reportes de ejercicios

- La bandera del cuadro de resultado envía `POST /api/reports`; la API manda el correo con Brevo (mismas variables).
- Destino: `REPORT_EMAIL` (opcional; por defecto `contacto.tlahtolcalli@gmail.com`). No usa la BD.
- Límite: 10 reportes por hora por usuario. Sin Brevo el reporte solo sale en los logs de Render.

---

## 7. PWA (app instalable)

- `vite-plugin-pwa` genera al compilar `site.webmanifest` y `sw.js` (configuración en `vite.config.js`).
  Ya no existe `public/site.webmanifest`: no lo vuelvas a crear, el plugin lo escribe.
- Con `VITE_APP_ENV=dev` el manifest sale como **Tlahtolcalli Dev** con íconos `*-dev-*` (para no confundirlas en el teléfono).
- El service worker guarda JS, CSS e imágenes y `spa.html`; la API no pasa por él (ver sección 8).
- Versión nueva: `UpdatePrompt.vue` avisa y el usuario decide (no aparece en lecciones ni en la bienvenida).
- Sin conexión: ver sección 8.
- `netlify.toml` manda `Cache-Control: no-cache` para `sw.js` y `site.webmanifest`.
- Probar: Chrome → DevTools → Application → Manifest / Service workers. Si algo queda "pegado", **Unregister** y recarga.

---

## 8. Sin conexión (lecciones y avance)

- Neon: ejecutar `1.-esquema.sql` (tabla `ta_sync_ops`). Se puede ejecutar más de una vez.
  **Antes** de publicar el back: sin la tabla, completar lección falla.
- Render (opcional): `APP_TIMEZONE` (por defecto `America/Mexico_City`) — zona con la que se decide el día de una lección.
- Front (`src/offline/`):
  - `copies.js`: guarda en el teléfono la última respuesta de cada consulta GET; solo se usa sin conexión
    (la energía no: la lleva su store). Se borra al cerrar sesión.
  - `outbox.js`: cola de lo hecho sin conexión (respuestas → `POST /api/energy/user/{id}/sync`,
    lecciones → `POST /api/user-progress/complete` con `clientId` y `completedAt`). Se envía en orden al reconectar,
    al abrir la app, al volver a ella y al iniciar sesión. Si el servidor rechaza un envío (4xx), se descarta.
  - `sync.js`: detecta la conexión (eventos del navegador + `/api/health` cada 15 s mientras no hay).
  - `OfflineScreen.vue`: pantalla completa **solo** si la vista abierta no tiene datos guardados;
    si no, un aviso pequeño. Al volver la conexión se envía lo pendiente y la vista se vuelve a montar.
- Back: `clientId` repetido → se ignora (`SyncOpService`); `completedAt` se acepta hasta 7 días atrás y no en el futuro.
- Limitación: sin conexión no se actualizan experiencia, logros ni desbloqueos (se ven al sincronizar);
  la siguiente lección se abre hasta entonces.

---

## 9. Consumo de Neon (plan gratis: 100 CU-h al mes por proyecto)

- Dev y prod son proyectos distintos: cada uno tiene sus 100 CU-h. El monitor de cada ambiente muestra las de su proyecto.

- La base se apaga sola tras 5 min sin conexiones y solo cuenta el tiempo encendida. El pool del back no deja conexiones
  abiertas (`DB_MIN_IDLE=0`, `DB_IDLE_TIMEOUT_MS=60000`), así que el back puede seguir despierto (UptimeRobot) sin gastar.
  **No** subas `DB_MIN_IDLE`: con una sola conexión abierta la base no se apaga nunca (~6 CU-h al día, se acaba el mes).
- Neon → Branch → Compute → Edit: autoscaling **0.25 ↔ 0.5** como tope (con 2 CU un pico gasta 8 veces más rápido).
- Monitor → Overview → "Consumo de Neon": en Render agrega
  - `NEON_API_KEY` — Neon → Account settings → API keys
  - `NEON_PROJECT_ID` — Neon → Settings → General (Project ID)
  - `NEON_CU_HOURS_LIMIT` — opcional, 100 por defecto
- Comprobar: Neon → Monitoring → *Last day*: deben aparecer tramos rayados "endpoint inactive" cuando nadie usa la app.

### Base de respaldo de prod (4.18.1)

Prod tiene dos proyectos de Neon: **Principal** (`tlahtolcalli`) y **Respaldo** (`backup-prod`). Si Principal se queda
sin CU-h, el monitor (Resumen → "Base de datos de prod" → *Cambiar a Respaldo*) cambia `DB_URL`, `DB_USERNAME`,
`DB_PASSWORD` y `NEON_PROJECT_ID` con la API de Render y vuelve a desplegar el back (unos 3 min). Para regresar, el mismo
botón dice *Cambiar a Principal*.

- Respaldo nocturno (`DatabaseBackupJob`): a las 3:00 (CDMX) copia todas las tablas de la base en uso a la otra
  (Principal → Respaldo o al revés). La otra se reemplaza completa; si algo falla, se queda como estaba. Resultado en el
  log (`[respaldo] Principal → Respaldo: N tablas, N filas`) y en la tarjeta ("Último respaldo", `DB_LAST_BACKUP`).
- Cambio automático (`DatabaseAutoSwitchJob`): cada hora revisa el consumo con la API de Neon. Si la base en uso llega
  al 95% (`DB_SWITCH_THRESHOLD`) y la otra va abajo del 5%: pone en pausa las escrituras (503; la app sigue, guarda las
  lecciones en el teléfono y muestra "EN MANTENIMIENTO"), copia los datos a la otra, cambia las variables y despliega.
  Si el deploy no queda en línea, regresa las variables y quita la pausa. Unos 4–5 minutos en total.
- El botón del monitor cambia **sin copiar** (para cuando la base en uso ya no responde): lo que no esté en la otra
  base no aparece hasta que se vuelva a cambiar.
- Respaldo debe tener el mismo esquema: cada cambio de esquema (pruebas/) se corre también en `backup-prod`.
- Variables en Render prod:
  - `DB_PRIMARY_URL`, `DB_PRIMARY_USERNAME`, `DB_PRIMARY_PASSWORD`, `DB_PRIMARY_NEON_PROJECT_ID`
  - `DB_BACKUP_URL`, `DB_BACKUP_USERNAME`, `DB_BACKUP_PASSWORD`, `DB_BACKUP_NEON_PROJECT_ID`
  - `RENDER_SWITCH_API_KEY` — llave propia para el cambio (variables de entorno: lectura y escritura; deploys: correr).
    `RENDER_API_KEY` se queda como está: el monitor la usa solo para leer los despliegues. `RENDER_SERVICE_ID` es el mismo.
  - `BACKUP_CRON` — opcional, `0 0 3 * * *` por defecto
  - `DB_SWITCH_THRESHOLD` — opcional, 95 por defecto
  - `DB_SWITCHED` y `DB_LAST_BACKUP` las escriben el cambio y el respaldo; no se ponen a mano.

---

## 10. Racha, sesiones y versión (4.5.0)

- Neon: ejecutar **antes** de publicar el back (el back lee columnas nuevas de `ta_users`; sin ellas falla todo lo de usuarios):
  - `1.-esquema.sql` + `mantenimiento/recalcular_progreso.sql` — tabla `ta_study_days`, `ta_users.last_study_date`; rellena con el historial y
    recalcula racha, días estudiados (antes sumaba 1 por lección) y mejor racha.
  - `1.-esquema.sql` — `ta_users.token_version`.
  - `mantenimiento/recalcular_progreso.sql` — recalcula `user_level` con la XP total (antes siempre 1). Puede correrse en cualquier momento.
- Racha: días seguidos con al menos una lección o nivel rápido, en cualquier idioma, en `APP_TIMEZONE`.
  Si el último día estudiado no es hoy ni ayer, vale 0. Las lecciones hechas sin conexión cuentan en su día real.
- Sesiones: cada token lleva `tv` (versión); restablecer la contraseña la sube y los tokens anteriores dejan de
  valer en todos los dispositivos (el front recibe 401 y cierra la sesión). La versión se guarda 10 min en memoria
  (`SessionVersions`) para no consultar la base en cada petición; `/api/health` no la revisa.
- Nivel: XP por nivel = puntos de los ejercicios de un nivel del curso (`UserLevelService`); el perfil muestra
  `xpInLevel / xpToNextLevel` tal como los manda el back.
- Versión: `package.json` → visible en Perfil → Ajustes y en el menú lateral (con el commit corto en Netlify).

## 11. App de Android (TWA)

Ver `f/mm-ui-tlahtolcalli/twa/README.md`. Resumen:
- `npm run twa:version` copia la versión de `package.json` a `twa/twa-manifest.json` (4.5.0 → versionCode 40500).
- `cd twa && bubblewrap update && bubblewrap build` → `app-release-signed.apk`.
- Netlify (solo prod): `TWA_SHA256_FINGERPRINTS` = huella de la llave (`bubblewrap fingerprint list`); el build publica
  `/.well-known/assetlinks.json` y la app abre sin barra de dirección.
- La llave (`android.keystore`) y los APK no van al repo (`.gitignore`).

---

## 12. Secuencia de las lecciones (4.6.0)

La lección se arma en el front (`src/data/lessonPlan.js`) con lo que ya hay en la base; no hace falta contenido nuevo:

1. **Palabra nueva** (hasta 4): la palabra en la lengua; se arma su traducción con fichas.
2. **Reconocer** (hasta 3): "Selecciona la traducción correcta", un paso después de presentarla.
3. **Ejercicios de la unidad** (los de la base) intercalados con **Repaso** (2 palabras de unidades anteriores).
4. **Armar la frase** (hasta 2): frases de varias palabras de la unidad, en la lengua.
5. **Error anterior**: lo que se falla se repite al final, una vez.

- Palabra "nueva" = vocabulario de la unidad que no estaba en unidades anteriores (las repetidas pasan a repaso).
- Si la unidad no tiene vocabulario, la lección es como antes.
- XP = puntos de los ejercicios de la base × aciertos al primer intento / pasos del plan (los pasos generados no
  suman XP propia, así no cambia la XP por nivel).
- Para escribir un ejercicio de armar frase a mano: tipo `word-bank` en el monitor (ver changelog del back 4.6.0).
- Sin audio por ahora: "toca lo que escuchas" queda para cuando haya grabaciones (bucket).

---

## 13. Recordatorio diario (4.7.0)

- Neon: ejecutar `1.-esquema.sql` (tabla `ta_push_subs` y su columna `last_sent_at`) **antes** de publicar el back.
- Llaves (una sola vez, en tu PC): `npx web-push generate-vapid-keys`. No se suben al repo.
- Render → Environment:
  - `VAPID_PUBLIC_KEY` — la "Public Key"
  - `VAPID_PRIVATE_KEY` — la "Private Key"
  - `VAPID_SUBJECT` — `mailto:contacto.tlahtolcalli@gmail.com`
  - Sin las dos llaves el back arranca igual y la opción no aparece en el perfil. Si no son pareja, el log lo dice.
  - Si se cambian las llaves, las suscripciones viejas dejan de servir: cada quien vuelve a activar el recordatorio.
- Cómo funciona: al entrar (después de la bienvenida y antes del aviso de correo) se invita a activarlo una vez por
  cuenta y dispositivo; luego en Perfil → Ajustes → Preferencias de aprendizaje. Es de la cuenta (todos los idiomas).
  Cada 10 min el back (`ReminderJob`) manda avisos **sin contenido** a quien no ha estudiado hoy en ningún idioma:
  hasta 3 al día (9:00, 15:00 y 20:00 locales), nunca antes de 7:00 ni después de 22:00 y con al menos 2 h entre uno
  y otro. El texto (según la hora) lo pone `public/sw-push.js`. Si el servicio responde 404/410 se borra la suscripción.
- Render gratis se duerme: el aviso sale mientras UptimeRobot lo mantenga despierto.
- Neon: la revisión de cada 10 min no consulta la base. Las suscripciones están en memoria (`ReminderSubscriptions`,
  se leen al arrancar, al suscribirse o darse de baja); la base solo se lee cuando a alguien le toca un aviso, y de
  madrugada (fuera de 7:00–22:00) nunca. Quien ya estudió hoy o apagó el recordatorio no se vuelve a revisar ese día.
- iPhone/iPad: solo con la app instalada en la pantalla de inicio (iOS 16.4+).
- Probar: activar en el perfil → «Probar». En Chrome: DevTools → Application → Service workers → Push.

---

## 14. Apoyo en Ko-fi, marcos y errores (4.16.0)

- **Ko-fi → Support / Plus.** En Ko-fi: Settings → API → Webhooks. URL: `https://<tu-backend>.onrender.com/api/kofi/webhook`.
  Copia el *Verification Token* a Render como `KOFI_VERIFICATION_TOKEN` y usa «Send Test» (debe responder 200).
  - Aporte suelto (Donation) → **Support**: energía más rápida por `plan.support_dias` días; marco Corazón para siempre.
  - Membresía (Subscription) → **Plus**: energía ilimitada, tomīn diarios y marco Tonatiuh por `plan.plus_dias` días
    en cada pago. Si el nivel de membresía se llama «Support…», cuenta como Support.
  - Se liga por el **correo**. Si alguien paga con otro correo, el aviso queda pendiente:
    `GET /api/admin/kofi` lo lista y `POST /api/admin/kofi/{messageId}/asignar {"username"}` lo asigna.
  - Los días y montos se cambian en el monitor (grupo «Apoyo (Ko-fi) y marcos»).
- **Sentry.** Crea dos proyectos en sentry.io (plan gratis): uno *Vue* (`VITE_SENTRY_DSN` en Netlify prod) y uno
  *Spring Boot* (`SENTRY_DSN` en Render). Sin DSN no se envía nada.
- Ver también `checklist-deploy.md`.

## Orden resumido

```
Neon (crear proyecto → correr scripts SQL)
   ↓
Render (Dockerfile → variables de entorno con datos de Neon → deploy)
   ↓
Netlify (VITE_API_URL apuntando a Render/api → production branch correcta → deploy)
```

Se hace una vez por ambiente (dev y prod), cada uno con sus propias cuentas o workspaces. Para cada cambio: local → dev → prod
(sección 5 y `checklist-deploy.md`).