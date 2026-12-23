# design/copy — context

**Purpose:** Copy deck: every user-facing string, VoiceOver labels, error messages, voice rules (brief, friendly, no jokes in errors).
**Status:** matches the app (P10-13)
**Owner phase:** P1-10 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| strings.md | Voice and vocabulary (hand-written), then every text by key (written by scripts/copy-deck.py) |

## Rules for this folder
- Use 'length', never 'lap'.
- Walls are 'Start' and 'Far'.
- "Set" follows ADR 0010, and the names of the choices follow ADR 0009.
- Change a text in the String Catalog, then run `python3 scripts/copy-deck.py`. Never edit the tables by hand.

## Depends on / used by
- Depends on: App/Resources and OddPoolWidgets String Catalogs, scripts/copy-deck.py
- Used by: everyone who writes a text

## Related docs
- app.md §06 Voice
