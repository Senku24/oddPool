# OddPool | iPhone product and engineering brief

Version 1.0 • December 2026 • Development handoff • No implementation assumed

## 01 / Start here

Build a completely free, offline iPhone utility that turns a swimmer's existing workout into instructions they can actually follow in their pool. Give the experience the energy of a printed sports comic. The signature moment is watching an awkward distance resolve into whole crossings and seeing exactly where the swimmer finishes.

Owner priorities are a quick first App Store release, useful organic discovery, distinctive animation and legible widgets. Scope, mascot, colors and implementation below are recommended defaults. Make reasonable implementation decisions and document deviations. Never add subscriptions, ads, login, analytics SDKs or a server. No exercise prescription or claims of equivalent training intensity.

Read repository guidance first. Inspect existing targets and preserve unrelated work. If empty, create an Xcode project with an iPhone app, WidgetKit extension, shared Swift package and tests. Start with the worked example in section 03. Deliver it end to end before adding secondary screens. Keep the build runnable at each milestone.

## 02 / Who and why

- A club swimmer has a coach's 25 m workout and only a 20 m apartment pool. They need a usable replacement for each set.
- A traveler wants to swim 1 km in a 17.5 m hotel pool and leave their towel at the correct end.
- A coach wants to share one adapted card with a group. Recipients should need only a photo viewer.

There is anecdotal demand for 20 m and 33 m adaptations. Existing tools such as SwimSet handle custom pools and PoolCard handles poolside display. The opportunity to test is whether people reuse an explicit before-and-after converter. Market size and willingness to install remain unproven.

Success test with five swimmers. At least four should independently convert the sample and identify both distance and finish wall in under a minute. Ask a week later whether they reused the app. Ask which step they still did by hand.

## 03 / The first minute

Open immediately to Convert. A sample badge distinguishes example data from saved user data. Lead with a pool-length chip, a huge target and a simple lane illustration. Try sample loads 8 × 50 m freestyle with 15 seconds rest in a 20 m pool. No intro carousel.

1. Show “50 m ends mid-pool” with a ghost marker halfway through crossing three.
2. Offer two tappable panels. “Keep reps” gives 8 × 40 m, 2 lengths each, 320 m total, 80 m short. “Match distance” gives 10 × 40 m, 2 lengths each, 400 m total. Show “2 extra reps • 2 extra rest breaks” and allow the user to choose.
3. The selected panel expands. Animate the swimmer out and back once. Show “Back at start” immediately. A tap on the opposite option updates the panel without losing the original.
4. Add a set, save, pin to widgets, open Deck or share. Quick one-off conversion never requires a save.

Full demo fixture in order, all metres, Match distance mode, 20 m pool

| Source          | Result  | Total lengths |
| --------------- | ------- | ------------: |
| Warm-up 1 × 200 | 1 × 200 |            10 |
| Free 8 × 50     | 10 × 40 |            20 |
| Back 4 × 100    | 4 × 100 |            20 |
| Sprint 4 × 25   | 5 × 20  |             5 |
| Easy 1 × 100    | 1 × 100 |             5 |

Original and adapted totals both 1,200 m. 60 lengths. Sprint ends across the pool and cooldown brings the swimmer back. Never reset physical position between rows.

## 04 / Screens and behavior

Use three native tabs, Convert, Saved and Pace. Settings is a toolbar button. Deck uses full screen. Keep navigation shallow.

**Convert** — Quick mode accepts target distance and pool. Workout mode adds editable rows for reps, distance per rep, optional stroke or label, optional rest in seconds between reps. Support reorder, duplicate, delete with undo and per-row strategy overrides. Quick to Workout retains input. A separate “Return after each rep” toggle restricts solutions to even crossings. Explain its effect beside the toggle. Keep a sticky summary of requested total, actual total, signed difference and finish wall. Expand a row for alternate choices. Show each changed row even if errors cancel. Explicitly confirm changes to reps before pinning or exporting. Autosave draft locally.

**Pools** — Sheet with 20 m, 25 m, 50 m, 25 yd and custom. Accept localized decimals and a 33⅓ m shortcut. Distinguish 33, 33.3 and 33⅓. Store optional names locally. Switching the target pool recomputes from original sets. Deleting a pool leaves saved workout snapshots intact.

