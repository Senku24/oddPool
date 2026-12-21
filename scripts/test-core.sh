#!/bin/sh
# Run the OddPoolCore package tests (plan.md §10). Usage: scripts/test-core.sh
set -eu
cd "$(dirname "$0")/../Packages/OddPoolCore"
echo "+ swift test (in Packages/OddPoolCore)"
swift test
