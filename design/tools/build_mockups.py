#!/usr/bin/env python3
"""Generate OddPool Phase 1 SVG mockups from one set of design tokens.

Usage (from repo root):  python3 -I design/tools/build_mockups.py
Writes into design/tokens, design/flip, design/components, design/screens/convert.
Design tooling only; not shipped in the app. Python standard library only.
"""
import json
import math
import os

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

W, H = 393, 852  # iPhone 16/17 points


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


def panel(x, y, w, h, t, fill=None, shadow=True, r=SPACE["corner"], outline=None, sw=SPACE["outline"]):
    th = THEMES[t]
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
    fill = BRAND["cap"] if kind == "primary" else th["surface"]
    outline = BRAND["ink"] if kind == "primary" else th["outline"]
    color = BRAND["ink"] if kind == "primary" else th["text"]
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


def flip(cx, cy, size, pose="idle", facing="right", t="light", ghost=False, silhouette=None):
    ink = silhouette or INK
    body = silhouette or EXTRA["flip"]
    belly = silhouette or EXTRA["flipBelly"]
    shade = silhouette or EXTRA["flipShade"]
    cap = silhouette or CAP
    lens = PAPER if silhouette != PAPER else INK
    (px, py), _, _ = POSE[pose]
    behind, front = pose_extras(pose, ink)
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
    color = WATER
    op = 0.55 if t == "light" else 0.22
    out = [f'<g fill="{color}" opacity="{op}">']
    for (ox, oy, R) in ((393, 30, 190), (0, 800, 170)):
        for yy in range(0, 852, 9):
            for xx in range(0, 393, 9):
                sx = xx + (4.5 if (yy // 9) % 2 else 0)
                d = ((sx - ox) ** 2 + (yy - oy) ** 2) ** 0.5
                if d < R:
                    r = 3.3 * (1 - d / R)
                    if r > 0.35:
                        out.append(f'<circle cx="{sx}" cy="{yy}" r="{r:.2f}"/>')
    out.append("</g>")
    return "".join(out)


# --------------------------------------------------------------------------- chrome
def status_bar(t):
    c = THEMES[t]["statusInk"]
    out = text(54, 37, "9:41", 17, 600, c, "middle")
    out += rect(134.5, 11, 124, 37, 18.5, fill="#000")
    # signal
    for i, hgt in enumerate((4, 6.5, 9, 11.5)):
        out += rect(296 + i * 5, 32 - hgt, 3.2, hgt, 1, fill=c)
    # wifi
    out += (f'<g fill="none" stroke="{c}" stroke-width="2.1" stroke-linecap="round">'
            f'<path d="M321,24.5 Q328.5,18 336,24.5"/><path d="M324,27.8 Q328.5,24 333,27.8"/></g>'
            f'<circle cx="328.5" cy="31" r="1.6" fill="{c}"/>')
    # battery
    out += rect(342, 21, 25, 12.5, 3.8, fill="none", stroke=c, sw=1.2, extra='opacity="0.45"')
    out += rect(344, 23, 21, 8.5, 2.4, fill=c)
    out += rect(368.5, 25, 1.8, 4.5, 0.9, fill=c, extra='opacity="0.45"')
    return out


def toolbar(t, mode="Quick"):
    th = THEMES[t]
    out = rect(16, 60, 196, 36, 18, fill=th["glass"], stroke=th["glassStroke"], sw=1)
    sel_x = 19 if mode == "Quick" else 113
    out += rect(sel_x, 63, 94, 30, 15, fill=th["surface"] if t == "light" else "rgba(255,255,255,0.18)",
                stroke=th["glassStroke"], sw=1)
    out += text(66, 83, "Quick", 15, 700 if mode == "Quick" else 500, th["text"], "middle")
    out += text(160, 83, "Workout", 15, 700 if mode == "Workout" else 500, th["text"], "middle")
    out += f'<circle cx="355" cy="78" r="22" fill="{th["glass"]}" stroke="{th["glassStroke"]}" stroke-width="1"/>'
    out += gear_icon(355, 78, th["text"])
    return out


def tab_icon(kind, cx, cy, c):
    if kind == "convert":
        return swap_icon(cx, cy, c)
    if kind == "saved":
        return (f'<path d="M{cx-7},{cy-10} H{cx+7} V{cy+10} L{cx},{cy+5} L{cx-7},{cy+10} Z" fill="none" '
                f'stroke="{c}" stroke-width="2.2" stroke-linejoin="round"/>')
    return (f'<circle cx="{cx}" cy="{cy+1.5}" r="9" fill="none" stroke="{c}" stroke-width="2.2"/>'
            f'<path d="M{cx},{cy+1.5} V{cy-4} M{cx-3},{cy-10.5} H{cx+3}" stroke="{c}" stroke-width="2.2" stroke-linecap="round"/>')


def tab_bar(t, active="Convert"):
    th = THEMES[t]
    x, y, w, h = 20, 766, 353, 60
    out = f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="30" fill="{th["glass"]}" stroke="{th["glassStroke"]}" stroke-width="1" filter="url(#glassShadow)"/>'
    tabs = [("Convert", "convert"), ("Saved", "saved"), ("Pace", "pace")]
    seg = (w - 8) / 3
    for i, (label, kind) in enumerate(tabs):
        tx = x + 4 + i * seg
        is_active = label == active
        if is_active:
            out += rect(tx, y + 4, seg, h - 8, 26, fill=th["glassSel"])
        c = th["text"] if is_active else th["tabInactive"]
        out += tab_icon(kind, tx + seg / 2, y + 23, c)
        out += text(tx + seg / 2, y + 48, label, 10, 700 if is_active else 600, c, "middle")
    out += rect(129.5, 838, 134, 5, 2.5, fill=th["statusInk"])
    return out


def defs():
    return ('<defs><filter id="glassShadow" x="-10%" y="-30%" width="120%" height="160%">'
            '<feDropShadow dx="0" dy="6" stdDeviation="9" flood-color="#101C34" flood-opacity="0.12"/></filter></defs>')


def svg_doc(w, h, body, bg, title):
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}" '
            f'role="img" aria-label="{esc(title)}">\n<title>{esc(title)}</title>\n{defs()}\n'
            f'<rect width="{w}" height="{h}" fill="{bg}"/>\n{body}\n</svg>\n')


