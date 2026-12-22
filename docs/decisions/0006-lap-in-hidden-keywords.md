# 0006 — "lap" in the hidden App Store keyword field

**Date:** 2026-12-22
**Status:** accepted (owner)

## Context
app.md §05 and agents.md §3 ban the word "lap", because swimmers use it for one length and for two. But many of them type it when they search the App Store.

## Decision
"lap" may appear in the App Store Connect keyword field, which nobody sees, in every language's field. It stays banned everywhere a person can read it: the app, widgets, website, store name, subtitle, description and screenshots.

## Consequences
- `scripts/check-site.py` allows it only in `store keywords*` blocks and fails anywhere else.
- Hidden keywords never go on the website: search engines treat that as spam (`docs/release/seo-aeo.md`).
