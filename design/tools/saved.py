"""Saved tab: pinned plan, recent workouts, row actions, delete confirmation, copy for another pool,
file recovery and the deep-link fallback.

Numbers: sample 1,200 m / 60 lengths / Start (app.md §03); Long Sunday is the §05 fixture
1,000 m in 17.5 m (57 lengths, 997.5 m, Far); its 25 m copy is 40 lengths, exactly 1,000 m, Start;
Steady 100s is 10 × 100 m in 33⅓ m (30 lengths, exact, Start); Kick ladder is 4 × 100 yd in
25 yd (16 lengths, 400 yd, Start).
"""
from kit import *  # noqa: F401,F403
from chrome import layout, screen, nav_large, sheet, context_menu, dialog, glyph
from parts import wall_arrow, callout

PINNED = dict(name="Sample workout", pool="20 m pool", lengths="60", total="1,200 m", wall="Start")
RECENT = [
    dict(name="Long Sunday", pool="17.5 m pool", when="Yesterday", lengths="57 lengths", total="997.5 m", wall="Far"),
    dict(name="Steady 100s", pool="33⅓ m pool", when="Fri", lengths="30 lengths", total="1,000 m", wall="Start"),
    dict(name="Kick ladder", pool="25 yd pool", when="12 Dec", lengths="16 lengths", total="400 yd", wall="Start"),
]
ROW_H = 72


def small_chip(x, y, label, t):
    w = tw(label, 13, 800) + 20
    return rect(x, y, w, 24, 12, fill=CAP, stroke=INK, sw=2) + text(x + 10, y + 17, label, 13, 800, INK), w


def pinned_card(t, y):
    d = dev()
    x, w, h = 16, d.w - 32, 176
    out = panel(x, y, w, h, t, fill=WATER)
    out += text(x + 18, y + 36, PINNED["name"], 22, 800, INK)
    c, _ = small_chip(x + 18, y + 50, PINNED["pool"], t)
    out += c
    out += sticker(x + w - 52, y + 28, "PINNED", t, angle=5, fill=CAP)
    out += text(x + 18, y + 140, PINNED["lengths"], 56, 900, INK, tabular=True)
    out += text(x + 18 + tw(PINNED["lengths"], 56, 900) + 8, y + 140, "lengths", 22, 900, INK)
    out += text(x + w - 18, y + 116, PINNED["total"], 22, 900, INK, "end", True)
    out += text(x + w - 18, y + 140, "Ends at Start", 15, 800, INK, "end")
    out += wall_arrow(x + w - 18 - tw("Ends at Start", 15, 800) - 12, y + 135, "left", INK)
    out += text(x + 18, y + h - 14, "Your widgets show this plan.", 13, 700, INK)
    return out, h


def recent_row(t, y, r, lifted=False):
    th = THEMES[t]
    d = dev()
    x, w = 16, d.w - 32
    out = panel(x, y, w, ROW_H, t)
    out += text(x + 16, y + 30, r["name"], 17, 700, th["text"])
    out += text(x + 16, y + 52, f'{r["pool"]} · {r["when"]}', 13, 600, th["textSecondary"])
    out += text(x + w - 16, y + 30, r["lengths"], 17, 900, th["text"], "end", True)
    wx = x + w - 16 - tw(r["wall"], 13, 700)
    out += text(x + w - 16, y + 52, r["wall"], 13, 700, th["text"], "end")
    out += wall_arrow(wx - 10, y + 47, "left" if r["wall"] == "Start" else "right", th["text"], 0.8)
    out += text(wx - 22, y + 52, f'{r["total"]} · ends', 13, 700, th["text"], "end", True)
    if lifted:
        out = f'<g filter="url(#glassShadow)">{out}</g>'
    return out


def caption(t, y, label):
    return text(16, y, label, 15, 800, THEMES[t]["textSecondary"])


def saved_body(t, y, open_button=True):
    """Pinned + recent from y. Returns (svg, y_after)."""
    d = dev()
    out = caption(t, y, "Pinned")
    card, h = pinned_card(t, y + 12)
    out += card
    y += 12 + h + 16
    if open_button:
        out += button(16, y, d.w - 32, "Open deck", t, "primary")
        y += 56 + 28
    out += caption(t, y, "Recent")
    y += 12
    for r in RECENT:
        out += recent_row(t, y, r)
        y += ROW_H + 8
    return out, y


