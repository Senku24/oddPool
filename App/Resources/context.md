# App/Resources — context

**Purpose:** Asset catalog (icon, colors), Localizable.xcstrings, Info.plist, PrivacyInfo.xcprivacy, launch screen.
**Status:** in progress
**Owner phase:** P2+ (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| Info.plist | Merged with generated keys: `oddpool` URL scheme, App Group ID (`OddPoolAppGroup`), ITSAppUsesNonExemptEncryption = NO, launch screen colour |
| PrivacyInfo.xcprivacy | App privacy manifest: no tracking, no data collected, UserDefaults CA92.1 |
| Assets.xcassets | AppIcon (default, dark, tinted 1024 px, rendered from design/icon), LaunchBackground (Paper / Night), Palette/ (semantic and brand colours) |
| Localizable.xcstrings | App String Catalog; run scripts/copy-deck.py after a change |

## Rules for this folder
- Privacy manifest must match code usage (Apple_Guidelines.md §4).
- All user-facing strings live in the String Catalog.

## Depends on / used by
- Depends on: —
- Used by: —

## Related docs
- Apple_Guidelines.md §4–5
