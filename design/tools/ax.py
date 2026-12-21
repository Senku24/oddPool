"""Launch screen and large-text (accessibility XL, AX3) layouts for the key screens.

AX3 sizes: large title 52, body 40, callout 36, caption 32. Hero numerals cap at about 1.25× so a
number never pushes its own unit off screen. Layouts stack: side-by-side panels become one column,
facts become label/value rows. Native bars keep their system size (Large Content Viewer).
"""
from kit import *  # noqa: F401,F403
from chrome import layout, status_bar, toolbar, tab_bar, screen, close_button, glass_circle, home_indicator
from parts import lane_route, wall_arrow

AX = dict(title=52, body=40, callout=36, caption=32)


def wrap_lines(s, width, size, weight):
    lines, cur = [], ""
    for word in s.split(" "):
        trial = f"{cur} {word}".strip()
        if cur and tw(trial, size, weight) > width:
            lines.append(cur)
            cur = word
        else:
            cur = trial
    return lines + ([cur] if cur else [])


def para(x, y, s, width, size, weight, color, lh=1.18):
    """Wrapped text; y is the first baseline. Returns (svg, y of the next baseline)."""
    out = ""
    for ln in wrap_lines(s, width, size, weight):
        out += text(x, y, ln, size, weight, color)
        y += size * lh
    return out, y


def pill(x, y, label, size, fill, stroke, color, extra=0):
    w = tw(label, size, 800) + size * 1.2 + extra
    h = size * 1.5
    return rect(x, y, w, h, h / 2, fill=fill, stroke=stroke, sw=2) + text(x + size * 0.6, y + h * 0.7, label, size, 800, color), w, h


def fade_to(t, y):
    d = dev()
    return (f'<rect x="0" y="{y - 40}" width="{d.w}" height="40" fill="url(#fade-{t})"/>'
            + rect(0, y, d.w, d.h - y, fill=THEMES[t]["canvas"]))


# --------------------------------------------------------------------------- launch screen
def launch(t):
    """UILaunchScreen: canvas colour, the halftone corners as one image, an empty tab bar. No text, no logo."""
    d, L = dev(), layout()
    th = THEMES[t]
    bar = (f'<rect x="20" y="{L["tab_y"]}" width="{d.w - 40}" height="60" rx="30" fill="{th["glass"]}" '
           f'stroke="{th["glassStroke"]}" stroke-width="1" filter="url(#glassShadow)"/>')
    return svg_doc(d.w, d.h, background(t) + status_bar(t) + bar + home_indicator(t), th["canvas"],
                   f"Launch screen ({t})")


# --------------------------------------------------------------------------- Convert, AX3
def convert_ax(t):
    th = THEMES[t]
    d, L = dev(), layout()
    W = d.w - 32
    b = toolbar(t)
    y = L["T"] + 52
    chip, cw, ch = pill(16, y, "20 m pool", 26, CAP, INK, INK, extra=22)
    b += chip + chevron_down(16 + cw - 24, y + ch / 2, INK)
    b += sticker(d.w - 55, y + 20, "SAMPLE", t)
    y += ch + 72
    b += text(16, y, "8 × 50", 70, 900, th["text"], tabular=True)
    b += text(16 + tw("8 × 50", 70, 900) + 8, y, "m", 40, 900, th["text"])
    s, y = para(16, y + 46, "Freestyle · 15\u00a0s rest", W, AX["callout"], 600, th["textSecondary"])
    b += s
    b += lane_route(t, y - 18, 120, "Ends mid-pool", n=2, partial=0.5, partial_label="10 m")
    y += 120
    ph = 262
    b += panel(16, y, W, ph, t)
    b += text(34, y + 50, "Keep reps", AX["body"], 800, th["text"])
    b += text(34, y + 124, "8 × 40", 64, 900, th["text"], tabular=True)
    b += rect(34 + tw("8 × ", 64, 900) - 6, y + 70, tw("40", 64, 900) + 12, 66, 10, fill="none", stroke=PUNCH, sw=4)
    b += text(34, y + 170, "2 lengths each", AX["callout"], 600, th["textSecondary"])
    tag, _, _ = pill(34, y + 192, "80 m short", 26, PUNCH, INK, INK)
    b += tag
    y += ph + 16
    b += panel(16, y, W, ph, t, fill=WATER)
    b += text(34, y + 50, "Match distance", AX["body"], 800, INK)
    b += fade_to(t, L["tab_y"] - 8)
    return screen(t, b, "Convert at accessibility XL text — panels stack, page scrolls")


