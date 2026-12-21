"""App Store screenshot frames (P1-11): five layouts with the app.md §09 captions.

Frames are 440 × 956 pt (1320 × 2868 px at 3×, the 6.9-inch class). The phone inside shows a mockup
only as a stand-in: at submission each screen is replaced by a capture from the real build
(Guideline 2.3.3). Captions are the only text added outside the app's own screens.
"""
import re
from kit import *  # noqa: F401,F403
from ax import wrap_lines
import convert
import workout
import deck
import widgets

W, H = 440, 956
NIGHT = BRAND["night"]
SCALE = 0.8
FRAMES = [
    ("01-pool", "Your pool is 20 m. Now what?", WATER, INK, convert.convert_choose, "light"),
    ("02-strategies", "Keep reps or match distance", CAP, INK, lambda t: convert.convert_selected(t, "match"), "light"),
    ("03-walls", "Know which wall you finish at", PAPER, INK, workout.workout_fixture, "light"),
    ("04-deck", "Read it from the deck", NIGHT, PAPER, deck.deck_middle, "dark"),
    ("05-widgets", "Your plan on your Home Screen", WATER, INK, widgets.home_screen, "dark"),
]


def nested(doc, x, y, scale):
    """Place a whole svg_doc() result inside another document at (x, y), scaled."""
    m = re.match(r'<svg xmlns="http://www.w3.org/2000/svg" width="([\d.]+)" height="([\d.]+)"', doc)
    w, h = float(m.group(1)), float(m.group(2))
    head = (f'<svg xmlns="http://www.w3.org/2000/svg" x="{x:.1f}" y="{y:.1f}" width="{w * scale:.1f}" '
            f'height="{h * scale:.1f}"')
    return head + doc[m.end():], w * scale, h * scale


def phone(doc, x, y, scale, fid, edge=INK):
    inner, pw, ph = nested(doc, x, y, scale)
    r = 55 * scale
    out = rect(x + 6, y + 8, pw, ph, r, fill="#000000" if edge != INK else INK, extra='opacity="0.9"')
    out += f'<clipPath id="clip-{fid}"><rect x="{x}" y="{y}" width="{pw}" height="{ph}" rx="{r}"/></clipPath>'
    out += f'<g clip-path="url(#clip-{fid})">{inner}</g>'
    out += rect(x - 4, y - 4, pw + 8, ph + 8, r + 4, fill="none", stroke=edge, sw=8)
    return out


def frame(i):
    fid, caption, bg, fg, fn, t = FRAMES[i]
    use_device("440")
    screen_doc = fn(t)
    use_device("393")
    b = ""
    lines = wrap_lines(caption, W - 64, 40, 900)
    for j, ln in enumerate(lines):
        b += text(W / 2, 112 + j * 48, ln, 40, 900, fg, "middle")
    py = 112 + len(lines) * 48 + 4
    b += phone(screen_doc, (W - 440 * SCALE) / 2, py, SCALE, fid, EXTRA["mist"] if bg == NIGHT else INK)
    return svg_doc(W, H, b, bg, f"App Store frame {i + 1}: {caption}")


def store_sheet():
    """All five frames side by side at 40% for review."""
    s, gap = 0.4, 24
    sw = W * s
    total = 5 * sw + 4 * gap + 80
    b = text(40, 52, "App Store screenshots · layout", 28, 900, INK)
    b += text(40, 78, "6.9-inch class, 1320 × 2868 px. Each phone is a stand-in: submit captures from the real build.",
              14, 600, "rgba(16,28,52,0.72)")
    for i in range(5):
        doc, _, _ = nested(frame(i), 40 + i * (sw + gap), 104, s)
        b += doc
    return svg_doc(total, 104 + H * s + 40, b, PAPER, "App Store screenshot frames")
