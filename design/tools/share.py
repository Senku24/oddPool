"""Share: the export card (opaque, high contrast, paginated at row boundaries), the preview sheet,
the system share-sheet handoff, and the pin flow (stamp + Add widget hint).

Sample card = app.md §03 demo. Long card = 14 sets in a 25 m pool, all exact:
4,150 m, 166 lengths, every set ends at Start.
"""
from kit import *  # noqa: F401,F403
from chrome import layout, sheet, glyph, close_button, home_indicator, dialog
from parts import toggle_row, widget_small, wall_arrow
import workout

CARD_W = 360
ADDRESS = "oddpool.paulnixon.in"  # App/Root/Website.swift
SAMPLE = dict(title="Sample workout", pool="20 m pool", total="1,200 m", lengths="60", wall="Start",
              foot="Planned 1,200 m · 2 sets changed", rows=[
                  dict(label="Warm-up", swim="1 × 10", ends="Start", dist="200 m", each="", rest="—"),
                  dict(label="Free", swim="10 × 2", ends="Start", dist="400 m", each="40 m each", rest="15 s",
                       was="was 8 × 50 m"),
                  dict(label="Back", swim="4 × 5", ends="Start", dist="400 m", each="100 m each", rest="20 s"),
                  dict(label="Sprint", swim="5 × 1", ends="Far", dist="100 m", each="20 m each", rest="30 s",
                       was="was 4 × 25 m"),
                  dict(label="Easy", swim="1 × 5", ends="Start", dist="100 m", each="", rest="—"),
              ])


def _long_rows():
    spec = [("Warm-up", 1, 400, 0), ("Drill", 6, 50, 15), ("Kick", 4, 50, 20), ("Pull", 4, 100, 15),
            ("Main", 8, 100, 20), ("Easy", 1, 100, 0), ("Build", 4, 75, 15), ("Sprint", 8, 25, 30),
            ("Easy", 1, 100, 0), ("Back", 4, 50, 15), ("IM", 4, 100, 20), ("Kick", 6, 25, 20),
            ("Pull", 2, 200, 30), ("Cool-down", 1, 200, 0)]
    rows = []
    for label, reps, m, rest in spec:
        rows.append(dict(label=label, swim=f"{reps} × {m // 25}", ends="Start", dist=f"{reps * m:,} m",
                         each=f"{m} m each" if reps > 1 else "", rest=f"{rest} s" if rest else "—"))
    return rows


LONG = dict(title="Long set", pool="25 m pool", total="4,150 m", lengths="166", wall="Start",
            foot="Planned 4,150 m · no sets changed", rows=_long_rows())
PER_PAGE = 9


def card_height(n_rows, last):
    return 120 + 44 * n_rows + (88 if last else 36) + 44


