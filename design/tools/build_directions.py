#!/usr/bin/env python3
"""Generate three alternate design directions for OddPool (round 2).

Each direction redesigns Flip, the app background and panel material, then renders the
same Convert screens and a Flip sheet so the directions can be compared like for like.

Usage (from repo root):  python3 -I design/tools/build_directions.py
Writes into design/directions/<direction>/. Python standard library only.
"""
import copy
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import build_mockups as bm  # noqa: E402  (shared primitives, layout and screens)

OUT = os.path.join(bm.ROOT, "directions")
INK = bm.BRAND["ink"]
PAPER = bm.BRAND["paper"]
CAP = bm.BRAND["cap"]
WATER = bm.BRAND["water"]
PUNCH = bm.BRAND["punch"]

ORIG_THEMES = copy.deepcopy(bm.THEMES)
ORIG_SPACE = copy.deepcopy(bm.SPACE)
ORIG_PANEL = bm.panel
CFG = {}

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


# =========================================================================== A · Comic Print
def flip_a(cx, cy, size, pose="idle", facing="right", t="light", ghost=False, silhouette=None):
    ink = silhouette or INK
    body = silhouette or "#2468E0"
    belly = silhouette or "#6FA8F7"
    shade = silhouette or "#174BB0"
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
    g.append(bm.rect(24, 32, 74, 72, 26, fill=body, stroke=ink, sw=6))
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


def bg_a(t):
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


# =========================================================================== B · Pool Day
B_LINE = "#0E3A8C"


def flip_b(cx, cy, size, pose="idle", facing="right", t="light", ghost=False, silhouette=None):
    line = silhouette or B_LINE
    body = silhouette or "#2E7BF0"
    belly = silhouette or "#A6D0FF"
    cap = silhouette or CAP
    lens = "#CFF6FC" if not silhouette else (PAPER if silhouette != PAPER else INK)
    (px, py), _, _ = POSE[pose]
    behind, front = pose_extras(pose, line)
    g = list(behind)
    if pose in ("idle", "pushoff", "landing"):
        for (bx, by, br) in ((12, 30, 6.5), (22, 15, 4.2)):
            g.append(f'<circle cx="{bx}" cy="{by}" r="{br}" fill="#FFFFFF" stroke="{line}" stroke-width="2.6"/>')
            if not silhouette:
                g.append(f'<circle cx="{bx - br * 0.35}" cy="{by - br * 0.35}" r="{br * 0.28}" fill="{line}" opacity="0.35"/>')
    g.append(f'<path d="M26,60 C14,44 4,48 6,60 C7,66 7,70 6,76 C4,88 14,92 26,76 Z" fill="{body}" stroke="{line}" stroke-width="4.5" stroke-linejoin="round"/>')
    for (bx, by, br) in ((40, 103, 5), (52, 105, 5), (64, 105, 5), (76, 103, 5), (100, 48, 4.5), (101, 60, 4.5)):
        g.append(f'<circle cx="{bx}" cy="{by}" r="{br}" fill="{body}" stroke="{line}" stroke-width="3.5"/>')
    g.append(bm.rect(22, 30, 78, 74, 34, fill=body, stroke=line, sw=4.5))
    if not silhouette:
        g.append(f'<ellipse cx="61" cy="92" rx="27" ry="10.5" fill="{belly}"/>')
    g.append(f'<path d="M30,49 C30,13 92,13 92,49 Q61,42 30,49 Z" fill="{cap}" stroke="{line}" stroke-width="4.5" stroke-linejoin="round"/>')
    if not silhouette:
        g.append(f'<path d="M36,36 Q61,27 86,36" fill="none" stroke="#FFFFFF" stroke-width="5" stroke-linecap="round"/>')
    g.append(f'<path d="M22,62 H100" stroke="{line}" stroke-width="5" stroke-linecap="round"/>')
    for gx in (45, 77):
        g.append(f'<circle cx="{gx}" cy="62" r="16" fill="{lens}" stroke="{line}" stroke-width="5"/>')
        if not silhouette:
            g.append(f'<circle cx="{gx + px}" cy="{62 + py}" r="7.5" fill="#0B1B3A"/>'
                     f'<circle cx="{gx + px + 2.6}" cy="{62 + py - 2.8}" r="2.6" fill="#FFFFFF"/>'
                     f'<circle cx="{gx + px - 2.4}" cy="{62 + py + 2.6}" r="1.1" fill="#FFFFFF"/>')
    if not silhouette:
        g.append(f'<ellipse cx="33" cy="81" rx="5.5" ry="3.4" fill="#FF9E9E"/><ellipse cx="89" cy="81" rx="5.5" ry="3.4" fill="#FF9E9E"/>')
        g.append(mouth(pose, "#0B1B3A", 3.6))
    g.append(f'<path d="M96,80 C104,76 110,78 106,85 C111,89 110,96 97,95 Z" fill="{body}" stroke="{line}" stroke-width="4" stroke-linejoin="round"/>')
    g += front
    return wrap(g, cx, cy, size, pose, facing, ghost)


