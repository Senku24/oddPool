# OddPool copy deck (P1-10)

Every user-facing string, VoiceOver label and error. Keys become `Localizable.xcstrings` keys in Phase 2. English (UK spelling: metres) only at launch; numbers and decimals follow the device locale.

## 1 / Voice

- Brief and friendly. Say the outcome first: "Two lengths each." "You'll finish across the pool." "That adds 30 seconds of rest."
- Sentence case. No exclamation marks, no em dashes, no jokes in errors or workout instructions.
- **Set** is one line of the workout (8 × 50 m). **Swim** is one of the 8 inside it. Never "rep" (ADR 0008).
- **Length** is one wall-to-wall crossing. Never "lap". Walls are **Start** and **Far**.
- Numbers are digits with the unit: "40 m", "15 s", "2:00 per 100 m". A number and its unit never split across lines.
- Changes are always said out loud: swim count, distance per swim and rest. Never imply coaching or equal training effect.
- Errors say what is wrong and the allowed range, in one line. No blame ("invalid", "wrong").

## 2 / Units and plurals

| Key | One | Other | Notes |
| --- | --- | ----- | ----- |
| unit.length | 1 length | %d lengths | Accessibility: same |
| unit.extraRep | 1 more swim | %d more swims | Badge |
| unit.extraBreak | 1 extra rest break | %d more rest breaks | Badge |
| unit.fewerRep | 1 fewer swim | %d fewer swims | Badge |
| unit.set | 1 set | %d sets | |
| unit.metre.short / long | m | metres | VoiceOver uses long forms |
| unit.yard.short / long | yd | yards | |
| unit.second.short / long | s | seconds | |
| pool.chip | %@ pool | | "20 m pool", "33⅓ m pool" |
| wall.start / wall.far | Start | Far | Always with an arrow, never colour alone |
| wall.endsAt | Ends at %@ | | "Ends at Start" |

## 3 / Convert, Quick

| Key | String |
| --- | ------ |
| tab.convert / tab.saved / tab.pace | Convert / Saved / Pace |
| action.done | Done |
| placeholder.body | This screen is built in a later phase. (Phase 2 shell only; removed before release) |
| convert.mode.quick / workout | Quick / Workout |
| convert.sample.sticker | SAMPLE |
| convert.set.edit | Edit |
| convert.sample.subtitle | Freestyle · 15 s rest |
| convert.lane.midPool | %@ ends mid-pool |
| convert.lane.backAtStart | Back at start |
| convert.lane.acrossPool | One swim ends at Far |
| convert.lane.oneSwim | One continuous swim |
| convert.lane.showingRep | First of %d swims |
| convert.lane.setEnds | Set ends at %@ (one swim: "Ends at %@") |
| convert.line.everyRep | Each swim ends at %@ |
| convert.line.alternate | Swims alternate walls |
| convert.pick.hint | Pick one to see where you finish. |
| strategy.keep.title | Keep swim count |
| strategy.match.title | Match distance |
| strategy.lengths.one / other | length / lengths (after the big number: "8 × 2 lengths") |
| strategy.lengthsEach | %@ each · e.g. "40 m each" |
| strategy.eachEquivalent | %1$@ each (%2$@) · e.g. "100 yd each (91.44 m)", when the plan is in the other unit |
| strategy.total | %@ total |
| strategy.short | %@ short of the planned distance |
| strategy.over | %@ over |
| strategy.matches | Total matches plan |
| strategy.exact | Exactly the plan |
| strategy.repShorter | %@ shorter per swim |
| strategy.repLonger | %@ longer per swim |
| strategy.agree | Same result either way |
| strategy.exactFit | Exact fit |
| strategy.override | Your choice here applies only to this set. |
| return.title | Same wall each swim |
| return.on | Each swim ends at the wall where it began. |
| return.why | Useful when your kit is at one end. |
| return.even / odd | Even number of lengths / Odd number of lengths |
| action.addSet | Add a set |
| action.swim | Swim (opens Deck; also in Saved and on the summary) |
| share.title | Share |
| convert.menu | More actions (VoiceOver, the … button) |
| action.savePlan | Save plan |
| action.saved | Saved (in place of Save plan, once saved) |
| action.newWorkout | New workout |
| action.pinPlan | Pin plan (in Saved) |

