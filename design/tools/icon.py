"""App icon (P1-05): Flip breaking a cyan waterline.

Masters are 1024 × 1024, full bleed, no transparency, no baked corners. Three appearances for
Icon Composer: default, dark and tinted (the system derives clear from the layers).
Layers: 1 background (canvas + halftone), 2 water (band + waterline + splash), 3 Flip.
"""
from kit import *  # noqa: F401,F403

S = 1024
BG = {"default": PAPER, "dark": BRAND["night"], "tinted": "#000000"}
_uid = [0]


def halftone(op):
    out = [f'<g fill="{WATER}" opacity="{op}">']
    for yy in range(0, 520, 34):
        for xx in range(480, S + 34, 34):
            sx = xx + (17 if (yy // 34) % 2 else 0)
            dist = ((sx - S) ** 2 + yy ** 2) ** 0.5
            r = 13 * (1 - dist / 560)
            if r > 1.5:
                out.append(f'<circle cx="{sx}" cy="{yy}" r="{r:.1f}"/>')
    return "".join(out) + "</g>"


WAVE = "M-20,668 Q108,622 236,662 T492,660 T748,656 T1044,664"


def water(dark):
    fill = WATER
    out = f'<path d="{WAVE} V{S + 20} H-20 Z" fill="{fill}"/>'
    for (x, y, w) in ((140, 760, 150), (620, 800, 210), (330, 900, 120), (790, 930, 120)):   # ripples
        out += f'<path d="M{x},{y} h{w}" stroke="{PAPER}" stroke-width="16" stroke-linecap="round" opacity="0.8"/>'
    out += f'<path d="{WAVE}" fill="none" stroke="{INK}" stroke-width="24" stroke-linecap="round"/>'
    for (cx, cy, r) in ((214, 598, 26), (160, 528, 17), (812, 590, 28), (872, 516, 18)):      # splash
        out += (f'<path d="M{cx},{cy - 2.2 * r} Q{cx + r * 1.2},{cy - 0.2 * r} {cx},{cy + r} '
                f'Q{cx - r * 1.2},{cy - 0.2 * r} {cx},{cy - 2.2 * r} Z" fill="{fill}" stroke="{INK}" '
                f'stroke-width="11" stroke-linejoin="round"/>')
    return out


def art(variant="default", clip=False):
    """Icon content in 1024 space. clip=True adds the home-screen squircle (previews only)."""
    _uid[0] += 1
    n = _uid[0]
    content = ""
    if variant != "tinted":
        content += halftone(0.55 if variant == "default" else 0.28)
    content += flip(512, 432, 610, "idle", "right", "light")
    content += water(variant == "dark")
    if variant == "tinted":
        content = (f'<filter id="gray{n}"><feColorMatrix type="saturate" values="0"/></filter>'
                   f'<g filter="url(#gray{n})">{content}</g>')
    body = rect(0, 0, S, S, fill=BG[variant]) + content
    if not clip:
        return body
    return (f'<clipPath id="sq{n}"><rect width="{S}" height="{S}" rx="{S * 0.2237:.1f}"/></clipPath>'
            f'<g clip-path="url(#sq{n})">{body}</g>')


def master(variant):
    return svg_doc(S, S, art(variant), BG[variant], f"OddPool app icon, {variant}, 1024 master")


def tile(x, y, size, variant):
    return f'<g transform="translate({x},{y}) scale({size / S})">{art(variant, clip=True)}</g>'


def icon_sheet():
    W, H = 960, 640
    b = text(40, 60, "App icon", 34, 900, INK)
    b += text(40, 88, "Flip breaking a cyan waterline. 1024 masters, full bleed, no baked corners; "
                      "the squircle here is preview only.", 14, 600, "rgba(16,28,52,0.72)")
    for i, v in enumerate(("default", "dark", "tinted")):
        x = 40 + i * 250
        b += tile(x, 120, 220, v)
        b += text(x, 368, v.capitalize(), 15, 800, INK)
    b += text(790, 140, "Icon Composer layers", 15, 800, INK)
    for j, ln in enumerate(("1  Background + halftone", "2  Water, waterline, splash", "3  Flip")):
        b += text(790, 166 + j * 22, ln, 13, 600, INK)
    b += text(790, 248, "Clear appearance is", 13, 600, "rgba(16,28,52,0.72)")
    b += text(790, 266, "derived from the layers.", 13, 600, "rgba(16,28,52,0.72)")
    y = 420
    b += text(40, y, "Size test", 20, 800, INK)
    b += rect(40, y + 20, 420, 160, 22, fill="#BFD9E6")
    b += rect(500, y + 20, 420, 160, 22, fill="#1B2B44")
    for k, (bgx, v) in enumerate(((40, "default"), (500, "dark"))):
        x = bgx + 30
        for sz in (60, 40, 29):
            b += tile(x, y + 100 - sz / 2, sz, v)
            b += text(x + sz / 2, y + 162, f"{sz} pt", 12, 700, INK if k == 0 else PAPER, "middle")
            x += sz + 60
    return svg_doc(W, H, b, PAPER, "OddPool app icon: appearances and size test")
