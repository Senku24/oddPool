# 0010 — A workout is made of sets

**Date:** 2026-12-23
**Status:** accepted (owner request). Replaces the word "part" of ADR 0009. The rest of 0009 stands.

## Context
On the Workout screen the swimmer plans a whole workout. The owner calls the pieces of it sets, not parts, and wants the screen to talk about workouts.

But 0009 also calls each of the 8 in 8 × 50 m a set. Side by side, "Set 2 · 2 more sets" would not be clear.

## Decision

| Where | Words |
| --- | --- |
| A line of a workout, everywhere | **Set**: "Set 2 of 5", "Next set", "2 sets changed" |
| Workout with nothing in it | "No workouts yet", "Add workouts from your plan, one set at a time." |
| The button that adds to it | "Add workouts". In Quick it stays "Add sets" |
| Quick, where there is one line only | The 8 in 8 × 50 m stay sets: "Keep 8 sets", "2 more sets" |
| A changed count inside a workout | Figures, not a noun: "8 × → 10 ×". VoiceOver: "10 times instead of 8" |
| The sheet that edits a set of a workout | "Add a set" / "Change set", "How many times", "Distance each", "Rest in between" |
| The shared picture's columns | Set, Swim, Total, Rest |

"Part" is not used for a line of a workout any more. "Length" and the walls are unchanged.

## Consequences
- Only words changed. The numbers, the stored files and what must be disclosed are the same.
- "Keep sets" stays the name of the choice for a whole workout, beside "Keep distance".
- App Store pictures 3 and 4 show these words and were taken again.
