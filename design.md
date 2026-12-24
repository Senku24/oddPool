# design.md — OddPool visual and interaction spec

**Version:** 1.7 (2026-12-23)
**Status:** v1.0 approved by the owner on 2026-12-21 (plan.md P1-14); 1.1 adds the approved first-run hints and Phase 7 details; 1.2 the plain top of the screen and the green Deck buttons the owner asked for, and the built Pace and Settings; 1.3 the number ruler the owner asked for and the fixes they approved after the design council; 1.4 Phase 9; 1.5 Swim and Share first, after the usability review (ADR 0007); 1.6 text without reps (ADR 0008); 1.7 the first screen, words and flow the owner asked for after using the app (ADR 0009). Changes go through the owner and bump the version (§19).
**Direction:** A · Comic Print (owner choice, round 2)

> This is the source of truth for **how OddPool looks, reads and moves**.
> - It sits below `app.md` and `plan.md` and above ADRs, `context.md` files and code comments (agents.md §1). If it conflicts with app.md, app.md wins: report the conflict.
> - Values come from the generated design files. Those files hold the detail; this document holds the rules.
> - Changing a visual rule means updating this file first, with the owner's approval (agents.md §9). After v1.0, bump to 1.1, 1.2… and record the change in §19.

---

## 0 / How to use this document

| You are building | Read | Then open |
| ---------------- | ---- | --------- |
| `App/DesignSystem` (tokens, components) | §2–§5, §16 | `design/tokens/tokens.json`, `design/components/components-sheet.svg` |
| A screen in `App/Features/*` | §6–§8 and that screen's row in §8 | `design/screens/<screen>/`, the prototype |
| Motion or haptics | §9–§10 | `design/motion/motion.json`, storyboards |
| Any text | §11 | `design/copy/strings.md` (every key) |
| Accessibility | §12 | `design/screens/a11y/`, `design/screens/large-text/` |
| Widgets, Live Activity, share image | §13–§15 | `design/widgets/`, `design/live-activity/`, `design/export/` |
| Icon, launch, App Store frames | §17 | `design/icon/`, `design/screens/launch/`, `design/store/` |

- **Gallery:** `design/index.html` (every SVG, light and dark).
- **Clickable prototype:** `design/prototype/index.html`. It runs the real app.md §05 solver in integer ticks and checks the fixtures on load.
- **Regenerate everything:** `python3 design/tools/build_mockups.py`. Never hand-edit generated files.

---

## 1 / Principles

1. **The lane explains the maths.** Every result says which wall the set ends at, in words and with an arrow. Colour is never the only signal.
2. **Results first, motion second.** Numbers appear at once. Motion only explains what already changed, and never delays a control.
3. **Nothing changes silently.** Any change to the number of sets, the distance of each or the total rest is shown where it happens, in the summary, in the shared picture and in a confirm before Pin.
4. **Comic outside, clean inside.** Halftone, stickers and tilt live at the edges. Numbers sit on flat Paper, Water or Night, level and tabular.
5. **Native chrome.** The tab bar, navigation bars, sheets, alerts, menus, switches and the share sheet are stock iOS, so Liquid Glass and accessibility work as Apple ships them. The comic style lives inside content.
6. **Words of the pool.** "Length" means one wall-to-wall crossing, never "lap". The walls are **Start** and **Far**. A **set** is one line of a workout. In Quick, where there is one line only, each of the 8 in 8 × 50 m is a set too. "Rep" and "part" are not used (ADR 0010).

---

## 2 / Colour

### 2.1 Brand palette (app.md §06)

| Token | Hex | Use |
| ----- | --- | --- |
| `ink` | `#101C34` | Type, outlines and hard shadows in light mode |
| `paper` | `#FFF8E8` | Light canvas and surfaces, share image background, text on dark |
| `water` | `#56DFF4` | Lane fill, selected panels, the pinned card |
| `cap` | `#FFDA44` | Primary action, pool chip, stamps |
| `punch` | `#FF795D` | Changed-value badge and marker, error field fill, always with Ink text |
| `night` | `#081323` | Dark canvas |

### 2.2 Additions (approved with v1.0; not in app.md)

| Token | Hex | Use |
| ----- | --- | --- |
| `flip` | `#2468E0` | Flip's body. 3.21:1 on Water, which passes the 3:1 graphic rule |
| `flipBelly` | `#6FA8F7` | Flip's belly highlight |
| `flipShade` | `#174BB0` | Flip's halftone shading |
| `surfaceDark` | `#13233F` | Panels and sheets in dark mode |
| `mist` | `#A9B8D6` | Outlines in dark mode (9.32:1 on Night) |
| `go` | `#9BE88E` | Swim (opens Deck) and Start workout. Ink text 11.58:1 |

