# Checklist de deploy

Cada versión pasa por **local → dev → prod**, y en cada ambiente en el mismo orden: **base → back → front**.
Cada ambiente tiene su propia base, su back y su front (`despliegue.md`, sección 5), así que todo se hace una vez por ambiente.
El manual completo (desde cero) está en `despliegue.md`.

## 0. Antes de subir
- [ ] Probado en **local** (base local, back `localhost:7575`, front `localhost:5173`) con el SQL nuevo ya corrido en la base local.
- [ ] `make deploy "mensaje"` en verde (tests del front y del back) y `git push` a `v4`.
- [ ] Entrada en `f/mm-ui-tlahtolcalli/src/data/app/changelog.js` (lenguaje para usuarios) y en `doc/changelog/backend.md`.
- [ ] Versión subida en `package.json` (y `package-lock.json`).

Los pasos 1 a 5 se hacen **primero en dev** y, cuando dev está bien, **otra vez en prod**:

| | Dev | Prod |
|---|---|---|
| Neon | `dev-tlahtolcalli` | `tlahtolcalli` |
| Render | workspace `dev-tlahtolcalli`, servicio `ar-cs-dev-tlahtolcalli` | workspace `tlahtolcalli`, servicio `ar-cs-tlahtolcalli` |
| Netlify | `dev-tlahtolcalli` | `tlahtolcalli` |

- El back de dev se duerme: el arranque o la primera petición tarda 3–4 min.
- Si algo falla en dev, se corrige en local y se repite dev. A prod solo pasa lo que ya funcionó en dev.

## 1. Base de datos (Neon) — siempre primero
El SQL corre en la base de cada ambiente: local, luego Neon `dev-tlahtolcalli` y al final Neon `tlahtolcalli`.
- [ ] Revisa si la versión trae cambios de estructura: busca en `1.-esquema.sql` el bloque
      «ajustes para bases que ya existían» y las tablas nuevas.
- [ ] Corre en el **editor SQL de Neon** del proyecto correcto (rama `production`, base `neondb`) las tablas nuevas
      y los `alter … if not exists`. Revisa arriba a la izquierda que sea el proyecto del ambiente.
      En DBeaver: auto-commit encendido y Alt+X (script completo), no Ctrl+Enter.
- [ ] Verifica: `select count(1) from information_schema.tables where table_schema = 'public' and table_type = 'BASE TABLE';`
      debe dar el número que dice el final de `1.-esquema.sql`.
- [ ] SQL de corrección de cursos (si hay): correrlo, revisar que la consulta final salga vacía.
      Se borra del repo hasta que ya corrió en prod.

> Si el back nuevo arranca antes que el SQL, cualquier consulta a una columna nueva falla con
> `column … does not exist` (pasó con `ui_lang` en la 4.15.0: no dejaba iniciar sesión).

## 2. Variables de entorno nuevas
- [ ] Render (back) y Netlify (front) **de ese ambiente** con las variables que pida la versión.
      Algunas son solo de prod (las de abajo); las que cambian entre dev y prod están en `despliegue.md`, sección 5.
      Cambiar una variable de Netlify obliga a volver a construir.

| Dónde | Variable | Para qué |
|---|---|---|
| Render prod | `KOFI_VERIFICATION_TOKEN` | Webhook de Ko-fi (planes Support y Plus). Ko-fi → Settings → API → Webhooks |
| Render | `SENTRY_DSN` | Errores del back en Sentry (vacío = apagado; en dev con `SENTRY_ENVIRONMENT=development`) |
| Netlify prod | `VITE_SENTRY_DSN` | Errores del front en Sentry (vacío = apagado) |
| Netlify prod | `VITE_GOATCOUNTER_URL` | Visitas sin cookies (`https://tlahtolcalli.goatcounter.com/count`) |

## 3. Back (Render) — antes que el front
- [ ] **Manual Deploy → Deploy latest commit** (dev y prod tienen el auto-deploy apagado).
- [ ] Logs: arranca sin errores; `GET /api/health` responde.
- [ ] El back nuevo debe funcionar con el front viejo (campos nuevos de más no rompen al front anterior).

## 4. Front (Netlify)
- [ ] Desbloquear la publicación, publicar el deploy y volver a bloquearla.
- [ ] Abrir la app: la PWA instalada puede seguir con la versión anterior hasta cerrarla y abrirla.

## 5. Prueba rápida (5 minutos, en dev y en prod)
- [ ] Iniciar sesión (contraseña y Google).
- [ ] Hacer una lección: EXP que sube, mensaje final, racha, tomīn.
- [ ] Tianquiz: saldo, compra que no cueste mucho, repaso rápido.
- [ ] Novedades y perfil de otra persona.
- [ ] Cambiar idioma ES ↔ EN ↔ PT y volver.
- [ ] Lo nuevo de la versión (la lista que diga el changelog).
- [ ] Monitor: sin errores nuevos; Sentry sin errores nuevos.

## 6. Si algo sale mal
- Front: en Netlify, «Publish deploy» del deploy anterior.
- Back: en Render, «Rollback» al deploy anterior. Las columnas nuevas no estorban al back viejo.
- Base: los `alter … add column if not exists` no se deshacen solos; normalmente no hace falta.
