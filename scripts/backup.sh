#!/usr/bin/env bash
# DB backup only (PRD §6.4: backup DB and media separately). Media = rsync of upload dir.
set -euo pipefail
DIR="${BACKUP_DIR:-/mnt/immich/backups}"
mkdir -p "$DIR"
TS="$(date +%F-%H%M)"
docker exec immich-lite-db pg_dump -U "${DB_USERNAME:-immich}" -d "${DB_DATABASE_NAME:-immich}" -Fc > "$DIR/db-$TS.dump"
cp -r deployment "$DIR/config-$TS" 2>/dev/null || true
find "$DIR" -name 'db-*.dump' -mtime +7 -delete
echo "backup: $DIR/db-$TS.dump"
