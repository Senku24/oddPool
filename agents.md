# agents.md — Rules for every agent working on OddPool

> Read this file **completely** before doing anything in this repository. These rules apply to every AI agent (Claude, Codex, Cursor, Copilot, subagents) and to human contributors.

---

## 1 / Mandatory reading order

1. **`agents.md`** (this file) — rules.
2. **`app.md`** — product brief. Source of truth for *what* we build.
3. **`plan.md`** — development plan. Source of truth for *how* and *in what order*.
4. **`design.md`** — visual spec (exists after Phase 1). Source of truth for *how it looks and moves*.
5. **`Apple_Guidelines.md`** — Apple platform and App Store rules we must follow.
6. **`toolkit.md`** — which skills, plugins, MCPs and agents to use for which task.
7. **`context.md` of every folder you enter** — before reading or editing any file in that folder.

Do not skip steps because a task "looks small".

### Source-of-truth hierarchy

`app.md` > `plan.md` > `design.md` > `docs/decisions/*` > folder `context.md` > code comments.
If two sources conflict, follow the higher one and **report the conflict** to the owner. Never invent facts that are not in these documents; if something is missing, ask or record an assumption in `docs/decisions/`.

---

## 2 / The `context.md` rule (strict)

Every folder in this repository has a `context.md`. It is the AI-readable map of that folder.

1. **Read first.** Before opening, searching or editing files inside a folder, read that folder's `context.md` (and its parents' if you have not yet).
2. **Keep it true.** If your change adds, removes, renames or changes the responsibility of a file in a folder, update that folder's `context.md` **in the same commit**.
3. **New folder ⇒ new `context.md`.** No folder may exist without one. Use the template below.
4. **Short and factual.** It describes what *is*, not wishes. Plans go in `plan.md`.
5. Excluded: `.git/`, Xcode-generated bundles (`*.xcodeproj/`, `*.xcassets/` internals, `DerivedData/`, `.build/`, `.swiftpm/`). Their parent folder's `context.md` explains them instead.

### `context.md` template

```markdown
# <Folder name> — context

**Purpose:** one or two sentences.
**Status:** not started | in progress | stable
**Owner phase:** P<n> (see plan.md)

## Contents
| Path | What it is |
| ---- | ---------- |

## Rules for this folder
- …

## Depends on / used by
- Depends on: …
- Used by: …

## Related docs
- plan.md §…, design.md §…, app.md §…
```

---

## 3 / Project non-negotiables

Breaking any of these is a blocking defect.

- **Free and offline.** No subscriptions, IAP, ads, login, accounts, servers, network calls, analytics or crash-reporting SDKs.
- **No third-party dependencies.** Apple frameworks only. No SPM/CocoaPods/Carthage packages.
- **No permissions** for HealthKit, camera, location, Photos, contacts, microphone, tracking or notifications.
- **No exercise prescription** or claims about equivalent training intensity. We convert distances; we do not coach.
- **Exact math.** Distances are integer ticks (`Int64`, checked arithmetic). Never `Double`/`Float` for distance math. Never compute from formatted strings.
- **No silent behavior.** Never clamp invalid input, overwrite a saved plan, or lose data silently. Every change to reps, distance per rep or aggregate rest is disclosed.
- **Vocabulary.** "Length" = one wall-to-wall crossing. Never use "lap", except in the hidden App Store keyword field (ADR 0006). Walls are "Start" and "Far". "Set" = one line of a workout, and in Quick each of the 8 in 8 × 50 m; inside a workout a changed count is written "8 × → 10 ×". Never "part", "rep" or "swim count" for these in text a person reads or hears (ADR 0010).
- **Accessibility is a feature,** not polish: VoiceOver, Dynamic Type, Reduce Motion, Differentiate Without Color, Increase Contrast, 44 pt minimum targets (56 pt in Deck), 4.5:1 body contrast.
- **No publishing.** Never upload to App Store Connect, send TestFlight invites, publish the website, or open PRs unless the owner explicitly asks in that conversation. Pushing your branch and merging finished work to `main` is allowed (§11).

---

## 4 / Phase gate

Work follows the phases in `plan.md` §2. **Do not write production Swift code before the owner approves `design.md` (end of Phase 1).** During Phase 1 only design assets, mockups, prototypes and docs are produced. If a task seems to need work from a later phase, stop and ask.

---

## 5 / Architecture rules

- **`OddPoolCore`** (Swift package) imports **Foundation only**: pure, deterministic, value types, typed errors, no I/O, no UI.
- **Features never import each other.** Shared UI → `App/DesignSystem`. Shared state → `AppModel` in `App/Root`.
- **Widget extension** imports only `OddPoolCore` and files explicitly marked extension-safe.
- **The app is the only writer** of persisted data. The widget only reads the App Group snapshot.
- **State:** SwiftUI + Observation (`@Observable`), view models are `@MainActor final class`. No Combine for new code unless required by an API.
- **Persistence:** one serialized `actor`, atomic writes, versioned `Codable` JSON. See `plan.md` §8 and `docs/data/schema.md`.
- **Dependency injection** through initializers (store, clock, haptics, widget reloader). No singletons except Apple's (`WidgetCenter.shared` wrapped behind a protocol).
- **Design tokens only.** Colors, fonts, spacing, radii, shadows and durations come from `DesignSystem`. No literal hex values or magic numbers in feature code.

---

## 6 / Clean code standards (Swift)