def saved_list(t, overlay=""):
    L = layout()
    body = nav_large(t, "Saved")
    b, _ = saved_body(t, L["T"] + 128)
    return screen(t, body + b, "Saved — pinned plan and recent workouts", active="Saved", overlay=overlay)


def saved_empty(t):
    th = THEMES[t]
    d, L = dev(), layout()
    body = nav_large(t, "Saved")
    cy = L["T"] + 280
    body += flip(d.w / 2, cy, 120, "idle", "right", t)
    body += text(d.w / 2, cy + 104, "Nothing saved yet", 22, 700, th["text"], "middle")
    body += text(d.w / 2, cy + 132, "Saved workouts stay on this phone.", 15, 600, th["textSecondary"], "middle")
    body += button(d.w / 2 - 120, cy + 160, 240, "Try a 20 m pool", t, "primary")
    return screen(t, body, "Saved — empty", active="Saved")


def saved_menu(t):
    """Long-press on a recent workout: row lifts, native menu below it."""
    L = layout()
    d = dev()
    _, y_after = saved_body(t, L["T"] + 128)
    row_y = y_after - (ROW_H + 8)
    ov = rect(0, 0, d.w, d.h, fill="#081323", extra=f'opacity="{0.28 if t == "light" else 0.5}"')
    ov += recent_row(t, row_y, RECENT[2], lifted=True)
    ov += context_menu(t, 16, row_y - 12 - 312, [
        ("Rename", "pencil", False), ("Duplicate", "copy", False), ("Copy for another pool", "pool", False),
        None, ("Pin to widgets", "pin", False), ("Share", "share", False),
        None, ("Delete", "trash", True)])
    return saved_list(t, overlay=ov).replace("Saved — pinned plan and recent workouts", "Saved — workout actions")


def saved_rename(t):
    ov = dialog(t, "Rename workout", [], "Cancel", "Save", field_value="Kick ladder 2")
    return saved_list(t, overlay=ov).replace("Saved — pinned plan and recent workouts", "Saved — rename")


def saved_delete(t):
    ov = dialog(t, "Delete “Kick ladder”?", ["It leaves this phone for good.", "Other workouts stay as they are."],
                "Cancel", "Delete", destructive=True)
    return saved_list(t, overlay=ov).replace("Saved — pinned plan and recent workouts", "Saved — delete confirmation")


def pool_tile(t, x, y, w, label, selected):
    th = THEMES[t]
    out = panel(x, y, w, 48, t, fill=WATER if selected else None)
    fg = INK if selected else th["text"]
    out += text(x + w / 2, y + 31, label, 17, 900, fg, "middle", True)
    return out


def saved_copy(t):
    """Edit a copy for another pool: the original stays; the copy is recomputed from the original sets."""
    th = THEMES[t]
    d = dev()
    top = 64
    x, w = 16, d.w - 32
    inner = text(x, top + 90, "Original", 13, 700, th["textSecondary"])
    inner += panel(x, top + 100, w, 64, t)
    inner += text(x + 16, top + 128, "Long Sunday · 1 × 1,000 m", 17, 700, th["text"])
    inner += text(x + 16, top + 150, "17.5 m pool · 57 lengths · 997.5 m · ends at Far", 13, 600, th["textSecondary"])
    inner += text(x, top + 200, "New pool", 13, 700, th["textSecondary"])
    tw4 = (w - 36) / 4
    for i, (lab, sel) in enumerate((("20 m", False), ("25 m", True), ("50 m", False), ("25 yd", False))):
        inner += pool_tile(t, x + i * (tw4 + 12), top + 210, tw4, lab, sel)
    py = top + 290
    inner += panel(x, py, w, 150, t, fill=WATER)
    inner += text(x + 18, py + 32, "In a 25 m pool", 17, 700, INK)
    inner += text(x + 18, py + 94, "40", 56, 900, INK, tabular=True)
    inner += text(x + 18 + tw("40", 56, 900) + 8, py + 94, "lengths", 22, 900, INK)
    inner += text(x + 18, py + 126, "1,000 m total", 17, 900, INK, tabular=True)
    tx = x + 18 + tw("1,000 m total", 17, 900) + 10
    inner += check_circle(tx + 9, py + 120, 9)
    inner += text(tx + 24, py + 126, "Exactly the plan", 15, 700, INK)
    inner += text(x + w - 18, py + 94, "Ends at Start", 15, 800, INK, "end")
    inner += wall_arrow(x + w - 18 - tw("Ends at Start", 15, 800) - 12, py + 89, "left", INK)
    inner += text(x, py + 180, "The original stays as it is.", 15, 600, th["text"])
    inner += text(x, py + 202, "The copy is saved as “Long Sunday (25 m)”.", 15, 600, th["text"])
    inner += button(x, py + 232, w, "Save copy", t, "primary")
    body = nav_large(t, "Saved")
    b, _ = saved_body(t, layout()["T"] + 128)
    full = background(t) + body + b + sheet(t, top, "Copy for another pool", inner, right="none")
    return svg_doc(d.w, d.h, full, th["canvas"], "Saved — copy a workout for another pool")


