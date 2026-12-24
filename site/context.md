# site — context

**Purpose:** The OddPool website: home, four guides that answer swimmers' questions, support and privacy. Plain HTML and CSS, built by one Python script.
**Status:** live, says "Coming to the App Store". The address is `oddpool.paulnixon.in`; steps in docs/release/website-launch.md. The App Store link is not set. The redesign of P10-17 is built and checked here but not published yet.
**Owner phase:** P10-02 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| config.py | The only place for the base URL, App Store link, contact address, publisher and visit counter. The App Store link is still a placeholder |
| build.py | Builds `dist/`: page frame, tables, lane drawings and their motion, the pool picker, phone frames, waves, structured data, sitemap, robots.txt, llms.txt |
| vercel.json | Vercel settings, copied beside the built site when publishing. Its empty build step is what turns the visit counter on (docs/release/website-launch.md) |
| pages/ | The text of each page |
| assets/ | Stylesheet, app screenshots, share image and icon |
| numbers.json | Every conversion in the tables, written by the app's engine. Never edit by hand |
| numbers.swift | The program that writes numbers.json with OddPoolCore |
| dist/ | The built site. Ignored by git, has no context.md, and is replaced on each build |

## Commands
```sh
python3 site/build.py                  # draft, with a banner and noindex on every page
python3 scripts/check-site.py
python3 -m http.server --directory site/dist --bind 127.0.0.1 8765   # look at it
python3 site/build.py --prelaunch      # app not on sale yet: everything but the App Store link set
python3 site/build.py --release        # refuses while any placeholder is left
```
Check a live build with the same flag: `python3 scripts/check-site.py --release`.

## Refreshing the numbers
Do this if the conversion engine or the tables change.
1. Outside the repo, make a Swift package with one executable target `Numbers` that depends on `Packages/OddPoolCore` by path.
2. Copy `numbers.swift` to its `Sources/Numbers/main.swift`.
3. Run `swift run Numbers > <repo>/site/numbers.json`, then build and check the site.
4. Compare the numbers in the text of `pages/` with the new tables. Only the tables update by themselves.

## Motion and the pool picker
- All of it is CSS. The picker is two groups of radio buttons; build.py writes the rules that show the matching cards and lane.
- Every movement plays once or follows the scroll, and sits inside `prefers-reduced-motion: no-preference`. Without it, or in a browser without scroll timelines, the page is already in its end state.
- Text never waits for a movement to become visible.

## Screenshots still to come
`PLANNED_SHOTS` in build.py lists them: `lock-screen`, `share-picture` and `pace`. A draft shows a labelled stand-in, a live build leaves the picture out. To fill one, save a 900 × 560 px WebP under that name in `assets/shots/` and build again.

## Rules for this folder
- No JavaScript except the visit counter of ADR 0011. No cookies, outside files or web fonts. The app itself has no analytics.
- Say only what `app.md` says and the shipping app does. No ratings, reviews or awards.
- Never work a conversion out by hand.
- No hidden text, keyword lists or keywords meta tag. Search engines treat them as spam.
- Questions live in `<section id="questions">`. build.py makes the FAQ data from that text.
- Never publish without the owner's authorization.

## Depends on / used by
- Depends on: Packages/OddPoolCore (numbers), design/icon and design/flip (art, copied at build), design/tokens (colours)
- Used by: scripts/check-site.py, docs/release

## Related docs
- plan.md Phase 10, app.md §05 and §09, Apple_Guidelines.md §2 and §3, docs/release/seo-aeo.md
