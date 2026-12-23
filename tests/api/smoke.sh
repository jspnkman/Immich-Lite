#!/usr/bin/env bash
# PRD §7.4 / §14 acceptance smoke. Requires running stack + admin creds.
# Usage: BASE=http://127.0.0.1:2283 EMAIL=a@b.c PASS=xxx ./tests/api/smoke.sh
set -uo pipefail
BASE="${BASE:-http://127.0.0.1:2283}"; : "${EMAIL:?}" "${PASS:?}"
J='Content-Type: application/json'
tok=$(curl -fsS -X POST "$BASE/api/auth/login" -H "$J" -d "{\"email\":\"$EMAIL\",\"password\":\"$PASS\"}" | sed -n 's/.*"accessToken":"\([^"]*\)".*/\1/p')
[ -n "$tok" ] || { echo "FAIL AC-01 login"; exit 1; }
echo "ok AC-01 login"
auth=(-H "Authorization: Bearer $tok")
curl -fsS "$BASE/api/server/ping" >/dev/null && echo "ok ping" || echo "FAIL ping"
# AC-02 upload photo (path via UPLOAD_FILE), AC-03 video, AC-08 Range, AC-10 dup checksum:
# ponytail: file upload multipart fields change per version — confirm against pinned OpenAPI before automating further.
echo "manual: upload photo/video in official app, check timeline/album/share/trash (AC-02..AC-10)"
curl -fsS "${auth[@]}" "$BASE/api/assets?take=1" >/dev/null && echo "ok AC-04 timeline list" || echo "FAIL AC-04"
