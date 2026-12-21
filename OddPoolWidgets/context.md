# OddPoolWidgets (WidgetKit extension) — context

**Purpose:** The workout Live Activity (P6), and systemSmall, accessoryRectangular, accessoryCircular widgets showing the pinned plan snapshot read from the App Group.
**Status:** in progress
**Owner phase:** P6-05, P7 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| OddPoolWidgetsBundle.swift | `@main` widget bundle |
| PinnedPlanWidget.swift | Pinned-plan widget (small, rectangular, circular) |
| PinnedPlanEntry.swift / PinnedPlanProvider.swift | Single entry, `.never` policy |
| PinnedPlanEmptyView.swift | "No plan pinned" empty state (only state until P7) |
| WorkoutActivityWidget.swift | The Live Activity: Lock Screen and Dynamic Island |
| WorkoutLockScreenView.swift | Lock Screen card, and the done card |
| WorkoutExpandedView.swift | Expanded, compact and minimal island views |
| WorkoutActivityParts.swift, GogglesMark.swift | Button, mini lane and the goggles mark |
| WorkoutActivityText.swift | The activity's words, visible and spoken |
| Info.plist | NSExtension point: WidgetKit |
| PrivacyInfo.xcprivacy | Widget privacy manifest: nothing collected, no required-reason APIs yet |
| Localizable.xcstrings | Widget String Catalog |

## Rules for this folder
- Imports only OddPoolCore and the shared files listed in scripts/gen-xcodeproj.py.
- Read-only: never writes data. The Next set button runs in the app's process.
- Single timeline entry, .never policy; app triggers reloads.
- containerBackground, rendering modes, widgetAccentable, VoiceOver labels.
- Own PrivacyInfo.xcprivacy.

## Depends on / used by
- Depends on: Packages/OddPoolCore, shared files from App/DesignSystem, App/LiveActivity and App/Navigation
- Used by: —

## Related docs
- app.md §07, Apple_Guidelines.md §6 and §6A, docs/decisions/0004
