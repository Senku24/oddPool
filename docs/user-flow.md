# The user flow

**Date:** 2026-12-23. **Status:** describes the app as built, after P10-08 (ADR 0007).

How a swimmer is meant to move through OddPool, from the first launch to the pool and back. `design.md` §8 has the rules for each screen. `docs/release/swimmer-test.md` checks the first part with real swimmers.

## The idea in one line

"My workout was written for another pool. What do I swim here, and at which wall do I finish?"

## The map

```mermaid
flowchart TD
  Launch([Open the app]) --> Quick[Convert: Quick<br>one set]
  Quick <--> Workout[Convert: Workout<br>up to 50 sets]
  Quick --> Swim{{Swim}}
  Workout --> Swim
  Quick --> Share[Share picture]
  Workout --> Share
  Quick -. "… menu: Save plan" .-> Saved[Saved]
  Workout -. "… menu: Save plan" .-> Saved
  Saved --> Swim
  Saved --> Pin[Pin to widgets]
  Saved --> Copy[Copy for another pool]
  Pin --> Widget[[Home Screen and Lock Screen widgets]]
  Swim --> Look[Deck: look at set 1]
  Look -- Start workout --> Sets[Deck: set by set]
  Sets <--> Live[[Lock Screen and Dynamic Island]]
  Sets -- Done --> Summary[Summary]
  Widget --> Look
  Widget --> Summary
```

Three tabs: **Convert**, **Saved**, **Pace**. Settings is the gear at the top right of each.

## 1. The first minute

There is no intro, sign-in, question or permission prompt. The app opens on a sample.

1. **See the problem.** Convert shows 8 × 50 m in a 20 m pool. The lane shows that 50 m ends mid-pool.
2. **See two answers.**
   - **Keep swim count:** 8 × 2 lengths, 40 m each. 320 m, 80 m short.
   - **Match distance:** 10 × 2 lengths, 40 m each. 400 m, with 2 more swims and their rest.
3. **Pick one.** The lane draws the route to the finish wall: "Set ends at Start". Swim and Share switch on.
4. **Make it yours.** A hint says to tap Edit or the pool. It shows once.

**Success:** the swimmer can say how far they will swim and where they finish, in under a minute, without help.

## 2. Convert one set (Quick)

1. Tap the **pool** and choose 20 m, 25 m, 50 m, 25 yd or a pool of your own. Tap Done.
2. Tap **Edit**. Enter a set name, swims, distance, unit and rest. Type a number, or pull the lane rope under it. Tap Done.
3. Read the result. It leads with lengths, then the distance in the pool's unit.
4. Pick a strategy, if there is a choice:

| What fits | What the swimmer sees |
| --------- | --------------------- |
| The set fits the pool | "Exact fit", already selected |
| Both strategies give the same answer | "Both strategies agree", already selected |
| The two differ | Both, side by side. Nothing is selected until they tap |
| Match distance cannot fit | A notice says why. Keep swim count is offered and waits for a tap |

5. Turn on **Same wall each swim** if each swim must end where it started.
6. **Swim**, **Share**, or **Add a set** to grow it into a workout.

## 3. Convert a whole workout

1. Tap **Workout** at the top. A set of your own comes along. The sample does not.
2. With no sets yet: **Add a set** or **Try the sample** (five sets).
3. Add sets one by one. Each starts at the wall where the one before ends.
4. The totals stay on screen: planned, actual, difference and finish wall.
5. Choose **Keep swim count** or **Match distance** for the whole workout. Tap a set to change it, or to give it its own strategy.
6. Hold a set to drag it. Delete is inside the set, and offers Undo.
7. **Swim** or **Share**.

**Start again:** "…", New workout. It empties the sets, keeps the pool and offers Undo.

## 4. Swim it (Deck)

1. Tap **Swim**. Deck opens full screen on the first set. This is only a look: nothing is on the Lock Screen, and Close asks nothing.
2. Check it on dry land, then tap **Start workout**. From now on the screen stays on, the place is remembered, and the set shows on the Lock Screen and in the Dynamic Island.
3. Each card shows swims × lengths in large type, the rest, the lane, the end wall, and the sets before and next.
4. Tap **Next set** after each one, in the app or on the Lock Screen. **Previous set** goes back.
5. On the last set tap **Done**. The Summary shows the totals and everything that changed from the plan.
6. Tapped Done too early? **Back to last set**.

**Stopping early:** the X asks "End workout?". Deck keeps the place. Next time it asks "Pick up where you left off?", with Resume or Start over. Both then wait for Start workout.

There are no timers, and no advice on how hard to swim.

## 5. Keep it (Saved)

1. In Convert: "…", **Save plan**. A stamp confirms it once it is really stored.
2. In **Saved**, tap a workout to open Deck. "…" or a long press gives the rest:

| Action | What happens |
| ------ | ------------ |
| Rename, Duplicate | As named |
| Edit a copy | Opens it in Convert. The saved one never changes |
| Copy for another pool | Works from the original sets, not from the converted ones |
| Pin plan | Puts it on the widgets. Only one plan is pinned |
| Share | Makes the picture |
| Delete | Asks first |

Saving is never needed to swim or to share.

## 6. Widgets

1. In Saved: "…", **Pin plan**. If swim counts changed, or another plan is pinned, the app asks first.
2. The first time, three steps show how to add the widget.
3. The widget shows pool, lengths, distance and, where there is room, the finish wall. It never shows the workout's name or the pool's name.
4. A tap on the Home Screen widget opens Deck. A tap on a Lock Screen widget opens the Summary, with Swim.
5. If the plan is gone, Saved opens and says so.

## 7. Share

1. Tap **Share** in Convert, Saved or the Summary. If swim counts changed, the app asks first.
2. The exact picture shows before anything leaves the phone. Long workouts take several pages, split between sets.
3. **Share image** opens the iPhone's share sheet. Notes and pool names are never in the picture. The workout's name and set names are.

## 8. Pace

Enter a distance and a time. The result is the pace per 100 and per length of the pool. The pool here is separate from Convert's. It is an estimate and never changes a plan.

## 9. Settings

- **Units** for new sets and pools.
- **Touch and motion:** haptics, reduced effects.
- **Lock Screen:** show the workout there, hide set names.
- **Hints:** on or off, show again.
- **Load sample workout,** with Undo for your own draft.
- **About:** privacy, Email support (a button, no address shown).
- **Erase all data:** asks first, then the app is as on day one.

## 10. When something goes wrong

| What happens | What the swimmer sees |
| ------------ | --------------------- |
| A number is not valid | The field is marked with one line that says what is allowed. The typed text stays |
| A draft would be replaced | It is replaced, with Undo |
| Saving fails | "Couldn't save. Your changes are still here." and Try again |
| A saved file is damaged | It is kept unchanged. Saved offers Try again and Share file |
| The app closes mid-workout | It opens on the same set. With the Lock Screen turned off, Swim offers to pick up there |
| The Lock Screen is turned off in Settings | Deck works the same without it |

## 11. For everyone

- **VoiceOver:** every control has a name, the lane is described in words, and sets can be moved without dragging.
- **Large text:** panels stack and the buttons scroll with the page.
- **Reduce Motion:** the lane goes straight to its end.
- **Color is never the only sign:** changed numbers also have a box, and walls have names and arrows.

## Where people may still get stuck

Known from the usability review. Both are the owner's decision (`plan.md`, P10-09 and P10-10).

1. **Typing a long workout.** Eight sets take about 50 taps. Pasting the coach's message would remove most of them.
2. **Two modes and a sample at the start.** A simpler first screen might ask for the pool and the set directly.
