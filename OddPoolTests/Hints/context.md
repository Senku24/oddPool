# Hints tests — context

**Purpose:** Tests for the four once-only hints.
**Status:** in progress
**Owner phase:** P7, onboarding (see plan.md)

## Contents
| Path | What it is |
| ---- | ---------- |
| `HintCoordinatorTests.swift` | What is stored, replay, erase |
| `AppHintTests.swift` | When each hint is due and what retires it |
| `HintFixtures.swift` | A clean `UserDefaults` suite |

## Rules for this folder
- Inject fakes; use a `UserDefaults` suite or temporary folder of its own.

## Depends on / used by
- Depends on: `App/Root`, `OddPoolTests/Root/AppFixtures.swift`
- Used by: `scripts/test-app.sh`

## Related docs
- design/onboarding/onboarding-plan.md §4–5
