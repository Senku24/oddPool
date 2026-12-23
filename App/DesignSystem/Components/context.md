# Components — context

**Purpose:** Reusable comic-style views and button styles.
**Status:** in progress
**Owner phase:** P4-01 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| ComicSurface.swift | Outline, corner and hard shadow; pressed, disabled and Increase Contrast states |
| ComicButtonStyle.swift | 56 pt buttons: primary (yellow), go (green: Start workout), secondary |
| ComicLabelStyle.swift | Icon beside the word on those buttons, the same inside a `List` |
| PanelButtonStyle.swift | A whole panel as a button: plain, selected, or with a fill of its own |
| ChipButtonStyle.swift | Small pill button |
| CardHeader.swift | A card's title with what a tap does ("Change") |
| SidewaysSwipe.swift | A sideways swipe over a whole screen that leaves scrolling and card taps alone |
| StepProgressBar.swift | One segment per part or step: Deck and the walkthrough |
| PoolChip.swift, PoolChipButton.swift | Yellow pool pill, and the same as a button |
| EmptyPanel.swift | Empty state: art, title, text, action |
| NoticePanel.swift | Warning or information panel with actions |
| FieldError.swift | One-line error under a field, also announced to VoiceOver |
| UnitPicker.swift | m / yd switch that VoiceOver reads as Metres / Yards |
| FormNote.swift | Form section heading or footer in our secondary text colour |
| StampView.swift | SAVED / PINNED stamp that fades |
| ToastView.swift | Message pill with optional action |
| Sticker.swift | Tilted PINNED sticker |
| Badge.swift | Change pill, always words |
| ChangedValue.swift | A number that differs from the plan |
| StatTile.swift | Label and value tile |
| TotalsBar.swift | Planned, what you swim, difference and finish wall |
| FlowLayout.swift | Wrapping row; children wider than the row wrap their text |
| HalftoneCorners.swift | Corner dots for screens and the widget, off with Increase Contrast or Reduced effects |
| HintStrip.swift | A once-only hint with its dismiss button, and `HintSlot`, which fades it in |
| PaperTopBar.swift | Plain paper behind a screen's top controls, instead of the system's translucent bar |
| ScreenTitle.swift | A tab's title as the first line of the page |
| ScreenBackground.swift | Canvas colour plus halftone |

## Rules for this folder
- No feature logic and no feature strings.
- Put the 44 pt frame inside a button’s label; outside it, the extra area does not take taps.

## Depends on / used by
- Depends on: Tokens
- Used by: App/Features

## Related docs
- design.md §5
