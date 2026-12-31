#!/usr/bin/env bash
# Installs a built app on a running emulator or simulator and walks through it.
#   scripts/device-check.sh android path/to/app-release.apk
#   scripts/device-check.sh ios path/to/Atlan.app
# Needs Maestro (https://maestro.dev). Screenshots land in device-check/<platform>.
set -uo pipefail
cd "$(dirname "$0")/.."

# Maestro's own two minutes are too short for a busy Mac.
export MAESTRO_DRIVER_STARTUP_TIMEOUT=600000

platform=$1
app=$2
flows=$PWD/.maestro
out=$PWD/device-check/$platform
mkdir -p "$out"
cd "$out"

set_text_size() { # default | largest
  if [ "$platform" = android ]; then
    adb shell settings put system font_scale "$([ "$1" = largest ] && echo 2.0 || echo 1.0)"
  else
    xcrun simctl ui booted content_size \
      "$([ "$1" = largest ] && echo accessibility-extra-extra-extra-large || echo large)"
  fi
}

# Maestro losing the device, not a check that failed.
LOST_DEVICE='DeviceUnreachableException|DriverTimeoutException|Unable to launch app'

walk() { # flow, attempt
  local debug=$out/maestro-$1-$2
  mkdir -p "$debug"
  maestro test --debug-output "$debug" --flatten-debug-output "$flows/$1.yaml" 2>&1 | tee "$debug/output.log"
}

run_flow() {
  local attempt=1
  walk "$1" 1 && return
  if grep -qrE "$LOST_DEVICE" --include='*.log' "$out/maestro-$1-1"; then
    echo "Maestro lost the device during $1. Starting it again, once."
    attempt=2
    walk "$1" 2 && return
  fi
  local log=$out/maestro-$1-$attempt/maestro.log
  grep -A 3 '\[ERROR\]' "$log" | cut -c1-300 | tail -n 20
  grep -iE 'tapping (at|on)|swipe' "$log" | cut -c1-300 | tail -n 60
  # Tells an app that never settles from a computer that is only slow.
  echo "Busiest programs when $1 failed:"
  ps -Ao pcpu,comm | sort -rn | head -n 8
  maestro hierarchy > "$out/$1-at-failure.json"
  echo "On screen when $1 failed, with where it was:"
  grep -E '"(text|accessibilityText|bounds)" *: *"[^"]+"' "$out/$1-at-failure.json" | tr -s ' '
  return 1
}

if [ "$platform" = android ]; then
  adb install -r "$app" || exit 1
  # A phone that has only just started can refuse to open an app.
  timeout 180 adb shell am wait-for-broadcast-idle
  adb logcat -c
else
  xcrun simctl install booted "$app" || exit 1
  # The first launch after a start is slow, and Maestro gives up on it.
  xcrun simctl launch booted com.atlanperformance.atlan.rn || exit 1
fi

failed=0
run_flow first-week || failed=1
set_text_size largest
run_flow largest-text || failed=1
set_text_size default

if [ "$platform" = android ]; then adb logcat -d '*:E' > "$out/errors.log"; fi
exit $failed