**Saved** — Separate pinned plan and recent workouts, rename, duplicate, delete with confirmation, edit a copy for another pool. Empty state “Try a 20 m pool” loads the sample. Restore last draft on cold start. Never silently overwrite a saved plan.

**Deck** — One card at a time. Top shows set number and stroke. Center shows reps × lengths, then distance per rep, rest and wall cue. Bottom shows previous and next set with a preview of the following row. Buttons at least 56 pt. Swiping optional. Last action “Done” returns to summary. Save position on interruption. Support landscape. No automatic swim detection. Encourage reviewing before swimming or printing the card. No need to handle a phone in water.

**Pace** — Enter distance and elapsed time to see pace per 100 m or 100 yd and estimated time per pool length at steady pace. Use seconds × reference distance / actual distance in common units. Round display to nearest second with proper minute carry. A 400 m swim in 8 minutes gives 2:00/100 m and 0:24/20 m. Reject zero and invalid seconds. Never change the prescribed rest based on this estimate.

**Share** — Render a dedicated opaque high-contrast PNG with pool size, ordered rows, reps × lengths, actual distances, rest, totals, change flags and a small OddPool signature. Use ImageRenderer and ShareLink. Paginate long workouts at row boundaries with page numbers. Omit private pool names and freeform notes by default. Show preview. Clean temporary files. No Photos permission needed for system sharing.

**Settings** — Default units, haptics, reduced effects, sample reset, privacy and support links, erase local data with confirmation. Respect system accessibility preferences.

## 05 / Conversion contract

One length is one wall-to-wall crossing. Avoid ambiguous “lap” labels. A rep is continuous. Rest occurs between reps only. V1 accepts fixed rest, no send-off intervals, nested rounds or automatic drill interpretation.

Use exact integer ticks. One metre = 300,000 ticks, one yard = 274,320 ticks, one third of 100 m = 10,000,000 ticks. Accept up to two decimal places plus the explicit third preset. Parse locale-aware decimal strings without Double. Use checked Int64 arithmetic. Validate pool 5–100 m equivalent, source distance per rep 1–10,000 m equivalent, reps 1–200, rows 1–50, rest 0–600 s. These are product bounds. Reject invalid fields inline, never clamp silently.

For each row let R = reps, D = source distance per rep, P = pool length, T = R × D. Convert all to ticks first. Choose candidate rep count r and lengths per rep k.

- Keep reps (default) fixes r = R. Match distance searches integer r from ceil(R/2) to min(2R, 200). Keep a single continuous swim at one rep.
- Let step = 2 if return after each rep is on, otherwise 1. For each r evaluate the positive multiples of step immediately below and above T/(r × P), including exact hits. Implement via integer floor division by r × P × step, clamping multiplier to at least 1.
- In Match distance exclude k where the new rep is less than half or more than 1.5 times D. If none qualify, show the Keep reps result with a warning and explain the constraint. Never imply exact matching is guaranteed.
- Minimize lexicographically (absolute total error, absolute rep distance error, absolute rep count change, k, r). For the same rep count a halfway tie favors the shorter distance. No hidden adjustment across rows.
- Actual distance = r × k × P. Delta = actual minus original. Break count = r − 1. Preserve rest duration. Warn about changed reps, changed distance per rep and any change in aggregate rest. Always flag changes over 10% of original row distance for review.
- Finish side depends on cumulative length parity. Odd k alternates walls between reps. Even k returns to that row's starting side. Label the original wall “Start” and the other “Far”. Provide text equivalents to all arrows.
- Show source and result units. Display rounded values with ≈ if needed. Never label a rounded nonzero difference exact. Never derive calculations from formatted strings. Changing display units must preserve the underlying distance.

### Acceptance fixtures

| Input                        | Expected                                |
| ---------------------------- | --------------------------------------- |
| 1,000 m in 17.5 m            | 57 lengths, 997.5 m, −2.5 m, Far        |
| Same with return enabled     | 58 lengths, 1,015 m, Start              |
| 100 m in 33⅓ m               | 3 lengths exactly                       |
| 100 m in 33 m                | 3 lengths, 99 m                         |
| 100 yd in 25 yd              | 4 lengths, 91.44 m equivalent           |
| 8 × 50 m in 20 m             | Both alternatives from section 03       |
| 1 × 10 m in 50 m             | 1 length, +40 m, prominent warning      |
| 0, blank, negative, overflow | No result or export, focused correction |
| Two successive 3-length rows | Far then Start                          |

