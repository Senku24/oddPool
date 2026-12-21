# Configs — context

**Purpose:** xcconfig files for build settings and signing variables.
**Status:** stable
**Owner phase:** P2-05 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| Base.xcconfig | Shared settings: iOS 17, iPhone only, Swift 6 strict concurrency, identifiers, includes Local.xcconfig last |
| Debug.xcconfig / Release.xcconfig | Per-configuration settings; Release treats warnings as errors |
| Local.xcconfig.example | Template for the untracked Local.xcconfig (DEVELOPMENT_TEAM, optional bundle prefix) |
| OddPool.entitlements / OddPoolWidgets.entitlements | App Group `$(ODDPOOL_APP_GROUP)` for app and widget |
| Local.xcconfig | Untracked, set on the owner's Mac 2026-12-22: DEVELOPMENT_TEAM |

## Rules for this folder
- Never commit team IDs, certificates or profiles; Local.xcconfig is git-ignored.

## Depends on / used by
- Depends on: —
- Used by: —

## Related docs
- plan.md §5
