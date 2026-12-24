# OddPool — Development Plan

> Status: **Draft for owner review** • Version 0.1 • 2026-12-21
> Sources of truth: [`app.md`](app.md) (product brief) → this file (how we build it) → `design.md` (visual spec, written at the end of Phase 1).
> If this plan and `app.md` disagree, `app.md` wins unless the deviation is listed in [§14](#14--deviations-from-appmd).

---

## 0 / How to use this document

- Every agent and contributor reads [`agents.md`](agents.md) first, then this plan, then the `context.md` of the folder they work in.
- Phases are sequential and **gated**. A phase starts only when the previous gate is signed off by the owner.
- Each task has an ID (`P3-04`). Reference it in commit messages and decision records.
- When a task changes scope, update this file in the same commit and log the reason in `docs/decisions/`.

---

## 1 / Product in one paragraph

OddPool is a **free, offline iPhone utility** that converts a swimmer's workout (written for one pool length) into whole crossings for the pool they actually have, and shows which wall they finish at. It has a "Sunday sports comic" art style with a mascot, **Flip** (a square blue pufferfish in goggles and a yellow cap). Signature moment: an awkward distance resolves into whole lengths while Flip swims the lane and lands at the finish wall. Launch scope: Convert (quick + workout), Pools, Saved, Deck, Share PNG, Pace, Settings, and three widgets.

### Non-negotiables (from `app.md`)

| Never                                                   | Always                                                         |
| ------------------------------------------------------- | -------------------------------------------------------------- |
| Subscriptions, ads, IAP, login, accounts                | Work fully offline                                             |
| Analytics/crash SDKs, any server, any network call      | Exact integer math (ticks), checked `Int64`                    |
| Third-party dependencies                                | Disclose every change to a workout (reps, distance, rest)      |
| Exercise prescription or "equivalent intensity" claims  | Respect Reduce Motion, VoiceOver, Dynamic Type, contrast       |
| HealthKit, camera, location, Photos, network permissions | Keep the build runnable at every milestone                    |
| Silent clamping, silent overwrites, silent data loss    | Use "length" (wall-to-wall). Never the ambiguous word "lap"    |
| Publishing / TestFlight invites without owner approval  | Document deviations in `docs/decisions/`                       |

---

## 2 / Phase overview

| #  | Phase                                   | Output                                                         | Gate (owner signs off)                         |
| -- | --------------------------------------- | -------------------------------------------------------------- | ---------------------------------------------- |
| 0  | Foundation (this commit)                | `plan.md`, `agents.md`, `Apple_Guidelines.md`, folder tree, `context.md` everywhere | Plan approved                                  |
| 1  | **Design**                              | Tokens, Flip poses, icon, every screen + state, widgets, export card, motion specs, `design.md` | Design approved, `design.md` frozen at v1.0    |
| 2  | Project setup                           | Xcode project, 3 targets, `OddPoolCore` package, schemes, scripts | Empty app + widget build and run in Simulator  |
| 3  | Core engine                             | Domain types, parser, `ConversionEngine`, `PaceCalculator`, all fixtures and property tests | `swift test` green, fixtures 100%              |
| 4  | Signature flow                          | Convert Quick mode + 8 × 50 sample + both strategies + lane animation | Demo on Simulator matches §03 of `app.md`      |
| 5  | Workout + persistence                   | Workout editor, Pools sheet, draft autosave, Saved tab, JSON store | Full demo fixture works end to end, relaunch-safe |
| 6  | Deck + Share                            | Deck (portrait + landscape), PNG export with pagination         | Export opens in Messages/Files via share sheet (no Save Image, D3) |
| 7  | Widgets + deep links                    | 3 widget families, App Group snapshot, `oddpool://` routing      | Verified on a **physical iPhone**              |
| 8  | Pace + Settings                         | Pace tool, Settings, erase data, privacy/support links          | Feature complete                               |
| 9  | Polish + accessibility + QA             | Final art, motion, a11y audit, test matrix                      | QA matrix passes, no placeholder art           |
| 10 | Release prep                            | Privacy manifest, store metadata, screenshots, TestFlight build | Owner authorizes upload; five-swimmer test run |

If the schedule slips: defer Pace (Phase 8) and extra Flip pose variants. Never defer conversion correctness, widgets, accessibility or the lane interaction.

---

## 3 / Phase 0 — Foundation ✅ (this commit)

| ID    | Task                                                                    |
| ----- | ----------------------------------------------------------------------- |
| P0-01 | Read and digest `app.md`                                                |
| P0-02 | Write `plan.md` (this file)                                             |
| P0-03 | Write `agents.md` (rules for every agent)                               |
| P0-04 | Research and write `Apple_Guidelines.md`                                |
| P0-05 | Create documented folder tree, root `README.md`, `context.md` in every folder |

---

## 4 / Phase 1 — Design (frontend first) ✅ (approved 2026-12-21)

Goal: every screen, state, asset and motion is designed and approved **before** production SwiftUI code is written.

### 4.1 Approach

- **Tooling (recommended):** hand-authored **SVG + HTML mockups** at real iPhone point sizes, stored in `design/`, viewable in any browser and publishable as a private review page. Flip and the icon are drawn as **original SVG vectors** so they convert 1:1 into SwiftUI `Shape`/`Path` later. No stock art, no emoji stand-ins.
- Alternative if the owner prefers: Figma (needs the Figma connector authorized). Decide at Phase 1 kickoff ([§15 Q1](#15--open-questions-for-the-owner)).
- Canvas sizes: iPhone SE (375 × 667 pt), iPhone 16/17 (393 × 852 pt), iPhone Pro Max (440 × 956 pt). Light + dark for every screen. One accessibility-XL variant per key screen.

### 4.2 Tasks

| ID    | Task                                                                                       | Output path                         |
| ----- | ------------------------------------------------------------------------------------------ | ----------------------------------- |
| P1-01 | Design tokens: colors (Ink, Paper, Water, Cap, Punch, Night + dark-mode mapping), type scale, spacing (8 pt rhythm, 16 pt margins, 12 pt gutters), outlines 2.5 pt, corners 14 pt, hard shadow 4 pt offset | `design/tokens/`                    |
| P1-02 | Contrast audit of every token pair (≥ 4.5:1 body, ≥ 3:1 large text/graphics) in light, dark, Increase Contrast | `design/tokens/contrast.md`         |
| P1-03 | Components: Panel, StrategyPanel, StatTile, PoolChip, LaneView, Sticker/Badge (changed-value Punch badge), Stamp, Buttons (primary/secondary/destructive, 56 pt deck buttons), Row editor cell, Summary bar | `design/components/`                |
| P1-04 | Flip mascot: master construction sheet + poses **idle, push-off, turn, landing, puzzled**; one-colour silhouette for widgets; readable at 32 pt | `design/flip/`                      |
| P1-05 | App icon: Flip breaking a cyan waterline; 1024 px full-bleed master, no baked corners; light, dark and tinted variants (iOS 26 Icon Composer layers) | `design/icon/`                      |
| P1-06 | Screens (see inventory §4.3), each with all states                                         | `design/screens/<screen>/`          |
| P1-07 | Widgets: systemSmall, accessoryRectangular, accessoryCircular × full-colour / accented / vibrant × empty / filled | `design/widgets/`                   |
| P1-08 | Share PNG card: single page + paginated (page 1 of N), opaque, high contrast              | `design/export/`                    |
| P1-09 | Motion spec sheet: every animation in `app.md` §06 with duration, easing, and Reduce-Motion fallback; storyboard for the lane resolve | `design/motion/`                    |
| P1-10 | Copy deck: every string, voice rules, VoiceOver labels, error messages                     | `design/copy/strings.md`            |
| P1-11 | App Store screenshots (5 frames from `app.md` §09) — layout only                           | `design/store/`                     |
| P1-12 | Clickable HTML prototype of the first-minute flow (sample → strategies → selected → save) | `design/prototype/`                 |
| P1-13 | Write **`design.md`** (formal spec: tokens, components, screens, motion, a11y, assets list, SwiftUI mapping) | `design.md`                         |
| P1-14 | Owner review rounds → freeze `design.md` v1.0                                              | —                                   |

### 4.3 Screen and state inventory (design must cover all)

| Screen / surface         | States to design                                                                                                  |
| ------------------------ | ----------------------------------------------------------------------------------------------------------------- |
| Convert — Quick          | Sample (badge visible), user input, exact hit, mid-pool ghost marker, invalid input (inline error), large text     |
| Convert — Strategy panels | Keep reps selected, Match distance selected, Match-distance-impossible warning, return-after-each-rep on/off       |
| Convert — Workout        | Empty, 1 row, 5-row demo fixture, row expanded (alternates), row error, reorder, delete + undo toast, per-row override, sticky summary (positive / negative / zero delta), rep-change confirmation dialog |
| Lane illustration        | Static, animating (frames), Reduce Motion endpoint + arrow, long set (compressed route with count), finish Start / Far |
| Pools sheet              | Presets (20 m, 25 m, 50 m, 25 yd), custom entry, 33 / 33.3 / 33⅓ m, decimal comma locale, named pool, delete       |
| Saved                    | Empty ("Try a 20 m pool"), pinned plan + recents, rename, duplicate, delete confirmation, edit copy for other pool, recovery banner (corrupt file) |
| Deck                     | Portrait, landscape, first card, middle, last ("Done"), interrupted/resumed, large text                            |
| Summary (post-deck)      | Totals, change flags                                                                                               |
| Share                    | Preview sheet, single page, multi-page, system share sheet handoff                                                 |
| Pace                     | Empty, valid result (400 m / 8:00 → 2:00/100 m, 0:24/20 m), invalid                                               |
| Settings                 | Default units, haptics, reduced effects, reset sample, privacy, support, erase data confirm                       |
| Pin flow                 | Pin confirm (with rep-change confirmation), stamp animation, "Add widget" hint                                     |
| Deep-link fallback       | Missing/stale plan → Saved with explanation                                                                       |
| Widgets                  | §4.2 P1-07                                                                                                        |
| Launch screen            | Matches Convert's first frame (no splash art per HIG)                                                              |

### 4.3.1 Progress

- Round 1 (2026-12-21): P1-01 tokens (draft), P1-02 contrast audit, P1-03 components (first pass), P1-04 Flip (first pass), P1-06 Convert first-minute screens. See `design/review-round-1.md`.
- Round 2 (2026-12-21): owner rejected Flip v1 and asked for a new background; three directions shown; owner chose **A · Comic Print** (puffy halftone Flip, Paper canvas with halftone corner bursts). B and C removed. See `design/review-round-2.md`.
- Round 3 (2026-12-21): generator split into modules and made device-aware; Convert first minute at 375 / 393 / 440 pt; §05 edge states (17.5 m return off/on, 33⅓ m exact, Match impossible, invalid input); Workout mode (fixture, expanded set, set error, undo, confirm, empty, summary states); Pools sheet (presets, saved pools, custom, decimal comma, invalid). See `design/review-round-3.md`.
- Round 4 (2026-12-21): Saved (empty, list, menu, rename, delete, copy for another pool, recovery), deep-link fallback, pin flow (replace confirmation, stamp + Add widget hint), Deck (first, middle, last, resume, 375, landscape), post-deck Summary, Pace (empty, valid, invalid), Settings (+ erase confirm), Share (preview 1 and 2 pages, system share sheet) and the export card pages (P1-08 first pass). See `design/review-round-4.md`.
- Round 5 (2026-12-21): P1-07 widgets (systemSmall, accessoryRectangular, accessoryCircular; full colour, accented, vibrant; filled, long plan, empty; Home and Lock Screen context), P1-05 app icon (default, dark, tinted masters, size test), launch screen (375/393/440), accessibility XL text for Convert, Deck and Saved. See `design/review-round-5.md`.
- Round 6 (2026-12-21): P1-09 motion spec (tokens in motion.json, spec sheet, lane and stamp storyboards with Reduce Motion endpoints), P1-10 copy deck (`design/copy/strings.md`). Strategy badges now use app.md wording ("2 extra reps", "2 extra rest breaks"). Owner confirmed the goggles motif for tinted and Lock Screen widgets.
- Round 7 (2026-12-21): round 4 screens at 375 and 440 pt (SE fixes: Summary footer fade, pinned Share image action, pin sheet height); Workout one set, reorder, per-set override; Pools named pool and delete; Increase Contrast and Differentiate Without Color passes (`design/screens/a11y/`).
- Round 8 (2026-12-21): P1-11 App Store frames (`design/store/`, layout with stand-in screens) and P1-12 clickable first-minute prototype (`design/prototype/index.html`). See `design/review-rounds-6-8.md`. Next: P1-13 `design.md`.
- Round 9 (2026-12-21): workout Live Activity designs (`design/live-activity/`, ADR 0004, Apple_Guidelines.md §6A); prototype rebuilt so every control works with the real §05 solver, plus a Live Activity simulation; lane Start/Far labels moved clear of walls and corners; design-council and council reviews in `design/review-round-9.md`.
- Round 10 (2026-12-21): round-9 findings fixed in the prototype and mockups (whole-set finish wall, Match-impossible warning, per-row differences and 10% flag, Undo for replaced drafts, changed-reps confirm before Share, Deck resume and undo Done, Live Activity copy); see `design/review-round-10.md`.
- P1-13 (2026-12-21): `design.md` v1.0 written. Owner kept "Match distance".
- P1-14 (2026-12-21): **owner approved `design.md` v1.0. Phase 1 closed; Phase 2 may start.** Known limits accepted with it: Pools and most Workout states are drawn at 393 pt only (SE and Pro Max follow design.md §6 and §12 rules); accessibility passes cover five key screens; nothing is device-checked yet (design.md §19).

### 4.4 Phase 1 exit criteria

- Every row of §4.3 designed in light + dark, SE + Pro Max.
- Flip has 5 poses + silhouette, all original vectors.
- `design.md` v1.0 committed and owner-approved.
- No open design questions that block Phase 4.

---

## 5 / Phase 2 — Project setup ✅ (2026-12-21)

| ID    | Task                                                                                                                |
| ----- | ------------------------------------------------------------------------------------------------------------------- |
| P2-01 | Create `OddPool.xcodeproj` (iOS app target **OddPool**, WidgetKit extension **OddPoolWidgets**, unit test + UI test targets) |
| P2-02 | Create local Swift package `Packages/OddPoolCore` (Foundation only) and link it to both targets                     |
| P2-03 | Deployment target **iOS 17.0**; build with **Xcode 26 / iOS 26 SDK** (App Store upload requirement since 2026-04-28) |
| P2-04 | Bundle IDs `in.paulnixon.oddpool`, `in.paulnixon.oddpool.widgets`; App Group `group.in.paulnixon.oddpool` (verify availability; signing via `xcconfig` variables, no team ID committed) |
| P2-05 | Shared scheme `OddPool`; `Configs/*.xcconfig` for Debug/Release; Swift 6 language mode, strict concurrency complete, warnings as errors in Release |
| P2-06 | `PrivacyInfo.xcprivacy` in app and widget (see `Apple_Guidelines.md` §4)                                           |
| P2-07 | URL scheme `oddpool`; `ITSAppUsesNonExemptEncryption = NO`; iPhone-only; Deck supports landscape                   |
| P2-08 | `scripts/` — `test-core.sh`, `test-app.sh`, `build.sh`, `lint.sh` (uses `swift format` from the toolchain, no third-party tools) |
| P2-09 | `README.md` build steps, signing variables, App Group setup, simulator commands                                     |

Exit: app + widget launch in Simulator showing placeholder views; `swift test` runs (0 tests OK).

**Done 2026-12-21.** Checked:
- `scripts/test-core.sh`: 1 test passes.
- `scripts/test-app.sh` (iPhone 18 Pro, iOS 27.2): 4 unit tests and 1 UI test pass.
- `scripts/build.sh Release`: builds with warnings as errors.
- `scripts/lint.sh`: clean.
- The app launches to the three native tabs.

Still open:
- **P2-04:** the team ID is set in the untracked `Configs/Local.xcconfig` (2026-12-22). The availability of `in.paulnixon.oddpool` and the App Group is unverified until it is registered in the developer account.
- The project uses folder-synchronized groups (see `App/context.md` for the context.md exception rule).

**Onboarding:** a first-run plan in `design/onboarding/onboarding-plan.md` was approved on 2026-12-22 and built in Phase 7.

---

## 6 / Architecture

### 6.1 Modules and dependency rule

```
┌────────────────────────────┐     ┌─────────────────────────────┐
│  App target (OddPool)      │     │  Widget extension            │
│  App/ Features/ DesignSystem│     │  OddPoolWidgets/            │
│  Persistence/ Navigation/  │     │  (extension-safe drawing)    │
└──────────────┬─────────────┘     └──────────────┬──────────────┘
               │ imports                          │ imports
               ▼                                  ▼
        ┌───────────────────────────────────────────────┐
        │  OddPoolCore (Swift package, Foundation only)  │
        │  Distance • Pool • SourceSet • Workout •       │
        │  Strategy • ConvertedSet • PlanSummary •       │
        │  ConversionEngine • PaceCalculator •           │
        │  WidgetSnapshot • Validation errors            │
        └───────────────────────────────────────────────┘
```

- `OddPoolCore` imports **Foundation only**. No SwiftUI, no UIKit, no file I/O except pure `Codable`.
- Features never import each other. Shared UI goes to `DesignSystem`; shared state goes through `AppModel` (`App/Root`).
- The widget imports only `OddPoolCore` plus files explicitly marked extension-safe (`DesignSystem/Shared/`, target membership in both).
- The **app is the only writer** of persisted data. The widget reads the App Group snapshot only.

### 6.2 Patterns

- SwiftUI + **Observation** (`@Observable`), view models are `@MainActor final class`.
- Core outputs are **immutable value types**; computation is pure and deterministic.
- Errors are **typed** (`enum ValidationError: Error, Equatable`), never strings. UI maps them to copy.
- Persistence is a **serialized `actor`** doing atomic writes (`Data.write(options: .atomic)`).
- Dependencies are injected via initializers (store, clock, haptics, widget reloader) so tests use fakes.
- Motion is policy-driven: `MotionPolicy` reads Reduce Motion / app "reduced effects" and returns the variant.

### 6.3 Navigation

- `TabView` with three native tabs: **Convert, Saved, Pace**. Settings = toolbar button (sheet).
- Deck = `fullScreenCover`. Pools = sheet. Share preview = sheet.
- `DeepLinkRouter` parses `oddpool://deck/<uuid>` and `oddpool://summary/<uuid>`, validates UUID and record existence on cold and warm launch, falls back to Saved with an explanation.

---

## 7 / Domain and conversion engine (OddPoolCore)

All rules from `app.md` §05. Summary of the contract the code must implement:

### 7.1 Units — integer ticks

| Unit                 | Ticks         |
| -------------------- | ------------- |
| 1 metre              | 300,000       |
| 1 yard               | 274,320       |
| ⅓ of 100 m (33⅓ m)   | 10,000,000    |

- `Distance` stores `ticks: Int64`. All arithmetic uses `multipliedReportingOverflow` / `addingReportingOverflow`; overflow → `ValidationError.overflow`.
- Parsing: locale-aware decimal **string → ticks**, never via `Double`. Up to 2 decimal places, plus explicit 33⅓ preset. Distinguish 33, 33.3, 33⅓.
- Display formatting is one-way (ticks → string). Never parse a formatted string back for math. Rounded values show `≈`.

### 7.2 Validation bounds (reject inline, never clamp)

| Field                 | Bound                          |
| --------------------- | ------------------------------ |
| Pool length           | 5–100 m equivalent             |
| Source distance / rep | 1–10,000 m equivalent          |
| Reps                  | 1–200                          |
| Rows                  | 1–50                           |
| Rest                  | 0–600 s                        |

### 7.3 Solver (per row; no cross-row adjustment)

```
R = reps, D = distance per rep, P = pool, T = R × D      (all in ticks)
step = return-after-each-rep ? 2 : 1
Keep reps:      r ∈ {R}
Match distance: r ∈ [ceil(R/2), min(2R, 200)];  single swim (R = 1) stays r = 1
For each r:     m = T / (r × P × step)   (integer floor)
                k ∈ { max(1, m) × step, (m + 1) × step }   (exact hit included)
Match distance filter: keep k only if 0.5·D ≤ k·P ≤ 1.5·D
                        none qualify → return Keep-reps result + .matchConstraintUnmet warning
Rank lexicographically: (|actual − T|, |k·P − D|, |r − R|, k, r)
Actual = r·k·P, delta = actual − T, breaks = r − 1, rest per break preserved
Warnings: repsChanged, repDistanceChanged, aggregateRestChanged, largeChange (> 10% of T)
Finish wall: cumulative length parity across the WHOLE workout (never reset between rows)
```

### 7.4 Types (initial sketch — finalized in P3)

`Distance`, `LengthUnit`, `Pool`, `SourceSet`, `Workout`, `Strategy { keepReps, matchDistance }`, `ConversionOptions`, `ConvertedSet`, `ConversionWarning`, `Wall { start, far }`, `PlanSummary`, `PaceCalculator`, `PaceResult`, `WidgetSnapshot`, `ValidationError`, `SolverVersion`.

### 7.5 Acceptance fixtures (must pass before Phase 4)

| Input                        | Expected                                |
| ---------------------------- | --------------------------------------- |
| 1,000 m in 17.5 m            | 57 lengths, 997.5 m, −2.5 m, Far        |
| Same, return enabled         | 58 lengths, 1,015 m, Start              |
| 100 m in 33⅓ m               | 3 lengths exactly                       |
| 100 m in 33 m                | 3 lengths, 99 m                         |
| 100 yd in 25 yd              | 4 lengths, 91.44 m equivalent           |
| 8 × 50 m in 20 m, Keep reps  | 8 × 40 m, 2 lengths, 320 m, −80 m       |
| 8 × 50 m in 20 m, Match      | 10 × 40 m, 2 lengths, 400 m, +2 reps, +2 rest breaks |
| 1 × 10 m in 50 m             | 1 length, +40 m, prominent warning      |
| 0, blank, negative, overflow | No result, no export, focused correction |
| Two successive 3-length rows | Far, then Start                         |
| Full demo (5 rows, Match, 20 m) | 1,200 m → 1,200 m, 60 lengths; sprint ends Far, cooldown returns Start |

Property tests: determinism, positive integers, divisibility (`actual % P == 0`), even constraint, conservation of displayed totals, unit round trips, original input unchanged. Optimized solver vs exhaustive brute force on small inputs.

### 7.6 Pace

`pace = seconds × referenceDistance / actualDistance` in integer ticks/seconds; round to nearest second with minute carry. 400 m in 8:00 → 2:00 / 100 m and 0:24 / 20 m. Reject zero/invalid. Never alters prescribed rest.

---

## 8 / Data layer ("database") — local JSON store

No server and no Core Data/SwiftData: versioned `Codable` JSON is simpler to audit, diff and recover. Full field-level docs live in [`docs/data/schema.md`](docs/data/schema.md) (written in P5, kept in sync with code).

### 8.1 Files

| File (Application Support/OddPool/) | Contents                                    | Writer |
| ----------------------------------- | ------------------------------------------- | ------ |
| `library.json`                      | Saved plans, pools, pinned plan ID          | App    |
| `draft.json`                        | Current Convert draft (autosaved)           | App    |
| `deck-position.json`                | Last Deck position per plan                 | App    |
| `*.corrupt-<timestamp>.json`        | Preserved original bytes after decode failure | App  |
| **App Group** `widget-snapshot.json`| `WidgetSnapshot` for the pinned plan        | App (widget reads) |

Settings (units, haptics, reduced effects) and the first-run hints (`oddpool.hints.enabled`, `oddpool.hints.seen`) use `UserDefaults` (declared in the privacy manifest).

### 8.2 Schema v1 (outline)

```jsonc
// library.json
{
  "schemaVersion": 1,
  "pools":  [{ "id": "UUID", "name": "String?", "pool": { "length": { "ticks": 6000000 }, "unit": "m" }, "createdAt": "ISO-8601" }],
  "plans":  [{
    "id": "UUID", "title": "String", "createdAt": "…", "updatedAt": "…",
    "pool": { "length": {…}, "unit": "m" },                                   // own copy; survives pool deletion
    "sourceRows":   [{ "id": "UUID", "reps": 8, "distance": {…}, "unit": "m", "label": "Free", "restSeconds": 15, "strategyOverride": "String?" }],
    "strategy": "matchDistance", "returnAfterEachRep": false,
    "solverVersion": 1,
    "confirmedResults": [{ "rowId": "UUID", "reps": 10, "lengthsPerRep": 2, "actual": {…}, "finishWall": "start" }],
    "notes": "String?"                                                          // never exported or shown in widgets
  }],
  "pinnedPlanId": "UUID?"
}
// widget-snapshot.json
{ "schemaVersion": 1, "planId": "UUID", "poolDisplay": "20 m", "totalLengths": 60,
  "totalDistanceDisplay": "1,200 m", "finishWall": "start", "generatedAt": "…" }
```

### 8.3 Rules

- Every write is atomic; App Group snapshot is replaced atomically, then the pinned-plan widget reloads, only if its content changed.
- Schema change ⇒ bump `schemaVersion`, add a migration + test, update `docs/data/schema.md` in the same commit.
- Decode failure ⇒ keep original bytes as `*.corrupt-*.json`, show recovery banner, never overwrite.
- Write failure ⇒ keep draft in memory, show retry. No silent loss.
- Pinning stores a UUID; deleting the pinned plan clears the snapshot.

---

## 9 / Phases 3–10 — task lists

### Phase 3 — Core engine ✅ (2026-12-21)
| ID    | Task |
| ----- | ---- |
| P3-01 | `Distance`, `LengthUnit`, tick constants, checked arithmetic |
| P3-02 | Locale-aware decimal parser (string → ticks), 33⅓ preset |
| P3-03 | Validation errors and bounds |
| P3-04 | `ConversionEngine` (Keep reps, Match distance, return toggle, ranking, warnings) |
| P3-05 | Workout-level finish-wall parity and `PlanSummary` |
| P3-06 | `PaceCalculator` |
| P3-07 | `WidgetSnapshot` model + Codable |
| P3-08 | Fixture tests (§7.5), property tests, brute-force comparison |
| P3-09 | Display formatter (ticks → localized string, `≈` rule) |

**Done 2026-12-21.** `scripts/test-core.sh`: 50 tests pass.
- Every §7.5 fixture is a test, including the full 5-row demo.
- Properties are checked over 4,000 seeded inputs.
- The optimized solver matches an exhaustive search on 2,400 inputs.
- Pace, the formatter, the widget snapshot and the locale-aware parser are tested in en/de/fr.

Notes:
- Yard decimals: see D5.
- `SourceSet`, `Pool` and `Workout` decode through their validating initializers, so stored data cannot bypass the bounds.
- `WidgetSnapshot` adds the exact pool length, unit and total distance to the §8.2 fields, for VoiceOver labels with expanded units.
- Time-text parsing for Pace ("8:00") is left to P8.

### Phase 4 — Signature flow
| ID    | Task |
| ----- | ---- |
| P4-01 | `DesignSystem`: tokens, Panel, StatTile, PoolChip, buttons (from `design.md`) |
| P4-02 | `FlipShape` + poses as SwiftUI paths |
| P4-03 | `LaneView` with ghost marker, route, finish label (+ text equivalent) |
| P4-04 | Convert Quick mode with sample badge, 8 × 50 m sample |
| P4-05 | Strategy panels, selection, numeric transitions, changed-value outlines |
| P4-06 | Lane resolve animation (450–700 ms), cancellation on input change, Reduce Motion fallback |
| P4-07 | Haptics policy (success only; never per keystroke) |

**Status: done** (Simulator only; no device check yet).

Notes:
- Save plan is not shown until P5 can store a plan. The first success haptic is wired there.
- The pool chip is a menu of presets until the Pools sheet (P5-06).
- "Return after each rep" (part of P5-04) is already in Quick mode.
- Flip is a `Canvas` view (`FlipView`), not the single `FlipShape` in design.md §16, because the art is multi-colour.

### Phase 5 — Workout + persistence ✅ (2026-12-22)
| ID    | Task |
| ----- | ---- |
| P5-01 | `LibraryStore` actor, atomic writes, recovery, migrations scaffold; `docs/data/schema.md` |
| P5-02 | Draft autosave + restore on cold start |
| P5-03 | Workout editor: add, reorder, duplicate, delete + undo, per-row override, expand alternates |
| P5-04 | Quick → Workout keeps input; "Return after each rep" toggle with explanation |
| P5-05 | Sticky summary (requested, actual, signed delta, finish wall) |
| P5-06 | Pools sheet (presets, custom, 33⅓, names, delete keeps snapshots) |
| P5-07 | Saved tab (pinned, recents, rename, duplicate, delete confirm, edit copy for another pool, empty state) |
| P5-08 | Rep-change confirmation before pin/export |

**Status: done** (Simulator only; no device check yet).

Notes:
- Save always adds a new plan. The button then becomes "Pin plan", then "Pinned". Any change brings Save back.
- The SAVED and PINNED stamps and the haptic wait for the write to succeed.
- A set is edited in a sheet that only accepts valid values, so a saved row is never invalid and "Fix N sets" is not needed.
- The Workout summary sits at the top, as in the approved mockups. design.md §5 says "sticky bottom bar"; the owner should confirm which one stands.
- Totals use the sets' shared unit, or the pool's unit when they differ.
- Until P6 a tap on a saved plan opens its menu; "Open deck" and "Share" join it then. Export confirmation (P5-08) is reused in P6. The Add widget hint waits for P7.
- 33⅓ m is a shortcut on the custom pool page, not a preset.
- Row identity is renewed after a drop, because SwiftUI's `List` could keep drawing the old order.

### Phase 6 — Deck + Share ✅ (2026-12-22)
| ID    | Task |
| ----- | ---- |
| P6-01 | Deck cards, 56 pt buttons, prev/next preview, Done → summary |
| P6-02 | Save position on interruption; landscape layout |
| P6-03 | Share card view; `ImageRenderer` → opaque PNG; pagination at row boundaries |
| P6-04 | Preview sheet + `UIActivityViewController` (D3); omit pool names/notes by default; clean temp files |
| P6-05 | Workout Live Activity (ADR 0004): `ActivityAttributes`, compact/minimal/expanded/Lock Screen views, `LiveActivityIntent` Next set, start on Deck open, end on Done with 15 min summary |

**Status: done in code and tests.** Not yet looked at: landscape, dark mode, large text and a small phone (P9), and anything on a real iPhone (P7-07).

Notes:
- Seen in the Simulator: Deck cards, summary, share preview and share sheet; compact and expanded island; Lock Screen card, Next set with the app closed, the done card and its link to the summary.
- A tap on a saved plan opens Deck; holding it opens the menu, which now has Open deck and Share.
- Deck also opens from Quick and Workout without saving. Its place is then kept under the first row's id.
- "Include notes" is left out: no screen can add notes or put a pool name on a plan, so the switch would do nothing. The preview says the picture never includes them.
- The big Deck figure is 88 pt, as in the approved mockups; design.md says 48–64 pt. The owner should confirm which one stands.
- The two Live Activity settings work in code and default to on and not hidden. Their switches come with Settings (P8-02).
- Once during development a deck link opened the app but not Deck. Its cause is unknown; see Phase 7 for the later link checks.

### Phase 7 — Widgets + deep links
| ID    | Task |
| ----- | ---- |
| P7-01 | App Group snapshot writer + `WidgetCenter` reload on pin/edit/delete/reset |
| P7-02 | Timeline provider (single entry, `.never` policy; refreshed by reloads) |
| P7-03 | systemSmall, accessoryRectangular, accessoryCircular; rendering modes; `widgetAccentable`; `containerBackground` |
| P7-04 | Empty state, gallery previews (preview data only), VoiceOver labels |
| P7-05 | `DeepLinkRouter`, cold/warm launch validation, stale-link fallback |
| P7-06 | Physical-device verification (signing + App Group provisioned) |
| P7-07 | Live Activity on a physical iPhone with and without a Dynamic Island; StandBy; Apple_Guidelines.md §6A checklist |

**First-run hints** (approved 2026-12-22, `design/onboarding/onboarding-plan.md`):

| ID    | Task |
| ----- | ---- |
| OB-01 | Hint record and rules (`HintCoordinator`, `AppModel+Hints`) |
| OB-02 | Hint strip; sample and walls hints on Convert |
| OB-03 | Hold-a-workout hint on Saved |
| OB-04 | Pin done sheet with the widget steps |

**Status (2026-12-22): P7-01 to P7-05 and OB-01 to OB-04 done in code, tests and Simulator. P7-06: signed, App Group provisioned and installed on an iPhone. The look of the widgets there and P7-07 are open.**

- Seen working in the Simulator: pin → shared file → small widget in the gallery and on the Home Screen → tap opens Deck.
- The Lock Screen, tinted and empty versions were only rendered to an image, not added to a Lock Screen.
- Fixed on the way: a link that arrived while a set editor was open closed the editor and lost its text. Deck now opens over it (`DeckCover`, `LinkTests`). Phase 6's one-off link failure was not seen again; whether this was its cause is unknown.
- Widget strings are in both String Catalogs, because the app previews the widget.
- "Show hints" and "Show hints again" wait for Settings (P8-02).
- Checks: lint, 52 core tests, 155 app unit tests (iPhone 18 Pro Simulator), 10 UI tests (iPhone SE Simulator), Release build with warnings as errors.

### Phase 8 — Pace + Settings
| ID    | Task |
| ----- | ---- |
| P8-01 ✅ | Pace screen + validation |
| P8-02 ✅ | Settings: units, haptics, reduced effects, Lock Screen workout toggle + hide set names (ADR 0004), show hints + show hints again, reset sample, privacy/support links, erase data |
| P8-03 ✅ | Fixes from the design council (Claude and GPT delegates) after Phase 8 |
| P8-04 ✅ | Numbers set by pulling a lane rope, in every form (owner request; design.md §5 NumberField) |

**Status: done in code, tests and Simulator (2026-12-22).**

- Pace waits quietly while something is blank, and fills the wrong field when a value is not valid. Its pool chip changes the pool for that pace only.
- Default units apply to new pools, new workouts and Pace. Stored plans and the sample never change.
- Erase all data clears files (recovery copies too), widget, Live Activity, settings and hints. If a file cannot be deleted, nothing disappears and the app says so.
- Privacy is readable in the app without a connection. It ends with a link to the full policy (P10-02).
- Owner requests, same day: buttons that open Deck are green (`go`), and no screen shows a top bar any more (design.md §2, §6).
- Checks: lint, 52 core tests, Release build with warnings as errors. 171 app unit tests (iPhone 18 Pro Simulator) and 14 UI tests (iPhone SE Simulator) passed before the last visual fixes: Saved and Pace titles moved into the page, switch and Settings text colours.

**P8-03, wrong or missing instructions, each with a regression test:** a Quick plan no longer keeps its saved mark when a copy or the demo changes the pool; Deck forgets its place in an unsaved workout when a set up to there changes; "Add a set" keeps the strategy picked in Quick; the untouched sample never joins the swimmer's workout; one rep shows no rest; the Lock Screen lane ends at the set's wall; VoiceOver hears rest and every change; the screen stays on in Deck (Simulator cannot show it: check on an iPhone); PINNED waits for the widget's file. A copy keeps its plan's name, and saved names are unique (`draft.json` version 2).

**P8-03, clarity:** both strategies stay side by side after a pick, with finish wall and extra rest; an Edit chip on the set; a "…" button on saved plans; planned and swum distance named; Pace keeps the pool picked there.

**P8-04:** reps, distance, rest, pool length, minutes and seconds. Typing still takes every allowed value. Sizes and feel need a real iPhone (Phase 9), as does the tick haptic.

- Looked at in the Simulator: iPhone 18 Pro in light, dark and very large text; iPhone SE at standard size. On the SE both strategies need a short scroll.
- Checks: lint, 52 core tests, Release build with warnings as errors, 178 app unit tests (iPhone 18 Pro Simulator) and 16 UI tests (iPhone SE Simulator), all passed on this code.

### Phase 9 — Polish, accessibility, QA
| ID    | Task |
| ----- | ---- |
| P9-01 ✅ | Final artwork in place, no placeholders |
| P9-02 ✅ Simulator, iPhone pass open | Accessibility audit (VoiceOver, Dynamic Type up to AX5, Reduce Motion, Differentiate Without Color, Increase Contrast, 44 pt targets) |
| P9-03 ✅ Simulator, iPhone pass open | QA matrix (§10.3) |
| P9-04 ✅ iPhone 18 Pro, iOS 27.2.1 | Performance: launch < 400 ms to first frame on recent devices, no dropped frames in lane animation |

**Done 2026-12-22 in the Simulator, then partly on an iPhone (below).**

**Fixed:**
- VoiceOver: errors under a field are spoken as they appear; plans, rows, pools, pace and unit switches say "metres" and "yards", not letters.
- Form notes used the system grey, under 4.5:1 on Paper. They now use our secondary text colour.
- A disabled yellow button could hardly be read in dark mode.
- Deck on its side on a small phone had an empty space where the lane does not fit. It now shows the next set.
- Flip's outlines are read once, not on every frame.

**Checked:**

| What | How | Result |
| ---- | --- | ------ |
| Tap areas, descriptions, traits | Apple's audit on 23 stops, standard and AX5 text, iPhone SE | No issues |
| Dark mode | Every stop, iPhone SE and Pro Max | Looks right |
| Increase Contrast | Pro Max in dark, up to the full workout, and Deck on its side | Looks right |
| Reduce Motion | Code review, then a screen recording of the lane with the setting on and off, Pro Max | On: straight to the end. Off: Flip swims |
| Differentiate Without Color | Converter, workout and Deck looked at in greys | Nothing relies on colour alone. The extra underline the setting adds was not seen running |
| German and French decimals, quick changes, relaunch with the editor open, damaged file, failed save, landscape Deck | `ToughConditionsTests` | Pass |
| Deleted pin | `WidgetSyncTests` | Pass |
| Widget: default, dark, clear, tinted | Small widget on the iPhone SE Simulator's Home Screen | Readable in all four |
| Airplane mode | No network code in the app, widgets or Core | Not run with the radio off |
| Launch | Timed from inside a release build, iPhone SE Simulator | About 80 ms of our own work; first frames at about 0.5 s, of which about 0.23 s is before our code. `PerformanceTests` reports 2.3 s there because of its own overhead |

**On the owner's iPhone 18 Pro, iOS 27.2.1 (2026-12-22):**

| What | How | Result |
| ---- | --- | ------ |
| Install | Release build, signed; the App Group is in both the app and the widget | Installs, opens, no crash logs |
| Launch | Instruments, release build, three launches, from the start of the app's process to its first frame | 72 to 89 ms |
| Dropped frames | `PerformanceTests`, five runs each: lane animation, scrolling a workout, pulling the rope | None |
| Tap areas, descriptions, traits | Apple's audit on 23 stops, standard text, dark mode | No issues |
| Flows | First run, rope, pace, quick changes with a relaunch, Deck to the share sheet | Pass |
| Landscape Deck | `ToughConditionsTests` | Not checked: the phone stayed upright, probably rotation lock |

**Still needs a person with the iPhone:** VoiceOver by ear, haptics and the pull of the rope, contrast in bright light, the screen staying on in Deck, landscape Deck, widgets, Live Activity, the Email support button. The iPhone Duo was not checked.

- iOS logs "Invalid frame dimension" when the number pad opens on Pace. It comes from the system's bar above the keyboard: without that bar it is gone. Nothing looks wrong, so the bar stays.
- Checks: lint, 52 core tests, Release build with warnings as errors, 181 app unit tests (iPhone 18 Pro Simulator) and 24 UI tests (iPhone SE Simulator). In the full run 2 UI tests failed and both passed when run again: one still expected the old spoken pace, one was started by iOS without its test storage.

### Phase 10 — Release prep (owner authorization required to upload)
| ID     | Task |
| ------ | ---- |
| P10-01 ✅ | Privacy manifest audit vs shipping binary; App Privacy = "Data Not Collected". Checked on the 1.0.0 archive, 2026-12-22 (`docs/release/app-store-connect.md`) |
| P10-02 ✅ | Support page + privacy policy page (static, no tracking). Drafted 2026-12-22 in `site/`, with a home page and four guides for search and AI assistants. Contact, publisher and AI training decided 2026-12-22; policy checked against Apple's pages in `docs/release/privacy-check.md`. Live at `https://oddpool.paulnixon.in` since 2026-12-22 (`docs/release/website-launch.md`). Privacy in the app links to the full policy. Settings has an "Email support" button and shows no address (owner request) |
| P10-03 | Store metadata: "OddPool: Swim Converter" / "Adapt sets to any pool length" (verify availability, ≤ 30 chars). Drafted 2026-12-22 in `docs/release/store-metadata.md`; category and keywords decided. Open: name availability (known when the owner creates the app record), App Store link |
| P10-04 (pictures 1 to 4 taken again on 2026-12-23) | Screenshots (5 frames, two sizes, from the real app), accessibility nutrition labels, age rating questionnaire. Number 5 is used only after the widget check on a real iPhone; VoiceOver and Voice Control labels only after someone has used the app that way |
| P10-05 ✅ | Review notes with sample steps (`docs/release/store-metadata.md`) |
| P10-06 ✅ | Archive + TestFlight upload **only after owner approval**. 1.0.0 (1) uploaded 2026-12-24 with the owner's yes; Apple accepted it for processing (`docs/release/app-store-connect.md`) |
| P10-07 | Five-swimmer comprehension test (`app.md` §02 success test); fix math/comprehension first. Script and results sheet ready in `docs/release/swimmer-test.md`; not run |
| P10-08 ✅ Simulator, iPhone pass open | Usability review, batch 1 (owner approved 2026-12-22, ADR 0007) |
| P10-09 owner decides | Usability review, batch 2: paste a whole workout, check it line by line, anything unread is flagged. `app.md` §09 calls this "future only after feedback", so it needs the owner's yes. First collect 20 to 30 real coach messages |
| P10-10 mostly done in P10-13 | Usability review, batch 3. Done: a simpler first screen. Not done, owner decides: plain number fields with Next, a single swim offered both ways (57 lengths to Far, 58 back to Start), Quick and Workout as one |
| P10-11 ✅ Simulator, iPhone pass open | Red team, 2026-12-23: five problems found and fixed with regression tests (`docs/red-team.md`) |
| P10-12 ✅ Simulator, iPhone pass open | All text reviewed by GPT-6.3 Astra and rewritten; sets and swims instead of reps (owner request 2026-12-23, ADR 0008) |
| P10-13 ✅ Simulator, iPhone pass open | First screen, words and flow redone after the owner's own test (2026-12-23, ADR 0009) |
| P10-14 ✅ Simulator, iPhone pass open | A line of a workout is a set; "Add workouts" and "No workouts yet" (owner request 2026-12-23, ADR 0010). The website counts visits, the app does not (ADR 0011) |
| P10-15 plan written, owner decides | Marketing and user acquisition plan, free options first (owner request 2026-12-24): `docs/release/marketing-plan.md`. Release on approval, decided 2026-12-24. Web address on the shared picture and rating prompt: P10-16. Open: web converter |
| P10-16 ✅ builds and tests pass, hands-on check open | 1.0.1: web address on the shared picture, and the rating prompt after a workout finished on a later day (owner request 2026-12-24, ADR 0012). Built in Xcode on 2026-12-24: 36 app tests and 52 core tests pass. The picture and the rating window have not been looked at yet |
| P10-17 ✅ live, three pictures open | Website redesigned with real app screenshots, a pool picker and CSS-only motion (owner request 2026-12-24). Published 2026-12-24 with the owner's yes; the home page was looked at in Safari in the Simulator. Open: three pictures (Lock Screen, shared picture, Pace) and a look on a real iPhone |

**P10-08 notes (2026-12-22)**
- Three independent reviewers assessed the app as a swimmer at the pool. The owner approved the first batch of their suggestions.
- Bug fixed, with a regression test: the set editor in a workout told VoiceOver the wrong finish wall when the set starts at Far. It now starts where the previous set ends.
- Convert: Swim and Share are the main buttons; Save plan and New workout (with Undo) are in "…"; Add a set is below the sets. Pin is in Saved only. This replaces the Save → Pin plan button of P5.
- Results lead with lengths, then the distance in the pool's unit. Plans and differences stay in the unit they were written in. Equal answers are selected by themselves.
- Deck opens as a look; "Start workout" starts the sets, the Live Activity and keeping the screen on. This replaces "start on Deck open" of P6-05.
- Still open from the review: P10-09 and P10-10. The reviewers also wanted fields for send-offs ("on 1:45") and rounds ("3 rounds of"); both are outside V1 (`app.md` §05).

**P10-12 notes (2026-12-23)**
- GPT-6.3 Astra (OpenAI) read all 451 texts of the app and widgets and scored them 5 out of 10. 116 texts were changed. "Match distance" and "Quick" stay, because the owner had settled them.
- Bug found while checking the new text on an iPhone SE, fixed with a regression test: the Match distance panel showed "…" instead of 10. Counts of three digits were cut on every phone size. "lengths" now goes under the numbers when the line is too long.
- Also from the review, not done: a finish label for one swim next to the one for the whole set, total rest on the shared picture, and a button in the empty Saved tab that leads to saving.
- The website was published again on 2026-12-23 with the owner's yes, after every page was checked against the app. The live files are identical to the build.
- Tests cut on 2026-12-23 at the owner's request, because long runs crashed the Mac: 201 app tests became 32, the interface tests are gone, and one light run in one Simulator takes about a minute. The 52 maths tests stay; they run in under a second without a Simulator. Two interface checks (largest text, first-run hint) were changed for the new wording but never run again before they were removed.

**P10-13 notes (2026-12-23)**
- First screen: "Your sets" and "Your pool" are cards you tap, then "What do you want to keep?". Every card and button gives a light tap. Add sets, Save and Start workout stay at the bottom. Swiping sideways moves between Quick and Workout.
- "Set" is now each of the 8 in 8 × 50 m and "part" is one line of the workout. "Keep 8 sets" and "Keep 400 m" replace Keep swim count and Match distance. Text that said the same thing twice is gone.
- Start workout starts at once. Share opens the iPhone's share sheet at once. A walkthrough of four steps opens the first time and can be replayed from Settings. The sample workout and the hint switches are gone.
- Bug found while looking at it: the Lock Screen card had pale text on a yellow background in light mode with a dark wallpaper. The card now paints its own background.
- Also fixed: card shadows cut off on the iPhone SE during a workout.
- `design/copy/strings.md` now lists the texts straight from the app (`scripts/copy-deck.py`).
- Looked at in light and dark, at normal and very large text, on the iPhone 18 Pro Simulator, and briefly on the iPhone SE Simulator. Haptics can only be felt on an iPhone.

**What is left (2026-12-23)**
- Owner: the eight hands-on checks on a new iPhone build, the app record (this shows if the name is free), the EU trader answer, a phone number for App Review, the five-swimmer test, P10-09, and the yes for the TestFlight upload.
- Then: archive from the final commit, privacy report, upload, store entries, and the App Store link on the website.
- The flow of the whole app is written down in `docs/user-flow.md`.

---

## 10 / Testing strategy

### 10.1 Layers

| Layer          | Tool                       | Scope                                                        |
| -------------- | -------------------------- | ------------------------------------------------------------ |
| Core unit      | Swift Testing (`swift test`) | Parser, engine, pace, formatter, snapshot Codable           |
| Core property  | Swift Testing, seeded generator (no deps) | Invariants in §7.5                               |
| App unit       | XCTest/Swift Testing via `xcodebuild test` | View models, store (temp dir), router            |
| UI             | By hand                    | Looked at in the Simulator and on the iPhone; no automatic interface tests (owner, 2026-12-23) |
| Visual         | SwiftUI previews + manual  | Light/dark, Dynamic Type, SE/Pro Max                         |
| Device         | Physical iPhone            | Widgets, App Group, deep links, haptics                       |

### 10.2 Rules

- Core must be test-first (write the fixture, see it fail, implement).
- A fixed bug that lost data, gave a wrong number or broke the main path adds a regression test. Test runs stay light (agents.md §7).
- Report commands run and outcomes. Never claim device validation from previews.

### 10.3 QA matrix (Phase 9)

Small and large phones • landscape Deck • AX5 text • decimal-comma locale (de_DE, fr_FR) • dark mode • tinted/clear widgets • airplane mode • relaunch mid-edit • deleted pin • rapid edits • corrupt JSON recovery • disk-full write failure (simulated).

---

## 11 / Definition of done (whole app)

- All fixtures and property tests pass.
- No placeholder artwork; no clipped totals at any Dynamic Type size.
- Offline flow works from launch → convert → save → pin → deck → export.
- Widget links open the right plan; stale links fall back to Saved.
- Every workout change is clearly disclosed.
- `Apple_Guidelines.md` checklist complete.
- Verified locally before TestFlight.

---

## 12 / Risks

| Risk                                         | Mitigation                                                     |
| -------------------------------------------- | -------------------------------------------------------------- |
| Solver edge cases (ties, overflow, 33⅓)      | Integer ticks, brute-force comparison tests                    |
| Comic style fights iOS 26 Liquid Glass chrome | Keep system tab bar/toolbars native; comic style lives in content |
| Widget unreadable in tinted/vibrant modes    | Single-colour silhouette, hierarchy not colour                 |
| Large Dynamic Type breaks square panels      | Stacked full-width layout + scroll; never crop units           |
| Name "OddPool" unavailable on the Store      | Check early (P10-03 can run in Phase 1)                        |
| Signing/App Group not provisioned            | Owner provides team ID before Phase 7                          |

---

## 13 / Git workflow

- Branch per phase/task: `claude/<phase>-<short-name>` or `feat/<id>-<name>`. Never commit directly to `main`.
- Commit messages: `P3-04: implement match-distance ranking` (imperative, task ID first).
- Small commits; build green at every commit.
- No push/PR/TestFlight without the owner asking.

---

## 14 / Deviations from `app.md`

| # | Deviation | Reason |
| - | --------- | ------ |
| D1 | Design phase (Phase 1) runs **before** the core engine, whereas `app.md` §09 starts with core + 8 × 50 example | Owner instruction: finalize design and frontend first. After Phase 1, build order follows `app.md` §09 |
| D2 | Build with Xcode 26 / iOS 26 SDK while keeping iOS 17 deployment target | App Store upload requirement since 2026-04-28 |
| D3 | Share uses `UIActivityViewController` with Save Image (`.saveToCameraRoll`) excluded, not `ShareLink` | Save Image needs a Photos usage string, which agents.md §3 forbids; `ShareLink` can't exclude it. ADR 0003 |
| D4 | Adds a workout **Live Activity** (Dynamic Island + Lock Screen) showing the current Deck set with one Next set button | Owner request 2026-12-21. Set-based, no timers, no permissions. ADR 0004, Apple_Guidelines.md §6A |
| D5 | Yard input accepts two decimals only when exact in ticks (multiples of 0.05 yd); others are rejected, not rounded | 0.01 yd = 2,743.2 ticks, so app.md §05's "two decimals" and "integer ticks" conflict for yards. ADR 0005 |
| D6 | "lap" is allowed in the hidden App Store keyword field, nowhere else | Owner request 2026-12-22: swimmers search for it. ADR 0006 |
| D7 | Swim and Share lead on Convert, the Live Activity waits for "Start workout", results lead with lengths in the pool's unit | Owner approved 2026-12-22 after a usability review. ADR 0007 |
| D8 | Text never says reps | Owner request 2026-12-23: the app gives sets and tracks no single repetition. ADR 0008 |
| D9 | "Keep 8 sets" and "Keep 400 m" replace Keep reps and Match distance; a walkthrough; no sample workout; Share without a question; one tap starts the workout | Owner request 2026-12-23 after using the app. ADR 0009 |
| D10 | A line of a workout is a "set", the Workout screen says "Add workouts" and "No workouts yet" | Owner request 2026-12-23. ADR 0010 |
| D11 | The shared picture names the website, and the app may ask for an App Store rating once per version | Owner request 2026-12-24, for 1.0.1. ADR 0012 |

---

## 15 / Open questions for the owner

1. **Design tool:** SVG/HTML mockups in-repo (recommended) or Figma?
2. **Apple Developer team:** team ID received 2026-12-22 (kept out of the repo). The first device build registered the identifiers and the App Group on 2026-12-22.
3. **Support + privacy pages:** where to host (e.g. GitHub Pages)? Needed before Phase 10.
4. **iPad:** ship iPhone-only (brief says iPhone) or allow iPhone app on iPad? (Recommend iPhone-only for v1.)
5. **Localization:** English only at launch, with locale-aware number parsing? (Recommend yes.)
6. ~~**Onboarding**~~ Approved 2026-12-22, with the recommended answers. It was: approve the plan in `design/onboarding/onboarding-plan.md` (no onboarding screens, four once-only hints, state in UserDefaults)? It lists 13 changes to design.md, strings.md and plan.md, plus 4 open questions.
