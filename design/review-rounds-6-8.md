# Design review — rounds 6, 7 and 8

Phase 1 (design). Delivered 2026-12-21. Open `design/index.html` for the gallery and `design/prototype/index.html` for the clickable flow.

## What was added

| Round | Area | Files | Notes |
| ----- | ---- | ----- | ----- |
| 6 | Motion (P1-09) | `motion/motion-sheet.svg`, `motion/storyboard-lane.svg`, `motion/storyboard-stamp.svg`, `motion/motion.json` | Five animations from app.md §06 with duration, curve, SwiftUI mapping and Reduce Motion fallback. Lane resolve 450 / 600 / 700 ms by route length; stamp 220 ms spring with no bounce |
| 6 | Copy deck (P1-10) | `copy/strings.md` | Voice rules, plurals, every screen's strings by key, validation errors, VoiceOver labels and announcements |
| 6 | Copy fix | Convert, Workout, Deck, Summary | Badges now use the app.md wording: "2 extra reps", "2 extra rest breaks" (was "2 more reps", "30 s more rest") |
| 7 | Sizes | Saved, pin, Deck, Summary, Pace, Settings, Share at 375 and 440 pt | SE fixes: scroll-edge fade under the Summary buttons, Share image action pinned above a fade, pin sheet sized to the screen |
| 7 | Workout states | `screens/workout/` one set, reorder, override | Reorder lifts the row with text level; walls update on drop. Override: Free set to Keep reps in a Match distance workout (1,120 m, −80 m, still ends at Start) |
| 7 | Pools states | `screens/pools/` named, delete | Naming a 17.5 m pool "Hotel" with a live result; delete confirmation says saved workouts keep their copy |
| 7 | Accessibility passes | `screens/a11y/` | Increase Contrast: solid secondary text, 3.5 pt outlines, Paper outlines on dark, no halftone. Differentiate Without Color: changed values get a heavy underline; switches show on/off marks |
| 8 | App Store frames (P1-11) | `store/frame-0{1..5}-*.svg`, `store/store-sheet.svg` | 440 × 956 pt (1320 × 2868 px). Captions from app.md §09. Phones are stand-ins until real captures exist |
| 8 | Prototype (P1-12) | `prototype/index.html` | Sample → choose → selected → swap → save. Lane animation 600 ms, numbers roll 200 ms, stamp 220 ms, press 90 ms. Honours Reduce Motion. Light mode only |

## Decisions to confirm

1. **Badge wording.** I aligned the badges with app.md ("2 extra reps", "2 extra rest breaks"). The rest change in time ("That adds 1 minute of rest") now appears only in the confirm alert and the Summary. OK?
2. **Save stamp.** Save shows a yellow SAVED stamp for about 1.4 s, then fades. Pin keeps the stamp plus the Add widget sheet. OK, or should Save be quieter (no stamp, just the button changing to "Saved")?
3. **Store frame order and colours.** Water, Cap, Paper, Night, Water. The deck frame is dark to show dark mode once. OK?

## Phase 1 status

| Task | Status |
| ---- | ------ |
| P1-01 Tokens, P1-02 contrast audit | Draft done; 5 proposed token additions need approval in design.md |
| P1-03 Components | First pass |
| P1-04 Flip | Done |
| P1-05 App icon | First pass |
| P1-06 Screens | Every screen at 393 light and dark, round 1–4 screens at 375 and 440, AX3, accessibility passes |
| P1-07 Widgets | First pass |
| P1-08 Share card | First pass |
| P1-09 Motion specs | First pass (round 6) |
| P1-10 Copy deck | First pass (round 6) |
| P1-11 App Store frames | Layout done (round 8) |
| P1-12 Clickable prototype | Done for the first minute (round 8) |
| P1-13 design.md | Not started: next |
| P1-14 Owner sign-off, freeze v1.0 | Waiting on design.md |

## Known gaps

- The prototype is light mode only and covers the first minute, not Workout or Deck.
- Store frames use mockups as stand-ins. Guideline 2.3.3 requires captures from the real build at submission.
- Accessibility passes cover five key screens, not every screen. design.md will state the rules so every screen follows them.
- Nothing here has been checked on a device. Contrast and motion timing need a real iPhone in Phase 4.

## Next

Round 9: write `design.md` v1.0 from everything above (tokens, components, screens, motion, copy, accessibility, assets, SwiftUI mapping), then owner sign-off (P1-14). Production Swift starts only after that.
