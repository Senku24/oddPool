# Tokens — context

**Purpose:** The design.md §2–§4, §9 tokens in code.
**Status:** in progress
**Owner phase:** P4-01 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| Palette.swift | Semantic colours from the asset catalog; `Palette.Brand` for fixed brand colours |
| OddFont.swift | Type styles and `.oddFont(_:)`; hero sizes grow at most 1.25× |
| Space.swift | Spacing, outline, corner, shadow and target sizes |
| Motion.swift | Animation curves and lane resolve durations |
| MotionPolicy.swift | Reduce Motion / Reduced effects switch; `reducedEffects` environment value |

## Rules for this folder
- The only place literal sizes, colours and durations for shared styles are defined.

## Depends on / used by
- Depends on: Assets.xcassets/Palette
- Used by: All of App

## Related docs
- design.md §2–§4, §9
