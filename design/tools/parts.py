"""Comic content parts shared by every screen: lane, hero numbers, panels, fields, callouts, summary."""
from kit import *  # noqa: F401,F403
from chrome import layout


# --------------------------------------------------------------------------- numbers
def marks_width(parts, size, unit_size=None):
    pad, gap = round(size * 0.12), round(size * 0.16)
    w = 0
    for i, (s, changed) in enumerate(parts):
        w += tw(s, size, 900) + gap + ((2 * pad if i > 0 else pad) if changed else 0)
    w -= gap
    if unit_size:
        w += max(4, gap * 0.6) + tw("m", unit_size, 900)
    return w


def hero_with_marks(x, y, parts, size, t, color, unit_size=None, unit="m"):
    """parts: list of (text, changed). Changed parts get a Punch marker behind them."""
    out = ""
    pad = round(size * 0.12)
    gap = round(size * 0.16)
    cx = x
    for i, (s, changed) in enumerate(parts):
        wdt = tw(s, size, 900)
        if changed:
            if i > 0:
                cx += pad
            out += rect(cx - pad, y - size * 0.80, wdt + 2 * pad, size * 0.94, 8 if size > 30 else 6,
                        fill=PUNCH, stroke=INK, sw=1.5)
        out += text(cx, y, s, size, 900, INK if changed else color, tabular=True)
        if changed and A11Y["nocolor"]:  # shape cue: heavy underline under every changed value
            out += rect(cx - pad, y + size * 0.22, wdt + 2 * pad, max(2.5, size * 0.07), 1.5, fill=color)
        cx += wdt + (pad if changed else 0) + gap
    if unit_size:
        out += text(cx - gap + max(4, gap * 0.6), y, unit, unit_size, 900, color)
    return out


def wall_arrow(x, y, direction, color, size=1.0):
    """Arrow pointing to the finish wall. Always paired with words ('Ends at Start')."""
    s = size
    if direction == "left":
        return (f'<path d="M{x + 7 * s},{y} H{x - 7 * s} M{x - 2 * s},{y - 5 * s} L{x - 7 * s},{y} L{x - 2 * s},{y + 5 * s}" '
                f'fill="none" stroke="{color}" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/>')
    return (f'<path d="M{x - 7 * s},{y} H{x + 7 * s} M{x + 2 * s},{y - 5 * s} L{x + 7 * s},{y} L{x + 2 * s},{y + 5 * s}" '
            f'fill="none" stroke="{color}" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/>')


def finish_label(x_right, y, wall, color, size=15):
    """Right-aligned 'Ends at Start' / 'Ends at Far' with arrow on its left."""
    label = f"Ends at {wall}"
    out = text(x_right, y, label, size, 800, color, "end")
    ax = x_right - tw(label, size, 800) - 12
    return out + wall_arrow(ax, y - 5, "left" if wall == "Start" else "right", color)


