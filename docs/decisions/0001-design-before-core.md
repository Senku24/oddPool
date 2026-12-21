# 0001 — Design phase precedes core engine

- **Status:** Accepted (pending owner review of plan.md)
- **Date:** 2026-12-21

## Context
`app.md` §09 orders the build as core engine + 8 × 50 example first. The owner asked that all design screens and frontend design be created and finalized before any code is written.

## Decision
Insert Phase 1 (Design) before project setup and the core engine. After `design.md` v1.0 is approved, development follows the `app.md` §09 order (core → signature flow → editor/persistence → deck/export → widgets → pace/settings → polish).

## Consequences
- No production Swift code until design approval.
- The design prototype may hard-code fixture values; real solver output arrives in Phase 3–4.
- Logged as deviation D1 in `plan.md` §14.