def screen(t, body, title, active="Convert"):
    th = THEMES[t]
    return svg_doc(W, H, background(t) + status_bar(t) + body + tab_bar(t, active), th["canvas"], title)


# --------------------------------------------------------------------------- lane
LANE = dict(x=16, y=242, w=361, h=140)


def lane_panel(t, state):
    """state: 'problem' (50 m ends mid-pool) or 'resolved' (back at start)."""
    x, y, w, h = LANE["x"], LANE["y"], LANE["w"], LANE["h"]
    ink = BRAND["ink"]
    out = panel(x, y, w, h, t, fill=BRAND["water"])
    left, right = x + 34, x + w - 34          # inner wall faces
    top, bot = y + 50, y + h - 26
    # lane ropes (edge decoration only)
    for yy in (top - 8, bot + 6):
        for i in range(17):
            fx = left + 6 + i * ((right - left - 12) / 16)
            out += f'<circle cx="{fx:.1f}" cy="{yy}" r="2.6" fill="{BRAND["paper"]}" stroke="{ink}" stroke-width="1.3"/>'
    # walls
    out += rect(left - 10, top - 16, 10, bot - top + 30, 4, fill=ink)
    out += rect(right, top - 16, 10, bot - top + 30, 4, fill=ink)
    out += text(left - 5, y + h - 6, "Start", 13, 700, ink, "middle")
    out += text(right + 5, y + h - 6, "Far", 13, 700, ink, "middle")
    rows = [top + 8, top + 30, top + 52]
    L, R = left + 18, right - 18
    mid = (L + R) / 2

    def seg(x1, x2, yy, dashed=False):
        d = ' stroke-dasharray="2 7"' if dashed else ""
        return f'<path d="M{x1:.1f},{yy} H{x2:.1f}" stroke="{ink}" stroke-width="3" stroke-linecap="round"{d}/>'

    def turn(xx, y1, y2, side):
        r = (y2 - y1) / 2
        sweep = 1 if side == "right" else 0
        return (f'<path d="M{xx:.1f},{y1} A{r},{r} 0 0 {sweep} {xx:.1f},{y2}" fill="none" stroke="{ink}" '
                f'stroke-width="3" stroke-linecap="round"/>')

    if state == "problem":
        out += text(x + 16, y + 30, "50 m ends mid-pool", 17, 800, ink)
        out += seg(L, R, rows[0]) + turn(R, rows[0], rows[1], "right")
        out += seg(R, L, rows[1]) + turn(L, rows[1], rows[2], "left")
        out += seg(L, mid, rows[2]) + seg(mid + 16, R, rows[2], dashed=True)
        out += flip(mid + 6, rows[2] - 4, 40, "puzzled", "right", t, ghost=True)
        out += text(mid, y + h - 6, "10 m", 13, 700, ink, "middle", True)
    else:
        out += text(x + 16, y + 30, "Back at start", 17, 800, ink)
        out += text(x + w - 16, y + 30, "Showing 1 rep of 8", 13, 600, ink, "end")
        r1, r2 = top + 12, top + 46
        out += seg(L + 30, R, r1) + turn(R, r1, r2, "right")
        out += seg(R, L + 46, r2)
        out += f'<path d="M{L + 54:.1f},{r2 - 6} L{L + 46:.1f},{r2} L{L + 54:.1f},{r2 + 6}" fill="none" stroke="{ink}" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/>'
        out += flip(L + 10, r2 - 2, 40, "landing", "left", t)
    return out


