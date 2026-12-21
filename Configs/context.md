# Configs — context

**Purpose:** xcconfig files for build settings and signing variables.
**Status:** not started
**Owner phase:** P2-05 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| (to create) Base.xcconfig | Shared settings |
| (to create) Debug.xcconfig / Release.xcconfig | Per-config settings |
| Local.xcconfig | Untracked: DEVELOPMENT_TEAM etc. |

## Rules for this folder
- Never commit team IDs, certificates or profiles; Local.xcconfig is git-ignored.

## Depends on / used by
- Depends on: —
- Used by: —

## Related docs
- plan.md §5
