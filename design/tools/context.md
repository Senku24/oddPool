# design/tools — context

**Purpose:** Scripts that generate the Phase 1 design artefacts so every mockup shares one exact token set.
**Status:** in progress
**Owner phase:** P1 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| build_mockups.py | Generates tokens.json, contrast.md, token/flip/component sheets, Flip pose SVGs and screen SVGs |
| build_directions.py | Generates the three alternate directions in design/directions (imports build_mockups) |

## Rules for this folder
- Python 3 standard library only. Run from repo root: `python3 -I design/tools/build_mockups.py`.
- Tokens live at the top of build_mockups.py (BRAND, EXTRA, THEMES, SPACE, TYPE); tokens.json is derived from them.
- `tw()` text widths are calibrated to SF Pro Rounded in the browser; re-calibrate if labels collide.
- Design tooling only: never shipped in the app.

## Depends on / used by
- Depends on: app.md §06
- Used by: design/tokens, design/flip, design/components, design/screens

## Related docs
- design/review-round-1.md
