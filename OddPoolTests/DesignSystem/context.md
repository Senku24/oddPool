# DesignSystem — context

**Purpose:** Tests for lane routes, geometry, motion and the SVG parser.
**Status:** in progress
**Owner phase:** P4 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| LaneRouteTests.swift | Rows, compression and finish |
| LaneRouteGeometryTests.swift | Points and headings |
| LaneMotionTests.swift | Easing and finish pose |
| SVGPathParserTests.swift | Path commands and errors |
| NumberScaleTests.swift | Steps and limits of the number rulers, and what a drag picks |
| MotionPolicyTests.swift | Reduce Motion fallbacks |
| TotalsBarTests.swift | The difference badge is never cut off |

## Rules for this folder
- Logic, and clipping that can be measured; other looks are checked in the Simulator against design/screens.

## Depends on / used by
- Depends on: App/DesignSystem
- Used by: —

## Related docs
- plan.md §10
