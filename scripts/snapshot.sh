#!/bin/bash
set -euo pipefail
project_root="$(cd "$(dirname "$0")/.." && pwd)"
references="$project_root/TaycanCompanionKit/Tests/TaycanCompanionSnapshotTests/__Snapshots__"
if [[ "${1:-}" != "--download" || -z "${2:-}" ]]; then
  echo "usage: $0 --download <run-id>" >&2
  echo "Record first: run the CI workflow by hand with record_snapshots set to true." >&2
  exit 2
fi
download="$(mktemp -d)"
trap 'rm -rf "$download"' EXIT
if ! gh run download "$2" --repo byescaleira/taycan-companion --name snapshot-references \
  --dir "$download"; then
  echo "The run $2 has no snapshot-references artifact." >&2
  exit 1
fi
mkdir -p "$references"
rsync -a --delete "$download/" "$references/"
git -C "$project_root" status --short -- "$references"
