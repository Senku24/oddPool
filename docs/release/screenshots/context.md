# docs/release/screenshots — context

**Purpose:** The App Store screenshots, made from the real app.
**Status:** 1 to 4 taken on 2026-12-23 with the screens of P10-13, then 3 and 4 again with the words of ADR 0010; number 5 still matches the widget, which the owner checked on an iPhone on 2026-12-24. All ten are in App Store Connect
**Owner phase:** P10-04 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| large-01-pool.png … large-05-widgets.png | 1320 × 2868 px, for the 6.9-inch iPhone |
| medium-01-pool.png … medium-05-widgets.png | 1206 × 2622 px, for the 6.3-inch iPhone |
| capture-large-05-widgets.png, capture-medium-05-widgets.png | The bare Home Screen pictures behind number 5. Not for upload |

## Rules for this folder
- Do not edit the pictures by hand. `scripts/store-screenshots.sh` makes 1 to 4 and puts all five in their frames.
- Lighter for the Mac than the script, and how the pictures of 2026-12-23 were taken: one Simulator at a time, launch an existing Debug build with `ODDPOOL_TEST_STORAGE` pointing to a folder with the `draft.json` of StoreScreenshotTests, tap through the same steps, `xcrun simctl io <device> screenshot`, then `scripts/store-frames.swift`. The script itself has not been run since its test was rewritten for P10-13.
- Take them again after any change to Convert, Deck, the widget or the captions. Then run `scripts/site-shots.sh`, so the website shows the same screens.
- Number 5 is taken by hand, because a test cannot add a widget. On the iPhone 18 Pro Max and iPhone 18 Pro Simulators:
  1. Enter a workout and tap Save. Then Saved, "…" on the plan, Pin plan, and confirm.
  2. On the Home Screen page with OddPool, touch and hold, Edit, Add Widget, OddPool, Add Widget.
  3. Set the clock to 9:41 with `xcrun simctl status_bar`, as in the script.
  4. `xcrun simctl io <device> screenshot docs/release/screenshots/capture-<large|medium>-05-widgets.png`, then run the script.

## Depends on / used by
- Depends on: scripts/store-screenshots.sh, scripts/store-frames.swift, OddPoolUITests/StoreScreenshotTests.swift, design/store
- Used by: docs/release/app-store-connect.md, scripts/site-shots.sh (the website pictures)

## Related docs
- Apple_Guidelines.md §3, plan.md Phase 10
