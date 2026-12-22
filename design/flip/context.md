# design/flip — context

**Purpose:** Flip the mascot: square-bodied blue pufferfish, oversized goggles, yellow cap, one crooked fin, two-bubble wake. Poses: idle, push-off, turn, landing, puzzled + single-colour silhouette.
**Status:** in progress (round 2: Comic Print Flip chosen)
**Owner phase:** P1-04 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| flip-sheet.svg | All poses, silhouettes, size test |
| flip-{idle,pushoff,turn,landing,puzzled}.svg | One pose per file, 240×240 |

## Rules for this folder
- The artwork here is not under the MIT license: see LICENSE-ARTWORK.md at the root.
- Readable at 32 pt.
- SVG paths kept simple so they port to SwiftUI Path.
- No jokes in error states; puzzled pose is for empty/warning states only.

## Depends on / used by
- Depends on: —
- Used by: App/DesignSystem/FlipShape, OddPoolWidgets, design/icon

## Related docs
- app.md §06
