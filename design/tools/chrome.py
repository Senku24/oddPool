"""Native iOS chrome drawn for mockups: status bar, toolbar, tab bar, sheet, alert, toast, keyboard.

Everything here stands in for system UI (Liquid Glass), so it stays quiet and un-comic.
Positions come from the current device (kit.dev()).
"""
from kit import *  # noqa: F401,F403


# --------------------------------------------------------------------------- layout
def layout():
    """Vertical rhythm for the current device. 393 values match round 1 exactly."""
    d = dev()
    T = d.top + 1 if d.island else d.top + 4
    chip_y = T + 50 - (3 if d.compact else 0)
    hero = 44 if d.compact else (60 if d.wide else 56)
    hero_y = chip_y + (72 if d.compact else 96)
    lane_h = 132 if d.compact else (156 if d.wide else 140)
    lane_y = hero_y + 36
    tab_y = d.h - (70 if not d.island else 86)
    return dict(
        T=T, chip_y=chip_y, hero=hero, hero_y=hero_y, sub_y=hero_y + 22, lane_y=lane_y, lane_h=lane_h,
        panels_y=lane_y + lane_h + (12 if d.compact else 16), cw=d.w - 32, sq_w=(d.w - 44) / 2,
        sq_h=142 if d.compact else (190 if d.wide else 174),
        tab_y=tab_y, actions_y=tab_y - 76, flip=34 if d.compact else 40,
    )


# --------------------------------------------------------------------------- status bar
def status_bar(t):
    d = dev()
    c = THEMES[t]["statusInk"]
    W = d.w
    if not d.island:  # classic 20 pt bar (iPhone SE)
        out = text(W / 2, 15, "9:41", 12, 600, c, "middle")
        for i, hgt in enumerate((3, 5, 7, 9)):
            out += rect(7 + i * 4.5, 13 - hgt, 3, hgt, 0.8, fill=c)
        out += rect(W - 33, 5, 22, 10.5, 3, fill="none", stroke=c, sw=1, extra='opacity="0.45"')
        out += rect(W - 31.5, 6.5, 19, 7.5, 1.8, fill=c)
        out += rect(W - 10, 8.5, 1.5, 3.5, 0.7, fill=c, extra='opacity="0.45"')
        return out
    dy = 3 if d.wide else 0
    tx = 60 if d.wide else 54
    out = text(tx, 37 + dy, "9:41", 17, 600, c, "middle")
    out += rect(W / 2 - 62, 11, 124, 37, 18.5, fill="#000")
    for i, hgt in enumerate((4, 6.5, 9, 11.5)):
        out += rect(W - 97 + i * 5, 32 + dy - hgt, 3.2, hgt, 1, fill=c)
    wx = W - 64.5
    out += (f'<g fill="none" stroke="{c}" stroke-width="2.1" stroke-linecap="round">'
            f'<path d="M{wx - 7.5},{24.5 + dy} Q{wx},{18 + dy} {wx + 7.5},{24.5 + dy}"/>'
            f'<path d="M{wx - 4.5},{27.8 + dy} Q{wx},{24 + dy} {wx + 4.5},{27.8 + dy}"/></g>'
            f'<circle cx="{wx}" cy="{31 + dy}" r="1.6" fill="{c}"/>')
    out += rect(W - 51, 21 + dy, 25, 12.5, 3.8, fill="none", stroke=c, sw=1.2, extra='opacity="0.45"')
    out += rect(W - 49, 23 + dy, 21, 8.5, 2.4, fill=c)
    out += rect(W - 24.5, 25 + dy, 1.8, 4.5, 0.9, fill=c, extra='opacity="0.45"')
    return out


def home_indicator(t, color=None):
    d = dev()
    if not d.island:
        return ""
    return rect(d.w / 2 - 67, d.h - 14, 134, 5, 2.5, fill=color or THEMES[t]["statusInk"])


# --------------------------------------------------------------------------- toolbar / tab bar
def glass_circle(cx, cy, t, r=22):
    th = THEMES[t]
    return f'<circle cx="{cx}" cy="{cy}" r="{r}" fill="{th["glass"]}" stroke="{th["glassStroke"]}" stroke-width="1"/>'


def toolbar(t, mode="Quick"):
    th = THEMES[t]
    d, L = dev(), layout()
    T = L["T"]
    out = rect(16, T, 196, 36, 18, fill=th["glass"], stroke=th["glassStroke"], sw=1)
    sel_x = 19 if mode == "Quick" else 113
    out += rect(sel_x, T + 3, 94, 30, 15, fill=th["surface"] if t == "light" else "rgba(255,255,255,0.18)",
                stroke=th["glassStroke"], sw=1)
    out += text(66, T + 23, "Quick", 15, 700 if mode == "Quick" else 500, th["text"], "middle")
    out += text(160, T + 23, "Workout", 15, 700 if mode == "Workout" else 500, th["text"], "middle")
    out += glass_circle(d.w - 38, T + 18, t)
    out += gear_icon(d.w - 38, T + 18, th["text"])
    return out


