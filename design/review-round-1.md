# Design review — round 1 (2026-12-21)

**Scope:** tokens, contrast audit, Flip (5 poses + silhouette), components sheet, Convert first-minute flow (sample 8 × 50 m in a 20 m pool) in light and dark at 393 × 852 pt.
**View:** open `design/index.html` in a browser. Regenerate with `python3 -I design/tools/build_mockups.py`.
**Design system:** app.md §06 tokens (recorded per the kshv-taste skill's step 0; Keshav's house style is not used).

## What's in this round

| File | Shows |
| ---- | ----- |
| screens/convert/convert-choose-393-{light,dark}.svg | Sample loaded. Lane shows "50 m ends mid-pool" with ghost Flip halfway through length 3. Both strategies offered. Save disabled until one is chosen |
| screens/convert/convert-keepreps-393-{light,dark}.svg | Keep reps chosen: 8 × 40 m, 2 lengths each, 320 m, 80 m short, ends at Start. Flip lands at the start wall |
| screens/convert/convert-match-393-{light,dark}.svg | Match distance chosen: 10 × 40 m, 400 m, 2 more reps, 30 s more rest, ends at Start |
| flip/ | Idle, push-off, turn, landing, puzzled, silhouettes, 64/44/32/24 pt size test |
| components/components-sheet.svg | Pool chip, sticker, changed badge, panel states, buttons, stamps, strategy panel, icons |
| tokens/ | tokens.json, tokens-sheet.svg, contrast.md (all pairs pass) |

## Design decisions to confirm (owner)

1. **Three proposed colour additions** (not in app.md): Flip Blue `#1F5FD1` (mascot body, 3.67:1 on the Water lane; the first try `#2F7DF6` failed at 2.46:1), Surface Dark `#13233F` (dark-mode panels), Mist `#A9B8D6` (dark-mode outlines).
2. **No strategy pre-selected** on first load; Save stays disabled until the swimmer picks one. The alternative is to pre-select Keep reps (the solver default).
3. **"The selected panel expands"**: the chosen strategy becomes a full-width Water panel with every change listed; the other option collapses into a one-line tile with a swap icon, so the original is never lost.
4. **Changed values** get a Punch marker behind the number in the hero (e.g. the 40 in 8 × 40) plus a Punch badge stating the change in words.
5. **Quick / Workout** is a native segmented control in the toolbar (Liquid Glass), Settings a glass gear button. Tab bar stays native.
6. **Finish wall** is stated in text ("Ends at Start") with an arrow, never by arrow or colour alone.

## Known gaps (next rounds)

- Workout mode (rows, sticky summary), Pools sheet, Saved, Deck, Share card, Pace, Settings, widgets, icon, motion storyboard, copy deck.
- iPhone SE (375 pt) and Pro Max (440 pt) widths; accessibility XL text variant.
- Fonts render with the browser's rounded system font; the app uses SF Pro Rounded via `.fontDesign(.rounded)`.
