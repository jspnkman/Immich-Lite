#!/usr/bin/env bash
# Usage: ./restore.sh <dump>  Destruktif: stop service dulu (PRD §14 AC-13).
set -euo pipefail
[ $# -eq 1 ] || { echo "usage: $0 <dump>" >&2; exit 2; }
DB="${DB_DATABASE_NAME:-immich}"; DBUSER="${DB_USERNAME:-immich}"
if docker ps --format '{{.Names}}' 2>/dev/null | grep -qx immich-lite-db; then
  docker compose -f deployment/docker-compose.yml stop immich-server
  docker exec -i immich-lite-db pg_restore -U "$DBUSER" -d "$DB" --clean --if-exists < "$1"
  docker compose -f deployment/docker-compose.yml up -d immich-server
else
  systemctl stop immich-web immich-ml 2>/dev/null || systemctl stop immich-web
  runuser -u postgres -- pg_restore -d "$DB" --clean --if-exists < "$1"
  systemctl start immich-web
fi
echo "restored from $1 — verify login/upload (AC-01/AC-02)"