def share_card(w, page=1, pages=1, height=None):
    """One export page at 1× points (rendered at 3× in the app). Always light: it is printed and shared."""
    rows = w["rows"][(page - 1) * PER_PAGE: page * PER_PAGE]
    last = page == pages
    H = height or card_height(len(rows), last)
    W = CARD_W
    g = rect(0, 0, W, H, 18, fill=PAPER, stroke=INK, sw=3)
    g += f'<path d="M1.5,88 V19.5 Q1.5,1.5 19.5,1.5 H{W - 19.5} Q{W - 1.5},1.5 {W - 1.5},19.5 V88 Z" fill="{WATER}"/>'
    g += rect(0, 87, W, 3, 0, fill=INK)
    g += text(20, 40, w["title"], 22, 800, INK)
    cw = tw(w["pool"], 12, 800) + 20
    g += rect(20, 52, cw, 24, 12, fill=CAP, stroke=INK, sw=2) + text(30, 68, w["pool"], 12, 800, INK)
    g += text(W - 20, 40, w["total"], 22, 900, INK, "end", True)
    g += text(W - 20, 62, f'{w["lengths"]} lengths', 13, 800, INK, "end", True)
    sec = 'opacity="0.72"'
    g += text(20, 110, "Set", 12, 700, INK, extra=sec)
    g += text(128, 110, "Reps × lengths", 12, 700, INK, extra=sec)
    g += text(276, 110, "Distance", 12, 700, INK, "end", extra=sec)
    g += text(340, 110, "Rest", 12, 700, INK, "end", extra=sec)
    for i, r in enumerate(rows):
        ry = 120 + i * 44
        g += rect(20, ry, W - 40, 1, 0, fill=INK, extra='opacity="0.2"')
        g += text(20, ry + 22, r["label"], 15, 700, INK)
        if r.get("was"):
            pw = tw(r["was"], 10.5, 800) + 12
            g += rect(20, ry + 27, pw, 15, 7.5, fill=PUNCH, stroke=INK, sw=1.2)
            g += text(26, ry + 38, r["was"], 10.5, 800, INK)
        g += text(128, ry + 23, r["swim"], 17, 900, INK, tabular=True)
        g += wall_arrow(134, ry + 34, "left" if r["ends"] == "Start" else "right", INK, 0.55)
        g += text(144, ry + 38, f'ends {r["ends"]}', 11, 700, INK)
        g += text(276, ry + 22, r["dist"], 15, 800, INK, "end", True)
        if r["each"]:
            g += text(276, ry + 37, r["each"], 11, 600, INK, "end", True)
        g += text(340, ry + 23, r["rest"], 15, 700, INK, "end", True)
    fy = 120 + 44 * len(rows)
    if last:
        g += rect(20, fy + 4, W - 40, 3, 0, fill=INK)
        g += text(20, fy + 32, "Total", 15, 800, INK)
        g += text(128, fy + 32, f'{w["lengths"]} lengths', 17, 900, INK, tabular=True)
        g += text(340, fy + 32, w["total"], 17, 900, INK, "end", True)
        g += wall_arrow(28, fy + 51, "left" if w["wall"] == "Start" else "right", INK, 0.8)
        g += text(40, fy + 56, f'Ends at {w["wall"]}', 13, 800, INK)
        g += text(20, fy + 76, w["foot"], 12, 600, INK)
    else:
        g += text(20, fy + 26, f"Continues on page {page + 1}", 13, 700, INK)
    g += rect(20, H - 44, W - 40, 1, 0, fill=INK, extra='opacity="0.2"')
    g += text(20, H - 17, f"Page {page} of {pages}", 12, 700, INK)
    width = tw(ADDRESS, 12, 700)
    x = W - 20 - width
    g += flip(x - 21, H - 25, 26, "idle", "right", "light")
    g += text(x, H - 26, "OddPool", 15, 900, INK)
    g += text(x, H - 11, ADDRESS, 12, 700, INK, extra=f'textLength="{width:.1f}" lengthAdjust="spacingAndGlyphs"')
    return g, H


def placed(svg, x, y, s):
    return f'<g transform="translate({x:.1f},{y:.1f}) scale({s})">{svg}</g>'


def export_cards():
    """Standalone export pages: {filename: svg}."""
    out = {}
    g, h = share_card(SAMPLE)
    out["share-card-sample.svg"] = svg_doc(CARD_W, h, g, PAPER, "Share card — sample workout, 1 page")
    H = card_height(PER_PAGE, False)
    for p in (1, 2):
        g, h = share_card(LONG, p, 2, H)
        out[f"share-card-long-p{p}.svg"] = svg_doc(CARD_W, h, g, PAPER, f"Share card — long set, page {p} of 2")
    return out


