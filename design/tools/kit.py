#!/usr/bin/env python3
"""OddPool design kit: tokens, device sizes, drawing primitives, Flip and the canvas.

Shared by every mockup module. Design tooling only; Python standard library only.
"""
import os
from contextlib import contextmanager

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))

# --------------------------------------------------------------------------- tokens
BRAND = {
    "ink": "#101C34", "paper": "#FFF8E8", "water": "#56DFF4",
    "cap": "#FFDA44", "punch": "#FF795D", "night": "#081323",
}
# Additions proposed by design (not in app.md; owner to approve):
EXTRA = {
    "flip": "#2468E0",      # mascot body blue: 3.21:1 on Water lane
    "flipBelly": "#6FA8F7", # mascot belly highlight
    "flipShade": "#174BB0", # mascot halftone shading
    "surfaceDark": "#13233F",  # raised panel on Night
    "mist": "#A9B8D6",      # lighter outline on Night
    "go": "#9BE88E",        # buttons that open Deck
}
THEMES = {
    "light": dict(canvas=BRAND["paper"], surface=BRAND["paper"], text=BRAND["ink"],
                  textSecondary="rgba(16,28,52,0.72)", outline=BRAND["ink"], shadow=BRAND["ink"],
                  glass="rgba(255,255,255,0.78)", glassStroke="rgba(16,28,52,0.10)",
                  glassSel="rgba(16,28,52,0.08)", tabInactive="rgba(16,28,52,0.55)", statusInk=BRAND["ink"]),
    "dark": dict(canvas=BRAND["night"], surface=EXTRA["surfaceDark"], text=BRAND["paper"],
                 textSecondary="rgba(255,248,232,0.74)", outline=EXTRA["mist"], shadow="#000000",
                 glass="rgba(255,255,255,0.10)", glassStroke="rgba(255,255,255,0.14)",
                 glassSel="rgba(255,255,255,0.14)", tabInactive="rgba(255,248,232,0.6)", statusInk=BRAND["paper"]),
}
A11Y = dict(contrast=False, nocolor=False)  # Increase Contrast / Differentiate Without Color mockup passes
SPACE = dict(margin=16, gutter=12, rhythm=8, outline=2.5, corner=14, shadow=4, hit=44, deckButton=56)
TYPE = {
    "hero": dict(size=56, weight=900, note="48–64 pt, rounded heavy, tabular digits"),
    "panelHero": dict(size=36, weight=900, note="square panel numbers"),
    "heading": dict(size=22, weight=700),
    "body": dict(size=17, weight=500),
    "bodyStrong": dict(size=17, weight=700),
    "callout": dict(size=15, weight=600),
    "caption": dict(size=13, weight=700),
    "sticker": dict(size=12, weight=900, note="UPPERCASE, +1 tracking, stickers only"),
}
FONT = "ui-rounded, 'SF Pro Rounded', 'SF Pro Display', -apple-system, system-ui, sans-serif"



# --------------------------------------------------------------------------- devices
class Device:
    """An iPhone screen in points. island=True means Dynamic Island + home indicator."""

    def __init__(self, key, w, h, island, top, bottom, name):
        self.key, self.w, self.h, self.island = key, w, h, island
        self.top, self.bottom, self.name = top, bottom, name

    @property
    def compact(self):
        return self.h < 700

    @property
    def wide(self):
        return self.w > 420


DEVICES = {
    "375": Device("375", 375, 667, False, 20, 0, "iPhone SE (3rd gen)"),
    "393": Device("393", 393, 852, True, 59, 34, "iPhone 16 / 17"),
    "440": Device("440", 440, 956, True, 62, 34, "iPhone 16 / 17 Pro Max"),
    "852": Device("852", 852, 393, False, 0, 21, "iPhone 16 / 17 landscape"),
}
_STATE = {"device": DEVICES["393"]}


def dev():
    """The device currently being drawn."""
    return _STATE["device"]


def use_device(key):
    _STATE["device"] = DEVICES[key]


# --------------------------------------------------------------------------- primitives
def esc(s):
    return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")