### 2.3 Semantic tokens

The Swift `Palette` exposes these names only. Features never use brand hexes directly.

| Semantic | Light | Dark | Increase Contrast |
| -------- | ----- | ---- | ----------------- |
| `canvas` | paper | night | same |
| `surface` | paper | surfaceDark | same |
| `text` | ink | paper | same |
| `textSecondary` | ink 72% | paper 74% | 100% text |
| `outline` | ink | mist | paper in dark; width 3.5 pt |
| `shadow` | ink | black | same |
| `selected` | water (ink text and outline) | water (ink text and outline) | same |
| `action` | cap (ink text) | cap (ink text) | same |
| `go` | `#9BE88E` (ink text) | same | same |
| `hint` | `#DAF2EB` (water 22% over paper) | surfaceDark | same |
| `changed` | punch (ink text, 1.5 pt ink stroke) | same | same, plus shape cue (§12) |
| `tabInactive` | ink 55% | paper 60% | 100% text |

**One colour, one job.** Cap keeps or confirms (Next set, Done). Go starts the workout (Start workout). Water is what is selected, and the lane. Punch is a changed value to check. Red was considered for that button and rejected: Punch badges sit right above the button and mean "check this".

Fills of Water, Cap, Go and Punch always carry Ink text and an Ink outline in both modes.

### 2.4 Contrast

Every pair is audited in `design/tokens/contrast.md`. Body text ≥ 4.5:1, large text and essential graphics ≥ 3:1. Lowest body pair: secondary Ink on Paper, 6.57:1. Cap, Go and Punch fills on Paper or Water fall below 3:1, so they always carry the 2.5 pt Ink outline and never stand alone.

### 2.5 System colours

Only where the control is native: the destructive role in alerts, menus and swipe actions (system red), and the switch tint (system green). OddPool never draws its own red. Its one green, `go`, means swim and never means "correct" or "on".

---

## 3 / Type

Font: **SF Pro Rounded** (`.fontDesign(.rounded)`). Digits are always tabular (`.monospacedDigit()`).

| Style | Size (default) | Weight | Text style it scales with | Use |
| ----- | -------------- | ------ | ------------------------- | --- |
| `hero` | 56 pt (48–64) | Heavy | `.largeTitle` | The figure of a set in Deck, widget numeral |
| `panelHero` | 36 pt | Heavy | `.title` | The figures on Your sets and Your pool |
| `cardFigure` | 28 pt | Heavy | `.title` | The figure on a choice card |
| `heading` | 22 pt | Bold | `.title2` | Screen and card headings |
| `body` / `bodyStrong` | 17 pt | Medium / Bold | `.body` | Everything else |
| `callout` | 15 pt | Semibold | `.callout` | Panel lines, row details, chip label |
| `caption` | 13 pt | Bold | `.footnote` | Badges, lane notes, footers |
| `sticker` | 12 pt | Black, UPPERCASE, +1 tracking | `.caption` | Stickers and stamps only (PINNED, SAVED, DONE) |

Rules:
- Every style scales with Dynamic Type. Hero numerals grow at most about 1.25× at accessibility sizes, so the content around them stays usable.
- A number and its unit never split across lines ("40 m" uses a non-breaking space).
- Text stays level even when a sticker or frame tilts.
- Never truncate a number. Wrap or stack the layout instead (§12.2).

---

## 4 / Space, shape and texture

| Token | Value | Notes |
| ----- | ----- | ----- |
| `margin` | 16 pt | Outer screen margin |
| `gutter` | 12 pt | Between panels |
| `rhythm` | 8 pt | Every vertical gap is a multiple |
| `outline` | 2.5 pt | Ink outline on every comic surface. 3.5 pt with Increase Contrast |
| `corner` | 14 pt | Panels, buttons, cards (continuous corners) |
| `shadow` | 4 pt | Hard offset shadow, down-right, no blur |
| `hit` | 44 pt | Minimum target everywhere |
| `deckButton` | 56 pt | Minimum button height in Deck, and all primary buttons |

- **Halftone:** Water-tinted dot bursts at two opposite canvas corners only. Opacity is 55% in light and 22% in dark. Off with Increase Contrast and Reduced effects. Never behind numbers, lanes or text.
- **Stickers:** rotate −4°. Pool chips and panels never rotate.
- **Pill shapes:** the pool chip (32 pt high) and badges (24 pt high, full radius).
- **Shadows:** the only depth cue. No blur, glow or gradient anywhere in content.

