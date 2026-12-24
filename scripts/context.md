# scripts — context

**Purpose:** Developer scripts: test-core.sh, test-app.sh, build.sh, lint.sh, and the generators and store tools below.
**Status:** stable
**Owner phase:** P2-08 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| gen-xcodeproj.py | Regenerates OddPool.xcodeproj; run after adding a folder with a context.md, or a file shared with the widget (`SHARED_FILES`) |
| gen-flip.py | Regenerates the FlipArt+*.swift poses from the design SVGs |
| test-core.sh | `swift test` in Packages/OddPoolCore |
| test-app.sh | The essential app tests in one Simulator (default iPhone 18 Pro), at low priority; shuts it down again |
| build.sh | Simulator build, Debug or Release |
| lint.sh | swift-format lint --strict with the repo `.swift-format`; `--fix` formats first |
| store-screenshots.sh | Takes App Store screenshots 1 to 4 from the app in two Simulators and frames all five into docs/release/screenshots. Slow: it builds and runs UI tests |
| store-frames.swift | Draws the captures into the design/store frames; called by store-screenshots.sh |
| site-shots.sh | Cuts the bare app screens out of the App Store pictures into site/assets/shots. Needs `cwebp`. Run it after new App Store pictures |
| copy-deck.py | Writes the text tables of design/copy/strings.md from the two String Catalogs. Run it after changing a text |
| check-site.py | Checks the built website (site/dist) and the App Store text limits, with "lap" allowed only in `store keywords*` blocks; `--prelaunch` and `--release` also fail on placeholders |

## Rules for this folder
- POSIX shell, no third-party tools, except `cwebp` in site-shots.sh.
- Scripts print the exact commands they run.

## Depends on / used by
- Depends on: —
- Used by: —

## Related docs
- plan.md §5, agents.md §7
