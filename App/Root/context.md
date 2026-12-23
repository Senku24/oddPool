# App/Root — context

**Purpose:** App entry point (@main), AppModel (shared observable state), root TabView (Convert, Saved, Pace) and Settings toolbar button.
**Status:** in progress
**Owner phase:** P2–P7 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| OddPoolApp.swift | `@main` app entry; builds the store and app model, writes the draft on leaving the foreground |
| AppModel.swift | Shared state: draft, library, saving, pinning, write failures, erasing everything |
| AppModel+Library.swift | Renaming, duplicating, copying and deleting plans; custom pools |
| AppModel+Draft.swift | Replacing the draft (a copy, or cleared), with Undo |
| AppModel+Deck.swift | Which workout to open in Deck, and the Lock Screen button |
| AppModel+Links.swift | What each link opens, and what happens when it leads nowhere. A done link shows the workout as it was swum |
| AppModel+Settings.swift | The Live Activity switches |
| PreferencesModel.swift | The switches in Settings (`UserDefaults`) |
| RatingPrompt.swift | When Apple's rating window may be asked for (`UserDefaults`, ADR 0012). DeckModel reports a finished workout, DeckScreen asks |
| AppVersion.swift | The version shown in Settings and used by RatingPrompt |
| Website.swift | The website's address, for the shared picture, and the links to the privacy policy and support page |
| AppModel+Hints.swift | When the walkthrough and the two hints are due and what retires them |
| Hint.swift, HintCoordinator.swift | What is shown once, and which was seen (`UserDefaults`) |
| WidgetModel.swift | Keeps the widget's snapshot in step with the pinned plan |
| LaunchStorage.swift | Where files go; Debug builds let UI tests ask for storage of their own (on an iPhone, inside the app) |
| DeckCover.swift | Shows Deck full screen, over an open Convert sheet too |
| PinDone.swift, PinDoneSheet.swift | The sheet after a pin: widget preview and how to add it |
| DeckModel.swift, DeckSession.swift | Whether the workout was started, place in it, resume, saved position, keeping the screen on, Live Activity updates |
| RootView.swift | Native TabView: Convert, Saved, Pace; stamp; Settings sheet; Deck and walkthrough covers; links |
| ShareFlow.swift | Draws the picture and opens the system share sheet at once |
| DraftAutosave.swift | Watches the draft in its own view, so an edit does not redraw the tabs |
| Toast.swift, ToastHost.swift | Message with optional Undo, and where it shows |
| WriteFailedNotice.swift | “Couldn’t save” banner with Try again |
| PinConfirmation.swift | Asks about changed sets, then about replacing the pinned plan |

## Rules for this folder
- Composition, wiring and shared state only; screen logic stays in its feature.
- `DeckCover` exists because SwiftUI closes an open sheet, and loses its typed text, when the view below it presents.
- Show the SAVED and PINNED stamps only after the write succeeded; for a pin, the widget's file too.

## Depends on / used by
- Depends on: Features, Persistence, Navigation, LiveActivity
- Used by: —

## Related docs
- plan.md §6.3
