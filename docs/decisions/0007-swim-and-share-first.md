# 0007 — Swim and Share first, and what a result leads with

**Date:** 2026-12-22
**Status:** accepted (owner); the button places and the "look first" step are replaced by ADR 0009. Changes when the Live Activity starts in ADR 0004.

## Context
Three independent reviewers looked at the app as a swimmer at the pool would. They agreed on these problems:
- Convert's main buttons were Add a set and Save, although app.md §03 says a conversion needs no save. Swimming the result was further down the page, and sharing it took a save first.
- Only opening Deck to look put the workout on the Lock Screen, and closing it asked "End workout?".
- A result led with metres even in a yard pool. Beside the pool, people count lengths.
- When both strategies gave the same answer, the app still asked for a choice.
- There was no way to start a new workout except deleting set by set.

## Decision
- **Main buttons on Convert: Swim and Share.** Neither needs a save. Save plan and New workout are in a "…" menu at the top. Add a set is below the sets.
- **Pin is in Saved only.**
- **"Swim" opens Deck everywhere** (it was "Open deck").
- **Deck opens as a look.** "Start workout" starts it: the sets move, the screen stays on, the place is remembered and the Live Activity shows. Closing before that asks nothing. Resume shows the set it was left on and also waits for Start workout.
- **Lengths lead,** then the distance in the pool's unit: "8 × 4 lengths", "100 yd each (91.44 m)". What is swum is in the pool's unit. What was planned, and every difference from it, stays in the unit it was written in.
- **Nothing to choose, nothing to tap:** an exact fit, or two strategies with the same answer, is selected by itself. Match distance that cannot fit still waits for a tap, because Keep reps then differs a lot from the plan.
- **New workout** empties the sets and keeps the pool, the strategy, Return after each rep and the Quick set. Undo brings the old sets back.

## Consequences
- app.md §05's numbers and the solver are unchanged. Only which unit shows them changed.
- A saved plan's file is unchanged: `PlanSet` takes the unit from the plan's own pool.
- Saving takes one more tap, and pinning needs Saved.
- The generated mockups and the prototype still show the older buttons and figures.
