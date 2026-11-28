#!/bin/bash
set -euo pipefail
project_root="$(cd "$(dirname "$0")/.." && pwd)"
if ! grep -q '"TaycanCompanionAudit"' "$project_root/TaycanCompanionKit/Package.swift"; then
  echo "Skipping the data audit: TaycanCompanionKit has no TaycanCompanionAudit target yet (recipe in the byescaleira-sdd tooling-and-ci.md)."
  exit 0
fi
swift build -c release --package-path "$project_root/TaycanCompanionKit" --product TaycanCompanionAudit
"$project_root/TaycanCompanionKit/.build/release/TaycanCompanionAudit" check
