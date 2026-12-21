# OddPoolWidgets (WidgetKit extension) — context

**Purpose:** systemSmall, accessoryRectangular, accessoryCircular widgets showing the pinned plan snapshot read from the App Group.
**Status:** not started
**Owner phase:** P7 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| OddPoolWidgetsBundle.swift | `@main` widget bundle |
| PinnedPlanWidget.swift | Pinned-plan widget (small, rectangular, circular) |
| PinnedPlanEntry.swift / PinnedPlanProvider.swift | Single entry, `.never` policy |
| PinnedPlanEmptyView.swift | "No plan pinned" empty state (only state until P7) |
| Info.plist | NSExtension point: WidgetKit |
| PrivacyInfo.xcprivacy | Widget privacy manifest: nothing collected, no required-reason APIs yet |
| Localizable.xcstrings | Widget String Catalog |

## Rules for this folder
- Imports only OddPoolCore + App/DesignSystem/Shared.
- Read-only: never writes data.
- Single timeline entry, .never policy; app triggers reloads.
- containerBackground, rendering modes, widgetAccentable, VoiceOver labels.
- Own PrivacyInfo.xcprivacy.

## Depends on / used by
- Depends on: Packages/OddPoolCore, App/DesignSystem/Shared
- Used by: —

## Related docs
- app.md §07, Apple_Guidelines.md §6