# --------------------------------------------------------------------------- lane
def lane_route(t, y, h, title, note="", n=2, partial=None, partial_label="", marker=None, empty=False,
               reverse=False, x=16, w=None):
    """Swimming lane. n = whole lengths per rep; partial = fraction of one more length (problem state);
    marker = (fraction, label) for a planned-distance tick; long routes compress with a count pill;
    reverse = the swim starts at the Far wall (walls never move: Start is always on the left)."""
    d, L = dev(), layout()
    w = w or d.w - 2 * x
    out = panel(x, y, w, h, t, fill=WATER)
    # Walls sit inside the panel's corner radius; their labels get their own strip under the walls so the
    # text never touches a wall, a rope or the rounded border.
    left, right = x + 42, x + w - 42
    top, bot = y + 48, y + h - 30
    ropes = int((right - left - 12) / 20)
    for yy in (top - 8, bot + 4):
        for i in range(ropes + 1):
            fx = left + 6 + i * ((right - left - 12) / ropes)
            out += f'<circle cx="{fx:.1f}" cy="{yy}" r="2.6" fill="{PAPER}" stroke="{INK}" stroke-width="1.3"/>'
    # Walls start below the title line so a long title never runs into them (round 10).
    out += rect(left - 10, top - 12, 10, bot - top + 20, 4, fill=INK)
    out += rect(right, top - 12, 10, bot - top + 20, 4, fill=INK)
    out += text(left - 5, y + h - 8, "Start", 13, 700, INK, "middle")
    out += text(right + 5, y + h - 8, "Far", 13, 700, INK, "middle")
    out += text(x + 16, y + 26, title, 17, 800, INK)
    if note:
        out += text(x + w - 16, y + 26, note, 13, 600, INK, "end")
    Lx, Rx = left + 18, right - 18
    fsz = L["flip"]
    if empty:
        return out + flip(Lx + 6, (top + bot) / 2 - 4, fsz, "idle", "right", t)

    compressed = n > 3 and not partial
    rows_n = n + 1 if partial else ((3 if n % 2 else 2) if compressed else n)
    span = bot - top - 24
    ys = [(top + bot) / 2 - 4] if rows_n == 1 else [top + 8 + i * span / (rows_n - 1) for i in range(rows_n)]

    def seg(x1, x2, yy, dashed=False):
        dsh = ' stroke-dasharray="2 7"' if dashed else ""
        return f'<path d="M{x1:.1f},{yy:.1f} H{x2:.1f}" stroke="{INK}" stroke-width="3" stroke-linecap="round"{dsh}/>'

    def turn(xx, y1, y2, side):
        r = (y2 - y1) / 2
        return (f'<path d="M{xx:.1f},{y1:.1f} A{r:.1f},{r:.1f} 0 0 {1 if side == "right" else 0} {xx:.1f},{y2:.1f}" '
                f'fill="none" stroke="{INK}" stroke-width="3" stroke-linecap="round"/>')

    for i, yy in enumerate(ys):
        ltr = (i % 2 == 0) != reverse
        a, b = (Lx, Rx) if ltr else (Rx, Lx)
        last = i == rows_n - 1
        if i < rows_n - 1:
            out += turn(Rx if ltr else Lx, yy, ys[i + 1], "right" if ltr else "left")
        if partial and last:
            px = Lx + (Rx - Lx) * partial
            out += seg(Lx, px - 14, yy) + seg(px + 16, Rx, yy, dashed=True)
            out += flip(px + 2, yy - 4, fsz, "puzzled", "right", t, ghost=True)
            out += text(px, y + h - 8, partial_label, 13, 700, INK, "middle", True)
        elif last:
            end = Rx - 46 if ltr else Lx + 46
            out += seg(a, end, yy)
            hx = 8 if ltr else -8
            out += (f'<path d="M{end - hx:.1f},{yy - 6:.1f} L{end:.1f},{yy:.1f} L{end - hx:.1f},{yy + 6:.1f}" fill="none" '
                    f'stroke="{INK}" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/>')
            fx = Rx - 10 if ltr else Lx + 10
            out += flip(fx, yy - 2, fsz, "landing", "right" if ltr else "left", t)
        elif compressed and i == 0 and rows_n == 2 or compressed and i == 1:
            out += seg(a, a + (30 if ltr else -30), yy) + seg(a + (36 if ltr else -36), b, yy, dashed=True)
        else:
            out += seg(a, b, yy)
    if compressed:
        pill = f"{n:,} lengths"
        pw = tw(pill, 13, 800) + 20
        py = (ys[0] + ys[1]) / 2
        out += rect((Lx + Rx) / 2 - pw / 2, py - 12, pw, 24, 12, fill=PAPER, stroke=INK, sw=1.5)
        out += text((Lx + Rx) / 2, py + 4.5, pill, 13, 800, INK, "middle", True)
    if marker:
        frac, lab = marker
        mx = Lx + (Rx - Lx) * frac
        out += f'<path d="M{mx:.1f},{ys[0] - 12:.1f} V{bot + 2:.1f}" stroke="{INK}" stroke-width="2" stroke-dasharray="3 3"/>'
        out += text(mx, y + h - 8, lab, 13, 700, INK, "middle", True)
    return out


