# Share — context

**Purpose:** Draws the workout as opaque PNG pages for the system share sheet.
**Status:** in progress
**Owner phase:** P6-03/04 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| ShareCard.swift | The words on each page; at most 9 sets a page, split between them; no page number on a single page |
| ShareCardMetrics.swift | Sizes of the drawn page |
| ShareCardView.swift | The page itself, always light. Its signature has the web address (ADR 0012) |
| ShareCardRenderer.swift | Page → 1080 px wide opaque PNG in a temporary folder, and its clean-up |
| ActivityView.swift | `UIActivityViewController` without Save Image (ADR 0003) |

## Rules for this folder
- Never put pool names or notes on the image.
- No Photos permission.
- The picture itself says what changed, because nothing is asked before it (ADR 0009). Open this only through `App/Root/ShareFlow.swift`.
- Delete the files when sharing ends and at launch.

## Depends on / used by
- Depends on: App/DesignSystem, App/Persistence, App/Root (Website), OddPoolCore
- Used by: App/Root/ShareFlow.swift

## Related docs
- app.md §04 Share, design/export, docs/decisions/0003
