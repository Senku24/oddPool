"""Convert tab, Quick mode: first-minute flow (any device) and edge states.

Numbers follow app.md §03 and the §05 acceptance fixtures exactly.
"""
from kit import *  # noqa: F401,F403
from chrome import layout, toolbar, screen, keyboard
from parts import (hero_with_marks, finish_label, lane_route, square_panel, field, error_line, callout,
                   toggle_row)


# --------------------------------------------------------------------------- header
def header(t, chip="20 m pool", hero="8 × 50", unit="m", sub="Freestyle · 15 s rest", sample=True):
    th = THEMES[t]
    d, L = dev(), layout()
    out = toolbar(t)
    c, _ = pool_chip(16, L["chip_y"], chip, t)
    out += c
    if sample:
        out += sticker(d.w - 55, L["chip_y"] + 16, "SAMPLE", t)
    size = L["hero"]
    out += text(16, L["hero_y"], hero, size, 900, th["text"], tabular=True)
    out += text(16 + tw(hero, size, 900) + 6, L["hero_y"], unit, round(size * 0.57), 900, th["text"])
    out += text(16, L["sub_y"], sub, 15, 600, th["textSecondary"])
    return out


def actions(t, enabled=True):
    d, L = dev(), layout()
    lw = 132
    return (button(16, L["actions_y"], lw, "Add a set", t, "secondary", icon="plus") +
            button(16 + lw + 12, L["actions_y"], d.w - 32 - lw - 12, "Save plan", t, "primary", enabled=enabled))


# --------------------------------------------------------------------------- first-minute panels
KEEP = dict(title="Keep reps", parts=[("8", False), ("×", False), ("40", True)], total="320 m total",
            badges=["Each rep 10 m shorter"], tail=("80 m short", True), alt="8 × 40 m · 320 m")
MATCH = dict(title="Match distance", parts=[("10", True), ("×", False), ("40", True)], total="400 m total",
             badges=["2 extra reps", "2 extra rest breaks"], tail=("Matches the plan", False), alt="10 × 40 m · 400 m")


def expanded_panel(t, kind, y):
    """The chosen strategy, full width. On compact phones the other option becomes a swap pill in the
    header instead of a separate tile."""
    d = dev()
    c = KEEP if kind == "keep" else MATCH
    other = MATCH if kind == "keep" else KEEP
    x, w = 16, d.w - 32
    h = 186 if d.compact else (220 if d.wide else 210)
    hero = 44 if d.compact else (60 if d.wide else 56)
    out = panel(x, y, w, h, t, fill=WATER)
    out += text(x + 18, y + 32, c["title"], 17, 700, INK)
    if d.compact:
        pill = other["title"]
        pw = tw(pill, 13, 800) + 52
        out += rect(x + w - 14 - pw, y + 14, pw, 28, 14, fill=PAPER, stroke=INK, sw=1.5)
        out += text(x + w - 14 - pw + 12, y + 33, pill, 13, 800, INK)
        out += swap_icon(x + w - 30, y + 28, INK)
    else:
        out += check_circle(x + w - 30, y + 28)
    hy = y + (78 if d.compact else 98)
    out += hero_with_marks(x + 18, hy, c["parts"], hero, t, INK, unit_size=round(hero * 0.57))
    ly = hy + (24 if d.compact else 26)
    out += text(x + 18, ly, "2 lengths each · 15 s rest", 15 if d.compact else 17, 600, INK)
    out += finish_label(x + w - 18, ly, "Start", INK, 15)
    bx = x + 18
    for b in c["badges"]:
        svg, bw = badge(bx, ly + 26, b)
        out += svg
        bx += bw + 8
    ty = y + h - 18
    out += text(x + 18, ty, c["total"], 17, 900, INK, tabular=True)
    tx = x + 18 + tw(c["total"], 17, 900) + 10
    if c["tail"][1]:
        svg, _ = badge(tx, ty - 6, c["tail"][0])
        out += svg
    else:
        out += check_circle(tx + 9, ty - 6, 9)
        out += text(tx + 24, ty, c["tail"][0], 15, 700, INK)
    return out, h