# --------------------------------------------------------------------------- panels
def square_panel(x, y, t, title, parts, lengths, total, badge_label, w=174.5, h=174):
    th = THEMES[t]
    out = panel(x, y, w, h, t)
    out += text(x + 14, y + 30, title, 17, 700, th["text"])
    hy = y + 84 if h >= 170 else y + 72
    size = 32 if w > 190 else 28
    out += hero_with_marks(x + 14, hy + (4 if w > 190 else 0), parts, size, t, th["text"], unit_size=18)
    out += text(x + 14, hy + 26, lengths, 15, 600, th["textSecondary"])
    out += text(x + 14, y + h - 20, total, 17, 900, th["text"], tabular=True)
    b, _ = badge(x + 14 + tw(total, 17, 900) + 10, y + h - 26, badge_label)
    return out + b


def field(t, x, y, w, h, value, unit="", state="normal", size=22, label="", placeholder=False):
    """Text field. focus = heavy outline + caret; error = Punch fill + ink outline (always paired with
    an icon and message)."""
    th = THEMES[t]
    out = ""
    if label:
        out += text(x, y - 8, label, 13, 700, th["textSecondary"])
    fill, stroke, sw, fg = th["surface"], th["outline"], 2, th["text"]
    if state == "focus":
        stroke, sw = th["text"], 3
    if state == "error":
        fill, stroke, sw, fg = PUNCH, INK, 3, INK
    out += rect(x, y, w, h, 12, fill=fill, stroke=stroke, sw=sw)
    by = y + h / 2 + size * 0.36
    color = th["textSecondary"] if placeholder else fg
    out += text(x + 14, by, value, size, 900 if not placeholder else 600, color, tabular=True)
    vx = x + 14 + tw(value, size, 900)
    if unit:
        out += text(vx + 6, by, unit, size * 0.6, 900, fg)
    if state in ("focus", "error"):
        cx = vx + (tw(unit, size * 0.6, 900) + 10 if unit else 3)
        out += rect(cx, y + h / 2 - size * 0.5, 2.5, size, 1, fill=fg)
    return out


def error_line(t, x, y, message):
    """Inline error: warning glyph + words; never colour alone."""
    th = THEMES[t]
    out = (f'<path d="M{x + 9},{y - 13} L{x + 18},{y + 3} H{x} Z" fill="{PUNCH}" stroke="{th["text"]}" '
           f'stroke-width="1.8" stroke-linejoin="round"/>'
           f'<path d="M{x + 9},{y - 7} V{y - 3}" stroke="{INK}" stroke-width="2" stroke-linecap="round"/>'
           f'<circle cx="{x + 9}" cy="{y}" r="1.2" fill="{INK}"/>')
    return out + text(x + 26, y + 1, message, 15, 700, th["text"])


def callout(t, x, y, w, title, lines):
    """Prominent warning panel: ink outline, Punch warning badge, plain words."""
    th = THEMES[t]
    h = 50 + 21 * len(lines)
    out = panel(x, y, w, h, t)
    out += (f'<circle cx="{x + 28}" cy="{y + 28}" r="13" fill="{PUNCH}" stroke="{INK}" stroke-width="2"/>'
            f'<path d="M{x + 28},{y + 21} V{y + 29}" stroke="{INK}" stroke-width="3" stroke-linecap="round"/>'
            f'<circle cx="{x + 28}" cy="{y + 35}" r="1.8" fill="{INK}"/>')
    out += text(x + 52, y + 33, title, 17, 800, th["text"])
    for i, ln in enumerate(lines):
        out += text(x + 52, y + 58 + i * 21, ln, 15, 500, th["text"])
    return out, h