---

## 5 / Components

The source is `design/components/components-sheet.svg`. Each component has a SwiftUI counterpart in `App/DesignSystem` (§16).

| Component | Anatomy and sizes | States | Accessibility |
| --------- | ----------------- | ------ | ------------- |
| **Panel** | Surface fill, 2.5 pt outline, 14 pt corner, 4 pt shadow | Default · Selected (Water) · Pressed (sinks 3 pt, shadow 1 pt) · Disabled (no colour, secondary outline and text, 60% opacity, never faded yellow) | Button trait when tappable. Pressed in Reduce Motion: outline 2.5 → 4 pt, no movement |
| **Entry card** ("Your sets", "Your pool") | A whole panel as one button: title at the left, what a tap does at the right ("Change", or "Add" when empty), the figure, one detail. Your pool also holds the lane | Empty ("What does your plan say?") · Filled · Pressed | One button that reads its figure and what the tap changes |
| **Choice card** ("Keep 8 sets" / "Keep 400 m", or "Closest to 400 m") | What is kept as the title, figure ("10 × 40 m"), "2 lengths each", then a badge for everything that changes: total, distance of each, number of sets, rest | Two side by side; the picked one is Water with a check · Alone and already selected ("Fits your pool") · Alone and waiting for a tap ("The only fit") | Reads as one element: "Keep 400 metres. 10 times 40 metres, 2 lengths each, 2 more sets, 30 seconds more rest", then Selected or Not selected |
| **StatTile** | Label over value, value in `bodyStrong` or `hero` | Default · Changed (Punch marker behind the value) | Label and value read together |
| **PoolChip** | Cap pill, 32 pt high, "20 m pool" + chevron | Default · Pressed | "Pool, 20 metres. Change pool" |
| **LaneView** | Start wall left, Far wall right, Water lane, Flip, route line, end arrow; title above, note below | Static · Animating · Reduce Motion endpoint · Compressed route with count pill (more than 3 lengths) · Mid-pool ghost marker · Finish Start / Far | Text equivalent always present: "You finish at the far wall" |
| **Sticker** | Paper or Cap, Ink 2 pt stroke, −4°, 12 pt black caps | — | Read as text ("Pinned") |
| **Badge** | Punch pill, Ink 1.5 pt stroke, 13 pt bold Ink | Change ("80 m less", "2 more sets", "30 s more rest") · Over 10% in the same badge ("80 m less, over 10%") · Constraint ("Distance can't be kept") | Read in full. Always words, so it never relies on colour (§12.3) |
| **Stamp** | Cap, Ink outline, −7°, UPPERCASE | SAVED (Save, about 1.4 s then fades) · PINNED (Pin) · DONE (Deck) | Announced ("Saved", "Pinned"). Reduce Motion: static check mark |
| **Button** | 56 pt high, 14 pt corner, 4 pt shadow, 17 pt heavy label, optional leading icon | Primary (Cap) · Go (green: Start workout) · Secondary (surface) · Destructive (native alert role only) · Pressed · Disabled | Label names the action ("Start workout", "Next set"). A light tap when it goes down (§10) |
| **Row cell** (Workout) | Name, lengths, what it was and the rest at the left; the figure and finish wall at the right; badges below | Default · Changed · Over 10% · Error (Punch field) · Reordering · Deleted (Undo toast) | One element per row, with a custom action "Show alternatives" |
| **Summary bar** | At the top of Workout: planned, you swim, difference, finish wall, all with units: actual in the pool's, planned and difference in the plan's | Positive · negative · zero difference | "Planned, 1,200 metres. You swim 1,200 metres, matches the planned distance, 60 lengths. You finish at the start wall" |
| **NumberField** | Every number the swimmer enters. `panelHero` number with its unit over a ruler drawn as a lane rope on Water: a float per step, larger ones numbered, a Cap float in the middle under Flip, walls at both ends | Set · Blank (paper float in the middle, prompt in the field) · Being pulled (Flip pushes off, facing the new number) · Between two floats (a typed 33.3) · Error (Punch). Pull, flick or tap a float, or tap the number to type any allowed value. A typed value changes only when the ruler is pulled half a step or more | The number is a text field; the ruler is a separate adjustable control with the same name and a spoken value ("150 metres") |
| **Error field** | Punch fill, 3 pt Ink outline, 12 pt corner, warning triangle, one-line message under the field. The typed value stays | Shown only after input | Focus moves to the field; message read after the label |
| **Hint strip** | `hint` fill, 2.5 pt outline, 14 pt corner, no shadow, 17 pt text, 44 pt X at the end. Beside what it explains, never over it | Shown once · AX3 and up: a "Dismiss" button below the text | Reads its text; "Dismiss hint" is a button and a custom action. Not announced by itself |
| **Toast** | Surface pill above the tab bar with an optional action | Plain (3.2 s) · With Undo (6 s) | Announced; the action is reachable with VoiceOver |

