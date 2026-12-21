"""Workout Live Activity (ADR 0004): Dynamic Island compact, minimal, limited width, expanded; Lock Screen.

Runs only while Deck is open. Updated by the app with ActivityKit (no push, no network). One button: "Next set" ("Done" on the last set). Deck moves one set at a time (app.md §04), so does this.
Sizes from the HIG Live Activities specification (393 pt iPhone): compact 52.33 × 36.67 per side, minimal
36.67–45 × 36.67, limited width 28 × 28, expanded and Lock Screen 371 × 84–160.
The Dynamic Island background is always black (system); only the Lock Screen presentation gets our colours.
"""
import math
from kit import *  # noqa: F401,F403
from widgets import goggles, WALL, VIBRANT_BG

ISLAND = "#000000"
MIST = EXTRA["mist"]
LANE_ON_BLACK = "rgba(86,223,244,0.16)"

STATE = dict(label="Free", set_no=2, sets=5, reps=10, dist="40", k=2, wall="Start", rest="15 s rest",
             next="Back 4 × 100 m", done=10, total=60)
NEXT_SET = dict(label="Back", set_no=3, sets=5, reps=4, dist="100", k=5, wall="Start", rest="20 s rest",
                next="Sprint 5 × 20 m", done=30, total=60)
SET_CHANGE = NEXT_SET


def spoken(s):
    return (f'OddPool. Set {s["set_no"]} of {s["sets"]}, {s["label"]}. {s["reps"]} times {s["dist"]} metres, '
            f'{s["k"]} lengths each, ends at {s["wall"]}.')


# --------------------------------------------------------------------------- small parts
def ring(cx, cy, r, frac, num, fg=WATER, size=13, sw=3.2):
    """Progress ring (sets finished) with the current set number inside."""
    out = f'<circle cx="{cx}" cy="{cy}" r="{r}" fill="none" stroke="rgba(86,223,244,0.28)" stroke-width="{sw}"/>'
    if frac > 0:
        a = 2 * math.pi * min(frac, 0.999)
        x2, y2 = cx + r * math.sin(a), cy - r * math.cos(a)
        large = 1 if frac > 0.5 else 0
        out += (f'<path d="M{cx},{cy - r} A{r},{r} 0 {large} 1 {x2:.2f},{y2:.2f}" fill="none" stroke="{fg}" '
                f'stroke-width="{sw}" stroke-linecap="round"/>')
    return out + text(cx, cy + size * 0.36, str(num), size, 800, PAPER, "middle", True)


def rep_digits(x, y, s, size, color, anchor="start", roll=None):
    """'2/5' (set of sets). roll = 0..1 rolls the old number up and out, the new one in (numeric transition)."""
    if roll is None:
        return text(x, y, f'{s["set_no"]}/{s["sets"]}', size, 800, color, anchor, True)
    old, new = s["set_no"] - 1, s["set_no"]
    tail = f'/{s["sets"]}'
    dy = size * 0.9 * roll
    clip = f"roll{x:.0f}{y:.0f}"
    wd = tw(str(new), size, 800)
    x0 = x - tw(f"{new}{tail}", size, 800) if anchor == "end" else x
    out = (f'<clipPath id="{clip}"><rect x="{x0 - 2:.1f}" y="{y - size:.1f}" width="{wd + 4:.1f}" '
           f'height="{size * 1.25:.1f}"/></clipPath><g clip-path="url(#{clip})">')
    out += text(x0, y - dy, str(old), size, 800, color, extra=f'opacity="{1 - roll:.2f}"', tabular=True)
    out += text(x0, y + size * 0.9 - dy, str(new), size, 800, color, extra=f'opacity="{roll:.2f}"', tabular=True)
    return out + "</g>" + text(x0 + wd, y, tail, size, 800, color, tabular=True)