def lane_panel_reps(t, reps):
    return lane_panel(t, "resolved").replace("Showing 1 rep of 8", f"Showing 1 rep of {reps}")


# --------------------------------------------------------------------------- screen parts
def header(t):
    th = THEMES[t]
    out = toolbar(t)
    chip, _ = pool_chip(16, 110, "20 m pool", t)
    out += chip
    out += sticker(338, 126, "SAMPLE", t)
    # hero target
    out += text(16, 206, "8 × 50", 56, 900, th["text"], tabular=True)
    out += text(16 + tw("8 × 50", 56, 900) + 6, 206, "m", 32, 900, th["text"])
    out += text(16, 228, "Freestyle · 15 s rest", 15, 600, th["textSecondary"])
    return out


def hero_with_marks(x, y, parts, size, t, color, unit_size=None, mark_t=None):
    """parts: list of (text, changed). Changed parts get a Punch marker behind them."""
    out = ""
    pad = round(size * 0.12)      # marker padding around a changed value
    gap = round(size * 0.16)      # space between parts
    cx = x
    for i, (s, changed) in enumerate(parts):
        wdt = tw(s, size, 900)
        if changed:
            if i > 0:
                cx += pad
            out += rect(cx - pad, y - size * 0.80, wdt + 2 * pad, size * 0.94, 8, fill=BRAND["punch"], stroke=BRAND["ink"], sw=1.5)
        out += text(cx, y, s, size, 900, BRAND["ink"] if changed else color, tabular=True)
        cx += wdt + (pad if changed else 0) + gap
    if unit_size:
        out += text(cx - gap + max(4, gap * 0.6), y, "m", unit_size, 900, color)
    return out


def square_panel(x, y, t, title, parts, lengths, total, badge_label):
    th = THEMES[t]
    w, h = 174.5, 174
    out = panel(x, y, w, h, t)
    out += text(x + 14, y + 30, title, 17, 700, th["text"])
    out += hero_with_marks(x + 14, y + 84, parts, 28, t, th["text"], unit_size=18)
    out += text(x + 14, y + 110, lengths, 15, 600, th["textSecondary"])
    out += text(x + 14, y + 154, total, 17, 900, th["text"], tabular=True)
    b, _ = badge(x + 14 + tw(total, 17, 900) + 10, y + 148, badge_label)
    out += b
    return out