def tab_icon(kind, cx, cy, c):
    if kind == "convert":
        return swap_icon(cx, cy, c)
    if kind == "saved":
        return (f'<path d="M{cx-7},{cy-10} H{cx+7} V{cy+10} L{cx},{cy+5} L{cx-7},{cy+10} Z" fill="none" '
                f'stroke="{c}" stroke-width="2.2" stroke-linejoin="round"/>')
    return (f'<circle cx="{cx}" cy="{cy+1.5}" r="9" fill="none" stroke="{c}" stroke-width="2.2"/>'
            f'<path d="M{cx},{cy+1.5} V{cy-4} M{cx-3},{cy-10.5} H{cx+3}" stroke="{c}" stroke-width="2.2" stroke-linecap="round"/>')


def tab_bar(t, active="Convert"):
    th = THEMES[t]
    d, L = dev(), layout()
    x, y, w, h = 20, L["tab_y"], d.w - 40, 60
    out = f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="30" fill="{th["glass"]}" stroke="{th["glassStroke"]}" stroke-width="1" filter="url(#glassShadow)"/>'
    seg = (w - 8) / 3
    for i, (label, kind) in enumerate((("Convert", "convert"), ("Saved", "saved"), ("Pace", "pace"))):
        tx = x + 4 + i * seg
        is_active = label == active
        if is_active:
            out += rect(tx, y + 4, seg, h - 8, 26, fill=th["glassSel"])
        c = th["text"] if is_active else th["tabInactive"]
        out += tab_icon(kind, tx + seg / 2, y + 23, c)
        out += text(tx + seg / 2, y + 48, label, 10, 700 if is_active else 600, c, "middle")
    return out + home_indicator(t)


def bottom_fade(t, y):
    """Scroll-edge fade behind sticky actions (iOS 26 does this natively for bars)."""
    d = dev()
    return (f'<rect x="0" y="{y - 24}" width="{d.w}" height="24" fill="url(#fade-{t})"/>'
            + rect(0, y, d.w, d.h - y, fill=THEMES[t]["canvas"]))


def screen(t, body, title, active="Convert", tabs=True, overlay=""):
    d = dev()
    chrome_bottom = tab_bar(t, active) if tabs else ""
    return svg_doc(d.w, d.h, background(t) + status_bar(t) + body + chrome_bottom + overlay,
                   THEMES[t]["canvas"], title)


# --------------------------------------------------------------------------- overlays
def dim(t):
    d = dev()
    return rect(0, 0, d.w, d.h, fill="#081323", extra=f'opacity="{0.42 if t == "light" else 0.6}"')


def sheet(t, top, title, inner, left="close", right="done", right_enabled=True):
    """Native large-detent sheet. Comic content goes in `inner`; chrome stays system."""
    th = THEMES[t]
    d = dev()
    bg = PAPER if t == "light" else EXTRA["surfaceDark"]
    out = dim(t)
    out += f'<path d="M0,{top + 38} Q0,{top} 38,{top} H{d.w - 38} Q{d.w},{top} {d.w},{top + 38} V{d.h + 2} H0 Z" fill="{bg}"/>'
    out += rect(d.w / 2 - 18, top + 6, 36, 5, 2.5, fill=th["textSecondary"], extra='opacity="0.5"')
    cy = top + 38
    out += glass_circle(36, cy, t, 20)
    if left == "close":
        out += (f'<path d="M30,{cy - 6} L42,{cy + 6} M42,{cy - 6} L30,{cy + 6}" stroke="{th["text"]}" '
                f'stroke-width="2.4" stroke-linecap="round"/>')
    else:
        out += (f'<path d="M39,{cy - 7} L32,{cy} L39,{cy + 7}" fill="none" stroke="{th["text"]}" stroke-width="2.4" '
                f'stroke-linecap="round" stroke-linejoin="round"/>')
    out += text(d.w / 2, cy + 6, title, 17, 700, th["text"], "middle")
    if right == "done":
        fill = CAP if right_enabled else th["glass"]
        mark = INK if right_enabled else th["textSecondary"]
        out += f'<circle cx="{d.w - 36}" cy="{cy}" r="20" fill="{fill}" stroke="{th["glassStroke"]}" stroke-width="1"/>'
        out += (f'<path d="M{d.w - 43},{cy} L{d.w - 38},{cy + 5} L{d.w - 29},{cy - 5}" fill="none" stroke="{mark}" '
                f'stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"/>')
    return out + inner


