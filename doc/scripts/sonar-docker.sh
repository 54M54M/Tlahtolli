#!/usr/bin/env bash
# make sonar-up / make sonar-down: SonarQube local en Docker (sonarqube/compose.yml)
set -euo pipefail
raiz="$(cd "$(dirname "$0")/../.." && pwd)"   # doc/scripts → raíz del repo
command -v docker >/dev/null || { echo "No se encontró Docker: instálalo y ábrelo antes de make sonar-up."; exit 1; }
docker info >/dev/null 2>&1 || { echo "Docker no está corriendo: ábrelo y vuelve a intentar."; exit 1; }
if [[ "${1:-up}" == up ]]; then
  docker compose -f "$raiz/doc/sonarqube/compose.yml" up -d
  echo "SonarQube en http://localhost:9000 (tarda 1-2 min; la primera vez: admin / admin)"
else
  docker compose -f "$raiz/doc/sonarqube/compose.yml" down
fi