def tw(s, size, weight=700):
    """Rough text width estimate for layout (rounded font)."""
    # Calibrated against SF Pro Rounded in the browser (2026-12-21).
    heavy = weight >= 800
    w = 0.0
    for ch in s:
        if ch.isdigit():
            w += 0.68 if heavy else 0.65
        elif ch == " ":
            w += 0.27
        elif ch in "×+−-":
            w += 0.68
        elif ch in "·.,:'":
            w += 0.26
        elif ch in "mwMW":
            w += 0.90 if heavy else 0.86
        elif ch in "⅓":
            w += 0.85
        elif ch in "ilj|":
            w += 0.27
        elif ch in "tfr":
            w += 0.38
        elif ch.isupper():
            w += 0.69 if heavy else 0.66
        else:
            w += 0.57 if heavy else 0.55
    return w * size


def text(x, y, s, size=17, weight=500, fill=BRAND["ink"], anchor="start", tabular=False, extra=""):
    num = "font-variant-numeric:tabular-nums;" if tabular else ""
    return (f'<text x="{x:.1f}" y="{y:.1f}" font-family="{FONT}" font-size="{size}" font-weight="{weight}" '
            f'fill="{fill}" text-anchor="{anchor}" style="{num}" {extra}>{esc(s)}</text>')


def rect(x, y, w, h, r=0, fill="none", stroke="none", sw=0, extra=""):
    return (f'<rect x="{x:.1f}" y="{y:.1f}" width="{w:.1f}" height="{h:.1f}" rx="{r}" fill="{fill}" '
            f'stroke="{stroke}" stroke-width="{sw}" {extra}/>')


@contextmanager
def use_a11y(contrast=False, nocolor=False):
    """Draw with Increase Contrast (solid secondary text, heavier outlines, no halftone) and/or
    Differentiate Without Color (shape cues added to colour-only signals). Restores tokens after."""
    saved = {k: dict(v) for k, v in THEMES.items()}
    old, old_outline = dict(A11Y), SPACE["outline"]
    A11Y.update(contrast=contrast, nocolor=nocolor)
    if contrast:
        for th in THEMES.values():
            th.update(textSecondary=th["text"], tabInactive=th["text"], glassStroke=th["text"])
        THEMES["dark"]["outline"] = BRAND["paper"]
        SPACE["outline"] = 3.5
    try:
        yield
    finally:
        for k, v in saved.items():
            THEMES[k].clear()
            THEMES[k].update(v)
        A11Y.update(old)
        SPACE["outline"] = old_outline


def panel(x, y, w, h, t, fill=None, shadow=True, r=SPACE["corner"], outline=None, sw=None):
    th = THEMES[t]
    sw = sw or SPACE["outline"]
    fill = fill or th["surface"]
    outline = outline or (BRAND["ink"] if fill in (BRAND["water"], BRAND["cap"], BRAND["punch"]) else th["outline"])
    out = ""
    if shadow:
        out += rect(x + SPACE["shadow"], y + SPACE["shadow"], w, h, r, fill=th["shadow"])
    out += rect(x, y, w, h, r, fill=fill, stroke=outline, sw=sw)
    return out


def badge(x, y, label, fill=BRAND["punch"], size=13):
    """Changed-value badge. (x, y) = left, vertical centre. Returns (svg, width)."""
    w = tw(label, size) + 18
    h = 24
    svg = rect(x, y - h / 2, w, h, h / 2, fill=fill, stroke=BRAND["ink"], sw=1.5)
    svg += text(x + w / 2, y + size * 0.36, label, size, 700, BRAND["ink"], "middle")
    return svg, w


def sticker(cx, cy, label, t, angle=-4, fill=None):
    th = THEMES[t]
    fill = fill or BRAND["paper"]
    w = tw(label, 12, 900) + 12 * 0.08 * len(label) + 20
    h = 24
    g = f'<g transform="rotate({angle} {cx} {cy})">'
    g += rect(cx - w / 2 + 2, cy - h / 2 + 2, w, h, 6, fill=th["shadow"])
    g += rect(cx - w / 2, cy - h / 2, w, h, 6, fill=fill, stroke=BRAND["ink"], sw=2)
    g += text(cx, cy + 4.5, label, 12, 900, BRAND["ink"], "middle", extra='letter-spacing="1"')
    return g + "</g>"


def chevron_down(x, y, color):
    return f'<path d="M{x-5},{y-2.5} L{x},{y+2.5} L{x+5},{y-2.5}" fill="none" stroke="{color}" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/>'


