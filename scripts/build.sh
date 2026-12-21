#!/bin/sh
# Build the app and widget for the Simulator. Usage: scripts/build.sh [Debug|Release]
# Release treats warnings as errors (plan.md P2-05).
set -eu
cd "$(dirname "$0")/.."
CONFIG="${1:-Debug}"
set -x
xcodebuild build -project OddPool.xcodeproj -scheme OddPool -configuration "$CONFIG" \
  -destination "generic/platform=iOS Simulator" -quiet
