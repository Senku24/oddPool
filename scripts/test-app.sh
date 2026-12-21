#!/bin/sh
# Run app unit and UI tests in the iOS Simulator. Usage: scripts/test-app.sh ["Simulator name"]
# Default simulator: iPhone 18 Pro (see docs/ios-simulator.md).
set -eu
cd "$(dirname "$0")/.."
SIM="${1:-iPhone 18 Pro}"
set -x
xcodebuild test -project OddPool.xcodeproj -scheme OddPool \
  -destination "platform=iOS Simulator,name=$SIM" -quiet
