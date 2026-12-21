# 0005 — Yard values must be exact in ticks

- **Status:** Accepted (owner approved 2026-12-21)
- **Date:** 2026-12-21

## Context
app.md §05 says to accept up to two decimal places and to store every distance as integer ticks (1 m = 300,000; 1 yd = 274,320). In metres every hundredth is exact (3,000 ticks). In yards it is not: 0.01 yd = 2,743.2 ticks. The design prototype rounds such values, which would silently change a typed distance — against "never clamp silently" (agents.md §3) and "exact math".

## Decision
`NumberInputParser` accepts two decimals in both units, but a yard value whose ticks are not a whole number is rejected with `ValidationError.notExactInYards`. Exact yard values are multiples of 0.05 yd: 25.5, 12.25 and 33⅓ yd are accepted; 25.33 yd is not. Metres are unaffected.

## Consequences
- The app needs inline copy for this error (P4), e.g. "Yards can use .05 steps, like 25.5 or 25.25."
- Real pools and coach distances in yards are whole or half yards, so swimmers should rarely see it.
- No change to the §05 fixtures. Logged as D5 in `plan.md` §14.
