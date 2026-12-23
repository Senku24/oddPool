#!/usr/bin/env python3
"""Build the OddPool website into site/dist. Standard library only.

    python3 site/build.py              draft: placeholders allowed, banner and noindex on every page
    python3 site/build.py --prelaunch  live before the app is on sale: all but the App Store link set
    python3 site/build.py --release    live site: refuses to build while any placeholder is left

Pages are plain HTML in site/pages. Each starts with a JSON comment (title, description, ...).
Every table comes from numbers.json, which the app's own conversion engine writes.
"""
import argparse
import datetime
import html
import json
import re
import shutil
import sys
from pathlib import Path

SITE = Path(__file__).resolve().parent
ROOT = SITE.parent
DIST = SITE / "dist"
sys.path.insert(0, str(SITE))
sys.dont_write_bytecode = True
import config  # noqa: E402

NBSP = "\u00a0"
APP_NAME = "OddPool: Swim Converter"
APP_SUMMARY = (
    "OddPool is a free, offline iPhone app that converts a swim workout written for one pool length "
    "into whole lengths of the pool the swimmer has, and says which wall they finish at."
)
# Page order in the footer, sitemap and llms.txt.
PAGES = [
    "index", "swim-workout-20m-pool", "33-metre-pool-lengths", "yards-metres-pool-lengths",
    "lengths-for-1-km-swim", "support", "privacy",
]
GUIDES = PAGES[1:5]
# Copied from the design folder, so the site never holds a second copy of the art.
ART = {
    "icon.svg": "design/icon/icon-default-1024.svg",
    "flip-puzzled.svg": "design/flip/flip-puzzled.svg",
    "flip-landing.svg": "design/flip/flip-landing.svg",
}
ASSETS = ["style.css", "icon-512.png", "og-image.png"]
NUMBERS = json.loads((SITE / "numbers.json").read_text(encoding="utf-8"))


# MARK: Settings

def setting_errors(stage):
    """What is still unset or malformed, in plain words."""
    rules = [
        ("BASE_URL", r"https://[a-z0-9.-]+\.[a-z]{2,}(/[^\s?#]*[^\s/?#])?", "an https address with no slash at the end"),
        ("CONTACT_EMAIL", r"[^@\s]+@[^@\s]+\.[a-z]{2,}", "an email address"),
        ("PUBLISHER", r"\S.*", "a name"),
    ]
    if stage == "release":
        rules.append(("APP_STORE_URL", r"https://apps\.apple\.com/\S+/id\d+", "an apps.apple.com link ending in id and digits"))
    errors = []
    for name, pattern, wanted in rules:
        value = getattr(config, name)
        if re.search(r"example\.(invalid|com|org)|NOT-SET", value, re.I):
            errors.append(f"{name} is not set")
        elif not re.fullmatch(pattern, value):
            errors.append(f"{name} must be {wanted} (now {value!r})")
    return errors


# MARK: Tables, all from the engine's numbers

def difference(result, key="delta"):
    return "Exact" if result["exact"] else result[key]


def table(caption, headings, rows):
    head = "".join(f'<th scope="col">{h}</th>' for h in headings)
    body = "".join(
        "<tr>" + f'<th scope="row">{row[0]}</th>' + "".join(f"<td>{cell}</td>" for cell in row[1:]) + "</tr>\n"
        for row in rows)
    return (f'<div class="scroll" role="region" aria-label="{caption}" tabindex="0">\n<table>\n<caption>{caption}</caption>\n'
            f"<thead><tr>{head}</tr></thead>\n<tbody>\n{body}</tbody>\n</table>\n</div>")


def swims_table(caption, keys, pool, delta_key="delta"):
    rows = []
    for key in keys:
        swim = NUMBERS["sets"][f"{key}@{pool}"]["keep"]
        rows.append([swim["source"], swim["totalLengths"], swim["total"], difference(swim, delta_key), swim["finishWall"]])
    return table(caption, ["Written as", "Lengths", "You swim", "Difference", "Ends at"], rows)