---

## 6 / Layout and navigation

- **Tabs (native `TabView`):** Convert, Saved, Pace. Settings is a toolbar gear that opens a sheet.
- **No visible top bar (owner, 2026-12-22):** only the controls show (the Quick / Workout toggle, the gear, a title), on the page itself. The Saved and Pace titles are the first line of the page and scroll with it. Scrolled content goes under plain paper that repeats the page's halftone corner. Nothing blurs, fades or tints there. This holds on every screen and sheet with comic content; the generated mockups still draw the older fade.
- **Convert** has a native segmented control, Quick / Workout, in the toolbar, with Share at its left and Settings at its right. A sideways swipe moves between the two, in either direction. Quick → Workout keeps the input and the choice.
- **Convert's bottom bar:** Add sets (Add workouts in Workout) and Save share the left half, Start workout has the right half. Save and Start workout are off until there is a result. At accessibility sizes they stack and scroll with the page. Clear all sets is at the end of the workout list.
- **Sheets:** Pools, Settings, the set editor, pin done, the iPhone's share sheet. **Full screen:** Deck, the walkthrough. **Alerts:** confirms only.
- **Canvas sizes designed:** 375 × 667 (SE), 393 × 852, 440 × 956 (Pro Max), plus Deck landscape at 852 × 393.
- **Quick, top to bottom:** Your sets, Your pool with the lane, What do you want to keep?, the bottom bar. Each fact stands once on the screen.
- **At accessibility text sizes:** panels go full width in one column and the screen scrolls. Never crop a unit to keep a square.

---

## 7 / Flip, the lane and the finish wall

- **Flip:** an original vector puffer with a square-ish puffy body, oversized goggles, a yellow cap with a shine, one crooked fin and a two-bubble wake. Five poses: idle, push-off, turn, landing, puzzled. Readable at 32 pt. Files are in `design/flip/`; the paths stay simple so they port to SwiftUI `Path`.
- **Puzzled** is only for empty and warning states, never for errors in workout instructions.
- **What the lane says:** one line. Before a pick, what is wrong ("50 m stops mid-pool"). After it, where everything finishes ("You finish at the start wall"). It draws the first set.
- **Long routes** (more than 3 lengths) draw the first two turns, a count pill ("57 lengths") and the final length. The end arrow always matches the labelled scope.
- **Walls carry across sets.** A set starts where the previous one ended; Start is always drawn on the left.
- **Lane labels:** the wall labels sit clear of the walls and corners, and the title sits above the walls (round 9 and 10 fixes).

---

## 8 / Screens and states

Each row has light and dark files at the sizes shown. File names follow `<screen>-<state>-<width>-<light|dark>.svg`.

