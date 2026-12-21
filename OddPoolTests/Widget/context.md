# Widget tests — context

**Purpose:** Tests for the widget snapshot and the small widget.
**Status:** in progress
**Owner phase:** P7-01, P7-03 (see plan.md)

## Contents
| Path | What it is |
| ---- | ---------- |
| `WidgetSnapshotWriterTests.swift` | Writing, removing and reloading only on change, with real temporary files |
| `WidgetSyncTests.swift` | Pin, rename, delete, failed writes and damaged libraries |
| `PinnedPlanSmallViewTests.swift` | Everything fits a 148 pt widget |
| `FakeWidgetWriter.swift` | Records snapshots and can fail |

## Rules for this folder
- Inject fakes; use a `UserDefaults` suite or temporary folder of its own.

## Depends on / used by
- Depends on: `App/Persistence`, `App/Root`, `App/DesignSystem/PinnedPlan`
- Used by: `scripts/test-app.sh`

## Related docs
- plan.md §8.3, design.md §13
