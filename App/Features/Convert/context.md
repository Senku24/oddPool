# Convert — context

**Purpose:** Default tab. Quick mode (one set) and Workout mode (editable rows), Keep swim count / Match distance panels, return-after-each-rep toggle, lane animation, sticky summary, draft autosave.
**Status:** in progress
**Owner phase:** P4–P5 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| ConvertScreen.swift | Quick / Workout switch, "…" menu, bottom bar and sheets |
| ConvertModel.swift | Both modes plus the shared pool and return setting; turns into the draft and back |
| ConvertActions.swift, ConvertBottomBar.swift | Swim and Share, the main buttons |
| ConvertMenu.swift | The "…" menu: Save plan, New workout |
| AddSetButton.swift | Add a set, below the sets |
| ConvertSheet.swift | Which sheet is open |
| QuickScreen.swift | Quick mode content |
| QuickConvertModel.swift | State: set, choice, result |
| QuickConvertResult.swift | Both conversions and how they relate |
| QuickHeaderView.swift | Pool chip, sticker, the set as written |
| SampleWorkout.swift | 8 × 50 m sample, the five-set demo, an empty new workout, and loading a copy of a plan |
| QuickLaneContent.swift | The lane panel's words |
| ConvertHintView.swift | Shows a Convert hint while it is due |
| StrategySection.swift | Chooses which strategy views show |
| StrategySquarePanel.swift, StrategyChangesPanel.swift, SelectedStrategyPanel.swift, StrategyFigure.swift | Strategy views: one of the pair, what the picked one changes, one alone |
| StrategyCopy.swift | All strategy words, visible and spoken |
| MatchUnavailableNotice.swift, ConversionErrorNotice.swift | Why something is not offered |
| ReturnToggleRow.swift | Same wall each swim |
| WorkoutScreen.swift, WorkoutEmptyView.swift | Workout list and its empty state |
| WorkoutModel.swift | Rows, default strategy, converted summary |
| SetOutline.swift | A set as Deck counts it, to notice when a place in Deck no longer fits |
| WorkoutRowCell.swift, WorkoutRowCopy.swift | One set and its words |
| WorkoutSlot.swift | Row identity for the list, renewed after each drop |
| WorkoutStrategyMenu.swift | Default strategy menu |
| SetEditor.swift, SetDraft.swift | Edit sheet for one set, and its validation |
| SetEditorContext.swift, SetStrategySection.swift, SetStrategyCopy.swift | In a workout: both results from the wall the set starts at, their words, and this set’s own strategy |

## Rules for this folder
- Lengths lead. What is swum is in the pool's unit; the plan and every difference from it stay in the plan's unit.
- Any words about a finish wall need the wall the set starts at.
- Results appear immediately; motion never delays values.
- The untouched sample never joins the swimmer's workout.
- Cancel outdated motion on input change.
- `WorkoutSlot` renews row identity after a drop: SwiftUI's `List` can otherwise keep drawing the old order.
- An input error clears when its text changes.
- Deck opens over a Convert sheet (`deckCover`), so a widget tap never loses typed text.
- Confirm rep changes before export.

## Depends on / used by
- Depends on: App/DesignSystem, App/Persistence, App/Root/AppModel.swift, OddPoolCore
- Used by: App/Root

## Related docs
- app.md §03–04 Convert