## 4 / Convert, Workout

| Key | String |
| --- | ------ |
| workout.empty.title | No sets yet |
| workout.empty.body | Add a set or try the sample workout with five sets. |
| workout.empty.action | Try the sample |
| workout.row.unchanged | Unchanged · %@ |
| workout.row.was | Was %@ · %@ |
| workout.row.noRest | no rest |
| workout.row.rest | %@ rest |
| workout.row.pickOne | pick one |
| workout.reorder.hint | Touch and hold a set, then drag it. |
| workout.reorder.moving | Moving %@ |
| workout.summary.planned / actual / difference / finish | Planned / Actual / Difference / Finish |
| workout.summary.fixToSee | Fix %d set to see totals. (plural: sets) |
| workout.deleted | %@ deleted. %@ now ends at %@. |
| workout.deleted.noWallChange | %@ deleted. |
| workout.undo | Undo |
| workout.confirm.title | Swim counts changed |
| workout.confirm.row | %@ · Swims %d → %d |
| workout.confirm.rest | Total rest increases by %@. |
| workout.confirm.review / pin | Review / Pin plan |
| workout.row.delta | %@ (signed, e.g. "−80 m") |
| workout.row.restDelta | %@ rest (signed seconds, e.g. "+30 s rest") |
| workout.row.review | Change over 10% |
| workout.row.matchCantFit | Can’t match: swim count kept |
| workout.row.strategy | Strategy for this set |
| workout.row.strategy.default | (workout setting) |
| draft.replaced | %@ Your earlier draft was replaced. |
| draft.loaded.new | New workout ready. |
| draft.undo | Undo |
| draft.restored | Your earlier draft is back. |
| workout.oneRow.hint | Add more sets to build a workout. |
| workout.override.badge | This set: %@ |
| workout.override.reset | Use workout setting |

## 5 / Pools

| Key | String |
| --- | ------ |
| pools.title | Pool |
| pools.common | Common |
| pools.yours | Your pools |
| pools.addCustom | Add a custom pool |
| pools.custom.title | Custom pool |
| pools.length | Pool length |
| pools.thirdShortcut | 33⅓ m |
| pools.third.note | Exactly a third of 100 m |
| pools.close.note | Similar pool lengths |
| pools.name | Name (optional) |
| pools.name.private | Names stay on this phone. |
| pools.delete | Delete |
| pools.delete.title | Delete “%@”? |
| pools.delete.body | Saved workouts keep their own copy of this pool. |
| pools.deleted.footer | Deleting a pool won’t change saved workouts. |
| pools.recompute | When you change pools, OddPool converts the original sets again. |

## 6 / Saved

| Key | String |
| --- | ------ |
| saved.title | Saved |
| saved.recent | Recent |
| saved.actual | Swim %@ (above card.planned, when the two differ) |
| saved.menu.more | More actions for %@ (VoiceOver, the … button) |
| saved.pinned.note | Your widgets show this plan. |
| saved.empty.title | Nothing saved yet |
| saved.empty.body | In Convert, tap … then Save plan. Saved workouts stay on this phone. |
| saved.empty.action | Try a 20 m pool |
| saved.menu.rename / duplicate / copy / pin / share / delete | Rename / Duplicate / Copy for another pool / Pin to widgets / Share / Delete |
| saved.rename.title | Rename workout |
| saved.delete.title | Delete “%@”? |
| saved.delete.body | This permanently deletes the workout from this phone. Other workouts won’t change. |
| saved.copy.title | Copy for another pool |
| saved.copy.original / newPool | Original / New pool |
| saved.copy.inPool | In a %@ |
| saved.copy.note | The original stays as it is. The copy is saved as “%@ (%@)”. |
| saved.copy.action | Save copy |
| saved.duplicate.name | %@ 2 |
| saved.duplicated | Duplicated as “%@”. |
| saved.recovery.title | Saved workouts couldn't be opened |
| saved.recovery.body | The original file stays on this phone unchanged. For now, new workouts go into a separate list. |
| saved.recovery.retry / share | Try again / Share file |
| saved.recovery.empty | Nothing else to show yet · Your draft on Convert is safe. |
| saved.write.failed | Couldn't save. Your changes are still here. |
| saved.write.retry | Try again |
| link.missing.title | That plan isn't here anymore |
| link.missing.body | The plan may have been deleted or replaced. Pick another below. |

