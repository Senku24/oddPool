# Pace — context

**Purpose:** Distance + elapsed time → pace per 100 m/100 yd and per pool length. Uses OddPoolCore.PaceCalculator.
**Status:** stable
**Owner phase:** P8-01 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| PaceScreen.swift | The tab: distance, time, result or what is missing |
| PaceDraft.swift | What was typed, checked, and the pace it gives |
| PaceField.swift | One large number with its unit |
| PaceResultPanel.swift | Pace per 100 m or yd and per pool length, with the pool chip |

## Rules for this folder
- Never changes prescribed rest.
- Reject zero/invalid seconds. Show no result while anything is wrong.
- The pool picked here is only for this pace; Convert keeps its own.
- Nothing typed here is stored.

## Depends on / used by
- Depends on: App/DesignSystem, App/Root/AppModel.swift, OddPoolCore
- Used by: App/Root

## Related docs
- app.md §04 Pace
