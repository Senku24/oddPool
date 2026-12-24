#!/bin/sh
# Cuts the bare app screens out of the App Store pictures, for the website.
# Usage: scripts/site-shots.sh   (needs cwebp: brew install webp)
# Run again after the App Store pictures change, then build the site.
set -eu
cd "$(dirname "$0")/.."
source_folder=docs/release/screenshots
target=site/assets/shots
mkdir -p "$target"

# scripts/store-frames.swift draws the screen at x 44, y 212, 352 pt wide, on a 440 pt frame. At 3x that is:
for name in 01-pool 02-strategies 03-walls 04-deck 05-widgets; do
    cwebp -quiet -q 82 -m 6 -sharp_yuv -crop 132 636 1056 2232 -resize 720 0 \
        "$source_folder/large-$name.png" -o "$target/${name#0?-}.webp"
done
# The Home Screen widget alone. The page rounds its corners.
cwebp -quiet -q 86 -m 6 -sharp_yuv -crop 88 296 538 538 -resize 400 0 \
    "$source_folder/capture-large-05-widgets.png" -o "$target/widget.webp"
ls -l "$target"
