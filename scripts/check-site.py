#!/usr/bin/env python3
"""Check the built website (site/dist) and the App Store text. Standard library only.

    python3 scripts/check-site.py              after a draft build
    python3 scripts/check-site.py --prelaunch  also fail on any placeholder except the App Store link
    python3 scripts/check-site.py --release    also fail on every placeholder and any draft page

--dir and --metadata point the checks at copies, e.g. to prove that a check catches a mistake.
Prints each problem and exits 1 if there are any.
"""
import argparse
import json
import re
import sys
import xml.etree.ElementTree as ET
from html.parser import HTMLParser
from pathlib import Path
from urllib.parse import unquote, urlsplit

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "site"))
import config  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
TITLE_LENGTH = range(30, 61)
DESCRIPTION_LENGTH = range(70, 161)
ANSWER_WORDS = range(40, 61)
# agents.md §3. The one exception is the App Store keyword field, which nobody sees (owner, 2026-12-22).
FORBIDDEN_WORD = re.compile(r"\blaps?\b", re.I)
KEYWORD_LIMIT = 100  # Bytes, for each language (App Store Connect, Platform version information).
CATEGORY_WORDS = {"health", "fitness", "utilities"}
PLACEHOLDER = re.compile(r"[^\s\"'<>]*(?:example\.invalid|NOT-SET)[^\s\"'<>]*|\{\{[^}]*\}\}", re.I)
UNPROVEN_KEYS = {"aggregateRating", "review", "award", "interactionStatistic"}
VOID = {"area", "base", "br", "col", "embed", "hr", "img", "input", "link", "meta", "source", "track", "wbr"}
# Attributes that make a browser fetch something, by tag. Plain links and canonical URLs do not.
FETCHES = {
    "img": ["src", "srcset"], "script": ["src"], "iframe": ["src"], "source": ["src", "srcset"], "video": ["src", "poster"],
    "audio": ["src"], "embed": ["src"], "object": ["data"], "image": ["href", "xlink:href"], "use": ["href", "xlink:href"],
    "track": ["src"], "input": ["src"], "form": ["action"],
}
LINK_FETCHES = {"stylesheet", "icon", "apple-touch-icon", "preload", "modulepreload", "prefetch", "preconnect", "dns-prefetch", "manifest"}


def squash(text):
    return re.sub(r"\s+", " ", text).strip()  # \s covers the non-breaking space too.


