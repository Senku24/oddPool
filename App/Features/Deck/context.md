# Deck — context

**Purpose:** Full-screen workout, one set at a time, then the summary of what changed. A Lock Screen widget opens the summary first.
**Status:** in progress
**Owner phase:** P6-01/02 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| DeckScreen.swift | Close button, End workout and Resume alerts, DONE stamp, card or summary |
| DeckCardView.swift | One card in portrait or landscape, and the slide between cards. In landscape on a small phone the next set stands where the lane does not fit |
| DeckCardContent.swift | Name, change line and the Before / Next lines |
| DeckHeroPanel.swift | The big figure with its facts, and the lane panel |
| DeckProgressBar.swift | One segment per set |
| DeckButtons.swift | Start workout, then Previous set and Next set or Done |
| DeckCardCopy.swift | Every word on a card, visible and spoken |
| SummaryView.swift, SummaryChangePanel.swift | Totals and changed sets. After Done: Back to last set, Share, Done. From a widget: Share, Swim |
| SummaryCopy.swift | What the summary says about changed and unchanged sets |

## Rules for this folder
- Before "Start workout" Deck is only a look: nothing on the Lock Screen, no question on Close (ADR 0007).
- No swim detection; no in-water use.
- State lives in `App/Root/DeckModel.swift`, because the Lock Screen button uses it too.
- Directional slide 180 ms; crossfade under Reduce Motion.
- Targets are at least 56 pt.

## Depends on / used by
- Depends on: App/DesignSystem, App/Persistence, App/Root (AppModel, DeckModel, ShareFlow), OddPoolCore
- Used by: App/Root

## Related docs
- app.md §04 Deck, design.md §8
