"""Convert tab, Workout mode. Rows follow the app.md §03 demo fixture (Match distance, 20 m pool).

Wall per row comes from cumulative length parity: 10, 20, 20 (5 per rep), 5, 5 lengths →
Start, Start, Start, Far, Start. Rest values other than Free's 15 s are sample data.
"""
from kit import *  # noqa: F401,F403
from chrome import layout, toolbar, screen, bottom_fade, alert, toast, keyboard
from parts import hero_with_marks, marks_width, wall_arrow, summary_panel, field, error_line

F, T_ = False, True
ROWS = [
    dict(label="Warm-up", src="Unchanged · no rest", parts=[("1", F), ("×", F), ("200", F)], note="10 lengths", wall="Start"),
    dict(label="Free", src="Was 8 × 50 m · 15 s rest", parts=[("10", T_), ("×", F), ("40", T_)], note="2 lengths each", wall="Start"),
    dict(label="Back", src="Unchanged · 20 s rest", parts=[("4", F), ("×", F), ("100", F)], note="5 lengths each", wall="Start"),
    dict(label="Sprint", src="Was 4 × 25 m · 30 s rest", parts=[("5", T_), ("×", F), ("20", T_)], note="1 length each", wall="Far"),
    dict(label="Easy", src="Unchanged · no rest", parts=[("1", F), ("×", F), ("100", F)], note="5 lengths", wall="Start"),
]
SUMMARY_ZERO = [("Planned", "1,200 m", "plain"), ("Actual", "1,200 m", "plain"), ("Difference", "0 m", "exact"),
                ("Finish", "Start", "wall-Start")]
ROW_H, ROW_GAP = 72, 8


def wl():
    L = layout()
    summary_y = L["chip_y"] + 44
    return dict(L, summary_y=summary_y, rows_y=summary_y + 86)


def strategy_chip(x, y, label, t):
    th = THEMES[t]
    w = tw(label, 15, 700) + 54
    out = rect(x + 3, y + 3, w, 32, 16, fill=th["shadow"])
    out += rect(x, y, w, 32, 16, fill=th["surface"], stroke=th["outline"], sw=2.5)
    out += text(x + 16, y + 21, label, 15, 700, th["text"])
    return out + chevron_down(x + w - 20, y + 16, th["text"]), w


def workout_header(t, sample=True, summary=SUMMARY_ZERO, summary_error=None):
    d, W = dev(), wl()
    out = toolbar(t, "Workout")
    c, cw = pool_chip(16, W["chip_y"], "20 m pool", t)
    out += c
    s, _ = strategy_chip(16 + cw + 10, W["chip_y"], "Match distance", t)
    out += s
    sy = W["summary_y"]
    if summary_error:
        out += panel(16, sy, d.w - 32, 72, t)
        out += error_line(t, 32, sy + 42, summary_error)
    elif summary:
        out += summary_panel(t, 16, sy, d.w - 32, summary)
    if sample:
        out += sticker(d.w - 62, sy - 2, "SAMPLE", t, angle=5)
    return out


def workout_row(t, y, row):
    th = THEMES[t]
    d = dev()
    x, w = 16, d.w - 32
    out = panel(x, y, w, ROW_H, t)
    out += text(x + 14, y + 26, row["label"], 17, 700, th["text"])
    out += text(x + 14, y + 46, row["src"], 13, 600, th["textSecondary"])
    out += text(x + 14, y + 63, row["note"], 13, 600, th["textSecondary"])
    xr = x + w - 14
    out += hero_with_marks(xr - marks_width(row["parts"], 24, 14), y + 34, row["parts"], 24, t, th["text"], unit_size=14)
    wall = row["wall"]
    out += text(xr, y + 60, wall, 13, 800, th["text"], "end")
    out += wall_arrow(xr - tw(wall, 13, 800) - 12, y + 55, "left" if wall == "Start" else "right", th["text"], 0.8)
    return out


def rows_from(t, y, rows):
    out = ""
    for r in rows:
        out += workout_row(t, y, r)
        y += ROW_H + ROW_GAP
    return out, y


