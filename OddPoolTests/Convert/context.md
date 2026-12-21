# Convert — context

**Purpose:** Tests for the Quick convert model, copy and editor.
**Status:** in progress
**Owner phase:** P4 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| ConvertFixtures.swift | Shared pools, sets and en_GB text |
| QuickConvertModelTests.swift | Sample, choice, exact fit, match unavailable, return toggle, no haptics on input |
| StrategyCopyTests.swift | Badges, spoken sentences, announcements |
| QuickLaneContentTests.swift | Lane titles, notes and VoiceOver text |
| QuickSetDraftTests.swift | Editor validation messages |
| PoolPresetsTests.swift | Every preset is valid |

## Rules for this folder
- Expected strings come from design/copy/strings.md.

## Depends on / used by
- Depends on: App/Features/Convert
- Used by: —

## Related docs
- plan.md §10