def pool_chip(x, y, label, t):
    w = tw(label, 15, 700) + 54
    h = 32
    out = rect(x + 3, y + 3, w, h, h / 2, fill=THEMES[t]["shadow"])
    out += rect(x, y, w, h, h / 2, fill=BRAND["cap"], stroke=BRAND["ink"], sw=2.5)
    out += text(x + 16, y + 21, label, 15, 700, BRAND["ink"])
    out += chevron_down(x + w - 20, y + 16, BRAND["ink"])
    return out, w


def check_circle(cx, cy, r=12, fill=BRAND["ink"], mark=BRAND["paper"]):
    return (f'<circle cx="{cx}" cy="{cy}" r="{r}" fill="{fill}"/>'
            f'<path d="M{cx-5},{cy} L{cx-1.5},{cy+4} L{cx+5.5},{cy-4}" fill="none" stroke="{mark}" '
            f'stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"/>')


def swap_icon(cx, cy, color):
    return (f'<g fill="none" stroke="{color}" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round">'
            f'<path d="M{cx-8},{cy-4} H{cx+7} M{cx+3},{cy-8} L{cx+7},{cy-4} L{cx+3},{cy}"/>'
            f'<path d="M{cx+8},{cy+4} H{cx-7} M{cx-3},{cy} L{cx-7},{cy+4} L{cx-3},{cy+8}"/></g>')


def plus_icon(cx, cy, color):
    return f'<path d="M{cx-6},{cy} H{cx+6} M{cx},{cy-6} V{cy+6}" stroke="{color}" stroke-width="2.6" stroke-linecap="round"/>'


def gear_icon(cx, cy, color):
    teeth = ""
    for i in range(8):
        a = i * 45
        teeth += (f'<rect x="{cx-2.2}" y="{cy-11}" width="4.4" height="5" rx="1.2" fill="{color}" '
                  f'transform="rotate({a} {cx} {cy})"/>')
    return teeth + f'<circle cx="{cx}" cy="{cy}" r="7.2" fill="none" stroke="{color}" stroke-width="2.6"/>' \
                   f'<circle cx="{cx}" cy="{cy}" r="2.4" fill="{color}"/>'


def button(x, y, w, label, t, kind="primary", icon=None, enabled=True):
    th = THEMES[t]
    h = 56
    filled = {"primary": BRAND["cap"], "go": EXTRA["go"]}.get(kind)
    fill = filled or th["surface"]
    outline = BRAND["ink"] if filled else th["outline"]
    color = BRAND["ink"] if filled else th["text"]
    if not enabled:  # disabled: no colour, quiet outline, secondary text (never a faded yellow)
        fill, outline, color = th["surface"], th["textSecondary"], th["textSecondary"]
    op = "" if enabled else ' opacity="0.6"'
    out = f"<g{op}>"
    out += rect(x + SPACE["shadow"], y + SPACE["shadow"], w, h, h / 2 if kind == "pill" else SPACE["corner"], fill=th["shadow"])
    out += rect(x, y, w, h, SPACE["corner"], fill=fill, stroke=outline, sw=SPACE["outline"])
    size = 17
    lw = tw(label, size, 800)
    if icon == "plus":
        total = lw + 22
        sx = x + (w - total) / 2
        out += plus_icon(sx + 7, y + h / 2, color)
        out += text(sx + 22, y + h / 2 + 6, label, size, 800, color)
    else:
        out += text(x + w / 2, y + h / 2 + 6, label, size, 800, color, "middle")
    return out + "</g>"


# --------------------------------------------------------------------------- Flip (direction A, Comic Print)
INK, PAPER, CAP, WATER, PUNCH = BRAND["ink"], BRAND["paper"], BRAND["cap"], BRAND["water"], BRAND["punch"]

POSE = {  # pupils (px, py), squash (sx, sy), rotation
    "idle": ((3, 0), (1, 1), 0), "pushoff": ((4, 0), (1.1, 0.92), -8), "turn": ((0, 1), (0.82, 1.04), 0),
    "landing": ((3, 1), (1.08, 0.9), 0), "puzzled": ((-3, -4), (1, 1), 7),
}


