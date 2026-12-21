"""Motion (P1-09): spec sheet, motion tokens and storyboards for the lane resolve and the pin stamp.

Every animation explains a change; results are on screen before motion starts. Each has a Reduce
Motion fallback and is cancelled when inputs change. Curves are critically damped (no overshoot).
"""
import json
import math
from kit import *  # noqa: F401,F403
from ax import wrap_lines

MOTION = {
    "press": dict(ms=90, curve="easeOut", swiftui=".easeOut(duration: 0.09)",
                  what="Panel sinks 3 pt into its shadow", fallback="Border highlight (outline 2.5 → 4 pt), no movement"),
    "strategyChange": dict(ms=200, curve="snappy, no bounce", swiftui=".snappy(duration: 0.2) + .contentTransition(.numericText())",
                           what="Numbers roll to new values; changed values get the Punch outline",
                           fallback="Values swap instantly; VoiceOver reads a one-line summary"),
    "laneResolve": dict(ms="450–700", curve="easeInOut per segment", swiftui="KeyframeAnimator on route progress",
                        what="Flip swims the route once, turns at the wall and lands at the finish",
                        fallback="Static route with end arrow and Flip at the finish"),
    "stamp": dict(ms=220, curve="spring, critically damped", swiftui=".spring(duration: 0.22, bounce: 0)",
                  what="Yellow stamp drops from 1.3× to 1×, settles at −7°; one success haptic",
                  fallback="Static check mark, same haptic"),
    "deckNext": dict(ms=180, curve="easeInOut", swiftui=".easeInOut(duration: 0.18) + .move(edge:)",
                     what="Card slides in the direction of travel (Next: from the right)",
                     fallback="Crossfade 180 ms"),
    "liveActivity": dict(ms="180–600", curve="system content transitions (≤ 2 s per HIG)",
                         swiftui=".contentTransition(.numericText()) on the set number; ActivityKit animates between states",
                         what="Next set: number rolls, labels fade, mini lane redraws",
                         fallback="Values swap in place; Flip sits at the end wall. Nothing animates on Always-On"),
}
LANE_MS = {"1 length": 450, "2 lengths": 600, "compressed route": 700}
RULES = [
    "Results appear before motion starts. Motion never delays a control.",
    "Any input change cancels running motion and jumps to the new end state.",
    "Each animation plays once. No loops, bouncing, flashing or idle motion.",
    "One haptic per save or pin. None per keystroke, none in Deck.",
    "Reduce Motion and the in-app Reduced effects setting both use the fallbacks.",
]


def motion_json():
    return json.dumps(dict(motion=MOTION, laneDurationsMs=LANE_MS, rules=RULES), indent=2, ensure_ascii=False) + "\n"


# --------------------------------------------------------------------------- mini lane for storyboards
def mini_lane(x, y, p, w=250, h=118, reduce=False, caption=""):
    """A 2-length rep (out and back). p = route progress 0..1."""
    out = panel(x, y, w, h, "light", fill=WATER)
    left, right = x + 28, x + w - 28
    out += rect(left - 9, y + 26, 9, h - 40, 4, fill=INK) + rect(right, y + 26, 9, h - 40, 4, fill=INK)
    y1, y2 = y + 48, y + h - 30
    r = (y2 - y1) / 2
    a, b = left + 14, right - 14 - r
    d = f"M{a},{y1} H{b} A{r},{r} 0 0 1 {b},{y2} H{a}"
    out += f'<path d="{d}" fill="none" stroke="{INK}" stroke-width="3" stroke-dasharray="2 7" stroke-linecap="round" opacity="0.45"/>'
    if reduce:
        p = 1.0
    out += (f'<path d="{d}" pathLength="1" fill="none" stroke="{INK}" stroke-width="3" stroke-linecap="round" '
            f'stroke-dasharray="{p:.3f} 1"/>')
    s1, arc = b - a, math.pi * r
    total = 2 * s1 + arc
    dist = p * total
    if dist <= s1:
        fx, fy, facing, pose = a + dist, y1, "right", "pushoff" if p < 0.3 else "idle"
    elif dist <= s1 + arc:
        ang = (dist - s1) / r
        fx, fy, facing, pose = b + r * math.sin(ang), y1 + r - r * math.cos(ang), "right", "turn"
    else:
        fx, fy, facing, pose = b - (dist - s1 - arc), y2, "left", "landing" if p > 0.95 else "idle"
    if reduce:
        out += (f'<path d="M{a + 12},{y2 - 6} L{a + 2},{y2} L{a + 12},{y2 + 6}" fill="none" stroke="{INK}" '
                f'stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/>')
        fx, pose = a + 30, "landing"
    out += flip(fx, fy - 2, 34, pose, facing, "light")
    out += text(x + 14, y + 22, "Back at start", 13, 800, INK)
    if caption:
        out += text(x, y + h + 24, caption, 13, 800, INK)
    return out


