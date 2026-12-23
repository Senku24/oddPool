# Being found: web search, AI assistants and the App Store

**Date:** 2026-12-22. **Status:** website built as a draft in `site/`. Nothing is published.

App Store text is in `store-metadata.md`. This file covers the website, the order of work and how to measure it.

## What to expect

- A new domain with seven pages will not rank for broad terms such as "swim workout". The realistic aim is narrow questions that few pages answer, such as a 50 m set in a 20 m pool.
- Two web searches on 2026-12-22 (a 50 m workout in a 20 m pool, and lengths in a 33⅓ m pool) found no page that answered the question directly. That is a small sample, not proof of demand.
- **Search volume is unknown for every term below.** No volume data was available. Search Console will show real queries after launch.
- `app.md` §02 says demand is anecdotal. This plan does not change that.

## Questions, terms and pages

One page for each group of questions, so pages do not compete with each other.

| Intent | Questions and terms | Page | Volume |
| ------ | ------------------- | ---- | ------ |
| Do it now | swim workout converter, convert swim workout to a different pool, swim set converter | `index.html` | unknown |
| How to | 50 m workout in a 20 m pool, 25s in a 20 m pool, short gym pool workout, 1,500 m in a 20 m pool | `swim-workout-20m-pool.html` | unknown |
| How many | 33 m pool lengths, 33 1/3 m pool, 100 m in a 33⅓ m pool, 1 km in a 33⅓ m pool | `33-metre-pool-lengths.html` | unknown |
| How to | yards workout in a 25 m pool, 25 yd pool in metres, 1,500 m in a 25 yd pool | `yards-metres-pool-lengths.html` | unknown |
| How many | lengths for 1 km, 1,500 m, 750 m or a mile, hotel pool lengths | `lengths-for-1-km-swim.html` | unknown |
| Brand | OddPool, OddPool app, OddPool support, OddPool privacy | `index.html`, `support.html`, `privacy.html` | none before launch |

Not targeted: race time conversion between pools (OddPool does not do it), swim training plans (it does not coach) and other apps' names.

**Wording gap:** many swimmers say "lap" where we say "length". The website never uses the word, by rule. The 1 km guide explains that there and back is two lengths, which answers the question without it. The owner decided on 2026-12-22 that the word may appear only in the App Store's hidden keyword field.

**No hidden keywords on the website.** The App Store has a field made for them. The web does not. Google's [spam policies](https://developers.google.com/search/docs/essentials/spam-policies) name hidden text and keyword stuffing as spam, which can lower or remove a site in results. Google also [ignores the keywords meta tag](https://developers.google.com/search/docs/crawling-indexing/special-tags). So the site has no hidden text, no keyword lists and no such tag. To reach people who use another word, write a visible answer to their question.

## Why the pages are built this way