Property tests cover determinism, positive integers, divisibility, even constraint, conservation of displayed underlying totals, unit round trips and unchanged original input. Compare optimized solver against exhaustive search on small fixtures.

## 06 / Art direction — Sunday sports comic

The visual motif is a swimming lane that becomes the gutter between comic panels. A custom character named Flip, a tiny square-bodied blue pufferfish in oversized goggles and a yellow swim cap, explains direction and wall position. Give Flip one crooked fin and a two-bubble wake. Draw original vectors. Keep expressions readable at 32 pt. No stock illustrations or emoji substitutes.

| Token | Value   | Use                                       |
| ----- | ------- | ----------------------------------------- |
| Ink   | #101C34 | Type, outlines and hard shadows           |
| Paper | #FFF8E8 | Warm canvas and export background         |
| Water | #56DFF4 | Lane fill and selected panels             |
| Cap   | #FFDA44 | Primary action and mascot                 |
| Punch | #FF795D | Changed-value badge with ink text         |
| Night | #081323 | Dark canvas, paper text, lighter outlines |

- 16 pt outer margins, 12 pt gutters, 8 pt spacing rhythm, 2.5 pt ink outlines, 14 pt corners, hard 4 pt offset shadows. Reserve halftone dots and speed lines for edges. Leave numerical surfaces clean.
- Use system rounded heavy tabular digits at 48–64 pt for the hero, bold 22 pt headings and 17 pt body. Use short uppercase lettering only for stickers. Support Dynamic Type with stacked alternatives. Keep text level even when decorative frames tilt.
- At standard width the top third contains the lane and pool chip, center has two square strategy panels, bottom has summary and primary action. At large text sizes use full-width panels and scroll. Never crop units to maintain squares.
- App icon concept is a close crop of Flip breaking through a cyan waterline, yellow cap and chunky ink goggles. Supply a full-bleed 1024 px master without baked system corner masks. Produce original vector poses for idle, push-off, turn, landing and puzzled. Reuse a silhouette for widgets.
- Voice is brief and friendly. “Two lengths each.” “You’ll finish across the pool.” “That adds 30 seconds of rest.” Avoid jokes in errors and workout instructions.

### Motion as explanation

| Trigger          | Behavior                                                        | Accessible fallback               |
| ---------------- | --------------------------------------------------------------- | --------------------------------- |
| Press            | Panel sinks 3 pt into shadow for 90 ms                          | Border highlight                  |
| Change strategy  | Numeric content transition over 200 ms, changed values outlined | Instant values and spoken summary |
| Resolve distance | Flip crosses lane, turns at wall and settles in 450–700 ms      | Static endpoint and arrow         |
| Save or pin      | Yellow stamp settles in 220 ms, one success haptic              | Static checkmark                  |
| Deck next        | Directional panel slide 180 ms                                  | Crossfade                         |

For long sets illustrate one representative rep or a compressed route with an explicit count. End marker always reflects the labeled scope. Results appear immediately. Cancel outdated motion when inputs change. No endless bouncing, flashing, delayed controls or haptic on every keystroke. Respect Reduce Motion, Differentiate Without Color, VoiceOver and increased contrast. Ensure 44 pt minimum hit areas and 4.5:1 body contrast. Verify on bright and dark screens.

## 07 / Widgets are part of launch

Use WidgetKit with a shared pinned-plan snapshot. The iPhone Home Screen supports a small square. Lock Screen families have system-controlled shapes. Preserve the comic identity with a square goggle motif inside the available region.

| Family               | Glanceable content                                                  | Tap            |
| -------------------- | ------------------------------------------------------------------- | -------------- |
| systemSmall          | Yellow pool chip, giant “60”, “lengths”, 1,200 m and Flip in corner | Pinned deck    |
| accessoryRectangular | “20 m pool • 60 lengths” and “1,200 m • Start”                      | Pinned summary |
| accessoryCircular    | Tiny goggles and total lengths with short unit label                | Pinned summary |

