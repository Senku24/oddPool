# The user flow

**Date:** 2026-12-23. **Status:** describes the app as built, after P10-13 (ADR 0009).

How a swimmer moves through OddPool, from the first launch to the pool and back. `design.md` §8 has the rules for each screen. `docs/release/swimmer-test.md` checks the first part with real swimmers.

## The idea in one line

"My workout was written for another pool. What do I swim here, and at which wall do I finish?"

**Words:** One line of a workout is a **set**. In Quick, 8 × 50 m is 8 **sets**. One wall to wall crossing is a **length**.

## The map

```mermaid
flowchart TD
  Launch([Open the app]) --> Walk[Walkthrough<br>first time only, 4 steps]
  Walk --> Quick[Convert: Quick<br>your sets, your pool, what to keep]
  Launch --> Quick
  Quick <-- swipe or tap --> Workout[Convert: Workout<br>up to 50 sets]
  Quick -- Add sets --> Workout
  Quick -- Start workout --> Deck[One set at a time]
  Workout -- Start workout --> Deck
  Quick -- Save --> Saved[Saved]
  Workout -- Save --> Saved
  Quick -- Share --> Sheet[[iPhone share sheet]]
  Workout -- Share --> Sheet
  Saved -- tap a workout --> Deck
  Saved --> Pin[Pin to widgets] --> Widget[[Home and Lock Screen widgets]]
  Widget --> Deck
  Deck <--> Live[[Lock Screen and Dynamic Island]]
  Deck -- Finish workout --> Summary[Summary]
  Summary -- Share --> Sheet
```

Three tabs: **Convert**, **Saved**, **Pace**. On Convert, Share is at the top left and Settings at the top right.

## 1. The first minute

1. **Walkthrough.** Four steps with a picture each: enter your sets, pick your pool, choose what to keep, start your workout. Next, Back, Skip, or swipe. It shows once. Settings, How OddPool works, shows it again.
2. **Your sets.** The first screen starts empty: "What does your plan say?" Tap the card, enter 8 sets of 50 m and the rest between them, tap Done.
3. **Your pool.** Tap the card and choose 20 m, 25 m, 50 m, 25 yd or a pool of your own. The lane shows if the distance stops mid-pool.
4. **What do you want to keep?** Tap a card:
   - **Keep 8 sets:** 8 × 40 m, 2 lengths each. 80 m less.
   - **Keep 400 m:** 10 × 40 m, 2 lengths each. 2 more sets and 30 s more rest.
5. The lane draws the way to the finish wall, and **Start workout** turns green.

**Success:** the swimmer can say how far they will swim and where they finish, in under a minute, without help.

## 2. Quick: one line of a plan

Every card is a button and gives a light tap.

| What fits | What the swimmer sees |
| --------- | --------------------- |
| The distance fits the pool | One card, "Fits your pool", already selected |
| Both ways give the same answer | One card, already selected |
| The two differ | Two cards side by side. Nothing is selected until they tap |
| The distance cannot be kept | One card, "The only fit", and one line that says why. It waits for a tap |

- **Always finish where I start** uses only even numbers of lengths.
- The bottom bar is always there: **Add sets** (**Add workouts** in Workout) and **Save** on the left, **Start workout** on the right.

## 3. Workout: several sets

1. Tap **Add sets** in Quick, tap **Workout**, or swipe sideways. What was entered in Quick comes along.
2. An empty workout says "No workouts yet". Tap **Add workouts** and enter the plan one set at a time. Each starts at the wall where the one before ends.
3. The totals stay on top: planned, you swim, difference, finish.
4. Choose what to keep for the whole workout, "Keep sets" or "Keep distance". Tap a set to change it, or to choose differently for that set only.
5. Hold a set to drag it. Delete is inside the set, and offers Undo.

**Clear all sets** is at the end of the list. It keeps the pool and offers Undo.

## 4. Swim it

1. Tap **Start workout**. Set 1 opens full screen. From now on the screen stays on, the place is remembered, and the set shows on the Lock Screen and in the Dynamic Island.
2. Each set shows its figure in large type, the lengths, the rest, the total, the wall to finish at, and what comes before and next. A changed set says what it was: "Was 8 × 50 m".
3. Tap **Next set** after each one, in the app or on the Lock Screen. **Previous set** goes back.
4. On the last set tap **Finish workout**. The Summary shows the totals and what changed from the plan. On a later day than the first finished workout, iOS may then ask for a rating, once per version.
5. Finished too early? **Back to last set**.

**Stopping early:** the X asks "End workout?". OddPool keeps the place. Next time it asks "Pick up where you left off?", with Resume or Start over.

There are no timers, and no advice on how hard to swim.

## 5. Keep it (Saved)

1. Tap **Save**. A stamp confirms it once it is really stored, and the button then says Saved and opens the list.
2. In **Saved**, tap a workout to look at it, then Start workout. The pinned one has its own Start workout button. "…" or a long press gives the rest:

| Action | What happens |
| ------ | ------------ |
| Rename, Duplicate | As named |
| Edit a copy | Opens it in Convert. The saved one never changes |
| Copy for another pool | Works from the original sets, not from the converted ones |
| Pin plan | Puts it on the widgets. Only one plan is pinned |
| Share | Opens the iPhone's share sheet with the picture |
| Delete | Asks first |

Saving is never needed to start or to share.

## 6. Widgets

1. In Saved: "…", **Pin plan**. If the number of sets changed, or another plan is pinned, the app asks first.
2. The first time, three steps show how to add the widget.
3. The widget shows pool, lengths, distance and, where there is room, the finish wall. It never shows the workout's name or the pool's name.
4. A tap on the Home Screen widget opens the workout, ready to start. A tap on a Lock Screen widget opens the Summary, with Start workout.
5. If the plan is gone, Saved opens and says so.

## 7. Share

Tap **Share** in Convert, Saved or the Summary. The iPhone's share sheet opens at once with the picture. The picture itself says what changed from the plan. Long workouts take several pages. Pool names are never in it. The workout's name and the names of its sets are.

## 8. Pace

Enter a distance and a time. The result is the pace per 100 and per length of the pool. The pool here is separate from Convert's. It is an estimate and never changes a plan.

## 9. Settings

- **Default units** for new sets and pools.
- **Touch and motion:** haptics, reduced effects.
- **Lock Screen:** show the workout there, hide names.
- **About:** How OddPool works, Privacy, Email support (a button, no address shown).
- **Erase all data:** asks first, then the app is as on day one.

## 10. When something goes wrong

| What happens | What the swimmer sees |
| ------------ | --------------------- |
| A number is not valid | The field is marked with one line that says what to enter. The typed text stays |
| What was entered would be replaced | It is replaced, with Undo |
| Saving fails | "Couldn't save. Your changes are still here." and Try again |
| A saved file is damaged | It is kept unchanged. Saved offers Try again and Share file |
| The app closes mid-workout | It opens on the same set, or offers to pick up there |
| The Lock Screen is turned off in Settings | The workout works the same without it |

## 11. For everyone

- **VoiceOver:** every control has a name, the lane is described in words, and sets can be moved without dragging.
- **Large text:** cards stack and the buttons scroll with the page.
- **Reduce Motion:** the lane goes straight to its end, and screens change without sliding.
- **Color is never the only sign:** changed numbers also have a box, and walls have names and arrows.

## Where people may still get stuck

**Typing a long workout.** Eight sets take about 50 taps. Pasting the coach's message would remove most of them. This is the owner's decision (`plan.md`, P10-09).
