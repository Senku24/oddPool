# 0009 — A first screen that explains itself, and plain words

**Date:** 2026-12-23
**Status:** accepted (owner request after using the app on an iPhone). Replaces the vocabulary of ADR 0008, and the buttons and the "look first" step of ADR 0007.

## Context
The owner used the app on their own iPhone and found it hard to understand:
- The top card looked like a button and did nothing. No card on the first screen gave any feedback.
- "Match distance" and "Keep swim count" meant nothing to them. "Reps" had to become "sets".
- The same fact ("every rep ends at start") stood on one screen three times.
- "Swim" did not say that it starts the workout, and it was at the end of the page.
- Nothing said where the pool is chosen, or what to do first.
- Share asked a question and showed a preview before the picture could be sent.
- The sample workout was in the way.

## Decision

**Words**

| Word | Meaning |
| --- | --- |
| **Set** | Each of the 8 in 8 × 50 m |
| **Part** | One line of the workout, such as 8 × 50 m freestyle ("Part 2 of 5") |
| **Length** | One wall to wall crossing, as before |

"Rep", "swim count" and "swims" as a noun are gone. Figures always read sets × distance, "10 × 40 m", with "2 lengths each" beside them.

| Was | Now |
| --- | --- |
| Keep swim count | Keep 8 sets |
| Match distance | Keep 400 m (or "Closest to 400 m") |
| Same wall each swim | Always finish where I start |
| Swim | Start workout |
| Set 2 of 5, Next set | Part 2 of 5, Next part |
| Change over 10% | "80 m less, over 10%", in the same badge |

**First screen**
- Three questions in order: **Your sets**, **Your pool**, **What do you want to keep?** The two cards are buttons that open the editor and the pools. Every card and button answers with a light tap.
- The bottom bar is always in reach: Add sets and Save on the left half, **Start workout** on the right half. This settles P10-10, except that Quick and Workout stay two screens.
- Swiping sideways moves between Quick and Workout, in either direction.
- Each fact stands once on a screen.

**Flow**
- **Start workout starts it.** One tap opens part 1, with the screen kept on and the Lock Screen card. Tapping a saved workout or a widget still only opens it, with Start workout at the bottom.
- **Share opens the iPhone's share sheet at once,** with no question and no preview of our own. The picture itself says what changed ("was 8 × 50 m", "Planned 400 m · 1 part changed"), so nothing goes out undisclosed. Pinning still asks, because a widget has no room to say it.
- **A walkthrough of four steps** opens the first time. It can be skipped at any step and replayed from Settings ("How OddPool works"). It replaces the first-run hints and their Settings switches; only the hint about "…" in Saved stays.
- **No sample workout.** The app starts empty. An untouched sample stored by an older version opens as empty; anything the swimmer changed is kept.

## Consequences
- app.md §03, §04, §06 and §09 still describe the sample, "no onboarding", "Keep reps" and "Match distance". The solver, the §05 numbers and what must be disclosed are unchanged. app.md is the owner's to edit.
- Stored keys keep their names (`reps`, `isSample`), so no migration is needed. `isSample` now marks an empty first screen (`docs/data/schema.md`).
- The mockups in `design/` and the prototype show the older screens. The app and `design.md` are right where they differ.
- The website and App Store pictures 1 to 4 need the new screens and words before submission.
