# Documentación de Tlahtolcalli

Archivos de apoyo que no son código de la app. Nada de esta carpeta se publica ni se compila.

| Carpeta / archivo | Contenido |
|---|---|
| `changelog/frontend.md` | Changelog técnico del frontend (hasta la v3.5.2, enero 2026) |
| `changelog/backend.md` | Changelog técnico del backend (hasta la v0.0.4) |
| `changelog/anotaciones.txt` | Notas y changelogs sueltos de abril 2026 (migración a la API) |
| `despliegue.md` | Manual de despliegue desde cero (Netlify, Render, Neon) y los tres ambientes: local, dev y prod |
| `checklist-deploy.md` | Checklist de cada versión: local → dev → prod, en cada uno base → back → front, variables y prueba rápida |
| `respaldo-neon.md` | Respaldo de la base de prod, copia en PostgreSQL local y en Neon dev, y conexiones seguras en DBeaver |
| `frontend/integracion.md` | Guía de integración frontend ↔ backend |
| `frontend/de-spa-a-pwa.md` | Pendientes para convertir la app en PWA instalable |
| `frontend/pendientes.md` | Ideas y bugs pendientes |
| `referencia/json-sistema-de-escritura.txt` | Formato JSON de los sistemas de escritura |
| `pruebas/estres_tlahtolcalli.js` | Prueba de estrés con k6 (ver instrucciones dentro del archivo) |
| `recursos/marca/` | Logos, favicons e imagen original de la portada |
| `recursos/en-construccion.html` | Página "En construcción" anterior |
| `recursos/dialectos_learning.rar` | Material de referencia (90 MB) |

## Novedades para usuarios

Lo que ven los usuarios en `/novedades` está en `f/mm-ui-tlahtolcalli/src/data/changelog.js`.
Al publicar una versión, agrega una entrada al inicio de ese arreglo (en lenguaje para usuarios)
y, si quieres el detalle técnico, súmalo a `changelog/`.