| Screen | States designed | Sizes | Key rules |
| ------ | --------------- | ----- | --------- |
| **Walkthrough** | four steps | built, not drawn | Enter your sets, Pick your pool, Choose what to keep, Start your workout. A picture made of the app's own parts, a heading and one or two sentences. Next, Back, swipe, and Skip on every step. Shows once; Settings has "How OddPool works". It saves nothing |
| **Convert · Quick** | empty, choose what to keep, either choice picked, fits the pool, mid-pool, 17.5 m finish setting off and on, 33⅓ m, distance can't be kept, invalid input | 375 / 393 / 440 | Starts empty, with an invitation in Your sets. Nothing is pre-selected while there is a choice: Start workout, Share and Save stay disabled until the swimmer picks. A fit, or two equal answers, is selected by itself. When the distance can't be kept, one card and one line that says why |
| **Convert · Workout** | empty, one set, 5-set demo, set with both results, error, reorder, a choice for one set, delete + Undo, summary (+ / − / 0) | 393 (fixture at 375 / 440) | Clear all sets keeps the pool and offers Undo. A chip beside the pool chip sets what to keep for the workout ("Keep sets", "Keep distance"). A set's sheet shows both as a radio choice; picking the other one is for that set only. Each set shows every change in badges |
| **Pools sheet** | presets (20 m, 25 m, 50 m, 25 yd), custom, 33 / 33.3 / 33⅓ m compare, decimal comma, named pool, delete, invalid | 393 | The length is a NumberField, 5–100 m in whole steps; 33⅓ has its shortcut and decimals are typed. Typing 33.3 shows all three side by side with a 33⅓ m chip. Deleting a pool never changes saved workouts |
| **Saved** | empty ("Enter my sets"), pinned + recents, row menu, rename, duplicate, copy for another pool, delete confirm, recovery banner, deep-link fallback | 375 / 393 / 440 | Pinned plan is a Water card with a PINNED sticker and a Start workout button. Pinning is here only. Actions are in a "…" button on each plan and in the same long-press menu; no swipe-to-delete. When a plan swims a different distance than planned, both are named: "Swim 1,120 m", "Planned 1,200 m". Copies get a name of their own |
| **Pin** | replace confirm, done sheet with stamp and Add widget hint | 375 / 393 / 440 | A changed number of sets is confirmed first ("This changes your sets"), then "Replace your pinned plan?" if another plan is pinned. The done sheet shows the three widget steps on the first pin; later pins show "How to add the widget" |
| **Deck** | first, middle, last, resume, landscape, large text | 375 / 393 / 440, 852 landscape | One set per card: "Set 2 of 5" and progress, name, a "Was 8 × 50 m" badge or "As planned", the figure with its lengths, facts (rest, total, finish at), lane, Previous / Next. Buttons "Previous set" / "Next set" / "Finish workout", 56 pt. Start workout on Convert starts it at once. Opened from Saved or a widget it is a look, with one green Start workout button. On its side on a small phone, the next set stands where the lane does not fit |
| **Summary** | totals and what changed, after Finish workout | 375 / 393 / 440 | Done card shows the pool and "Back to last set". Apple's rating window may follow, by the rule in ADR 0012 |
| **Share** | system share sheet | 375 / 393 / 440 | Opens at once, with no question and no preview of ours. The picture says what changed (§15). It never shows notes or pool names |
| **Pace** | empty, valid (400 m in 8:00 → 2:00 / 100 m, 0:24 / 20 m), invalid | 375 / 393 / 440 | Distance, minutes and seconds are NumberFields. The result updates as they change; a wrong value fills its own field and shows no result. The pool chip changes the pool for this pace only, and a pool picked here stays when Convert's changes. Fields stack at accessibility sizes. Footer: "An estimate only. It never changes the rest in your plan." |
| **Settings** | list, erase confirm | 375 / 393 / 440 | Default units, Haptics, Reduced effects, Show workout on Lock Screen, Hide names, How OddPool works, Privacy, Email support, Erase all data. Changes apply at once, so there is only Done. Privacy opens inside the app; it ends with a link to the full policy on the website. Email support opens a new email and never shows the address; with no mail app it offers the support page. After Erase the app is as on first launch; if something could not be deleted it says so |
| **Launch** | canvas, halftone corners, empty tab bar | 375 / 393 / 440 | No splash art (HIG) |

**Cross-screen behaviours (prototype round 10, extended in Phase 7):**
- **Draft safety:** "Edit a copy" and Clear all sets replace what was entered, and a toast offers Undo for 6 s.
- **Start workout:** until it is tapped, nothing is on the Lock Screen, the sets stay put and Close asks nothing.
- **Deck resume:** End workout remembers the set. Start workout then asks "Pick up where you left off?" with Start over / Resume, and both start at once. The place is forgotten when an earlier set changed.
- **Screen on:** the display stays on while a started workout shows a set, not on the Summary.
- **First-run hints:** see §12.4.
- **Links:** one that is broken, or names a workout that is gone, opens Saved with "That plan isn't here anymore". Deck opens over an editor, and the typed text is still there afterwards.
- **Summary before swimming:** Lock Screen widgets open the Summary as "5 sets", with Share and Start workout.
- **Finish is undoable:** "Back to last set" on the Done card returns to the last set and restarts the Live Activity.

---

## 9 / Motion

Source: `design/motion/motion.json`, `motion-sheet.svg`, and the lane and stamp storyboards.