## 7 / Pin flow

| Key | String |
| --- | ------ |
| pin.replace.title | Replace your pinned plan? |
| pin.replace.body | Your widgets show “%@” now. It stays in Saved either way. |
| pin.replace.action | Replace |
| pin.stamp | PINNED |
| pin.done.title | Pinned to widgets |
| pin.done.step1 / 2 / 3 | Touch and hold the Home Screen. / Tap Edit, then Add Widget. / Choose OddPool. |
| pin.done.replaced | “%@” is no longer pinned. It stays in Saved. |
| saved.stamp | SAVED |

## 8 / Deck and Summary

| Key | String |
| --- | ------ |
| deck.count | Set %d of %d |
| deck.asPlanned | As planned |
| deck.changedFrom | Changed from %@ |
| deck.changed.badge | Changed |
| deck.hero.lengthsOneSwim | lengths, one swim |
| deck.hero.eachRep | length per swim (plural: lengths) |
| deck.fact.total / eachRep / rest / endsAt | Total / Each swim / Rest / Ends at |
| deck.rest.none | None |
| deck.lane.alternate | Swims alternate walls |
| deck.lane.everyRep | Each swim ends at %@ |
| deck.lane.startsAt | Starts at %@ |
| deck.lane.showingRep | First of %d swims |
| deck.lane.setEnds | Set ends at %@ (one swim: "Ends at %@") |
| deck.before / next | Before / Next |
| deck.next.summary | Summary of the whole workout |
| deck.firstNote | Check the workout before you start. |
| deck.back / next / done | Previous set / Next set / Done |
| deck.back.short | Previous (accessibility text sizes) |
| deck.done.undo | Back to last set |
| deck.done.stamp | DONE |
| deck.done.pool | %d lengths · %d sets · %@ pool |
| deck.resume.title | Pick up where you left off? |
| deck.resume.body | You stopped at set %d of %d, %@. |
| deck.resume.over / resume | Start over / Resume |
| summary.title | Summary |
| summary.done | All %d sets done |
| summary.changed | What changed |
| summary.rest | Total rest increases by %@. |
| summary.restLess | Total rest decreases by %@. |
| summary.unchanged | %@ are as planned. |

## 9 / Pace

| Key | String |
| --- | ------ |
| pace.title | Pace |
| pace.distance / time | Distance / Time |
| pace.minutes / seconds | Minutes / Seconds (VoiceOver names of the two time fields) |
| pace.placeholder | e.g. 400 |
| pace.empty.title | Enter a distance and a time |
| pace.empty.body | See your estimated time per 100 m and per pool length. (yards: per 100 yd) |
| pace.result.title | Your pace |
| pace.per100 | per 100 m (or per 100 yd) |
| pace.perLength | per length in a (then the pool chip) |
| pace.pool.hint | Changes the pool for this pace only |
| pools.paceOnly | This pool is for Pace only. The pool in Convert stays the same. |
| pace.steady | Assumes a steady pace. |
| pace.note | This estimate doesn’t change your plan. |

## 10 / Share

| Key | String |
| --- | ------ |
| share.title | Share |
| share.confirm.title | Share with changed swim counts? |
| share.confirm.body | %@ · … Rest per break stays as written. (rows as workout.confirm.row, with "(+30 s rest)") |
| share.pages | %d page · PNG image (plural: pages) |
| share.split | split between sets |
| share.notes.title | Include notes |
| share.notes.body | Notes and pool names stay off the image unless you turn this on. |
| share.action | Share image |
| card.columns | Set / Swims × lengths / Distance / Rest |
| card.total | Total |
| card.endsAt | Ends at %@ |
| card.planned | Planned %@ · %d sets changed (plural; "no sets changed") |
| card.page | Page %d of %d |
| card.continues | Continues on page %d |
| card.was | was %@ |
| card.signature | OddPool |

## 11 / Settings

