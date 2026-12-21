# design/screens — context

**Purpose:** Mockups for every screen and state in plan.md §4.3. One subfolder per screen once work starts (convert/, pools/, saved/, deck/, summary/, share/, pace/, settings/, pin/, deeplink-fallback/, launch/).
**Status:** in progress (round 5)
**Owner phase:** P1-06 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| convert/ | Convert tab, Quick mode: first minute (375/393/440) and §05 edge states |
| workout/ | Convert tab, Workout mode: sample workout, set states, one set, reorder, override, undo, confirm, empty |
| pools/ | Pools sheet: presets, saved pools, custom entry, named pool, delete, invalid length |
| saved/ | Saved tab, row actions, recovery, widget deep-link fallback |
| pin/ | Pin stamp and Add widget hint |
| deck/ | Deck cards: first, middle, last, resume, 375, landscape |
| summary/ | Post-deck summary |
| pace/ | Pace tab |
| settings/ | Settings sheet |
| share/ | Share preview and system share sheet |
| launch/ | Launch screen |
| large-text/ | Key screens at accessibility XL text |
| a11y/ | Increase Contrast and Differentiate Without Color passes of five key screens |

## Rules for this folder
- Each new subfolder gets its own context.md listing states covered.
- File naming: <screen>-<state>-<device>-<light|dark>.svg

## Depends on / used by
- Depends on: —
- Used by: App/Features/*

## Related docs
- plan.md §4.3, app.md §03–04
