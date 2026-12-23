#!/usr/bin/env bash
# §11.1: API ping <500ms LAN. Native: systemd+ps RSS. Docker: docker stats.
curl -fsS -o /dev/null -w 'api ping: %{time_total}s\n' http://127.0.0.1:2283/api/server/ping
if docker ps --format '{{.Names}}' 2>/dev/null | grep -qx immich-lite; then
  docker stats --no-stream --format 'table {{.Name}}\t{{.MemUsage}}\t{{.CPUPerc}}' immich-lite immich-lite-db immich-lite-valkey
else
  systemctl --no-pager --full status immich-web 2>/dev/null | head -12 || true
  ps aux --sort=-%mem | head -8
fi
df -h "${UPLOAD_LOCATION:-/mnt/immich/upload}" | tail -1