| Key | String |
| --- | ------ |
| settings.title | Settings |
| settings.units / units.footer | Default units / New pools and workouts start in metres. (yards) |
| settings.feel / live.header / about | Feel / Lock Screen / About (section titles) |
| settings.haptics | Haptics |
| settings.reduced / reduced.footer | Reduced effects / Calmer lane and stamp animations. OddPool also follows Reduce Motion in iOS. |
| settings.resetSample / footer | Load sample workout / Replaces your draft with the 8 × 50 m sample. You can undo it right after. Saved workouts won’t change. |
| settings.hints / footer | Show hints / Short hints appear once, beside what they explain. |
| settings.hints.replay / replayed | Show hints again / Hints will show again. |
| settings.privacy | Privacy |
| privacy.* | The policy in six short parts; must match site/pages/privacy.html |
| settings.support / hint | Email support / Opens a new email |
| settings.support.noMail / body / page | No mail app is set up / Our contact details are on the support page. / Open support page |
| privacy.full / hint | Read the full policy / Opens the website |
| settings.erase | Erase all data |
| settings.erase.title | Erase all data? |
| settings.erase.body | Deletes saved workouts, pools and the pinned plan, and resets settings and hints. Widgets go blank. This can't be undone. |
| settings.erase.failed.title / body | Some data is still here / OddPool couldn't erase everything. Try again. |
| settings.erase.action | Erase |
| settings.footer | OddPool %@. No accounts, no tracking, no ads. |

## 12 / Widgets

| Key | String |
| --- | ------ |
| widget.small.lengths | lengths |
| widget.empty.title | No plan pinned |
| widget.empty.small | Pin one in OddPool |
| widget.empty.rect | Open OddPool to pin one |
| widget.circular.empty | Pin · a plan |
| widget.gallery.name | Pinned plan |
| widget.gallery.description | Lengths and distance for your pinned plan. |

## 12A / Live Activity (ADR 0004)

No exclamation marks, no timers, no coaching. Labels hidden when "Hide set names there" is on ("Set 2").

| Key | String |
| --- | ------ |
| live.compact.count | %d/%d |
| live.set | Set %d/%d |
| live.lengthsThisSet | %d lengths this set |
| live.progress | %d of %d lengths done |
| live.each | %d lengths each · %@ (singular: length; rest always shown, "no rest" at 0 s) |
| live.endsAt | Ends at Start / Ends at Far |
| live.next | Next: %@ |
| live.lastSet | Last set |
| live.button.next / done | Next set / Done |
| live.done.title | Workout done |
| live.done.body | %d lengths in a %@ pool |
| live.done.footer | Tap for summary. This disappears in 15 minutes. |
| settings.live | Show workout on Lock Screen |
| settings.live.footer | After you tap Start workout, your current set shows on the Lock Screen and in the Dynamic Island. Locking the phone or switching apps doesn’t end it; finishing or ending the workout does. It can also appear on a paired Apple Watch. (off: Your workout stays inside the app.) |
| settings.live.hideNames | Hide set names |
| settings.live.footer, second paragraph | Hiding set names shows "Set 2" instead of your label. |
| a11y.live | Set %d of %d, %@. %@. %@. Ends at the %@ wall. |
| a11y.live.compact | OddPool, set %d of %d |
| a11y.live.button | Next set (last set: Done) |

## 13 / Errors (validation, plan.md §7.2)

All inline under the field, with a warning glyph. The field keeps the typed value and gets focus. No result and no export until fixed.

| Key | String |
| --- | ------ |
| error.distance | Enter a distance from 1 m to 10,000 m. (yards: 1 yd to 10,936 yd) |
| error.pool | Enter a pool length from 5 m to 100 m. |
| error.reps | Enter a whole number from 1 to 200. |
| error.rows | A workout holds up to 50 sets. |
| error.rest | Enter 0 to 600 seconds of rest. |
| error.seconds | Enter 0 to 59 seconds. |
| error.minutes | Enter 0 to 999 minutes. |
| error.time.zero | Enter a time longer than 0:00. |
| error.time.short | Enter a longer time for this distance. |
| error.number | Enter a number, such as 40. |
| warning.matchImpossible.title | One length is too long for this set |
| warning.matchImpossible.body | One length is %@, which is %@ times the planned swim. Match distance needs swims of %@ to %@. Only Keep swim count is available. |
| warning.matchImpossible.returnTitle | Match distance can’t fit this set |
| warning.matchImpossible.returnBody | With “Same wall each swim” on, each swim must be a multiple of %@. Match distance needs swims of %@ to %@. Only Keep swim count is available. |