def mini_lane(x, y, w, h, frac, k, on_black, t="dark"):
    """One representative rep as an out-and-back route. frac 0..1 places Flip along it."""
    out = rect(x, y, w, h, h / 2 if on_black else 10, fill=LANE_ON_BLACK if on_black else WATER,
               stroke="none" if on_black else INK, sw=0 if on_black else 2)
    wall_c = PAPER if on_black else INK
    line_c = WATER if on_black else INK
    out += rect(x + 8, y + 4, 4, h - 8, 2, fill=wall_c) + rect(x + w - 12, y + 4, 4, h - 8, 2, fill=wall_c)
    xl, xr = x + 20, x + w - 24
    y1, y2 = y + h * 0.34, y + h * 0.70
    r = (y2 - y1) / 2
    if k % 2 == 0:
        out += (f'<path d="M{xl},{y1:.1f} H{xr} A{r:.1f},{r:.1f} 0 0 1 {xr},{y2:.1f} H{xl + 10}" fill="none" '
                f'stroke="{line_c}" stroke-width="2.2" stroke-linecap="round" opacity="0.9"/>')
        span = (xr - xl)
        if frac < 0.47:
            fx, fy, face = xl + span * frac / 0.47, y1, "right"
        elif frac < 0.53:
            fx, fy, face = xr + 4, (y1 + y2) / 2, "right"
        else:
            fx, fy, face = xr - (span - 10) * (frac - 0.53) / 0.47, y2, "left"
    else:
        out += (f'<path d="M{xl},{(y1 + y2) / 2:.1f} H{xr - 10}" fill="none" stroke="{line_c}" stroke-width="2.2" '
                f'stroke-linecap="round" opacity="0.9"/>')
        fx, fy, face = xl + (xr - 10 - xl) * frac, (y1 + y2) / 2, "right"
    pose = "landing" if frac >= 1 or frac == 0 else ("turn" if 0.47 <= frac < 0.53 else "idle")
    return out + flip(fx, fy - 1, h * 0.78, pose, face, t)


def each_line(s):
    # Rest stays visible on every set; the finish wall has its own cue (round 10).
    return f'{s["k"]} lengths each · {s["rest"]}'


def wall_cue(x, y, wall, color, size=13, anchor="end"):
    arrow = "←" if wall == "Start" else "→"
    return text(x, y, f"{arrow} Ends at {wall}", size, 700, color, anchor)


# --------------------------------------------------------------------------- Dynamic Island
def compact(cx, cy, s, roll=None):
    """Leading: goggles. Trailing: set of sets. Snug against the camera, no padding inside."""
    w, h = 124 + 2 * 52.33, 36.67
    out = rect(cx - w / 2, cy - h / 2, w, h, h / 2, fill=ISLAND)
    out += goggles(cx - 62 - 26, cy, 4.6, WATER, 2.4)
    out += rep_digits(cx + 62 + 44, cy + 6, s, 17, WATER, "end", roll)
    return out


def minimal(cx, cy, s, frac=None):
    out = f'<circle cx="{cx}" cy="{cy}" r="18.3" fill="{ISLAND}"/>'
    return out + ring(cx, cy, 12.5, (s["set_no"] - 1) / s["sets"] if frac is None else frac, s["set_no"], size=12)


def limited(cx, cy, s):
    """Limited width (landscape, iPhone Duo, two activities): fits a 28 pt circle; trailing view left empty."""
    out = rect(cx - 62 - 30, cy - 18.3, 124 + 30, 36.67, 18.3, fill=ISLAND)
    return out + ring(cx - 62 - 14, cy, 10, (s["set_no"] - 1) / s["sets"], s["set_no"], size=11, sw=2.6)


