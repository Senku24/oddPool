# assets — context

**Purpose:** The website's stylesheet, the app screenshots, and two pictures drawn from the original vector art.
**Status:** in progress
**Owner phase:** P10-02 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| style.css | All styles and motion, light and dark, with colours from design/tokens. build.py adds the picker and lane rules at the end |
| shots/ | App screenshots as WebP |
| og-image.svg | Source of the share picture. Uses design/flip/flip-landing.svg |
| og-image.png | The share picture, 1200 × 630, rendered from the SVG in Chrome |
| icon-512.png | design/icon/icon-default-1024.svg rendered at 512 px, for the home screen icon and structured data |

## Rules for this folder
- Render the PNGs again when their SVG changes. Never edit them by hand.
- The site's SVG art is copied from `design/` at build time, not kept here.

## Depends on / used by
- Depends on: design/tokens, design/icon, design/flip
- Used by: site/build.py

## Related docs
- design.md §2 and §17
