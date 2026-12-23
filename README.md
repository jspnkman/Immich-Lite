# Immich Lite

Lightweight fork of Immich for 1-core / 2GB-target mini server (Debian 13). Fork first, optimize second, rewrite selectively (PRD §18). Full spec: `D:\Download\Immich-Lite-PRD.md` (copy to `docs/PRD.md` when repo is standalone).

## Status
- Deployment default: **bare-metal native, tanpa Docker** (Debian 13 + systemd, installer `Rakhmanov/immich-in-lxc`). Docker compose tetap fallback.
- Baseline pinned: upstream **v4.0.1**; installer native contoh masih `v3.3.3` — samakan `REPO_TAG` sebelum install.
- `rust/media-worker` — SHA-256 checksum (FR-08), thumbnail, EXIF extraction. `cargo test`: 2 passed.
- `deployment/` — `native.env.example` + compose fallback (ML omitted, `127.0.0.1:2283`, Nginx, `Dockerfile.rust`).
- `scripts/` — `server-audit.sh` (§19 Task 2), `bench.sh` (§10), backup/restore/healthcheck (native-aware). `tests/api/smoke.sh` (AC-01/04).
- Not done (needs server): native install + baseline/peak benchmark, Settings optimization pass, mobile AC-01..15, Rust↔job-queue wiring (Risk 4).

## Rust worker
```bash
cargo run --manifest-path rust/media-worker/Cargo.toml -- checksum photo.jpg
cargo run --manifest-path rust/media-worker/Cargo.toml -- thumb in.jpg out.jpg 720
cargo run --manifest-path rust/media-worker/Cargo.toml -- exif photo.jpg
cargo test  --manifest-path rust/media-worker/Cargo.toml
```
→ skipped: libvips/Axum/SQLx/Tokio, add when benchmark (§10) or job contract proves need. `common/` crate + `patches/` deferred until first upstream patch exists.

## Deploy
See `docs/DEPLOYMENT.md`. License note: upstream AGPL-3.0 (§16) — review before distributing / serving modified version over network.
