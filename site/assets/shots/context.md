# shots — context

**Purpose:** App screenshots shown on the website.
**Status:** in progress. Three more are planned: `lock-screen`, `share-picture` and `pace`
**Owner phase:** P10-17 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file. The build does not copy it |
| pool.webp, strategies.webp, walls.webp, deck.webp, widgets.webp | The bare screens of App Store pictures 1 to 5, 720 × 1522 px |
| widget.webp | The pinned workout widget alone, 400 × 400 px |

## Rules for this folder
- Do not edit the pictures by hand. `scripts/site-shots.sh` makes them from docs/release/screenshots.
- A planned picture is 900 × 560 px. The build finds it by its name.
- Real screens of the app only, with no private pool or workout names.

## Depends on / used by
- Depends on: docs/release/screenshots, scripts/site-shots.sh
- Used by: site/build.py

## Related docs
- site/context.md
