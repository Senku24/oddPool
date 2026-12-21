# Formatting — context

**Purpose:** Turns core values into display and spoken text.
**Status:** in progress
**Owner phase:** P4-03 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| DistanceText.swift | Number, short and spoken distances for a locale |
| WallText.swift | Start / Far names, visible and spoken |

## Rules for this folder
- Display only: never parse these strings or compute from them.

## Depends on / used by
- Depends on: OddPoolCore, String Catalog
- Used by: Lane, App/Features

## Related docs
- design/copy/strings.md