# --------------------------------------------------------------------------- preview sheet
def preview_inner(t, top, multi):
    th = THEMES[t]
    d = dev()
    if multi:
        H = card_height(PER_PAGE, False)
        s = 0.66
        cw = CARD_W * s
        x = (d.w - cw) / 2
        g1, _ = share_card(LONG, 1, 2, H)
        g2, _ = share_card(LONG, 2, 2, H)
        inner = placed(g1, x, top + 70, s) + placed(g2, x + cw + 16, top + 70, s)
        y = top + 70 + H * s + 20
        inner += f'<circle cx="{d.w / 2 - 8}" cy="{y}" r="4" fill="{th["text"]}"/>'
        inner += f'<circle cx="{d.w / 2 + 8}" cy="{y}" r="4" fill="{th["textSecondary"]}" opacity="0.5"/>'
        inner += text(d.w / 2, y + 26, "2 pages · split between sets", 13, 700, th["textSecondary"], "middle")
    else:
        s = 0.76
        g, H = share_card(SAMPLE)
        cw = CARD_W * s
        inner = placed(g, (d.w - cw) / 2, top + 70, s)
        y = top + 70 + H * s + 8
        inner += text(d.w / 2, y + 18, "1 page · PNG image", 13, 700, th["textSecondary"], "middle")
    ty = y + 42
    tg, th_ = toggle_row(t, ty, False, "Include notes", ["Notes and pool names stay off", "the image unless you turn this on."])
    inner += tg
    by = ty + th_ + 16
    limit = d.h - (34 + 8 if d.island else 12) - 56
    if by > limit:  # compact screens: the sheet scrolls, the action stays pinned above a fade
        by = limit
        inner += sheet_fade(t, by - 12)
    inner += button(16, by, d.w - 32, "Share image", t, "primary")
    return inner


def sheet_fade(t, y):
    """Scroll-edge fade in the sheet's own colour, behind a pinned sheet action."""
    d = dev()
    bg = PAPER if t == "light" else EXTRA["surfaceDark"]
    gid = f"sheetfade-{t}"
    return (f'<defs><linearGradient id="{gid}" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="{bg}" '
            f'stop-opacity="0"/><stop offset="1" stop-color="{bg}"/></linearGradient></defs>'
            f'<rect x="0" y="{y - 28}" width="{d.w}" height="28" fill="url(#{gid})"/>'
            + rect(0, y, d.w, d.h - y, fill=bg))


def share_preview(t, multi=False):
    th = THEMES[t]
    d = dev()
    body = svg_body(workout.workout_fixture(t))
    full = body + sheet(t, 64, "Share", preview_inner(t, 64, multi), right="none")
    label = "2 pages" if multi else "1 page"
    return svg_doc(d.w, d.h, full, th["canvas"], f"Share — preview, {label}")


def share_target(t, cx, cy, kind, label):
    th = THEMES[t]
    fill = "#FFFFFF" if t == "light" else "#3A3A3C"
    c = th["text"]
    out = f'<circle cx="{cx}" cy="{cy}" r="30" fill="{fill}" stroke="{th["glassStroke"]}" stroke-width="1"/>'
    g = f'<g fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">'
    if kind == "nearby":
        g += (f'<path d="M{cx - 12},{cy + 6} A13,13 0 1 1 {cx + 12},{cy + 6}"/><path d="M{cx - 6},{cy + 3} A7,7 0 1 1 '
              f'{cx + 6},{cy + 3}"/><circle cx="{cx}" cy="{cy}" r="1.5"/>')
    elif kind == "bubble":
        g += f'<path d="M{cx - 13},{cy - 2} q0,-10 13,-10 q13,0 13,10 q0,10 -13,10 q-4,0 -7,-1 l-7,4 l2,-6 q-4,-3 -4,-7 Z"/>'
    elif kind == "mail":
        g += f'<rect x="{cx - 13}" y="{cy - 9}" width="26" height="18" rx="3"/><path d="M{cx - 13},{cy - 8} L{cx},{cy + 2} L{cx + 13},{cy - 8}"/>'
    else:
        g += f'<rect x="{cx - 10}" y="{cy - 12}" width="20" height="24" rx="3"/><path d="M{cx - 5},{cy - 4} H{cx + 5} M{cx - 5},{cy + 2} H{cx + 5} M{cx - 5},{cy + 8} H{cx + 1}"/>'
    out += g + "</g>"
    return out + text(cx, cy + 50, label, 12, 500, th["text"], "middle")


