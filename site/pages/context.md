# pages — context

**Purpose:** The text of each website page, in plain HTML without the shared frame.
**Status:** in progress
**Owner phase:** P10-02 (see plan.md)

> Read `agents.md` first. Keep this file true: update it in the same commit as any change to this folder.

## Contents
| Path | What it is |
| ---- | ---------- |
| context.md | This file |
| index.html | Home: the pool picker, five screens of the app, a whole workout, limits, guides and questions |
| swim-workout-20m-pool.html | Guide: 50 m and 25 m workouts in a 20 m pool |
| 33-metre-pool-lengths.html | Guide: 33 m, 33.3 m and 33⅓ m pools |
| yards-metres-pool-lengths.html | Guide: yards workouts in a 25 m pool, and the other way round |
| lengths-for-1-km-swim.html | Guide: lengths for 1 km and other distances in seven pools |
| support.html | Support page |
| privacy.html | Privacy policy. Checked against Apple's rules in docs/release/privacy-check.md |

## Rules for this folder
- The first comment holds the title, description, short name (`crumb`), link text and date (`updated`). A guide also has `mark`, the big label in the guide list. Change the date when the text changes.
- `{{table:…}}`, `{{lane:…}}`, `{{get-app}}`, `{{email}}`, `{{publisher}}`, `{{updated}}` and `{{guides}}` are filled by build.py.
- `{{picker}}`, `{{phone:…}}` (a screenshot in a phone frame), `{{shot:…}}` (a planned screenshot), `{{waves:front}}`, `{{waves:back}}` and `{{app-panel}}` are filled the same way.
- A guide opens with `class="answer"`: a direct answer of 40 to 60 words.
- Numbers in the text must match numbers.json.
- To add a page, also add its name to `PAGES` in build.py.

## Depends on / used by
- Depends on: site/build.py, site/numbers.json
- Used by: site/build.py

## Related docs
- docs/release/seo-aeo.md, design/copy/strings.md §1
