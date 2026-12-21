"""Pace tab: distance + elapsed time → pace per 100 m and time per pool length.

Fixture (app.md §04): 400 m in 8:00 → 2:00 per 100 m and 0:24 per 20 m length.
"""
from kit import *  # noqa: F401,F403
from chrome import layout, screen, nav_large, segmented, keyboard
from parts import field, error_line


def inputs(t, y, dist, mins, secs, state="ok"):
    th = THEMES[t]
    d = dev()
    ph = state == "empty"
    out = text(16, y, "Distance", 15, 800, th["textSecondary"])
    fw = d.w - 32 - 12 - 104
    out += field(t, 16, y + 10, fw, 64, dist, "" if ph else "m", "normal", 34, placeholder=ph)
    out += segmented(t, 16 + fw + 12, y + 26, 104, ["m", "yd"], "m")
    ty = y + 104
    out += text(16, ty, "Time", 15, 800, th["textSecondary"])
    out += field(t, 16, ty + 10, 132, 64, mins, "min", "normal", 34, placeholder=ph)
    out += text(162, ty + 56, ":", 34, 900, th["text"])
    out += field(t, 180, ty + 10, 132, 64, secs, "s", "error" if state == "invalid" else "normal", 34, placeholder=ph)
    return out, ty + 74


def pace_valid(t):
    th = THEMES[t]
    d, L = dev(), layout()
    body = nav_large(t, "Pace")
    y0 = L["T"] + 134
    f, y = inputs(t, y0, "400", "8", "00")
    body += f
    py = y + 28
    x, w = 16, d.w - 32
    body += panel(x, py, w, 214, t, fill=WATER)
    body += text(x + 18, py + 32, "Your pace", 17, 700, INK)
    body += text(x + 18, py + 104, "2:00", 64, 900, INK, tabular=True)
    body += text(x + 18 + tw("2:00", 64, 900) + 10, py + 104, "per 100 m", 22, 900, INK)
    body += rect(x + 18, py + 126, w - 36, 2, 1, fill=INK, extra='opacity="0.25"')
    body += text(x + 18, py + 166, "0:24", 32, 900, INK, tabular=True)
    body += text(x + 18 + tw("0:24", 32, 900) + 10, py + 166, "per length in a", 17, 700, INK)
    c, _ = pool_chip(x + 18 + tw("0:24", 32, 900) + 10 + tw("per length in a", 17, 700) + 8, py + 144, "20 m pool", t)
    body += c
    body += text(x + 18, py + 198, "At a steady pace.", 15, 600, INK)
    body += text(d.w / 2, py + 246, "An estimate only. It never changes the rest in your plan.", 13, 600,
                 th["textSecondary"], "middle")
    return screen(t, body, "Pace — 400 m in 8:00", active="Pace")


def pace_empty(t):
    th = THEMES[t]
    d, L = dev(), layout()
    body = nav_large(t, "Pace")
    f, y = inputs(t, L["T"] + 134, "e.g. 400", "0", "00", state="empty")
    body += f
    py = y + 28
    body += panel(16, py, d.w - 32, 150, t)
    body += flip(70, py + 76, 64, "idle", "right", t)
    body += text(120, py + 66, "Enter a distance and a time", 17, 700, th["text"])
    body += text(120, py + 90, "to see your pace per 100 m", 15, 600, th["textSecondary"])
    body += text(120, py + 112, "and per pool length.", 15, 600, th["textSecondary"])
    return screen(t, body, "Pace — empty", active="Pace")


def pace_invalid(t):
    L = layout()
    body = nav_large(t, "Pace")
    f, y = inputs(t, L["T"] + 134, "400", "8", "75", state="invalid")
    body += f
    body += error_line(t, 16, y + 28, "Seconds run from 0 to 59.")
    kb, _ = keyboard(t)
    return screen(t, body + kb, "Pace — invalid seconds, keyboard up", tabs=False)
