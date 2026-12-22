# Settings — context

**Purpose:** Default units, haptics, reduced effects, sample reset, privacy + support links, erase local data with confirmation.
**Status:** stable
**Owner phase:** P8-02 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| SettingsScreen.swift | The sheet: units, feel, Lock Screen, hints, sample, about, erase |
| PrivacyScreen.swift | The short privacy policy, readable offline |
| SupportRow.swift | Opens an email to support; shows and copies the address |

## Rules for this folder
- Privacy policy link is required in-app (Guideline 5.1.1). The full policy is on the website; add the link here once the domain exists (P10-02).
- PrivacyScreen and site/pages/privacy.html must say the same.
- Every change applies at once.

## Depends on / used by
- Depends on: App/DesignSystem, App/Root (AppModel, PreferencesModel)
- Used by: App/Root

## Related docs
- app.md §04 Settings