def notice(t, y, title, lines, kind, actions=()):
    """Banner at the top of Saved. kind: 'error' (Punch badge) or 'info' (ink i)."""
    th = THEMES[t]
    d = dev()
    x, w = 16, d.w - 32
    if kind == "error":
        svg, h = callout(t, x, y, w, title, lines)
    else:
        h = 50 + 21 * len(lines)
        svg = panel(x, y, w, h, t)
        svg += f'<circle cx="{x + 28}" cy="{y + 28}" r="13" fill="{WATER}" stroke="{INK}" stroke-width="2"/>'
        svg += f'<path d="M{x + 28},{y + 26} V{y + 35}" stroke="{INK}" stroke-width="3" stroke-linecap="round"/>'
        svg += f'<circle cx="{x + 28}" cy="{y + 20}" r="1.9" fill="{INK}"/>'
        svg += text(x + 52, y + 33, title, 17, 800, th["text"])
        for i, ln in enumerate(lines):
            svg += text(x + 52, y + 58 + i * 21, ln, 15, 500, th["text"])
        svg += (f'<path d="M{x + w - 26},{y + 20} L{x + w - 16},{y + 30} M{x + w - 16},{y + 20} L{x + w - 26},{y + 30}" '
                f'stroke="{th["text"]}" stroke-width="2.2" stroke-linecap="round"/>')
    if actions:
        h += 52
        svg = svg.replace(f'height="{h - 52:.1f}"', f'height="{h:.1f}"')
        ax = x + 52
        for i, a in enumerate(actions):
            aw = tw(a, 15, 800) + 32
            fill = CAP if i == 0 else th["surface"]
            svg += rect(ax, y + h - 50, aw, 36, 18, fill=fill, stroke=INK if i == 0 else th["outline"], sw=2)
            svg += text(ax + aw / 2, y + h - 27, a, 15, 800, INK if i == 0 else th["text"], "middle")
            ax += aw + 10
    return svg, h


def saved_recovery(t):
    """Decode failure: original bytes kept, recovery offered, app stays usable (agents.md §8)."""
    th = THEMES[t]
    d, L = dev(), layout()
    body = nav_large(t, "Saved")
    y = L["T"] + 128
    nb, h = notice(t, y, "Saved workouts couldn't be opened", [
        "The file is kept on this phone, unchanged.", "New saves start a fresh list for now."],
        "error", actions=("Try again", "Share file"))
    body += nb
    cy = y + h + 150
    body += flip(d.w / 2, cy, 96, "puzzled", "right", t)
    body += text(d.w / 2, cy + 90, "Nothing else to show yet", 17, 700, th["text"], "middle")
    body += text(d.w / 2, cy + 114, "Your draft on Convert is safe.", 15, 600, th["textSecondary"], "middle")
    return screen(t, body, "Saved — file could not be read, recovery offered", active="Saved")


def deeplink_fallback(t):
    """Widget opened a plan that no longer exists: land on Saved and say why."""
    L = layout()
    body = nav_large(t, "Saved")
    y = L["T"] + 128
    nb, h = notice(t, y, "That plan isn't here anymore", [
        "It may have been deleted or replaced.", "Pick a workout below."], "info")
    body += nb
    b, _ = saved_body(t, y + h + 24, open_button=False)
    return screen(t, body + b, "Saved — widget link fallback", active="Saved")
