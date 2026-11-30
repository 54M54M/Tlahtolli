#!/usr/bin/env bash
# make deploy "mensaje": pruebas front y back → git status → git add . → git commit. El push es manual.
set -euo pipefail
raiz="$(cd "$(dirname "$0")/../.." && pwd)"   # doc/scripts → raíz del repo
mensaje="${1:?Falta el mensaje: make deploy \"Se añade ...\"}"

paso() { echo -e "\n[$1/5] $2"; }

paso 1 "Pruebas del front"
bash "$raiz/doc/scripts/test.sh" front || { echo "Se detuvo: fallaron las pruebas del front. No se hizo commit."; exit 1; }
paso 2 "Pruebas del back"
bash "$raiz/doc/scripts/test.sh" back || { echo "Se detuvo: fallaron las pruebas del back. No se hizo commit."; exit 1; }
paso 3 "git status"
git -C "$raiz" status --short
paso 4 "git add ."
git -C "$raiz" add .
paso 5 "git commit -m \"$mensaje\""
git -C "$raiz" commit -m "$mensaje"
echo -e "\nListo. Falta el push: git push"
