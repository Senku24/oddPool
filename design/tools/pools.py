"""Pools sheet: presets, saved pools (named, swipe to delete), custom entry with 33 / 33.3 / 33⅓ m.

Comparison numbers: 100 m in 33 m = 3 lengths, 99 m; 33.3 m = 3 lengths, 99.9 m; 33⅓ m = 3 lengths exactly
(app.md §05 fixtures).
"""
from kit import *  # noqa: F401,F403
from chrome import sheet, keyboard
from convert import header, lane_route
from chrome import layout
from parts import field, error_line

SHEET_TOP = 64


def underlay(t):
    L = layout()
    return header(t) + lane_route(t, L["lane_y"], L["lane_h"], "50 m ends mid-pool", n=2, partial=0.5,
                                  partial_label="10 m")


def tile(t, x, y, w, h, num, unit, selected):
    th = THEMES[t]
    out = panel(x, y, w, h, t, fill=WATER if selected else None)
    fg = INK if selected else th["text"]
    out += text(x + 16, y + 50, num, 34, 900, fg, tabular=True)
    out += text(x + 16 + tw(num, 34, 900) + 5, y + 50, unit, 20, 900, fg)
    if selected:
        out += check_circle(x + w - 24, y + 24, 11)
    return out


def pool_list(t, x, y, w):
    th = THEMES[t]
    rh = 56
    out = panel(x, y, w, rh * 2, t)
    out += text(x + 16, y + 34, "Lido", 17, 700, th["text"])
    out += text(x + w - 16, y + 34, "33⅓ m", 17, 900, th["text"], "end", True)
    out += rect(x + 16, y + rh, w - 32, 1.2, 0.6, fill=th["outline"], extra='opacity="0.25"')
    # second row swiped left to reveal the native Delete action
    dx = 88
    out += (f'<clipPath id="swipe-{t}"><rect x="{x}" y="{y + rh}" width="{w}" height="{rh}"/></clipPath>'
            f'<g clip-path="url(#swipe-{t})">')
    out += f'<path d="M{x + w - dx},{y + rh + 1.25} H{x + w - 1.25} V{y + 2 * rh - 14} Q{x + w - 1.25},{y + 2 * rh - 1.25} {x + w - 14},{y + 2 * rh - 1.25} H{x + w - dx} Z" fill="#FF3B30"/>'
    out += text(x + w - dx / 2, y + rh + 34, "Delete", 15, 700, "#FFFFFF", "middle")
    out += text(x + 16 - 40, y + rh + 34, "Hotel", 17, 700, th["text"])
    out += text(x + w - dx - 16, y + rh + 34, "17.5 m", 17, 900, th["text"], "end", True)
    out += "</g>"
    out += rect(x, y, w, rh * 2, SPACE["corner"], fill="none", stroke=th["outline"], sw=SPACE["outline"])
    return out


def pools_presets(t):
    th = THEMES[t]
    d = dev()
    top = SHEET_TOP
    w2 = (d.w - 44) / 2
    inner = text(16, top + 86, "Common", 13, 700, th["textSecondary"])
    for i, (num, unit, sel) in enumerate((("20", "m", True), ("25", "m", False), ("50", "m", False), ("25", "yd", False))):
        inner += tile(t, 16 + (i % 2) * (w2 + 12), top + 98 + (i // 2) * 88, w2, 76, num, unit, sel)
    inner += text(16, top + 300, "Your pools", 13, 700, th["textSecondary"])
    inner += pool_list(t, 16, top + 312, d.w - 32)
    inner += text(16, top + 452, "Deleting a pool keeps saved workouts as they are.", 13, 600, th["textSecondary"])
    inner += button(16, top + 472, d.w - 32, "Add a custom pool", t, "secondary", icon="plus")
    body = underlay(t) + sheet(t, top, "Pool length", inner)
    return svg_doc(d.w, d.h, background(t) + body, th["canvas"], "Pools sheet — presets and saved pools")


def unit_toggle(t, x, y, w, h, selected="m"):
    th = THEMES[t]
    out = rect(x, y, w, h, 12, fill=th["surface"], stroke=th["outline"], sw=2)
    half = (w - 8) / 2
    for i, u in enumerate(("m", "yd")):
        sx = x + 4 + i * half
        on = u == selected
        if on:
            out += rect(sx, y + 4, half, h - 8, 9, fill=th["text"])
        out += text(sx + half / 2, y + h / 2 + 6, u, 17, 900, th["canvas"] if on else th["text"], "middle")
    return out


def compare_panel(t, x, y, w, dec):
    th = THEMES[t]
    rows = [("33 m", "3 lengths · 99 m", False), (f"33{dec}3 m", f"3 lengths · 99{dec}9 m", True),
            ("33⅓ m", "3 lengths · exactly 100 m", False)]
    h = 48 + 36 * len(rows)
    out = panel(x, y, w, h, t)
    out += text(x + 16, y + 30, "Close, but not the same pool", 15, 800, th["text"])
    out += text(x + w - 16, y + 30, "for 100 m", 13, 600, th["textSecondary"], "end")
    for i, (pool, res, you) in enumerate(rows):
        ry = y + 42 + i * 36
        fg = th["text"]
        if you:
            out += rect(x + 8, ry, w - 16, 34, 8, fill=WATER, stroke=INK, sw=1.5)
            fg = INK
        out += text(x + 20, ry + 23, pool, 17, 900, fg, tabular=True)
        out += text(x + w - 20, ry + 23, res, 15, 700, fg, "end", True)
    return out, h


def pools_custom(t, dec=".", state="ok"):
    th = THEMES[t]
    d = dev()
    top = SHEET_TOP
    fw = d.w - 32 - 12 - 104
    value = "4" if state == "invalid" else f"33{dec}3"
    inner = field(t, 16, top + 100, fw, 72, value, "", "error" if state == "invalid" else "focus", 40, label="Length")
    inner += unit_toggle(t, 16 + fw + 12, top + 108, 104, 56)
    y = top + 200
    if state == "invalid":
        inner += error_line(t, 16, y + 4, "Pools run from 5 m to 100 m.")
        y += 30
    chip_w = tw("33⅓ m", 15, 800) + 32
    inner += rect(16 + 3, y + 3, chip_w, 32, 16, fill=th["shadow"])
    inner += rect(16, y, chip_w, 32, 16, fill=CAP, stroke=INK, sw=2.5)
    inner += text(16 + chip_w / 2, y + 21, "33⅓ m", 15, 800, INK, "middle")
    inner += text(16 + chip_w + 12, y + 21, "Exactly a third of 100 m", 13, 600, th["textSecondary"])
    y += 48
    if state != "invalid":
        cp, ch = compare_panel(t, 16, y, d.w - 32, dec)
        inner += cp
        y += ch + 36
        inner += field(t, 16, y, d.w - 32, 48, "e.g. Lido", "", "normal", 17, label="Name (optional)",
                       placeholder=True)
        note = "Names stay on this phone."
        if dec == ",":
            note += " Decimal comma follows your region."
        inner += text(16, y + 70, note, 13, 600, th["textSecondary"])
    body = underlay(t) + sheet(t, top, "Custom pool", inner, left="back", right_enabled=state != "invalid")
    kb, _ = keyboard(t, dec)
    label = {"ok": "33.3 m entered" if dec == "." else "33,3 m with decimal comma", "invalid": "4 m rejected"}[state]
    return svg_doc(d.w, d.h, background(t) + body + kb, th["canvas"], f"Pools sheet — custom pool, {label}")
