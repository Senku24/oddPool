# App/Features — context

**Purpose:** Feature modules. Each subfolder contains its View(s), @MainActor @Observable view model and feature-local subviews.
**Status:** in progress
**Owner phase:** P4–P8 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| Convert/ | Quick + Workout modes, strategy panels, sticky summary |
| Pools/ | Pool picker/editor sheet |
| Saved/ | Pinned + recent plans |
| Deck/ | Full-screen card deck + summary |
| Share/ | PNG export and preview |
| Pace/ | Pace calculator |
| Settings/ | Preferences, erase data, links |

## Rules for this folder
- A feature may import OddPoolCore, DesignSystem, Persistence protocols — never another feature.

## Depends on / used by
- Depends on: —
- Used by: —

## Related docs
- app.md §04