def wrap(inner, cx, cy, size, pose, facing, ghost):
    (_, (sx, sy), rot) = POSE[pose]
    s = size / 120.0
    fx = -1 if facing == "left" else 1
    tf = f"translate({cx},{cy}) scale({s * fx},{s}) rotate({rot}) scale({sx},{sy}) translate(-61,-62)"
    op = ' opacity="0.55"' if ghost else ""
    return f'<g transform="{tf}"{op}>{"".join(inner)}</g>'


def pose_extras(pose, line):
    """Speed lines, turn arrow, landing impact lines, question mark (shared by all Flips)."""
    behind, front = [], []
    if pose == "pushoff":
        for i, yy in enumerate((46, 64, 82)):
            behind.append(f'<path d="M{-16 - i * 3},{yy} H4" stroke="{line}" stroke-width="4" stroke-linecap="round"/>')
    if pose == "landing":
        for (x1, y1, x2, y2) in ((112, 48, 122, 42), (114, 64, 126, 64), (112, 80, 122, 86)):
            front.append(f'<path d="M{x1},{y1} L{x2},{y2}" stroke="{line}" stroke-width="4" stroke-linecap="round"/>')
    if pose == "turn":
        front.append(f'<path d="M30,10 Q61,-8 92,10" fill="none" stroke="{line}" stroke-width="4" stroke-linecap="round"/>'
                     f'<path d="M84,2 L93,10 L82,14" fill="none" stroke="{line}" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/>')
    if pose == "puzzled":
        front.append(f'<path d="M102,10 Q102,0 111,0 Q120,0 120,9 Q120,16 112,19 L112,25" fill="none" stroke="{line}" stroke-width="5" stroke-linecap="round"/>'
                     f'<circle cx="112" cy="34" r="3.2" fill="{line}"/>')
    return behind, front


def mouth(pose, line, w=4):
    if pose == "puzzled":
        return f'<path d="M54,84 q3.5,-3 7,0 t7,0" fill="none" stroke="{line}" stroke-width="{w}" stroke-linecap="round"/>'
    if pose == "pushoff":
        return f'<ellipse cx="62" cy="84" rx="3.6" ry="4.2" fill="{line}"/>'
    return f'<path d="M54,81 Q61,88 68,81" fill="none" stroke="{line}" stroke-width="{w}" stroke-linecap="round"/>'


