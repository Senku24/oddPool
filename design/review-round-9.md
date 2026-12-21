# Design review — round 9

**Date:** 2026-12-21
**Scope:** workout Live Activity, a prototype where every control works, the lane label fix, a design-council flow test and a three-provider council review.

## 1 / What changed

| Area | Change | Where |
| ---- | ------ | ----- |
| Live Activity | Set-based workout activity covering compact, minimal, limited-width, expanded and Lock Screen (light, dark, done), a notch iPhone, a next-set storyboard and Reduce Motion | `design/live-activity/`, `design/tools/live.py` |
| Apple rules | HIG Live Activities and ActivityKit rules, guidelines 4.5.3, 4.5.4 and 2.5.16, Info.plist key, checklist | `Apple_Guidelines.md` §6A, ADR 0004, plan.md D4, P6-05, P7-07, P8-02 |
| Prototype | Rebuilt as a working mini app. Details below | `design/prototype/index.html` (source `design/tools/prototype_app.js` and `.css`) |
| Lane labels | "Start" and "Far" sit in their own strip under the walls. They no longer touch the wall bars, the rope dots or the rounded corners | `design/tools/parts.py` `lane_route`, every screen regenerated |
| Copy and motion | Live Activity strings (§12A) and the `liveActivity` motion token | `design/copy/strings.md`, `design/motion/motion.json` |

**What the prototype now does:**
- Runs the app.md §05 solver in integer ticks and checks the fixtures on load.
- Quick mode: pool sheet (including custom pools), edit sheet with inline validation, return-after-each-rep, exact-fit and fallback states.
- Workout mode: rows, Keep/Match, per-set override, reorder, duplicate, delete with undo, the demo workout and the sticky summary.
- Saved, Pace, Settings and Deck all work.
- A Live Activity simulation: Lock Screen, Home Screen island, touch and hold, notch iPhone, Reduce Motion.

## 2 / Design-council flow test (Ive, Rams, Hadid, Ingels, Norman)

I walked through every flow in the prototype with each lens. Fixed means it changed in this round.

| # | Lens | Finding | Status |
| - | ---- | ------- | ------ |
| 1 | Norman | Quick mode only offered Deck after saving, but app.md §03 says a "quick one-off conversion never requires a save" | **Fixed:** "Swim it now, no save · Open in Deck" row under the selected strategy |
| 2 | Norman | Pinning a plan that changes reps did not confirm first (app.md §04: "explicitly confirm changes to reps before pinning") | **Fixed:** "Pin with changed reps?" lists each change (e.g. "Free: 8 → 10 reps"), then asks the replace question |
| 3 | Rams | Save showed both a stamp and a toast; round 8 settled on the stamp only | **Fixed:** stamp only; the toast is kept for undo and pin hints |
| 4 | Hadid | Changing the pool or the return toggle threw away the chosen strategy, so the swimmer had to pick again | **Fixed:** the strategy stays and the numbers recompute |
| 5 | Hadid / Norman | The Live Activity vanished on Done; ADR 0004 promises a 15-minute summary | **Fixed:** "Workout done" card on the Lock Screen and a ✓ in the island, which opens the summary |
| 6 | Norman | Deck never showed "Check the plan on dry land first" (app.md §04) | **Fixed:** shown on the first card |
| 7 | Norman | Deck's buttons said Previous/Next, but the copy deck says Back / Next set and "Before" | **Fixed** |
| 8 | Rams | Workout's sticky summary covered the last row | **Fixed:** extra scroll space |
| 9 | Ive | The expanded island's bottom line ran two labels together ("walls← Ends") | **Fixed:** gap, plus the shorter "alternate walls" |
| 10 | Norman | A Next set tapped by mistake from the Lock Screen can't be undone there: Apple allows one button | **Open:** keep Back in Deck (one tap on the activity opens it). Consider a 2-second "Undo" in Deck after a Lock Screen advance |
| 11 | Norman | "10 of 60 lengths done" counts finished sets only. While swimming set 2 it still says 10 | **Open:** wording works if Deck uses it too; the alternative is "Before this set: 10 of 60" |
| 12 | Hadid | If iOS kills the app with Deck open, the activity stays until the 8-hour limit | **Open → build rule:** on launch, end any orphaned activity, and set a `staleDate` (P6-05) |
| 13 | Norman | End workout says "Deck keeps your place", but the prototype doesn't resume | **Open:** prototype gap only; the resume sheet exists in `design/screens/deck/` |
| 14 | Norman | Quick saves get an automatic name; workouts ask for one. Inconsistent | **Open:** recommend Quick names automatically and Rename in Saved (fewer taps poolside) |
| 15 | Rams | Saved detail has no Duplicate, and "Edit a copy for another pool" goes through Convert | **Open:** add Duplicate to the Saved menu (already in `design/screens/saved/` menu) |
| 16 | Ingels | The pin stamp also says SAVED | **Open:** owner decision from round 8 (stamp wording) |
| 17 | Norman | "Expand a row for alternate choices" (app.md §04): Workout rows open the edit sheet; alternatives appear only as the per-set override | **Open:** show both results inside the row's sheet, like Quick's two panels |

