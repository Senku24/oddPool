# App Store metadata (P10-03)

**Date:** 2026-12-22. **Status:** draft for the owner. Nothing has been entered in App Store Connect.

Facts come from `app.md`. The voice comes from `design/copy/strings.md`. The blocks marked `store` are the exact text to paste. `python3 scripts/check-site.py` counts each one against its limit, so edit the text here and run it again.

## Limits

Read on Apple's pages on 2026-12-22. Check them again at the start of Phase 10.

| Field | Limit | Apple page |
| ----- | ----- | ---------- |
| Name | 2 to 30 characters | [App information](https://developer.apple.com/help/app-store-connect/reference/app-information/app-information/) |
| Subtitle | 30 characters | [App information](https://developer.apple.com/help/app-store-connect/reference/app-information/app-information/) |
| Promotional text | 170 characters. Does not affect search | [Platform version information](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information/), [Product page](https://developer.apple.com/app-store/product-page/) |
| Keywords | 100 bytes, each keyword longer than two characters | [Platform version information](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information/) |
| Description | 4,000 characters, plain text | [Platform version information](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information/) |
| Screenshots | 1 to 10 for each device size | [Screenshot specifications](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications/) |

Apple's [search page](https://developer.apple.com/app-store/search/) says results use the name, subtitle, keywords and primary category, plus downloads and ratings. It also says to leave out words already in the name, subtitle or category, plurals of words already used, "app", and other apps' names.

## Name

```store name max=30 unit=characters
OddPool: Swim Converter
```

## Subtitle

```store subtitle max=30 unit=characters
Adapt sets to any pool length
```

Both are fixed by `app.md` §09. **Suggestion for the owner, not a change:** "Swim sets for any pool length" (29 characters) says "swim sets", which is closer to how swimmers talk. The downside is that it repeats "Swim" from the name, so it adds no new search word. I would keep the current subtitle.

## Promotional text

```store promotional-text max=170 unit=characters
The plan says 50 m and your pool is 20 m. OddPool turns each set into whole lengths of your pool and shows which wall you finish at. Free, and it works offline.
```

## Keywords

```store keywords max=100 unit=bytes
workout,swimming,swimmer,distance,metre,meter,yard,calculator,convert,20m,25m,33m,50m,coach,hotel
```

## Description

Apple shows only the first sentence or two before "more", so the problem comes first.

```store description max=4000 unit=characters
Your workout says 8 × 50 m. Your pool is 20 m, so every 50 ends in the middle. OddPool turns the workout into whole lengths of the pool you have, and tells you which wall you finish at.

TWO WAYS TO CHANGE A SET
• Keep reps holds the number of reps. 8 × 50 m becomes 8 × 40 m, which is 320 m.
• Match distance changes the reps to stay near the total. 8 × 50 m becomes 10 × 40 m, which is 400 m.
You choose, set by set.

NOTHING CHANGES WITHOUT TELLING YOU
OddPool shows every change to your reps, distance and rest. If a set moves by more than 10%, it asks you to look again.

FOR ANY POOL
• 20 m, 25 m, 50 m and 25 yd are ready to tap.
• Type any other length from 5 m to 100 m.
• 33 m, 33.3 m and 33⅓ m are treated as three different pools, because they are.
• Turn on Return after each rep to finish every rep where you started.

FOR A WHOLE WORKOUT
• Add up to 50 sets with reps, distance and rest.
• See the total, the difference from the plan and the wall you end at.
• Save workouts and copy them for another pool.
• Read one set at a time in large type before you swim.
• Share the workout as a picture. Nobody else needs the app.

PRIVATE AND OFFLINE
No account, ads, subscriptions or tracking. OddPool works offline, and your workouts stay on your iPhone.

OddPool converts distances. It does not coach, and it does not claim that a converted set trains you in the same way. It uses fixed rest between reps, not send-off times.
```

### Lines to add only if they are in the build you submit

Apple rejects metadata that describes something the app does not do (Guideline 2.3). On 2026-12-22 the widgets were still being built, and Pace and Settings were placeholders. Add each line after its own check on a device.

```store description-widgets max=300 unit=characters
ON YOUR HOME SCREEN AND LOCK SCREEN
Pin a workout to see its pool, total lengths and distance in a widget.
```

```store description-pace max=300 unit=characters
PACE
Enter a distance and a time to see your pace per 100 m or 100 yd, and the time for one length of your pool.
```

## Category

- **Primary: Health & Fitness.** Apple's [category page](https://developer.apple.com/app-store/categories/) lists workout tracking there, and it is where someone with a swim workout is likely to look. Keep medical wording out of everything.
- **Secondary: Utilities.** The same page lists unit conversion tools there.
- Sports also fits by definition ("recreational sporting activities"), but its examples are teams, scores and news.

## Screenshot captions

Fixed by `app.md` §09 and laid out in `design/store/`. The images must come from the real app.

| # | Caption | Characters | Screen | Ready |
| - | ------- | ---------: | ------ | ----- |
| 1 | Your pool is 20 m. Now what? | 28 | Convert, 8 × 50 m in a 20 m pool | Yes |
| 2 | Keep reps or match distance | 27 | Both strategy panels | Yes |
| 3 | Know which wall you finish at | 29 | Lane result with the finish wall | Yes |
| 4 | Read it from the deck | 21 | Deck | Yes |
| 5 | Your plan on your Home Screen | 29 | Small widget | Only once the widgets ship |

Apple sets no limit for text inside a screenshot. The first one to three show in search results, so 1 to 3 carry the message.

**Sizes:** the `design/store` frames are 1320 × 2868 px, which Apple accepts for the large Dynamic Island iPhone. Apple's page now also asks for at least one screenshot for the **medium** Dynamic Island iPhone (1206 × 2622 or 1179 × 2556 px). `Apple_Guidelines.md` §3 lists only the large size.

## Keyword table

Search volume is **unknown** for every term. No App Store or Google volume data was available for this work, so none is given.

| Term | Where it is used | Why |
| ---- | ---------------- | --- |
| swim, converter | Name | What the app is |
| adapt, sets, pool, length | Subtitle | The task, in swimmers' words |
| workout | Keywords, description, website | What people have in hand when they need this |
| swimming, swimmer | Keywords | Different words from "swim", which Apple may not match |
| distance, calculator, convert | Keywords | How someone would describe the tool if they do not know the app |
| metre, meter, yard | Keywords | Both spellings of metre, because the App Store is worldwide |
| 20m, 25m, 33m, 50m | Keywords, website titles | The pool sizes people name. Typed without a space, as people type them |
| coach | Keywords | Coaches who share one card with a group (`app.md` §02) |
| hotel | Keywords, 1 km guide | The travelling swimmer (`app.md` §02) |

### Left out on purpose

| Term | Why |
| ---- | --- |
| lap, laps | Banned by `agents.md` §3 and `app.md` §05. See the question below |
| pace | The Pace tab was still a placeholder. Reconsider when it ships |
| widget | Not in the app yet, and few people search for it with swimming |
| training, plan, drills | OddPool does not coach or supply workouts, so these would bring the wrong people |
| app, free | Apple says to leave out generic terms |
| Other apps' names | Guideline 2.3.7 |

## Questions for the owner

1. **The word "lap" in the hidden keyword field.** On 2026-12-22, three pages found for generic length-count searches (how many for 1,500 m or a mile) used it in the title. That suggests some swimmers search with it, though how many is unknown. The keyword field is never shown to users, but `app.md` bans the word because it is ambiguous. I left it out. Should the ban cover the keyword field too?
2. **Name check.** Nobody has checked that "OddPool" is free on the App Store. That search would have sent the project name to an outside service. App Store Connect confirms it when you create the app record.