- **Answer first.** Each guide opens with a direct answer of 40 to 60 words, then a table. A reader gets the answer at once, and an assistant can quote it.
- **Numbers nobody else has.** Every table comes from the app's own engine, with the difference and the finish wall. Google's [guide to AI features](https://developers.google.com/search/docs/fundamentals/ai-optimization-guide) says unique content matters most, and warns against many pages for small variations of a query. So there are four guides, not one for every pool size.
- **Facts stated the same way everywhere.** The app description is one sentence, reused in the home page data and `llms.txt`.

### What the markup will and will not do

| Item | What it does |
| ---- | ------------ |
| `FAQPage` | Google [stopped showing FAQ results](https://developers.google.com/search/docs/appearance/structured-data/faqpage) on 7 May 2026. It stays because it is accurate and other services may read it. Expect nothing visible from it in Google |
| `MobileApplication` | Google's [app result](https://developers.google.com/search/docs/appearance/structured-data/software-app) needs a rating or review. OddPool has none, so it will not get one yet. Never add invented ones |
| `BreadcrumbList` | Says where each page sits on the site |
| `llms.txt` | Google says its Search ignores this file. Other services may use it. It costs nothing to keep |

## Technical checklist

| Check | Status |
| ----- | ------ |
| Plain HTML and CSS. One script, the visit counter (ADR 0011). No cookies or outside files | Done, checked by script |
| One h1, headings in order, unique titles and descriptions of a sensible length | Done, checked by script |
| Canonical links, Open Graph tags, one share image (1200 × 630) | Done, checked by script |
| Structured data parses, and FAQ text matches the page | Done, checked by script. Not run through Google's Rich Results Test, which needs a public page |
| Sitemap lists every page. `llms.txt` links resolve | Done, checked by script |
| Internal links work, and every page is linked from another | Done, checked by script |
| Light and dark, 375 px wide, no sideways page scroll | Done, checked in a browser |
| `robots.txt` allows all crawlers, search and AI | In the prelaunch and release builds. The draft blocks everything on purpose |
| HTTPS, redirect from http, one host name (with or without www) | Waiting for a host |
| `robots.txt` and `llms.txt` at the root of the domain | Waiting for a domain. A site in a subfolder, such as a GitHub Pages project page, cannot do this. Use its own domain |
| Real page speed (LCP, INP, CLS) | After launch. The pages are small, but no field data exists |

## Order of work

### Before App Store submission
1. Owner sets the domain in `site/config.py`. The contact address and publisher are set.
2. Read the privacy policy against the build you will submit, using the tables in `privacy-check.md`. It now covers widgets, Erase all data and the Lock Screen switches.
3. Run `python3 site/build.py --prelaunch`, then `python3 scripts/check-site.py --prelaunch`. These pages say "Coming to the App Store" and carry no store link. Apple needs working Support and Privacy URLs at review, before the app is on sale.
4. Publish `site/dist` (owner only). Done 2026-12-22, with the policy and support links in the app. Still to do: enter the URLs in App Store Connect.

### Only after the app is on sale
1. Set `APP_STORE_URL`, then build and check with `--release`. This adds the store link and Safari's app banner.
2. Verify the domain in Google Search Console and Bing Webmaster Tools, and submit the sitemap. Both need an owner account.
3. Test the live pages with the [Rich Results Test](https://search.google.com/test/rich-results).
4. Answer swimmers' questions in public only as yourself, say you made the app, and give the answer in the post. Do not post the same link around.
5. Add rating data to the site only if real ratings exist and the page shows them.

## Measuring, with no analytics in the app

| Question | Where to look | How often |
| -------- | ------------- | --------- |
| How many people visit, which pages, from where | Vercel, project oddpool, Analytics (ADR 0011) | Monthly |
| Which searches show the pages | Search Console: queries, impressions, clicks for each page | Monthly |
| Do Google's AI features show the pages | Search Console's generative AI performance report, named in Google's guide above | Monthly |
| Do people reach the App Store and download | App Store Connect Analytics, which Apple collects. No code in OddPool | Monthly |
| Does the website lead to downloads | An Apple [campaign link](https://developer.apple.com/help/app-store-connect/view-app-analytics/manage-campaigns/) as `APP_STORE_URL`. Apple offers these only once the app has data, and hides results under five people. It counts, but does not name, people | From month two |
| Do assistants give the right answer | Ask the five questions below in ChatGPT, Claude, Gemini and Perplexity, signed out where possible. Note if OddPool or a guide is named, and if the facts are right | Monthly, by hand |

Questions to ask each time:
1. How do I swim 8 × 50 m in a 20 m pool?
2. How many lengths is 1,500 m in a 33⅓ m pool?
3. Is there an iPhone app that converts a swim workout to a different pool length?
4. How do I swim a yards workout in a 25 m pool?
5. What is OddPool?

Judge the pages after three months. If a guide has impressions but few clicks, rewrite its title. If Search Console shows a question no page answers, add it to the closest guide before making a new page.

## Decided by the owner on 2026-12-22

- **Contact and publisher:** set in `site/config.py`, and public on the Support and Privacy pages.
- **AI training:** allowed. The prelaunch and release `robots.txt` let every crawler in, including those that collect training data.
- **"Lap":** in the App Store's hidden keyword field only.

## Still to decide

1. Domain and host. The host may keep server logs, and the privacy policy says so.
