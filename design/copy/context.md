# design/copy — context

**Purpose:** Copy deck: every user-facing string, VoiceOver labels, error messages, voice rules (brief, friendly, no jokes in errors).
**Status:** in progress (round 6)
**Owner phase:** P1-10 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| strings.md | Copy deck: voice, plurals, every screen's strings by key, errors, VoiceOver labels (hand-written) |

## Rules for this folder
- Use 'length', never 'lap'.
- Walls are 'Start' and 'Far'.
- Keys here become Localizable.xcstrings keys; change a string here first, then in mockups.
- app.md wording wins: e.g. "2 extra reps", "2 extra rest breaks".

## Depends on / used by
- Depends on: —
- Used by: App/Resources/Localizable.xcstrings

## Related docs
- app.md §06 Voice