def bottom_actions(t, enabled=True):
    d, L = dev(), layout()
    lw = 132
    return (bottom_fade(t, L["actions_y"] - 12) +
            button(16, L["actions_y"], lw, "Add a set", t, "secondary", icon="plus") +
            button(16 + lw + 12, L["actions_y"], d.w - 32 - lw - 12, "Pin plan", t, "primary", enabled=enabled))


# --------------------------------------------------------------------------- screens
def workout_fixture(t, overlay=""):
    th = THEMES[t]
    d, W = dev(), wl()
    body = workout_header(t)
    rows, end = rows_from(t, W["rows_y"], ROWS)
    body += rows
    if end + 20 < W["actions_y"] - 12:
        body += text(d.w / 2, end + 18, "Hold a set to drag it.", 13, 600, th["textSecondary"], "middle")
    body += bottom_actions(t)
    return screen(t, body, "Workout — sample workout, 5 sets, Match distance", overlay=overlay)


def workout_confirm(t):
    ov = alert(t, "Rep counts changed", ["Free: 8 → 10 reps", "Sprint: 4 → 5 reps", "That adds 1 minute of rest."],
               "Review", "Pin plan")
    return workout_fixture(t, overlay=ov).replace("Workout — sample workout, 5 sets, Match distance",
                                                  "Workout — confirm rep changes before pinning")


def option_row(t, x, y, w, main, detail, selected, last=False):
    out = ""
    cy = y + 22
    if selected:
        out += check_circle(x + 30, cy, 11)
    else:
        out += f'<circle cx="{x + 30}" cy="{cy}" r="10" fill="none" stroke="{INK}" stroke-width="2.2"/>'
    out += text(x + 52, cy + 6, main, 17, 900, INK, tabular=True)
    out += text(x + w - 16, cy + 6, detail, 15, 700, INK, "end", True)
    if not last:
        out += rect(x + 16, y + 44, w - 32, 1.2, 0.6, fill=INK, extra='opacity="0.2"')
    return out


def expanded_row(t, y):
    d = dev()
    x, w, h = 16, d.w - 32, 232
    out = panel(x, y, w, h, t, fill=WATER)
    out += text(x + 14, y + 26, "Free", 17, 700, INK)
    out += text(x + 14, y + 46, "Was 8 × 50 m · 15 s rest · pick one", 13, 600, INK)
    cx = x + w - 24
    out += (f'<path d="M{cx - 6},{y + 26} L{cx},{y + 20} L{cx + 6},{y + 26}" fill="none" stroke="{INK}" '
            f'stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/>')
    oy = y + 58
    out += rect(x + 10, oy, w - 20, 132, 10, fill=PAPER, stroke=INK, sw=1.5)
    out += option_row(t, x + 10, oy, w - 20, "10 × 40 m", "400 m · exact", True)
    out += option_row(t, x + 10, oy + 44, w - 20, "8 × 40 m", "320 m · 80 m short", False)
    out += option_row(t, x + 10, oy + 88, w - 20, "8 × 60 m", "480 m · 80 m over", False, last=True)
    by = y + h - 22
    out += text(x + 14, by, "Another pick overrides this set only.", 13, 600, INK)
    ix = x + w - 30
    out += (f'<g fill="none" stroke="{INK}" stroke-width="2" stroke-linejoin="round">'
            f'<rect x="{ix - 50}" y="{by - 13}" width="12" height="12" rx="2.5"/>'
            f'<path d="M{ix - 44},{by - 17} H{ix - 34} V{by - 7}"/>'
            f'<path d="M{ix - 8},{by - 12} H{ix + 8} M{ix - 3},{by - 15} H{ix + 3} M{ix - 6},{by - 12} L{ix - 5},{by + 2} H{ix + 5} L{ix + 6},{by - 12}"/></g>')
    return out, h


def workout_expanded(t):
    W = wl()
    body = workout_header(t)
    y = W["rows_y"]
    body += workout_row(t, y, ROWS[0])
    y += ROW_H + ROW_GAP
    ex, h = expanded_row(t, y)
    body += ex
    y += h + ROW_GAP
    rows, _ = rows_from(t, y, ROWS[2:])
    body += rows + bottom_actions(t)
    return screen(t, body, "Workout — Free set expanded with alternatives")


