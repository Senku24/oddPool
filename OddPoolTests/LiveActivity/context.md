# LiveActivity tests — context

**Purpose:** Tests for the Live Activity's content, and the fake host.
**Status:** in progress
**Owner phase:** P6 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| WorkoutActivityContentTests.swift | Content for each set, the last set and done; hidden set names |
| FakeActivityHost.swift | Records changes instead of calling ActivityKit; used by Deck tests |

## Rules for this folder
- Never start a real activity in a unit test.

## Depends on / used by
- Depends on: App/LiveActivity
- Used by: scripts/test-app.sh, OddPoolTests/Deck

## Related docs
- docs/decisions/0004
