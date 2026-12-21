# design/tools — context

**Purpose:** Scripts that generate the Phase 1 design artefacts so every mockup shares one exact token set.
**Status:** in progress
**Owner phase:** P1 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| build_mockups.py | Entry point: writes every SVG plus tokens.json, contrast.md and design/index.html (gallery built from the same list) |
| kit.py | Tokens (BRAND, EXTRA, THEMES, SPACE, TYPE), drawing primitives, Flip art, halftone background, `Device` sizes (375/393/440 and 852 landscape), `use_device()`, `svg_body()`; `flip()` takes a `lens` colour, and draws pose extras in Paper on dark; `use_a11y()` draws Increase Contrast / Differentiate Without Color passes |
| chrome.py | Native system chrome, device-aware: `layout()`, status bar, toolbar, large-title nav, tab bar, sheet, alert/dialog, context menu, segmented control, toast, keyboard, scroll-edge fade |
| parts.py | Comic content parts: hero numbers with change marks, lane route (incl. starting at Far; Start/Far labels sit in their own strip under the walls), square panel, field, error line, callout, toggle row, summary panel, wrapping badges, small widget preview |
| convert.py | Convert tab, Quick mode: first-minute screens (any device) and §05 edge states |
| workout.py | Convert tab, Workout mode: sample fixture, expanded set, set error, delete + undo, confirm, empty, summary states sheet |
| pools.py | Pools sheet: presets + saved pools, custom pool (33.3 / 33,3 / invalid) |
| sheets.py | Token, Flip and component reference sheets; contrast audit; tokens.json |
| saved.py | Saved tab: empty, list, menu, rename, delete, copy for another pool, recovery, deep-link fallback |
| deck.py | Deck cards (portrait, 375, landscape, resume) and the post-deck Summary |
| pace.py | Pace tab: empty, valid, invalid |
| settings.py | Settings sheet and erase confirmation |
| share.py | Export card (paginated), share preview, system share sheet, pin flow (replace confirmation, done sheet) |
| widgets.py | Widget families and rendering modes, reference sheet, Home Screen and Lock Screen context |
| icon.py | App icon art and masters (default, dark, tinted), icon sheet |
| motion.py | Motion tokens (motion.json), spec sheet, lane and stamp storyboards |
| states.py | Round 7 states: Workout one set, reorder, per-set override; Pools named pool and delete |
| store.py | App Store frames: caption + phone with a nested screen, review sheet |
| prototype.py | Builds design/prototype/index.html: inlines prototype_app.css and prototype_app.js, adds Flip symbols from kit.flip |
| prototype_app.css | Prototype styles (tokens mirror kit.py) |
| prototype_app.js | Prototype app: app.md §05 solver in integer ticks with a fixture self-check, every tab, sheet and Deck, and the Live Activity simulation |
| live.py | Workout Live Activity (ADR 0004): compact, minimal, limited, expanded and Lock Screen views, reference sheet, next-set storyboard, Lock and Home Screen phones |
| ax.py | Launch screen and accessibility XL (AX3) layouts for Convert, Deck and Saved |

## Rules for this folder
- Python 3 standard library only. Run from repo root: `python3 -I design/tools/build_mockups.py`.
- Tokens live in kit.py (BRAND, EXTRA, THEMES, SPACE, TYPE); tokens.json is derived from them.
- Layout values that vary by phone come from `chrome.layout()`; never hard-code a 393-only position.
- Run with `-I`; build_mockups.py adds its own folder to sys.path. Delete `__pycache__/` after runs (it is git-ignored).
- `tw()` text widths are calibrated to SF Pro Rounded in the browser; re-calibrate if labels collide.
- Design tooling only: never shipped in the app.

## Depends on / used by
- Depends on: app.md §06
- Used by: design/tokens, design/flip, design/components, design/screens

## Related docs
- design/review-round-1.md, review-round-3.md, review-round-4.md, review-round-5.md, review-round-9.md
- docs/decisions/0004-workout-live-activity.md, Apple_Guidelines.md §6A