- Swift 6 language mode, strict concurrency checking **complete**. Zero warnings.
- Names say what things are: `ConvertedSet`, `finishWall`, `lengthsPerRep`. No abbreviations except `id`, `URL`.
- One primary type per file; file name = type name. Keep files under ~300 lines; split views into subviews.
- Functions do one thing; prefer < 40 lines. Early `guard` returns over nested `if`.
- **No force unwraps (`!`), `try!` or `fatalError`** in shipping code paths. Tests may use `#require`.
- Prefer `let`, value types and `private`/`fileprivate`. Make types `final` unless designed for inheritance.
- Errors are typed enums conforming to `Error, Equatable`. UI maps errors to copy in one place.
- Public/internal APIs in `OddPoolCore` get `///` doc comments (what, units, throws).
- Comments explain *why*, not *what*. No commented-out code. No `TODO` without a task ID (`// TODO(P5-03): …`).
- User-visible strings go through String Catalogs (`Localizable.xcstrings`), never hard-coded in views.
- Formatting via `swift format` (bundled with the toolchain) using the repo config. Run `scripts/lint.sh` before committing.

---

## 7 / Testing rules

- Core logic is **test-first**: add the fixture/property, watch it fail, implement.
- All `app.md` §05 acceptance fixtures must stay green. Never edit an expected value to make a test pass without owner approval.
- A fixed bug that lost data, gave a wrong number or broke the main path gets a regression test.
- Commands: `scripts/test-core.sh` (`swift test` in `Packages/OddPoolCore`) and `scripts/test-app.sh` (the essential app tests, one Simulator).
- **Keep test runs light** (owner, 2026-12-23): few tests, one Simulator, no interface test runs, no parallel builds. Add a test when a real need shows up, not for coverage. A bug in wording or layout is checked by looking, not by a new test.
- When reporting, list the commands you ran and their real outcomes. Say plainly what you could not verify. **Never claim device validation from previews or Simulator.**

---

## 8 / Data rules ("database")

- Schema changes require: bumped `schemaVersion`, a migration, a migration test, and an updated `docs/data/schema.md` — all in one commit.
- Decode failure ⇒ preserve original bytes, show recovery. Write failure ⇒ keep data in memory, offer retry.
- Never store or export private pool names or notes in widgets or share images unless the user opts in.

---

## 9 / Design rules

- Follow `design.md` exactly. Changes to visual design go through the owner and update `design.md` first.
- All illustration is **original vector art** (Flip, icon, lane). No stock art, no emoji stand-ins, no AI-generated raster art committed as final assets.
- Keep text level even when decorative frames tilt. Numeric surfaces stay clean (no halftone behind numbers).
- Every animation has a Reduce-Motion fallback and is cancelled when inputs change. No endless loops, flashing or haptics per keystroke.
- System chrome (tab bar, navigation bars, sheets) stays native so iOS 26 Liquid Glass behaves correctly; comic style lives inside content.

---

## 10 / Apple compliance

Follow `Apple_Guidelines.md`. Before any change that touches permissions, storage APIs, widgets, deep links, sharing, app metadata or the privacy manifest, re-read the relevant section and update its checklist if needed.

---

## 11 / Git and change management

- Work on a branch; never commit directly to `main`.
- **Several sessions work here at once** (owner, 2026-12-24). `origin/main` is the one latest version. Each session has its own worktree and branch, and never edits another session's.
  - Before you start, and again before you push: commit your work, `git fetch origin`, `git merge origin/main`. Fix conflicts by keeping both sides' intent.
  - When a piece of work is finished and its checks pass: push your branch, then `git push origin HEAD:main`. That only fast-forwards. If it is refused, fetch and merge again. Never force-push.
  - Unfinished work stays on the branch.
- Commit message: `<TaskID>: <imperative summary>` e.g. `P3-04: add match-distance ranking`. End with the attribution line your harness requires.
- Keep every commit building and tests green.
- Never commit secrets, signing certificates, provisioning profiles, team IDs or `.env` files. Signing values live in untracked `Configs/Local.xcconfig`.
- Record any decision that deviates from `app.md` or `plan.md` as an ADR in `docs/decisions/NNNN-title.md` and add it to `plan.md` §14.
- Update `plan.md` task status when you finish a task.

---

## 12 / How to finish a task

Before saying a task is done:

1. Build succeeds; relevant tests run and pass (state the commands).
2. Folder `context.md` files are updated for every folder you touched.
3. `plan.md` / `design.md` / `docs/` updated if behavior or structure changed.
4. Accessibility and Reduce-Motion paths considered for UI changes.
5. No new warnings, force unwraps, literals bypassing tokens, or dependencies.
6. Summarize: what changed, what was verified, what was not verified, open questions.

---

## 13 / Use the toolkit

- Before starting a task, look up its category in `toolkit.md` §0 and invoke the listed skill(s) first (e.g. `kshv-taste:kshv-taste` for design, `swiftui-expert-skill` for SwiftUI, `superpowers:test-driven-development` for core logic, a council for hard decisions).
- Skills give method; `app.md`, `plan.md` and this file give the rules. When a skill's default (web, React, servers, game engines) conflicts with OddPool, follow OddPool.
- Do not install new plugins/MCPs without owner approval. When the toolkit changes, update `toolkit.md` in the same commit.

---

## 14 / When unsure

Stop and ask the owner rather than guessing when: a requirement is missing or contradictory, a change would alter math results, a new permission/capability seems needed, or anything would be published externally.
