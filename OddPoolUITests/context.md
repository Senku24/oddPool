# OddPoolUITests — context

**Purpose:** Takes the App Store pictures from the real app. Not part of the normal tests (owner, 2026-12-23: interface test runs crashed the Mac).
**Status:** in progress
**Owner phase:** P4+ (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| StoreScreenshotTests.swift | Takes App Store screenshots 1 to 4. Skipped unless scripts/store-screenshots.sh runs it |
| TestStorage.swift | Storage of its own for one test, launch arguments, and shared steps (reveal, type, pick) |

## Rules for this folder
- In a scheme of its own, `OddPoolScreens`, so `scripts/test-app.sh` never runs it.
- Do not add interface tests unless the owner asks for one.

## Depends on / used by
- Depends on: App/Root/LaunchStorage.swift
- Used by: —

## Related docs
- plan.md §10
