# docs/decisions — context

**Purpose:** Numbered ADRs recording every decision that deviates from or refines app.md / plan.md.
**Status:** in progress
**Owner phase:** P0+ (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| 0001-design-before-core.md | Design phase precedes core engine (deviation D1) |
| 0002-xcode26-sdk-ios17-target.md | Build SDK vs deployment target (deviation D2) |
| 0003-share-sheet-without-save-image.md | Share PNG via UIActivityViewController without Save Image, so no Photos permission (deviation D3) |
| 0004-workout-live-activity.md | Workout Live Activity in the Dynamic Island and on the Lock Screen, set-based with one Next set button (deviation D4) |
| 0005-yard-hundredths-must-be-exact.md | Yard values whose hundredths are not whole ticks are rejected, not rounded (deviation D5) |
| 0006-lap-in-hidden-keywords.md | "lap" is allowed in the hidden App Store keyword field only (deviation D6) |
| 0007-swim-and-share-first.md | Swim and Share are the main buttons, "Start workout" starts Deck and the Live Activity, results lead with lengths in the pool's unit (deviation D7) |
| 0008-sets-not-reps.md | "Rep" is not shown anywhere (deviation D8). Its words for set and swim are replaced by 0009 |
| 0009-first-screen-and-plain-words.md | Your sets, your pool, what to keep; "Start workout" starts at once; walkthrough, direct share, no sample; "set" and "part" (deviation D9). "Part" is replaced by 0010 |
| 0010-workout-made-of-sets.md | A line of a workout is a set; "Add workouts", "No workouts yet"; figures for a changed count (deviation D10) |
| 0011-website-visit-counter.md | Vercel Web Analytics on the website only, never in the app |
| 0012-web-address-on-the-picture-and-rating-prompt.md | The web address on the shared picture; when Apple's rating window may be asked for (deviation D11) |

## Rules for this folder
- File name: NNNN-kebab-title.md, never renumber.
- Template: Context / Decision / Consequences / Status / Date.
- Add each deviation to plan.md §14 too.

## Depends on / used by
- Depends on: —
- Used by: All agents

## Related docs
- plan.md §14, agents.md §11
