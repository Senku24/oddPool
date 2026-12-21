"""Deck (full-screen, one set per card) and the post-deck Summary.

Rows are the app.md §03 demo (Match distance, 20 m). Walls carry across rows: cumulative lengths
10, 30, 50, 55, 60 → Back ends at Start, Sprint (odd lengths per rep) alternates and ends at Far,
so Easy starts at Far and finishes at Start. Rests other than Free's 15 s are sample data.
"""
from kit import *  # noqa: F401,F403
from chrome import layout, status_bar, home_indicator, close_button, glass_circle, dialog, bottom_fade
from parts import hero_with_marks, wall_arrow, lane_route, summary_panel, badges_wrap

F, T_ = False, True
ROWS = [
    dict(label="Warm-up", reps=1, k=10, rep_m=200, rest=0, was=None, start="Start", marks=None),
    dict(label="Free", reps=10, k=2, rep_m=40, rest=15, was="8 × 50 m", start="Start", marks=(T_, F)),
    dict(label="Back", reps=4, k=5, rep_m=100, rest=20, was=None, start="Start", marks=(F, F)),
    dict(label="Sprint", reps=5, k=1, rep_m=20, rest=30, was="4 × 25 m", start="Start", marks=(T_, F)),
    dict(label="Easy", reps=1, k=5, rep_m=100, rest=0, was=None, start="Far", marks=None),
]


def end_wall(r):
    if (r["reps"] * r["k"]) % 2 == 0:
        return r["start"]
    return "Far" if r["start"] == "Start" else "Start"


def swim_text(r):
    unit = "length" if r["k"] == 1 else "lengths"
    return f'{r["k"]} {unit}' if r["reps"] == 1 else f'{r["reps"]} × {r["k"]} {unit}'


def wall_cue(r):
    end = end_wall(r)
    if r["reps"] == 1:
        return f'Starts at {r["start"]}', end
    if r["k"] % 2:
        return "Reps alternate walls", end
    return f'Every rep ends at {r["start"]}', end


# --------------------------------------------------------------------------- pieces
def progress(t, x, y, w, idx, n=5):
    th = THEMES[t]
    gap = 6
    sw = (w - gap * (n - 1)) / n
    out = ""
    for i in range(n):
        sx = x + i * (sw + gap)
        if i < idx:
            out += rect(sx, y, sw, 8, 4, fill=th["text"])
        elif i == idx:
            out += rect(sx, y, sw, 8, 4, fill=CAP, stroke=INK, sw=1.5)
        else:
            out += rect(sx, y, sw, 8, 4, fill="none", stroke=th["textSecondary"], sw=1.5)
    return out


def count_pill(t, x_right, cy, label):
    th = THEMES[t]
    w = tw(label, 15, 800) + 28
    return (rect(x_right - w, cy - 18, w, 36, 18, fill=th["glass"], stroke=th["glassStroke"], sw=1) +
            text(x_right - w / 2, cy + 5, label, 15, 800, th["text"], "middle", True))


def hero_card(t, x, y, w, h, r, big=88):
    """Water card: reps × lengths, then per-rep distance, rest and finish wall."""
    out = panel(x, y, w, h, t, fill=WATER)
    hy = y + big + 10
    if r["reps"] == 1:
        out += text(x + 20, hy, str(r["k"]), big, 900, INK, tabular=True)
        sub = "lengths, one swim"
    else:
        m = r["marks"]
        parts = [(str(r["reps"]), m[0]), ("×", False), (str(r["k"]), m[1])]
        out += hero_with_marks(x + 20, hy, parts, big, t, INK)
        sub = "length each rep" if r["k"] == 1 else "lengths each rep"
    out += text(x + 22, hy + 32, sub, 22, 800, INK)
    fy = hy + 56
    out += rect(x + 18, fy, w - 36, 2, 1, fill=INK, extra='opacity="0.25"')
    end = end_wall(r)
    dist = f'{r["rep_m"]:,} m' if r["reps"] > 1 else f'{r["rep_m"]:,} m'
    facts = [("each rep" if r["reps"] > 1 else "total", dist),
             ("rest", f'{r["rest"]} s' if r["rest"] else "None"),
             ("ends at", end)]
    cw = (w - 36) / 3
    for i, (lab, val) in enumerate(facts):
        cx = x + 18 + i * cw
        out += text(cx, fy + 28, lab, 13, 700, INK)
        if lab == "ends at":
            out += wall_arrow(cx + 8, fy + 50, "left" if val == "Start" else "right", INK)
            out += text(cx + 22, fy + 56, val, 24, 900, INK)
        else:
            out += text(cx, fy + 56, val, 24, 900, INK, tabular=True)
    return out


