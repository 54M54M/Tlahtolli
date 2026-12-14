# Pruebas unitarias, commit y SonarQube

## Por qué Vitest y no Karma + Jasmine

Los fronts de SICS (Angular 17) usan Karma + Jasmine porque es lo que traía Angular CLI. Aquí no conviene:

- **Karma está descontinuado** y abre un navegador real en cada corrida: más lento y más pesado.
- **Tlahtolcalli es Vue 3 + Vite.** Vitest usa la misma configuración y los mismos alias que Vite.
- **La sintaxis es casi la de Jasmine** (`describe`, `it`, `expect`, `beforeEach`); los espías son `vi.fn()` / `vi.spyOn()` en lugar de `jasmine.createSpy()` / `spyOn()`.
- Componentes con **Vue Test Utils** (`mount`) sobre jsdom, sin navegador.

En el back: **JUnit 5 + Mockito + AssertJ** (vienen con `spring-boot-starter-test`) y **JaCoCo** para la cobertura.

## Comandos (Makefile en la raíz)

| Comando | Qué hace |
|---|---|
| `make deploy "Se añade algo"` | 1) pruebas del front 2) pruebas del back 3) `git status` 4) `git add .` 5) `git commit -m "…"`. Si una prueba falla, se detiene sin commit. **El push es manual** |
| `make test` · `make test-front` · `make test-back` | Solo las pruebas |
| `make sonar-up` / `make sonar-down` | Levanta / apaga SonarQube local en http://localhost:9000 (Docker) |
| `make sonar` | Pruebas con cobertura y análisis de front y back en el SonarQube local |

Si el mensaje lleva `=`, usa `make deploy m="mensaje"`. En Windows, `make` corre los scripts de PowerShell (`doc/scripts/*.ps1`); en Linux/Mac, los de bash (`doc/scripts/*.sh`).

Sin `make`, a mano (PowerShell):

```
cd f/mm-ui-tlahtolcalli; npm test         # front
cd b/ar-cs-tlahtolcalli; .\mvnw.cmd test  # back
```

`contextLoads` (levanta todo Spring) solo corre si existe `DB_URL`; las demás pruebas no necesitan base de datos.

## Qué se prueba

| Front (`tests/unit`) | Back (`src/test/java`) |
|---|---|
| `lessonPlan.js`: texto, aclaraciones, fichas, signos, opciones sin sinónimos, plan completo con 40 semillas | `UserLevelService`: nivel y barra (incluido el bug 540/540) |
| `report.js`: datos del reporte por tipo de ejercicio | `EnergyService`: aciertos, rachas, topes, recuperación, sincronización |
| `leave.js`: salir de la lección sin dejarla en el historial | `TokenService`: firma, vencimiento, token alterado, clave |
| `MatchPairs.vue`: parejas, errores y `done` | `AuthRateLimitFilter`: límites por IP y por ruta |
| `FeedbackModal.vue`: bandera de reporte y "Entendido" | `ReportService`: correo, escape de HTML, validación, límite |

Las pruebas nuevas van junto a las demás: `tests/unit/<carpeta de src>/<archivo>.spec.js` y `src/test/java/<mismo paquete>/<Clase>Test.java`.

## SonarQube local

SonarQube Community Build en Docker: gratis, sin cuenta ni nube. Dos proyectos, `mm-ui-tlahtolcalli` (front) y `ar-cs-tlahtolcalli` (back); se crean solos en el primer análisis.

**Primera vez**
1. Instala Docker Desktop (`winget install Docker.DockerDesktop`, pide reiniciar), ábrelo y espera a que diga *Engine running*. Luego `make sonar-up` y espera 1–2 minutos.
2. Entra a http://localhost:9000 con `admin` / `admin` y cambia la contraseña.
3. **My Account → Security → Generate Tokens**, tipo *Global Analysis Token*. Guárdalo como variable de tu usuario (nunca en el repo):
   ```
   [Environment]::SetEnvironmentVariable("SONAR_TOKEN", "tu-token", "User")
   ```
   Cierra y abre la terminal.

**Cada vez que quieras analizar**
```
make sonar-up      # si estaba apagado
make sonar
```

Resultados en http://localhost:9000. SonarQube usa unos 2 GB de RAM: apágalo con `make sonar-down` cuando no lo uses (los resultados se conservan).

## SonarQube Cloud (sin instalar nada)

El análisis corre en **GitHub Actions** (`.github/workflows/sonar.yml`) y los resultados se ven en
https://sonarcloud.io. Es gratis porque el repo es público (plan Free: líneas públicas ilimitadas).

1. sonarcloud.io → entrar con GitHub → **Crea una organización gratuita** (no la prueba de 14 días). Clave: `54m54m`.
2. **Analizar nuevo proyecto** → elegir el repo → configurar como **monorepo** con dos proyectos:
   `54m54m_mm-ui-tlahtolcalli` y `54m54m_ar-cs-tlahtolcalli`.
3. En cada proyecto: Administration → Analysis Method → **apagar Automatic Analysis**.
4. My Account → Security → generar un token → en GitHub: Settings → Secrets and variables → Actions →
   **New repository secret** `SONAR_TOKEN`.
5. Push a `v4` (o Actions → SonarQube Cloud → Run workflow). Los dos análisis aparecen en sonarcloud.io.

El SonarQube local con Docker (`make sonar-up`) queda como opción, ya no hace falta.