def expanded_panel(t, kind):
    th = THEMES[t]
    x, y, w, h = 16, 398, 361, 210
    out = panel(x, y, w, h, t, fill=BRAND["water"])
    ink = BRAND["ink"]
    if kind == "keep":
        title, parts, total = "Keep reps", [("8", False), ("×", False), ("40", True)], "320 m total"
        badges = ["Each rep 10 m shorter"]
        tail_badge = ("80 m short", True)
    else:
        title, parts, total = "Match distance", [("10", True), ("×", False), ("40", True)], "400 m total"
        badges = ["2 more reps", "30 s more rest"]
        tail_badge = ("Matches the plan", False)
    out += text(x + 18, y + 34, title, 17, 700, ink)
    out += check_circle(x + w - 30, y + 28)
    out += hero_with_marks(x + 18, y + 98, parts, 56, t, ink, unit_size=32)
    out += text(x + 18, y + 126, "2 lengths each · 15 s rest", 17, 600, ink)
    bx = x + 18
    for b in badges:
        svg, bw = badge(bx, y + 152, b)
        out += svg
        bx += bw + 8
    out += text(x + 18, y + 190, total, 17, 900, ink, tabular=True)
    tx = x + 18 + tw(total, 17, 900) + 10
    if tail_badge[1]:
        svg, _ = badge(tx, y + 184, tail_badge[0])
        out += svg
    else:
        out += check_circle(tx + 9, y + 184, 9)
        out += text(tx + 24, y + 190, tail_badge[0], 15, 700, ink)
    # finish wall with text equivalent
    fy = y + 126  # finish wall shares the "lengths each" row so the total row never collides
    out += text(x + w - 18, fy, "Ends at Start", 15, 800, ink, "end")
    ax = x + w - 18 - tw("Ends at Start", 15, 800) - 12
    out += (f'<path d="M{ax + 6},{fy - 5} H{ax - 8} M{ax - 3},{fy - 10} L{ax - 8},{fy - 5} L{ax - 3},{fy}" '
            f'fill="none" stroke="{ink}" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/>')
    return out


def alt_tile(t, kind):
    th = THEMES[t]
    x, y, w, h = 16, 622, 361, 52
    out = panel(x, y, w, h, t)
    if kind == "match":
        title, value = "Match distance", "10 × 40 m · 400 m"
    else:
        title, value = "Keep reps", "8 × 40 m · 320 m"
    out += text(x + 16, y + 32, title, 15, 700, th["text"])
    out += text(x + w - 48, y + 32, value, 15, 600, th["textSecondary"], "end", True)
    out += swap_icon(x + w - 24, y + 26, th["text"])
    return out


def actions(t, enabled=True, y=690):
    return (button(16, y, 132, "Add a set", t, "secondary", icon="plus") +
            button(160, y, 217, "Save plan", t, "primary", enabled=enabled))


# --------------------------------------------------------------------------- screens
def convert_choose(t):
    th = THEMES[t]
    body = header(t) + lane_panel(t, "problem")
    body += square_panel(16, 398, t, "Keep reps", [("8", False), ("×", False), ("40", True)], "2 lengths each", "320 m", "80 m short")
    body += square_panel(202.5, 398, t, "Match distance", [("10", True), ("×", False), ("40", True)], "2 lengths each", "400 m", "2 more reps")
    body += text(W / 2, 610, "Pick one to see where you finish.", 15, 600, th["textSecondary"], "middle")
    body += actions(t, enabled=False)
    return screen(t, body, "Convert — sample loaded, choose a strategy")


def convert_selected(t, kind):
    body = header(t) + (lane_panel_reps(t, 8 if kind == "keep" else 10))
    body += expanded_panel(t, kind)
    body += alt_tile(t, "match" if kind == "keep" else "keep")
    body += actions(t, enabled=True)
    label = "Keep reps" if kind == "keep" else "Match distance"
    return screen(t, body, f"Convert — {label} selected")


