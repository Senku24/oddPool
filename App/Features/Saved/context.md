# Saved — context

**Purpose:** Pinned plan + recent workouts; rename, duplicate, delete with confirmation, edit a copy for another pool; empty state leads to Convert; recovery banner.
**Status:** in progress
**Owner phase:** P5-07, P6, P7-05 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| SavedScreen.swift | Pinned and recent plans, menu, rename, delete, empty state, the hold hint and the missing-link notice |
| PinnedPlanCard.swift, RecentPlanRow.swift | The two plan views |
| PlanTotals.swift | Lengths, distance and finish wall in words |
| PlanDistance.swift | Distance swum in the pool's unit, with the planned one in its own when it differs |
| PlanSpeech.swift | What VoiceOver says about a plan, with long units |
| SavedDate.swift | Today, Yesterday, weekday or date |
| CopyForPoolSheet.swift | Converts a plan for another pool and saves it as a new plan |
| RecoveryNotice.swift | Damaged-file banner: Try again, Share file |

## Rules for this folder
- Never silently overwrite a saved plan.
- Pinning is offered here only.
- A tap opens Deck without starting it; holding it, or its "…" button, opens the menu.

## Depends on / used by
- Depends on: App/DesignSystem, App/Persistence, App/Root/AppModel.swift, OddPoolCore
- Used by: App/Root

## Related docs
- app.md §04 Saved
