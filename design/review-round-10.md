# Design review, round 10 (2026-12-21)

Round 10 fixes the findings from `review-round-9.md`. No council was rerun (owner's call); the next council follows the delegate rule in `toolkit.md` §5 (no Gemini).

## 1 / Fixed

| Round-9 finding | Fix | Where |
| --- | --- | --- |
| Opus 1: the finish wall described one rep, not the set | Lane title is always "Set ends at X" (whole set, r × k lengths). Per-rep detail ("Reps alternate walls", "Every rep ends at Start") is a second line, and only when there is more than one rep. Strategy panels show "ends at X" | prototype Quick and Deck; `deck.py` mockups |
| Opus 2: the Match-impossible warning was hidden | Shown in Quick before and after choosing, and as a "Match can't fit: kept reps" flag on Workout rows. Separate wording when Return after each rep is the cause | prototype; `strings.md` §13 |
| Opus 3: Workout rows only said "Changed" | Each row shows the signed difference ("−80 m"), the rest change ("+30 s rest") and "Review: over 10%". Summary numbers carry units | prototype Workout |
| Opus 4: lost choices, silent replacements | Quick → Workout keeps the chosen strategy (as a per-set override). The render no longer writes state. Demo, Reset the sample, Try a 20 m pool and Edit a copy offer Undo once the draft has the user's edits | prototype |
| Opus 5: confirm before Share; rest in numbers | Share asks "Share with changed reps?" like Pin. Both list "Free: 8 → 10 reps (+30 s rest)". Quick badges say "2 extra rest breaks (+30 s)" | prototype; `strings.md` §10 |
| Opus 6 / council 13: Done can't be undone; no resume | Done card has "Back to last set" (restarts the Live Activity). End workout remembers the set; reopening asks "Pick up where you left off?" | prototype Deck |
| Opus 7: Live Activity copy | Rest always shown (odd-length sets too). In-app "look at the Dynamic Island" hint removed (HIG). Done summary names the workout's pool length. Settings says locking or switching apps doesn't end it | prototype; `live.py`; ADR 0004; `strings.md` §12A |
| Opus 8: "Back" means backstroke and the button | Deck button is now "Previous set" ("Previous" at accessibility text sizes). The demo set keeps the label "Back" because it is app.md's fixture | prototype; `deck.py`, `ax.py` |
| Council 15: no Duplicate in Saved | "Duplicate" added to the workout sheet ("Saturday swim 2") | prototype |
| Council 16: the pin stamp said SAVED | Pin stamps PINNED (`pin.stamp`), Done stamps DONE | prototype |
| Council 17: no alternatives per row | The row sheet shows both results (Keep reps and Match distance) as a choice, replacing the plain dropdown | prototype |
| Lane mockup: title ran into the Start wall | Walls start below the title line; Deck lane note shortened to "Rep 1 of N" so it never meets the title at 375 pt | `parts.py`, `deck.py` |

## 2 / Still open (owner decisions or device checks)

- ~~Naming~~: **resolved 2026-12-21, owner kept "Match distance".**
- The other open decisions are recorded with their current choice in `design.md` §18.
- **Hide set names by default** on the Lock Screen? Still off by default.
- Council 10: Undo after a Next set tapped by mistake on the Lock Screen. Previous set in Deck covers it for now.
- Council 11: "N of M lengths done" counts finished sets only.
- Council 12: end orphaned activities on launch and set `staleDate` (build rule for P6-05).
- Round 8: badge wording, Save stamp wording, store frame order.
- **On a device (P7-07):** which view Apple Watch, CarPlay and Mac use, and whether the Lock Screen button asks to unlock.

## 3 / Checked

- Prototype in the browser: "Fixtures pass"; no console errors.
- 4 × 25 m in a 20 m pool with Keep reps reads "Set ends at Start" and is flagged over 10%.
- 1 × 10 m in a 50 m pool shows the warning.
- Demo totals stay 1,200 m and 60 lengths.
- Undo restores the earlier draft.
- Share and Pin confirms list the changed reps with the rest change.
- Resume, undo Done and the Lock Screen summary ("in a 20 m pool") all work.
- 263 SVGs parse.
- Deck mockups at 375 pt and at accessibility text size, the landscape Deck and the Convert lane were checked by eye.
- **Not checked:** the iOS Simulator has no runtime installed yet, so nothing ran on iOS.
