#!/usr/bin/env bash
# End-to-end tests: run sync-watch on the fixtures and check its output.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
CRUSH_PKG="${CRUSH_PKG:-crush-pkg}"
cd "$ROOT"
"$CRUSH_PKG" check
run() { "$CRUSH_PKG" run --fs --fs-root tests/fixtures --time -- "$@" 2>&1; }
fail=0
expect() { if grep -qF -- "$2" <<<"$OUT"; then echo "ok: $1"; else echo "FAIL: $1 (missing: $2)"; echo "$OUT"; fail=1; fi; }
reject() { if grep -qF -- "$2" <<<"$OUT"; then echo "FAIL: $1 (unexpected: $2)"; echo "$OUT"; fail=1; else echo "ok: $1"; fi; }

OUT="$(run --since P36500D --width 30)"
expect "alpha table" "== alpha (2)"
expect "beta table" "== beta (1)"
expect "millisecond timestamp" "2026-12-01 10:05:30.250"
expect "offset normalised to UTC" "2026-12-01 10:34:00"
expect "newline flattened and cut" "second message spans lines an~"
expect "text field fallback" "uses text, not body"
expect "bad timestamp warned" "unparsable timestamps channel=alpha count=1"
expect "summary" "channels=2 messages=3"
reject "bad line not shown" "bad timestamp"

OUT="$(run --since P36500D beta)"
expect "single channel" "channels=1 messages=1"
reject "other channel not shown" "== alpha"

OUT="$(run --since PT1M)"
expect "empty window" "channels=0 messages=0"

OUT="$(run --since 10min)"
expect "bad --since rejected" "bad --since"

[ "$fail" = 0 ] && echo "all sync-watch tests passed"
exit "$fail"
