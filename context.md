# OddPool (repository root) — context

**Purpose:** Root of the OddPool iPhone app repository: source-of-truth documents, design work, app/widget/package source, tests, configs and docs.
**Status:** in progress — Phase 0 (planning) and Phase 1 (design, design.md v1.0 approved 2026-12-21) complete; Phase 2 (project setup) done 2026-12-21: app and widget shells build and launch in the Simulator. Phase 3 (core engine) done 2026-12-21: OddPoolCore converts sets and workouts per app.md §05, 50 tests. Phases 4–6 (Convert, workouts and storage, Deck and sharing) done 2026-12-22. Phase 7 (widgets, links, first-run hints) done in code and Simulator 2026-12-22; Phase 8 (Pace, Settings) and Phase 9 (accessibility and QA) done 2026-12-22, with the hands-on iPhone checks open. Phase 10 (release) in progress: the website is live, and the first screen, words and flow were redone on 2026-12-23 after the owner's own test (ADR 0009).
**Owner phase:** all (see plan.md §2)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change at the root.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| README.md | What the app does, folder structure, how to build |
| LICENSE | MIT license for code and documents, chosen by the owner 2026-12-22 |
| LICENSE-ARTWORK.md | Flip, the app icon and the OddPool name are not under MIT: all rights reserved |
| agents.md | Mandatory rules for every agent |
| app.md | Product brief — source of truth #1 (do not edit without owner) |
| plan.md | Development plan — source of truth #2 |
| Apple_Guidelines.md | Apple App Review / HIG / widget / privacy rules |
| toolkit.md | Skills, plugins, MCPs and agents mapped to tasks and phases |
| design.md | Formal design spec v1.0, owner-approved 2026-12-21 — source of truth #3 |
| OddPool.xcodeproj | Xcode project: app, widget, unit and UI test targets, shared schemes `OddPool` and `OddPoolScreens` (store pictures only), local package OddPoolCore |
| .swift-format | swift-format configuration used by scripts/lint.sh |
| .gitignore | Ignores Xcode build output, local signing config, OS files |
| design/ | Phase 1 design assets and mockups |
| App/ | iOS app target source |
| OddPoolWidgets/ | WidgetKit extension source |
| Packages/OddPoolCore/ | Pure Swift domain + conversion engine |
| OddPoolTests/, OddPoolUITests/ | Essential app tests; the store picture taker |
| Configs/ | xcconfig build settings |
| scripts/ | build/test/lint scripts |
| docs/ | ADRs, data schema docs, release material |
| site/ | Website, live at oddpool.paulnixon.in: home, guides, support, privacy (static, built by site/build.py) |

## Rules for this folder
- Source-of-truth order: app.md > plan.md > design.md > docs/decisions > folder context.md.
- Keep only top-level truth documents and project files at the root; everything else goes in a folder.
- Every folder must contain a context.md (agents.md §2).

## Depends on / used by
- Depends on: —
- Used by: every agent and contributor

## Related docs
- agents.md, plan.md §2 (phases), README.md (folder tree)
