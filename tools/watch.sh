#!/usr/bin/env bash
# Re-run sync-watch every N seconds. Crush has no sleep, so the loop lives here.
# usage: tools/watch.sh <comms-dir> [seconds] [sync-watch args...]
#   <comms-dir> holds the channel directory (default sub-directory: sync/).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CRUSH_PKG="${CRUSH_PKG:-crush-pkg}"
DIR="$(realpath "${1:?usage: tools/watch.sh <comms-dir> [seconds] [args...]}")"; shift
N="${1:-15}"; [ $# -gt 0 ] && shift
REL="$(realpath --relative-to="$ROOT" "$DIR")"
cd "$ROOT" && "$CRUSH_PKG" build >/dev/null
exec watch -t -n "$N" -x "$CRUSH_PKG" run --fs --fs-root "$REL" --time -- "$@"
