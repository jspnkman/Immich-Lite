#!/usr/bin/env bash
# Usage: ./restore.sh <db-YYYY-MM-DD-HHMM.dump>   Destructive: stop API first (PRD §14 AC-13).
set -euo pipefail
[ $# -eq 1 ] || { echo "usage: $0 <dump>" >&2; exit 2; }
docker compose -f deployment/docker-compose.yml stop immich-server
docker exec -i immich-lite-db pg_restore -U "${DB_USERNAME:-immich}" -d "${DB_DATABASE_NAME:-immich}" --clean --if-exists < "$1"
docker compose -f deployment/docker-compose.yml up -d immich-server
echo "restored from $1 — verify login/upload before trusting (AC-01/AC-02)"