class Page(HTMLParser):
    """Collects what the checks need from one HTML file."""

    def __init__(self, path):
        super().__init__(convert_charrefs=True)
        self.path, self.name = path, path.name
        self.lang, self.meta, self.canonical = None, {}, None
        self.titles, self.headings, self.ids, self.links = [], [], [], []
        self.fetches, self.images, self.json_ld, self.problems = [], [], [], []
        self.analytics = 0
        self.answers, self.faq, self.styles = [], [], []
        self.text, self.attribute_text = [], []
        self.stack, self.capture = [], []
        self.source = path.read_text(encoding="utf-8")
        self.feed(self.source)
        self.close()

    def handle_starttag(self, tag, attrs):
        a = {key: value or "" for key, value in attrs}
        classes = a.get("class", "").split()
        if tag == "html":
            self.lang = a.get("lang")
        if "id" in a:
            self.ids.append(a["id"])
        if tag == "meta":
            self.meta.setdefault(a.get("name") or a.get("property") or "charset", []).append(a.get("content", ""))
            if "http-equiv" in a:
                self.problems.append("uses meta http-equiv")
        if tag == "link":
            rel = set(a.get("rel", "").split())
            if "canonical" in rel:
                self.canonical = a.get("href")
            if rel & LINK_FETCHES:
                self.fetches.append(a.get("href", ""))
        if tag in ("a", "area") and "href" in a:
            self.links.append(a["href"])
        for name in FETCHES.get(tag, []):
            if name in a:
                self.fetches += [part.split()[0] for part in a[name].split(",") if part.split()] if name == "srcset" else [a[name]]
        if "ping" in a:
            self.problems.append("a link uses ping, which sends a request")
        if tag == "img":
            self.images.append(a)
        if tag == "script" and a.get("src") == config.ANALYTICS_SCRIPT and "defer" in a:
            self.analytics += 1
        elif tag == "script" and a.get("type") != "application/ld+json":
            self.problems.append("has a script other than the visit counter; pages must work without any")
        if any(key.startswith("on") for key in a):
            self.problems.append(f"<{tag}> has an inline script handler")
        if "style" in a:
            self.styles.append(a["style"])
        self.attribute_text += [a[key] for key in ("alt", "title", "aria-label", "content") if a.get(key)]
        if tag in VOID:
            return
        self.stack.append((tag, classes, a.get("id")))
        in_faq = any(entry[2] == "questions" for entry in self.stack)
        wanted = (tag in ("title", "h1", "h2", "h3", "h4", "h5", "h6", "style") or "answer" in classes
                  or a.get("type") == "application/ld+json" or (in_faq and tag == "p"))
        if wanted:
            self.capture.append((len(self.stack), tag, classes, in_faq, []))

    def handle_data(self, data):
        for entry in self.capture:
            entry[4].append(data)
        if not any(tag in ("script", "style") for tag, _, _ in self.stack):
            self.text.append(data)

    def handle_endtag(self, tag):
        if tag in VOID:
            return
        if not self.stack or self.stack[-1][0] != tag:
            # SVG shapes close themselves; anything else out of order is a mistake.
            self.problems.append(f"</{tag}> does not match the open tag")
            return
        while self.capture and self.capture[-1][0] == len(self.stack):
            _, name, classes, in_faq, parts = self.capture.pop()
            raw = "".join(parts)
            if name == "title" and not any(entry[0] == "svg" for entry in self.stack):
                self.titles.append(squash(raw))
            elif name == "script":
                self.json_ld.append(raw)
            elif name == "style":
                self.styles.append(raw)
            elif re.fullmatch(r"h[1-6]", name):
                self.headings.append((int(name[1]), squash(raw)))
                if in_faq and name == "h3":
                    self.faq.append([squash(raw), ""])
            elif in_faq and name == "p" and self.faq:
                self.faq[-1][1] = squash(self.faq[-1][1] + " " + raw)
            if "answer" in classes:
                self.answers.append(squash(raw))
        self.stack.pop()

    def handle_startendtag(self, tag, attrs):
        self.handle_starttag(tag, attrs)
        if tag not in VOID:
            self.handle_endtag(tag)