| Name | Trigger | Duration and curve | SwiftUI | Reduce Motion / Reduced effects |
| ---- | ------- | ------------------ | ------- | ------------------------------- |
| `press` | Touch down on a panel or button | 90 ms ease-out, sinks 3 pt | `.easeOut(duration: 0.09)` | Outline 2.5 → 4 pt, no movement |
| `strategyChange` | Pick or switch strategy | 200 ms snappy, no bounce | `.snappy(duration: 0.2)` + `.contentTransition(.numericText())` | Instant values; VoiceOver reads a one-line summary |
| `laneResolve` | New result | 450 ms (1 length), 600 ms (2), 700 ms (compressed) | `KeyframeAnimator` on route progress | Static route, end arrow, Flip at the finish |
| `stamp` | Save, pin, Done | 220 ms critically damped spring, 1.3× → 1×, settles at −7° | `.spring(duration: 0.22, bounce: 0)` | Static check mark, same haptic |
| `hint` | A hint becomes due | 180 ms ease-out fade | `.easeOut(duration: 0.18)` + `.opacity` | Instant |
| `screenSlide` | Quick ↔ Workout, walkthrough steps | 300 ms snappy slide in the direction of travel | `.snappy(duration: 0.3)` + `.move(edge:)` | Instant |
| `deckNext` | Next / Previous set | 180 ms ease-in-out slide in the direction of travel | `.easeInOut(duration: 0.18)` + `.move(edge:)` | Cross-fade 180 ms |
| `liveActivity` | Set changes | 180–600 ms system transitions | `.contentTransition(.numericText())` | Values swap in place; nothing animates on Always-On |

Rules (all motion):
- Results appear before motion starts.
- Any input change cancels running motion and jumps to the new end state.
- Each animation plays once: no loops, bounce, flashing or idle motion.
- Reduce Motion (iOS) and Reduced effects (in-app) both use the fallbacks. `MotionPolicy` decides.

---

## 10 / Haptics

- One success haptic on Save, Pin and Done (with the stamp).
- One light tap when a card or button goes down (owner request, 2026-12-23).
- One light selection tick per float while a number ruler is pulled by hand (owner request, 2026-12-22). None when the value is typed.
- None per keystroke, none from the Live Activity.
- The Haptics setting turns all of them off.

---

## 11 / Copy

`design/copy/strings.md` holds the voice, the vocabulary and every text of the app by key.

- English with UK spelling (metres). Numbers and decimals follow the device locale.
- Say what happens in the swimmer's words, once per screen: "What do you want to keep?", "2 more sets", "Start workout".
- Sentence case. No exclamation marks, no em dashes, no jokes in errors or workout instructions.
- Errors say what is wrong and the allowed range in one line, without blame.
- Changes are always stated: number of sets, distance of each and rest. No coaching or claims of equal training effect.
- **Set** is one line of a workout, **length** is one crossing. The choices name what is kept: **Keep 8 sets**, **Keep 400 m** (ADR 0009). Inside a workout a changed count is written in figures, "8 × → 10 ×" (ADR 0010).

---

## 12 / Accessibility

### 12.1 Must ship on every screen

- VoiceOver: every element has a label with long units ("metres", "seconds"). Arrows and walls have text equivalents. Cards, rows and the summary bar each read as one element.
- Dynamic Type up to AX5. Targets ≥ 44 pt (56 pt in Deck and for primary buttons). Body contrast ≥ 4.5:1.
- Reduce Motion, Reduced effects, Increase Contrast, Differentiate Without Color, Bold Text, Smart Invert (art is excluded from inversion).

- Errors under a field are spoken as soon as they appear. Unit switches read "Metres" and "Yards".
- Small text on Paper uses `textSecondary`, never the system grey, which is under 4.5:1 there.
- `AccessibilityAuditTests` runs Apple's audit of tap areas, descriptions and traits on every screen, at standard and AX5 text.

### 12.2 Large text (AX3 and up), from `design/screens/large-text/`

- Side-by-side panels become one column, and the screen scrolls.
- Deck facts become label / value rows. Deck buttons stay pinned at the bottom; "Previous set" shortens to "Previous".
- Hero numerals grow to about 1.25× only.

### 12.3 Increase Contrast and Differentiate Without Color, from `design/screens/a11y/`

- **Increase Contrast:** secondary text becomes full Ink / Paper, dark outlines become Paper, outlines go to 3.5 pt, halftone is removed.
- **Differentiate Without Color:**
  - Changed values gain a heavy underline as well as the Punch fill.
  - Switches show the iOS On/Off labels.
  - Walls are always text plus an arrow; badges always carry words, never colour alone.

### 12.4 First time (owner request 2026-12-23, ADR 0009)

The walkthrough (§8) opens on the first launch. Two hints are left, each shown once.

| Hint | Where | Shown when | Gone after |
| ---- | ----- | ---------- | ---------- |
| "Tap … on a workout…" | Under the Saved list | There is a saved workout | Dismiss, using the menu, or leaving Saved |
| Three widget steps | Pin done sheet | First pin | Closing the sheet |

A phone that already holds work but no record of what was shown (restored from a backup) sees none of these. The strip had no mockup round; its look follows §5.

---

## 13 / Widgets

The source is `design/widgets/`; rules follow app.md §07 and Apple_Guidelines.md §6.

