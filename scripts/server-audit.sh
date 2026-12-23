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
echo "== storage guards (native install) =="
echo "root disk free: $(df -h / | awk 'NR==2{print $4" avail ("$5" used)"}')"
echo "media candidate /mnt/storage: $(df -h /mnt/storage 2>/dev/null | awk 'NR==2{print $4" avail"}' || echo 'not mounted')"
echo "NTFS media check — installer needs POSIX writes (symlink/app). Run: test -w /mnt/storage && touch /mnt/storage/.immich-write-test && rm /mnt/storage/.immich-write-test && echo WRITE_OK || echo WRITE_FAIL"
echo "== build prerequisites =="
echo "node: $(node -v 2>/dev/null || echo none) — installer native terbaru butuh Node 24 LTS; v22 = blocker sampai pre-install upgrade"
echo "swap: $(free -h | awk '/^Swap:/{print $2" total, "$4" free"}')"
echo "WARN: RAM <2GiB / 1 core = target §10 belum terbukti. Jangan set memory limit paksa. Root disk <2G free = STOP, jangan build di server."
echo "WARN: /mnt/storage NTFS — sebelum install pastikan UPLOAD_DIR di filesystem POSIX (ext4/SSD), bukan NTFS langsung. NTFS hanya untuk arsip file mentah sampai samba/konversi terbukti aman."
