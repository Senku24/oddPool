# docs/data — context

**Purpose:** Field-level documentation of every persisted file (library.json, draft.json, deck-position.json, widget-snapshot.json) and migrations.
**Status:** not started
**Owner phase:** P5 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| schema.md | (created in P5-01) Current schema, field meanings, units, examples |
| migrations.md | (created with first migration) History of schemaVersion bumps |

## Rules for this folder
- schema.md must match the Codable types exactly; update in the same commit as any schema change.
- Document units (ticks, seconds) for every numeric field.

## Depends on / used by
- Depends on: Packages/OddPoolCore, App/Persistence
- Used by: Persistence code, agents

## Related docs
- plan.md §8, agents.md §8
