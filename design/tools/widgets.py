"""Widgets (P1-07): systemSmall, accessoryRectangular, accessoryCircular.

Rendering modes: full colour (light, dark), accented (tinted and clear Home Screen) and vibrant (Lock Screen).
Planned totals only, never live progress. No workout names on any widget (app.md §07).
"""
from kit import *  # noqa: F401,F403
from chrome import status_bar, home_indicator

SMALL, RECT_W, RECT_H, CIRC = 170, 172, 76, 76
PLANS = {
    "sample": dict(pool="20 m pool", lengths="60", total="1,200 m", wall="Start", unit="metres",
                   label="60 lengths in a 20 metre pool, 1,200 metres, ends at the start wall"),
    "long": dict(pool="25 m pool", lengths="166", total="4,150 m", wall="Start", unit="metres",
                 label="166 lengths in a 25 metre pool, 4,150 metres, ends at the start wall"),
}
TINT_BG, TINT = "#24385A", "#A9CBFF"      # example tint; iOS picks the real one
VIBRANT_BG = "#3C5674"                     # stand-in for a blurred wallpaper


def goggles(cx, cy, r, c, sw=2.2):
    """Tiny goggles motif for accessory widgets (single colour)."""
    return (f'<path d="M{cx - 3.3 * r},{cy} H{cx - 2.25 * r} M{cx - 0.25 * r},{cy} H{cx + 0.25 * r} '
            f'M{cx + 2.25 * r},{cy} H{cx + 3.3 * r}" stroke="{c}" stroke-width="{sw}" stroke-linecap="round"/>'
            f'<circle cx="{cx - 1.25 * r}" cy="{cy}" r="{r}" fill="none" stroke="{c}" stroke-width="{sw}"/>'
            f'<circle cx="{cx + 1.25 * r}" cy="{cy}" r="{r}" fill="none" stroke="{c}" stroke-width="{sw}"/>')


