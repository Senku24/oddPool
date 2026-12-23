# OddPool

A free, offline iPhone app that turns a swim workout written for one pool into whole lengths of the pool you have, and tells you which wall you finish at.

> The plan says 8 × 50 m. Your pool is 20 m, so every 50 ends mid-pool. OddPool gives you two ways to swim it: **8 × 40 m** (keep your 8 sets, 80 m less) or **10 × 40 m** (keep your 400 m).

Website: [oddpool.paulnixon.in](https://oddpool.paulnixon.in) · [Privacy](https://oddpool.paulnixon.in/privacy.html) · [Support](https://oddpool.paulnixon.in/support.html)

**Status:** version 1.0.0. Every screen, the widgets and the Live Activity are built and tested. It is not on the App Store yet. What is left is in [`plan.md`](plan.md), Phase 10.

## What it does

- **Convert:** one set or a whole workout, for any pool length in metres or yards. Every change to the number of sets, the distance or the rest is shown.
- **Start workout:** one part at a time in large type, with the lane drawn and the wall you finish at. It also shows on the Lock Screen and in the Dynamic Island.
- **Pace:** time per 100 and per length of your pool.
- **Save, pin and share:** saved plans, Home and Lock Screen widgets, a Live Activity, and a picture of the workout to send.
- **Private:** no accounts, ads, tracking or network calls, and no permissions asked. No third-party code.

OddPool converts distances. It does not coach or claim an equal training effect.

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
├── LICENSE                 MIT license (code and documents)
├── LICENSE-ARTWORK.md      Flip, the icon and the name: all rights reserved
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
│   ├── Features/           Convert, Pools, Saved, Deck, Share, Pace, Settings, Walkthrough
│   ├── DesignSystem/       SwiftUI tokens, components, Flip, lane, motion
│   ├── Persistence/        JSON store actor, draft, widget snapshot writer
│   ├── Navigation/         Deep-link router (oddpool://)
│   └── Resources/          Assets, String Catalog, Info.plist, privacy manifest
├── OddPoolWidgets/         WidgetKit extension
├── Packages/
│   └── OddPoolCore/        Pure Swift domain + conversion engine (+ Tests)
├── OddPoolTests/           App unit tests
├── OddPoolUITests/         Takes the App Store pictures
├── site/                   Website (static), live at oddpool.paulnixon.in
├── Configs/                xcconfig files (signing values untracked)
├── scripts/                build / test / lint scripts
└── docs/
    ├── decisions/          ADRs (deviations and key decisions)
    ├── data/               Persisted data schema docs
    └── release/            Store metadata, privacy check, website launch
```

## Build

**Requirements:** macOS with Xcode 26 or later (built with Xcode 27.2) and an iOS Simulator runtime. The deployment target is iOS 17. There are no third-party dependencies. Simulator setup: [`docs/ios-simulator.md`](docs/ios-simulator.md).

| Task | Command |
| ---- | ------- |
| Core engine tests | `scripts/test-core.sh` |
| Essential app tests | `scripts/test-app.sh` (one Simulator, low priority) |
| Build (Debug / Release) | `scripts/build.sh` / `scripts/build.sh Release` |
| Lint (and format) | `scripts/lint.sh` (`scripts/lint.sh --fix`) |
| Website | `python3 site/build.py --prelaunch`, then `python3 scripts/check-site.py --prelaunch` |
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
- To run on your iPhone, turn on Developer Mode (Settings, Privacy & Security), connect it by cable, and choose it in Xcode.

## License

Copyright 2026 Nixon Paul.

- **Code and documents:** [MIT](LICENSE).
- **Flip, the app icon and the OddPool name:** [all rights reserved](LICENSE-ARTWORK.md). Replace them before you publish your own version.
