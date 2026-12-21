# 0002 — Build with Xcode 26 / iOS 26 SDK, deploy to iOS 17

- **Status:** Accepted
- **Date:** 2026-12-21

## Context
`app.md` §08 sets an iOS 17+ baseline with the current stable Xcode. Since 2026-04-28 App Store Connect only accepts builds made with Xcode 26+ and the iOS 26 SDK. Building with the iOS 26 SDK makes system controls adopt Liquid Glass.

## Decision
Build with current stable Xcode 26.x; keep the deployment target at iOS 17.0; gate newer APIs with `#available`. Keep system chrome native so Liquid Glass renders correctly; the comic style lives in content.

## Consequences
- Test on both iOS 17 Simulator and the current iOS release.
- Re-check SDK minimums at release time (Apple_Guidelines.md §1).
- Logged as deviation D2 in `plan.md` §14.