class Checker:
    def __init__(self, folder, stage):
        self.folder, self.stage, self.problems = folder, stage, []

    def fail(self, where, message):
        self.problems.append(f"{where}: {message}")

    def run(self):
        paths = sorted(self.folder.glob("*.html"))
        if not paths:
            self.fail(str(self.folder), "no pages here; run python3 site/build.py first")
            return
        self.pages = {path.name: Page(path) for path in paths}
        index = self.pages.get("index.html")
        if not index or not index.canonical:
            self.fail("index.html", "missing, or has no canonical URL")
            return
        self.base = index.canonical.rstrip("/")
        for page in self.pages.values():
            self.check_head(page)
            self.check_content(page)
            self.check_links(page)
            self.check_json_ld(page)
            for problem in page.problems:
                self.fail(page.name, problem)
        self.check_unique()
        self.check_stylesheets()
        self.check_crawler_files()
        self.check_words()
        if self.stage:
            self.check_ready()

    def url(self, page):
        return f"{self.base}/" if page.name == "index.html" else f"{self.base}/{page.name}"

    def one(self, page, name):
        values = page.meta.get(name, [])
        if len(values) != 1 or not values[0].strip():
            self.fail(page.name, f"needs exactly one {name}, found {len(values)}")
            return ""
        return values[0]

    def check_head(self, page):
        if page.lang != "en-GB":
            self.fail(page.name, f"html lang is {page.lang!r}, not 'en-GB'")
        if len(page.titles) != 1:
            self.fail(page.name, f"needs one <title>, found {len(page.titles)}")
        title = page.titles[0] if page.titles else ""
        description = self.one(page, "description")
        if len(title) not in TITLE_LENGTH:
            self.fail(page.name, f"title is {len(title)} characters, wanted {TITLE_LENGTH.start} to {TITLE_LENGTH.stop - 1}")
        if len(description) not in DESCRIPTION_LENGTH:
            self.fail(page.name, f"description is {len(description)} characters, wanted "
                                 f"{DESCRIPTION_LENGTH.start} to {DESCRIPTION_LENGTH.stop - 1}")
        self.one(page, "viewport")
        if page.canonical != self.url(page):
            self.fail(page.name, f"canonical is {page.canonical}, not {self.url(page)}")
        for name, expected in (("og:title", title), ("og:description", description), ("og:url", self.url(page))):
            if self.one(page, name) != expected:
                self.fail(page.name, f"{name} does not match the page")
        image = self.one(page, "og:image")
        if not image.startswith(self.base + "/") or not (self.folder / image[len(self.base) + 1:]).is_file():
            self.fail(page.name, f"og:image {image} is not one of the site's files")

    def check_content(self, page):
        levels = [level for level, _ in page.headings]
        if levels.count(1) != 1:
            self.fail(page.name, f"needs one h1, found {levels.count(1)}")
        for before, after in zip([0] + levels, levels):
            if after > before + 1:
                self.fail(page.name, f"heading level jumps from h{before} to h{after}")
        for image in page.images:
            if "alt" not in image or not image.get("width") or not image.get("height"):
                self.fail(page.name, f"image {image.get('src')} needs alt, width and height")
        for name in {name for name in page.ids if page.ids.count(name) > 1}:
            self.fail(page.name, f"id {name!r} is used twice")
        for answer in page.answers:
            words = len(re.sub(r"(?<=\d) (?=(?:m|yd|s|km)\b)", "", answer).split())
            if words not in ANSWER_WORDS:
                self.fail(page.name, f"opening answer is {words} words, wanted {ANSWER_WORDS.start} to {ANSWER_WORDS.stop - 1}")

    def check_links(self, page):
        for href in page.links:
            parts = urlsplit(href)
            if parts.scheme in ("http", "https", "mailto"):
                continue
            if parts.scheme or parts.netloc or parts.path.startswith("/"):
                self.fail(page.name, f"link {href} must be relative or https")
                continue
            path = unquote(parts.path)
            name = page.name if not path else "index.html" if path == "./" else path
            if not (self.folder / name).is_file():
                self.fail(page.name, f"broken link {href}")
            elif parts.fragment and (name not in self.pages or unquote(parts.fragment) not in self.pages[name].ids):
                self.fail(page.name, f"link {href} points to a part of the page that is not there")
        if page.analytics != 1:
            self.fail(page.name, f"loads the visit counter {page.analytics} times, wanted once")
        for reference in page.fetches:
            # Vercel serves the counter itself, so it is not in the folder.
            if reference != config.ANALYTICS_SCRIPT:
                self.check_fetch(page.name, reference)
        for style in page.styles:
            self.check_css(page.name, style)
        inbound = [p.name for p in self.pages.values() if p is not page and
                   any(urlsplit(h).path in ((page.name,) if page.name != "index.html" else ("./",)) for h in p.links)]
        if not inbound:
            self.fail(page.name, "no other page links here")

    def check_fetch(self, where, reference):
        parts = urlsplit(reference)
        if parts.scheme or parts.netloc:
            self.fail(where, f"loads {reference}; the site may only load its own files")
        elif not (self.folder / unquote(parts.path)).is_file():
            self.fail(where, f"missing file {reference}")

    def check_css(self, where, css):
        if "@import" in css:
            self.fail(where, "CSS uses @import")
        for reference in re.findall(r"url\(\s*['\"]?([^'\")]+)", css):
            if not reference.startswith("#"):
                self.check_fetch(where, reference)

    def check_stylesheets(self):
        for path in list(self.folder.glob("*.css")) + list(self.folder.glob("*.svg")):
            text = path.read_text(encoding="utf-8")
            self.check_css(path.name, text)
            if path.suffix == ".svg" and re.search(r"<script|href=\"(?!#)", text):
                self.fail(path.name, "SVG has a script or loads another file")

    def check_json_ld(self, page):
        blocks = []
        for raw in page.json_ld:
            try:
                blocks.append(json.loads(raw))
            except json.JSONDecodeError as error:
                self.fail(page.name, f"JSON-LD does not parse: {error}")
        types = [block.get("@type") for block in blocks]
        for key in sorted(set(self.keys(blocks)) & UNPROVEN_KEYS):
            self.fail(page.name, f"JSON-LD has {key}, but the app has none")
        for block in blocks:
            if block.get("@context") != "https://schema.org":
                self.fail(page.name, "JSON-LD @context is not https://schema.org")
        wanted = ["MobileApplication"] if page.name == "index.html" else ["BreadcrumbList"]
        wanted += ["FAQPage"] if page.faq else []
        if sorted(types, key=str) != sorted(wanted):
            self.fail(page.name, f"JSON-LD types are {types}, wanted {wanted}")
            return
        by_type = dict(zip(types, blocks))
        if "FAQPage" in by_type:
            marked = [[squash(q["name"]), squash(q["acceptedAnswer"]["text"])] for q in by_type["FAQPage"]["mainEntity"]]
            if marked != page.faq:
                different = next((m for m, v in zip(marked, page.faq) if m != v), None)
                self.fail(page.name, f"FAQ markup differs from the page text, at {different or 'the number of questions'}")
        if "BreadcrumbList" in by_type:
            items = by_type["BreadcrumbList"]["itemListElement"]
            if [i["item"] for i in items] != [f"{self.base}/", self.url(page)] or [i["position"] for i in items] != [1, 2]:
                self.fail(page.name, "breadcrumb markup does not lead from Home to this page")
        if "MobileApplication" in by_type and not by_type["MobileApplication"].get("name"):
            self.fail(page.name, "MobileApplication has no name")

    def keys(self, value):
        if isinstance(value, dict):
            for key, inner in value.items():
                yield key
                yield from self.keys(inner)
        elif isinstance(value, list):
            for inner in value:
                yield from self.keys(inner)

    def check_unique(self):
        for label, read in (("title", lambda p: p.titles[:1]), ("description", lambda p: p.meta.get("description", [])[:1]),
                            ("h1", lambda p: [text for level, text in p.headings if level == 1])):
            seen = {}
            for page in self.pages.values():
                for text in read(page):
                    if text in seen:
                        self.fail(page.name, f"same {label} as {seen[text]}")
                    seen[text] = page.name
        questions = {}
        for page in self.pages.values():
            for question, _ in page.faq:
                if question in questions:
                    self.fail(page.name, f"question {question!r} is already on {questions[question]}")
                questions[question] = page.name

    def check_crawler_files(self):
        wanted = sorted(self.url(page) for page in self.pages.values())
        try:
            tree = ET.parse(self.folder / "sitemap.xml")
            listed = sorted(e.text for e in tree.iter("{http://www.sitemaps.org/schemas/sitemap/0.9}loc"))
            if listed != wanted:
                self.fail("sitemap.xml", "does not list exactly the pages that exist")
        except (OSError, ET.ParseError) as error:
            self.fail("sitemap.xml", str(error))
        robots = self.read("robots.txt")
        if self.stage and (f"Sitemap: {self.base}/sitemap.xml" not in robots or re.search(r"^Disallow: */", robots, re.M)):
            self.fail("robots.txt", "must allow crawling and name the sitemap")
        llms = self.read("llms.txt")
        if not llms.startswith("# "):
            self.fail("llms.txt", "must start with a # title")
        for url in re.findall(r"\]\(([^)]+)\)", llms):
            if url not in wanted:
                self.fail("llms.txt", f"links to {url}, which is not a page here")

    def read(self, name):
        path = self.folder / name
        if not path.is_file():
            self.fail(name, "missing")
            return ""
        return path.read_text(encoding="utf-8")

    def check_words(self):
        for page in self.pages.values():
            text = squash(" ".join(page.text + page.attribute_text + page.json_ld))
            self.check_copy(page.name, text)
        self.check_copy("llms.txt", self.read("llms.txt"))

    def check_copy(self, where, text):
        match = FORBIDDEN_WORD.search(text)
        if match:
            self.fail(where, f"uses the word {match.group()!r} near '{text[max(0, match.start() - 30):match.end() + 20]}'; say length")
        if "\u2014" in text or "!" in text:
            self.fail(where, "has an em dash or an exclamation mark")

    def check_ready(self):
        for path in sorted(self.folder.iterdir()):
            if path.suffix in (".html", ".txt", ".xml", ".css", ".svg"):
                found = sorted(set(PLACEHOLDER.findall(path.read_text(encoding="utf-8"))))
                if found:
                    self.fail(path.name, "placeholder left: " + ", ".join(found))
        for page in self.pages.values():
            if page.meta.get("oddpool-build") != [self.stage]:
                self.fail(page.name, f"was not built with --{self.stage}")
            if "robots" in page.meta:
                self.fail(page.name, "has a robots tag, so search engines may leave it out")


