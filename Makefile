# Tlahtolcalli · tareas del repo
#
#   make deploy "Se añade algo"     pruebas front + back → git status → git add . → git commit (el push es manual)
#   make deploy m="fix: algo"       igual; usa m= si el mensaje lleva ":" o "="
#   make test                       pruebas del front y del back
#   make sonar-up                   levanta SonarQube local (Docker) en http://localhost:9000
#   make sonar                      pruebas con cobertura + análisis de front y back en el SonarQube local
#   make sonar-down                 apaga SonarQube
#   make backup                     respaldo de Neon + copia en la base local (tlahtolcalli)
#   make backup-solo                solo el respaldo .dump, sin tocar la base local
#
# En Windows corre con PowerShell (doc/scripts/*.ps1); en Linux/Mac con bash (doc/scripts/*.sh).

ifeq ($(OS),Windows_NT)
  RUN := powershell -NoProfile -ExecutionPolicy Bypass -File
  EXT := ps1
else
  RUN := bash
  EXT := sh
endif

# "make deploy texto del mensaje": lo que va después de deploy es el mensaje (y no se toma como otra tarea)
ifeq (deploy,$(firstword $(MAKECMDGOALS)))
  ARGS := $(wordlist 2,$(words $(MAKECMDGOALS)),$(MAKECMDGOALS))
  ifneq ($(strip $(ARGS)),)
    m ?= $(ARGS)
  endif
  # el mensaje llega como otra "tarea": no hacer nada con ella
  .DEFAULT: ; @:
endif

.DEFAULT_GOAL := help
.PHONY: help deploy test test-front test-back sonar sonar-up sonar-down backup backup-solo

help:
	@echo make deploy "mensaje"   pruebas, git status, add y commit - el push es manual
	@echo make test               pruebas de front y back
	@echo make test-front         solo front - Vitest
	@echo make test-back          solo back - JUnit
	@echo make sonar-up           levanta SonarQube local en http://localhost:9000
	@echo make sonar              analiza front y back en el SonarQube local
	@echo make sonar-down         apaga SonarQube
	@echo make backup             respaldo de Neon y copia en la base local
	@echo make backup-solo        solo el respaldo .dump

deploy:
	$(if $(strip $(m)),,$(error Falta el mensaje: make deploy "Se añade ..."))
	$(RUN) doc/scripts/deploy.$(EXT) "$(strip $(m))"

test: test-front test-back

test-front:
	$(RUN) doc/scripts/test.$(EXT) front

test-back:
	$(RUN) doc/scripts/test.$(EXT) back

sonar:
	$(RUN) doc/scripts/sonar.$(EXT)

sonar-up:
	$(RUN) doc/scripts/sonar-docker.$(EXT) up

sonar-down:
	$(RUN) doc/scripts/sonar-docker.$(EXT) down

backup:
	$(RUN) doc/scripts/backup.$(EXT)

backup-solo:
	$(RUN) doc/scripts/backup.$(EXT) solo