def sets_table(caption, keys, pool, delta_key="delta"):
    def cell(result):
        change = "exact" if result["exact"] else result[delta_key]
        return f'{result["result"]} <small>{result["total"]}, {change}</small>'

    rows = []
    for key in keys:
        both = NUMBERS["sets"][f"{key}@{pool}"]
        rows.append([both["match"]["source"], cell(both["keep"]), cell(both["match"])])
    return table(caption, ["Written as", "Keep your sets", "Keep your distance"], rows)


def pools_table(caption, key, pools):
    rows = []
    for pool in pools:
        swim = NUMBERS["sets"][f"{key}@{pool}"]["keep"]
        rows.append([NUMBERS["pools"][pool]["own"], swim["totalLengths"], swim["totalInSourceUnit"],
                     difference(swim, "deltaInSourceUnit"), swim["finishWall"]])
    return table(caption, ["Pool", "Lengths", "You swim", "Difference", "Ends at"], rows)


def chart_table(caption, columns, pools):
    """Lengths only; the difference sits under a count that is not exact."""
    rows = []
    for pool in pools:
        row = [NUMBERS["pools"][pool]["own"]]
        for key, _ in columns:
            swim = NUMBERS["sets"][f"{key}@{pool}"]["keep"]
            row.append(f'{swim["totalLengths"]} <small>{"exact" if swim["exact"] else swim["deltaInMetres"]}</small>')
        rows.append(row)
    return table(caption, ["Pool"] + [title for _, title in columns], rows)


def three_pools_table(caption, keys):
    rows = []
    for key in keys:
        swims = [NUMBERS["sets"][f"{key}@{pool}"]["keep"] for pool in ("33m", "33.3m", "33third")]
        rows.append([swims[0]["source"]] + [f'{s["totalLengths"]} <small>{s["total"]}</small>' for s in swims])
    return table(caption, ["Written as", "33 m pool", "33.3 m pool", "33⅓ m pool"], rows)


def sample_table():
    rows = [[f'{r["label"]} <small>{r["source"]}</small>', r["result"], r["totalLengths"], r["finishWall"]]
            for r in NUMBERS["sample"]["rows"]]
    return table("A 1,200 m workout in a 20 m pool, keeping the distance", ["Written as", "You swim", "Lengths", "Ends at"], rows)


ALL_POOLS = ["17.5m", "20m", "25yd", "25m", "33m", "33third", "50m"]
TABLES = {
    "sample": sample_table,
    "swims-20": lambda: swims_table(
        "One swim in a 20 m pool", ["1x25m", "1x50m", "1x75m", "1x100m", "1x150m", "1x200m", "1x400m", "1x1500m"], "20m"),
    "sets-20": lambda: sets_table(
        "Sets in a 20 m pool", ["8x50m", "10x50m", "4x25m", "8x25m", "4x75m", "4x100m", "3x200m"], "20m"),
    "swims-33": lambda: three_pools_table(
        "Lengths and distance in three pools that sound the same",
        ["1x50m", "1x100m", "1x200m", "1x400m", "1x1000m", "1x1500m"]),
    "sets-33": lambda: sets_table("Sets in a 33⅓ m pool", ["8x50m", "4x25m", "8x25m", "4x100m", "10x100m"], "33third"),
    "yards-to-25m": lambda: swims_table(
        "Yards swims in a 25 m pool", ["1x100yd", "1x200yd", "1x500yd", "1x1000yd", "1x1650yd"], "25m"),
    "metres-to-25yd": lambda: swims_table(
        "Metres swims in a 25 yd pool", ["1x100m", "1x200m", "1x400m", "1x1500m"], "25yd", "deltaInSourceUnit"),
    "sets-yards": lambda: sets_table("Yards sets in a 25 m pool", ["10x50yd", "4x100yd", "10x100yd", "3x200yd"], "25m"),
    "pools-1km": lambda: pools_table("1 km in seven pools", "1x1000m", ALL_POOLS),
    "chart": lambda: chart_table(
        "Lengths for other distances",
        [("1x500m", "500 m"), ("1x750m", "750 m"), ("1x1500m", "1,500 m"), ("1x1760yd", "1 mile")], ALL_POOLS),
}


