# OddPoolTests — context

**Purpose:** App-level unit tests: view models, persistence store (temp directories), hints, widget sync, links.
**Status:** in progress
**Owner phase:** P4+ (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| DesignSystem/ | Lane, motion and SVG parser tests |
| Convert/ | Quick and Workout tests |
| Persistence/ | Store, draft and date tests; the fake store |
| Pools/ | Custom pool form tests |
| Root/ | App model, link and overview tests; the shared `AppFixtures` |
| Hints/ | Once-only hint rules |
| Pace/ | Pace input and text |
| Settings/ | Stored switches, Reset sample, Erase all data |
| Widget/ | Snapshot writer, widget sync and small widget layout |
| Deck/, Share/, LiveActivity/ | Phase 6 tests; the fake activity host |
| AppConfigurationTests.swift | Swift Testing: URL scheme, encryption flag, no permissions, no background modes |

## Rules for this folder
- Inject fakes for store/clock/haptics/widget reloader.

## Depends on / used by
- Depends on: —
- Used by: —

## Related docs
- plan.md §10