def expanded(x, y, s, lane=0.0, roll=None, w=371, h=160):
    out = rect(x, y, w, h, 44, fill=ISLAND, stroke=WATER, sw=1, extra='stroke-opacity="0.5"')  # tinted key line
    cx = x + w / 2
    out += rect(cx - 62, y + 11, 124, 37, 18.5, fill="#0A0A0A")  # camera area (for reference)
    out += goggles(x + 30, y + 28, 4.2, WATER, 2.2)
    out += text(x + 48, y + 33, s["label"], 17, 800, PAPER)
    out += text(x + 20, y + 52, f'{s["reps"] * s["k"]} lengths this set', 13, 600, MIST)
    out += text(x + w - 20, y + 33, "Set", 13, 600, MIST, "end", extra=f'dx="-{tw(" 2/5", 17, 800) + 2:.0f}"')
    out += rep_digits(x + w - 20, y + 33, s, 17, PAPER, "end", roll)
    out += text(x + w - 20, y + 52, f'{s["done"]} of {s["total"]} lengths', 13, 600, MIST, "end")
    out += text(x + 20, y + 90, f'{s["reps"]} × {s["dist"]}', 34, 900, PAPER, tabular=True)
    out += text(x + 20 + tw(f'{s["reps"]} × {s["dist"]}', 34, 900) + 4, y + 90, "m", 20, 800, PAPER)
    bw = 116
    out += rect(x + w - 20 - bw, y + 60, bw, 44, 22, fill=CAP)
    out += text(x + w - 20 - bw / 2, y + 87, "Next set", 17, 800, INK, "middle")
    out += text(x + 20, y + 112, each_line(s), 13, 600, MIST)
    out += wall_cue(x + w - 20, y + 112, s["wall"], WATER)
    out += mini_lane(x + 20, y + 120, w - 40, 30, lane, s["k"], True)
    return out


# --------------------------------------------------------------------------- Lock Screen
def lock_activity(x, y, t, s, lane=1.0, roll=None, w=371, h=160, done=False):
    th = THEMES[t]
    bg = PAPER if t == "light" else EXTRA["surfaceDark"]
    fg, sec = th["text"], th["textSecondary"]
    out = rect(x, y, w, h, 24, fill=bg)
    out += goggles(x + 26, y + 28, 4.2, fg, 2.2)
    if done:
        out += text(x + 44, y + 33, "Workout done", 15, 800, fg)
        out += check_circle(x + w - 34, y + 28, 12, fill=WATER, mark=INK)
        out += text(x + 20, y + 84, "1,200", 36, 900, fg, tabular=True)
        out += text(x + 20 + tw("1,200", 36, 900) + 4, y + 84, "m", 20, 800, fg)
        out += text(x + 20, y + 108, "60 lengths in a 20 m pool", 15, 600, sec)
        out += wall_cue(x + w - 20, y + 108, "Start", fg, 15)
        out += text(x + 20, y + 142, "Tap to see the summary. This clears in 15 minutes.", 13, 600, sec)
        return out
    out += text(x + 44, y + 33, s["label"], 15, 800, fg)
    out += text(x + w - 20, y + 33, f'{s["done"]} of {s["total"]} lengths done', 13, 600, sec, "end")
    out += text(x + 20, y + 78, f'{s["reps"]} × {s["dist"]}', 36, 900, fg, tabular=True)
    out += text(x + 20 + tw(f'{s["reps"]} × {s["dist"]}', 36, 900) + 4, y + 78, "m", 20, 800, fg)
    bw, bx, by = 124, x + w - 20 - 124, y + 44
    out += rect(bx + 3, by + 3, bw, 44, 14, fill=INK)
    out += rect(bx, by, bw, 44, 14, fill=CAP, stroke=INK, sw=2.5)
    out += text(bx + bw / 2, by + 28, "Next set", 17, 800, INK, "middle")
    rep_w = tw("Set ", 15, 700)
    out += text(x + 20, y + 102, "Set ", 15, 700, fg) + rep_digits(x + 20 + rep_w, y + 102, s, 15, fg, roll=roll)
    tail_x = x + 20 + rep_w + tw(f'{s["set_no"]}/{s["sets"]}', 15, 800) + 6
    out += text(tail_x, y + 102, "· " + each_line(s), 15, 600, sec)
    out += mini_lane(x + 20, y + 112, w - 40, 24, lane, s["k"], False, t)
    out += text(x + 20, y + 150, f'Next: {s["next"]}', 13, 600, sec)
    out += wall_cue(x + w - 20, y + 150, s["wall"], fg, 13)
    return out