def neighbour_panel(t, x, y, w, idx, compact):
    th = THEMES[t]
    rows = []
    if idx > 0 and not compact:
        p = ROWS[idx - 1]
        rows.append(("Before", f'{p["label"]} · {swim_text(p)}'))
    if idx < len(ROWS) - 1:
        n = ROWS[idx + 1]
        extra = f' · starts at {n["start"]}' if n["start"] == "Far" else ""
        rows.append(("Next", f'{n["label"]} · {swim_text(n)}{extra}'))
    else:
        rows.append(("Next", "Summary of the whole workout"))
    h = 18 + 34 * len(rows)
    out = panel(x, y, w, h, t)
    for i, (lab, val) in enumerate(rows):
        ry = y + 32 + i * 34
        out += text(x + 16, ry, lab, 13, 800, th["textSecondary"])
        out += text(x + 74, ry, val, 15, 700, th["text"])
    return out, h


def deck_card(t, idx, note=""):
    """Portrait deck card for ROWS[idx]."""
    th = THEMES[t]
    d, L = dev(), layout()
    r = ROWS[idx]
    T = L["T"]
    c = d.compact
    out = background(t) + status_bar(t)
    out += close_button(t, 38, T + 18)
    out += count_pill(t, d.w - 16, T + 18, f"Set {idx + 1} of {len(ROWS)}")
    out += progress(t, 16, T + 50, d.w - 32, idx)
    ty = T + (92 if c else 102)
    out += text(16, ty, r["label"], 30 if c else 34, 800, th["text"])
    sub = f'Changed from {r["was"]}' if r["was"] else "As planned"
    out += text(16, ty + 24, sub, 15, 600, th["textSecondary"])
    if r["was"]:
        b, _ = badge(16 + tw(sub, 15, 600) + 10, ty + 19, "Changed")
        out += b
    cy = ty + 42
    ch = 212 if c else 230
    out += hero_card(t, 16, cy, d.w - 32, ch, r, 72 if c else 88)
    ly = cy + ch + 16
    lh = 112 if c else 128
    # Round 10: the lane title always names the wall the whole set ends at; per-rep detail is the note.
    cue, end = wall_cue(r)
    lane_title = f"Ends at {end}" if r["reps"] == 1 else f"Set ends at {end}"
    lane_note = cue if r["reps"] == 1 else f'Rep 1 of {r["reps"]}'
    out += lane_route(t, ly, lh, lane_title, lane_note, n=r["k"], reverse=r["start"] == "Far")
    ny = ly + lh + 16
    nb, nh = neighbour_panel(t, 16, ny, d.w - 32, idx, c)
    out += nb
    by = d.h - (34 + 8 if d.island else 12) - 56
    if note and ny + nh + 30 < by:
        out += text(d.w / 2, by - 18, note, 13, 600, th["textSecondary"], "middle")
    last = idx == len(ROWS) - 1
    out += button(16, by, 148, "Previous set", t, "secondary", enabled=idx > 0)
    out += button(176, by, d.w - 192, "Done" if last else "Next set", t, "primary")
    out += home_indicator(t)
    return svg_doc(d.w, d.h, out, th["canvas"], f'Deck — set {idx + 1} of 5, {r["label"]}')


def deck_first(t):
    return deck_card(t, 0, note="Check the plan on dry land first.")


def deck_middle(t):
    return deck_card(t, 3)


def deck_last(t):
    return deck_card(t, 4)


def deck_resume(t):
    """Reopened after an interruption: offer to resume where the swimmer left off."""
    base = deck_card(t, 0)
    ov = dialog(t, "Pick up where you left off?", ["You stopped at set 3 of 5, Back."], "Start over", "Resume")
    return base.replace("</svg>", ov + "</svg>").replace("Deck — set 1 of 5, Warm-up", "Deck — resume after interruption")