def toggle_switch(x, y, on, t):
    """Native switch (system green when on, so state never depends on the brand palette)."""
    th = THEMES[t]
    track = "#34C759" if on else ("rgba(16,28,52,0.16)" if t == "light" else "rgba(255,255,255,0.22)")
    kx = x + 51 - 15.5 if on else x + 15.5
    labels = ""
    if A11Y["nocolor"]:  # iOS On/Off labels: a bar when on, a ring when off
        labels = (rect(x + 13, y + 9, 2.5, 13, 1.25, fill="#FFFFFF") if on else
                  f'<circle cx="{x + 37}" cy="{y + 15.5}" r="5" fill="none" stroke="{th["text"]}" stroke-width="2"/>')
    return (rect(x, y, 51, 31, 15.5, fill=track) + labels +
            f'<circle cx="{kx}" cy="{y + 15.5}" r="13.5" fill="#FFFFFF" filter="url(#glassShadow)"/>' +
            ("" if on else rect(x, y, 51, 31, 15.5, fill="none", stroke=th["glassStroke"], sw=1)))


def toggle_row(t, y, on, title, body_lines):
    th = THEMES[t]
    d = dev()
    h = 44 + 19 * len(body_lines)
    out = panel(16, y, d.w - 32, h, t)
    out += text(32, y + 30, title, 17, 700, th["text"])
    for i, ln in enumerate(body_lines):
        out += text(32, y + 52 + i * 19, ln, 13, 600, th["textSecondary"])
    out += toggle_switch(d.w - 32 - 16 - 51, y + 14, on, t)
    return out, h


def summary_panel(t, x, y, w, cells, h=72):
    """Sticky workout summary. cells: (label, value, kind) with kind in plain | exact | over | under | wall-Start |
    wall-Far | muted."""
    th = THEMES[t]
    out = panel(x, y, w, h, t)
    cw = w / len(cells)
    for i, (label, value, kind) in enumerate(cells):
        cx = x + i * cw + 12
        if i:
            out += rect(x + i * cw, y + 14, 1.5, h - 28, 0.75, fill=th["outline"], extra='opacity="0.25"')
        out += text(cx, y + 26, label, 12, 700, th["textSecondary"])
        vy = y + 54
        if kind in ("over", "under"):
            b, _ = badge(cx, vy - 6, value, size=15)
            out += b
        elif kind == "exact":
            out += text(cx, vy, value, 17, 900, th["text"], tabular=True)
            out += check_circle(cx + tw(value, 17, 900) + 14, vy - 6, 8, fill=th["text"], mark=th["surface"])
        elif kind.startswith("wall"):
            wall = kind.split("-")[1]
            out += wall_arrow(cx + 8, vy - 6, "left" if wall == "Start" else "right", th["text"])
            out += text(cx + 22, vy, wall, 17, 900, th["text"])
        elif kind == "muted":
            out += text(cx, vy, value, 17, 900, th["textSecondary"], tabular=True)
        else:
            out += text(cx, vy, value, 17, 900, th["text"], tabular=True)
    return out


def badges_wrap(x, y, max_w, labels, gap=8, row_h=30):
    """Lay out Punch badges left to right, wrapping. Returns (svg, rows)."""
    out, cx, rows = "", x, 1
    for lab in labels:
        w = tw(lab, 13) + 18
        if cx > x and cx + w > x + max_w:
            cx, y, rows = x, y + row_h, rows + 1
        svg, w = badge(cx, y, lab)
        out += svg
        cx += w + gap
    return out, rows


def widget_small(t, x, y, s=158):
    """Home Screen systemSmall preview for the pinned plan (planned totals, never live progress)."""
    th = THEMES[t]
    bg = PAPER if t == "light" else BRAND["night"]
    fg = INK if t == "light" else PAPER
    out = rect(x, y, s, s, 24, fill=bg, stroke=th["glassStroke"], sw=1, extra='filter="url(#glassShadow)"')
    cw = tw("20 m pool", 12, 800) + 20
    out += rect(x + 14, y + 14, cw, 24, 12, fill=CAP, stroke=INK, sw=2)
    out += text(x + 24, y + 30, "20 m pool", 12, 800, INK)
    out += text(x + 14, y + 98, "60", 60, 900, fg, tabular=True)
    out += text(x + 16, y + 118, "lengths", 15, 800, fg)
    out += text(x + 16, y + s - 16, "1,200 m", 13, 800, fg, tabular=True)
    out += flip(x + s - 30, y + s - 34, 46, "landing", "left", t)
    return out
