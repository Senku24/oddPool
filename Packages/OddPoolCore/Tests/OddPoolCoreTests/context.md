# OddPoolCoreTests — context

**Purpose:** Acceptance fixtures (app.md §05), property tests, optimized-vs-exhaustive solver comparison, parser and pace tests.
**Status:** stable (P3 done 2026-12-21)
**Owner phase:** P3-08 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| SolverVersionTests.swift | Package smoke test |
| DistanceTests.swift | Tick constants, checked arithmetic, Codable shape, walls |
| NumberInputParserTests.swift | Locale parsing (en/de/fr), grouping, ⅓, rejections, yard exactness |
| InputValidationTests.swift | §05 bounds on pool, set, workout |
| ConversionFixtureTests.swift | app.md §05 / plan.md §7.5 acceptance fixtures — do not edit expected values |
| WorkoutConversionTests.swift | Wall parity across rows, full 5-row demo, overrides |
| ConversionPropertyTests.swift | Seeded property tests (incl. every warning rule), exhaustive-search oracle (BruteForceSolver) over metre, yard and ⅓ sources up to 200 reps, SplitMix64 generator |
| PaceCalculatorTests.swift | 400 m in 8:00 fixture, rounding, rejections |
| DistanceFormatterTests.swift | Exact, thirds, ≈, signs, parser round trip |
| WidgetSnapshotTests.swift | Snapshot from a plan, JSON keys, newer-schema refusal |

## Rules for this folder
- Never change an expected fixture value without owner approval.
- Seeded random generators only (deterministic).

## Depends on / used by
- Depends on: —
- Used by: —

## Related docs
- plan.md §7.5, §10
