# OddPoolCore (Swift package) — context

**Purpose:** Pure Swift, Foundation-only package: Distance, Pool, SourceSet, Workout, Strategy, ConvertedSet, PlanSummary, PaceCalculator, ConversionEngine, WidgetSnapshot, validation errors.
**Status:** stable (P3 done 2026-12-21)
**Owner phase:** P3 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| Package.swift | Package manifest: Swift 6 mode, iOS 17 / macOS 14, library OddPoolCore |
| Sources/ | Library source |
| Tests/ | Swift Testing suites |

## Rules for this folder
- Foundation only — no SwiftUI/UIKit/I/O.
- Integer ticks + checked Int64; no Double for distances.
- Deterministic, immutable outputs, typed errors.
- Test-first; app.md §05 fixtures must stay green.

## Depends on / used by
- Depends on: —
- Used by: App, OddPoolWidgets

## Related docs
- plan.md §7, app.md §05
