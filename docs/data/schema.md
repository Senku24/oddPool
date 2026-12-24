# Stored data

**Date:** 2026-12-22 · **Status:** current · Source: `App/Persistence`

Files are JSON in `Application Support/OddPool/`. The app is the only writer. Every write is atomic.

| File | Swift type | Written |
| ---- | ---------- | ------- |
| `library.json` | `Library` | After each change to plans, pools or the pin |
| `draft.json` | `ConvertDraft` | Shortly after each edit, and when the app leaves the foreground |
| `deck-position.json` | `DeckPositions` | After each move in Deck |
| `<name>.corrupt-<unix seconds>.json` | original bytes | When a file cannot be decoded. Never overwritten: a second one in the same second gets `-2` |
| `library.recovered-<unix seconds>.json` | original bytes | When Try again opened a set-aside library and merged it |

The App Group container holds one more file, `widget-snapshot.json`, below.

## Common values

| Value | Form |
| ----- | ---- |
| Distance | `{"ticks": Int64}`. 1 m = 300,000 ticks, 1 yd = 274,320 ticks. Never a decimal |
| `unit` | `"m"` or `"yd"`: how the swimmer entered it |
| Date | ISO-8601, whole seconds, UTC |
| `strategy` | `"keepReps"` or `"matchDistance"` |
| Wall | `"start"` or `"far"` |
| Optional | Left out when there is no value; never `null` |

**Pool:** `{"length": Distance, "unit": unit}`, 5–100 m equivalent.

**Row** (one set as written):

| Field | Meaning |
| ----- | ------- |
| `id` | UUID |
| `label?` | Name or stroke. Never empty |
| `reps` | 1–200 |
| `distance` | Distance per rep, 1–10,000 m equivalent |
| `unit` | Unit of `distance` |
| `restSeconds` | Rest after each rep, 0–600 seconds |
| `strategyOverride?` | This set's own strategy |

## library.json

| Field | Meaning |
| ----- | ------- |
| `schemaVersion` | 1 |
| `pools` | Custom pools: `id`, `name?` (private), `pool`, `createdAt` |
| `plans` | Saved plans, below |
| `pinnedPlanId?` | UUID of the pinned plan |

**Plan:**

| Field | Meaning |
| ----- | ------- |
| `id`, `title`, `createdAt`, `updatedAt` | `updatedAt` changes on rename |
| `pool` | The plan's own copy, so deleting a pool changes nothing here |
| `sourceRows` | 1–50 rows, as written |
| `strategy`, `returnAfterEachRep` | The settings used |
| `solverVersion` | Conversion rules used (1) |
| `confirmedResults` | One per row, same order: `rowId`, `reps`, `lengthsPerRep`, `actual` (Distance), `finishWall` |
| `notes?` | Reserved. No screen writes it yet |

A plan is rejected on load, and the file set aside, unless each `rowId` matches its row,
`actual` = reps × lengthsPerRep × pool length, and each `finishWall` follows from the lengths swum
so far, starting at Start.

```json
{
  "schemaVersion": 1,
  "pools": [{"id": "7F76FD46-0CD2-4021-94BC-047E8B6C4372", "createdAt": "2026-12-21T21:18:46Z",
             "pool": {"length": {"ticks": 10000000}, "unit": "m"}}],
  "plans": [{
    "id": "EEA5114B-1AD8-46E2-8052-2B7CE84B2858", "title": "Sample workout",
    "createdAt": "2026-12-21T21:17:48Z", "updatedAt": "2026-12-21T21:17:48Z",
    "pool": {"length": {"ticks": 6000000}, "unit": "m"},
    "sourceRows": [{"id": "0940E4A1-3634-4D59-97A7-8668F3ED8ADB", "label": "Freestyle", "reps": 8,
                    "distance": {"ticks": 15000000}, "unit": "m", "restSeconds": 15}],
    "strategy": "matchDistance", "returnAfterEachRep": false, "solverVersion": 1,
    "confirmedResults": [{"rowId": "0940E4A1-3634-4D59-97A7-8668F3ED8ADB", "reps": 10,
                          "lengthsPerRep": 2, "actual": {"ticks": 120000000}, "finishWall": "start"}]
  }]
}
```

## draft.json

