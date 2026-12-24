# App Store Connect: what to enter (P10-01, P10-04, P10-05, P10-06)

**Date:** 2026-12-24. **Status:** build 1.0.0 (1) uploaded. Every page is filled in. The owner submitted it on 2026-12-24: Waiting for Review.

The store text is in `store-metadata.md`. This page has everything else, in the order App Store Connect needs it. Apple's pages were read on 2026-12-22.

## Steps

| # | Step | Who | Ready |
| - | ---- | --- | ----- |
| 1 | Create the app record: iOS, name "OddPool: Swim Converter", primary language English (U.K.), bundle ID `in.paulnixon.oddpool`, SKU `oddpool`. **This is what tells us if the name is free** | Owner | Done 2026-12-24 |
| 2 | Finish the hands-on checks on the iPhone (list below) | Owner | Done 2026-12-24, the owner reports all fine |
| 3 | Say yes to the TestFlight upload | Owner | Done 2026-12-24 |
| 4 | Archive, look at the privacy report, upload | Agent, after step 3 | Uploaded 2026-12-24. Xcode's own privacy report not made; the table below was checked instead |
| 5 | Run the five-swimmer test (`swimmer-test.md`) with TestFlight | Owner | Yes |
| 6 | Enter the store text, screenshots and the answers on this page. Pictures 1 to 4 were taken again on 2026-12-23 | Owner, or agent if asked | Done 2026-12-24, with all ten pictures |
| 7 | Enter the review contact, with a phone number | Owner | Done 2026-12-24 |
| 8 | Price: free. Availability: all countries, or your choice | Owner | Done 2026-12-24 |
| 9 | Submit for review | Owner | Done 2026-12-24, Waiting for Review. Release is manual |
| 10 | On sale: put the App Store link on the website (`website-launch.md`) | Agent | Waiting |

## Next version: 1.0.1

Written on 2026-12-24 (ADR 0012). Builds in Xcode and the app tests pass (2026-12-24). Steps 2 to 4 are open, and it is not uploaded. 1.0.0 must be on sale before App Store Connect accepts a new version.

1. Run `scripts/test-app.sh`, then the app in Xcode.
2. Share a workout with 5 sets and one with 14. The web address must fit on every page.
3. Finish a workout. No rating window may show. Move the date one day on and finish another: it shows about two seconds after the stamp. Finish a third: it does not show again. Builds from Xcode always show it when the app asks.
4. Finish, then tap Share, Done or Back to last set at once: no window.
5. Publish the new privacy page before the upload.

What's New, for review by the owner:

> The picture you share now shows where to find OddPool. After you finish workouts on different days, OddPool may ask you for a rating, at most once per version.

If Apple rejects 1.0.0, build its fix from commit `422a78b`, or drop 1.0.0 and submit this one.

## Fields

| Field | Value |
| ----- | ----- |
| Version, build | 1.0.0, 1, uploaded. The next upload of 1.0.0 needs build 2 (`Configs/Base.xcconfig`) |
| Copyright | `2026 Nixon Paul`. Apple adds the © |
| Privacy Policy URL | `https://oddpool.paulnixon.in/privacy.html` |
| Support URL | `https://oddpool.paulnixon.in/support.html` |
| Marketing URL, optional | `https://oddpool.paulnixon.in` |
| What's New | Not offered for a first version |
| Export compliance | Answered in the app: no non-exempt encryption |
| Content rights | No third-party content |
| Sign-in for review | Not needed |
| Release | Manual, so you pick the moment |

## App privacy

Choose **"No, we do not collect data from this app"**. The label is then Data Not Collected.

Checked against the archived 1.0.0 app and its widgets on 2026-12-22:

| Check | App | Widgets |
| ----- | --- | ------- |
| APIs that need a declared reason | `UserDefaults` only, declared with `CA92.1` | None |
| Network code | None found. The only web addresses are the policy and support pages, which open in the browser | None |
| Permission texts | None | None |
| Code from other companies | None. Only Apple frameworks are linked | None |
| Tracking, collected data in the manifest | None, none | None, none |
| Entitlements | App Group only, plus the usual signing ones | The same |
| Test switches | Not in the release app | Not applicable |

Xcode's own privacy report can only be made from its window (Organizer, right-click the archive, Generate Privacy Report). Compare it with this table at step 4.

## Medical device

