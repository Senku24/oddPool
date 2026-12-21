#!/bin/sh
# Lint all Swift with swift-format from the Xcode toolchain (agents.md §6). Usage: scripts/lint.sh [--fix]
set -eu
cd "$(dirname "$0")/.."
FILES=$(find App OddPoolWidgets OddPoolTests OddPoolUITests Packages/OddPoolCore -name '*.swift' -not -path '*/.build/*')
if [ "${1:-}" = "--fix" ]; then
  echo "+ swift format format --in-place --configuration .swift-format <files>"
  # shellcheck disable=SC2086
  swift format format --in-place --configuration .swift-format $FILES
fi
echo "+ swift format lint --strict --configuration .swift-format <files>"
# shellcheck disable=SC2086
swift format lint --strict --configuration .swift-format $FILES
