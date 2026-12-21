# Haptics — context

**Purpose:** Haptics policy: success only, on Save, Pin and Done; never per keystroke.
**Status:** in progress
**Owner phase:** P4-07 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| Haptics.swift | `Haptics` protocol, injected so tests can count calls |
| SystemHaptics.swift | UIKit implementation with an on/off setting |

## Rules for this folder
- Call sites are Save (P5), Done (P6) and Pin (P7). Convert input never holds a `Haptics`.

## Depends on / used by
- Depends on: UIKit
- Used by: AppModel (from P5)

## Related docs
- design.md §9
