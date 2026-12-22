# Pools — context

**Purpose:** Sheet: 20 m, 25 m, 50 m, 25 yd, custom; 33⅓ m shortcut; localized decimals; optional names; delete keeps saved snapshots.
**Status:** in progress
**Owner phase:** P5-06 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| PoolsSheet.swift | Presets, custom pools, delete. Convert and Pace each say what a pick changes |
| CustomPoolScreen.swift | Length, unit, 33⅓ m shortcut, private name, look-alike comparison |
| CustomPoolDraft.swift | Validates the typed length |

## Rules for this folder
- Distinguish 33, 33.3 and 33⅓.
- Switching pool recomputes from original sets.

## Depends on / used by
- Depends on: App/DesignSystem, App/Root/AppModel.swift, OddPoolCore
- Used by: App/Root

## Related docs
- app.md §04 Pools
