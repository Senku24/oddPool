# docs/release — context

**Purpose:** App Store release material: metadata copy, search plan, App Store Connect answers, review notes, screenshots and the swimmer test. The support and privacy pages are in `site/`.
**Status:** everything is prepared (2026-12-22); waiting for the owner's checks, the app record and the go-ahead to upload
**Owner phase:** P10 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| app-store-connect.md | **Start here.** The steps to the App Store, and every answer to enter: privacy, medical device, trader status, age rating, accessibility labels, checks before the upload |
| swimmer-test.md | The five-swimmer test: script, right answers, results sheet |
| screenshots/ | The ten App Store screenshots |
| store-metadata.md | App Store name, subtitle, promotional text, description, category, captions, review notes, and hidden keywords for five store languages. Its `store` blocks are counted by scripts/check-site.py |
| privacy-check.md | The privacy policy checked against Apple's pages clause by clause, what the code confirms, and what is still open |
| website-launch.md | The website's address, and who does what to put it live |
| seo-aeo.md | How people find OddPool in web search, AI assistants and the App Store: questions, checklist, order of work, measuring |
| marketing-plan.md | How to get users, free options first: every option ranked, dates to April 2027, drafts, what to measure, owner decisions. A plan only; nothing is sent |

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
