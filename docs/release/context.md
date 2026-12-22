# docs/release — context

**Purpose:** App Store release material: metadata copy, search plan, review notes, screenshot captions. The support and privacy pages are in `site/`.
**Status:** in progress (P10-02 and P10-03 drafted 2026-12-22; waiting for the owner's OK to publish the site, and the App Store link)
**Owner phase:** P10 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| store-metadata.md | App Store name, subtitle, promotional text, description, category, captions, and hidden keywords for five store languages. Its `store` blocks are counted by scripts/check-site.py |
| privacy-check.md | The privacy policy checked against Apple's pages clause by clause, what the code confirms, and what is still open |
| website-launch.md | The website's address, and who does what to put it live |
| seo-aeo.md | How people find OddPool in web search, AI assistants and the App Store: questions, checklist, order of work, measuring |

## Rules for this folder
- Never publish or upload without owner authorization.
- Keep claims factual — no training-intensity or health claims.
- Search volumes that were not verified are marked unknown. Never invent one.
- "Lap" only in `store keywords` blocks and notes about them, never in text people see.
- If the app stores, shows or sends anything new, update privacy-check.md and site/pages/privacy.html together.
- After editing store-metadata.md, run `python3 scripts/check-site.py`.

## Depends on / used by
- Depends on: design/store, site
- Used by: —

## Related docs
- Apple_Guidelines.md §3, plan.md Phase 10
