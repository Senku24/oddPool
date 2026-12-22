#!/bin/sh
# Take the App Store screenshots from the real app in the Simulator and put them in their frames.
# Usage: scripts/store-screenshots.sh [work folder]. Result: docs/release/screenshots.
# The widget picture (05) is taken by hand: see docs/release/screenshots/context.md.
set -eu
cd "$(dirname "$0")/.."
WORK="${1:-$(mktemp -d)}"
OUT=docs/release/screenshots
take() { # <large|medium> <simulator>
  set -x
  xcrun simctl boot "$2" 2>/dev/null || true
  xcrun simctl bootstatus "$2" >/dev/null
  xcrun simctl status_bar "$2" override --time 9:41 --dataNetwork wifi --wifiBars 3 --cellularBars 4 \
    --batteryState charged --batteryLevel 100
  rm -rf "$WORK/$1.xcresult" "$WORK/$1" "$WORK/$1-raw"
  TEST_RUNNER_ODDPOOL_STORE_SHOTS=1 xcodebuild test -project OddPool.xcodeproj -scheme OddPoolScreens \
    -destination "platform=iOS Simulator,name=$2" -parallel-testing-enabled NO -derivedDataPath "$WORK/dd" \
    -resultBundlePath "$WORK/$1.xcresult" -only-testing:OddPoolUITests/StoreScreenshotTests -quiet
  xcrun simctl status_bar "$2" clear
  xcrun xcresulttool export attachments --path "$WORK/$1.xcresult" --output-path "$WORK/$1-raw" >/dev/null
  { set +x; } 2>/dev/null
  mkdir -p "$WORK/$1"
  python3 - "$WORK/$1-raw" "$WORK/$1" <<'PY'
import json, shutil, sys
raw, out = sys.argv[1:]
for test in json.load(open(f"{raw}/manifest.json")):
    for item in test["attachments"]:
        name = item["suggestedHumanReadableName"]
        if name[:3] in ("01-", "02-", "03-", "04-"):
            shutil.copy(f"{raw}/{item['exportedFileName']}", f"{out}/{name.split('_')[0]}.png")
PY
  [ -f "$OUT/capture-$1-05-widgets.png" ] && cp "$OUT/capture-$1-05-widgets.png" "$WORK/$1/05-widgets.png"
  swift scripts/store-frames.swift "$WORK/$1" "$OUT" "$1"
}
take large "iPhone 18 Pro Max"
take medium "iPhone 18 Pro"
