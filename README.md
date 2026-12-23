# Immich Lite

Lightweight fork of Immich for 1-core / 2GB-target mini server (Debian 13). Fork first, optimize second, rewrite selectively (PRD §18). Full spec: `D:\Download\Immich-Lite-PRD.md` (copy to `docs/PRD.md` when repo is standalone).

## Status
- Baseline pinned: upstream **v4.0.1**, compose diffed vs release asset (`docker compose config` OK).
- `rust/media-worker` — SHA-256 checksum (FR-08), thumbnail, EXIF extraction. `cargo test`: 2 passed.
- `deployment/` — ML omitted, PG19-vectorchord + Valkey9, low-mem tuned, `127.0.0.1:2283`, Nginx example, `Dockerfile.rust`.
- `scripts/` — `server-audit.sh` (§19 Task 2), `bench.sh` (§10), backup/restore/healthcheck. `tests/api/smoke.sh` (AC-01/04).
- Not done (needs server): baseline deploy + peak benchmark, Settings optimization pass, mobile AC-01..15, Rust↔job-queue wiring (Risk 4).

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