def deck_landscape(t):
    """Landscape: hero card left, details right. No status bar; island on the left edge."""
    th = THEMES[t]
    d = dev()
    r = ROWS[3]
    idx = 3
    out = background(t)
    out += rect(11, d.h / 2 - 62, 37, 124, 18.5, fill="#000")
    x0, x1 = 62, d.w - 62
    out += close_button(t, x0 + 22, 38)
    out += text(x0 + 58, 46, r["label"], 28, 800, th["text"])
    sub = f'Changed from {r["was"]}'
    out += text(x0 + 58 + tw(r["label"], 28, 800) + 14, 46, sub, 15, 600, th["textSecondary"])
    out += count_pill(t, x1, 38, f"Set {idx + 1} of {len(ROWS)}")
    out += progress(t, x0, 70, x1 - x0, idx)
    lw = 360
    out += hero_card(t, x0, 92, lw, 222, r, 80)
    out += text(x0, 340, "Next  Easy · 5 lengths · starts at Far", 15, 700, th["text"])
    rx = x0 + lw + 20
    rw = x1 - rx
    out += lane_route(t, 92, 150, f"Set ends at {end_wall(r)}", f'Rep 1 of {r["reps"]}', n=1, x=rx, w=rw)
    by = d.h - 21 - 56 - 8
    out += button(rx, by, 148, "Previous set", t, "secondary")
    out += button(rx + 160, by, rw - 160, "Next set", t, "primary")
    out += rect(d.w / 2 - 100, d.h - 10, 200, 5, 2.5, fill=th["statusInk"])
    return svg_doc(d.w, d.h, out, th["canvas"], "Deck — landscape, set 4 of 5, Sprint")


# --------------------------------------------------------------------------- summary
CHANGES = [
    dict(label="Free", was="8 × 50 m", now="10 × 40 m", badges=["2 extra reps", "Each rep 10 m shorter", "2 extra rest breaks"]),
    dict(label="Sprint", was="4 × 25 m", now="5 × 20 m", badges=["1 extra rep", "Each rep 5 m shorter", "1 extra rest break"]),
]


def change_panel(t, x, y, w, c):
    th = THEMES[t]
    bsvg, rows = badges_wrap(x + 16, y + 92, w - 32, c["badges"])
    h = 76 + 30 * rows + 8
    out = panel(x, y, w, h, t)
    out += text(x + 16, y + 30, c["label"], 17, 700, th["text"])
    out += text(x + 16, y + 62, c["was"], 20, 900, th["textSecondary"], tabular=True)
    ax = x + 16 + tw(c["was"], 20, 900) + 12
    out += (f'<path d="M{ax},{y + 55} H{ax + 18} M{ax + 12},{y + 49} L{ax + 18},{y + 55} L{ax + 12},{y + 61}" '
            f'fill="none" stroke="{th["text"]}" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/>')
    out += text(ax + 30, y + 62, c["now"], 20, 900, th["text"], tabular=True)
    return out + bsvg, h


def summary(t):
    th = THEMES[t]
    d, L = dev(), layout()
    T = L["T"]
    out = background(t) + status_bar(t)
    out += close_button(t, 38, T + 18)
    out += text(d.w / 2, T + 24, "Summary", 17, 700, th["text"], "middle")
    out += flip(d.w - 64, T + 92, 80, "landing", "left", t)
    out += text(16, T + 88, "All 5 sets done", 28, 800, th["text"])
    out += text(16, T + 114, "20 m pool · 60 lengths", 15, 600, th["textSecondary"])
    sy = T + 140
    out += summary_panel(t, 16, sy, d.w - 32, [("Planned", "1,200 m", "plain"), ("Actual", "1,200 m", "plain"),
                                               ("Difference", "0 m", "exact"), ("Finish", "Start", "wall-Start")])
    y = sy + 72 + 32
    out += text(16, y, "What changed", 15, 800, th["textSecondary"])
    y += 12
    for c in CHANGES:
        svg, h = change_panel(t, 16, y, d.w - 32, c)
        out += svg
        y += h + 12
    out += text(16, y + 16, "In all, that adds 1 minute of rest.", 15, 700, th["text"])
    out += text(16, y + 38, "Warm-up, Back and Easy are as planned.", 15, 600, th["textSecondary"])
    by = d.h - (34 + 8 if d.island else 12) - 56
    if y + 44 > by - 8:
        out += bottom_fade(t, by - 12)
    out += button(16, by, 132, "Share", t, "secondary")
    out += button(160, by, d.w - 176, "Done", t, "primary")
    out += home_indicator(t)
    return svg_doc(d.w, d.h, out, th["canvas"], "Summary — after the deck")
