# Number — context

**Purpose:** The one way to enter a number: type it, or pull a lane rope to it.
**Status:** stable
**Owner phase:** P8-04 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| NumberField.swift | The control features use: big text field over the ruler. The text is the only source |
| NumberRuler.swift | The ruler with Flip, its tick haptic and VoiceOver's adjustable action |
| NumberScale.swift | The values a ruler offers, as exact integers, and their text. Scales for reps, rest, swim distance, pool length, minutes and seconds |
| RulerDrag.swift | Which steps one drag picks and where it stops. Pure and tested |
| RulerLayout.swift | Sizes and drawing |
| RulerScroller.swift | Native scrolling (UIKit), so only the swimmer's own scroll can change a number |

## Rules for this folder
- Every numeric input in the app uses `NumberField`.
- Never change a typed value until the swimmer scrolls; never clamp it.
- Values are `Int64`; floating point only places things on screen.

## Depends on / used by
- Depends on: OddPoolCore, `Tokens`, `Components`, `Flip`, `Formatting`, `Haptics`
- Used by: Convert (`SetEditor`), Pools (`CustomPoolScreen`), Pace (`PaceScreen`)

## Related docs
- design.md §5 NumberField, §9, §10
