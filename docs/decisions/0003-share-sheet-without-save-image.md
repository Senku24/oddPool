# 0003 — Share sheet without "Save Image"

- **Status:** Accepted (owner, 2026-12-21)
- **Date:** 2026-12-21

## Context
`app.md` §04 shares the workout as a PNG through the system share sheet. When an image is shared, iOS offers "Save Image", which writes to Photos. That action needs `NSPhotoLibraryAddUsageDescription` in Info.plist: without it the app can crash or the save fails. `agents.md` §3 forbids Photos permissions. SwiftUI `ShareLink` cannot exclude individual share-sheet actions.

Options considered:
- (a) Add the add-only Photos usage string. Rejected: it is a Photos permission string.
- (b) Present `UIActivityViewController` with `excludedActivityTypes = [.saveToCameraRoll]`. **Chosen.**
- (c) Share a PDF instead of a PNG. Rejected: a PNG is what app.md asks for and is what people paste into messages.

## Decision
Share the PNG pages through a `UIActivityViewController` wrapped for SwiftUI, with `.saveToCameraRoll` excluded. People can still save the image with Save to Files, Copy, Print or any app they share to. No Photos usage string goes into Info.plist.

## Consequences
- The Share feature uses a small `UIViewControllerRepresentable` instead of `ShareLink`. It lives in `App/Features/Share` and is the only UIKit bridge there.
- Add a test that checks Info.plist has no `NSPhotoLibrary*` keys, and a UI test that the share sheet has no Save Image action.
- Other apps' share extensions may still save to Photos under their own permissions. That is outside OddPool.
- Mockup: `design/screens/share/share-handoff-*`.
- Logged as deviation D3 in `plan.md` §14. `Apple_Guidelines.md` §5.8 is updated.
