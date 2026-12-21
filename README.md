# OddPool

Free, offline iPhone utility that adapts swim workouts to any pool length and shows which wall you finish at. Sunday-sports-comic style, mascot Flip, Home and Lock Screen widgets.

**Status:** Phase 0 complete (planning). Phase 1 (design) next. No app code yet.

## Start here

| Read | Why |
| ---- | --- |
| [`agents.md`](agents.md) | Rules for every agent and contributor. **Read first.** |
| [`app.md`](app.md) | Product brief — what we build (source of truth #1) |
| [`plan.md`](plan.md) | Development plan — phases, architecture, data, tests (source of truth #2) |
| `design.md` | Visual spec — written and frozen at the end of Phase 1 |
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
├── design.md               (Phase 1) Formal design spec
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
├── Configs/                xcconfig files (signing values untracked)
├── scripts/                build / test / lint scripts
└── docs/
    ├── decisions/          ADRs (deviations and key decisions)
    ├── data/               Persisted data schema docs
    └── release/            Store metadata, privacy policy, support page
```

## Build (from Phase 2)

Requirements: macOS with **Xcode 26+** (iOS 26 SDK — App Store upload requirement), deployment target iOS 17. No third-party dependencies.

Commands will be documented here in P2-09 (`scripts/test-core.sh`, `scripts/test-app.sh`, `scripts/build.sh`).