def alt_tile(t, kind, y):
    th = THEMES[t]
    d = dev()
    c = MATCH if kind == "keep" else KEEP
    x, w = 16, d.w - 32
    out = panel(x, y, w, 52, t)
    out += text(x + 16, y + 32, c["title"], 15, 700, th["text"])
    out += text(x + w - 48, y + 32, c["alt"], 15, 600, th["textSecondary"], "end", True)
    return out + swap_icon(x + w - 24, y + 26, th["text"])


def convert_choose(t):
    th = THEMES[t]
    d, L = dev(), layout()
    body = header(t) + lane_route(t, L["lane_y"], L["lane_h"], "50 m ends mid-pool", n=2, partial=0.5,
                                  partial_label="10 m")
    py, sw, sh = L["panels_y"], L["sq_w"], L["sq_h"]
    body += square_panel(16, py, t, "Keep reps", KEEP["parts"], "2 lengths each", "320 m", "80 m short", sw, sh)
    body += square_panel(28 + sw, py, t, "Match distance", MATCH["parts"], "2 lengths each", "400 m", "2 extra reps",
                         sw, sh)
    hint_y = py + sh + min(36, (L["actions_y"] - py - sh) / 2 + 5)
    body += text(d.w / 2, hint_y, "Pick one to see where you finish.", 15, 600, th["textSecondary"], "middle")
    body += actions(t, enabled=False)
    return screen(t, body, "Convert — sample loaded, choose a strategy")


def convert_selected(t, kind):
    d, L = dev(), layout()
    reps = 8 if kind == "keep" else 10
    body = header(t) + lane_route(t, L["lane_y"], L["lane_h"], "Back at start", f"Showing 1 rep of {reps}", n=2)
    svg, h = expanded_panel(t, kind, L["panels_y"])
    body += svg
    if not d.compact:
        body += alt_tile(t, kind, L["panels_y"] + h + 12)
    body += actions(t, enabled=True)
    label = "Keep reps" if kind == "keep" else "Match distance"
    return screen(t, body, f"Convert — {label} selected")


# --------------------------------------------------------------------------- edge states (393 layouts)
def result_panel(t, y, lengths, total, delta, delta_kind, wall, wall_line, title="One continuous swim"):
    """Single-swim result. Used when both strategies give the same answer, so no choice is offered."""
    d = dev()
    x, w, h = 16, d.w - 32, 178
    out = panel(x, y, w, h, t, fill=WATER)
    out += text(x + 18, y + 32, title, 17, 700, INK)
    out += text(x + w - 18, y + 32, "Both strategies agree", 13, 600, INK, "end")
    out += text(x + 18, y + 94, lengths, 56, 900, INK, tabular=True)
    out += text(x + 18 + tw(lengths, 56, 900) + 8, y + 94, "lengths", 24, 900, INK)
    out += text(x + 18, y + 126, total, 17, 900, INK, tabular=True)
    tx = x + 18 + tw(total, 17, 900) + 10
    if delta_kind == "exact":
        out += check_circle(tx + 9, y + 120, 9)
        out += text(tx + 24, y + 126, delta, 15, 700, INK)
    else:
        b, _ = badge(tx, y + 120, delta)
        out += b
    out += text(x + 18, y + 158, wall_line, 15, 600, INK)
    out += finish_label(x + w - 18, y + 158, wall, INK, 15)
    return out