# --------------------------------------------------------------------------- phone crops
def island_status(W, time_x=40):
    """Status bar while an activity owns the island: time on the left, battery on the right."""
    c = INK
    out = text(time_x, 34, "9:41", 17, 600, c, "middle")
    out += rect(W - 51, 21, 25, 12.5, 3.8, fill="none", stroke=c, sw=1.2, extra='opacity="0.45"')
    out += rect(W - 49, 23, 21, 8.5, 2.4, fill=c)
    return out


def crop(x, y, label, inner, h=110, W=393, bg=None):
    out = f'<g transform="translate({x},{y})">'
    out += f'<clipPath id="crop{x}{y}"><rect width="{W}" height="{h}" rx="28"/></clipPath>'
    out += f'<g clip-path="url(#crop{x}{y})"><rect width="{W}" height="{h}" fill="{bg or WALL["light"]}"/>{inner}</g>'
    out += rect(0, 0, W, h, 28, stroke=INK, sw=2) + "</g>"
    return out + text(x, y + h + 22, label, 15, 700, INK)


def section(x, y, title, note=""):
    out = text(x, y, title, 22, 800, INK)
    if note:
        out += text(x, y + 22, note, 14, 600, "rgba(16,28,52,0.72)")
    return out


def live_sheet():
    W, H = 1300, 1720
    b = text(40, 60, "Workout Live Activity", 34, 900, INK)
    b += text(40, 90, "Runs only while Deck is open. The app updates it on this iPhone: no push, no network. "
                      "One button, Next set. Ends when you tap Done or leave Deck.", 16, 600, "rgba(16,28,52,0.72)")
    s = STATE
    b += section(40, 140, "Dynamic Island", "Always black (system). Goggles and numbers in Water so it reads as OddPool.")
    b += crop(40, 180, "Compact · leading goggles, trailing set", island_status(393) + compact(196.5, 29.5, s))
    b += crop(460, 180, "Minimal · with another app's activity",
              island_status(393) + rect(196.5 - 62, 11, 124, 37, 18.5, fill=ISLAND) + minimal(196.5 + 84, 29.5, s)
              + f'<circle cx="{196.5 - 84}" cy="29.5" r="18.3" fill="{ISLAND}"/>'
              + f'<circle cx="{196.5 - 84}" cy="29.5" r="7" fill="none" stroke="#8A8A8E" stroke-width="2.4"/>')
    b += crop(880, 180, "Limited width · 28 pt, trailing left empty", island_status(393) + limited(196.5, 29.5, s))
    b += text(40, 340, "Compact reads as one piece: goggles · 2/5. Tap opens Deck at this set. "
                       "Touch and hold opens the expanded view.", 15, 600, INK)

    b += section(40, 400, "Expanded", "371 × 160 pt. Next set is the only control. Tinted key line in Water.")
    b += crop(40, 440, "Expanded · mid set", rect(0, 0, 393, 190, 0, fill=WALL["light"]) + expanded(11, 11, s),
              h=190)
    b += crop(460, 440, "Expanded · next set (odd lengths, rest still shown)",
              rect(0, 0, 393, 190, 0, fill=WALL["light"]) + expanded(11, 11, SET_CHANGE), h=190)
    b += text(880, 470, "Regions", 17, 800, INK)
    notes = ["Leading: goggles, set label, lengths in set", "Trailing: set of sets, lengths done",
             "Bottom: reps × distance, Next set,", "lengths and rest, finish wall in words,",
             "one representative rep in the lane", "", "Not shown: pool name, notes, timers,",
             "pace or effort. Nothing is coached."]
    for i, n in enumerate(notes):
        b += text(880, 500 + i * 22, n, 15, 600, INK)

    b += section(40, 700, "Lock Screen and older iPhones",
                 "Same layout everywhere: Lock Screen, StandBy (2×), and iPhones without the Dynamic Island.")
    for i, t in enumerate(("light", "dark")):
        bx = 40 + i * 420
        b += crop(bx, 740, f"Lock Screen · {t}", rect(0, 0, 393, 200, 0, fill=VIBRANT_BG)
                  + lock_activity(11, 20, t, s), h=200, bg=VIBRANT_BG)
    b += crop(880, 740, "Workout done · clears after 15 minutes",
              rect(0, 0, 393, 200, 0, fill=VIBRANT_BG) + lock_activity(11, 20, "light", s, done=True), h=200,
              bg=VIBRANT_BG)

    b += section(40, 1010, "Lifecycle")
    steps = [("Start", "Opening a saved workout in Deck starts it. Off in Settings means it never starts."),
             ("Update", "Only when the set changes, in Deck or with Next set. Never on a timer, never per rep."),
             ("Alert", "None. No sound, no banner. Older iPhones show it on the Lock Screen only."),
             ("End", "Done or End workout ends it at once. The Lock Screen keeps a 15-minute summary."),
             ("Limit", "iOS ends any Live Activity after 8 hours. Deck keeps your place either way."),
             ("Privacy", "No pool name or notes. Set labels show; Settings can hide them.")]
    for i, (k, v) in enumerate(steps):
        b += text(40, 1048 + i * 30, k, 16, 800, INK) + text(130, 1048 + i * 30, v, 16, 600, INK)

    b += section(40, 1260, "Accessibility")
    a11y = [f'VoiceOver: "{spoken(s)}"', 'Next set button: "Next set. Moves to set 3 of 5, Back."',
            "Reduce Motion: numbers change in place, Flip appears at the finish wall, no slide.",
            "Always-On and StandBy Night Mode: iOS skips animation and tints red; no meaning sits in colour alone.",
            "Large text: the Lock Screen view drops the lane strip first, then the Next line."]
    for i, v in enumerate(a11y):
        b += text(40, 1298 + i * 28, v, 15, 600, INK)

    b += section(40, 1470, "Sizes used (HIG, 393 pt iPhone)")
    sizes = ["Compact 52.33 × 36.67 per side · Minimal 36.67–45 × 36.67 · Limited width 28 × 28",
             "Expanded 371 × 84–160 · Lock Screen 371 × 84–160 · 440 pt iPhone: 408 wide",
             "Watch Smart Stack and CarPlay combine the compact views: goggles · 2/5. Buttons are off in CarPlay."]
    for i, v in enumerate(sizes):
        b += text(40, 1508 + i * 28, v, 15, 600, INK)
    return svg_doc(W, H, b, PAPER, "Workout Live Activity: Dynamic Island, expanded and Lock Screen")


