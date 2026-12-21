# App/Persistence — context

**Purpose:** Serialized actor storing versioned Codable JSON in Application Support with atomic writes; draft store; App Group widget-snapshot writer + WidgetCenter reload.
**Status:** not started
**Owner phase:** P5-01, P7-01 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |

## Rules for this folder
- App is the only writer.
- Decode failure ⇒ preserve bytes + recovery; write failure ⇒ keep in memory + retry.
- Schema change ⇒ bump version + migration + test + docs/data/schema.md.

## Depends on / used by
- Depends on: Packages/OddPoolCore
- Used by: App/Features, App/Root

## Related docs
- plan.md §8, docs/data
