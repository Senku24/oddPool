# App/Root — context

**Purpose:** App entry point (@main), AppModel (shared observable state), root TabView (Convert, Saved, Pace) and Settings toolbar button.
**Status:** not started
**Owner phase:** P2/P4 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| OddPoolApp.swift | `@main` app entry |
| RootView.swift | Native TabView: Convert, Saved, Pace; Settings sheet |
| PlaceholderScreen.swift | Phase 2 stand-in for each tab (removed as features land) |
| SettingsPlaceholderView.swift | Phase 2 stand-in for Settings (replaced in P8-02) |

## Rules for this folder
- Keep thin: composition and wiring only, no feature logic.

## Depends on / used by
- Depends on: Features, Persistence, Navigation
- Used by: —

## Related docs
- plan.md §6.3