**Scores (1–5):**

| Ive | Rams | Hadid | Ingels | Norman |
| --- | ---- | ----- | ------ | ------ |
| 4 | 4 | 4 | 4 | 3 → 4 after fixes |

**Tensions:**
- **Rams vs Ingels:** Flip's lane swim and the stamp are delight that explains something (where you finish; that it saved), so they stay. The extra toast was decoration and went.
- **Hadid vs Apple:** a rep-by-rep Live Activity would feel more alive, but Apple asks for updates only when content changes, and app.md says no coaching. Set-by-set is the resolution.

## 3 / Council (three providers, swimmer's perspective)

Rounds: 1

| Delegate | Round 1 |
| --- | --- |
| Claude Opus | 6/10 |
| GPT (Codex) | no score: the account hit its usage limit |
| Gemini | no score: the API returned 503 and the free-tier quota ran out; one retry also failed |

**Claude Opus findings, all open for round 10.** It checked them in `design/tools/prototype_app.js`. Earlier fixes from §2 are not repeated here.

1. **Finish wall.**
   - In Quick, the lane title and panels describe one rep, not the whole set. 4 × 25 in 20 m with Keep reps says "Ends at Far", but the set ends at Start.
   - "Reps alternate walls" is shown even when there is only one rep.
   - Fix: always state the end wall for the whole set. Per-rep detail goes on a second line.
2. **Match impossible.** When Match equals Keep (1 × 10 m in 50 m), the hint "same result" hides the required warning. Show the warning in Quick and in Workout, as `convert-impossible` does.
3. **Workout rows.**
   - Rows only say "Changed". Add the over-10% flag and the difference per row.
   - The summary numbers need units.
4. **Lost choices and silent replacements.**
   - "+ Add a set" from Quick drops the chosen strategy.
   - `quickView` sets `S.choice` while rendering.
   - Loading the demo, resetting the sample, "Try a 20 m pool" and "Edit a copy" replace the draft without asking. Add a confirm or undo.
5. **Missing confirmations.** Confirm changed reps before Share, not only before Pin. Say the rest in numbers ("adds 30 s of rest").
6. **Deck.** Done can't be undone, and resume is not prototyped. The resume dialog exists in the mockups.
7. **Live Activity.**
   - Keep rest visible on sets with an odd number of lengths.
   - Remove the in-app Dynamic Island hint (HIG: don't point at it).
   - The done summary should name the workout's pool.
   - Say that locking or backgrounding the phone doesn't end it.
   - Consider hiding set names by default.
8. **Naming.** "Back" means both backstroke and the Back button. Consider "Backstroke", and "Keep total" instead of "Match distance".
9. **To verify on device.**
   - Which view Apple Watch, CarPlay and Mac use: compact or `.small` family.
   - Whether a Lock Screen button asks to unlock (Face ID with goggles on).