# MARK: The lane drawing

def lane(pool, crossings, end, end_label, pose, label, caption):
    """A pool seen from the side: one arrow per length. `end` is how far the last one gets (0 to 1)."""
    left, right, top, row = 4, 472, 74, 62
    height = top + row * crossings + (36 if end < 1 else 14)
    parts = []
    for index in range(crossings):
        y = top + row * index + row / 2
        reach = end if index == crossings - 1 else 1
        outward = index % 2 == 0
        start_x = left + 22 if outward else right - 22
        stop_x = start_x + (right - left - 44) * reach * (1 if outward else -1)
        if index == crossings - 1 and reach == 1:
            stop_x -= 70 if outward else -70  # Leave the wall to Flip.
        tip = -12 if outward else 12
        parts.append(f'<path d="M{start_x},{y} H{stop_x} M{stop_x + tip},{y - 9} L{stop_x},{y} L{stop_x + tip},{y + 9}" '
                     'fill="none" stroke="#101c34" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/>')
        if reach < 1:
            parts.append(f'<path d="M{stop_x + 16},{y} H{right - 22}" stroke="#101c34" stroke-width="3" stroke-dasharray="3 10" stroke-linecap="round"/>')
    y = top + row * (crossings - 1) + row / 2
    outward = crossings % 2 == 1
    flip_x = stop_x + 2 if reach < 1 else (stop_x + 4 if outward else stop_x - 68)
    middle = flip_x + 32
    mirror = "" if outward else f' transform="translate({2 * middle},0) scale(-1,1)"'
    parts.append(f'<image href="{pose}" x="{flip_x}" y="{y - 34}" width="64" height="64"{mirror}/>')
    if reach < 1:
        parts.append(f'<text class="lane-ink" x="{stop_x}" y="{y + 42}" text-anchor="middle">{end_label}</text>')
    return f"""<figure>
<svg viewBox="0 0 480 {height}" role="img" aria-label="{label}">
<text class="lane-label" x="{left}" y="24">Start</text>
<text class="lane-label" x="{right}" y="24" text-anchor="end">Far</text>
<text class="lane-label" x="240" y="24" text-anchor="middle">{pool}</text>
<path d="M{left},42 H{right} M{left},34 V50 M{right},34 V50" stroke="var(--text)" stroke-width="2.5"/>
<rect x="{left + 4}" y="64" width="{right - left}" height="{height - 74}" rx="14" fill="var(--shadow)"/>
<rect x="{left}" y="60" width="{right - left}" height="{height - 74}" rx="14" fill="#56dff4" stroke="var(--outline)" stroke-width="2.5"/>
{chr(10).join(parts)}
</svg>
<figcaption>{caption}</figcaption>
</figure>"""


LANES = {
    "problem-20": lambda: lane(
        "20 m pool", 3, 0.5, "50 m ends here", "flip-puzzled.svg",
        "A 20 m pool. 50 m is two lengths and half of a third, so it ends in the middle of the pool.",
        "50 m in a 20 m pool ends mid-pool, halfway through the third length."),
    "solved-20": lambda: lane(
        "20 m pool", 2, 1, "", "flip-landing.svg",
        "A 20 m pool. 40 m is two lengths and ends back at the Start wall.",
        "40 m is 2 lengths. You finish back at the start."),
    "exact-33": lambda: lane(
        "33⅓ m pool", 3, 1, "", "flip-landing.svg",
        "A 33⅓ m pool. 100 m is three lengths and ends at the Far wall.",
        "100 m is 3 lengths, so you finish across the pool."),
}


# MARK: Pages

