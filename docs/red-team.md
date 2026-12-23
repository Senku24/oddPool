# Red team

**Date:** 2026-12-23. **Status:** first round done, on the code after P10-08.

An attempt to break OddPool: wrong numbers, lost work, leaks, crashes. The question for each finding was "could a swimmer trust something false, or lose something?"

## Result

Five problems, all fixed with a regression test that failed first. No crash, no wrong conversion and no leak was found. The fifth turned up later the same day, on the iPhone SE screens.

| # | Severity | What went wrong | Fix |
| - | -------- | --------------- | --- |
| 1 | High | **Lock Screen stuck on an old set.** A very long set name, such as a pasted paragraph, makes the Live Activity larger than ActivityKit's 4 KB limit. The test shows the size. The app ignores a refused start or update, so the card would be missing or old | Names on the Lock Screen are cut at 120 bytes with "…". The workout keeps the whole name |
| 2 | Medium | **Done card shows another workout.** Swim an unsaved workout, change Convert, then tap the finished card on the Lock Screen: the Summary showed the changed totals as "done" | Deck keeps the workout as it was swum. If only the current draft is known, it opens as a plan, not as done |
| 3 | Medium | **Picked pool lost without Undo.** Pick a pool or turn on Return, then load the sample (since removed): both went back, with no Undo | Both now count as the swimmer's own change |
| 4 | Low | **Damaged file could show the wrong wall.** A saved plan whose finish wall did not match its lengths was accepted | Such a file is set aside unchanged, like any other damaged file |
| 5 | High | **The swim count was cut to "…".** In the narrow panel then called Match distance, "10 × 2 lengths" lost its 10 on an iPhone SE, and counts of three digits were lost on every phone | "lengths" goes under the numbers when the line is too long |

## What was attacked

| Target | How | Result |
| ------ | --- | ------ |
| Conversion | 60,000 random sets against a second solver, written in Python from `app.md` §05 only | 0 differences |
| Number fields | 400,000 random texts in 10 regions, with other digits, fractions, emoji and hidden characters. Texts of a million characters | No crash or hang. 103 values did not survive being shown and read again, such as ⅓ yd and 513,935. All are outside the range the app accepts |
| Saved files | Every number replaced by 14 hostile values, 60,000 random byte changes, every cut-off length, 30 MB of brackets | No crash. Finding 4. Damaged files kept byte for byte |
| Links | Broken, nested, encoded and very long links | Refused, or opened a workout by its ID. A link cannot change or delete anything |
| Privacy, by reading | Widgets, Lock Screen, pictures, logs, permissions, network code | No pool names or notes leave the app. No logging, no network code, no permissions |
| Website | Hidden files such as `.git` and `.env`, outside links | All "not found". No code from others |
| Repository | Whole history searched for keys, the team ID and the iPhone's ID | None |

## Accepted

- **A file with more than 50 sets** (only possible by editing it) shows an error instead of a result.
- **A saved name can be very long.** Pictures and the Lock Screen shorten it. Lists get tall.
- **After Done on the Summary, change Convert, reopen the finished card and go back a set:** the next Swim may offer to resume on a set of the old workout. Start over is right there.
- **The website sends no extra security headers.** It has no forms, scripts from others or sign-in.

## Not tested

- A real iPhone: whether iOS itself refuses the oversized card, and all of the hands-on checks in `release/app-store-connect.md`.
- VoiceOver by ear, a full disk on a real phone, and iCloud or computer backups.
- Long sessions and heavy load, to spare the Mac.

## Run it again

The regression tests run with `scripts/test-app.sh`. The random attacks were one-off programs and are not in the repository. The lasting versions are the property tests in `Packages/OddPoolCore/Tests`.
