#!/bin/bash
set -euo pipefail
project_root="$(cd "$(dirname "$0")/.." && pwd)"
mode="${1:-}"
platform="${2:-${TAYCANCOMPANION_VERIFY_PLATFORM:-ios}}"
cd "$project_root"

step() {
  echo "==> $*"
  "$@"
}

case "$mode" in
  --quick)
    step scripts/build.sh Debug "$platform"
    step scripts/test.sh --affected
    ;;
  --full)
    step scripts/lint.sh
    step scripts/build.sh Debug ios
    step scripts/test.sh
    step scripts/audit.sh
    ;;
  *)
    echo "usage: $0 --quick [ios] | --full" >&2
    exit 2
    ;;
esac
echo "verify $mode: ok"
