# design/tokens — context

**Purpose:** Design tokens: Ink #101C34, Paper #FFF8E8, Water #56DFF4, Cap #FFDA44, Punch #FF795D, Go #9BE88E, Night #081323, dark-mode mapping, type scale, spacing, outlines, corners, shadows.
**Status:** stable (v1.2, design.md §2–§4)
**Owner phase:** P1-01/02 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| tokens.json | Machine-readable tokens (generated; source for DesignSystem) |
| contrast.md | Contrast ratios for every pair (generated; all pass) |
| tokens-sheet.svg | Visual token sheet |

## Rules for this folder
- Token names are stable identifiers used in Swift; renaming requires updating DesignSystem.
- Body text pairs ≥ 4.5:1.

## Depends on / used by
- Depends on: —
- Used by: App/DesignSystem

## Related docs
- app.md §06, Apple_Guidelines.md §5.3