def bg_b(t):
    """Pool-tile floor: pale aqua with a 28 pt tile grid."""
    line = "#C3EAF2" if t == "light" else "#0C3452"
    out = [f'<g stroke="{line}" stroke-width="1.2">']
    for x in range(0, 394, 28):
        out.append(f'<path d="M{x + 0.5},0 V852"/>')
    for y in range(0, 853, 28):
        out.append(f'<path d="M0,{y + 0.5} H393"/>')
    out.append("</g>")
    return "".join(out)


# =========================================================================== C · Lane Line
def flip_c(cx, cy, size, pose="idle", facing="right", t="light", ghost=False, silhouette=None):
    ink = silhouette or INK
    body = silhouette or "#1F5FD1"
    cap = silhouette or CAP
    lens = PAPER if silhouette != PAPER else INK
    (px, py), _, _ = POSE[pose]
    behind, front = pose_extras(pose, ink)
    g = list(behind)
    if pose in ("idle", "pushoff", "landing"):
        g.append(f'<circle cx="12" cy="30" r="5.5" fill="none" stroke="{ink}" stroke-width="3"/>'
                 f'<circle cx="21" cy="17" r="3.5" fill="none" stroke="{ink}" stroke-width="3"/>')
    g.append(f'<path d="M26,58 L7,46 L7,84 L26,74 Z" fill="{body}" stroke="{ink}" stroke-width="5" stroke-linejoin="round"/>')
    saw = "M30,100 " + " ".join(f"L{30 + 6 * i + 3},{108 if i % 2 == 0 else 100}" for i in range(0, 20, 1) if 30 + 6 * i + 3 <= 92)
    teeth = []
    xx = 32
    while xx + 8 <= 92:
        teeth.append(f"M{xx},100 L{xx + 4},108 L{xx + 8},100")
        xx += 10
    g.append(f'<path d="{" ".join(teeth)}" fill="{body}" stroke="{ink}" stroke-width="4" stroke-linejoin="round"/>')
    g.append(f'<path d="M96,44 L105,49 L96,54 M96,58 L105,63 L96,68" fill="{body}" stroke="{ink}" stroke-width="4" stroke-linejoin="round"/>')
    g.append(bm.rect(24, 34, 72, 68, 12, fill=body, stroke=ink, sw=5))
    g.append(f'<path d="M24,56 V46 Q24,24 46,24 H74 Q96,24 96,46 V56 Z" fill="{cap}" stroke="{ink}" stroke-width="5" stroke-linejoin="round"/>')
    if not silhouette:
        g.append(f'<path d="M60,24 V55" stroke="{ink}" stroke-width="3"/>')
    g.append(f'<path d="M24,68 H96" stroke="{ink}" stroke-width="5"/>')
    for gx in (47, 75):
        g.append(f'<circle cx="{gx}" cy="68" r="13" fill="{lens}" stroke="{ink}" stroke-width="5"/>')
        if not silhouette:
            g.append(f'<circle cx="{gx + px}" cy="{68 + py}" r="4.6" fill="{INK}"/>')
    if not silhouette:
        if pose == "puzzled":
            g.append(f'<path d="M55,90 L67,87" stroke="{INK}" stroke-width="4" stroke-linecap="round"/>')
        elif pose == "pushoff":
            g.append(f'<rect x="58" y="86" width="7" height="7" rx="2" fill="{INK}"/>')
        else:
            g.append(f'<path d="M55,88 H67" stroke="{INK}" stroke-width="4" stroke-linecap="round"/>')
    g.append(f'<path d="M93,82 L105,80 L101,89 L109,95 L93,95 Z" fill="{body}" stroke="{ink}" stroke-width="4.5" stroke-linejoin="round"/>')
    g += front
    return wrap(g, cx, cy, size, pose, facing, ghost)


