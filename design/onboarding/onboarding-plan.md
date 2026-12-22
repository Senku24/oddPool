# OddPool first-run onboarding plan

**Status:** approved by the owner 2026-12-22 and built in Phase 7, except the Settings rows (P8-02). **Date:** 2026-12-21.
**How it was built:** the open questions in §10 follow the recommendations (no onboarding screens, metres by default, no extra More button, Live Activity starts silently). No mockup round was done, so the owner has not reviewed the strip's look. Flip is left out of the strip, because iPhones in portrait are always the narrow width.
**Changed since (ADR 0007):** Swim and Share are the main buttons, Save is in a "…" menu, Pin is in Saved, and the Live Activity starts on "Start workout". Rows 7, 9 and 10 of the journey describe the first version.
**Sources of truth used:** app.md §03 §04 §06 §07 §09, plan.md §4.3 §6.3 §8, design.md v1.0, Apple_Guidelines.md, design/copy/strings.md, `design/tools/prototype_app.js`.

> Everything marked **PROPOSAL** changes design.md, strings.md, plan.md or persisted data and needs owner approval before it is built. Section 9 lists them all.

---

## 1 / Goal and success measure

**Recommendation in one line:** no onboarding screens. The first-minute Convert screen already in app.md §03 *is* the onboarding. Add at most four small, once-only inline hints for the things the screen cannot say by itself.

**Goal:** a first-time swimmer reaches a correct, understood result (distance and finish wall) from a cold start with zero screens to dismiss, no permission prompt, no account and no setup.

| Measure | Target | How measured (no analytics, agents.md §3) |
| ------- | ------ | ------------------------------------------ |
| Screens or alerts before first value | 0 | UI test: cold launch shows Convert, no sheet, no alert, no system permission prompt |
| Taps to first result | 1 (tap a strategy panel) | UI test and observed |
| app.md §09 five-swimmer test | ≥ 4 of 5 independently convert the sample *and* name distance and finish wall in under 60 s | Moderated test, script in §8.3 |
| Understood that the sample is not their data | 5 of 5 answer "whose numbers were those?" correctly | Moderated test |
| Hints noticed and not resented | No swimmer needs a moderator prompt because of a hint; none says a hint blocked them | Moderated test |
| Week-later reuse and "which step did you still do by hand?" | Collected as app.md §02 asks | Follow-up call |

This keeps app.md §03 intact ("Open immediately to Convert", "No intro carousel", "Quick one-off conversion never requires a save").

---

## 2 / Apple guidance and how it applies

All pages below were read in full on 2026-12-21. The HTML pages only render with JavaScript, so I read Apple's own DocC JSON for the same pages (`https://developer.apple.com/tutorials/data/design/human-interface-guidelines/<page>.json`). Text below is paraphrased.

