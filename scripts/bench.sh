#!/usr/bin/env bash
# PRD §10.1/§11.1 baseline vs optimized comparison. Run: idle -> upload -> peak.
# Usage: ./scripts/bench.sh <label>   e.g. baseline / lite
set -uo pipefail
LABEL="${1:-run}"
OUT="${BENCH_OUT:-bench-$LABEL-$(date +%F-%H%M).txt}"
{
  echo "label=$LABEL date=$(date -Is)"
  echo "--- free ---"; free -h
  echo "--- health timing (§11.1 <500ms LAN) ---"
  curl -fsS -o /dev/null -w 'ping total=%{time_total}s\n' http://127.0.0.1:2283/api/server/ping || echo "ping FAILED"
  echo "--- docker stats (RSS/peak proxy) ---"
  docker stats --no-stream --format 'table {{.Name}}\t{{.MemUsage}}\t{{.MemPerc}}\t{{.CPUPerc}}' immich-lite immich-lite-db immich-lite-valkey 2>/dev/null || echo "containers not running"
  echo "--- oom/vmstat ---"; grep -E 'oom_kill|pswp' /proc/vmstat || true
  echo "--- disk ---"; df -h "${UPLOAD_LOCATION:-/mnt/immich/upload}" 2>/dev/null | tail -1
} | tee "$OUT"
echo "saved: $OUT  (compare baseline vs lite on same workload, §19 Task 4)"