def row_editor(t, y):
    th = THEMES[t]
    d = dev()
    x, w, h = 16, d.w - 32, 150
    out = panel(x, y, w, h, t, outline=th["text"], sw=3)
    out += text(x + 14, y + 26, "Back", 17, 700, th["text"])
    out += text(x + w - 14, y + 26, "Editing", 13, 700, th["textSecondary"], "end")
    fy = y + 58
    out += field(t, x + 14, fy, 76, 50, "0", "", "error", 26, label="Reps")
    out += text(x + 98, fy + 35, "×", 24, 900, th["text"])
    out += field(t, x + 122, fy, 116, 50, "100", "m", "normal", 26, label="Distance")
    out += field(t, x + 250, fy, w - 264, 50, "20", "s", "normal", 26, label="Rest")
    out += error_line(t, x + 14, fy + 78, "Reps must be from 1 to 200.")
    return out, h


def workout_row_error(t):
    W = wl()
    body = workout_header(t, summary=None, summary_error="Fix 1 set to see totals.")
    y = W["rows_y"]
    rows, y = rows_from(t, y, ROWS[:2])
    body += rows
    ed, _ = row_editor(t, y)
    body += ed
    kb, _ = keyboard(t)
    return screen(t, body + kb, "Workout — set with invalid reps, keyboard up", tabs=False)


def workout_undo(t):
    L, W = layout(), wl()
    summary = [("Planned", "1,100 m", "plain"), ("Actual", "1,100 m", "plain"), ("Difference", "0 m", "exact"),
               ("Finish", "Far", "wall-Far")]
    body = workout_header(t, summary=summary)
    rows = [ROWS[0], ROWS[1], ROWS[2], dict(ROWS[4], wall="Far")]
    r, _ = rows_from(t, W["rows_y"], rows)
    body += r + bottom_actions(t)
    body += toast(t, L["actions_y"] - 66, "Sprint deleted. Easy now ends at Far.", "Undo")
    return screen(t, body, "Workout — set deleted, undo toast")


def workout_empty(t):
    th = THEMES[t]
    d, W = dev(), wl()
    body = toolbar(t, "Workout")
    c, cw = pool_chip(16, W["chip_y"], "20 m pool", t)
    body += c
    s, _ = strategy_chip(16 + cw + 10, W["chip_y"], "Keep reps", t)
    body += s
    cy = W["summary_y"] + 170
    body += flip(d.w / 2, cy, 120, "idle", "right", t)
    body += text(d.w / 2, cy + 104, "No sets yet", 22, 700, th["text"], "middle")
    body += text(d.w / 2, cy + 132, "Add your first set, or start from the sample.", 15, 600, th["textSecondary"], "middle")
    body += button(d.w / 2 - 110, cy + 160, 220, "Add a set", t, "primary", icon="plus")
    body += button(d.w / 2 - 110, cy + 232, 220, "Try the sample", t, "secondary")
    return screen(t, body, "Workout — empty")


def summary_states_sheet():
    t = "light"
    w, h = 393, 480
    out = text(16, 36, "Sticky summary states", 22, 700, INK)
    states = [
        ("Exact (0 m)", SUMMARY_ZERO),
        ("Over (positive)", [("Planned", "1,000 m", "plain"), ("Actual", "1,015 m", "plain"),
                             ("Difference", "+15 m", "over"), ("Finish", "Start", "wall-Start")]),
        ("Short (negative)", [("Planned", "400 m", "plain"), ("Actual", "320 m", "plain"),
                              ("Difference", "−80 m", "under"), ("Finish", "Start", "wall-Start")]),
        ("Error", None),
    ]
    y = 60
    for label, cells in states:
        out += text(16, y + 14, label, 13, 700, THEMES[t]["textSecondary"])
        if cells:
            out += summary_panel(t, 16, y + 22, w - 36, cells)
        else:
            out += panel(16, y + 22, w - 36, 72, t) + error_line(t, 32, y + 64, "Fix 1 set to see totals.")
        y += 104
    return svg_doc(w, h, out, PAPER, "Workout summary states")