| Family | Content | Tap |
| ------ | ------- | --- |
| `systemSmall` | Cap pool chip, giant lengths number, "lengths", total distance, Flip landing in the corner | Pinned deck |
| `accessoryRectangular` | "20 m pool · 60 lengths" over "1,200 m · ends ← Start" | Pinned summary |
| `accessoryCircular` | Goggles motif and total lengths with a short unit | Pinned summary |

- Planned totals only, never live progress. No names beyond the pool length.
- Empty state: "No plan pinned / Pin one in OddPool", opening Saved.
- Long plans drop the numeral from 64 pt in steps to 24 pt; they never truncate. On the Lock Screen, words drop before digits.
- Labels stop growing at xLarge text, because a widget cannot grow.
- "Pinned summary" is the Summary before swimming (§8).
- Accented and vibrant modes use the goggles motif, never a white Flip (it read as a ghost).
- No animation inside widgets.

---

## 14 / Live Activity (Dynamic Island and Lock Screen, ADR 0004)

The source is `design/live-activity/`; the rules are in ADR 0004 and Apple_Guidelines.md §6A.

- **Presentations:** compact (goggles · `2/5`), minimal (set number), expanded (name, figure, lengths each with rest, ends at, next, one button), Lock Screen (the same on OddPool surfaces). The Lock Screen card paints its own background, so its text always fits it.
- The island background is always black. Only the Lock Screen view uses Paper / Night.
- **Content:** the set's name (or "Set 2" when Hide names is on), its figure, lengths each **and rest on every set**, finish wall, next set, "30 of 60 lengths done" (finished sets only). No timers, pace, pool names or notes.
- **One button:** "Next set" ("Done" on the last one), via `LiveActivityIntent`.
- **Lifecycle:**
  - It starts on "Start workout" and survives locking the phone or switching apps.
  - Done shows "Workout done: N lengths in a 20 m pool" for 15 minutes.
  - End workout ends it at once.
- **The app never tells people to look at the Dynamic Island.** The Settings footer is the only explanation.

---

## 15 / Share image

The source is `design/export/`.

- 360 pt wide, rendered at 3× (1080 px). Always light Paper / Ink, even in dark mode. Opaque.
- **Contents:** pool size, the sets in order (figure, lengths, rest, total, "ends at"), totals, "was …" on changed sets, "Planned X · N sets changed", page numbers when there is more than one page, a small signature: Flip, OddPool and `oddpool.paulnixon.in` under it, on every page (ADR 0012).
- Pages split between sets (9 per page); the totals go on the last page.
- Notes and pool names are never on it.

---

## 16 / SwiftUI mapping (`App/DesignSystem`)

| Design | Swift | Notes |
| ------ | ----- | ----- |
| §2 colours | `Palette` (semantic names only) in an asset catalog with Any / Dark / High Contrast variants | Extension-safe copy for widgets |
| §3 type | `OddFont` with `.hero`, `.panelHero`, `.heading`, `.body`, `.bodyStrong`, `.callout`, `.caption`, `.sticker` | Built on `Font.system(_:design: .rounded)` + `relativeTo:` |
| §4 space | `Space.margin`, `.gutter`, `.rhythm`, `.outline`, `.corner`, `.shadow`, `.hit`, `.deckButton` | `outline` reads Increase Contrast |
| Panel, entry and choice cards, StatTile, PoolChip, Sticker, Badge, Stamp, buttons, row cell, summary bar, toast | One view per file, same names | `ComicButtonStyle` for press motion |
| LaneView | `LaneView` + `LaneRoute` (pure model of walls and turns) | Route model is testable without UI |
| Flip | `FlipShape` (`Shape`), `FlipPose` enum | Same paths as `design/flip/` |
| §9 motion | `MotionPolicy` + `Motion` tokens from motion.json | Reads Reduce Motion and Reduced effects |
| §5 NumberField | `NumberField` over `NumberRuler`; `NumberScale` holds the values, `RulerDrag` what a pull picks | Both pure and tested. Scrolling itself is a `UIScrollView` |
| §10 haptics | `Haptics` protocol injected; the ruler reads `playsHaptics` from the environment | Fake in tests |

No literal hex values or magic numbers in feature code (agents.md §5).

---

## 17 / Icon, launch and App Store frames

- **App icon (`design/icon/`):** Flip breaking an Ink waterline over a Water band with splash drops, halftone in one corner. 1024 px full-bleed masters with no baked corners: default (Paper), dark (Night), tinted (grayscale on black). Icon Composer layers: background + halftone, water + waterline + splash, Flip. Must read at 60 pt.
- **Launch:** the canvas, halftone corners and an empty tab bar, so the app appears to load in place.
- **App Store frames (`design/store/`):** five 1320 × 2868 px frames with app.md §09 captions. Backgrounds in order: Water, Cap, Paper, Night, Water. The phones are stand-ins: real captures replace them at submission (Guideline 2.3.3).