def check_metadata(path, fail):
    """Every ```store block: `name max=N unit=characters|bytes`, checked against its limit.

    `keywords` is the field for the primary language; `keywords-<locale>` is one for another language.
    """
    text = path.read_text(encoding="utf-8") if path.is_file() else ""
    found = re.findall(r"^```store ([\w-]+) max=(\d+) unit=(characters|bytes)\n(.*?)\n```$", text, re.M | re.S)
    blocks = {name: (int(limit), unit, body) for name, limit, unit, body in found}
    if not blocks:
        fail(path.name, "has no store blocks to check")
        return
    if len(blocks) != len(re.findall(r"^```store", text, re.M)):
        fail(path.name, "a store block is repeated or badly formed, so it was not checked")
    print(f"{path.name}:")
    for name, (limit, unit, body) in blocks.items():
        size = len(body.encode("utf-8")) if unit == "bytes" else len(body)
        is_keywords = name.startswith("keywords")
        print(f"  {name}: {size} of {limit} {unit}")
        if size > limit:
            fail(path.name, f"{name} is {size} {unit}, over the limit of {limit}")
        if is_keywords and (limit, unit) != (KEYWORD_LIMIT, "bytes"):
            fail(path.name, f"{name} must be marked max={KEYWORD_LIMIT} unit=bytes")
        if not is_keywords and FORBIDDEN_WORD.search(body):
            fail(path.name, f"{name} uses the word 'lap'; only the hidden keyword fields may")
        if "\u2014" in body or "!" in body:
            fail(path.name, f"{name} has an em dash or an exclamation mark")
        if not name.startswith(("description", "review-notes")) and "\n" in body:
            fail(path.name, f"{name} must be one line")
    missing = {"name", "subtitle", "promotional-text", "keywords", "description"} - blocks.keys()
    if missing:
        fail(path.name, f"missing blocks: {', '.join(sorted(missing))}")
        return
    visible = set(re.findall(r"\w+", (blocks["name"][2] + " " + blocks["subtitle"][2]).lower())) | CATEGORY_WORDS
    for name, (_, _, body) in blocks.items():
        if name.startswith("keywords"):
            check_keywords(name, body.split(","), visible, lambda message: fail(path.name, message))