| Field | Meaning |
| ----- | ------- |
| `schemaVersion` | 2 |
| `mode` | `"quick"` or `"workout"` |
| `pool`, `returnAfterEachRep` | Shared by both modes |
| `isEdited` | True after the first change to a set, the pool or Return, so replacing the draft offers Undo |
| `quick` | `row`, `choice?` (strategy picked), `isSample`, `savedPlanId?` |
| `workout` | `rows` (0–50), `strategy`, `isSample`, `savedPlanId?`, `title?` (name of the plan this is a copy of) |

`isSample` in `quick` means nothing was entered yet: the first screen is empty and `row` only holds a placeholder. The name is from when the app opened on a sample. A sample that an older version stored untouched therefore opens as empty. In `workout` it is always false now; an untouched stored sample opens as an empty list.

`savedPlanId` is the plan this content was last saved as. Any change clears it, a change of pool included.

Version 2 (2026-12-22) added `workout.title`. A version 1 draft opens unchanged, without a title.

## deck-position.json

| Field | Meaning |
| ----- | ------- |
| `schemaVersion` | 1 |
| `positions` | One entry per workout left part-way: `planId`, `setIndex` |

`setIndex` counts from 0 and is never 0: a workout at its first set, or finished, has no entry.
`planId` is the saved plan's `id`, or the first row's `id` for a workout that is not saved.
Entries for workouts that no longer exist are removed at launch. An entry is also removed when a set before that place, or the set itself, is changed.

```json
{"schemaVersion": 1, "positions": [{"planId": "DD5B2F80-670F-4DBC-81E9-1C536501A49F", "setIndex": 3}]}
```

## widget-snapshot.json (App Group)

What the widgets show. The app writes it after each library change and at launch, and only when the content differs; then it reloads the widget. No pinned plan means no file.

| Field | Meaning |
| ----- | ------- |
| `schemaVersion` | 1. The widget shows "No plan pinned" for a version it does not know |
| `planId` | The pinned plan, for the link |
| `poolLength`, `poolUnit`, `poolDisplay` | Pool, and as shown ("20 m") |
| `totalLengths`, `totalDistance`, `totalDistanceDisplay` | Confirmed totals, never recalculated |
| `finishWall` | Where the workout ends |
| `generatedAt` | When it was written |

It repeats the library, so a damaged one is replaced, not set aside. It never holds the plan's title, notes or pool name.
While `library.json` cannot be opened, the last snapshot stays.

## UserDefaults keys

| Key | Type | Meaning |
| --- | ---- | ------- |
| `oddpool.hints.seen` | [String] | What was shown already: `walkthrough`, `savedMenu`, `widgetSteps`. Unknown names are kept, such as `makeItYours` and `wallsExplained` from older versions |

No `oddpool.hints.seen` key means a first launch. If plans, pools or an edited draft are already there, the phone was restored from a backup and all of them count as seen.

| Key | Type | Meaning |
| --- | ---- | ------- |
| `oddpool.units` | `"m"` or `"yd"`, default `"m"` | Unit new pools, new workouts and Pace start in. Never converts anything stored |
| `oddpool.haptics` | Bool, default true | Play haptics |
| `oddpool.reducedEffects` | Bool, default false | Calmer animations, no halftone |
| `showsWorkoutOnLockScreen` | Bool, default true | Workout Live Activity |
| `hidesSetNamesOnLockScreen` | Bool, default false | "Set 2" instead of the name |
| `oddpool.rating.firstFinish` | Date | When the first workout was finished. A rating is asked for only from a later day (ADR 0012) |
| `oddpool.rating.askedVersion` | String | App version that last asked for a rating |

## Erase all data

Settings › Erase all data deletes `library.*`, `draft.*` and `deck-position.*`, set-aside and recovered copies included, writes an empty widget snapshot, ends the Live Activity and removes every key above. If a file cannot be deleted, nothing is cleared from memory and the app says so. An empty draft is written afterwards and the walkthrough shows again, as on a first launch.

## Changing the schema

Raise `currentSchemaVersion`, add one step to that file type's `migrations` (keyed by the version it starts from; `SchemaMigrator.renumbered(to:)` when the old file is still valid), add a migration test and update
this file, all in one commit. A file from a newer version is set aside, not opened.
