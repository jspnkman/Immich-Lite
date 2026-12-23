#!/usr/bin/env bash
# PRD §3.2 / §19 Task 2. Run on Debian server BEFORE first deploy; save output as baseline.
set -uo pipefail
echo "== date / host =="; date; hostname
echo "== free =="; free -h
echo "== lscpu (head) =="; lscpu | head -20
echo "== lsblk =="; lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINT
echo "== df =="; df -h
echo "== docker (optional) =="; docker version --format '{{.Server.Version}}' 2>/dev/null || echo "no docker — native path"
echo "== node/pg/redis/ffmpeg =="; node -v 2>/dev/null || echo "node: none"; psql --version 2>/dev/null || echo "psql: none"; redis-cli --version 2>/dev/null || valkey-server --version 2>/dev/null || echo "redis: none"; ffmpeg -version 2>/dev/null | head -1 || echo "ffmpeg: none"
echo "== idle top mem =="; ps aux --sort=-%mem | head -11
echo "== immich services =="; systemctl --no-pager status immich-web immich-ml 2>/dev/null | head -20 || echo "native services not installed yet"
echo "WARN: if RAM < 2GiB or 1 core, §10 budget is a target, not a promise — record, don't force limits."
