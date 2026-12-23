# App/Features — context

**Purpose:** Feature modules. Each subfolder contains its View(s), @MainActor @Observable view model and feature-local subviews.
**Status:** in progress
**Owner phase:** P4–P8 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| Convert/ | Quick and Workout: enter sets, pick a pool, choose what to keep |
| Pools/ | Pool picker/editor sheet |
| Saved/ | Pinned + recent plans |
| Deck/ | A started workout, one part at a time, and its summary |
| Share/ | Draws the picture and opens the system share sheet |
| Pace/ | Pace calculator |
| Settings/ | Preferences, erase data, links |
| Walkthrough/ | The four first-time steps |

## Rules for this folder
- A feature may import OddPoolCore, DesignSystem, Persistence protocols — never another feature.

## Depends on / used by
- Depends on: —
- Used by: —

## Related docs
- app.md §04
