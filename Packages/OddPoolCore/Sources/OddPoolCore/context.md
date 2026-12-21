# OddPoolCore module — context

**Purpose:** Domain types, parser, solver, pace, formatter, widget snapshot.
**Status:** stable (P3 done 2026-12-21)
**Owner phase:** P3 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| LengthUnit.swift | Metres / yards and ticks per unit (300,000 / 274,320) |
| Distance.swift | Exact distance in Int64 ticks; checked add/subtract/multiply; 33⅓ preset; Codable `{"ticks": n}` |
| CheckedMath.swift | Internal overflow-checked Int64 helpers (throw `.overflow`, never trap) |
| Wall.swift | Start / Far, `opposite`, `after(lengths:)` parity |
| InputField.swift | Which field an error belongs to (for focus) |
| ValidationError.swift | Typed input and overflow errors |
| InputLimits.swift | app.md §05 product bounds |
| NumberInputParser.swift | Locale-aware text → ticks / whole numbers, no Double; ⅓ preset; yard exactness (ADR 0005) |
| Pool.swift | Validated pool length + unit |
| SourceSet.swift | Validated row as written (reps, distance, unit, rest, strategy override) |
| Workout.swift | Validated list of 1–50 rows |
| Strategy.swift | Keep reps / Match distance |
| ConversionOptions.swift | Workout strategy + Return after each rep |
| ConversionWarning.swift | Changes to disclose (reps, rep distance, aggregate rest, >10%, Match fallback) |
| CandidateSearch.swift | Internal §05 candidate generation, filter and ranking key |
| ConversionEngine.swift | Converts a set or a workout; carries the finish wall across rows |
| ConvertedSet.swift | One converted row: reps, lengths per rep, actual, delta, warnings |
| ConvertedRow.swift | A converted row with its start and finish walls |
| PlanSummary.swift | Workout totals and final wall |
| PaceCalculator.swift / PaceResult.swift | Integer pace per reference distance, half-up rounding, minute carry |
| DistanceFormatter.swift / FormattedDistance.swift | Ticks → locale text; ⅓ ⅔; `≈` for rounded values; signed deltas with U+2212 |
| WidgetSnapshot.swift | Pinned-plan snapshot for the App Group (planned totals only), versioned JSON |
| SolverVersion.swift | Rules version stored with saved results (plan.md §8.2) |

## Rules for this folder
- Never edit the solver without re-running the §05 fixtures and the brute-force comparison.
- One primary type per file.
- /// doc comments on all non-private API, including units.

## Depends on / used by
- Depends on: —
- Used by: App (P4+), OddPoolWidgets (P7)

## Related docs
- plan.md §7.4
