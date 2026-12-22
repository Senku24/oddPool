#!/bin/sh
# Run the essential app unit tests in one iPhone Simulator. Usage: scripts/test-app.sh ["Simulator name"]
# Light on purpose: one Simulator, no clones, half the processor cores, low priority, and the
# Simulator is shut down again if this script started it. Interface tests are not part of it.
set -eu
cd "$(dirname "$0")/.."
SIM="${1:-iPhone 18 Pro}"
WAS_BOOTED=$(xcrun simctl list devices booted | grep -cF "    $SIM (" || true)
STATUS=0
echo "+ xcodebuild test -scheme OddPool ($SIM)"
nice -n 10 xcodebuild test -project OddPool.xcodeproj -scheme OddPool \
  -destination "platform=iOS Simulator,name=$SIM" -parallel-testing-enabled NO \
  -maximum-concurrent-test-simulator-destinations 1 -jobs 4 -quiet || STATUS=$?
[ "$WAS_BOOTED" -gt 0 ] || xcrun simctl shutdown "$SIM" 2>/dev/null || true
exit $STATUS