def stamp_frame(cx, cy, scale, angle, opacity, check_only=False):
    if check_only:
        return check_circle(cx, cy, 20)
    g = f'<g opacity="{opacity}" transform="translate({cx},{cy}) rotate({angle}) scale({scale})">'
    w, h = 170, 48
    g += rect(-w / 2 + 4, -h / 2 + 4, w, h, 10, fill=INK)
    g += rect(-w / 2, -h / 2, w, h, 10, fill=CAP, stroke=INK, sw=3)
    g += check_circle(-w / 2 + 24, 0, 12)
    g += text(14, 9, "PINNED", 24, 900, INK, "middle", extra='letter-spacing="2"')
    return g + "</g>"


# --------------------------------------------------------------------------- sheets
def storyboard_lane():
    W, H = 960, 520
    b = text(40, 56, "Lane resolve · storyboard", 30, 900, INK)
    b += text(40, 82, "Keep reps, 8 × 40 m in a 20 m pool: one rep is 2 lengths. 600 ms, ease in-out per segment. "
                      "The label is there from frame 1.", 14, 600, "rgba(16,28,52,0.72)")
    frames = [(0.0, "0 ms · push-off"), (0.22, "150 ms"), (0.5, "300 ms · turn at Far"), (0.78, "450 ms"),
              (1.0, "600 ms · lands at Start")]
    for i, (p, cap) in enumerate(frames):
        x = 40 + (i % 3) * 300
        y = 110 + (i // 3) * 190
        b += mini_lane(x, y, p, caption=cap)
    b += mini_lane(640, 300, 1.0, reduce=True, caption="Reduce Motion · static route + end arrow")
    b += text(40, 500, "Durations: 1 length 450 ms · 2 lengths 600 ms · compressed route (with count pill) 700 ms. "
                       "Long sets animate one representative rep.", 13, 700, INK)
    return svg_doc(W, H, b, PAPER, "Lane resolve storyboard")


def storyboard_stamp():
    W, H = 960, 330
    b = text(40, 56, "Save / pin stamp · storyboard", 30, 900, INK)
    b += text(40, 82, "220 ms spring with no bounce. One success haptic at 220 ms.", 14, 600, "rgba(16,28,52,0.72)")
    frames = [(1.3, -12, 0.25, "0 ms"), (1.12, -10, 0.7, "70 ms"), (1.02, -8, 1.0, "150 ms"),
              (1.0, -7, 1.0, "220 ms · settled · haptic")]
    for i, (sc, ang, op, cap) in enumerate(frames):
        x = 40 + i * 190
        b += panel(x, 110, 170, 150, "light")
        b += stamp_frame(x + 85, 185, sc * 0.82, ang, op)
        b += text(x, 288, cap, 13, 800, INK)
    x = 800
    b += panel(x, 110, 120, 150, "light")
    b += stamp_frame(x + 60, 185, 1, 0, 1, check_only=True)
    b += text(x, 288, "Reduce Motion", 13, 800, INK)
    b += text(x, 306, "static check", 12, 600, "rgba(16,28,52,0.72)")
    return svg_doc(W, H, b, PAPER, "Save and pin stamp storyboard")


def motion_sheet():
    W, H = 960, 964
    b = text(40, 60, "Motion", 34, 900, INK)
    b += text(40, 88, "Motion explains a change. It never carries the answer.", 15, 600, "rgba(16,28,52,0.72)")
    cols = [(40, "Trigger"), (190, "What moves"), (470, "Duration · curve"), (680, "Reduce Motion fallback")]
    y = 130
    for x, h in cols:
        b += text(x, y, h, 13, 800, "rgba(16,28,52,0.72)")
    b += rect(40, y + 10, 880, 2, 1, fill=INK)
    names = {"press": "Press", "strategyChange": "Change strategy", "laneResolve": "Resolve distance",
             "stamp": "Save or pin", "deckNext": "Deck next",
             "liveActivity": "Live Activity"}
    for i, (k, m) in enumerate(MOTION.items()):
        ry = y + 46 + i * 64
        b += text(40, ry, names[k], 15, 800, INK)
        for j, ln in enumerate(wrap_lines(m["what"], 260, 13, 600)):
            b += text(190, ry + j * 18, ln, 13, 600, INK)
        b += text(470, ry, f'{m["ms"]} ms', 15, 800, INK, tabular=True)
        b += text(470, ry + 18, m["curve"], 12, 600, "rgba(16,28,52,0.72)")
        for j, ln in enumerate(wrap_lines(m["fallback"], 235, 13, 600)):
            b += text(680, ry + j * 18, ln, 13, 600, INK)
        b += rect(40, ry + 30, 880, 1, 0, fill="rgba(16,28,52,0.15)")
    # press demo
    y = 554
    b += text(40, y, "Press", 18, 800, INK)
    b += panel(40, y + 16, 160, 90, "light", fill=WATER)
    b += text(56, y + 52, "Rest", 15, 800, INK)
    b += rect(220 + 4, y + 16 + 4, 160, 90, 14, fill=INK)
    b += rect(220 + 3, y + 16 + 3, 160, 90, 14, fill=WATER, stroke=INK, sw=2.5)
    b += text(239, y + 55, "Pressed", 15, 800, INK)
    b += rect(400, y + 16, 160, 90, 14, fill=WATER, stroke=INK, sw=4)
    b += text(416, y + 52, "Reduce Motion", 15, 800, INK)
    b += text(40, y + 128, "Rest · pressed (3 pt into shadow) · fallback (4 pt outline)", 12, 600, "rgba(16,28,52,0.72)")
    # strategy change
    b += text(600, y, "Change strategy", 18, 800, INK)
    b += text(600, y + 64, "8 × 40", 40, 900, INK, tabular=True)
    b += text(740, y + 56, "→", 28, 800, INK)
    b += text(780, y + 64, "10 × 40", 40, 900, INK, tabular=True)
    b += rect(774, y + 26, tw("10", 40, 900) + 12, 48, 8, fill="none", stroke=PUNCH, sw=3.5)
    b += text(600, y + 100, "Digits roll; the original stays reachable in the other panel.", 12, 600, "rgba(16,28,52,0.72)")
    # deck next
    y = 724
    b += text(40, y, "Deck next", 18, 800, INK)
    b += panel(40, y + 16, 150, 100, "light", fill=WATER)
    b += text(56, y + 52, "Set 3", 15, 800, INK)
    b += text(205, y + 72, "←", 28, 800, INK)
    b += panel(240, y + 16, 150, 100, "light", fill=WATER)
    b += text(256, y + 52, "Set 4", 15, 800, INK)
    b += text(40, y + 138, "Next slides the new card in from the right; Back from the left.", 12, 600, "rgba(16,28,52,0.72)")
    # rules
    b += text(480, y, "Rules", 18, 800, INK)
    ry = y + 32
    for r in RULES:
        for j, ln in enumerate(wrap_lines(r, 420, 13, 600)):
            b += text(480 + (0 if j == 0 else 10), ry, ("• " if j == 0 else "") + ln, 13, 600, INK)
            ry += 18
        ry += 6
    return svg_doc(W, H, b, PAPER, "OddPool motion spec")
