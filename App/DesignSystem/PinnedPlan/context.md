# PinnedPlan — context

**Purpose:** The small widget's face. The widget shows it, and the app previews it after a pin.
**Status:** in progress
**Owner phase:** P7-03 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| PinnedPlanSmallView.swift | Pool chip, total lengths, distance and Flip; and the widget's background |
| FittingNumeral.swift | A number at the largest size that fits, never cut short |
| PinnedPlanText.swift | "lengths" or "length", and the VoiceOver sentence |

## Rules for this folder
- Extension-safe: the whole folder is also compiled into OddPoolWidgets, so its strings are in both catalogs.
- Never show a plan's title, notes or a pool's name.
- Everything must fit a 148 pt widget (`PinnedPlanSmallViewTests`).

## Depends on / used by
- Depends on: Tokens, Components/HalftoneCorners, Flip, Formatting, OddPoolCore
- Used by: App/Root/PinDoneSheet, OddPoolWidgets

## Related docs
- design.md §13
