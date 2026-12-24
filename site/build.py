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
import math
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
    **{f"flip-{pose}.svg": f"design/flip/flip-{pose}.svg" for pose in ("idle", "pushoff", "landing", "puzzled")},
}
ASSETS = ["icon-512.png", "og-image.png"]
SHOTS = SITE / "assets" / "shots"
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


def wall(name):
    """A wall is always a word and an arrow (design.md §12.3)."""
    return f'<span class="wall-name"><span aria-hidden="true">{"←" if name == "Start" else "→"}</span> {name}</span>'


def swims_table(caption, keys, pool, delta_key="delta"):
    rows = []
    for key in keys:
        swim = NUMBERS["sets"][f"{key}@{pool}"]["keep"]
        rows.append([swim["source"], swim["totalLengths"], swim["total"], difference(swim, delta_key), wall(swim["finishWall"])])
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
                     difference(swim, "deltaInSourceUnit"), wall(swim["finishWall"])])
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
    rows = [[f'{r["label"]} <small>{r["source"]}</small>', r["result"], r["totalLengths"], wall(r["finishWall"])]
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


# MARK: The lane drawing, as in the app: walls, ropes, one route, Flip at its end

LANE_WIDTH, TURN_RADIUS, FIRST_ROW = 480, 26, 66
ROW = TURN_RADIUS * 2
START_X, FAR_X = 76, 404  # Where Flip pushes off and lands.
TURN_X = {True: 410, False: 70}  # Where the route starts to bend, swimming out or back.
SWIM_MS = {1: 450, 2: 600, 3: 700}  # design.md §9, laneResolve


def route(crossings, end=1):
    """Corner points of a route as (x, y, facing, distance swum), and the same route as an SVG path."""
    x, y, swum = START_X, FIRST_ROW, 0.0
    points, path = [(x, y, 1, 0.0)], f"M{x},{y}"
    for index in range(crossings):
        outward, last = index % 2 == 0, index == crossings - 1
        facing = 1 if outward else -1
        if last:
            target = (FAR_X if outward else START_X) if end == 1 else START_X + (FAR_X - START_X) * end
        else:
            target = TURN_X[outward]
        swum += abs(target - x)
        x = target
        points.append((x, y, facing, swum))
        path += f" H{x:g}"
        if last:
            break
        arc = math.pi * TURN_RADIUS
        for step in range(1, 5):
            angle = math.pi * step / 4
            points.append((x + facing * TURN_RADIUS * math.sin(angle), y + TURN_RADIUS * (1 - math.cos(angle)),
                           facing * (1 - step / 2), swum + arc * step / 4))
        swum += arc
        y += ROW
        path += f" a{TURN_RADIUS},{TURN_RADIUS} 0 0 {1 if outward else 0} 0,{ROW}"
    return points, path


def lane_motion():
    """Flip swims the route once. Written here so that the motion can never miss the drawing."""
    rules = ["@keyframes draw { from { stroke-dashoffset: 1; } }"]
    for crossings, end, name in ((1, 1, "1"), (2, 1, "2"), (3, 1, "3"), (3, 0.5, "mid")):
        points, _ = route(crossings, end)
        total = points[-1][3]
        frames = " ".join(f"{swum / total:.2%} {{ transform: translate({x:.1f}px, {y:.1f}px) scaleX({facing:g}); }}"
                          for x, y, facing, swum in points)
        rules.append(f"@keyframes swim-{name} {{ {frames} }}")
        rules.append(f".swim-{name} {{ --swim: {SWIM_MS[crossings]}ms; }}\n.swim-{name} .flip {{ animation-name: swim-{name}; }}")
    return "@media (prefers-reduced-motion: no-preference) {\n" + "\n".join(rules) + "\n}\n"


def lane_drawing(crossings, label, end=1, end_label=""):
    points, path = route(crossings, end)
    x, y, facing, _ = points[-1]
    bottom = FIRST_ROW + ROW * (crossings - 1) + 48
    beads = "".join(f'<circle cx="{54 + 23.25 * i:g}" cy="{rope}" r="4"/>' for rope in (20, bottom) for i in range(17))
    ghost = end_text = ""
    if end < 1:
        ghost = (f'<path class="ghost" d="M{x + 34:g},{y} H{FAR_X}"/>'
                 f'<path class="ghost" d="M{x:g},32 V{bottom + 12}"/>')
        end_text = f'<text x="{x:g}" y="{bottom + 36}" text-anchor="middle">{end_label}</text>'
    pose, name = ("puzzled", "mid") if end < 1 else ("landing", str(crossings))
    return f"""<svg class="lane swim-{name}" viewBox="0 0 {LANE_WIDTH} {bottom + 46}" role="img" aria-label="{label}">
<g class="beads">{beads}</g>
<rect class="wall" x="22" y="10" width="13" height="{bottom}" rx="6"/><rect class="wall" x="445" y="10" width="13" height="{bottom}" rx="6"/>
{ghost}<path class="route" pathLength="1" d="{path}"/>
<g class="flip" transform="translate({x:g},{y}) scale({facing:g},1)"><image href="flip-{pose}.svg" x="-34" y="-36" width="68" height="68"/></g>
<text x="8" y="{bottom + 36}">Start</text>{end_text}<text x="472" y="{bottom + 36}" text-anchor="end">Far</text>
</svg>"""


def lane_figure(pool, crossings, label, caption, end=1, end_label=""):
    return (f'<figure class="lane-figure">\n<div class="water-panel">\n<p class="chip">{pool} pool</p>\n'
            f"{lane_drawing(crossings, label, end, end_label)}\n</div>\n<figcaption>{caption}</figcaption>\n</figure>")


LANES = {
    "solved-20": lambda: lane_figure(
        "20 m", 2, "A 20 m pool. 40 m is two lengths and ends back at the Start wall.",
        "40 m is 2 lengths. You finish back at the start."),
    "exact-33": lambda: lane_figure(
        "33⅓ m", 3, "A 33⅓ m pool. 100 m is three lengths and ends at the Far wall.",
        "100 m is 3 lengths, so you finish across the pool."),
}


# MARK: The pool picker on the home page. Radio buttons and CSS, no script. Every number is the engine's.

PICKER_SET = "8x50m"
PICKER_POOLS = ["17.5m", "20m", "25yd", "25m", "33third", "50m"]
PICKER_START = ("20m", "match")


def count(number, noun):
    return f"{number} {noun}" + ("" if number == 1 else "s")


def changed(text, is_changed):
    return f"<mark>{text}</mark>" if is_changed else text


def badges(result):
    """Every change, in the words of the app (design.md §5, Badge)."""
    if result["exact"] and result["result"] == result["source"]:
        return '<span class="fits">Fits your pool</span>'

    def signed(value, more, less):
        return f"{value[1:]} {more if value[0] == '+' else less}"

    planned = int(result["source"].split(NBSP)[0])
    extra = result["reps"] - planned
    words = []
    if not result["exact"]:
        words.append(signed(result["deltaInMetres"], "more", "less") + (", over 10%" if result["over10Percent"] else ""))
    if extra:
        words.append(count(abs(extra), "more set" if extra > 0 else "fewer set"))
    if result["eachDelta"][0] in "+−":
        words.append(signed(result["eachDelta"], "longer each", "shorter each"))
    if result["restChangeSeconds"]:
        words.append(f'{abs(result["restChangeSeconds"])} s {"more" if result["restChangeSeconds"] > 0 else "less"} rest')
    return "".join(f"<span>{w}</span>" for w in words)


def picker():
    def value(pool):  # "17.5m" is not a valid part of a CSS selector without escaping.
        return pool.replace(".", "-")

    def result(pool, keep):
        return NUMBERS["sets"][f"{PICKER_SET}@{pool}"][keep]

    pools = "\n".join(
        f'<label><input type="radio" name="pool" value="{value(p)}"{" checked" if p == PICKER_START[0] else ""}>'
        f'<span>{NUMBERS["pools"][p]["own"]}</span></label>' for p in PICKER_POOLS)
    cards = []
    for keep, title in (("keep", "Keep 8 sets"), ("match", "Keep 400 m")):
        views = []
        for p in PICKER_POOLS:
            r = result(p, keep)
            distance, unit = r["repDistance"].split(NBSP)
            views.append(
                f'<span class="view" data-pool="{value(p)}"><span class="figure">{changed(r["reps"], r["reps"] != 8)} × '
                f'{changed(distance, r["eachDelta"][0] in "+−")} <small>{unit}</small></span>\n'
                f'<span>{count(r["lengthsPerRep"], "length")} each</span><span>{r["total"]} total</span>\n'
                f'<span class="badges">{badges(r)}</span></span>')
        cards.append(
            f'<label class="card"><input type="radio" name="keep" value="{keep}"{" checked" if keep == PICKER_START[1] else ""}>'
            f'<span class="card-title">{title}</span>\n' + "\n".join(views) + "</label>")
    lanes = []
    for p in PICKER_POOLS:
        for keep in ("keep", "match"):
            r = result(p, keep)
            own, each = NUMBERS["pools"][p]["own"], r["lengthsPerRep"]
            first = "far" if each % 2 else "start"
            lanes.append(
                f'<div class="view" data-pool="{value(p)}" data-keep="{keep}">\n<p class="chip">{own} pool</p>\n'
                f'<p class="lane-note">After {r["reps"]} sets you finish at the {r["finishWall"].lower()} wall</p>\n'
                + lane_drawing(each, f"The first set in a {own} pool: {count(each, 'length')}, ending at the {first} wall.")
                + "\n</div>")
    return f"""<div class="picker">
<fieldset class="pools"><legend>Your pool</legend>
{pools}
</fieldset>
<fieldset class="cards"><legend>What do you want to keep?</legend>
{chr(10).join(cards)}
</fieldset>
<div class="water-panel" aria-live="polite">
{chr(10).join(lanes)}
<p class="lane-foot">The lane shows the first set.</p>
</div>
</div>"""


def picker_css():
    """Shows the result that matches the two choices."""
    chosen = []
    for pool in PICKER_POOLS:
        key = pool.replace(".", "-")
        here = f'.picker:has([value="{key}"]:checked)'
        chosen.append(f'{here} .card [data-pool="{key}"]')
        chosen += [f'{here}:has([value="{keep}"]:checked) .water-panel [data-pool="{key}"][data-keep="{keep}"]'
                   for keep in ("keep", "match")]
    return ".picker .view { display: none; }\n" + ",\n".join(chosen) + " { display: block; }\n"


# MARK: Pictures of the app

SHOT_SIZE = (720, 1522)
SCREENS = {
    "pool": "OddPool with 8 × 50 m entered and a 20 m pool. The lane shows that 50 m stops mid-pool, and two cards offer 8 × 40 m or 10 × 40 m.",
    "strategies": "The same screen with Keep 400 m picked: 10 × 40 m, 2 lengths each, and You finish at the start wall.",
    "walls": "A whole workout in a 20 m pool: planned 1,200 m, you swim 1,200 m, finish at Start. Each set shows its lengths and its wall.",
    "deck": "Set 2 of 5 in large type on a dark screen: Freestyle, 10 × 40 m, 2 lengths each, 15 s rest, finish at Start.",
    "widgets": "An iPhone Home Screen with the OddPool widget: 20 m pool, 60 lengths, 1,200 m.",
}
# Still to be captured from the real app: name, width, height, description. Until site/assets/shots/<name>.webp
# exists, a draft shows a labelled stand-in and a live build leaves the picture out.
PLANNED_SHOTS = {
    "lock-screen": (900, 560, "The current set on an iPhone Lock Screen, with a Next set button."),
    "share-picture": (900, 560, "A converted workout shared as a picture."),
    "pace": (900, 560, "The Pace screen: 400 m in 8:00 is 2:00 per 100 m."),
}


def phone(name, eager=False):
    width, height = SHOT_SIZE
    loading = 'fetchpriority="high"' if eager else 'loading="lazy" decoding="async"'
    return (f'<div class="phone"><img src="shots/{name}.webp" alt="{SCREENS[name]}" width="{width}" height="{height}" {loading}></div>')


def planned_shot(name, stage):
    width, height, description = PLANNED_SHOTS[name]
    if (SHOTS / f"{name}.webp").is_file():
        return f'<img class="shot" src="shots/{name}.webp" alt="{description}" width="{width}" height="{height}" loading="lazy" decoding="async">'
    if stage != "draft":
        return ""
    return (f'<div class="shot placeholder" data-placeholder="{name}">'
            '<img src="flip-puzzled.svg" alt="" width="72" height="72">'
            f'<p><strong>Screenshot to come</strong><br>{width} × {height} px, {name}.webp</p></div>')


def halftone():
    """Dots that shrink away from the top right corner (design.md §4)."""
    dots = []
    for row in range(16):
        for column in range(16):
            size = 5.4 * (1 - math.hypot(15 - column, row) / 15)
            if size > 0.5:
                dots.append(f'<circle cx="{column * 14 + 9}" cy="{row * 14 + 7}" r="{size:.1f}"/>')
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 226 226" fill="#56dff4">{"".join(dots)}</svg>\n'


# MARK: Pages

def waves(curve, extra=""):
    """The waterline of the app icon, stretched across the page. Only the top edge gets an outline."""
    return (f'<svg class="waves{extra}" viewBox="0 0 1440 60" preserveAspectRatio="none" aria-hidden="true">'
            f'<path class="fill" d="{curve} V84 H-4 Z"/><path class="line" d="{curve}"/></svg>')


FRONT_WAVE = waves("M-4,30 C90,6 190,6 290,28 S480,52 590,30 S790,6 900,28 S1090,52 1190,30 S1370,10 1444,26")
BACK_WAVE = waves("M-4,26 C120,48 230,48 340,26 S560,6 680,28 S900,50 1010,28 S1240,8 1444,34", " back")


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
        "screenshot": [f"{config.BASE_URL}/shots/{name}.webp" for name in SCREENS],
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
        return ('<p class="get"><strong class="soon">Coming to the App Store</strong>'
                '<span class="note">Free, for iPhone with iOS 17 or later.</span></p>')
    return (f'<p class="get"><a class="button" href="{html.escape(config.APP_STORE_URL)}">Get OddPool free on the App Store</a>'
            '<span class="note">For iPhone with iOS 17 or later.</span></p>')


def app_panel(stage):
    """The closing panel of the home page and the guides."""
    return f"""<section class="app-panel">
<div>
<h2>Take your whole workout to the pool</h2>
<p>OddPool does this for every set at once, on your iPhone, with no connection. No ads, no account.</p>
{get_app(stage)}
</div>
{phone("strategies")}
</section>"""


def guide_list(page, pages):
    """Every guide but the page itself, each as a lane."""
    return '<ul class="lanes">\n' + "\n".join(
        f'<li><a href="{pages[g]["file"]}"><span class="mark" aria-hidden="true">{pages[g]["mark"]}</span>'
        f'<span>{pages[g]["link"]}</span></a></li>' for g in GUIDES if g != page["name"]) + "\n</ul>"


def fill(page, stage, pages):
    values = {
        "updated": dated(page),
        "get-app": get_app(stage),
        "app-panel": app_panel(stage),
        "email": html.escape(config.CONTACT_EMAIL),
        "publisher": html.escape(config.PUBLISHER),
        "guides": guide_list(page, pages),
        "picker": picker,
        "waves:front": FRONT_WAVE,
        "waves:back": BACK_WAVE,
        "phone:hero": phone("strategies", eager=True),
        **{f"phone:{name}": phone(name) for name in SCREENS},
        **{f"shot:{name}": planned_shot(name, stage) for name in PLANNED_SHOTS},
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
<a class="brand" href="./"><img src="icon.svg" alt="" width="44" height="44">OddPool</a>
<nav aria-label="Main"><a href="./#how">How it works</a><a href="./#guides">Guides</a><a href="support.html">Support</a></nav>
</header>
<div class="progress" aria-hidden="true"><span class="swum"></span><span class="swimmer"><img src="flip-pushoff.svg" alt="" width="40" height="40"></span></div>
<main id="content" class="{"home" if home else "page"}">
{crumbs}{body.strip()}
</main>
<footer>
<div class="far-wall">
{FRONT_WAVE}
<div class="wrap">
<p class="touch">This page is one length.<br>You finish at the far wall.</p>
<img class="flip-far" src="flip-landing.svg" alt="" width="132" height="132" loading="lazy">
</div>
</div>
<div class="wrap foot">
<nav aria-label="All pages"><ul>
{links}
</ul></nav>
<p class="note">A length is one crossing of the pool, wall to wall. OddPool converts distances. It does not coach.</p>
<p class="note">Last updated {dated(page)}.</p>
</div>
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


CHECK = ('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 16 16"><path d="M2.5,8.5 L6.5,12.5 L13.5,4" fill="none" '
         'stroke="#fff8e8" stroke-width="2.8" stroke-linecap="round" stroke-linejoin="round"/></svg>\n')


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
    style = (SITE / "assets" / "style.css").read_text(encoding="utf-8")
    (DIST / "style.css").write_text(style + "\n/* Written by build.py. */\n" + picker_css() + lane_motion(), encoding="utf-8")
    (DIST / "halftone.svg").write_text(halftone(), encoding="utf-8")
    (DIST / "check.svg").write_text(CHECK, encoding="utf-8")
    shutil.copytree(SHOTS, DIST / "shots", ignore=shutil.ignore_patterns("*.md"))
    for name in ASSETS:
        shutil.copyfile(SITE / "assets" / name, DIST / name)
    for name, source in ART.items():
        shutil.copyfile(ROOT / source, DIST / name)
    print(f"Built {len(pages)} pages into {DIST} ({stage}).")
    missing = [name for name in PLANNED_SHOTS if not (SHOTS / f"{name}.webp").is_file()]
    if missing:
        print("Screenshots still to come" + (", left out of this build: " if stage != "draft" else ": ") + ", ".join(missing))
    if unset:
        print("DRAFT ONLY. Still unset in site/config.py:\n  - " + "\n  - ".join(unset))
    return 0


if __name__ == "__main__":
    sys.exit(main())
