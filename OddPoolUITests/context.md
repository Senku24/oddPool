# OddPoolUITests — context

**Purpose:** XCUITest flows: first-minute sample flow, save/pin, deck, share sheet appears.
**Status:** in progress
**Owner phase:** P4+ (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| DeckShareTests.swift | Quick → Deck → Summary → share sheet, with no Save Image |
| FirstRunTests.swift | First minute: nothing in the way, each hint once, widget steps after the first pin |
| PaceTests.swift | A pace from typed numbers, and wrong seconds explained |
| NumberRulerTests.swift | A number set by pulling the rope; scrolling past keeps a typed one |
| SettingsTests.swift | Privacy in the app, default units, erase |
| LinkTests.swift | Links with the app closed, open, and showing an editor, Settings or an alert |
| AccessibilityAuditTests.swift | Apple's audit of tap areas, descriptions and traits on every screen, at standard and largest text; attaches screenshots |
| ScreenTour.swift | The walk through all 23 stops that the audit uses |
| ToughConditionsTests.swift | QA matrix: German and French decimals, landscape Deck, quick changes, relaunch, damaged file, failed save |
| PerformanceTests.swift | Launch time, and dropped frames in the lane animation, scrolling and the rope; only a run on an iPhone counts |
| StoreScreenshotTests.swift | Takes App Store screenshots 1 to 4. Skipped unless scripts/store-screenshots.sh runs it |
| TestStorage.swift | Storage of its own for one test, launch arguments, and shared steps (reveal, type, pick) |
| LaunchTests.swift | XCTest UI: launch shows the three tabs and opens Settings |

## Rules for this folder
- Do not switch the Simulator between light and dark right before a run: iOS may then start the app itself, without the test's storage, and the first test sees the phone's real data.
- Open links in a running app with `XCUIDevice.shared.system.open`. `XCUIApplication.open` restarts the app.

- On an iPhone, `ScreenTour` and most tests run as they are. The tests that read or damage the app's files, and the one that expects no mail app, need the Simulator. The landscape test needs rotation lock off.

## Depends on / used by
- Depends on: App/Root/LaunchStorage.swift
- Used by: —

## Related docs
- plan.md §10
