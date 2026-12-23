# Settings — context

**Purpose:** Default units, haptics, reduced effects, the walkthrough again, privacy + support links, erase local data with confirmation.
**Status:** stable
**Owner phase:** P8-02 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| SettingsScreen.swift | The sheet: units, touch and motion, Lock Screen, about (with How OddPool works), erase |
| PrivacyScreen.swift | The short privacy policy, readable offline |
| SupportRow.swift | Opens an email to support. Never shows the address; without a mail app it offers the support page |
| Website.swift | Addresses of the privacy policy and the support page |

## Rules for this folder
- Privacy policy link is required in-app (Guideline 5.1.1). PrivacyScreen ends with the link to the full policy on the website.
- PrivacyScreen and site/pages/privacy.html must say the same.
- Every change applies at once.

## Depends on / used by
- Depends on: App/DesignSystem, App/Root (AppModel, PreferencesModel)
- Used by: App/Root

## Related docs
- app.md §04 Settings
