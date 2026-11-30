#!/usr/bin/env bash
# Pruebas unitarias. Uso: scripts/test.sh front | back | todo
set -euo pipefail
raiz="$(cd "$(dirname "$0")/../.." && pwd)"   # doc/scripts → raíz del repo
parte="${1:-todo}"

if [[ "$parte" == front || "$parte" == todo ]]; then
  echo -e "\n== Pruebas del front (Vitest) =="
  (cd "$raiz/f/mm-ui-tlahtolcalli" && npm test)
fi
if [[ "$parte" == back || "$parte" == todo ]]; then
  echo -e "\n== Pruebas del back (JUnit) =="
  (cd "$raiz/b/ar-cs-tlahtolcalli" && bash ./mvnw -B clean test)
fi
