# Deployment — Debian 13 mini server (PRD §3, §9)

Fork-first: no Rust API rewrite. ML service omitted from compose; pin version first, verify env names (§10.4).

Baseline pinned: upstream **v4.0.1** (2026-12-21). Compose diffed against release asset — PG image is `ghcr.io/immich-app/postgres:19-vectorchord1.5.0`, media mounts at `/data` + `./cache:/cache`. Re-diff on bump.

## 0. Hardware verification (§3.2, §19 Task 2)
```bash
./scripts/server-audit.sh | tee audit-$(date +%F).txt
./scripts/bench.sh baseline   # before first deploy: idle baseline
```
Note idle RAM before starting. HDD for media, SSD preferred for DB (§6.2: uncomment `DB_STORAGE_TYPE=HDD` if not). Never reuse host Postgres used by OpenWA — isolated DB + role here.

## 1. Install (§19 Task 3, test data only)
```bash
cp deployment/.env.example deployment/.env   # set DB_PASSWORD, UPLOAD_LOCATION, DB_DATA_LOCATION; never commit .env
mkdir -p /mnt/immich/upload /mnt/immich/pgdata deployment/cache
cd deployment && docker compose up -d && cd ..
./scripts/healthcheck.sh
./scripts/bench.sh baseline   # after deploy, idle
# upload test photo/video via official app, then:
./scripts/bench.sh baseline-peak
```
Only `127.0.0.1:2283` published. Host Nginx: `deployment/nginx/photos.conf.example` (§9.3). DB/Valkey: no ports, internal network only.

First-login optimization (§19 Task 4): Administration → Settings → disable transcoding auto, set thumbnail/metadata concurrency = 1, confirm ML jobs disabled. Then `./scripts/bench.sh lite` + re-run §2 accept. Compare vs baseline on same workload.

## 2. Accept (PRD §14)
Official app: login (AC-01) → upload photo/video (AC-02/03) → timeline/album/share (AC-04..06) → EXIF (AC-07) → video Range playback (AC-08, `curl -H 'Range: bytes=0-1023'`) → trash restore (AC-09) → duplicate SHA-256 (AC-10). Confirm no ML container (AC-11), OpenWA unaffected (AC-12).

## 3. Backup / restore (§9.4, AC-13)
```bash
./scripts/backup.sh        # pg_dump -Fc, 7-day retention; rsync upload dir separately
./scripts/restore.sh backups/db-<ts>.dump
```
Test restore on copy before trusting (§6.4).

## 4. Notes
- 2GB RAM target (§10) unproven until benchmark on real hardware — measure RSS/peak, don't trust idle (§10.3).
- `transcoding: disabled` = upstream default off; manual transcode only (§4 FR-04).
- Rust worker (`rust/media-worker`) standalone CLI today; wire to job queue only after contract proven (Risk 4).