def bg_c(t):
    """Cool canvas with the pool-floor lane line: a stripe ending in a T at the wall."""
    fill = "#101C34" if t == "light" else "#FFFFFF"
    op = 0.055 if t == "light" else 0.05
    return (f'<g fill="{fill}" opacity="{op}">'
            f'<rect x="176" y="96" width="41" height="640" rx="4"/>'
            f'<rect x="96" y="700" width="201" height="41" rx="4"/></g>')


# =========================================================================== directions
DIRECTIONS = {
    "a-comic-print": dict(
        name="A · Comic Print",
        flipNote="Puffy round body · halftone shading · cheeks · small cap with shine · crooked fin",
        pitch="Closest to the brief, done bolder. Rounder, puffier Flip with cheeks, a smaller cap and halftone shading. Paper canvas with halftone bursts at two corners; the centre stays clean for numbers.",
        flip=flip_a, bg=bg_a, corner=14, outline=2.5, shadow=4,
        themes={"light": {}, "dark": {}},
    ),
    "b-pool-day": dict(
        name="B · Pool Day",
        flipNote="Bath-toy body · puff bumps · tinted lenses with sparkles · navy line, no black ink",
        pitch="Softer and friendlier. Flip becomes a bath-toy pufferfish: very round body, puff bumps, tinted goggle lenses, blue line instead of black ink. Background is a pale pool-tile floor; cards are rounder with aqua shadows.",
        flip=flip_b, bg=bg_b, corner=20, outline=2.2, shadow=4,
        themes={"light": dict(canvas="#E4F7FB", surface="#FFFDF7", shadow="#9FD9E4"),
                "dark": dict(canvas="#06243A", surface="#0B2F4C", outline="#8FCBE0", shadow="#02121F")},
    ),
    "c-lane-line": dict(
        name="C · Lane Line",
        flipNote="Built from squares and circles · flat cap · sawtooth spikes · works as icon and widget",
        pitch="Sporty and minimal. Flip is a geometric glyph built from squares and circles, so the same drawing works as app icon and widget. Cool white canvas with the pool-floor lane line and T; flat panels, no hard shadows.",
        flip=flip_c, bg=bg_c, corner=12, outline=2, shadow=0,
        themes={"light": dict(canvas="#F3F6F9", surface="#FFFFFF", shadow="none"),
                "dark": dict(canvas="#0A111D", surface="#141E2F", outline="#7F8EA8", shadow="none")},
    ),
}


def panel(x, y, w, h, t, fill=None, shadow=True, r=None, outline=None, sw=None):
    return ORIG_PANEL(x, y, w, h, t, fill, shadow and CFG["shadow"] > 0,
                      CFG["corner"] if r is None else r, outline, CFG["outline"] if sw is None else sw)


def screen(t, body, title, active="Convert"):
    th = bm.THEMES[t]
    return bm.svg_doc(bm.W, bm.H, CFG["bg"](t) + bm.status_bar(t) + body + bm.tab_bar(t, active), th["canvas"], title)


def apply(cfg):
    CFG.clear()
    CFG.update(cfg)
    bm.THEMES.clear()
    bm.THEMES.update(copy.deepcopy(ORIG_THEMES))
    for t, over in cfg["themes"].items():
        bm.THEMES[t].update(over)
    bm.SPACE.clear()
    bm.SPACE.update(ORIG_SPACE)
    bm.SPACE["corner"] = cfg["corner"]
    bm.SPACE["outline"] = cfg["outline"]
    bm.SPACE["shadow"] = cfg["shadow"]
    bm.flip = cfg["flip"]
    bm.panel = panel
    bm.screen = screen


def write(rel, content):
    path = os.path.join(OUT, rel)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w") as f:
        f.write(content)
    return os.path.relpath(path, bm.ROOT)


def main():
    done = []
    for key, cfg in DIRECTIONS.items():
        apply(cfg)
        sheet = bm.flip_sheet().replace(
            "Square pufferfish · oversized goggles · yellow cap · one crooked fin · two-bubble wake", cfg["flipNote"])
        done.append(write(f"{key}/flip-sheet.svg", sheet))
        done.append(write(f"{key}/convert-choose-393-light.svg", bm.convert_choose("light")))
        done.append(write(f"{key}/convert-keepreps-393-light.svg", bm.convert_selected("light", "keep")))
        done.append(write(f"{key}/convert-keepreps-393-dark.svg", bm.convert_selected("dark", "keep")))
    print("\n".join(done))


if __name__ == "__main__":
    main()
