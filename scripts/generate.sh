#!/bin/bash
set -euo pipefail
project_root="$(cd "$(dirname "$0")/.." && pwd)"
fonts="false"
if compgen -G "$project_root/Assets/Porsche/Fonts/PorscheNext*" > /dev/null; then fonts="true"; fi
xcodegen_binary="$("$project_root/scripts/install-xcodegen.sh")"
TAYCANCOMPANION_PORSCHE_FONTS="$fonts" "$xcodegen_binary" generate --quiet --spec "$project_root/project.yml" \
  --project "$project_root/TaycanCompanion" --use-cache \
  --cache-path "$project_root/.tools/xcodegen/cache"
