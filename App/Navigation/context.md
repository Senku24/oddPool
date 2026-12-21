# App/Navigation — context

**Purpose:** The app's links, used by the widgets and the Live Activity.
**Status:** in progress
**Owner phase:** P6-05, P7-05 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| WorkoutLink.swift | `oddpool://deck/<uuid>`, `summary/<uuid>`, `done/<uuid>` and `saved`, read and written. Also compiled into OddPoolWidgets |

## Depends on / used by
- Depends on: —
- Used by: App/Root (`AppModel+Links` opens them), OddPoolWidgets

## Related docs
- app.md §07
