# Design review — round 2 (2026-12-21)

**Owner feedback on round 1:** did not like Flip; wanted a new app background; asked for three alternate directions.
**Shown:** A · Comic Print, B · Pool Day (bath-toy Flip, pool-tile canvas), C · Lane Line (geometric Flip, lane-line canvas).
**Owner decision:** **A · Comic Print.** B and C were removed from the repo (they remain in git history, commit 5434695).

## What changed from round 1

| Area | Round 1 | Now (A) |
| ---- | ------- | ------- |
| Flip body | Square box, big cap, `#1F5FD1` | Rounded puffy body, belly highlight `#6FA8F7`, halftone shading `#174BB0`, cheeks, fan tail with rays, rounded spikes |
| Flip cap | Large, covers top half | Smaller, with a white shine stroke |
| Flip blue | `#1F5FD1` (3.67:1 on Water) | `#2468E0` (3.21:1 on Water, passes 3:1 graphic) |
| Background | Flat Paper / Night | Same base, plus Water-tinted halftone bursts at top-right and bottom-left corners (55% light, 22% dark). The centre stays clean; nothing sits behind numbers |
| Match panel | "Ends at Start" sat on the total row and collided with "Matches the plan" | Finish wall moved to the "2 lengths each" row |

Cards, buttons, lane, badges and type are unchanged.

## Still open from round 1
Decisions 1–4 in `review-round-1.md` (now with the colour additions Flip Blue `#2468E0`, Flip Belly `#6FA8F7`, Flip Shade `#174BB0`, Surface Dark, Mist).