def check_keywords(name, keywords, visible, fail):
    """Apple's search page: no repeats, plurals count as repeats, no words from the name, subtitle or category."""
    def singular(word):
        return re.sub(r"s$", "", word.lower())

    taken = {singular(word) for word in visible}
    for word in keywords:
        if word != word.strip() or len(word) < 3:
            fail(f"{name}: {word!r} has spaces around it or is under 3 characters")
        if singular(word) in taken:
            fail(f"{name}: {word!r} is already in the name, subtitle, category or this field")
        taken.add(singular(word))


def main():
    parser = argparse.ArgumentParser(description="Check the built website and the App Store text.")
    group = parser.add_mutually_exclusive_group()
    group.add_argument("--prelaunch", dest="stage", action="store_const", const="prelaunch")
    group.add_argument("--release", dest="stage", action="store_const", const="release")
    parser.add_argument("--dir", type=Path, default=ROOT / "site" / "dist")
    parser.add_argument("--metadata", type=Path, default=ROOT / "docs" / "release" / "store-metadata.md")
    options = parser.parse_args()
    checker = Checker(options.dir, options.stage)
    checker.run()
    check_metadata(options.metadata, checker.fail)
    for problem in checker.problems:
        print(f"FAIL {problem}")
    if checker.problems:
        print(f"{len(checker.problems)} problems.")
        return 1
    print(f"OK: {len(checker.pages)} pages pass" + (f" for {options.stage}." if options.stage else ". Draft only: run with --release before going live."))
    return 0


if __name__ == "__main__":
    sys.exit(main())