# --------------------------------------------------------------------------- storyboard
FRAMES = [(0, 0.0, 0.0, "Tap Next set"), (100, 0.5, 0.17, "Number rolls"),
          (300, 1.0, 0.5, "Flip swims one rep"), (600, 1.0, 1.0, "Settles at the wall")]


def storyboard_live():
    W, H = 1300, 1010
    b = text(40, 60, "Live Activity · next set", 30, 900, INK)
    b += text(40, 88, "Same timing as the in-app lane (motion.json laneResolve 600 ms, strategyChange 200 ms). "
                      "Under 2 s, as iOS requires. Cancelled if another update arrives.", 15, 600,
              "rgba(16,28,52,0.72)")
    for i, (ms, roll, lane, cap) in enumerate(FRAMES):
        x = 40 + i * 310
        st = NEXT_SET if ms else STATE
        b += text(x, 140, f"{ms} ms", 20, 900, INK) + text(x + 82, 140, cap, 15, 600, INK)
        frame_roll = None if ms in (0, 600) else min(1.0, ms / 200)
        b += rect(x, 156, 290, 54, 16, fill=WALL["light"])
        b += f'<g transform="translate({x + 145 - 196.5 * 0.9},{156 + 27 - 29.5 * 0.9}) scale(0.9)">'
        b += compact(196.5, 29.5, st, frame_roll) + "</g>"
        b += f'<g transform="translate({x},{230}) scale({290 / 371:.4f})">'
        b += expanded(0, 0, st, lane=lane if ms else 0.0, roll=frame_roll) + "</g>"
        b += f'<g transform="translate({x},{400}) scale({290 / 371:.4f})">'
        b += rect(-6, -6, 383, 172, 28, fill=VIBRANT_BG)
        b += lock_activity(0, 0, "light", st, lane=lane if ms else 1.0, roll=frame_roll) + "</g>"
    b += text(40, 600, "Reduce Motion endpoint", 20, 900, INK)
    b += text(40, 624, "One frame. Values swap in place, Flip shown at the finish wall, no roll.", 15, 600, INK)
    b += f'<g transform="translate(40,640) scale(0.9)">' + rect(0, 0, 393, 54, 16, fill=WALL["light"])
    b += compact(196.5, 27, NEXT_SET) + "</g>"
    b += f'<g transform="translate(420,640) scale({290 / 371:.4f})">' + expanded(0, 0, NEXT_SET, lane=1.0) + "</g>"
    b += f'<g transform="translate(740,640) scale({290 / 371:.4f})">' + rect(-6, -6, 383, 172, 28, fill=VIBRANT_BG)
    b += lock_activity(0, 0, "light", NEXT_SET, lane=1.0) + "</g>"
    b += text(40, 860, "Labels", 20, 900, INK)
    b += text(40, 884, "The set label and lengths cross-fade (180 ms, like Deck next). No alert, no sound. "
                       "The lane redraws for the new set's lengths.", 15, 600, INK)
    b += text(40, 914, "Workout done: the check stamps in (220 ms, like Save), then the activity ends with a "
                       "15-minute Lock Screen summary.", 15, 600, INK)
    return svg_doc(W, H, b, PAPER, "Live Activity next set storyboard with Reduce Motion endpoint")


