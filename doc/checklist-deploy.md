# Checklist de deploy a prod

Para cada versión que se pasa de dev a prod. El manual completo (desde cero) está en `despliegue.md`.

## 0. Antes de subir
- [ ] `make deploy "mensaje"` en verde (tests del front y del back).
- [ ] Probado en **dev-tlahtolcalli** con el mismo back y la misma base.
- [ ] Entrada en `f/mm-ui-tlahtolcalli/src/data/app/changelog.js` (lenguaje para usuarios) y en `doc/changelog/backend.md`.
- [ ] Versión subida en `package.json` (y `package-lock.json`).

## 1. Base de datos (Neon) — siempre primero
Prod y dev comparten la base, así que el SQL corre **una sola vez**.
- [ ] Revisa si la versión trae cambios de estructura: busca en `1.-esquema.sql` el bloque
      «ajustes para bases que ya existían» y las tablas nuevas.
- [ ] Corre en el **editor SQL de Neon** (rama Primary, base `neondb`) las tablas nuevas y los `alter … if not exists`.
      En DBeaver: auto-commit encendido y Alt+X (script completo), no Ctrl+Enter.
- [ ] Verifica: `select count(1) from information_schema.tables where table_schema = 'public' and table_type = 'BASE TABLE';`
      debe dar el número que dice el final de `1.-esquema.sql`.
- [ ] SQL de corrección de cursos (si hay): correrlo, revisar que la consulta final salga vacía y borrarlo.

> Si el back nuevo arranca antes que el SQL, cualquier consulta a una columna nueva falla con
> `column … does not exist` (pasó con `ui_lang` en la 4.15.0: no dejaba iniciar sesión).

## 2. Variables de entorno nuevas
- [ ] Render (back) y Netlify (front, **solo producción**) con las variables que pida la versión.
      Cambiar una variable de Netlify obliga a volver a construir.

| Dónde | Variable | Para qué |
|---|---|---|
| Render | `KOFI_VERIFICATION_TOKEN` | Webhook de Ko-fi (planes Support y Plus). Ko-fi → Settings → API → Webhooks |
| Render | `SENTRY_DSN` | Errores del back en Sentry (vacío = apagado) |
| Netlify | `VITE_SENTRY_DSN` | Errores del front en Sentry (vacío = apagado) |
| Netlify | `VITE_GOATCOUNTER_URL` | Visitas sin cookies (`https://tlahtolcalli.goatcounter.com/count`) |

## 3. Back (Render) — antes que el front
- [ ] Deploy manual del commit.
- [ ] Logs: arranca sin errores; `GET /api/health` responde.
- [ ] El back nuevo debe funcionar con el front viejo (campos nuevos de más no rompen al front anterior).

## 4. Front (Netlify)
- [ ] Desbloquear la publicación, publicar el deploy y volver a bloquearla.
- [ ] Abrir la app: la PWA instalada puede seguir con la versión anterior hasta cerrarla y abrirla.

## 5. Prueba rápida en prod (5 minutos)
- [ ] Iniciar sesión (contraseña y Google).
- [ ] Hacer una lección: EXP que sube, mensaje final, racha, tomīn.
- [ ] Tianquiz: saldo, compra que no cueste mucho, repaso rápido.
- [ ] Novedades y perfil de otra persona.
- [ ] Cambiar idioma ES ↔ EN y volver.
- [ ] Lo nuevo de la versión (la lista que diga el changelog).
- [ ] Monitor: sin errores nuevos; Sentry sin errores nuevos.

## 6. Si algo sale mal
- Front: en Netlify, «Publish deploy» del deploy anterior.
- Back: en Render, «Rollback» al deploy anterior. Las columnas nuevas no estorban al back viejo.
- Base: los `alter … add column if not exists` no se deshacen solos; normalmente no hace falta.