def corner_dots(x, y, s, color, op):
    """Halftone burst in the top-right corner (full colour only)."""
    out = [f'<g fill="{color}" opacity="{op}">']
    for yy in range(4, 70, 8):
        for xx in range(0, 90, 8):
            px = x + s - 90 + xx + (4 if (yy // 8) % 2 else 0)
            dist = ((px - (x + s)) ** 2 + (y + yy - y) ** 2) ** 0.5
            r = 2.8 * (1 - dist / 84)
            if r > 0.4 and px < x + s - 2:
                out.append(f'<circle cx="{px:.1f}" cy="{y + yy}" r="{r:.2f}"/>')
    return "".join(out) + "</g>"


def wall_glyph(x, y, wall, c):
    d = -1 if wall == "Start" else 1
    return (f'<path d="M{x - 6 * d},{y} H{x + 6 * d} M{x + 1 * d},{y - 5} L{x + 6 * d},{y} L{x + 1 * d},{y + 5}" '
            f'fill="none" stroke="{c}" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"/>')


# --------------------------------------------------------------------------- systemSmall
def small(x, y, mode, plan="sample", empty=False, s=SMALL):
    """mode: light | dark | accented."""
    p = PLANS[plan]
    full = mode in ("light", "dark")
    bg = {"light": PAPER, "dark": BRAND["night"], "accented": TINT_BG}[mode]
    fg = {"light": INK, "dark": PAPER, "accented": "#FFFFFF"}[mode]
    out = rect(x, y, s, s, 26, fill=bg, stroke="rgba(16,28,52,0.10)" if mode == "light" else "none", sw=1)
    clip = f'clip-{mode}-{plan}-{int(empty)}-{int(x)}-{int(y)}'
    out += f'<clipPath id="{clip}"><rect x="{x}" y="{y}" width="{s}" height="{s}" rx="26"/></clipPath><g clip-path="url(#{clip})">'
    if full:
        out += corner_dots(x, y, s, WATER, 0.6 if mode == "light" else 0.3)
    if empty:
        out += (flip(x + s / 2, y + 62, 64, "puzzled", "right", mode) if full
                else goggles(x + s / 2, y + 64, 14, "#FFFFFF", 4))
        out += text(x + s / 2, y + 124, "No plan pinned", 15, 800, fg, "middle")
        out += text(x + s / 2, y + 144, "Pin one in OddPool", 13, 600, fg, "middle",
                    extra='opacity="0.72"')
        return out + "</g>"
    cw = tw(p["pool"], 12, 800) + 20
    if full:
        out += rect(x + 14, y + 14, cw, 24, 12, fill=CAP, stroke=INK, sw=2)
        out += text(x + 24, y + 30, p["pool"], 12, 800, INK)
    else:  # accented: chip is the accent group, drawn as a tinted outline
        out += rect(x + 14, y + 14, cw, 24, 12, fill="none", stroke=TINT, sw=2)
        out += text(x + 24, y + 30, p["pool"], 12, 800, TINT)
    big = 64 if len(p["lengths"]) <= 2 else 54
    out += text(x + 13, y + 104, p["lengths"], big, 900, TINT if mode == "accented" else fg, tabular=True)
    out += text(x + 16, y + 126, "lengths", 15, 800, fg)
    out += text(x + 16, y + s - 16, p["total"], 14, 800, fg, tabular=True)
    out += (flip(x + s - 32, y + s - 36, 48, "landing", "left", mode) if full
            else goggles(x + s - 40, y + s - 30, 7, "#FFFFFF", 3))
    return out + "</g>"


# --------------------------------------------------------------------------- Lock Screen (vibrant)
def rectangular(x, y, plan="sample", empty=False):
    p = PLANS[plan]
    w = "#FFFFFF"
    out = ""
    if empty:
        out += goggles(x + 14, y + 22, 5, w)
        out += text(x + 34, y + 27, "No plan pinned", 15, 800, w)
        out += text(x, y + 50, "Open OddPool to pin one", 14, 600, w, extra='opacity="0.72"')
        return out
    out += goggles(x + 14, y + 22, 5, w)
    out += text(x + 34, y + 27, f'{p["pool"]} · {p["lengths"]} lengths', 15, 800, w, tabular=True)
    out += text(x, y + 50, f'{p["total"]} · ends', 15, 700, w, tabular=True)
    gx = x + tw(f'{p["total"]} · ends', 15, 700) + 16
    out += wall_glyph(gx, y + 45, p["wall"], w)
    out += text(gx + 14, y + 50, p["wall"], 15, 700, w)
    return out


def circular(cx, cy, plan="sample", empty=False):
    p = PLANS[plan]
    w = "#FFFFFF"
    out = f'<circle cx="{cx}" cy="{cy}" r="{CIRC / 2}" fill="#FFFFFF" opacity="0.16"/>'
    out += goggles(cx, cy - 20, 4, w, 2)
    if empty:
        out += text(cx, cy + 9, "Pin", 20, 900, w, "middle")
        out += text(cx, cy + 25, "a plan", 11, 700, w, "middle", extra='opacity="0.8"')
        return out
    size = 26 if len(p["lengths"]) <= 2 else 22
    out += text(cx, cy + 10, p["lengths"], size, 900, w, "middle", tabular=True)
    out += text(cx, cy + 26, "lengths", 11, 700, w, "middle", extra='opacity="0.8"')
    return out


# --------------------------------------------------------------------------- reference sheet
def label(x, y, title, note=""):
    out = text(x, y, title, 15, 800, INK)
    if note:
        out += text(x, y + 18, note, 12, 600, "rgba(16,28,52,0.72)")
    return out


def widgets_sheet():
    W, H = 960, 1060
    b = text(40, 60, "Widgets", 34, 900, INK)
    b += text(40, 88, "Planned totals for the pinned plan, never live progress. No workout names. "
                      "Numbers are never shortened into a different number.", 14, 600, "rgba(16,28,52,0.72)")
    # row 1: systemSmall, full colour + accented
    y = 130
    b += text(40, y, "Home Screen · systemSmall (170 pt) · tap opens the pinned deck", 20, 800, INK)
    cols = [("light", "sample", False, "Full colour · light"), ("dark", "sample", False, "Full colour · dark"),
            ("accented", "sample", False, "Accented (tinted, clear)"), ("light", "long", False, "Long plan · light")]
    for i, (m, pl, e, cap) in enumerate(cols):
        x = 40 + i * 226
        b += small(x, y + 20, m, pl, e)
        b += label(x, y + 216, cap)
    y = 400
    b += text(40, y, "Empty state (nothing pinned) · opens Saved", 20, 800, INK)
    for i, m in enumerate(("light", "dark", "accented")):
        x = 40 + i * 226
        b += small(x, y + 20, m, empty=True)
        b += label(x, y + 216, {"light": "Full colour · light", "dark": "Full colour · dark",
                                "accented": "Accented"}[m])
    # Lock Screen
    y = 670
    b += text(40, y, "Lock Screen · vibrant (system tints and blurs)", 20, 800, INK)
    b += rect(40, y + 20, 880, 150, 22, fill=VIBRANT_BG)
    b += text(64, y + 48, "accessoryRectangular", 12, 800, "#FFFFFF", extra='opacity="0.6"')
    b += rectangular(64, y + 60)
    b += rectangular(290, y + 60, empty=True)
    b += text(530, y + 48, "accessoryCircular", 12, 800, "#FFFFFF", extra='opacity="0.6"')
    b += circular(572, y + 108)
    b += circular(672, y + 108, "long")
    b += circular(772, y + 108, empty=True)
    b += label(64, y + 196, "Filled · empty", "Tap opens the pinned summary (oddpool://summary/<uuid>)")
    b += label(530, y + 196, "Filled · long plan · empty", "Tap opens the pinned summary")
    # VoiceOver
    y = 920
    b += text(40, y, "VoiceOver", 20, 800, INK)
    b += text(40, y + 28, "Pinned plan. " + PLANS["sample"]["label"] + ".", 15, 600, INK)
    b += text(40, y + 52, "Empty: No plan pinned. Open OddPool to pin one.", 15, 600, INK)
    b += text(40, y + 84, "Data comes from the App Group snapshot the app writes on pin, edit, delete or reset. "
                          "No animation, no timed refresh.", 13, 600, "rgba(16,28,52,0.72)")
    return svg_doc(W, H, b, PAPER, "OddPool widgets: families, rendering modes and states")


# --------------------------------------------------------------------------- in context
WALL = {"light": "#BFD9E6", "dark": "#1B2B44"}


def app_icon_tile(x, y, s, t):
    """Generic neighbour app tile: plain rounded square, no real app art."""
    fill = "rgba(255,255,255,0.55)" if t == "light" else "rgba(255,255,255,0.14)"
    return rect(x, y, s, s, s * 0.225, fill=fill)


def oddpool_icon(x, y, s):
    """Small rendering of the icon for home-screen context (see icon.py for the master)."""
    import icon
    return f'<g transform="translate({x},{y}) scale({s / 1024})">{icon.art("default", clip=True)}</g>'


def home_screen(t):
    d = dev()
    fg = INK if t == "light" else "#FFFFFF"
    b = status_bar(t)
    b += small(28, 78, t)
    cols = [28 + i * 90 for i in range(4)]
    for (i, cx) in enumerate(cols[2:]):
        for r in range(2):
            b += app_icon_tile(cx + 8, 82 + r * 92, 62, t)
    for r in range(3):
        for i, cx in enumerate(cols):
            if r == 0 and i == 1:
                b += oddpool_icon(cx + 8, 290, 62)
                b += text(cx + 39, 368, "OddPool", 12, 600, fg, "middle")
                continue
            b += app_icon_tile(cx + 8, 290 + r * 92, 62, t)
    b += rect(20, d.h - 120, d.w - 40, 90, 34, fill="rgba(255,255,255,0.4)" if t == "light" else "rgba(255,255,255,0.12)")
    for i in range(4):
        b += app_icon_tile(36 + i * 88, d.h - 106, 62, t)
    b += home_indicator(t, fg)
    return svg_doc(d.w, d.h, b, WALL[t], f"Home Screen with the OddPool small widget ({t})")


def lock_screen():
    d = dev()
    w = "#FFFFFF"
    b = status_bar("dark")
    b += text(d.w / 2, 112, "Saturday 21 December", 19, 700, w, "middle", extra='opacity="0.85"')
    b += text(d.w / 2, 196, "9:41", 96, 800, w, "middle", tabular=True)
    b += circular(70, 270)
    b += rectangular(136, 240)
    b += home_indicator("dark", w)
    return svg_doc(d.w, d.h, b, VIBRANT_BG, "Lock Screen with OddPool accessory widgets")
