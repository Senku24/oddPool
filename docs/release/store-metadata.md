# App Store metadata (P10-03)

**Date:** 2026-12-22. **Status:** the owner has decided the category and keyword rules. Nothing has been entered in App Store Connect.

Facts come from `app.md`. The voice comes from `design/copy/strings.md`. The blocks marked `store` are the exact text to paste. `python3 scripts/check-site.py` counts each one against its limit, so edit the text here and run it again.

## Decisions (owner, 2026-12-22)

| Topic | Decision |
| ----- | -------- |
| Category | Health & Fitness first, Utilities second |
| The word "lap" | Allowed in the hidden keyword field only. Never in the name, subtitle, description, screenshots, app or website |
| More hidden keywords | Wanted, if they are true of the app. See Keywords and Other languages below |
| Contact and publisher | Set in `site/config.py`, for the Support and Privacy pages |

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

Apple's [search page](https://developer.apple.com/app-store/search/) says results use the name, subtitle, keywords and primary category, plus downloads and ratings. It also says to leave out words already in the name, subtitle or category, plurals of words already used, "app", and other apps' names. That page gives the keyword limit as 100 characters and App Store Connect Help gives 100 bytes. The byte limit is the stricter one, so we count bytes.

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

For the primary language, which should be **English (U.K.)**: the app is written in it, and it is the default or an extra language in 172 of the 175 storefronts Apple lists (all but the United States, Canada and Japan). This field also works by itself if no other language is added.

```store keywords max=100 unit=bytes
lap,workout,swimming,pace,calculator,distance,convert,metre,meter,yard,session,hotel,20m,25m,33m,50m
```

**Lap, not laps.** Apple's [search page](https://developer.apple.com/app-store/search/) counts plurals as duplicates ("climbs" and "climb"), so one form is enough and the shorter one saves a byte.

Search volume is **unknown** for every term. No App Store or Google volume data was available, so none is given. "Seen" below means swimmers or swimming sites used the word on pages read on 2026-12-22. It shows that the word is in use, not how often people search for it.

