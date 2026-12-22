# docs — context

**Purpose:** Long-lived project documentation that is not a top-level source of truth: decisions (ADRs), data schema, release material.
**Status:** in progress
**Owner phase:** P0+ (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| decisions/ | Architecture/product decision records (ADRs) |
| data/ | Persisted data schema documentation |
| user-flow.md | How a swimmer moves through the whole app, from first launch to the pool |
| red-team.md | What was attacked on 2026-12-23, what broke and was fixed, what is accepted, what was not tested |
| release/ | Store metadata, search plan (SEO and AI assistants), review notes. The privacy and support pages are in `site/` |
| ios-simulator.md | How to set up and use the iOS Simulator for OddPool; current state of this Mac |

## Rules for this folder
- Top-level truths stay in root files (app.md, plan.md, design.md, agents.md, Apple_Guidelines.md).
- Every doc states its date and status.

## Depends on / used by
- Depends on: —
- Used by: All agents

## Related docs
- agents.md §1, plan.md §14
