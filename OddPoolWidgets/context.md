# OddPoolWidgets (WidgetKit extension) — context

**Purpose:** The workout Live Activity (P6), and systemSmall, accessoryRectangular, accessoryCircular widgets showing the pinned plan, read from the App Group.
**Status:** in progress
**Owner phase:** P6-05, P7 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| OddPoolWidgetsBundle.swift | `@main` widget bundle |
| PinnedPlanWidget.swift | Pinned-plan widget: picks the view and what a tap opens |
| PinnedPlanAccessoryViews.swift | Lock Screen rectangle and circle |
| PinnedPlanEntry.swift / PinnedPlanProvider.swift | Single entry, `.never` policy; the sample is for the gallery only |
| PinnedPlanEmptyView.swift | "No plan pinned", for each family |
| WorkoutActivityWidget.swift | The Live Activity: Lock Screen and Dynamic Island |
| WorkoutLockScreenView.swift | Lock Screen card, and the done card. Paints its own background |
| WorkoutExpandedView.swift | Expanded, compact and minimal island views |
| WorkoutActivityParts.swift | Button and mini lane |
| WorkoutActivityText.swift | The activity's words, visible and spoken |
| Info.plist | NSExtension point: WidgetKit; App Group ID |
| PrivacyInfo.xcprivacy | Widget privacy manifest: nothing collected, no required-reason APIs |
| Localizable.xcstrings | Widget String Catalog |

## Rules for this folder
- Imports only OddPoolCore and the shared files listed in scripts/gen-xcodeproj.py.
- The small view lives in App/DesignSystem/PinnedPlan, because the app previews it.
- Numbers shrink or words drop when space is short. A number is never truncated.
- Read-only: never writes data. The Next part button runs in the app's process.
- Single timeline entry, .never policy; app triggers reloads.
- containerBackground, rendering modes, widgetAccentable, VoiceOver labels.
- Own PrivacyInfo.xcprivacy.

## Depends on / used by
- Depends on: Packages/OddPoolCore, shared files from App/DesignSystem, App/LiveActivity, App/Navigation and App/Persistence
- Used by: —

## Related docs
- app.md §07, Apple_Guidelines.md §6 and §6A, docs/decisions/0004