# --------------------------------------------------------------------------- full screens
def lock_phone(t, notch=False):
    W, Hh = (390, 844) if notch else (393, 852)
    w = "#FFFFFF"
    b = ""
    if notch:
        b += f'<path d="M{W / 2 - 81},0 h162 v6 q0,26 -26,26 h-110 q-26,0 -26,-26 z" fill="#000"/>'
        b += text(54, 30, "9:41", 15, 600, w, "middle")
    else:
        b += rect(W / 2 - 62, 11, 124, 37, 18.5, fill="#000")
        b += text(54, 37, "9:41", 17, 600, w, "middle")
    b += text(W / 2, 112, "Saturday 21 December", 19, 700, w, "middle", extra='opacity="0.85"')
    b += text(W / 2, 196, "9:41", 96, 800, w, "middle", tabular=True)
    b += lock_activity((W - 371) / 2, Hh - 300, t, STATE)
    b += f'<circle cx="62" cy="{Hh - 82}" r="25" fill="rgba(255,255,255,0.18)"/>'
    b += f'<circle cx="{W - 62}" cy="{Hh - 82}" r="25" fill="rgba(255,255,255,0.18)"/>'
    b += rect(W / 2 - 67, Hh - 14, 134, 5, 2.5, fill=w)
    name = "iPhone without Dynamic Island" if notch else f"Lock Screen ({t})"
    return svg_doc(W, Hh, b, VIBRANT_BG, f"Workout Live Activity on the {name}")


def island_home(state="compact"):
    """Home Screen with the activity in the Dynamic Island (compact or expanded)."""
    from widgets import home_screen
    use_device("393")
    doc = home_screen("light")
    body = svg_body(doc)
    if state == "compact":
        overlay = rect(0, 0, 393, 54, 0, fill=WALL["light"]) + island_status(393) + compact(196.5, 29.5, STATE)
    else:
        overlay = (f'<rect width="393" height="852" fill="#000" opacity="0.25"/>' + expanded(11, 11, STATE))
    return svg_doc(393, 852, body + overlay, WALL["light"], f"Home Screen with the workout Live Activity ({state})")
