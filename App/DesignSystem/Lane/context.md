# Lane — context

**Purpose:** The lane drawing and its resolve animation.
**Status:** in progress
**Owner phase:** P4-03, P4-06 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| LaneRoute.swift | Which lengths to draw and where the route finishes (exact ticks) |
| LaneRouteGeometry.swift | Route → path, point and heading |
| LaneLayout.swift | Positions of walls, ropes, labels and ghost |
| LaneCanvas.swift | The drawing at one progress value |
| LaneView.swift | Plays the 450–700 ms swim; a new result mid-swim jumps to the end state |
| LaneMotion.swift | Easing and pose along the route |
| LanePanel.swift | The lane in its panel, or bare inside another card |

## Rules for this folder
- `Double`/`CGFloat` is for drawing only; distances stay in ticks.
- The owner supplies the VoiceOver text equivalent.
- Labels stop growing at xxxLarge because the drawing has a fixed height.

## Depends on / used by
- Depends on: Tokens, Flip, OddPoolCore
- Used by: Features/Convert, Features/Deck, OddPoolWidgets (route and geometry)

## Related docs
- design.md §7, §9
