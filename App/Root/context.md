# App/Root — context

**Purpose:** App entry point (@main), AppModel (shared observable state), root TabView (Convert, Saved, Pace) and Settings toolbar button.
**Status:** in progress
**Owner phase:** P2–P6 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| OddPoolApp.swift | `@main` app entry; builds the store and app model, writes the draft on leaving the foreground |
| AppModel.swift | Shared state: draft, library, saving, pinning, undo, write failures |
| AppModel+Deck.swift | Which workout to open in Deck, links, the Lock Screen button |
| DeckModel.swift, DeckSession.swift | Place in the workout, resume, saved position, Live Activity updates |
| RootView.swift | Native TabView: Convert, Saved, Pace; stamp; Settings sheet; Deck cover; links |
| ShareFlow.swift | Asks about changed reps, then shows the share preview |
| DraftAutosave.swift | Watches the draft in its own view, so an edit does not redraw the tabs |
| Toast.swift, ToastHost.swift | Message with optional Undo, and where it shows |
| WriteFailedNotice.swift | “Couldn’t save” banner with Try again |
| PinConfirmation.swift | Asks about changed reps, then about replacing the pinned plan |
| PlaceholderScreen.swift | Stand-in for Pace until P8 |
| SettingsPlaceholderView.swift | Stand-in for Settings (replaced in P8-02) |

## Rules for this folder
- Composition, wiring and shared state only; screen logic stays in its feature.
- Show the SAVED and PINNED stamps only after the write succeeded.

## Depends on / used by
- Depends on: Features, Persistence, Navigation, LiveActivity
- Used by: —

## Related docs
- plan.md §6.3