| Term | Why it is in | Seen |
| ---- | ------------ | ---- |
| lap | The common word for what OddPool counts. Many people search for how many of them make a distance | [USMS](https://www.usms.org/fitness-and-training/articles-and-videos/articles/how-many-laps-make-a-mile-in-swimming), [Slowtwitch, 20 m pool thread](https://forum.slowtwitch.com/t/20-meter-pool/334174) |
| workout | What people have in hand when they need this | Slowtwitch, same thread |
| session | The British and Australian word for a workout | [Swim England](https://swimming.org/members/swimming-fitness-training-plan) |
| swimming | A different word from "swim". Apple does not say it matches one to the other | All of the above |
| pace | The Pace tab: pace per 100 m or 100 yd, and the time for one length | Titles of several swim calculators |
| calculator | How someone would describe the tool without knowing its name | Titles of several swim calculators |
| distance | The thing being changed | Titles of several swim calculators |
| convert | People search with the verb. Apple's plural rule does not cover "converter" and "convert" | Swim converter and forum titles |
| metre, meter | Both spellings, because this field also covers places with no field of their own | USMS uses "meter", Swim England "metres" |
| yard | Yards workouts and 25 yd pools | Slowtwitch, USMS |
| hotel | The travelling swimmer in `app.md` §02. The description names hotel pools, so the word is relevant | Slowtwitch: hotel pools in odd lengths |
| 20m, 25m, 33m, 50m | Pool lengths people name, typed without a space. Whether Apple matches "20m" to "20 m" is unknown | Slowtwitch uses "20yd" in this form |

### Left out on purpose

| Term | Why |
| ---- | --- |
| length, set, pool, swim, converter, adapt | Already in the name or subtitle |
| health, fitness, utilities | Already in the category |
| laps, metres, yards, workouts | Plurals count as duplicates |
| counter, tracker, timer, watch | OddPool does not count, track or time a swim. These would mislead |
| coach, training, plan, drill, squad, lesson | OddPool does not coach or supply workouts. "coach" was in the first draft |
| interval, send-off | It uses fixed rest, not send-off times |
| SCY, SCM, LCM, short course, race, time | People use these to convert race times, which OddPool does not do |
| mile, 1km | People do search for these with swimming, but neither can be typed as a unit in the app. Reconsider if the app gains a shortcut |
| gym | Mostly weight training. It would bring the wrong people |
| triathlon | Triathletes swim in odd pools too, but nothing in the app is about triathlon |
| widget, offline, card | True, but nobody was seen using them to look for this |
| app, free | Generic, or a price (Guideline 2.3.7) |
| Other apps' names, swimming bodies, brands | Guideline 2.3.7 and Apple's search page |

## Other languages: more hidden keywords

Each App Store language has its own 100-byte field. Apple's [localization page](https://developer.apple.com/help/app-store-connect/manage-app-information/localize-app-information) says people can search with localized keywords "in all countries or regions where the App Store supports" that language. Storefronts below are from [App Store localizations](https://developer.apple.com/help/app-store-connect/reference/app-information/app-store-localizations/), read 2026-12-22.

| Storefront | Default | Also supported |
| ---------- | ------- | -------------- |
| United States | English (U.S.) | Spanish (Mexico), Arabic, Chinese (Simplified and Traditional), French, Korean, Portuguese (Brazil), Russian, Vietnamese |
| United Kingdom, Ireland | English (U.K.) | none |
| Australia, New Zealand | English (Australia) | English (U.K.) |
| Canada | English (Canada) | French (Canada) |
| Mexico and 15 other Latin American storefronts | Spanish (Mexico) | English (U.K.) |
| Germany, France, Italy, Netherlands, Sweden | Own language | English (U.K.) |

**Recommended for launch:** English (U.K.) as the primary language, plus the three English fields below. They need no translation, and the U.S. and Canada have no other English field. Add Spanish only after a native check.

Apple does not say whether one search can combine words from two languages' fields. So each field stands by itself, with the strongest words repeated.

### English (U.S.): United States

```store keywords-en-us max=100 unit=bytes
lap,workout,swimming,pace,calculator,distance,convert,meter,yard,practice,hotel,20yd,25yd,25m,50m
```

"meter" only, and yards pools: 25 yd is a preset, and swimmers in the Slowtwitch thread mention 20 yd pools. "practice" is a word American swim teams use for a session. That is my judgement, not from a source above.

### English (Australia): Australia and New Zealand

```store keywords-en-au max=100 unit=bytes
lap,session,workout,swimming,swimmer,pace,distance,calculator,conversion,metre,hotel,20m,25m,33m,50m
```

English (U.K.) is supported there too, so this field drops "meter", "yard" and "convert" and adds "swimmer" and "conversion".

### English (Canada): Canada

```store keywords-en-ca max=100 unit=bytes
lap,workout,swimming,pace,calculator,distance,convert,metre,meter,yard,25yd,hotel,20m,25m,33m,50m
```

Neither English (U.K.) nor English (U.S.) is listed for Canada, so it needs its own field. Both spellings, and both units.

### Spanish (Mexico): Mexico, Latin America and the United States

**Needs a native check before use.** Written without one.

```store keywords-es-mx max=100 unit=bytes
natación,nadar,alberca,piscina,vuelta,largo,metro,yarda,ritmo,distancia,calculadora,rutina,serie
```

In order: swimming, to swim, pool (Mexico), pool (elsewhere), lap, length, metre, yard, pace, distance, calculator, routine, set. "rutina" replaces "entrenamiento", which also means training. "ó" counts as two bytes. Ask the checker whether people type "natacion" without the accent, and which word they use for a length.

### Rules and risks

- **What must be entered.** A new language copies the name, subtitle and screenshots from the primary language, but not the description or keywords. For the English ones, paste the same description. Change "metres" to "meters" for the U.S. if you like.
- **Metadata in a language the app does not have.** Apple's page says store languages are separate from the languages in the app, and I found no Apple rule that forbids this. There is still a risk. OddPool is in English only, and Guideline 2.3 asks for metadata that reflects the app. A Spanish page for an English app can disappoint people and may draw a question from App Review. If you use Spanish, translate the whole description and say near the top that the app is in English. The safest choice is to wait until the app itself is in Spanish.
- **English variants have no such risk**, because the app is in English.
- **Do not put English words in the Spanish field** to get more space in the U.S. Guideline 2.3.7 forbids packing metadata, and Apple may change keywords or reject the app.
- **Never copy any of this to the website.** See `seo-aeo.md`.

## Description

Apple shows only the first sentence or two before "more", so the problem comes first.

```store description max=4000 unit=characters
Your workout says 8 × 50 m. Your pool is 20 m, so every 50 ends in the middle. OddPool turns the workout into whole lengths of the pool you have, and tells you which wall you finish at.

YOU CHOOSE WHAT TO KEEP
• Keep your 8 sets: 8 × 50 m becomes 8 × 40 m, which is 320 m.
• Keep your 400 m: 8 × 50 m becomes 10 × 40 m, with 2 more sets.

NOTHING CHANGES WITHOUT TELLING YOU
OddPool shows every change to the number of sets, the distance and the rest, and marks any total that moves by more than 10%.

FOR ANY POOL
• Hotel, gym or club: 20 m, 25 m, 50 m and 25 yd are ready to tap.
• Type any other length from 5 m to 100 m.
• 33 m, 33.3 m and 33⅓ m are treated as three different pools, because they are.
• Turn on Always finish where I start, and you never end up across the pool.

FOR A WHOLE WORKOUT
• Add up to 50 sets, such as 8 × 50 m with 15 s rest.
• See the total, the difference from the plan and the wall you end at.
• Save workouts and copy them for another pool.
• Tap Start workout to see one set at a time in large type, in the app, on your Lock Screen and in the Dynamic Island.
• Share the workout as a picture. Nobody else needs the app.

ON YOUR HOME SCREEN AND LOCK SCREEN
Pin a workout to see its pool, total lengths and distance in a widget.

PACE
Enter a distance and a time to see your pace per 100 m or 100 yd, and the time for one length of your pool.

PRIVATE AND OFFLINE
No account, ads, subscriptions or tracking. OddPool works offline, and your workouts stay on your iPhone. You can erase everything in Settings.

OddPool converts distances. It does not coach, and it does not claim that a converted set trains you in the same way. It uses fixed rest between sets, not send-off times.
```

### Check before you submit

Apple rejects metadata that describes something the app does not do (Guideline 2.3). Widgets, Pace and Settings are part of this build, so their lines are now in the description. Before submitting:

- **Widgets still need a check on a real iPhone**, on the Home Screen and the Lock Screen (`plan.md` P7-06). If they fail and are held back, remove "ON YOUR HOME SCREEN AND LOCK SCREEN" and screenshot 5.
- Check Pace and Erase all data in the build you upload. If either is held back, remove its line, and "pace" from every keyword field.

## Category

Approved by the owner on 2026-12-22.

- **Primary: Health & Fitness.** Apple's [category page](https://developer.apple.com/app-store/categories/) lists workout tracking there, and it is where someone with a swim workout is likely to look. Keep medical wording out of everything.
- **Secondary: Utilities.** The same page lists unit conversion tools there.
- Sports also fits by definition ("recreational sporting activities"), but its examples are teams, scores and news.

## Screenshot captions

From `app.md` §09 (number 2 reworded by ADR 0009) and laid out in `design/store/`. The images must come from the real app.

| # | Caption | Characters | Screen | Ready |
| - | ------- | ---------: | ------ | ----- |
| 1 | Your pool is 20 m. Now what? | 28 | Quick, 8 × 50 m in a 20 m pool | To retake |
| 2 | Keep your sets or your distance | 31 | Both choices, one picked | To retake |
| 3 | Know which wall you finish at | 29 | Workout list with its finish walls | To retake |
| 4 | Read it from the deck | 21 | A started workout | To retake |
| 5 | Your plan on your Home Screen | 29 | Small widget | After the widget check on a real iPhone |

Apple sets no limit for text inside a screenshot. The first one to three show in search results, so 1 to 3 carry the message.

**Sizes:** the `design/store` frames are 1320 × 2868 px, which Apple accepts for the large Dynamic Island iPhone. Apple's page also asks for at least one screenshot for the **medium** Dynamic Island iPhone (1206 × 2622 or 1179 × 2556 px). Both sizes are made, in `screenshots/`.

## Review notes

For App Review only. Nobody else sees them. The other answers for App Store Connect are in `app-store-connect.md`.

```store review-notes max=4000 unit=bytes
OddPool changes a swim workout so that every set ends at a wall of the pool you have. No sign-in, account or purchase is needed. The app works offline and asks for no permissions.

A QUICK LOOK (about one minute)
1. Open the app. Four short steps explain it. Go through them or tap "Skip".
2. Tap the card "Your sets". Enter 8 sets of 50 m with 15 s rest, then tap "Done".
3. Tap the card "Your pool" and choose 20 m, then "Done". The picture shows that 50 m stops mid-pool.
4. Under "What do you want to keep?", tap "Keep 400 m". You now swim 10 x 40 m, and the picture shows where you finish.
5. Tap "Save". The plan is now in the Saved tab.

A WHOLE WORKOUT
6. In the Convert tab, tap "Workout", then "Add workouts" to add another set, for example 4 x 100 m. Tap "Start workout" to see one set at a time in large type, then "Next set" to move on.

WIDGETS
7. In the Saved tab, tap "..." on a plan, then "Pin plan". If a message lists changed sets, tap "Pin plan" again. On the Home Screen, touch and hold, tap Edit, then Add Widget, and choose OddPool. The widget shows the pinned plan. There are Lock Screen widgets too.

LIVE ACTIVITY
8. After "Start workout" in step 6, the current set also shows on the Lock Screen and in the Dynamic Island. It has one button, "Next set". It is updated on the iPhone only, without push notifications, and ends when the workout ends. It can be turned off in Settings.

GOOD TO KNOW
- OddPool converts distances. It does not coach, give health advice, or claim that a converted workout trains you in the same way.
- It does not use HealthKit, location, motion, the camera or the network. The links to the privacy policy and support page open in the browser.
- "Erase all data" is in Settings, the gear at the top right.
```

## Still open

1. **Name check.** Nobody has checked that "OddPool" is free on the App Store. That search would have sent the project name to an outside service. App Store Connect confirms it when you create the app record.
2. **Spanish.** Launch with it, or wait? See Rules and risks. I would wait.
