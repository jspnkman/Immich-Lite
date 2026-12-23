#!/usr/bin/env bash
# PRD §10.1/§11.1. Run: idle -> upload -> peak. Usage: bench.sh <label>
set -uo pipefail
LABEL="${1:-run}"; OUT="${BENCH_OUT:-bench-$LABEL-$(date +%F-%H%M).txt}"
{
  echo "label=$LABEL date=$(date -Is)"
  echo "--- free ---"; free -h
  echo "--- health (§11.1 <500ms) ---"
  curl -fsS -o /dev/null -w 'ping total=%{time_total}s\n' http://127.0.0.1:2283/api/server/ping || echo "ping FAILED"
  echo "--- mem top ---"
  if docker ps --format '{{.Names}}' 2>/dev/null | grep -qx immich-lite; then
    docker stats --no-stream --format 'table {{.Name}}\t{{.MemUsage}}\t{{.MemPerc}}\t{{.CPUPerc}}' immich-lite immich-lite-db immich-lite-valkey
  else
    ps aux --sort=-%mem | head -11
    systemctl show immich-web -p MemoryCurrent,MemoryPeak,CPUUsageNSec 2>/dev/null || true
  fi
  echo "--- oom/vmstat ---"; grep -E 'oom_kill|pswp' /proc/vmstat || true
  echo "--- disk ---"; df -h "${UPLOAD_LOCATION:-/mnt/immich/upload}" 2>/dev/null | tail -1
} | tee "$OUT"
echo "saved: $OUT (bandingkan baseline vs lite, workload sama, §19 Task 4)"
