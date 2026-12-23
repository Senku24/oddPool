# Convert — context

**Purpose:** Default tab. Quick (one line such as 8 × 50 m) and Workout (up to 50 of them): enter sets, pick a pool, choose what to keep, then start, save or share.
**Status:** in progress
**Owner phase:** P4–P5 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| ConvertScreen.swift | Share, the Quick / Workout switch, Settings, the sideways swipe, the bottom bar and the sheets |
| ConvertModel.swift | Both modes plus the shared pool and finish setting; turns into the draft and back |
| ConvertDraft+Replacing.swift | An empty draft, an empty workout, and a copy of a plan |
| ConvertBottomBar.swift | Add sets (Add workouts in Workout), Save and Start workout |
| ConvertSheet.swift | Which sheet is open |
| QuickScreen.swift | Quick mode: the two cards, then what to keep |
| QuickConvertModel.swift | State: sets, choice, result, and whether anything was entered yet |
| QuickConvertResult.swift | Both conversions and how they relate |
| SetCard.swift, PoolCard.swift, PoolLane.swift | "Your sets", "Your pool", and the words of the lane in it |
| StrategySection.swift | "What do you want to keep?": which cards show |
| StrategyCard.swift, OnlyFitCard.swift, StrategyFigure.swift | One of the two choices; the only one; their big numbers |
| StrategyCopy.swift | All words of a choice, visible and spoken |
| MatchUnavailableNotice.swift, ConversionErrorNotice.swift | Why something is not offered |
| ReturnToggleRow.swift | Always finish where I start |
| WorkoutScreen.swift, WorkoutEmptyView.swift | Workout list and its empty state |
| WorkoutModel.swift | Rows, default choice, converted summary |
| SetOutline.swift | A set as Deck counts it, to notice when a place in Deck no longer fits |
| WorkoutRowCell.swift, WorkoutRowCopy.swift | One set and its words |
| WorkoutSlot.swift | Row identity for the list, renewed after each drop |
| WorkoutStrategyMenu.swift | What to keep, for the whole workout |
| SetEditor.swift, SetDraft.swift | "Change sets" sheet, and its validation |
| SetEditorContext.swift, SetStrategySection.swift, SetStrategyCopy.swift | In a workout: both results from the wall the set starts at, their words, and this set's own choice |

## Rules for this folder
- Figures read sets × distance with the lengths beside them. What is swum is in the pool's unit; the plan and every difference from it stay in the plan's unit.
- Say each fact once per screen (ADR 0009).
- Any words about a finish wall need the wall the set starts at.
- Results appear immediately; motion never delays values.
- An empty first screen never joins the workout.
- Cancel outdated motion on input change.
- `WorkoutSlot` renews row identity after a drop: SwiftUI's `List` can otherwise keep drawing the old order.
- An input error clears when its text changes.
- Deck opens over a Convert sheet (`deckCover`), so a widget tap never loses typed text.
- Every change to sets, distance or rest is written on the card that causes it.

## Depends on / used by
- Depends on: App/DesignSystem, App/Persistence, App/Root/AppModel.swift, OddPoolCore
- Used by: App/Root

## Related docs
- app.md §03–04 Convert
