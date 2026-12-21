"""Settings sheet (toolbar gear): native grouped form; the comic style stays in content screens."""
from kit import *  # noqa: F401,F403
from chrome import layout, sheet, segmented, glyph, dialog, RED, screen, toolbar
from parts import toggle_switch
import convert


def group(t, y, rows, header="", footer=""):
    """Inset grouped list. rows: (label, kind, value) kind in toggle|seg|chev|ext|action|danger."""
    th = THEMES[t]
    d = dev()
    x, w, rh = 16, d.w - 32, 52
    out = ""
    if header:
        out += text(x + 16, y - 8, header, 13, 700, th["textSecondary"])
    fill = "rgba(255,255,255,0.80)" if t == "light" else "rgba(255,255,255,0.08)"
    out += rect(x, y, w, rh * len(rows), 26, fill=fill)
    for i, (label, kind, value) in enumerate(rows):
        ry = y + i * rh
        if i:
            out += rect(x + 16, ry, w - 16, 1, 0, fill=th["glassStroke"])
        color = RED[t] if kind == "danger" else th["text"]
        weight = 700 if kind in ("action", "danger") else 500
        out += text(x + 16, ry + 32, label, 17, weight, color)
        if kind == "toggle":
            out += toggle_switch(x + w - 16 - 51, ry + 10, value, t)
        elif kind == "seg":
            out += segmented(t, x + w - 16 - 120, ry + 10, 120, ["m", "yd"], value)
        elif kind in ("chev", "ext"):
            if value:
                out += text(x + w - 40, ry + 32, value, 17, 500, th["textSecondary"], "end")
            out += glyph("chevron" if kind == "chev" else "external", x + w - 22, ry + 26, th["textSecondary"])
    h = rh * len(rows)
    if footer:
        for j, ln in enumerate(footer if isinstance(footer, list) else [footer]):
            out += text(x + 16, y + h + 22 + j * 18, ln, 13, 500, th["textSecondary"])
    return out


def settings_inner(t, top):
    y = top + 104
    inner = group(t, y, [("Default units", "seg", "m")], "Units",
                  "New pools and workouts start in metres.")
    y += 52 + 70
    inner += group(t, y, [("Haptics", "toggle", True), ("Reduced effects", "toggle", False)], "Feel",
                   ["Calmer lane and stamp animations. OddPool", "also follows Reduce Motion in iOS."])
    y += 104 + 88
    inner += group(t, y, [("Reset sample workout", "action", None)], "",
                   "Puts the 8 × 50 m sample back. Saved work stays.")
    y += 52 + 66
    inner += group(t, y, [("Privacy", "chev", "On this phone"), ("Support", "ext", None)], "About")
    y += 104 + 24
    inner += group(t, y, [("Erase all data", "danger", None)], "",
                   "OddPool 1.0. No accounts, no tracking, no ads.")
    return inner


def settings_base(t):
    """Convert in the background, Settings sheet on top."""
    th = THEMES[t]
    d = dev()
    top = 64
    under = convert.header(t)
    return background(t) + under + sheet(t, top, "Settings", settings_inner(t, top))


def settings(t):
    d = dev()
    return svg_doc(d.w, d.h, settings_base(t), THEMES[t]["canvas"], "Settings")


def settings_erase(t):
    d = dev()
    ov = dialog(t, "Erase all data?", ["Deletes saved workouts, pools and", "the pinned plan. Widgets go blank.",
                                       "This can't be undone."], "Cancel", "Erase", destructive=True)
    return svg_doc(d.w, d.h, settings_base(t) + ov, THEMES[t]["canvas"], "Settings — erase all data confirmation")
