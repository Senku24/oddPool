# 0011 — The website counts visits

**Date:** 2026-12-23
**Status:** accepted (owner request; the owner turned Web Analytics on in Vercel).

## Context
The website had no script at all, and its privacy page said so. The owner wants to see how many people visit.

## Decision
- Every page loads one script, Vercel Web Analytics, from our own address (`/_vercel/insights/script.js`). It sets no cookies. No custom events.
- The privacy page says what is counted, how visitors are told apart, why, and how to avoid it. Its source is Vercel's own [privacy page](https://vercel.com/docs/analytics/privacy-policy), read on 2026-12-23.
- `scripts/check-site.py` allows this script, once per page, and no other.
- **The app is not touched.** It still has no analytics and makes no network calls (agents.md §3), so the App Store label stays Data Not Collected.

## Consequences
- The pages still work with JavaScript off.
- Anything more than page views, such as custom events or another tool, needs a new decision and a new privacy text first.
