# design — context

**Purpose:** All Phase 1 design work: tokens, components, mascot, icon, screens, widgets, export card, motion, copy, store frames and the clickable prototype. Consolidated into root design.md at the end of Phase 1.
**Status:** stable — design.md v1.0 approved 2026-12-21 after rounds 1–10. Changes now go through the owner and design.md first.
**Owner phase:** P1 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| index.html | Review gallery: open in a browser to see every mockup |
| review-round-1.md | Round 1 scope, decisions to confirm, known gaps |
| review-round-2.md | Round 2: direction A (Comic Print) chosen; what changed |
| review-round-3.md | Round 3: Workout, Pools, edge states, three sizes; decisions to confirm |
| review-round-4.md | Round 4: Saved, pin, Deck, Summary, Pace, Settings, Share; decisions to confirm |
| review-round-5.md | Round 5: widgets, icon, launch, large text; Phase 1 status and what is left |
| review-rounds-6-8.md | Rounds 6–8: motion, copy deck, sizes, states, accessibility passes, store frames, prototype; status |
| review-round-9.md | Round 9: Live Activity, usable prototype, lane label fix, design-council and council findings |
| review-round-10.md | Round 10: fixes for the round-9 findings; what is still open |
| onboarding/ | First-run onboarding plan (proposal awaiting owner approval) |
| tools/ | Python generator (build_mockups.py + modules): every SVG and index.html from one token set |
| tokens/ | tokens.json, tokens-sheet.svg, contrast.md |
| components/ | components-sheet.svg |
| flip/ | Mascot sheet + one SVG per pose |
| icon/ | App icon masters (default, dark, tinted) and sheet |
| screens/ | Every screen and state, launch screen and large-text layouts |
| widgets/ | Widget families, rendering modes, Home and Lock Screen context |
| export/ | Share PNG card pages (1-page sample, 2-page long workout) |
| motion/ | Motion tokens, spec sheet, lane and stamp storyboards |
| copy/ | Copy deck: voice, strings, errors, VoiceOver labels |
| store/ | App Store screenshot frames (layout, stand-in screens) |
| live-activity/ | Workout Live Activity: Dynamic Island, expanded, Lock Screen, notch iPhone, storyboard (ADR 0004) |
| prototype/ | Clickable HTML prototype of the whole app, with a Live Activity simulation |

## Rules for this folder
- Design system = app.md §06 tokens plus the five additions approved in design.md §2.2, styled as direction A "Comic Print". Not the kshv-taste house style.
- `design.md` (root) is the spec. These files are its sources; change both together.
- SVGs and index.html are **generated**: edit design/tools/ and re-run build_mockups.py; never hand-edit generated files.
- Original vector art only. No stock, emoji stand-ins or AI raster art as final assets.
- Design at real point sizes: 375×667, 393×852, 440×956. Light + dark for every screen.
- Use only token names from tokens/ — no ad-hoc colours.
- Once design.md v1.0 is approved, changes go through the owner and design.md first.

## Depends on / used by
- Depends on: app.md §03–07, plan.md §4
- Used by: App/DesignSystem, OddPoolWidgets, design.md

## Related docs
- plan.md §4, toolkit.md §1–2, Apple_Guidelines.md §5–6
