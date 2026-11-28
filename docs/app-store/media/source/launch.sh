#!/bin/bash
set -euo pipefail
device="${1:?usage: launch.sh <simulator udid> [fresh] [extra launch arguments...]}"
shift
build_root="${TAYCANCOMPANION_BUILD_ROOT:-$HOME/Library/Developer/TaycanCompanionBuild-media}"
app="$build_root/Debug/Build/Products/Debug-iphonesimulator/TaycanCompanion.app"
bundle=com.byescaleira.taycancompanion
if [ "${1:-}" = fresh ]; then
  shift
  xcrun simctl uninstall "$device" "$bundle" 2>/dev/null || true
  xcrun simctl install "$device" "$app"
fi
xcrun simctl status_bar "$device" override --time 9:41 --dataNetwork wifi --wifiMode active \
  --wifiBars 3 --cellularMode active --cellularBars 4 --batteryState charged --batteryLevel 100
xcrun simctl ui "$device" appearance "${TAYCANCOMPANION_APPEARANCE:-light}"
xcrun simctl terminate "$device" "$bundle" 2>/dev/null || true
xcrun simctl launch "$device" "$bundle" \
  -taycancompanion.developer.showcase YES \
  -AppleLanguages "(${TAYCANCOMPANION_LANGUAGE:-en})" -AppleLocale "${TAYCANCOMPANION_LOCALE:-en_US}" "$@"