# --------------------------------------------------------------------------- Deck, AX3
def deck_ax(t):
    th = THEMES[t]
    d = dev()
    W = d.w - 32
    T = d.top + 1
    b = status_bar(t) + close_button(t, 38, T + 22)
    lbl = "Set 4 of 5"
    pw = tw(lbl, 22, 800) + 32
    b += rect(d.w - 16 - pw, T + 4, pw, 38, 19, fill=th["glass"], stroke=th["glassStroke"], sw=1)
    b += text(d.w - 16 - pw / 2, T + 30, lbl, 22, 800, th["text"], "middle")
    seg = (W - 16) / 5
    for i in range(5):
        fill = CAP if i == 3 else (th["text"] if i < 3 else "none")
        b += rect(16 + i * (seg + 4), T + 58, seg, 8, 4, fill=fill, stroke=th["text"], sw=1.5)
    y = T + 122
    b += text(16, y, "Sprint", AX["title"], 900, th["text"])
    s, y = para(16, y + 46, "Changed from 4\u00a0×\u00a025\u00a0m", W, AX["callout"], 600, th["textSecondary"])
    b += s
    cy = y - 14
    ch = 330
    b += panel(16, cy, W, ch, t, fill=WATER)
    b += text(36, cy + 104, "5", 104, 900, INK, tabular=True)
    b += rect(28, cy + 18, tw("5", 104, 900) + 16, 104, 12, fill="none", stroke=INK, sw=4)
    b += text(36 + tw("5 ", 104, 900) + 8, cy + 104, "× 1", 104, 900, INK, tabular=True)
    b += text(36, cy + 156, "length each rep", AX["body"], 800, INK)
    b += rect(36, cy + 176, W - 40, 2, 1, fill="rgba(16,28,52,0.25)")
    for i, (k, v) in enumerate((("Each rep", "20 m"), ("Rest", "30 s"))):
        ry = cy + 222 + i * 48
        b += text(36, ry, k, AX["caption"], 700, INK)
        b += text(d.w - 36, ry, v, AX["body"], 900, INK, "end", True)
    ry = cy + 318
    b += text(36, ry, "Ends at", AX["caption"], 700, INK)
    b += text(d.w - 36, ry, "Far", AX["body"], 900, INK, "end")
    b += wall_arrow(d.w - 36 - tw("Far", AX["body"], 900) - 26, ry - 12, "right", INK, 1.4)
    nx, _ = para(16, cy + ch + 52, "Next: Easy, 5\u00a0lengths", W, AX["caption"], 700, th["textSecondary"])
    b += nx
    by = d.h - d.bottom - 84
    b += fade_to(t, by - 14)
    bw = 150
    b += button(16, by, bw, "", t, "secondary").replace("</g>", text(16 + bw / 2, by + 41, "Previous", 30, 800, th["text"], "middle") + "</g>", 1)
    b += button(16 + bw + 12, by, W - bw - 12, "", t, "primary").replace(
        "</g>", text(16 + bw + 12 + (W - bw - 12) / 2, by + 41, "Next set", 30, 800, INK, "middle") + "</g>", 1)
    b += home_indicator(t)
    return svg_doc(d.w, d.h, background(t) + b, th["canvas"], "Deck at accessibility XL text — set 4 of 5, Sprint")


# --------------------------------------------------------------------------- Saved, AX3
def saved_ax(t):
    th = THEMES[t]
    d, L = dev(), layout()
    W = d.w - 32
    T = L["T"]
    b = glass_circle(d.w - 38, T + 18, t) + gear_icon(d.w - 38, T + 18, th["text"])
    b += text(16, T + 94, "Saved", AX["title"], 900, th["text"])
    y = T + 140
    b += text(16, y, "Pinned", AX["caption"], 800, th["textSecondary"])
    ch = 268
    b += panel(16, y + 14, W, ch, t, fill=WATER)
    b += text(34, y + 64, "Sample workout", AX["body"], 800, INK)
    chip, _, _ = pill(34, y + 84, "20 m pool", 24, CAP, INK, INK)
    b += chip
    b += text(34, y + 196, "60", 76, 900, INK, tabular=True)
    b += text(34 + tw("60", 76, 900) + 10, y + 196, "lengths", AX["body"], 800, INK)
    b += text(34, y + 248, "1,200 m", AX["body"], 900, INK, tabular=True)
    b += wall_arrow(34 + tw("1,200 m", AX["body"], 900) + 30, y + 236, "left", INK, 1.3)
    b += text(34 + tw("1,200 m", AX["body"], 900) + 50, y + 248, "Start", AX["body"], 900, INK)
    y += ch + 30
    b += button(16, y, W, "", t, "primary").replace("</g>", text(d.w / 2, y + 41, "Open deck", 30, 800, INK, "middle") + "</g>", 1)
    y += 96
    b += text(16, y, "Recent", AX["caption"], 800, th["textSecondary"])
    b += panel(16, y + 14, W, 170, t)
    b += text(34, y + 64, "Long Sunday", AX["body"], 800, th["text"])
    b += text(34, y + 108, "57 lengths", AX["callout"], 700, th["text"], tabular=True)
    b += text(34, y + 150, "997.5 m · ends Far", AX["callout"], 700, th["text"], tabular=True)
    b += fade_to(t, L["tab_y"] - 8)
    return screen(t, b, "Saved at accessibility XL text — rows wrap, page scrolls", active="Saved")
