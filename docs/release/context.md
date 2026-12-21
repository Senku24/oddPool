# docs/release — context

**Purpose:** App Store release material: metadata copy, search plan, review notes, screenshot captions. The support and privacy pages are in `site/`.
**Status:** in progress (P10-02 and P10-03 drafted 2026-12-22, awaiting the owner)
**Owner phase:** P10 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| store-metadata.md | App Store name, subtitle, promotional text, keywords, description, category, captions and keyword table. Its `store` blocks are counted by scripts/check-site.py |
| seo-aeo.md | How people find OddPool in web search, AI assistants and the App Store: questions, checklist, order of work, measuring |

## Rules for this folder
- Never publish or upload without owner authorization.
- Keep claims factual — no training-intensity or health claims.
- Search volumes that were not verified are marked unknown. Never invent one.
- After editing store-metadata.md, run `python3 scripts/check-site.py`.

## Depends on / used by
- Depends on: design/store, site
- Used by: —

## Related docs
- Apple_Guidelines.md §3, plan.md Phase 10
