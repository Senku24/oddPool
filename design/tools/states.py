"""Round 7 states: Workout one set, reorder and per-set override; Pools named pool and delete.

Override fixture: the workout is Match distance, Free is set to Keep reps → 8 × 40 m (16 lengths).
Cumulative lengths 10, 26, 46, 51, 56 → walls Start, Start, Start, Far, Start; total 1,120 m (−80 m).
"""
from kit import *  # noqa: F401,F403
from chrome import screen, dialog, sheet
from parts import field
from workout import ROWS, ROW_H, ROW_GAP, wl, workout_header, workout_row, rows_from, bottom_actions
import pools

F, T_ = False, True


# --------------------------------------------------------------------------- Workout
def workout_one_row(t):
    th = THEMES[t]
    d, W = dev(), wl()
    summary = [("Planned", "400 m", "plain"), ("Actual", "400 m", "plain"), ("Difference", "0 m", "exact"),
               ("Finish", "Start", "wall-Start")]
    body = workout_header(t, sample=False, summary=summary)
    body += workout_row(t, W["rows_y"], ROWS[1])
    y = W["rows_y"] + ROW_H + 28
    body += text(d.w / 2, y, "Add more sets to build a workout.", 15, 600, th["textSecondary"], "middle")
    body += bottom_actions(t)
    return screen(t, body, "Workout — one set")


def workout_reorder(t):
    """Back is lifted and dragged above Free. Text stays level; walls recompute on drop."""
    th = THEMES[t]
    d, W = dev(), wl()
    body = workout_header(t)
    y = W["rows_y"]
    body += workout_row(t, y, ROWS[0])
    y += ROW_H + ROW_GAP
    gap_y = y
    body += rect(16, gap_y, d.w - 32, ROW_H, 14, fill="none", stroke=th["textSecondary"], sw=2,
                 extra='stroke-dasharray="6 6" opacity="0.6"')
    y += ROW_H + ROW_GAP
    rows, end = rows_from(t, y, [ROWS[1], ROWS[3], ROWS[4]])
    body += f'<g opacity="0.55">{rows}</g>'
    lx, ly = 16, gap_y + 10
    body += rect(lx + 8, ly + 10, d.w - 32, ROW_H, 14, fill=th["shadow"], extra='opacity="0.5"')
    body += f'<g transform="translate(6 0)">{workout_row(t, ly, ROWS[2])}</g>'
    body += text(d.w / 2, end + 18, "Moving Back. Walls update when you let go.", 13, 700, th["text"], "middle")
    body += bottom_actions(t)
    return screen(t, body, "Workout — reordering, Back lifted")


def workout_override(t):
    th = THEMES[t]
    d, W = dev(), wl()
    summary = [("Planned", "1,200 m", "plain"), ("Actual", "1,120 m", "plain"), ("Difference", "−80 m", "under"),
               ("Finish", "Start", "wall-Start")]
    body = workout_header(t, summary=summary)
    y = W["rows_y"]
    body += workout_row(t, y, ROWS[0])
    y += ROW_H + ROW_GAP
    free = dict(ROWS[1], parts=[("8", F), ("×", F), ("40", T_)], src="Was 8 × 50 m · 15 s rest")
    h = ROW_H + 30
    body += panel(16, y, d.w - 32, h, t, outline=th["text"], sw=3)
    body += workout_row(t, y, free)
    bx = 30
    b, bw = badge(bx, y + ROW_H + 10, "Set to Keep reps", fill=CAP)
    body += b
    body += text(bx + bw + 10, y + ROW_H + 15, "Use workout setting", 13, 700, th["text"])
    body += rect(bx + bw + 10, y + ROW_H + 18, tw("Use workout setting", 13, 700), 1.5, 0.75, fill=th["text"])
    y += h + ROW_GAP
    rows, _ = rows_from(t, y, ROWS[2:])
    body += rows + bottom_actions(t)
    return screen(t, body, "Workout — Free overridden to Keep reps")


# --------------------------------------------------------------------------- Pools
def pools_named(t):
    th = THEMES[t]
    d = dev()
    top = pools.SHEET_TOP
    fw = d.w - 32 - 12 - 104
    inner = field(t, 16, top + 100, fw, 72, "17.5", "", "normal", 40, label="Length")
    inner += pools.unit_toggle(t, 16 + fw + 12, top + 108, 104, 56)
    y = top + 210
    inner += field(t, 16, y, d.w - 32, 48, "Hotel", "", "focus", 17, label="Name (optional)")
    inner += text(16, y + 70, "Names stay on this phone. They stay off widgets and", 13, 600, th["textSecondary"])
    inner += text(16, y + 88, "share images unless you choose otherwise.", 13, 600, th["textSecondary"])
    pv = y + 120
    inner += panel(16, pv, d.w - 32, 92, t, fill=WATER)
    inner += text(32, pv + 30, "Hotel · 17.5 m", 17, 800, INK)
    inner += text(32, pv + 54, "1,000 m is 57 lengths, 997.5 m.", 15, 600, INK)
    inner += text(32, pv + 76, "You'll finish across the pool.", 15, 600, INK)
    body = pools.underlay(t) + sheet(t, top, "Custom pool", inner, left="back")
    return svg_doc(d.w, d.h, background(t) + body, th["canvas"], "Pools sheet — naming a custom pool")


def pools_delete(t):
    base = pools.pools_presets(t)
    ov = dialog(t, "Delete “Hotel”?", ["Saved workouts keep their own", "copy of this pool."], "Cancel", "Delete",
                destructive=True)
    return base.replace("</svg>", ov + "</svg>").replace("Pools sheet — presets and saved pools",
                                                         "Pools sheet — delete a saved pool")
