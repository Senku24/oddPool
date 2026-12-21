# Components — context

**Purpose:** Reusable comic-style views and button styles.
**Status:** in progress
**Owner phase:** P4-01 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| ComicSurface.swift | Outline, corner and hard shadow; pressed, disabled and Increase Contrast states |
| ComicButtonStyle.swift | Primary and secondary 56 pt buttons |
| PanelButtonStyle.swift | A whole panel as a button |
| PoolChip.swift | Yellow pool pill |
| Sticker.swift | Tilted SAMPLE / PINNED sticker |
| Badge.swift | Change pill, always words |
| ChangedValue.swift | A number that differs from the plan |
| StatTile.swift | Label and value tile |
| FlowLayout.swift | Wrapping row; children wider than the row wrap their text |
| HalftoneCorners.swift | Corner dots, off with Increase Contrast or Reduced effects |
| ScreenBackground.swift | Canvas colour plus halftone |

## Rules for this folder
- No feature logic and no feature strings.

## Depends on / used by
- Depends on: Tokens
- Used by: App/Features

## Related docs
- design.md §5