## 14 / VoiceOver

Long unit names, wall names in words, changes spoken as "was … now …". Decorative art (halftone, Flip, splash) is hidden.

| Element | Label | Value / hint |
| ------- | ----- | ------------ |
| Pool chip | Pool, 20 metres | Hint: Changes the pool length |
| Sample sticker | Sample workout | |
| Hero target | 8 times 50 metres, freestyle, 15 seconds rest | |
| Lane (problem) | 50 metres ends in the middle of the pool, 10 metres into the third length | |
| Lane (resolved) | 2 lengths per swim. Each swim ends at Start. The set ends at the start wall. | |
| Strategy panel | Keep swim count. 8 times 2 lengths, 40 metres each, 15 seconds rest, ends at the start wall. 320 metres total, 80 metres short of the planned distance | Selected / Not selected |
| Strategy panel | Match distance. 10 times 2 lengths, 40 metres each, 15 seconds rest, ends at the start wall. 400 metres total, matches the planned distance. 10 metres shorter per swim, 2 more swims, 2 more rest breaks, 30 seconds more rest in total | |
| Changed value | 40 metres, changed from 50 | |
| Finish | Ends at the start wall / Ends at the far wall | |
| Summary strip | Planned 1,200 metres. Actual 1,200 metres. Difference 0. Ends at the start wall | |
| Workout row | Free, was 8 times 50 metres, now 10 times 2 lengths, 40 metres each, 15 seconds rest, ends at the start wall | Actions: Edit, Duplicate, Delete, Move up, Move down |
| Deck card | Set 4 of 5, Sprint, changed. 5 swims of 1 length, 20 metres per swim, 30 seconds rest. Swims alternate walls, ends at the far wall | |
| Deck progress | Set 4 of 5 | |
| Pace result | 2 minutes per 100 metres. 24 seconds per length in a 20 metre pool | |
| Widget (filled) | Pinned plan. 60 lengths in a 20 metre pool, 1,200 metres, ends at the start wall | |
| Widget (empty) | No plan pinned. Open OddPool to pin one. | |
| Stamp | Pinned | Announcement: "Pinned to widgets" |
| Strategy change | Announcement: "Match distance. 10 times 2 lengths, 2 more swims." | |
| Undo toast | Sprint deleted. Easy now ends at the far wall. Undo | |

## Added in Phase 5

Approved wording did not cover these; they are in the String Catalog and await the owner's read-through.

| Key | String |
| --- | ------ |
| action.pinned | Pinned |
| saved.menu.edit | Edit a copy |
| saved.menu.hint | Shows what you can do with this workout |
| saved.copy.name | %1$@ (%2$@) |
| draft.loaded.copy | “%@” opened as a copy. |
| draft.loaded.sample | Sample loaded. |
| draft.unreadable | Your last draft couldn’t be opened. The file is kept on this phone. |
| error.sample | The sample couldn’t be loaded |
| error.distance.yards | Enter a distance from 1 yd to 10,936 yd. |
| error.pool.yards | Enter a pool length from 5.5 yd to 109 yd. |
| error.yardsExact | Use steps of 0.05 yd, such as 25.25 or 25.5 yd. You can also enter 33⅓ yd. |
| pin.replace.stays | “%@” is pinned now. It stays in Saved if you pin another plan. |
| pool.chip.hint | Changes the pool length |
| saved.recovery.empty.title | No new workouts saved |
| saved.recovery.empty.body | Your draft is still in Convert. |
| workout.row.hint | Edits this set and shows alternatives |

## Added in Phase 6

Approved wording did not cover these; they are in the String Catalogs and await the owner's read-through.
Fact titles start with a capital ("Each swim"). `share.notes.*` is not used: no plan can hold notes yet.

