#!/usr/bin/env bash
# DB backup (PRD §6.4). Auto: Docker jika container jalan, selain itu native (postgres user).
# Media backup terpisah: rsync UPLOAD_DIR.
set -euo pipefail
DIR="${BACKUP_DIR:-/mnt/immich/backups}"
mkdir -p "$DIR"
TS="$(date +%F-%H%M)"
DB="${DB_DATABASE_NAME:-immich}"; DBUSER="${DB_USERNAME:-immich}"
if docker ps --format '{{.Names}}' 2>/dev/null | grep -qx immich-lite-db; then
  docker exec immich-lite-db pg_dump -U "$DBUSER" -d "$DB" -Fc > "$DIR/db-$TS.dump"
else
  runuser -u postgres -- pg_dump -Fc "$DB" > "$DIR/db-$TS.dump"
fi
cp -r deployment "$DIR/config-$TS" 2>/dev/null || true
find "$DIR" -name 'db-*.dump' -mtime +7 -delete
echo "backup: $DIR/db-$TS.dump"