def convert_single(t, return_on):
    """Acceptance fixture: 1,000 m in a 17.5 m pool; return toggle off → 57 lengths, Far; on → 58, Start."""
    L = layout()
    n, total, delta, wall = (58, "1,015 m total", "15 m over", "Start") if return_on else \
        (57, "997.5 m total", "2.5 m short", "Far")
    body = header(t, "17.5 m pool", "1,000", "m", "Freestyle · one swim", sample=False)
    title = "Back at start" if return_on else "You'll finish across the pool"
    body += lane_route(t, L["lane_y"], L["lane_h"], title, n=n)
    py = L["panels_y"]
    body += result_panel(t, py, str(n), total, delta, "over" if return_on else "under", wall,
                         "Even number of lengths" if return_on else "Odd number of lengths")
    tg, _ = toggle_row(t, py + 178 + 12, return_on, "Return after each rep",
                       ["Every rep ends where it started.", "Useful when your kit is at one end."])
    body += tg
    body += actions(t, enabled=True)
    label = "on" if return_on else "off"
    return screen(t, body, f"Convert — 1,000 m in 17.5 m, return after each rep {label}")


def convert_exact(t):
    """Acceptance fixture: 100 m in 33⅓ m → 3 lengths exactly, ends Far."""
    L = layout()
    body = header(t, "33⅓ m pool", "100", "m", "Freestyle · one swim", sample=False)
    body += lane_route(t, L["lane_y"], L["lane_h"], "Exact fit", "3 lengths", n=3)
    body += result_panel(t, L["panels_y"], "3", "100 m total", "Exactly the plan", "exact", "Far",
                         "You'll finish across the pool.")
    body += actions(t, enabled=True)
    return screen(t, body, "Convert — 100 m in 33⅓ m, exact")


def convert_impossible(t):
    """Acceptance fixture: 1 × 10 m in a 50 m pool → 1 length, +40 m, prominent warning; Match falls back."""
    d, L = dev(), layout()
    th = THEMES[t]
    body = header(t, "50 m pool", "10", "m", "Kick · one swim", sample=False)
    body += lane_route(t, L["lane_y"], L["lane_h"], "Shortest swim is 1 length", n=1, marker=(0.2, "10 m"))
    py = L["panels_y"]
    co, ch = callout(t, 16, py, d.w - 32, "This pool is longer than the set", [
        "One length is 50 m, 5 times the plan.",
        "Match distance needs reps of 5 to 15 m,",
        "so only Keep reps is shown."])
    body += co
    ry = py + ch + 12
    x, w = 16, d.w - 32
    body += panel(x, ry, w, 120, t, fill=WATER)
    body += text(x + 18, ry + 32, "Keep reps", 17, 700, INK)
    body += check_circle(x + w - 30, ry + 28)
    body += hero_with_marks(x + 18, ry + 80, [("1", False), ("×", False), ("50", True)], 40, t, INK, unit_size=24)
    body += text(x + 18, ry + 106, "1 length · 50 m total", 15, 700, INK)
    b, _ = badge(x + 18 + tw("1 length · 50 m total", 15, 700) + 10, ry + 100, "40 m over")
    body += b
    body += finish_label(x + w - 18, ry + 80, "Far", INK, 15)
    body += text(d.w / 2, ry + 148, "Changes over 10% are flagged for review.", 13, 600, th["textSecondary"], "middle")
    body += actions(t, enabled=True)
    return screen(t, body, "Convert — 1 × 10 m in 50 m, Match distance impossible")


def convert_invalid(t):
    """Acceptance fixture: 0 / blank / negative → no result, focused correction, no export."""
    d, L = dev(), layout()
    th = THEMES[t]
    body = toolbar(t)
    c, _ = pool_chip(16, L["chip_y"], "20 m pool", t)
    body += c
    fy = L["chip_y"] + 48
    body += field(t, 16, fy, 92, 64, "8", "", "normal", 40, label="Reps")
    body += text(124, fy + 46, "×", 36, 900, th["text"])
    body += field(t, 160, fy, d.w - 176, 64, "0", "m", "error", 40, label="Distance per rep")
    body += error_line(t, 16, fy + 92, "Enter a distance from 1 m to 10,000 m.")
    body += lane_route(t, fy + 112, 128, "Waiting for a distance", empty=True)
    kb, _ = keyboard(t)
    return screen(t, body + kb, "Convert — invalid distance, keyboard up", tabs=False)