| Key | String |
| --- | ------ |
| action.close | Close |
| card.ends | ends %@ |
| deck.end.title | End workout? |
| deck.end.body | OddPool remembers your set. If the workout is on your Lock Screen, it will disappear. |
| deck.end.action / keep | End workout / Keep going |
| deck.next.startsAt | starts at %@ |
| deck.start | Start workout |
| deck.resume.body.unnamed | You stopped at set %d of %d. |
| saved.menu.hint (changed) | Opens the workout. Touch and hold for more actions. |
| share.confirm.rest | Rest per break is unchanged. |
| share.failed.title | The picture couldn’t be made |
| share.failed.body | Your workout is safe. Free up some space on this phone, then try again. |
| share.fileName | OddPool workout (several pages: OddPool workout %d) |
| share.preview (VoiceOver) | Picture of %@: %@, %@, %@ |
| share.private | The image includes workout and set names. It leaves out notes and pool names. |
| spoken.deck.changedFrom | changed from %@ |
| spoken.deck.reps | %d swims of %@, %@ per swim |
| summary.allPlanned | No sets changed. |
| summary.done (one set) | The set is done |
| summary.unchanged.one | %@ is as planned. |
| live.intent.workout / set (Shortcuts metadata, not shown) | Workout / Set |
| live.spoken.set | Set %d of %d |
| live.spoken.times | %d times %@ |
| live.spoken.endsAt | Ends at the start wall. / Ends at the far wall. |

### Added in Phase 7 (hints, widgets and links)

Hint wording was approved with the onboarding plan on 2026-12-22. The rest awaits the owner's read-through.

| Key | String |
| --- | ------ |
| hint.makeItYours | Tap Edit or the pool to use your own. |
| hint.walls | %1$@ is where the workout starts. %2$@ is the opposite wall. |
| hint.savedMenu (replaces saved.menu.tip) | Tap … on a workout to rename, copy, pin or share it. |
| hint.dismiss | Dismiss (button at AX3 and up; also on the missing-link notice) |
| hint.dismiss.a11y (VoiceOver) | Dismiss hint |
| pin.done.showSteps | How to add the widget |
| pin.done.step2 (changed) | Tap Edit at the top left, then Add Widget. (iOS 27 shows Edit as an icon with no word) |
| pin.done.step2.ios17 | Tap the plus button at the top left. |
| pin.done.replaced | “%@” is no longer pinned. It stays in Saved. |
| summary.planned | 1 set planned / %d sets planned |
| widget.small.length | length (for a plan of one length) |
| widget.rect.ends | %@ · ends |

## Added after Phase 8

| Key | String |
| --- | ------ |
| number.blank | Not set (VoiceOver, a number ruler with nothing entered) |
| spoken.moreRest / lessRest | %@ more rest in total / %@ less rest in total |
| unit.metre.name / unit.yard.name | Metres / Yards (VoiceOver, unit switch) |
| spoken.pace.perLength | per length in this pool |
| spoken.pools.close | 100 metres becomes %1$@, %2$@ (VoiceOver, look-alike pools) |

## Rewritten on 2026-12-23 (ADR 0008)

After the review by GPT-6.3 Astra. These win over older rows above. They await the owner's read-through.

| Key | String |
| --- | ------ |
| card.column.figure | Swims × lengths |
| card.ends | ends at %@ |
| convert.set.editHint (VoiceOver) | Changes swims, distance or rest |
| deck.before | Previous |
| deck.hero.oneSwim | length in one swim (plural: lengths) |
| editor.label / placeholder | Set name / e.g. Freestyle |
| editor.reps / distance | Swims / Distance per swim |
| sample.row.free / back | Freestyle / Backstroke |
| settings.feel | Touch and motion |
| settings.live.footer.off | Your current set won’t appear on the Lock Screen, in the Dynamic Island or on a paired Apple Watch. |
| settings.units.footer | New pools and sets use metres. (yards) |
| share.pages | %d page · PNG image (plural: %d pages · PNG images) |
| spoken.over / short / matches | %@ over the planned distance / %@ short of the planned distance / matches the planned distance |
| spoken.summary | Planned distance, %@. Converted distance, %@. %@, %@. The workout ends at %@. |
| unit.extraBreak | %d more rest break (plural: breaks) |
| workout.row.restDelta | Total rest %@ |
| workout.summary.actual | Converted |
| a11y.moveUp / moveDown | Move set up / Move set down |
