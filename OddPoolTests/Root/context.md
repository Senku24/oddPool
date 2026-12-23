# Root tests — context

**Purpose:** Tests for `AppModel`: the empty start and walkthrough, saving, pinning, undo, write failures, pools, links and opening Deck.
**Status:** in progress
**Owner phase:** P5–P7 (see plan.md)

## Contents
| Path | What it is |
| ---- | ---------- |
| `AppFixtures.swift` | Builds an app model on fakes |
| `HintFixtures.swift` | Hint storage of its own for a test |
| `AppLinkTests.swift` | What each link opens, and links that lead nowhere |
| `AppModelTests.swift` | Runs the app model against `FakeStore` with a fixed clock |
| `RatingPromptTests.swift` | When a rating may be asked for: a later day, once per version, and erased |

## Rules for this folder
- Inject the store, haptics and clock; never touch real files.

## Depends on / used by
- Depends on: `App/Root`, `OddPoolTests/Persistence/FakeStore.swift`
- Used by: `scripts/test-app.sh`

## Related docs
- plan.md §8.3, design.md §8