def keep_units_together(text):
    """A number and its unit never split across lines (design/copy/strings.md)."""
    text = re.sub(r"(?<=[\d⅓⅔½]) (?=(?:m|yd|s|km)\b)", NBSP, text)
    return re.sub(r"(?<=\d) × (?=\d)", f"{NBSP}×{NBSP}", text)


def plain(fragment):
    text = html.unescape(re.sub(r"<[^>]+>", "", fragment))
    return re.sub(r"\s+", " ", text.replace(NBSP, " ")).strip()


def questions(body):
    """Question and answer text, read back from the page so the markup can never differ from it."""
    section = re.search(r'<section id="questions">(.*?)</section>', body, re.S)
    if not section:
        return []
    return [(plain(q), plain(a)) for q, a in
            re.findall(r'<div class="qa">\s*<h3>(.*?)</h3>\s*<p>(.*?)</p>\s*</div>', section.group(1), re.S)]


def json_ld(data):
    text = json.dumps({"@context": "https://schema.org", **data}, ensure_ascii=False, indent=1)
    return '<script type="application/ld+json">\n' + text.replace("</", "<\\/") + "\n</script>"


def app_data(stage):
    data = {
        "@type": "MobileApplication",
        "@id": f"{config.BASE_URL}/#app",
        "name": APP_NAME,
        "alternateName": "OddPool",
        "description": APP_SUMMARY,
        "url": f"{config.BASE_URL}/",
        "image": f"{config.BASE_URL}/icon-512.png",
        "applicationCategory": "SportsApplication",
        "operatingSystem": "iOS 17.0 or later",
        "availableOnDevice": "iPhone",
        "inLanguage": "en-GB",
        "isAccessibleForFree": True,
        "author": {"@type": "Person", "name": config.PUBLISHER},
        "featureList": [
            "Converts swim sets to whole lengths of any pool from 5 m to 100 m",
            "Keep the number of sets or keep the total distance",
            "Shows the wall each set of the workout ends at",
            "Works in metres and yards",
            "Shares the converted workout as a picture",
        ],
    }
    if stage != "prelaunch":
        data["offers"] = {"@type": "Offer", "price": "0", "url": config.APP_STORE_URL}
        data["installUrl"] = config.APP_STORE_URL
    return data


def read_page(name):
    source = (SITE / "pages" / f"{name}.html").read_text(encoding="utf-8")
    meta, body = re.match(r"<!--(\{.*?\})-->\n(.*)", source, re.S).groups()
    return {**json.loads(meta), "name": name, "file": f"{name}.html", "body": body}


def dated(page):
    day = datetime.date.fromisoformat(page["updated"])
    return f'<time datetime="{day.isoformat()}">{day.day} {day:%B %Y}</time>'


def page_url(page):
    return f"{config.BASE_URL}/" if page["name"] == "index" else f'{config.BASE_URL}/{page["file"]}'


def get_app(stage):
    if stage == "prelaunch":
        return "<p><strong>Coming to the App Store.</strong> OddPool will be free, for iPhone with iOS 17 or later.</p>"
    return (f'<p><a class="button" href="{html.escape(config.APP_STORE_URL)}">Get OddPool free on the App Store</a></p>\n'
            '<p class="note">For iPhone with iOS 17 or later.</p>')


def fill(page, stage, pages):
    values = {
        "updated": dated(page),
        "get-app": get_app(stage),
        "email": html.escape(config.CONTACT_EMAIL),
        "publisher": html.escape(config.PUBLISHER),
        "guides": '<ul class="links">\n' + "\n".join(
            f'<li><a href="{pages[g]["file"]}">{pages[g]["link"]}</a></li>' for g in GUIDES) + "\n</ul>",
        **{f"table:{key}": make for key, make in TABLES.items()},
        **{f"lane:{key}": make for key, make in LANES.items()},
    }

    def replace(match):
        value = values[match.group(1)]  # An unknown name stops the build.
        return value() if callable(value) else value

    return re.sub(r"\{\{([^}]+)\}\}", replace, page["body"])


