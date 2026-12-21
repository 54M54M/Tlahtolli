# Tlahtolcalli ༄

App web gratuita para aprender lenguas originarias de México con lecciones cortas, vocabulario con pronunciación y práctica diaria. Se instala como app (PWA), funciona sin conexión y guarda el avance en la nube.

- **App:** [tlahtolcalli.netlify.app](https://tlahtolcalli.netlify.app)
- **Novedades:** [/novedades](https://tlahtolcalli.netlify.app/novedades) · [X · @tlahtolcalli](https://x.com/tlahtolcalli)
- **Contacto:** contacto.tlahtolcalli@gmail.com

## 🌍 Lenguas

| Lengua | Código | Estado |
|---|---|---|
| Náhuatl central (Nāwatlajtōlli) | `nhn` | Publicado |
| Tének / huasteco | `hus` | Publicado |
| Maya yucateco | `yua` | En pruebas |
| Zapoteco del Istmo (Diidxazá) | `zai` | En pruebas · nivel 1 revisado por un hablante |

Los cursos en pruebas solo se ven en el sitio de desarrollo. El contenido es un borrador que se valida con hablantes; cualquier corrección se puede enviar desde la app.

## ✨ Qué tiene

### Aprendizaje
- **Niveles y unidades:** cada curso se organiza en niveles con unidades temáticas cortas.
- **Lección de bienvenida** al elegir idioma.
- **Ejercicios:** opción múltiple, completar la frase, armar con fichas y relacionar pares.
- **Repaso de errores** al final de cada lección.
- **Nivel rápido:** desbloquea un nivel demostrando lo que ya sabes (80 % o más).
- **Pistas:** al tocar una palabra se ve su pronunciación y su desglose (raíz | significado).
- **Glosario** con el sistema de escritura de cada lengua.

### Progreso
- **Energía:** cada ejercicio gasta 1, los aciertos recuperan +1/+2 y una racha de 3 o más suma +3/+4. Se recupera 1 cada 20 minutos.
- **XP y niveles de usuario**, logros y racha de días de estudio.
- **Estadísticas:** palabras aprendidas, unidades completadas, lecciones perfectas, racha actual y mejor racha.

### App
- **PWA:** se instala en el teléfono o la computadora y funciona sin internet; lo pendiente se envía al reconectar.
- **Cuenta:** registro con verificación por correo, inicio de sesión con Google y recuperación de contraseña.
- **Reportar un problema** desde cualquier ejercicio; el reporte llega por correo al equipo.
- **Relieve** opcional en los botones, tema oscuro y diseño pensado primero para el teléfono.

## 🛠️ Tecnologías

| Parte | Tecnología | Dónde corre |
|---|---|---|
| Front | Vue 3, Vue Router, Pinia, Tailwind CSS, Vite, vite-plugin-pwa | Netlify |
| Back | Spring Boot 3.5, Java 21, Spring Security (JWT), JPA | Render |
| Base de datos | PostgreSQL | Neon |
| Correo | Brevo | — |
| Estadísticas de visitas | GoatCounter, sin cookies | — |

Las páginas públicas (portada, cómo se usa, novedades, privacidad y términos) se prerenderizan a HTML para SEO; la app (`/app`) es una SPA.

## 📖 Estructura del repositorio

```
├── f/mm-ui-tlahtolcalli/      Front (Vue 3 + Vite) · Netlify
│   ├── public/                Íconos, capturas de la portada, robots.txt, sitemap.xml
│   ├── scripts/prerender.mjs  Genera el HTML de las páginas públicas al compilar
│   ├── twa/                   App de Android (Trusted Web Activity)
│   └── src/
│       ├── views/public/      Portada, cómo se usa, novedades, privacidad, términos y 404
│       ├── views/             Vistas de la app (/app/…)
│       ├── data/              Lógica de lecciones, changelog de usuario, preferencias
│       └── router/            Rutas públicas (publicRoutes.js) y de la app (index.js)
├── b/ar-cs-tlahtolcalli/      Back (Spring Boot 3 · Java 21) · Render, con el monitor en /monitor
│   └── src/main/resources/static/sql_postgres/schema/   Esquema, datos generales y cursos (ver LEEME.md)
├── doc/                       Arquitectura, despliegue, changelogs, recursos, scripts/ (make, init_server.bat) y sonarqube/
├── Makefile                   make deploy / make test / make sonar (ver doc/pruebas/calidad.md)
└── _redirects                 Redirige el sitio anterior de la portada a la app
```

### Rutas

| Ruta | Qué es | Sesión |
|---|---|---|
| `/` | Portada | Con o sin sesión |
| `/?auth=login` · `/?auth=register` | Iniciar sesión o crear cuenta | Sin sesión |
| `/como-se-usa` · `/novedades` · `/privacidad` · `/terminos` | Páginas públicas | Con o sin sesión |
| `/verificar` | Enlace del correo de verificación | Con o sin sesión |
| `/app/…` | La app | Requiere sesión |

Las rutas anteriores (`/login`, `/perfil`, `/glosario`, …) redirigen a las nuevas; cualquier otra muestra la página 404.

## 🚀 Correr en local

Requisitos: Node 20+, Java 21 y PostgreSQL en `localhost:5432` con el esquema de `schema/1.-esquema.sql`.

```
doc\scripts\init_server.bat   # abre el front (localhost:5173) y el back (localhost:7575)
```

O por separado:

```
cd f/mm-ui-tlahtolcalli
npm install
npm run dev          # desarrollo
npm run build        # vite build + prerender de las páginas públicas

cd b/ar-cs-tlahtolcalli
.\mvnw.cmd spring-boot:run
```

### Pruebas, commit y calidad

```
make deploy "Se añade algo"   # pruebas front + back, git status, add y commit (el push es manual)
make test                     # solo pruebas (Vitest + JUnit 5)
make sonar-up                 # SonarQube local en http://localhost:9000 (Docker)
make sonar                    # análisis de front y back
```

Requiere `make` (`winget install ezwinports.make`) y, para SonarQube, Docker Desktop. Detalles en [`doc/pruebas/calidad.md`](doc/pruebas/calidad.md).

### Ambientes

| | Base | Back | Front |
|---|---|---|---|
| Local | PostgreSQL de la PC (`tlahtolcalli`) | `localhost:7575` | `localhost:5173` |
| Dev | Neon `dev-tlahtolcalli` | Render `ar-cs-dev-tlahtolcalli` | Netlify `dev-tlahtolcalli` |
| Prod | Neon `tlahtolcalli` | Render `ar-cs-tlahtolcalli` | Netlify `tlahtolcalli` |

Cada cambio va **local → dev → prod**, con despliegue manual en dev y en prod ([`doc/checklist-deploy.md`](doc/checklist-deploy.md)).

Despliegue, variables de entorno y base de datos: [`doc/despliegue.md`](doc/despliegue.md). Documentación general: [`doc/README.md`](doc/README.md).

## 🧩 Próximamente

- [ ] Más niveles revisados por hablantes en maya y zapoteco
- [ ] Más lenguas y variantes
- [ ] Ejercicios de audio y pronunciación con voces de hablantes
- [ ] Repaso inteligente de palabras olvidadas
- [ ] Tema claro

## 🤝 Cómo colaborar

- **Hablantes y docentes:** correcciones de traducción, escritura o pronunciación, o una lengua o variante que no está. Escribe a contacto.tlahtolcalli@gmail.com o usa la bandera de reporte dentro de un ejercicio.
- **Errores de la app:** desde la bandera del ejercicio o por correo, con la pantalla y el dispositivo.
- **Código:** los pull requests a este repositorio son bienvenidos. Publicar copias modificadas fuera de él requiere autorización (ver la licencia).

## 📄 Licencia

Código fuente disponible para uso **personal, educativo y no comercial**, con atribución **(Creative Commons BY-NC-ND 4.0)**. El uso comercial y la distribución de versiones modificadas requieren autorización por escrito. El contenido de los cursos pertenece a sus autores y a las comunidades de hablantes. Ver [LICENSE](LICENSE).

```
  /$$$$$$    /$$$$$$   /$$      /$$   /$$$$$$    /$$$$$$   /$$      /$$
 /$$__  $$  /$$__  $$ | $$$    /$$$  /$$__  $$  /$$__  $$ | $$$    /$$$
| $$  \__/ | $$  \ $$ | $$$$  /$$$$ | $$  \__/ | $$  \ $$ | $$$$  /$$$$
|  $$$$$$  | $$$$$$$$ | $$ $$/$$ $$ |  $$$$$$  | $$$$$$$$ | $$ $$/$$ $$
 \____  $$ | $$__  $$ | $$  $$$| $$  \____  $$ | $$__  $$ | $$  $$$| $$
 /$$  \ $$ | $$  | $$ | $$\  $ | $$  /$$  \ $$ | $$  | $$ | $$\  $ | $$
|  $$$$$$/ | $$  | $$ | $$ \/  | $$ |  $$$$$$/ | $$  | $$ | $$ \/  | $$
 \______/  |__/  |__/ |__/     |__/  \______/  |__/  |__/ |__/     |__/
```

## 🙏 Agradecimientos

- A las personas hablantes que revisan y corrigen el contenido.
- A las comunidades que mantienen vivas sus lenguas.
- A quienes estudian, enseñan y documentan las lenguas originarias.

---

Proyecto independiente, hecho con ❤️ para promover y acercar las lenguas originarias de México. Está en desarrollo activo: el contenido se amplía y se corrige con ayuda de hablantes.
