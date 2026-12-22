# OddPool

Free, offline iPhone utility that adapts swim workouts to any pool length and shows which wall you finish at. Sunday-sports-comic style, mascot Flip, Home and Lock Screen widgets.

**Status:** Phases 0–8 done in code and Simulator: every screen, widgets and the Live Activity. Next: Phase 9 (accessibility and QA) and checks on a real iPhone.

## Start here

| Read | Why |
| ---- | --- |
| [`agents.md`](agents.md) | Rules for every agent and contributor. **Read first.** |
| [`app.md`](app.md) | Product brief — what we build (source of truth #1) |
| [`plan.md`](plan.md) | Development plan — phases, architecture, data, tests (source of truth #2) |
| [`design.md`](design.md) | Visual spec v1.0, approved 2026-12-21 |
| [`Apple_Guidelines.md`](Apple_Guidelines.md) | Apple App Review, HIG, widget and privacy rules we follow |
| [`toolkit.md`](toolkit.md) | Which skills, plugins, MCPs and agents to use for which task |

Every folder has a `context.md`. Read it before working in that folder.

## Folder structure

```
.
├── README.md               This file
├── context.md              Root context for AI agents
├── agents.md               Rules for all agents
├── app.md                  Product brief (source of truth)
├── plan.md                 Development plan (source of truth)
├── Apple_Guidelines.md     Apple compliance reference
├── toolkit.md              Skills / plugins / MCPs / agents and when to use them
├── design.md               Formal design spec (v1.0, approved)
├── OddPool.xcodeproj       Xcode project (shared scheme OddPool)
│
├── design/                 Phase 1 design work
│   ├── tokens/             Colors, type, spacing, contrast audit
│   ├── components/         Panel, StatTile, PoolChip, LaneView, …
│   ├── flip/               Mascot construction + poses
│   ├── icon/               App icon master + appearances
│   ├── screens/            Every screen and state
│   ├── widgets/            Widget families × rendering modes
│   ├── export/             Share PNG card
│   ├── motion/             Animation specs
│   ├── copy/               Strings, voice, VoiceOver labels
│   ├── store/              App Store screenshot frames
│   └── prototype/          Clickable HTML prototype
│
├── App/                    iOS app target (OddPool)
│   ├── Root/               @main, AppModel, TabView
│   ├── Features/           Convert, Pools, Saved, Deck, Share, Pace, Settings
│   ├── DesignSystem/       SwiftUI tokens, components, Flip, lane, motion
│   ├── Persistence/        JSON store actor, draft, widget snapshot writer
│   ├── Navigation/         Deep-link router (oddpool://)
│   └── Resources/          Assets, String Catalog, Info.plist, privacy manifest
├── OddPoolWidgets/         WidgetKit extension
├── Packages/
│   └── OddPoolCore/        Pure Swift domain + conversion engine (+ Tests)
├── OddPoolTests/           App unit tests
├── OddPoolUITests/         UI tests
├── site/                   Website draft (static)
├── Configs/                xcconfig files (signing values untracked)
├── scripts/                build / test / lint scripts
└── docs/
    ├── decisions/          ADRs (deviations and key decisions)
    ├── data/               Persisted data schema docs
    └── release/            Store metadata, privacy policy, support page
```

## Build

**Requirements:** macOS with Xcode 26 or later (this Mac has Xcode 27.2) and an iOS Simulator runtime. The deployment target is iOS 17. There are no third-party dependencies. Simulator setup: [`docs/ios-simulator.md`](docs/ios-simulator.md).

| Task | Command |
| ---- | ------- |
| Core engine tests | `scripts/test-core.sh` |
| App unit and UI tests | `scripts/test-app.sh` (or `scripts/test-app.sh "iPhone SE (3rd generation)"`) |
| Build (Debug / Release) | `scripts/build.sh` / `scripts/build.sh Release` |
| Lint (and format) | `scripts/lint.sh` (`scripts/lint.sh --fix`) |
| Open in Xcode | `open OddPool.xcodeproj` |

### Signing and App Group

- Simulator builds need no signing setup.
- For a device, copy `Configs/Local.xcconfig.example` to `Configs/Local.xcconfig` (git-ignored) and set `DEVELOPMENT_TEAM` to your team ID. Never commit it.
- Identifiers come from `Configs/Base.xcconfig`:
  - app: `in.paulnixon.oddpool`
  - widget: `in.paulnixon.oddpool.widgets`
  - App Group: `group.in.paulnixon.oddpool`
- If those identifiers are taken, override `ODDPOOL_BUNDLE_PREFIX` in `Local.xcconfig`.
- Register the App Group for both the app and the widget in the developer account before testing on a device.