Use compact distance or an icon if a large number cannot fit, never truncate into a different number. Label as planned totals, never live progress. Empty state prompts pinning. Supply realistic gallery previews. Support full-color, accented and vibrant appearances. Draw a single-color silhouette and rely on hierarchy in tinted modes. Avoid private names. Provide VoiceOver labels with expanded units. No continuous widget animation, second-by-second updates or dependence on immediate refresh. Animate the handoff inside the app.

On pin, edit, deletion or reset, atomically replace or clear an App Group JSON snapshot and request WidgetCenter reload. A single timeline entry with policy never suffices for static data. Use widgetURL with oddpool://deck/<uuid> or oddpool://summary/<uuid>. Validate UUID and record existence on cold and warm launches. Missing or stale targets open Saved with an explanation. Never display invented workout data outside previews.

## 08 / Implementation map

- Swift, SwiftUI, iOS 17+ baseline, current stable Xcode and SDK. Use availability checks for newer styling. No third-party dependencies. Use real signing team and provision the same App Group on both targets before device tests. Suggested identifiers in.paulnixon.oddpool, in.paulnixon.oddpool.widgets and group.in.paulnixon.oddpool require availability checks.
- OddPoolCore pure Swift package owns Distance, Pool, SourceSet, Workout, Strategy, ConvertedSet, PlanSummary, PaceCalculator, ConversionEngine and WidgetSnapshot. Foundation only. Use immutable computed outputs and typed validation errors.
- App/Features contains Convert, Saved, Deck, Pace and Settings. Use Observation with main-actor view models. DesignSystem owns palette, Panel, StatTile, LaneView, FlipShape and motion policies. Widgets imports only the shared core and extension-safe drawing code.
- Store versioned Codable JSON in Application Support through a serialized actor with atomic writes. Persist UUIDs, timestamps, original rows, pool snapshot, strategies, return preference, solver version and confirmed results. Persist draft separately. Pin by UUID. On schema failure preserve original bytes and offer recovery. On write failure retain draft in memory and offer retry. No silent data loss. App is the only writer.
- WidgetSnapshot includes schema, plan ID, pool display, total lengths, distance and finish side. Never expose notes. If unavailable while locked, render a neutral fallback. Avoid network, HealthKit, camera and location permissions.
- Add a shared scheme and README with build steps, signing variables, App Group setup and simulator commands using installed destinations. Run core tests with swift test in the package and app tests with xcodebuild test. Report commands executed, outcomes and unavailable checks. Never claim device validation based on previews.

## 09 / Build order and release gate

1. Implement core and tests, then the interactive 8 × 50 example with real solver output, lane animation and both strategies.
2. Add multi-set editor, saved pools, draft recovery, totals, deck and PNG export.
3. Add widgets and deep links, then pace tool and settings. Validate on a physical iPhone.
4. Polish artwork and accessibility. Test small and large phones, landscape Deck, large fonts, decimal commas, dark mode, tinted widgets, airplane mode, relaunch, deleted pins and rapid edits.
5. Run the five-swimmer test. Fix comprehension and math issues first. If schedule slips, defer Pace and extra illustration variants. Preserve conversion correctness, widgets, accessibility and the signature lane interaction.

Definition of done includes passing fixtures, no placeholder artwork, no clipped totals, usable offline flow from launch to export, working widget links and clear disclosure of every workout change. Verify locally before TestFlight. Do not publish or send invitations without owner authorization.

Store draft title “OddPool: Swim Converter” and subtitle “Adapt sets to any pool length”. Verify naming availability. Screenshot sequence covers “Your pool is 20 m. Now what?”, “Keep reps or match distance”, “Know which wall you finish at”, “Read it from the deck” and “Your plan on your Home Screen”. Provide support and privacy pages, link privacy in-app and in App Store Connect, audit dependencies and required-reason APIs, and verify privacy answers against the shipping binary. Include sample steps in review notes.

Future only after feedback: paste structured text with preview, printable PDF, pace-clock practice, OCR, Apple Watch. No AI service required.

## 10 / References

- [Swimmers discussing a 20 m gym pool](https://www.reddit.com/r/Swimming/comments/1sqxenf/)
- [Swimmers discussing a 33 m pool](https://www.reddit.com/r/Swimming/comments/1c04eb1/)
- [WidgetKit strategy](https://developer.apple.com/documentation/widgetkit/developing-a-widgetkit-strategy/)
- [Apple widget design](https://developer.apple.com/design/human-interface-guidelines/widgets)
- [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/)
