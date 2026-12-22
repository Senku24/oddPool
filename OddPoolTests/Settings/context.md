# Settings tests — context

**Purpose:** The stored switches, Reset sample and Erase all data.
**Status:** stable
**Owner phase:** P8 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| PreferencesModelTests.swift | Defaults, storing each change, erasing |
| SettingsActionsTests.swift | Erase all data (also when it fails), Reset sample, Lock Screen off |

## Rules for this folder
- Defaults come from `HintFixtures.defaults()`, never the app's own.

## Depends on / used by
- Depends on: App/Root, OddPoolTests/Root/AppFixtures.swift
- Used by: —

## Related docs
- plan.md P8, app.md §04