---

## 18 / Decisions settled for v1.0

These were open in review rounds. v1.0 records the current choice; the owner can change any of them before sign-off.

| # | Decision | v1.0 choice | Source |
| - | -------- | ----------- | ------ |
| 1 | Names of the choices | **Keep 8 sets** and **Keep 400 m** (in Workout: Keep sets, Keep distance) | Owner, 2026-12-23 (ADR 0009) |
| 2 | Five colour additions | Approved (§2.2) | Rounds 1–2 |
| 3 | Strategy pre-selected on first load | No; Save disabled until a pick | Round 1 |
| 4 | Badge wording | "2 more sets", "30 s more rest", "80 m less, over 10%" (ADR 0009) | Round 6, 2026-12-23 |
| 5 | Save feedback | SAVED stamp for about 1.4 s; Pin keeps PINNED + Add widget sheet | Round 8 |
| 6 | Store frame order and colours | Water, Cap, Paper, Night, Water | Round 8 |
| 7 | Pin replacing a plan | Always ask first | Round 4 (owner) |
| 8 | Tinted widgets and Lock Screen | Goggles motif | Round 6 (owner) |
| 9 | Hide names on the Lock Screen | Off by default | Round 10 |
| 10 | Deck button | "Previous set" | Round 10, 2026-12-23 |
| 11 | Recovery when Saved can't be read | Keep the file, show a banner with Try again / Share file, start a fresh list | Round 4 |

**Build rules carried into Phase 6 (not visual):** end orphaned Live Activities on launch and set `staleDate` (P6-05).

---

## 19 / Not verified yet, and change log

**Not verified (needs the real build or a device):**
- Colours, contrast and motion timing on a real iPhone screen in bright light (Phase 4, Phase 9).
- Which Live Activity view Apple Watch, CarPlay and the Mac show, and whether the Lock Screen button asks to unlock (P7-07).
- App Store screenshots must be real captures.
- VoiceOver by ear, switch and pull haptics, and the rope's feel on a real iPhone. The iPhone Duo was not checked.

| Version | Date | Change |
| ------- | ---- | ------ |
| 1.7 | 2026-12-23 | Owner request after using the app (ADR 0009): the first screen as three questions with cards that are buttons, "Keep 8 sets" / "Keep 400 m", "set" and "part", Add sets / Save / Start workout at the bottom, sideways swipe, light taps, walkthrough, direct share, no sample (§3, §5–§8, §10–§12, §14, §15, §18). The Lock Screen card paints its own background. The mockups still show the older screens |
| 1.8 | 2026-12-23 | Owner request (ADR 0010): a line of a workout is a set, not a part. "No workouts yet", "Add workouts", and figures for a changed count inside a workout |
| 1.6 | 2026-12-23 | Owner request: sets and swims instead of reps, and all text rewritten after a review (ADR 0008, §1, §5, §7, §8, §11). "lengths" goes under the big numbers when a panel is too narrow, so no number is cut. The mockups still show the older words |
| 1.5 | 2026-12-22 | Usability review, approved by the owner (ADR 0007): Swim and Share are Convert's main buttons, Save and New workout in a "…" menu, Pin in Saved, "Start workout" in Deck, lengths first with the pool's unit, equal answers selected by themselves (§2, §5, §6, §8, §12.4, §14). The mockups still show the older buttons and figures |
| 1.4 | 2026-12-22 | Phase 9: spoken errors and long units everywhere, readable form notes, disabled primary buttons readable in dark mode (§12.1). On a small phone on its side, Deck shows what comes next where the lane does not fit (§8) |
| 1.3 | 2026-12-22 | Owner request: numbers are set by pulling a lane rope (NumberField, §5, §10). After the design council: both strategies stay side by side, Edit chip on the set, "…" on saved plans, planned and swum distance named (§5, §8, §12.4). The mockups still show the older panels and fields |
| 1.2 | 2026-12-22 | Owner requests: `go` green for buttons that open Deck (§2, §5), no visible top bar (§6). Phase 8: Pace and Settings as built (§8) |
| 1.1 | 2026-12-22 | Phase 7: first-run hints (§5, §8, §9, §12.4, `hint` colour), pin sheet steps, summary before swimming, link behaviour, widget text rules (§13) |
| 1.0 | 2026-12-21 | First full spec after review rounds 1–10. Approved by the owner the same day |
