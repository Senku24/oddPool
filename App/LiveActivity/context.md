# LiveActivity — context

**Purpose:** The app side of the workout Live Activity: what it shows, when it runs, and its one button.
**Status:** in progress
**Owner phase:** P6-05 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| WorkoutActivityAttributes.swift | Fixed and changing content. Also compiled into OddPoolWidgets |
| NextSetIntent.swift, NextSetAction.swift | The Next set / Done button and what it calls in the app. Also compiled into OddPoolWidgets |
| WorkoutActivityContent.swift | Deck state → activity content |
| WorkoutActivityHosting.swift | Protocol the deck model uses; tests inject a fake |
| WorkoutActivityHost.swift | ActivityKit: start, update, finish (summary for 15 min), clear |
| WorkoutActivityPreferences.swift | The two settings from ADR 0004. `PreferencesModel` stores them |

## Rules for this folder
- Local, silent updates only: no push, alerts or timers.
- No pool names or notes. Long set names are shortened, to stay under ActivityKit's 4 KB.
- The button names its set, so a second tap on an old view cannot skip one.
- The shared files are listed in `SHARED_FILES` in scripts/gen-xcodeproj.py. They import only OddPoolCore and Apple frameworks.

## Depends on / used by
- Depends on: App/Persistence, App/Root/DeckSession.swift, App/DesignSystem/Formatting
- Used by: App/Root/DeckModel.swift, OddPoolWidgets (shared files)

## Related docs
- docs/decisions/0004, Apple_Guidelines.md §6A
