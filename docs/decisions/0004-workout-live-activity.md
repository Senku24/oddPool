# 0004 — Workout Live Activity (Dynamic Island and Lock Screen)

- **Status:** Accepted for design (owner request, 2026-12-21). Build depends on design.md v1.0 sign-off.
- **Date:** 2026-12-21

## Context
The owner asked for a "notch animation for active workouts". On iOS that is a **Live Activity**: it shows in the Dynamic Island (compact, minimal and expanded) and on the Lock Screen. On iPhones without a Dynamic Island it shows on the Lock Screen only. `app.md` does not list it. `app.md` §04 Deck moves one set at a time and keeps no timers.

Apple rules that shape it (Apple_Guidelines.md §6A):
- Every presentation must be supported: compact, minimal, expanded, Lock Screen. The same views also appear in StandBy, the Apple Watch Smart Stack, CarPlay and the Mac menu bar.
- At most one interactive control is recommended. Update only when the content changes. Animations last up to 2 s. Show no sensitive data.
- Start it at a sensible time, let people turn it off in the app, and end it as soon as the task ends.
- Guideline 4.5.3: never use it for marketing or spam.

Options considered:
- (a) No Live Activity. Rejected: the owner asked for it.
- (b) A rep-by-rep tracker with timers and a "Rep done" button. Rejected: Deck counts sets, not reps (app.md §04). Timers would turn it into a coach, which agents.md §3 forbids.
- (c) **The current Deck set**, moved one set at a time with a single "Next set" button. **Chosen.**

## Decision
- From "Start workout" in Deck, the app shows one Live Activity for that workout (until ADR 0007 it started when Deck opened). A Settings toggle, "Show workout on Lock Screen", is on by default.
- **Content:**
  - Set label, set number ("Set 2/5"), the converted set ("10 × 40 m") and lengths per rep.
  - The wall the set ends at, the next set, and "30 of 60 lengths done", which counts finished sets only.
  - Lengths per rep and the rest are shown on every set, including sets with an odd number of lengths (round 10).
  - No timers, no pace, no saved pool name, no notes. The done summary gives the pool length ("in a 20 m pool"). "Hide set names there" replaces labels with "Set 2"; whether it should be on by default is an open owner decision.
- **Interaction:** one button, "Next set" ("Done" on the last set), built as a `LiveActivityIntent`. It runs in the app's process, so the app stays the only writer of saved data. Tapping anywhere else opens Deck at the current set.
- **Lifecycle:**
  - Starts on "Start workout" (ADR 0007). Updates only on Next set or Previous set.
  - Locking the phone or switching apps does not end it. Settings says so.
  - Done ends it with a "Workout done" summary on the Lock Screen that clears after 15 minutes. "Back to last set" in Deck reverses Done and restarts the activity at the last set.
  - End workout ends it at once, with no summary. Deck remembers the set and offers "Pick up where you left off?" next time.
  - Also ends when Deck is closed some other way. The 8-hour system limit is never reached in normal use.
  - Push updates are not used: no server, no `NSSupportsLiveActivitiesFrequentUpdates`.
- **No in-app pointer.** The app never tells people to look at the Dynamic Island (HIG); the Settings footer is the only place it is explained.
- **No alerts.** Updates never light the screen or play a sound. On notch iPhones it therefore stays on the Lock Screen, which is the intended behaviour.
- **Motion:**
  - The set number rolls (200 ms) and labels cross-fade (180 ms).
  - The mini lane redraws when the set changes (`laneResolve`, 600 ms, within the 2 s limit).
  - Reduce Motion swaps values in place.
  - Nothing animates on Always-On.
- **Permissions:** none. Live Activities need no notification permission. People can turn them off in iOS Settings or in OddPool's Settings.

## Consequences
- **Widget extension (OddPoolWidgets)** gains an `ActivityConfiguration` with views for compact, minimal, expanded and Lock Screen. It still imports only OddPoolCore and extension-safe files.
- **App target:**
  - `NSSupportsLiveActivities = YES` in Info.plist.
  - An `ActivityAttributes` type (static: workout id, set count, total lengths) whose `ContentState` holds the current set.
  - A `LiveActivityIntent` for Next set.
- **Plan changes:** new tasks P6-05 (Live Activity, Phase 6) and P7-07 (physical-device check), plus a Settings toggle in P8-02.
- **Tests:**
  - The content state is Codable and small.
  - Next on the last set ends the activity.
  - Turning the toggle off ends any running activity.
  - Hide set names removes labels.
- **Design files:** `design/live-activity/` (sheet, storyboard, phones) and the Live Activity simulation in `design/prototype/`.
- **Records:** logged as deviation D4 in `plan.md` §14. `Apple_Guidelines.md` §6A added.
