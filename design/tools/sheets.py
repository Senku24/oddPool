"""Reference sheets: tokens, contrast audit, Flip, components."""
import json

from kit import *  # noqa: F401,F403
from chrome import tab_icon
from parts import square_panel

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
    ("Ink on Go", BRAND["ink"], EXTRA["go"], "body", 4.5),
    ("Ink on Punch", BRAND["ink"], BRAND["punch"], "body", 4.5),
    ("Ink 72% on Paper (secondary)", blend(BRAND["ink"], BRAND["paper"], 0.72), BRAND["paper"], "body", 4.5),
    ("Paper on Night", BRAND["paper"], BRAND["night"], "body", 4.5),
    ("Paper on Surface Dark", BRAND["paper"], EXTRA["surfaceDark"], "body", 4.5),
    ("Paper 74% on Night (secondary)", blend(BRAND["paper"], BRAND["night"], 0.74), BRAND["night"], "body", 4.5),
    ("Mist outline on Night", EXTRA["mist"], BRAND["night"], "graphic", 3.0),
    ("Flip Blue on Water (mascot vs lane)", EXTRA["flip"], BRAND["water"], "graphic", 3.0),
    ("Water panel on Night", BRAND["water"], BRAND["night"], "graphic", 3.0),
    ("Cap on Paper (chip fill, has ink outline)", BRAND["cap"], BRAND["paper"], "graphic", 1.0),
    ("Go on Paper (Open deck button, has ink outline)", EXTRA["go"], BRAND["paper"], "graphic", 1.0),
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
          ("Mist*", EXTRA["mist"], "Dark outlines"), ("Go*", EXTRA["go"], "Opens Deck")]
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
    b2, _ = badge(528 + bw, 130, "2 extra reps")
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
    return json.dumps({"version": "1.2", "brand": BRAND, "additions": EXTRA, "themes": THEMES,
                       "space": SPACE, "type": TYPE, "fontFamily": "SF Pro Rounded (system .rounded design)"}, indent=2)