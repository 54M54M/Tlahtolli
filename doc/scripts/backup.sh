#!/usr/bin/env bash
# Respaldo de la base de Neon y copia en el PostgreSQL local.
#
#   make backup        respaldo de Neon + carga en la base local (tlahtolcalli)
#   make backup-solo   solo el respaldo (.dump), sin tocar la base local
#
# Configuración por variables de entorno (todas opcionales; NEON_HOST se pide si falta):
#   NEON_HOST    host directo de Neon, sin -pooler
#   NEON_USER    neondb_owner            NEON_DB      neondb
#   BACKUP_DIR   ~/db/respaldos          (fuera del repo: el respaldo trae datos reales)
#   LOCAL_DB     tlahtolcalli            LOCAL_USER   postgres        LOCAL_PORT   5432
#
# Las contraseñas se piden al correr, no se muestran ni se guardan.
set -euo pipefail

MODO="${1:-}"
falla() { echo "Error: $*" >&2; exit 1; }

command -v pg_dump >/dev/null || falla "No encuentro pg_dump. Instala los clientes de PostgreSQL."
echo "Clientes de PostgreSQL: $(pg_dump --version)"

NEON_HOST="${NEON_HOST:-}"
[ -n "$NEON_HOST" ] || read -rp "Host de Neon (directo, sin -pooler): " NEON_HOST
[[ "$NEON_HOST" =~ [/?@\&:] ]] && falla "En NEON_HOST va solo el host (ep-xxxx...neon.tech), no la URL completa."
[[ "$NEON_HOST" == *-pooler* ]] && falla "El host lleva -pooler. Usa el host directo."
NEON_USER="${NEON_USER:-neondb_owner}"
NEON_DB="${NEON_DB:-neondb}"

DIR="${BACKUP_DIR:-$HOME/db/respaldos}"
mkdir -p "$DIR"; DIR="$(cd "$DIR" && pwd -P)"
REPO="$(cd "$(dirname "$0")/../.." && pwd -P)"
[[ "$DIR/" == "$REPO/"* ]] && falla "BACKUP_DIR ($DIR) está dentro del repo. Usa una carpeta fuera del proyecto."

# 1. Respaldo de Neon
DUMP="$DIR/tlahtolcalli_$(date +%Y-%m-%d_%H%M%S).dump"
read -rsp "Contraseña de Neon ($NEON_USER): " PGPASSWORD; echo
echo; echo "[1/4] Respaldo de Neon → $DUMP"
if ! PGPASSWORD="$PGPASSWORD" PGSSLMODE=require pg_dump -h "$NEON_HOST" -U "$NEON_USER" -d "$NEON_DB" -p 5432 \
      --format=custom --no-owner --no-acl --file "$DUMP"; then
  rm -f "$DUMP"; falla "pg_dump desde Neon"
fi
unset PGPASSWORD
echo "Respaldo listo: $(du -k "$DUMP" | cut -f1) KB"

if [ "$MODO" = "solo" ]; then echo; echo "Listo. No se tocó la base local."; exit 0; fi

# 2-4. Copia en el PostgreSQL local
LOCAL_DB="${LOCAL_DB:-tlahtolcalli}"
LOCAL_USER="${LOCAL_USER:-postgres}"
LOCAL_PORT="${LOCAL_PORT:-5432}"
[[ "$LOCAL_DB" =~ ^[a-z_][a-z0-9_]*$ ]] || falla "LOCAL_DB no válido: $LOCAL_DB"

SQL="$DIR/tlahtolcalli.sql"; SQL_LOCAL="$DIR/tlahtolcalli_local.sql"
trap 'rm -f "$SQL" "$SQL_LOCAL"' EXIT
read -rsp "Contraseña de $LOCAL_USER (PostgreSQL local): " PGPASSWORD; echo
export PGPASSWORD PGCLIENTENCODING=UTF8 PGOPTIONS="-c client_min_messages=warning"
LOCAL=(-h localhost -p "$LOCAL_PORT" -U "$LOCAL_USER")

echo; echo "[2/4] Respaldo → SQL sin las líneas propias de Neon (pg_attver)"
pg_restore --no-owner --no-acl -f "$SQL" "$DUMP"
grep -v 'SET (pg_attver=' "$SQL" > "$SQL_LOCAL" || true
echo "Líneas quitadas: $(( $(wc -l < "$SQL") - $(wc -l < "$SQL_LOCAL") ))"

echo; echo "[3/4] Base local '$LOCAL_DB': se borra y se vuelve a crear"
psql "${LOCAL[@]}" -d postgres -q -v ON_ERROR_STOP=1 -c "drop database if exists $LOCAL_DB with (force)"
psql "${LOCAL[@]}" -d postgres -q -v ON_ERROR_STOP=1 -c "create database $LOCAL_DB"
psql "${LOCAL[@]}" -d "$LOCAL_DB" -q -v ON_ERROR_STOP=1 -o /dev/null -f "$SQL_LOCAL"

echo; echo "[4/4] Verificación"
TABLAS=$(psql "${LOCAL[@]}" -d "$LOCAL_DB" -tA -c "select count(1) from information_schema.tables where table_schema = 'public' and table_type = 'BASE TABLE'")
USUARIOS=$(psql "${LOCAL[@]}" -d "$LOCAL_DB" -tA -c "select count(1) from ta_users")
echo "Tablas: $TABLAS · Usuarios: $USUARIOS"
unset PGPASSWORD

echo; echo "Listo. Respaldo en $DUMP y copia en la base local '$LOCAL_DB'."