# --------------------------------------------------------------------------- sheets
def luminance(hex_):
    hex_ = hex_.lstrip("#")
    ch = [int(hex_[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    lin = [c / 12.92 if c <= 0.03928 else ((c + 0.055) / 1.055) ** 2.4 for c in ch]
    return 0.2126 * lin[0] + 0.7152 * lin[1] + 0.0722 * lin[2]


def contrast(a, b):
    la, lb = sorted((luminance(a), luminance(b)), reverse=True)
    return (la + 0.05) / (lb + 0.05)


def blend(fg, bg, alpha):
    f = [int(fg.lstrip("#")[i:i + 2], 16) for i in (0, 2, 4)]
    b = [int(bg.lstrip("#")[i:i + 2], 16) for i in (0, 2, 4)]
    return "#" + "".join(f"{round(fc * alpha + bc * (1 - alpha)):02X}" for fc, bc in zip(f, b))


CONTRAST_PAIRS = [
    ("Ink on Paper", BRAND["ink"], BRAND["paper"], "body", 4.5),
    ("Ink on Water", BRAND["ink"], BRAND["water"], "body", 4.5),
    ("Ink on Cap", BRAND["ink"], BRAND["cap"], "body", 4.5),
    ("Ink on Punch", BRAND["ink"], BRAND["punch"], "body", 4.5),
    ("Ink 72% on Paper (secondary)", blend(BRAND["ink"], BRAND["paper"], 0.72), BRAND["paper"], "body", 4.5),
    ("Paper on Night", BRAND["paper"], BRAND["night"], "body", 4.5),
    ("Paper on Surface Dark", BRAND["paper"], EXTRA["surfaceDark"], "body", 4.5),
    ("Paper 74% on Night (secondary)", blend(BRAND["paper"], BRAND["night"], 0.74), BRAND["night"], "body", 4.5),
    ("Mist outline on Night", EXTRA["mist"], BRAND["night"], "graphic", 3.0),
    ("Flip Blue on Water (mascot vs lane)", EXTRA["flip"], BRAND["water"], "graphic", 3.0),
    ("Water panel on Night", BRAND["water"], BRAND["night"], "graphic", 3.0),
    ("Cap on Paper (chip fill, has ink outline)", BRAND["cap"], BRAND["paper"], "graphic", 1.0),
    ("Punch on Water (changed marker on selected panel, has ink outline)", BRAND["punch"], BRAND["water"], "graphic", 1.0),
]


def tokens_sheet():
    w, h = 960, 640
    out = text(40, 60, "OddPool tokens", 34, 900, BRAND["ink"])
    out += text(40, 88, "Sunday sports comic. From app.md §06; blue, surface and mist are proposed additions.", 15, 600, THEMES["light"]["textSecondary"])
    sw = [("Ink", BRAND["ink"], "Type, outlines, hard shadows"), ("Paper", BRAND["paper"], "Canvas, export"),
          ("Water", BRAND["water"], "Lane, selected panels"), ("Cap", BRAND["cap"], "Primary action, mascot cap"),
          ("Punch", BRAND["punch"], "Changed-value badge"), ("Night", BRAND["night"], "Dark canvas"),
          ("Flip Blue*", EXTRA["flip"], "Mascot body"), ("Surface Dark*", EXTRA["surfaceDark"], "Dark panels"),
          ("Mist*", EXTRA["mist"], "Dark outlines")]
    for i, (name, hx, use) in enumerate(sw):
        cx = 40 + (i % 5) * 180
        cy = 120 + (i // 5) * 170
        out += panel(cx, cy, 156, 90, "light", fill=hx)
        out += text(cx, cy + 116, name, 17, 800, BRAND["ink"])
        out += text(cx, cy + 136, hx, 13, 600, BRAND["ink"], tabular=True)
        out += text(cx, cy + 154, use, 13, 500, THEMES["light"]["textSecondary"])
    y0 = 470
    out += text(40, y0, "Type (SF Pro Rounded)", 17, 800, BRAND["ink"])
    out += text(40, y0 + 62, "1,200", 56, 900, BRAND["ink"], tabular=True)
    out += text(220, y0 + 62, "Hero 56 heavy", 13, 600, THEMES["light"]["textSecondary"])
    out += text(40, y0 + 100, "Two lengths each", 22, 700, BRAND["ink"])
    out += text(40, y0 + 128, "You'll finish across the pool.", 17, 500, BRAND["ink"])
    out += text(40, y0 + 150, "Caption 13 bold", 13, 700, BRAND["ink"])
    out += sticker(330, y0 + 140, "SAMPLE", "light")
    out += text(500, y0, "Space and shape", 17, 800, BRAND["ink"])
    specs = ["16 pt margins · 12 pt gutters · 8 pt rhythm", "2.5 pt ink outlines · 14 pt corners",
             "4 pt hard offset shadow (no blur)", "44 pt min target · 56 pt deck buttons"]
    for i, s in enumerate(specs):
        out += text(500, y0 + 30 + i * 24, s, 15, 600, BRAND["ink"])
    out += panel(500, y0 + 118, 120, 48, "light")
    out += panel(640, y0 + 118, 120, 48, "light", fill=BRAND["water"])
    out += text(560, y0 + 148, "Panel", 15, 700, BRAND["ink"], "middle")
    out += text(700, y0 + 148, "Selected", 15, 700, BRAND["ink"], "middle")
    return svg_doc(w, h, out, BRAND["paper"], "OddPool design tokens")


def flip_sheet():
    w, h = 960, 560
    ink = BRAND["ink"]
    out = text(40, 60, "Flip", 34, 900, ink)
    out += text(40, 88, "Puffy round body · halftone shading · cheeks · small cap with shine · crooked fin · two-bubble wake", 15, 600, THEMES["light"]["textSecondary"])
    poses = ["idle", "pushoff", "turn", "landing", "puzzled"]
    names = ["Idle", "Push-off", "Turn", "Landing", "Puzzled"]
    for i, (p, n) in enumerate(zip(poses, names)):
        cx = 120 + i * 180
        out += panel(cx - 75, 120, 150, 170, "light", fill=BRAND["water"])
        out += flip(cx, 200, 112, p)
        out += text(cx, 316, n, 17, 800, ink, "middle")
    out += text(40, 380, "Silhouette (widgets, tinted modes)", 17, 800, ink)
    out += flip(110, 460, 96, "idle", silhouette=ink)
    out += flip(230, 460, 96, "idle", silhouette=EXTRA["flip"])
    out += text(420, 380, "Size test", 17, 800, ink)
    for i, sz in enumerate((64, 44, 32, 24)):
        out += flip(450 + i * 90, 460, sz, "idle")
        out += text(450 + i * 90, 520, f"{sz} pt", 13, 700, ink, "middle", True)
    return svg_doc(w, h, out, BRAND["paper"], "Flip mascot poses")


def components_sheet():
    w, h = 960, 700
    t = "light"
    ink = BRAND["ink"]
    out = text(40, 60, "Components", 34, 900, ink)
    out += text(40, 100, "Pool chip", 15, 800, ink)
    chip, _ = pool_chip(40, 114, "20 m pool", t)
    out += chip
    chip2, _ = pool_chip(170, 114, "33⅓ m pool", t)
    out += chip2
    out += text(360, 100, "Sticker", 15, 800, ink)
    out += sticker(410, 130, "SAMPLE", t)
    out += text(520, 100, "Changed badge", 15, 800, ink)
    b1, bw = badge(520, 130, "80 m short")
    b2, _ = badge(528 + bw, 130, "2 more reps")
    out += b1 + b2
    out += text(40, 200, "Panels", 15, 800, ink)
    out += panel(40, 214, 170, 90, t)
    out += text(125, 264, "Default", 15, 700, ink, "middle")
    out += panel(230, 214, 170, 90, t, fill=BRAND["water"])
    out += text(315, 264, "Selected", 15, 700, ink, "middle")
    # pressed: sunk 3 pt into shadow, shadow shrinks
    out += rect(424 + 4, 214 + 4, 170, 90, 14, fill=ink)
    out += rect(424 + 3, 214 + 3, 170, 90, 14, fill=BRAND["paper"], stroke=ink, sw=2.5)
    out += text(512, 264, "Pressed (−3 pt)", 15, 700, ink, "middle")
    out += f'<g opacity="0.4">{panel(614, 214, 170, 90, t)}</g>'
    out += text(699, 264, "Disabled", 15, 700, ink, "middle", extra='opacity="0.4"')
    out += text(40, 350, "Buttons", 15, 800, ink)
    out += button(40, 364, 200, "Save plan", t, "primary")
    out += button(260, 364, 150, "Add a set", t, "secondary", icon="plus")
    out += button(430, 364, 200, "Save plan", t, "primary", enabled=False)
    out += text(40, 470, "Stamp (save / pin)", 15, 800, ink)
    out += sticker(110, 510, "SAVED", t, angle=-8, fill=BRAND["cap"])
    out += sticker(220, 510, "PINNED", t, angle=6, fill=BRAND["cap"])
    out += text(340, 470, "Strategy panel", 15, 800, ink)
    out += square_panel(340, 484, t, "Keep reps", [("8", False), ("×", False), ("40", True)], "2 lengths each", "320 m", "80 m short")
    out += text(560, 470, "Icons", 15, 800, ink)
    out += swap_icon(580, 510, ink) + gear_icon(630, 510, ink) + plus_icon(680, 510, ink) + check_circle(730, 510)
    out += tab_icon("saved", 780, 510, ink) + tab_icon("pace", 830, 510, ink)
    return svg_doc(w, h, out, BRAND["paper"], "OddPool components")


def contrast_md():
    lines = ["# Contrast audit", "", "Generated by `design/tools/build_mockups.py`. WCAG 2.x ratios.",
             "Body text needs ≥ 4.5:1; large text and essential graphics ≥ 3:1. Rows marked *outline* rely on the 2.5 pt ink outline, not fill contrast.", "",
             "| Pair | Foreground | Background | Ratio | Need | Result |", "| ---- | ---------- | ---------- | ----: | ---: | ------ |"]
    for name, fg, bg, kind, need in CONTRAST_PAIRS:
        r = contrast(fg, bg)
        res = "outline" if need <= 1.0 else ("pass" if r >= need else "**FAIL**")
        need_s = "—" if need <= 1.0 else f"{need}:1"
        lines.append(f"| {name} | `{fg}` | `{bg}` | {r:.2f}:1 | {need_s} | {res} |")
    lines += ["", "Increase Contrast: secondary text switches to 100% Ink/Paper; Mist outline switches to Paper.", ""]
    return "\n".join(lines)


def tokens_json():
    return json.dumps({"version": "0.1-draft", "brand": BRAND, "proposedAdditions": EXTRA, "themes": THEMES,
                       "space": SPACE, "type": TYPE, "fontFamily": "SF Pro Rounded (system .rounded design)"}, indent=2)


# --------------------------------------------------------------------------- main
def write(rel, content):
    path = os.path.join(ROOT, rel)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w") as f:
        f.write(content)
    return rel


def main():
    out = [
        write("tokens/tokens.json", tokens_json()),
        write("tokens/contrast.md", contrast_md()),
        write("tokens/tokens-sheet.svg", tokens_sheet()),
        write("flip/flip-sheet.svg", flip_sheet()),
        write("components/components-sheet.svg", components_sheet()),
    ]
    for p in ("idle", "pushoff", "turn", "landing", "puzzled"):
        out.append(write(f"flip/flip-{p}.svg", svg_doc(240, 240, flip(120, 124, 200, p), "none", f"Flip {p}")))
    for t in ("light", "dark"):
        out.append(write(f"screens/convert/convert-choose-393-{t}.svg", convert_choose(t)))
        out.append(write(f"screens/convert/convert-keepreps-393-{t}.svg", convert_selected(t, "keep")))
        out.append(write(f"screens/convert/convert-match-393-{t}.svg", convert_selected(t, "match")))
    print("\n".join(out))


if __name__ == "__main__":
    main()
