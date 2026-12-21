# App (iOS app target: OddPool) — context

**Purpose:** Source for the iPhone app target. SwiftUI + Observation, iOS 17+, built with Xcode 26 / iOS 26 SDK.
**Status:** in progress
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
| Navigation/ | `oddpool://` links |
| LiveActivity/ | Workout Live Activity: content, host and Next set button |
| Resources/ | Assets, String Catalog, privacy manifest, Info.plist |

## Rules for this folder
- design.md v1.0 is approved (2026-12-21); production code follows plan.md phase order.
- The Xcode project uses folder-synchronized groups: every file here joins the OddPool target automatically. **context.md files must be listed as membership exceptions** in `OddPool.xcodeproj` (target → folder → exceptions), or they are copied as resources and the build fails. Add the exception in the same commit as a new folder.
- Features never import each other.
- No literals bypassing DesignSystem tokens.

## Depends on / used by
- Depends on: Packages/OddPoolCore
- Used by: —

## Related docs
- plan.md §6, agents.md §5–6