def flip(cx, cy, size, pose="idle", facing="right", t="light", ghost=False, silhouette=None, lens=None):
    ink = silhouette or INK
    body = silhouette or EXTRA["flip"]
    belly = silhouette or EXTRA["flipBelly"]
    shade = silhouette or EXTRA["flipShade"]
    cap = silhouette or CAP
    lens = lens or (PAPER if silhouette != PAPER else INK)
    (px, py), _, _ = POSE[pose]
    behind, front = pose_extras(pose, PAPER if (t == "dark" and not silhouette) else ink)
    g = list(behind)
    if pose in ("idle", "pushoff", "landing"):
        g.append(f'<circle cx="12" cy="30" r="6" fill="{lens}" stroke="{ink}" stroke-width="3"/>'
                 f'<circle cx="21" cy="17" r="4" fill="{lens}" stroke="{ink}" stroke-width="2.6"/>')
    # fan tail with rays
    g.append(f'<path d="M28,62 C16,50 8,49 5,55 C10,63 10,71 5,79 C8,85 16,84 28,74 Z" fill="{body}" stroke="{ink}" stroke-width="5" stroke-linejoin="round"/>')
    if not silhouette:
        g.append(f'<path d="M11,60 L24,66 M11,77 L24,71" stroke="{ink}" stroke-width="2.5" stroke-linecap="round"/>')
    # rounded spikes
    for (a, b, c) in (((97, 52), (106, 56), (97, 60)), ((42 - 5, 102), (42, 111), (42 + 5, 102)),
                      ((60 - 5, 103), (60, 112), (60 + 5, 103)), ((78 - 5, 102), (78, 111), (78 + 5, 102))):
        g.append(f'<path d="M{a[0]},{a[1]} L{b[0]},{b[1]} L{c[0]},{c[1]}" fill="{body}" stroke="{ink}" stroke-width="4.5" stroke-linejoin="round"/>')
    g.append(rect(24, 32, 74, 72, 26, fill=body, stroke=ink, sw=6))
    if not silhouette:
        g.append(f'<ellipse cx="61" cy="95" rx="25" ry="7.5" fill="{belly}"/>')
        for row, yy in enumerate(range(72, 98, 6)):        # halftone shading, lower right
            for col, xx in enumerate(range(80, 94, 6)):
                r = max(0.6, 2.2 - 0.25 * row - 0.2 * col)
                g.append(f'<circle cx="{xx}" cy="{yy}" r="{r:.2f}" fill="{shade}"/>')
    # small cap with band and highlight
    g.append(f'<path d="M30,50 C30,16 92,16 92,50 Q61,43 30,50 Z" fill="{cap}" stroke="{ink}" stroke-width="6" stroke-linejoin="round"/>')
    if not silhouette:
        g.append(f'<path d="M42,30 Q50,23 60,22" fill="none" stroke="{PAPER}" stroke-width="3.5" stroke-linecap="round"/>')
    # oversized goggles
    g.append(f'<path d="M24,62 H98" stroke="{ink}" stroke-width="6" stroke-linecap="round"/>')
    for gx in (46, 76):
        g.append(f'<circle cx="{gx}" cy="62" r="15" fill="{lens}" stroke="{ink}" stroke-width="6"/>')
        if not silhouette:
            g.append(f'<circle cx="{gx + px}" cy="{62 + py}" r="6" fill="{INK}"/><circle cx="{gx + px + 2.2}" cy="{62 + py - 2.4}" r="1.8" fill="{PAPER}"/>')
    if not silhouette:
        g.append(f'<ellipse cx="35" cy="80" rx="5" ry="3" fill="{PUNCH}"/><ellipse cx="87" cy="80" rx="5" ry="3" fill="{PUNCH}"/>')
        g.append(mouth(pose, INK))
    # crooked fin
    g.append(f'<path d="M95,82 L106,78 L103,87 L111,93 L95,95 Z" fill="{body}" stroke="{ink}" stroke-width="5" stroke-linejoin="round"/>')
    g += front
    return wrap(g, cx, cy, size, pose, facing, ghost)


def background(t):
    """Paper canvas with halftone bursts at two corners only; the centre stays clean."""
    if A11Y["contrast"]:
        return ""
    color = WATER
    op = 0.55 if t == "light" else 0.22
    out = [f'<g fill="{color}" opacity="{op}">']
    dv = dev()
    for (ox, oy, R) in ((dv.w, 30, 190), (0, dv.h - 52, 170)):
        for yy in range(0, dv.h, 9):
            for xx in range(0, dv.w, 9):
                sx = xx + (4.5 if (yy // 9) % 2 else 0)
                dist = ((sx - ox) ** 2 + (yy - oy) ** 2) ** 0.5
                if dist < R:
                    r = 3.3 * (1 - dist / R)
                    if r > 0.35:
                        out.append(f'<circle cx="{sx}" cy="{yy}" r="{r:.2f}"/>')
    out.append("</g>")
    return "".join(out)


# --------------------------------------------------------------------------- document
def defs():
    fades = "".join(
        f'<linearGradient id="fade-{t}" x1="0" y1="0" x2="0" y2="1">'
        f'<stop offset="0" stop-color="{THEMES[t]["canvas"]}" stop-opacity="0"/>'
        f'<stop offset="1" stop-color="{THEMES[t]["canvas"]}" stop-opacity="1"/></linearGradient>'
        for t in THEMES)
    return ('<defs><filter id="glassShadow" x="-10%" y="-30%" width="120%" height="160%">'
            '<feDropShadow dx="0" dy="6" stdDeviation="9" flood-color="#101C34" flood-opacity="0.12"/></filter>'
            + fades + '</defs>')


def svg_doc(w, h, body, bg, title):
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}" '
            f'role="img" aria-label="{esc(title)}">\n<title>{esc(title)}</title>\n{defs()}\n'
            f'<rect width="{w}" height="{h}" fill="{bg}"/>\n{body}\n</svg>\n')


def svg_body(doc):
    """The drawable content of an svg_doc() result, to reuse a whole screen underneath an overlay."""
    return doc.split("\n", 4)[4].rsplit("\n</svg>", 1)[0]
