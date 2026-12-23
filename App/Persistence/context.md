# App/Persistence — context

**Purpose:** Stores saved plans, pools and the draft as versioned JSON in Application Support, through one actor with atomic writes. Also writes the widget's snapshot to the App Group.
**Status:** in progress
**Owner phase:** P5-01, P6-02, P7-01 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| Library.swift, SavedPlan.swift, ConfirmedResult.swift, StoredPool.swift | What `library.json` holds |
| ConvertDraft.swift | What `draft.json` holds |
| DeckPositions.swift | What `deck-position.json` holds |
| PlanSet.swift | One saved set as it will be swum, and a plan's totals |
| WorkoutRow.swift | One set with an identity and label |
| RepChange.swift | A row whose number of sets changed, for the question before a pin |
| PlanStoring.swift | Protocol the app model uses; tests inject a fake |
| LibraryStore.swift | The actor that reads and writes the three files, sets damaged ones aside and recovers them |
| VersionedFile.swift, SchemaMigrator.swift | Schema version check and step-by-step migrations, declared by each file type; JSON coders |
| WidgetSnapshotWriter.swift | The only writer of `widget-snapshot.json`; reloads the widget when it changed |
| WidgetSnapshotFile.swift | Where that file is, and reading it. Also compiled into OddPoolWidgets |
| WidgetSnapshot+Plan.swift | A saved plan as a snapshot |
| StoreError.swift | Why a read or write failed |

## Rules for this folder
- App is the only writer.
- `widget-snapshot.json` only repeats the library, so a damaged one is replaced, not kept.
- Decode failure ⇒ preserve bytes + recovery; write failure ⇒ keep in memory + retry.
- Schema change ⇒ bump version + migration + test + docs/data/schema.md.

## Depends on / used by
- Depends on: Packages/OddPoolCore
- Used by: App/Features, App/Root

## Related docs
- plan.md §8, docs/data