def render(page, stage, pages):
    body = keep_units_together(fill(page, stage, pages))
    home = page["name"] == "index"
    url = page_url(page)
    title, description = html.escape(page["title"]), html.escape(page["description"])
    blocks = [app_data(stage)] if home else [{
        "@type": "BreadcrumbList",
        "itemListElement": [
            {"@type": "ListItem", "position": 1, "name": "Home", "item": f"{config.BASE_URL}/"},
            {"@type": "ListItem", "position": 2, "name": page["crumb"], "item": url},
        ],
    }]
    faq = questions(body)
    if faq:
        blocks.append({"@type": "FAQPage", "mainEntity": [
            {"@type": "Question", "name": q, "acceptedAnswer": {"@type": "Answer", "text": a}} for q, a in faq]})
    head = [
        '<meta charset="utf-8">',
        '<meta name="viewport" content="width=device-width, initial-scale=1">',
        f"<title>{title}</title>",
        f'<meta name="description" content="{description}">',
        f'<meta name="author" content="{html.escape(config.PUBLISHER)}">',
        f'<link rel="canonical" href="{url}">',
        f'<meta name="oddpool-build" content="{stage}">',
        '<meta property="og:type" content="website">',
        '<meta property="og:site_name" content="OddPool">',
        '<meta property="og:locale" content="en_GB">',
        f'<meta property="og:title" content="{title}">',
        f'<meta property="og:description" content="{description}">',
        f'<meta property="og:url" content="{url}">',
        f'<meta property="og:image" content="{config.BASE_URL}/og-image.png">',
        '<meta property="og:image:width" content="1200">',
        '<meta property="og:image:height" content="630">',
        '<meta property="og:image:alt" content="8 × 50 m in a 20 m pool becomes 10 × 40 m, with Flip the pufferfish in a swimming lane.">',
        '<meta name="twitter:card" content="summary_large_image">',
        '<meta name="theme-color" content="#fff8e8" media="(prefers-color-scheme: light)">',
        '<meta name="theme-color" content="#081323" media="(prefers-color-scheme: dark)">',
        '<link rel="icon" href="icon.svg" type="image/svg+xml">',
        '<link rel="apple-touch-icon" href="icon-512.png">',
        '<link rel="stylesheet" href="style.css">',
        f'<script defer src="{config.ANALYTICS_SCRIPT}"></script>',
    ]
    if stage == "draft":
        head.insert(3, '<meta name="robots" content="noindex">')
    if stage == "release":
        app_id = re.search(r"id(\d+)", config.APP_STORE_URL).group(1)
        head.append(f'<meta name="apple-itunes-app" content="app-id={app_id}">')
    head += [json_ld(block) for block in blocks]
    unset = setting_errors("release")
    banner = ('<p class="draft">Draft. Do not publish. ' + html.escape("; ".join(unset) or "Built without --release") + ".</p>\n"
              if stage == "draft" else "")
    crumbs = "" if home else f'<nav class="crumbs" aria-label="Breadcrumb"><a href="./">Home</a> / <span aria-current="page">{page["crumb"]}</span></nav>\n'
    links = "\n".join(
        f'<li><a href="{"./" if p == "index" else pages[p]["file"]}">{pages[p]["crumb"]}</a></li>' for p in PAGES)
    return f"""<!DOCTYPE html>
<html lang="en-GB">
<head>
{chr(10).join(head)}
</head>
<body>
<a class="skip" href="#content">Skip to content</a>
{banner}<header class="wrap top">
<a class="brand" href="./"><img src="icon.svg" alt="" width="40" height="40">OddPool</a>
<nav aria-label="Main"><a href="./#guides">Guides</a><a href="support.html">Support</a><a href="privacy.html">Privacy</a></nav>
</header>
<main id="content" class="wrap">
{crumbs}{body.strip()}
</main>
<footer class="wrap">
<nav aria-label="All pages"><ul>
{links}
</ul></nav>
<p class="note">A length is one crossing of the pool, wall to wall. OddPool converts distances. It does not coach.</p>
<p class="note">Last updated {dated(page)}.</p>
</footer>
</body>
</html>
"""


