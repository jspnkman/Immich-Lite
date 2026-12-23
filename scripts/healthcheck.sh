#!/usr/bin/env bash
# §11.1 target: API health <500ms on LAN. Prints RSS per container for §10.3 peak tracking.
curl -fsS -o /dev/null -w 'api ping: %{time_total}s\n' http://127.0.0.1:2283/api/server/ping
docker stats --no-stream --format 'table {{.Name}}\t{{.MemUsage}}\t{{.CPUPerc}}' immich-lite immich-lite-db immich-lite-valkey
df -h "${UPLOAD_LOCATION:-/mnt/immich/upload}" | tail -1