[Required](https://developer.apple.com/help/app-store-connect/manage-app-information/declare-regulated-medical-device-status/) for every new Health & Fitness app sold in the EEA, the UK or the U.S. Answer **No**. OddPool converts distances. It diagnoses, prevents, monitors and treats nothing, and it reads no health data.

## EU trader status

Apple [asks](https://developer.apple.com/help/app-store-connect/manage-compliance-information/manage-european-union-digital-services-act-trader-requirements/) whether you are a trader before you submit a new app. **Decided by the owner on 2026-12-24: trader.** The owner had to decide this one. It is a legal question about you, not about the app. A trader's address, phone and email are shown on the EU product page. If you are not a trader, choose "This is not a trader account" and no contact details are needed. A free app with no ads or sales points towards not a trader, but that is a reading, not legal advice.

## Age rating

Answer **No** or **None** to everything. Expected result: **4+**.

| Group | Why |
| ----- | --- |
| In-app controls (parental controls, age checks) | None |
| Capabilities (open web access, user-made content shared with others, messaging, ads) | None. Links open in the browser. A shared picture goes through the iPhone's share sheet, not a feed in the app |
| Mature themes, violence, sexuality, chance-based activities | None |
| Medical or treatment information | None |
| Health or wellness topics | None. Apple describes this as self-care or lifestyle recommendations, such as exercise advice. OddPool gives none. **This is a reading of Apple's page.** If App Review disagrees, the rating becomes 9+, which changes nothing else |
| Made for Kids | No |

## Accessibility labels

Voluntary for now. Apple says to claim a label only if people can do all the common tasks with it, including the first launch and Settings.

| Label | Claim it? | What backs it |
| ----- | --------- | ------------- |
| Larger Text | **Yes** | Apple's audit passes at the largest size on 23 stops (iPhone SE Simulator) |
| Dark Interface | **Yes** | Every stop looked at in dark mode, on the small and large iPhone |
| Sufficient Contrast | **Yes** | Every text pair is at least 6.5:1 (`design/tokens/contrast.md`). Increase Contrast looked at in dark mode |
| Differentiate Without Color Alone | **Yes** | Converter, workout and Deck pictures looked at in greys (before ADR 0009; the same parts are used): changed numbers keep a box, a matched total and the picked panel keep a tick, walls keep names and arrows |
| Reduced Motion | **Yes** | Screen recorded with the setting on: the lane goes straight to its end, with no swimming. All movement goes through the same switch (`MotionPolicy`) |
| VoiceOver | **After you listen** | Apple's audit passes and every control has a spoken name, but nobody has used the app by ear |
| Voice Control | **After you try it** | Not tried |
| Captions, Audio Descriptions | No | The app has no sound or video |

## Review notes

Contact: first and last name, email and a phone number with its country code. The owner enters the phone number. It is not kept in this repository.

Paste the `review-notes` block from `store-metadata.md`. It fits Apple's 4,000-byte limit.

## Screenshots

Upload five for each size, in number order, from `screenshots/`:
- `large-…` for the 6.9-inch iPhone.
- `medium-…` for the 6.3-inch iPhone.

Use number 5 only after the widget works on your iPhone. From April 2027 Apple also asks for iPhone Duo pictures for apps built like ours. Submitting before then avoids that for the first version.

## Hands-on checks before you submit

On the iPhone, with a build made after P10-14 (older 1.0.0 builds have other screens):
1. Settings, Email support opens a new email.
2. The rope ticks under your finger when you pull it, and cards and buttons give a light tap.
3. After Start workout, the screen stays on for longer than your auto-lock time.
4. Deck turns sideways with rotation lock off.
5. After Start workout, the Lock Screen and Dynamic Island show the set, easy to read in light and dark. Next set works from the Lock Screen.
6. Pin a plan in Saved. The Home Screen and Lock Screen widgets show the pinned plan and open it.
7. VoiceOver: go through the walkthrough, enter 8 × 50 m, pick a pool and what to keep, Save, then Start workout.
8. Deck is readable in bright light.

## The archive

Built on 2026-12-23 with Xcode 27.2 from commit b18c5e9: version 1.0.0, build 1, iOS 17.0 or later, iPhone only, 3.1 MB, signatures valid, a privacy manifest in the app and in the widgets, no warnings from our code. It is in Xcode, Window, Organizer. If the app changes before the upload, archive again. Uploaded on 2026-12-24 with `xcodebuild -exportArchive` (method `app-store-connect`, destination `upload`, automatic signing). Apple accepted it with no warnings in the log. No distribution certificate was added to this Mac.
