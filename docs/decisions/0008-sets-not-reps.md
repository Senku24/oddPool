# 0008 — Sets, not reps, and plainer words

**Date:** 2026-12-23
**Status:** accepted (owner asked for sets instead of reps; the exact words below await the owner's read-through)

## Context
The owner found the app's writing poor and asked for "sets" instead of "reps": the app gives a workout in sets and never tracks one repetition. OpenAI's GPT-6.3 Astra then reviewed every text in the app and its widgets and gave them 5 out of 10. Its main point was the same: OddPool moves through sets, but its biggest choice and the lane talked about reps, as if the app counted them.

"Set" already names one line of the workout ("Set 2 of 5", "Next set"). Calling 8 × 50 m "8 sets of 50 m" would give the word two meanings on one screen.

## Decision
- **Set:** one line of the workout, such as 8 × 50 m. The only thing the app steps through.
- **Swim:** one of the 8 inside it. Used only where 8 × 50 m does not say it alone.
- **Length:** one wall to wall crossing, as before.
- **"Rep" is not used in anything a person reads or hears.**

| Was | Now |
| --- | --- |
| Keep reps | Keep swim count |
| Return after each rep | Same wall each swim |
| Reps / Distance per rep (fields) | Swims / Distance per swim |
| Rep 1 of 8 | First of 8 swims |
| 2 extra reps | 2 more swims |
| Each rep 10 m shorter | 10 m shorter per swim |
| Matches the plan | Total matches plan |
| Actual (workout totals) | Converted |

- **Kept:** "Match distance" and "Quick / Workout", which the owner had settled. Astra proposed "Match total" and "One set".
- Errors say what to enter. Settings, privacy and recovery texts are plainer; what they state is the same.

## Consequences
- app.md §03, §04 and §09 still say reps. The meaning, the solver, the §05 numbers and what must be disclosed are unchanged.
- Code names and the saved file keep `reps`: renaming stored keys would need a migration and change nothing a person sees.
- App Store caption 2 is "Keep the count or match distance".
- The generated mockups and the prototype still show the older words.
