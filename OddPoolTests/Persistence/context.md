# Persistence tests — context

**Purpose:** Tests for the saved library, the draft file, Deck positions and the dates shown in Saved.
**Status:** in progress
**Owner phase:** P5–P6 (see plan.md)

## Contents
| Path | What it is |
| ---- | ---------- |
| `LibraryStoreTests.swift` | Round trips, damaged and newer files, recovery, blocked writes |
| `FakeStore.swift` | In-memory `PlanStoring` whose writes can fail; used by `Root` tests |
| `PlanSpeechTests.swift` | What VoiceOver says for a saved plan |
| `SavedDateTests.swift` | Today, Yesterday, weekday and date wording |

## Rules for this folder
- File tests write only to their own temporary directory.

## Depends on / used by
- Depends on: `App/Persistence`, `App/Features/Saved`
- Used by: `scripts/test-app.sh`

## Related docs
- plan.md §8, docs/data/schema.md
