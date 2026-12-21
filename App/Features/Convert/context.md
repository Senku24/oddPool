# Convert — context

**Purpose:** Default tab. Quick mode (target distance + pool) and Workout mode (editable rows), Keep reps / Match distance panels, return-after-each-rep toggle, lane animation, sticky summary, draft autosave.
**Status:** in progress
**Owner phase:** P4–P5 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| ConvertScreen.swift | Quick mode screen |
| QuickConvertModel.swift | State: pool, set, choice, result |
| QuickConvertResult.swift | Both conversions and how they relate |
| SampleWorkout.swift | 8 × 50 m, 20 m pool |
| QuickHeaderView.swift | Pool chip, sticker, the set as written |
| PoolMenu.swift, PoolPresets.swift | Preset pools; replaced by the Pools sheet in P5-06 |
| LanePanel.swift, QuickLaneContent.swift | Lane panel and its words |
| StrategySection.swift | Chooses which strategy views show |
| StrategySquarePanel.swift, SelectedStrategyPanel.swift, OtherStrategyTile.swift, StrategyFigure.swift | Strategy views |
| StrategyCopy.swift | All strategy words, visible and spoken |
| MatchUnavailableNotice.swift, ConversionErrorNotice.swift | Why something is not offered |
| ReturnToggleRow.swift | Return after each rep |
| QuickSetEditor.swift, QuickSetDraft.swift | Edit sheet and its validation |

## Rules for this folder
- Results appear immediately; motion never delays values.
- Cancel outdated motion on input change.
- Save is not shown until P5 can store a plan.
- Confirm rep changes before pin/export.

## Depends on / used by
- Depends on: App/DesignSystem, OddPoolCore
- Used by: App/Root

## Related docs
- app.md §03–04 Convert
