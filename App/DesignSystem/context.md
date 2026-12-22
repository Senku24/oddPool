# App/DesignSystem — context

**Purpose:** SwiftUI implementation of design.md: palette, typography, spacing, Panel, StatTile, PoolChip, LaneView, FlipShape, Stamp, MotionPolicy, haptics policy.
**Status:** in progress
**Owner phase:** P4-01+ (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| Tokens/ | Colours, type, spacing, motion |
| Haptics/ | Success-only haptics |
| Number/ | The number field and its lane-rope ruler |
| Components/ | Panels, buttons, badges, chip, sticker |
| Formatting/ | Distance and wall text |
| Flip/ | Mascot art and view |
| PinnedPlan/ | The small widget's face, shared by the widget and the pin sheet |
| Lane/ | Lane drawing and animation |

## Rules for this folder
- Single source of visual tokens for app and widgets.
- Extension-safe files are also compiled into OddPoolWidgets: Flip/, PinnedPlan/, HalftoneCorners, DistanceText, WallText, LaneRoute, LaneRouteGeometry, MotionPolicy, OddFont, Palette and Space. The list is in scripts/gen-xcodeproj.py.
- Every animated component exposes a Reduce-Motion variant via MotionPolicy.

## Depends on / used by
- Depends on: design.md
- Used by: App/Features, OddPoolWidgets (shared files only)

## Related docs
- design.md, app.md §06
