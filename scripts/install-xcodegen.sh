#!/bin/bash
set -euo pipefail

project_root="$(cd "$(dirname "$0")/.." && pwd)"
version="2.46.0"
checksum="4d9e34b62172d645eed6457cac13fc222569974098ef4ee9c3368bedf0196806"
install_root="$project_root/.tools/xcodegen/$version"
binary="$install_root/xcodegen/bin/xcodegen"

if [[ "$(uname -s)" != Darwin ]]; then
  echo "The pinned XcodeGen distribution requires macOS." >&2
  exit 1
fi

if [[ -x "$binary" ]] && [[ "$("$binary" --version)" == "Version: $version" ]]; then
  printf '%s\n' "$binary"
  exit 0
fi

download_dir="$(mktemp -d "${TMPDIR:-/tmp}/taycancompanion-xcodegen.XXXXXX")"
trap 'rm -rf "$download_dir"' EXIT

curl --fail --location --silent --show-error --retry 3 \
  "https://github.com/yonaskolb/XcodeGen/releases/download/$version/xcodegen.zip" \
  --output "$download_dir/xcodegen.zip"
printf '%s  %s\n' "$checksum" "$download_dir/xcodegen.zip" | shasum -a 256 --check >&2
ditto -x -k "$download_dir/xcodegen.zip" "$download_dir/extracted"
chmod +x "$download_dir/extracted/xcodegen/bin/xcodegen"

if [[ "$("$download_dir/extracted/xcodegen/bin/xcodegen" --version)" != "Version: $version" ]]; then
  echo "Unexpected XcodeGen version in the downloaded archive." >&2
  exit 1
fi

rm -rf "$install_root"
mkdir -p "$install_root"
mv "$download_dir/extracted/xcodegen" "$install_root/xcodegen"
printf '%s\n' "$binary"