def alert(t, title, lines, secondary, primary):
    """iOS 26 alert: centred glass card, capsule buttons. Primary uses the app tint (Cap)."""
    th = THEMES[t]
    d = dev()
    w = 300
    h = 116 + 20 * len(lines)
    x, y = (d.w - w) / 2, (d.h - h) / 2
    card = "rgba(255,253,247,0.97)" if t == "light" else "rgba(30,40,60,0.97)"
    out = dim(t) + rect(x, y, w, h, 32, fill=card)
    out += text(d.w / 2, y + 40, title, 17, 700, th["text"], "middle")
    for i, ln in enumerate(lines):
        out += text(d.w / 2, y + 66 + i * 20, ln, 15, 500, th["text"], "middle")
    by = y + h - 64
    bw = (w - 44) / 2
    out += rect(x + 16, by, bw, 48, 24, fill=th["glassSel"])
    out += text(x + 16 + bw / 2, by + 30, secondary, 17, 600, th["text"], "middle")
    out += rect(x + 28 + bw, by, bw, 48, 24, fill=CAP)
    out += text(x + 28 + bw * 1.5, by + 30, primary, 17, 800, INK, "middle")
    return out


def toast(t, y, message, action):
    """Undo toast: ink pill (paper in dark), action named in words."""
    d = dev()
    fill, fg = (INK, PAPER) if t == "light" else (PAPER, INK)
    act = CAP if t == "light" else INK
    w = d.w - 32
    out = rect(16 + 3, y + 3, w, 52, 26, fill=THEMES[t]["shadow"], extra='opacity="0.35"')
    out += rect(16, y, w, 52, 26, fill=fill)
    out += text(36, y + 32, message, 15, 700, fg)
    out += text(16 + w - 24, y + 32, action, 17, 900, act, "end")
    return out


# --------------------------------------------------------------------------- keyboard
KB_KEYS = [("1", ""), ("2", "ABC"), ("3", "DEF"), ("4", "GHI"), ("5", "JKL"), ("6", "MNO"),
           ("7", "PQRS"), ("8", "TUV"), ("9", "WXYZ")]


def keyboard(t, decimal="."):
    """System decimal pad with an app 'Done' accessory bar. Returns (svg, top_y)."""
    d = dev()
    dark = t == "dark"
    bg = "#2C2C2E" if dark else "#D2D5DB"
    key = "#5B5B5F" if dark else "#FFFFFF"
    ink = "#FFFFFF" if dark else "#000000"
    rows_h = 4 * 46 + 3 * 7
    pad_bottom = 34 + 10 if d.island else 8
    kb_h = 8 + rows_h + pad_bottom
    acc_h = 44
    top = d.h - kb_h - acc_h
    out = rect(0, top, d.w, acc_h, fill="#3A3A3C" if dark else "#E9EAEE")
    out += text(d.w - 18, top + 28, "Done", 17, 700, ink, "end")
    out += rect(0, top + acc_h, d.w, kb_h, fill=bg)
    kw = (d.w - 6 * 2 - 6 * 2) / 3
    y0 = top + acc_h + 8
    cells = KB_KEYS + [(decimal, "x"), ("0", ""), ("del", "x")]
    for i, (lab, sub) in enumerate(cells):
        cx = 6 + (i % 3) * (kw + 6)
        cy = y0 + (i // 3) * 53
        if sub != "x":
            out += rect(cx, cy, kw, 46, 8, fill=key, extra='filter="url(#glassShadow)"')
        if lab == "del":
            mx, my = cx + kw / 2, cy + 23
            out += (f'<path d="M{mx - 14},{my} L{mx - 7},{my - 9} H{mx + 13} V{my + 9} H{mx - 7} Z" fill="none" '
                    f'stroke="{ink}" stroke-width="1.8" stroke-linejoin="round"/>'
                    f'<path d="M{mx - 2},{my - 4} L{mx + 6},{my + 4} M{mx + 6},{my - 4} L{mx - 2},{my + 4}" '
                    f'stroke="{ink}" stroke-width="1.8" stroke-linecap="round"/>')
        elif sub and sub != "x":
            out += text(cx + kw / 2, cy + 25, lab, 25, 400, ink, "middle")
            out += text(cx + kw / 2, cy + 39, sub, 10, 700, ink, "middle", extra='letter-spacing="2"')
        else:
            out += text(cx + kw / 2, cy + 31, lab, 25, 400, ink, "middle")
    out += home_indicator(t, "#FFFFFF" if dark else "#000000")
    return out, top