# MARK: Files for crawlers and assistants

def robots(stage):
    if stage == "draft":
        return "# Draft build: keep everything out of search.\nUser-agent: *\nDisallow: /\n"
    return f"# All crawlers may read every page, search and AI assistants included.\nUser-agent: *\nAllow: /\n\nSitemap: {config.BASE_URL}/sitemap.xml\n"


def sitemap(pages):
    rows = "\n".join(f"  <url><loc>{html.escape(page_url(pages[p]))}</loc><lastmod>{pages[p]['updated']}</lastmod></url>" for p in PAGES)
    return f'<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n{rows}\n</urlset>\n'


def llms(stage, pages):
    status = ("Not on the App Store yet. It will be free, for iPhone with iOS 17 or later."
              if stage == "prelaunch" else f"Free on the App Store, for iPhone with iOS 17 or later: {config.APP_STORE_URL}")

    def entry(name):
        return f'- [{pages[name]["link"]}]({page_url(pages[name])}): {pages[name]["description"]}'

    return keep_units_together(f"""# OddPool

> {APP_SUMMARY}

{status}

- A length is one crossing of the pool, wall to wall. The walls are called Start and Far.
- 8 × 50 m is 8 sets of 50 m. Keep the 8 sets, and each one gets a little shorter or longer. Or keep the 400 m, and the number of sets changes to stay near the total.
- Example: 8 × 50 m in a 20 m pool becomes 8 × 40 m (320 m, 80 m less) if you keep the sets, or 10 × 40 m (400 m) if you keep the distance.
- From Start, an even number of lengths ends back at Start and an odd number ends at Far. In a workout, each set begins at the wall where the last one ended.
- No accounts, ads, tracking or network calls. The app collects no data.
- OddPool converts distances. It does not coach or claim an equal training effect.

## Guides

{chr(10).join(entry(g) for g in GUIDES)}

## About

{chr(10).join(entry(p) for p in ("index", "support", "privacy"))}
""").replace(NBSP, " ")


def main():
    parser = argparse.ArgumentParser(description="Build the OddPool website into site/dist.")
    group = parser.add_mutually_exclusive_group()
    group.add_argument("--prelaunch", action="store_true", help="live site before the app is on sale")
    group.add_argument("--release", action="store_true", help="live site with the App Store link")
    options = parser.parse_args()
    stage = "release" if options.release else "prelaunch" if options.prelaunch else "draft"
    unset = setting_errors("release" if stage == "draft" else stage)
    if unset and stage != "draft":
        print(f"Not built: set these in site/config.py first.\n  - " + "\n  - ".join(unset), file=sys.stderr)
        return 1

    pages = {name: read_page(name) for name in PAGES}
    shutil.rmtree(DIST, ignore_errors=True)
    DIST.mkdir()
    for page in pages.values():
        (DIST / page["file"]).write_text(render(page, stage, pages), encoding="utf-8")
    (DIST / "robots.txt").write_text(robots(stage), encoding="utf-8")
    (DIST / "sitemap.xml").write_text(sitemap(pages), encoding="utf-8")
    (DIST / "llms.txt").write_text(llms(stage, pages), encoding="utf-8")
    for name in ASSETS:
        shutil.copyfile(SITE / "assets" / name, DIST / name)
    for name, source in ART.items():
        shutil.copyfile(ROOT / source, DIST / name)
    print(f"Built {len(pages)} pages into {DIST} ({stage}).")
    if unset:
        print("DRAFT ONLY. Still unset in site/config.py:\n  - " + "\n  - ".join(unset))
    return 0


if __name__ == "__main__":
    sys.exit(main())
