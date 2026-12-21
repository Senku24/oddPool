# App (iOS app target: OddPool) — context

**Purpose:** Source for the iPhone app target. SwiftUI + Observation, iOS 17+, built with Xcode 26 / iOS 26 SDK.
**Status:** not started
**Owner phase:** P2+ (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| Root/ | @main entry, AppModel, root TabView |
| Features/ | One folder per feature |
| DesignSystem/ | Tokens, components, Flip, lane, motion policy |
| Persistence/ | JSON store actor, draft, widget snapshot writer |
| Navigation/ | Deep-link router |
| Resources/ | Assets, String Catalog, privacy manifest, Info.plist |

## Rules for this folder
- No production code before design.md is approved (agents.md §4).
- Features never import each other.
- No literals bypassing DesignSystem tokens.

## Depends on / used by
- Depends on: Packages/OddPoolCore
- Used by: —

## Related docs
- plan.md §6, agents.md §5–6
