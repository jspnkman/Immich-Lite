# Deployment — Debian 13 mini server, TANPA Docker (PRD §3, §9)

Default sekarang: **bare-metal native**. Docker compose tetap di repo sebagai fallback (§9.2 internal network berlaku untuk jalur itu).

Kenapa native: server tidak punya Docker. Immich resmi hanya rilis Docker image, jadi native pakai installer komunitas yang build dari source secara lokal. Risiko: build berat di 1-core/RAM kecil, version installer bisa tertinggal dari upstream. Cek `REPO_TAG` sebelum jalan.

Installer acuan: `Rakhmanov/immich-in-lxc` (fork `loeeeee/immich-in-lxc`, terinspirasi `arter97/immich-native`). Support Debian 13 + systemd. Menyediakan PostgreSQL 17 + VectorChord + Redis + systemd units `immich-web` (+ `immich-ml`).

Batasan proyek ini: ML **tidak** dijalankan (PRD §4.2, AC-11). Installer upstream memasang `immich-ml`; setelah install, jangan start unit itu. Face/smart-search job akan no-op/gagal lembut, inti upload/timeline/album tetap jalan. Jika `immich-web` diam-diam butuh ML URL hidup, catat di bench sebagai regression jalur native.

## 0. Audit server (§3.2, §19 Task 2)
```bash
bash scripts/server-audit.sh | tee audit-$(date +%F).txt
bash scripts/bench.sh baseline   # idle, sebelum install
```
Rekam RAM aktual, core, HDD vs SSD, idle RAM OpenWA/host PG. Jangan sentuh PostgreSQL host milik OpenWA — installer buat DB/role `immich` terpisah.

Baseline terukur 2026-12-23: `docs/BASELINE-2026-12-23.md` — root disk 669M free (BLOCKER), RAM 1,5GiB/1-core, media NTFS `/mnt/storage`. Perbaiki storage dulu, baru install.

## 1. Native install (root, sekali)
Mount media dulu (HDD 1TB): `/mnt/immich/upload`. Verifikasi user `immich` bisa tulis setelah bootstrap.

```bash
apt-get update && apt-get install -y git
git clone https://github.com/Rakhmanov/immich-in-lxc.git /opt/immich-lite-installer
cd /opt/immich-lite-installer
./pre-install.sh   # root: buat user immich, PG17+VectorChord+Redis, systemd units
```

Lalu sebagai user `immich`:
```bash
su - immich
cd ~/immich-in-lxc
cp /path/ke/Immich-Lite/deployment/native.env.example .env
nano .env   # REPO_TAG, INSTALL_DIR=/home/immich, UPLOAD_DIR=/mnt/immich/upload
./install.sh
exit
```

Start web saja (ML jangan):
```bash
systemctl daemon-reload
systemctl enable --now immich-web
bash scripts/healthcheck.sh
bash scripts/bench.sh baseline
```

Catatan jujur: installer contoh upstream pakai `REPO_TAG=v3.3.3`; repo ini pin baseline `v4.0.1`. Jika `install.sh` gagal di v4, turunkan `REPO_TAG` ke tag yang didukung installer, lalu re-diff. Jangan upgrade installer/PG sembarangan di server yang sama dengan OpenWA.

Media di `/mnt/immich/upload`; thumbnail/cache di disk lokal app (`/home/immich/app`). Backup DB dan media terpisah (§6.4).

## 2. Nginx
Pakai `deployment/nginx/photos.conf.example` (§9.3), proxy ke `127.0.0.1:2283`, long timeout untuk upload video. Jangan expose 2283 langsung ke internet.

## 3. Accept (§14) — data uji dulu
App resmi: login (AC-01) → upload foto/video (AC-02/03) → timeline/album/share (AC-04..06) → EXIF (AC-07) → video Range (AC-08) → trash restore (AC-09) → duplicate SHA-256 (AC-10). Cek `systemctl status immich-ml` mati (AC-11), OpenWA tidak terganggu (AC-12).

```bash
EMAIL=a@b.c PASS=xxx bash tests/api/smoke.sh
bash scripts/bench.sh baseline-peak
```

## 4. Optimization pass (§19 Task 4)
Administration → Settings: transcoding auto off, thumbnail/metadata concurrency=1. Lalu:
```bash
bash scripts/bench.sh lite
```
Bandingkan peak RSS baseline vs lite, workload sama. Target 2GB (§10) belum terbukti sebelum ini.

## 5. Backup / restore (§9.4, AC-13)
```bash
bash scripts/backup.sh                 # pg_dump -Fc; rsync /mnt/immich/upload terpisah
bash scripts/restore.sh /mnt/immich/backups/db-<ts>.dump
```
Uji restore di salinan sebelum percaya (§6.4).

## 6. Fallback Docker (opsional)
Jika host nanti pakai Docker:
```bash
cp deployment/.env.example deployment/.env
cd deployment && docker compose up -d
```
Compose v4.0.1: ML service dihapus, PG `19-vectorchord1.5.0`, media `/data`, port loopback saja.

## 7. Notes
- Rust worker (`rust/media-worker`) tetap CLI standalone; belum wiring ke job queue (Risk 4).
- `transcoding: disabled` = default upstream off; manual saja (FR-04).