| Apple source | What it says | Applies to OddPool as |
| ------------ | ------------ | --------------------- |
| [HIG Onboarding](https://developer.apple.com/design/human-interface-guidelines/onboarding) | People should be able to learn by using the app; if onboarding is needed it should be fast, fun and optional, and it comes after launching, not as part of it. Teach through interactivity. Prefer context-specific tips over one flow. Put instructions near the area they describe. If a tutorial is skipped, don't show it again, but make it findable later (for example in settings). Teach your app, not the device. Postpone nonessential setup; give sensible defaults. Ask for permissions at the moment of need. Let people experience the app before asking for ratings. | No onboarding flow. The real sample is the interactive lesson. Hints sit beside what they explain. No setup (units, pool, name). No permissions at all. No rating prompt in v1. Settings gets a switch and a replay row (PROPOSAL). |
| [HIG Launching](https://developer.apple.com/design/human-interface-guidelines/launching) | Launch instantly. Launch screen should look almost the same as the first screen, have no text, advertise nothing. A splash screen is optional and belongs at the start of onboarding. Restore previous state so people continue where they left off. | Launch screen already matches Convert's first frame (design.md §17). No splash. Cold start restores the draft (app.md §04). |
| [HIG Offering help](https://developer.apple.com/design/human-interface-guidelines/offering-help) | Relate help to the task being done now and make it easy to dismiss. A tip is a small transient view for new or less obvious features. Use an inline tip to keep surrounding content visible; a hint-style tip when it is not tied to one control. Tips suit features that take three actions or fewer. One or two sentences, action-oriented, never promotional. Use rules so people who already used a feature don't see its tip. Keep a reasonable cadence between tips. | Four hints, inline (never popovers, so nothing covers the numbers), one or two sentences, each gated by an event rule and retired for good. Never more than one hint on screen. |
| [TipKit overview](https://developer.apple.com/documentation/tipkit) | iOS 17+. Use tips sparingly for non-obvious features people haven't found. The overview says not to use tips to guide people through your app or for promotion. | Reason **not** to use TipKit for the first minute (see §5.5). |
| [HIG Loading](https://developer.apple.com/design/human-interface-guidelines/loading) | Show something as soon as possible; blank screens read as broken. | Nothing loads from a network. The sample renders on the first frame from bundled data. |
| [HIG Feedback](https://developer.apple.com/design/human-interface-guidelines/feedback) | Match the weight of the feedback to the importance. Alerts only for critical, actionable news. Confirm only significant completed tasks. Use more than colour. | Hints are passive (no alert, no modal). Save/Pin keep the existing stamp and one success haptic. |
| [HIG Privacy](https://developer.apple.com/design/human-interface-guidelines/privacy) | Ask permission only when a feature clearly needs it, avoid asking at launch, explain why. | We request no permission, so there is nothing to explain or pre-prompt. Live Activities and widgets need none (Apple_Guidelines.md §6A). |
| [HIG Accessibility](https://developer.apple.com/design/human-interface-guidelines/accessibility) | Describe the interface for VoiceOver. Be careful with fast or blinking animation; when Reduce Motion is on, tighten springs, remove movement on x/y/z and use fades. | Hints appear with a plain fade only; Reduce Motion and "Reduced effects" both make that instant or a fade. All hints are readable by VoiceOver and dismissible by an accessibility action. |
| [App Review 5.1.1(v)](https://developer.apple.com/app-store/review/guidelines/) | Without significant account features, let people use the app without a login. | No login, ever. |
| [App Review 4.2](https://developer.apple.com/app-store/review/guidelines/) | App must be useful and "app-like", not a repackaged site. | The sample gives value in one tap, which also helps reviewers (Review Notes should list the sample steps, app.md §09). |
| Apple_Guidelines.md §6A (cites HIG Live Activities) | The app must not draw attention to the Dynamic Island. | **No** Live Activity hint is added. The Settings footer remains the only explanation. |

**Not verified:** whether TipKit's datastore is excluded from our "Erase all data" and whether TipKit needs a privacy-manifest reason entry. I did not find either stated on the pages I read, so both are marked unverified in §5.5. The default state of TipKit's iCloud sync option (`cloudKitContainer`, documented as an opt-in setting) was not confirmed either.

---

## 3 / The first-launch flow

Principle: every step is a normal screen of the app. Nothing is modal, nothing is skippable because nothing is in the way.

### 3.1 Step by step (cold start to first saved plan)

Steps 7, 9 and 10 updated 2026-12-23 for ADR 0007. The flow of the whole app is in `docs/user-flow.md`.

| # | Moment | On screen | User does | App says (existing keys unless marked NEW) | Motion and Reduce Motion |
| - | ------ | --------- | --------- | ------------------------------------------ | ------------------------ |
| 0 | Launch | Launch screen, identical to Convert's first frame, no text (design.md §17) | Nothing | None | Static. No splash. |
| 1 | First frame (0 to 5 s) | Convert · Quick on the sample: `SAMPLE` sticker, "20 m pool ▾" chip, hero `8 × 50 m`, "Freestyle · 15 s rest", lane with ghost marker and "50 m ends mid-pool", two strategy panels (nothing preselected), line "Pick one to see where you finish.", Save disabled | Reads, taps a panel | `convert.sample.sticker`, `convert.lane.midPool`, `convert.pick.hint` | Nothing animates on load. No Flip entrance. |
| 2 | First pick | Chosen panel expands, lane resolves, title reads "Set ends at Start", "Back at start", Save enabled, other option shown as a switch row | Taps "Keep reps" or "Match distance" | `convert.lane.backAtStart`, `strategy.*`; VoiceOver announces the existing strategy summary | `press` 90 ms, `strategyChange` 200 ms, `laneResolve` 450 to 700 ms. Reduce Motion: instant values, static route, end arrow. Result is on screen before motion starts. |
| 3 | Hint H1 appears | Inline hint under the selected panel (PROPOSAL, §4) | Reads; taps the target or pool chip, taps X, or ignores it | `hint.makeItYours` **NEW** | 180 ms fade in. Reduce Motion or Reduced effects: appears instantly. |
| 4 | Compare (optional) | Taps "Switch to Match distance" row; the panel updates, the original set is unchanged | Taps the switch row | None; the visible switch row is the affordance | `strategyChange`; changed values outlined |
| 5 | Make it theirs | Tap hero opens the set editor sheet; tap pool chip opens Pools sheet. `SAMPLE` sticker clears on first edit; H1 retires | Enters own numbers or pool | Existing editor and Pools strings | Sheet transitions are system |
| 6 | Own result with Far finish (maybe) | Lane title reads "Set ends at Far" for the first time; hint H2 appears (PROPOSAL) | Reads | `hint.walls` **NEW** | Same fade |
| 7 | Save | Opens "…" and taps "Save plan" | Two taps | `action.savePlan`, `saved.stamp` | `stamp` 220 ms, ~1.4 s, one success haptic. Reduce Motion: static check, same haptic. |
| 8 | Saved tab | First saved row under "Recent". H3 appears under the list (PROPOSAL) | Opens Saved | `saved.title`, `hint.savedMenu` **NEW** | Fade, as above |
| 9 | Pin (optional) | In Saved: "…" or long-press, "Pin plan"; changed-reps confirm if reps changed, then "Replace your pinned plan?" only if one exists | Confirms | `pin.stamp`, `pin.done.title`, `pin.done.step1/2/3` shown **only the first time** (H4) | `stamp` as above |
| 10 | Deck (optional; "Swim" works from step 2 on, no save) | Full-screen Deck as a look, with "Check the plan on dry land first." until "Start workout" | Taps Swim, then Start workout | `action.swim`, `deck.firstNote`, `deck.start` | `deckNext` 180 ms; Reduce Motion cross-fade |

Notes:
- **Sample-to-own-data is the real onboarding gap.** The sample is correct but not the swimmer's pool. H1 exists only to say "that was the sample; tap the target or the pool to use yours."
- **Quick conversion needs no Save** (app.md §03). Swim, Share and "Add a set" stay visible, so nothing in the hint chain pushes the swimmer to save.
- **Empty Saved on first visit** (before any save): the existing empty state ("Nothing saved yet", "Saved workouts stay on this phone", "Try a 20 m pool"). That button returns to Convert and selects the sample. If the draft is still the untouched sample, no Undo toast appears (design.md §8 draft-safety rule applies only to edited drafts).
- **Pace tab first visit:** existing empty state only; no hint.
- **No permission prompts, no account, no ratings prompt, no tutorial video, no "What's new".**

### 3.2 What the swimmer never sees

Intro carousel, "Skip" button, unit or pool questionnaire, notification or Photos prompt, sign-in, tutorial overlay, coach marks that dim the screen, a hint about the Dynamic Island.

---

## 4 / In-context hints

Four hints. Rule for all: inline, one at a time on screen, never a popover, never modal, no timers, no animation loop, no haptic. One or two sentences (HIG Offering help).

### 4.1 Hint catalogue

| ID | Where | Trigger (all must hold) | Dismissed by | Counts as seen when | Never repeats because |
| -- | ----- | ----------------------- | ------------ | ------------------- | --------------------- |
| `H1 makeItYours` | Convert · Quick, directly under the selected panel | Hints on, `H1` unseen, draft is the sample, a strategy is picked | X button, or any of: edit the target, change the pool, Save, Pin, open Deck | Dismissed, or any of those actions | ID is stored in the seen set |
| `H2 wallsExplained` | Convert (Quick or Workout), under the lane title | Hints on, `H2` unseen, the lane title shows "Ends at Far" or "Set ends at Far" for the first time | X button, or the next input change | Dismissed, or next input change | Stored |
| `H3 savedMenu` | Saved tab, one line under the last row of the list | Hints on, `H3` unseen, the list has at least one workout | X button, or opening a row menu | Dismissed, opened a menu, or the Saved tab was left once while it was visible | Stored |
| `H4 widgetSteps` | Pin done sheet (the existing "Add widget" hint, design.md §8 Pin) | Hints on, `H4` unseen, first successful Pin | Closing the sheet | Sheet shown once | Later pins show the compact sheet; "How to add the widget" re-expands the three steps on demand |

### 4.2 Deliberately not hinted

| Surface | Why |
| ------- | --- |
| Pool chip | Chip already reads "20 m pool ▾" and has the VoiceOver label "Change pool". H1 covers the sample-to-own transition. |
| Strategy choice | Two labelled panels plus "Pick one to see where you finish." (`convert.pick.hint`, stays as ordinary UI, always shown while no pick). After a pick, a visible "Switch to …" row teaches comparing. |
| Return after each rep | `return.why` already sits beside the toggle. |
| Deck first card | `deck.firstNote` is a safety line, shown every time on card 1. Buttons are labelled. |
| Live Activity | Apple says not to point at the Dynamic Island (Apple_Guidelines.md §6A). The Settings footer (`settings.live.footer`) stays the only explanation. First Deck open starts it silently if the setting is on (see open question 4). |
| Rating, review, share nudges | Not in v1. |

### 4.3 Hint presentation (visual PROPOSAL, needs a design round)

- A flat strip (no halftone, no hard shadow), 2.5 pt Ink outline, 14 pt corners, Water-tint fill in light and Night-raised fill in dark; text 17 pt body in the Ink / Paper semantic token; Flip idle at 32 pt on the leading edge only when the width is regular (hidden at AX3 and up so text gets the room).
- Dismiss target 44 × 44 pt at the trailing edge, `xmark` SF Symbol. At AX3 and up it becomes the text button "Dismiss".
- Placement never covers numbers, the lane or a primary action. Sticky summary and Save stay visible.
- Colours come from design tokens only (agents.md §5). 4.5:1 contrast checked in both modes and with Increase Contrast.
- Needs mockups: Convert after pick with H1 at 375 and 393 and AX5, Far result with H2, Saved with H3, Pin done compact and first-time, Settings with the new rows.

### 4.4 Proposed copy (NEW keys, strings.md style)

| Key | String |
| --- | ------ |
| hint.makeItYours | That was the sample. Tap Edit or the pool to use your own. |
| hint.walls | %1$@ is the wall you start at. %2$@ is the other end. (args: `wall.start`, `wall.far`) |
| hint.savedMenu | Tap … on a workout to rename, copy, pin or share it. |
| hint.dismiss | Dismiss (button text at AX3 and up) |
| hint.dismiss.a11y | Dismiss hint |
| pin.done.showSteps | How to add the widget |
| settings.hints | Show hints |
| settings.hints.footer | Short hints appear once, beside what they explain. |
| settings.hints.replay | Show hints again |
| settings.hints.replayed | Hints will show again. |

Voice check: outcome first, sentence case, no exclamation marks, no jokes, no "lap", no coaching, no unit in the copy (so the yards case needs no variant).

VoiceOver labels (add to strings.md §Accessibility): hint element reads its text; custom action "Dismiss hint"; X button label `hint.dismiss.a11y`.

---

## 5 / State model

### 5.1 Flags

| Name | Type | Default | Meaning |
| ---- | ---- | ------- | ------- |
| `hints.enabled` | Bool | `true` | Settings → Show hints |
| `hints.seen` | Set of hint IDs (`makeItYours`, `wallsExplained`, `savedMenu`, `widgetSteps`) | empty set, written at first frame | Hints already served. Unknown IDs from a newer build are ignored, so the set is forward compatible. |

The presence of the `hints.seen` key doubles as "this install has launched before". There is no `onboardingComplete` flag because there is no onboarding screen.

### 5.2 Where it persists (PROPOSAL, plan.md §8)

- **Recommended: `UserDefaults`** (the same place plan.md §8.1 already puts units, haptics and reduced effects), app-only writes, keys `oddpool.hints.enabled` and `oddpool.hints.seen`.
  - **Schema impact:** none. `library.json` schemaVersion stays 1; no migration. Add a "UserDefaults keys" section to `docs/data/schema.md` and one row to plan.md §8.1.
  - The privacy-manifest entry for `UserDefaults` (required-reason API) is already needed for the settings, so no new declaration.
  - Why not `library.json`: a corrupt or recovered library would also wipe teaching state, and hints are not user data.
- **Alternative:** a `ui.seenHints` array in `library.json` v1. Costs nothing now (P5 has not shipped a schema), but couples hints to recovery behaviour. Owner may prefer it for "one place for everything"; say so and I'll adjust.
- Never in the App Group, never read by the widget.

### 5.3 Transitions

| Event | Change |
| ----- | ------ |
| First frame ever (key absent) | If `library.json` already holds plans or the draft is non-sample (restored data, flags lost): write `seen` = all four IDs, silently. Otherwise write `seen` = {}. |
| Hint shown | Nothing yet (a kill mid-hint shows it again next time, once) |
| Hint "counts as seen" (§4.1) | Insert ID, write immediately |
| Settings → Show hints off | `enabled` = false; hints hide; `seen` untouched |
| Settings → Show hints on | `enabled` = true; unseen hints may appear when their trigger next fires |
| Settings → Show hints again | `seen` = {}, toast `settings.hints.replayed` |
| Settings → Reset sample workout | Draft replaced by sample (existing Undo rule). Flags untouched |
| Settings → Erase all data | Existing deletions plus `seen` and `enabled` removed. App returns to Convert with a fresh sample and hints armed. Live Activity ends, widget snapshot cleared (existing rules) |
| Restored draft on cold start | No hint unless a trigger holds for the restored draft (a restored sample with a pick still shows an unseen H1; a user draft never shows H1) |
| Returning user, any later launch | No launch-count logic. Hints only fire from the triggers above; none are time- or launch-based |

### 5.4 Rules that keep it honest ("no silent behaviour")

- Hints never change data, never auto-select a strategy, never alter reps, distance or rest.
- Dismissing or ignoring a hint has no effect on the plan.
- The only thing the app does silently is suppress hints for restored data (first row of §5.3). That affects no user data.

### 5.5 TipKit: not recommended

| Question | Answer |
| -------- | ------ |
| Available? | Yes, iOS 17+ matches our deployment target (ADR 0002). |
| Offline and no network? | It runs on-device. It has an opt-in iCloud sync option (`cloudKitContainer`), which we would never set. Whether sync is off by default is **unverified**. |
| Persists its own data? | Yes: `Tips.configure` "loads and configures the persistent state of all tips", with a configurable datastore location and a `resetDatastore()` for testing. That is a second persistence layer outside our one-actor, app-only-writer rule (agents.md §5). |
| Acceptable under "no silent behaviour"? | Only if documented and wired into Erase all data (`resetDatastore()`), which I could not verify works at runtime after configuration. Not worth the risk for four hints. |
| Fit? | Apple's overview says tips are not for guiding people through an app. Our hints are first-run guidance. The `Tip` rules engine and `displayFrequency` are also overkill for four fixed hints. |
| Recommendation | A tiny hand-written `HintCoordinator` (value-type rules, injected `UserDefaults`, pure and unit-testable). Revisit TipKit only for post-v1 discoverability of new features. |

---

## 6 / Edge cases

| Case | Behaviour |
| ---- | --------- |
| **VoiceOver** | No hint steals focus and none is announced automatically (no interruption of the strategy announcement). A hint is a separate element placed straight after the control it explains, so it is reached in reading order; its custom action "Dismiss hint" removes it, then focus returns to the explained control. The lane keeps its text equivalent ("2 lengths each rep, back at the start wall"). No gesture is required anywhere in the first minute. |
| **Large text AX3+ (up to AX5)** | Hints are full-width inline strips that grow and scroll with the page. Flip hidden, X becomes a text "Dismiss", strategy panels already stack (design.md §12.2). Nothing is clipped; hint never pushes Save off a pinned footer (hint scrolls with content). |
| **Reduce Motion / Reduced effects** | No lane or stamp motion (existing fallbacks). Hint fade is instant when either is on. No animation loops anywhere. |
| **Differentiate Without Color / Increase Contrast / Smart Invert** | Hint has an outline and text, never colour alone; Flip excluded from inversion. |
| **Yards default units** | Sample stays 8 × 50 m in a 20 m pool, because it is the app.md §03 fixture and a yards sample would not demonstrate a mid-pool finish. The `SAMPLE` sticker and "20 m pool" chip label it. Hint copy has no units. The 25 yd preset is in the Pools sheet. First-launch units do not guess from locale (open question 3). |
| **Interrupted first launch** | Draft autosaves (sample or edited) and restores. Flags are written only when a hint counts as seen, so a killed hint appears once more. A kill during the first Save keeps the draft (existing rule). |
| **Skips everything** | There is nothing to skip. If they never tap anything, Convert stays on the sample indefinitely, with Save disabled and the reason shown by `convert.pick.hint`. If they dismiss all hints, nothing returns. Settings → Show hints off silences the rest. |
| **User edits before picking** | Editing the target or pool first makes the draft non-sample, so H1 never shows. |
| **Match distance impossible / invalid input** | Existing warning and inline errors take the hint slot; hints never compete with warnings (a warning is shown, the hint waits). |
| **Landscape** | Convert is portrait-first; in landscape (Deck only) there are no hints. |
| **Airplane mode** | Irrelevant: nothing uses the network. |
| **Fresh install on a new phone from a backup** | `UserDefaults` restores with the backup; if it did not, the §5.3 guard retires the hints because data exists. |
| **iPad compatibility mode** | Same layout as iPhone; hints inline so no popover anchoring issues. |

---

## 7 / Accessibility and localisation

**Accessibility (additions to design.md §12):**
- Hints are native-sized text, Dynamic Type to AX5, 4.5:1 contrast, targets ≥ 44 pt.
- No onboarding step depends on swipe, long press, hover or colour. (H3 teaches a long press, so §9 question 2 asks whether to add a visible More button; VoiceOver already gets the same actions through custom actions on each row.)
- No sound. No haptic for hints. Haptics stay "one success haptic on Save, Pin and Done".
- All hints respect the Show hints switch, which is itself a standard `Toggle` with a footer.

**Localisation:**
- Every hint string is a `Localizable.xcstrings` key. No text in art, no text on the launch screen.
- `hint.walls` is built from `wall.start` and `wall.far`, so the wall names in the hint can never differ from the names on the lane.
- English (UK spelling) only at launch, as plan.md §15 Q5 recommends. Layouts must survive strings 40% longer (German, Finnish) and right-to-left (leading/trailing, not left/right); test with the double-length pseudolanguage and an RTL scheme.
- Hints contain no numbers or units, so decimal commas, yards and metres need no variants.

---

## 8 / Test plan

### 8.1 Unit tests (pure `HintCoordinator`, injected in-memory `UserDefaults` suite; app target, not OddPoolCore)

1. Empty store, no data → seen empty, key written, nothing eligible before a trigger.
2. Empty store with plans in `library.json` → all four IDs marked seen, no hint eligible.
3. H1 eligible only when sample ∧ strategy picked ∧ unseen ∧ enabled; ineligible after edit, Save, Pin, non-sample draft.
4. H2 fires once on the first "Far" finish, not on "Start"; not again after seen; not while a warning occupies the slot.
5. H3 eligible with ≥ 1 saved plan; becomes seen after menu open or tab left.
6. H4 shown on first pin only; second pin compact; "How to add the widget" re-expands without changing seen.
7. Show hints off hides all, keeps `seen`; on again resumes where it left off.
8. Show hints again clears `seen`.
9. Erase all clears both keys; Reset sample leaves them.
10. Unknown ID in stored set is ignored, not crashed on (forward compatibility); duplicate inserts are idempotent.
11. At most one hint eligible at a time (priority order H2 > H1 on Convert).
12. No hint code path writes to `library.json`, `draft.json` or the App Group (inject a spy store).

### 8.2 UI tests (XCUITest, `scripts/test-app.sh`)

1. Cold launch on a clean simulator: Convert is selected, `SAMPLE` visible, no sheet, no alert, no system permission prompt (add an interruption monitor and assert it never fires), Save disabled.
2. Tap Keep reps → Save enabled, H1 visible, only one hint on screen. Tap X → gone. Relaunch → absent.
3. Tap target to edit (instead of X) → H1 retired, `SAMPLE` cleared.
4. Enter 1,000 m in a 17.5 m pool (fixture: 57 lengths, 997.5 m, Far) with a pick → H2 appears once; change input → gone; repeat → absent.
5. Save → stamp shown; open Saved → H3 visible; leave and return → absent.
6. First Pin → three widget steps; second Pin (another plan, replace confirm) → compact sheet; "How to add the widget" shows the steps.
7. Settings: Show hints off → trigger H1 conditions → no hint. Show hints again → H1 returns.
8. Erase all data → app on Convert with a fresh sample, hints armed.
9. Kill during H1 and relaunch → draft restored and H1 shown once more.
10. Dynamic Type AX5 snapshot and accessibility audit (`performAccessibilityAudit`): hint text not clipped, dismiss ≥ 44 pt, Save still reachable.
11. Pseudolanguage (double length) and RTL run: hint wraps, no overlap.
12. Reduced effects on: hint appears with no animation; VoiceOver traversal order test on Convert after H1 (hint follows the selected panel, dismiss action present).

### 8.3 Usability script (app.md §02 five-swimmer test)

Setup: fresh install on a real iPhone (not a Simulator claim), airplane mode optional, screen recorded with consent, moderator says nothing about the app. Recruit five swimmers (app.md §02): for example two club swimmers, one traveller, one coach and one other; include one VoiceOver or large-text user if possible.

| Task | Prompt | Observe | Pass |
| ---- | ------ | ------- | ---- |
| T1 | "Open the app. Tell me what you think it does." | First glance, first tap, time to first tap | Taps a strategy panel unprompted within 15 s |
| T2 | "Your pool is 20 m. How would you swim this workout?" | Which panel; reads the lane title | States reps × distance and which wall they finish at |
| T3 | "Whose numbers were those?" | Understands sample | Says "the sample / not mine" |
| T4 | "Now your coach wrote 1,000 m. Your hotel pool is 17.5 m. What do you swim and where do you leave your towel?" | Edit flow, pool or target first, hint reading | Names 57 lengths, 997.5 m, Far wall in under 60 s with no moderator help |
| T5 | "Keep this one for tomorrow." | Save, find in Saved | Finds the saved row |
| T6 | "Put it on your Home Screen." | Pin, widget steps, adds widget | Completes with the steps or on their own |
| T7 | Interview | "What did the small tips say? Did any get in the way? What would you still do by hand?" | Records answers verbatim; notes any "lap" use |

Success: ≥ 4 of 5 pass T2 + T4 independently (app.md §02); every swimmer passes T3; no hint judged intrusive by more than 1. One week later: ask whether they reused the app and which step they still did by hand. Fix comprehension and math problems before polish (app.md §09).

Report honestly: simulator runs verify layout and logic only, never "device validation" (agents.md §7).

---

## 9 / Deltas needing owner approval

| # | Document and section | Change | Data impact |
| - | -------------------- | ------ | ----------- |
| 1 | design.md §8 Convert · Quick | Add inline hint H1 (`hint.makeItYours`) after the first pick while the draft is the sample | None |
| 2 | design.md §8 Convert · Quick/Workout, §7 | Add hint H2 (`hint.walls`) the first time a result ends at Far | None |
| 3 | design.md §8 Saved | Add hint H3 (`hint.savedMenu`) | None |
| 4 | design.md §8 Pin | Done sheet shows the three widget steps on the first Pin only; later a compact sheet with a "How to add the widget" button | None |
| 5 | design.md §8 Settings | Two new rows: "Show hints" switch and "Show hints again" button, with footer | `UserDefaults` only |
| 6 | design.md §9 Motion | New row `hint`: 180 ms fade in; instant with Reduce Motion or Reduced effects | None |
| 7 | design.md §12 | Hint rules: inline only, one at a time, dismiss ≥ 44 pt, text "Dismiss" at AX3+, no auto-announce | None |
| 8 | design.md new mockups | Design round for the hint strip, H1 to H4 states, Settings rows (§4.3) | None |
| 9 | design/copy/strings.md | The 10 NEW keys in §4.4 plus VoiceOver rows; optional `settings.erase.body` addition: "Hints show again." | None |
| 10 | plan.md §8.1 and docs/data/schema.md | Add `oddpool.hints.enabled` (Bool) and `oddpool.hints.seen` ([String]) in `UserDefaults`; no `schemaVersion` bump, no migration, no change to the privacy manifest beyond the `UserDefaults` entry already required for settings | **New persisted flags, `UserDefaults`, schema unchanged** |
| 11 | plan.md §4.3 and §9 | Add a row "First-run hints" to the screen inventory; add tasks in P4 (H1, H2, coordinator), P5 (H3), P7 (H4), P8 (Settings rows). Task IDs to be assigned by the owner | None |
| 12 | Apple_Guidelines.md §5 | Add a §5.10 "Onboarding and launching" with the §2 table of this document | None |
| 13 | Housekeeping (agents.md §2) | `design/onboarding/` needs its own `context.md`, and `design/context.md` needs a row for it. I was told to write one file, so I did not add them | None |

No change to app.md is proposed. Nothing here conflicts with app.md §03 ("No intro carousel").

**Source drift noticed (not mine to fix):** `design/tools/prototype_app.js` says "No saved workouts yet" for the Saved empty title; `strings.md` says "Nothing saved yet".

---

## 10 / Open questions for the owner

1. **Approve "no onboarding screens, four hints"?** The alternative is a short first-run carousel, which app.md §03 forbids and Apple advises against, so I do not recommend it.
2. **Saved row actions are hidden behind a long press** (design.md §8, no swipe-to-delete). Add a visible "More" button on each row as well? It helps discovery and makes H3 unnecessary for most people. VoiceOver custom actions are needed either way.
3. **Units on first launch:** keep metres as the default everywhere (design.md and app.md say so), or follow the device region (yards for US) for *new* pools after the sample? Recommend keeping metres and making no guess.
4. **First Deck open starts the Live Activity silently** (default on, ADR 0004). Keep that, given Apple's advice not to point at the Dynamic Island, or add a one-line note in the Deck's first-run state?
