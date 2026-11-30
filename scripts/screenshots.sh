#!/bin/bash
set -euo pipefail
project_root="$(cd "$(dirname "$0")/.." && pwd)"
if [[ -z "${1:-}" ]]; then
  echo "usage: $0 <run-id>" >&2
  exit 2
fi
download="$(mktemp -d)"
trap 'rm -rf "$download"' EXIT
if ! gh run download "$1" --repo byescaleira/taycan-companion --name ui-test-results \
  --dir "$download"; then
  echo "The run $1 has no ui-test-results artifact." >&2
  exit 1
fi
mkdir -p "$project_root/docs/screenshots"
python3 - "$download" "$project_root/docs/screenshots" <<'PY'
import json
import pathlib
import shutil
import sys

source, target = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
copied = 0
for manifest in source.rglob("manifest.json"):
    for test in json.loads(manifest.read_text()):
        for attachment in test.get("attachments", []):
            name = attachment.get("suggestedHumanReadableName", "")
            if not name.startswith("showcase-"):
                continue
            stem = pathlib.PurePath(name.removeprefix("showcase-").split("_")[0]).name
            exported = pathlib.PurePath(attachment.get("exportedFileName", "")).name
            if not stem or not exported or stem.startswith("."):
                continue
            shutil.copyfile(manifest.parent / exported, target / f"{stem}.png")
            print(f"{stem}.png")
            copied += 1
if copied == 0:
    sys.exit("No showcase captures in the artifact.")
PY
