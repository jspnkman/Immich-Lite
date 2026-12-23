#!/usr/bin/env bash
# PRD §3.2 / §19 Task 2. Run on Debian server BEFORE first deploy; save output as baseline.
set -uo pipefail
echo "== date / host =="; date; hostname
echo "== free =="; free -h
echo "== lscpu (head) =="; lscpu | head -20
echo "== lsblk =="; lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINT
echo "== df =="; df -h
echo "== docker =="; docker version --format '{{.Server.Version}}' 2>/dev/null; docker compose version
echo "== idle top mem =="; ps aux --sort=-%mem | head -11
echo "== immich-lite containers (if any) =="; docker stats --no-stream --format 'table {{.Name}}\t{{.MemUsage}}\t{{.CPUPerc}}' immich-lite immich-lite-db immich-lite-valkey 2>/dev/null || echo "not running"
echo "WARN: if RAM < 2GiB or 1 core, §10 budget is a target, not a promise — record, don't force limits."