def share_handoff(t):
    """System share sheet over the preview (native; drawn generically, no app logos)."""
    th = THEMES[t]
    d = dev()
    base = share_preview(t).rsplit("</svg>", 1)[0]
    top = d.h - 430
    bg = "#F2F2F7" if t == "light" else "#1C1C1E"
    ov = rect(0, 0, d.w, d.h, fill="#000", extra='opacity="0.25"')
    ov += f'<path d="M0,{top + 38} Q0,{top} 38,{top} H{d.w - 38} Q{d.w},{top} {d.w},{top + 38} V{d.h} H0 Z" fill="{bg}"/>'
    g, H = share_card(SAMPLE)
    s = 0.12
    ov += rect(23, top + 21, CARD_W * s + 2, H * s + 2, 4, fill="#FFFFFF", stroke=th["glassStroke"], sw=1)
    ov += placed(g, 24, top + 22, s)
    ov += text(80, top + 44, "Sample workout", 17, 600, th["text"])
    ov += text(80, top + 64, "PNG image", 13, 500, th["textSecondary"])
    ov += close_button(t, d.w - 38, top + 44)
    ov += rect(0, top + 96, d.w, 1, 0, fill=th["glassStroke"])
    for i, (k, lab) in enumerate((("nearby", "Nearby"), ("bubble", "Messages"), ("mail", "Mail"), ("notes", "Notes"))):
        ov += share_target(t, 54 + i * 95, top + 144, k, lab)
    gy = top + 228
    fill = "#FFFFFF" if t == "light" else "#2C2C2E"
    ov += rect(16, gy, d.w - 32, 156, 26, fill=fill)
    for i, (lab, gl) in enumerate((("Copy", "copy"), ("Save to Files", "files"), ("Print", "print"))):
        ry = gy + i * 52
        if i:
            ov += rect(32, ry, d.w - 48, 1, 0, fill=th["glassStroke"])
        ov += text(32, ry + 32, lab, 17, 500, th["text"])
        ov += glyph(gl, d.w - 44, ry + 26, th["text"])
    ov += home_indicator(t)
    return (base + ov + "</svg>").replace("Share — preview, 1 page", "Share — system share sheet")


# --------------------------------------------------------------------------- pin flow
def stamp(cx, cy, t):
    g = f'<g transform="rotate(-7 {cx} {cy})">'
    w, h = 204, 56
    g += rect(cx - w / 2 + 4, cy - h / 2 + 4, w, h, 12, fill=THEMES[t]["shadow"])
    g += rect(cx - w / 2, cy - h / 2, w, h, 12, fill=CAP, stroke=INK, sw=3)
    g += check_circle(cx - w / 2 + 28, cy, 14)
    g += text(cx + 18, cy + 10, "PINNED", 28, 900, INK, "middle", extra='letter-spacing="2"')
    return g + "</g>"


def pin_done(t):
    th = THEMES[t]
    d = dev()
    W = workout.wl()
    top = d.h - 400
    inner = widget_small(t, 24, top + 74)
    sx = 202
    for i, lines in enumerate((["Touch and hold", "the Home Screen."], ["Tap Edit, then", "Add Widget."],
                               ["Choose OddPool."])):
        y = top + 92 + i * 52
        inner += f'<circle cx="{sx + 11}" cy="{y - 5}" r="11" fill="{CAP}" stroke="{INK}" stroke-width="2"/>'
        inner += text(sx + 11, y, str(i + 1), 13, 900, INK, "middle")
        for j, ln in enumerate(lines):
            inner += text(sx + 30, y + j * 19, ln, 15, 600, th["text"])
    inner += text(24, top + 262, "“Long Sunday” is no longer pinned. It stays in Saved.", 13, 600, th["textSecondary"])
    inner += button(16, top + 284, d.w - 32, "Done", t, "primary")
    ov = stamp(d.w / 2, W["summary_y"] + 36, t) + sheet(t, top, "Pinned to widgets", inner, right="none")
    return workout.workout_fixture(t, overlay=ov).replace("Workout — sample workout, 5 sets, Match distance",
                                                          "Pin flow — stamp and Add widget hint")


def pin_replace(t):
    """Asked only when another plan is pinned; never for the first pin or re-pinning the same plan."""
    ov = dialog(t, "Replace your pinned plan?", ["Your widgets show “Long Sunday” now.", "It stays in Saved either way."],
                "Cancel", "Replace")
    return workout.workout_fixture(t, overlay=ov).replace("Workout — sample workout, 5 sets, Match distance",
                                                          "Pin flow — replace the pinned plan?")
