# Walkthrough — context

**Purpose:** the four first-time steps that explain the app: enter your sets, pick your pool, choose what to keep, start the workout.
**Status:** stable
**Owner phase:** P10 (see plan.md, P10-13)

## Contents
| Path | What it is |
| ---- | ---------- |
| `WalkthroughStep.swift` | The four steps and their text keys |
| `WalkthroughScreen.swift` | Progress, Back, Skip, the step, and Next (or "Enter my sets") |
| `WalkthroughPicture.swift` | The picture of each step, drawn with the app's own parts and one fixed example |

## Rules for this folder
- It saves, converts and changes nothing. The example (8 × 50 m in a 20 m pool) lives only in the pictures.
- Skip is always on screen. Every fact in a picture is also in the step's text, because VoiceOver skips the pictures.
- When it shows is decided in `App/Root/AppModel+Hints.swift`, not here.

## Depends on / used by
- Depends on: `App/DesignSystem`, `OddPoolCore`.
- Used by: `App/Root/RootView.swift`.

## Related docs
- plan.md §9 (P10-13), design.md §8, docs/decisions/0009
