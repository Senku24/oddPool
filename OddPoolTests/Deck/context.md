# Deck tests — context

**Purpose:** Tests for moving through a workout, resuming, and the words on cards and summary.
**Status:** in progress
**Owner phase:** P6 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| DeckModelTests.swift | Next, previous, done, resume, saved position, Lock Screen button, relaunch |
| DeckCopyTests.swift | Card and summary wording, visible and spoken |
| DeckFixtures.swift | Plans used by these tests |

## Rules for this folder
- Inject the fake store and activity host.

## Depends on / used by
- Depends on: App/Features/Deck, App/Root/DeckModel.swift
- Used by: scripts/test-app.sh

## Related docs
- app.md §04 Deck
