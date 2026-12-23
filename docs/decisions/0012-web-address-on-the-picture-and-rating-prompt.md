# 0012 — A web address on the shared picture, and a rating prompt

**Date:** 2026-12-24
**Status:** accepted (owner request, for 1.0.1).

## Context
Someone who gets a shared picture sees "OddPool" and no way to find it. The app never asks for a rating, and Apple says ratings count in App Store search. Both were found while writing `docs/release/marketing-plan.md`. `app.md` §04 asks for "a small OddPool signature" and does not mention ratings.

## Decision
- The signature on every page of the picture has a second line, `oddpool.paulnixon.in`. It comes from `App/Root/Website.swift`, which also holds the policy and support links.
- The app asks for Apple's own rating window (`requestReview`). Our rule is stricter than [Apple's guide](https://developer.apple.com/documentation/storekit/requesting-app-store-reviews):
  - only after finishing a workout on a later day than the first one ever finished, so it asks swimmers who came back
  - only on the finished workout's summary, two seconds after the DONE stamp has gone. Leaving, sharing, going back to the last set or a failed save cancels it
  - at most once per app version. iOS also allows at most three a year, and people can turn it off
- No question of ours before it, no "Do you like OddPool?", no button and no reward.
- Two values are kept in `UserDefaults`: the date of the first finished workout, and the version that last asked. Erase all data removes them.

## Consequences
- iOS draws the window and sends the rating to Apple. OddPool still has no network code and never learns whether the window showed or what was chosen. The label stays Data Not Collected. The privacy texts name the stored date, and that we can see ratings and reviews.
- Someone who uses OddPool on one day only is never asked. Fewer ratings, from people who know the app.
- In TestFlight the window never shows, but the version still counts as asked. Testers can rate in the App Store by hand.
- Moving the website means changing `Website.address`. Pictures already sent keep the old one.
