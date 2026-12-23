# Haptics — context

**Purpose:** Haptics policy: success on Save, Pin and Done, a light tap from every card and button, and a tick from a number ruler; never per keystroke.
**Status:** in progress
**Owner phase:** P4-07 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| Haptics.swift | `Haptics` protocol, injected so tests can count calls; `playsHaptics` in the environment for `NumberRuler` |
| PressFeedback.swift | The light tap when a card or button goes down, and a plain button style that has only that |
| SystemHaptics.swift | UIKit implementation with an on/off setting |

## Rules for this folder
- `Haptics` is for success only: Save, Done and Pin. Taps and ruler ticks are SwiftUI's `sensoryFeedback`, behind the same setting.

## Depends on / used by
- Depends on: UIKit
- Used by: AppModel (from P5)

## Related docs
- design.md §9
