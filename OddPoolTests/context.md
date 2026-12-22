# OddPoolTests — context

**Purpose:** The essential app tests: saved data, undo, the main path through a workout, links and the shared picture.
**Status:** in progress
**Owner phase:** P4+ (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| Convert/ | The demo from app.md §03, mode switch, pool, changes disclosed |
| Persistence/ | Store tests; the fake store |
| Root/ | App model, link and overview tests; the shared `AppFixtures` |
| Widget/ | The fake widget writer |
| Deck/, Share/, LiveActivity/ | Moving through a workout, the picture; the fake activity host |
| AppConfigurationTests.swift | Swift Testing: URL scheme, encryption flag, no permissions, no background modes |

## Rules for this folder
- **Keep it small** (owner, 2026-12-23: long runs crashed the Mac). Add a test for lost data, wrong numbers or a broken main path, or when the owner asks; not for wording, layout or animation.
- Inject fakes for store/clock/haptics/widget reloader.

## Depends on / used by
- Depends on: —
- Used by: —

## Related docs
- plan.md §10
