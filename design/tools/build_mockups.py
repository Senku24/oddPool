#!/usr/bin/env python3
"""Generate every OddPool Phase 1 mockup and the review gallery (design/index.html).

Usage (from repo root):  python3 -I design/tools/build_mockups.py
Design tooling only; not shipped in the app. Python standard library only.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from kit import ROOT, svg_doc, flip, use_device, use_a11y, DEVICES, esc  # noqa: E402
import sheets  # noqa: E402
import convert  # noqa: E402
import workout  # noqa: E402
import pools  # noqa: E402
import saved  # noqa: E402
import deck  # noqa: E402
import pace  # noqa: E402
import settings  # noqa: E402
import share  # noqa: E402
import widgets  # noqa: E402
import icon  # noqa: E402
import ax  # noqa: E402
import motion  # noqa: E402
import states  # noqa: E402
import store  # noqa: E402
import prototype  # noqa: E402
import live  # noqa: E402

THEMES_ = ("light", "dark")


def write(rel, content):
    path = os.path.join(ROOT, rel)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w") as f:
        f.write(content)
    return rel


def per_theme(gallery, section, folder, name, fn, caption, device="393", themes=THEMES_):
    use_device(device)
    for t in themes:
        rel = write(f"screens/{folder}/{name}-{device}-{t}.svg", fn(t))
        gallery.setdefault(section, []).append((rel, f"{caption} · {t}", "phone", device))
    use_device("393")


def with_a11y(fn, **kw):
    def draw(t):
        with use_a11y(**kw):
            return fn(t)
    return draw


def build():
    g = {}
    write("tokens/tokens.json", sheets.tokens_json())
    write("tokens/contrast.md", sheets.contrast_md())
    g["Reference sheets"] = [
        (write("flip/flip-sheet.svg", sheets.flip_sheet()), "Flip", "sheet", None),
        (write("components/components-sheet.svg", sheets.components_sheet()), "Components", "sheet", None),
        (write("tokens/tokens-sheet.svg", sheets.tokens_sheet()), "Tokens", "sheet", None),
    ]
    for p in ("idle", "pushoff", "turn", "landing", "puzzled"):
        write(f"flip/flip-{p}.svg", svg_doc(240, 240, flip(120, 124, 200, p), "none", f"Flip {p}"))

    s = "Convert · first minute (393 pt)"
    per_theme(g, s, "convert", "convert-choose", convert.convert_choose, "Choose")
    per_theme(g, s, "convert", "convert-keepreps", lambda t: convert.convert_selected(t, "keep"), "Keep reps")
    per_theme(g, s, "convert", "convert-match", lambda t: convert.convert_selected(t, "match"), "Match distance")

    for dv in ("375", "440"):
        s = f"Convert · {DEVICES[dv].name} ({dv} pt)"
        per_theme(g, s, "convert", "convert-choose", convert.convert_choose, "Choose", dv)
        per_theme(g, s, "convert", "convert-keepreps", lambda t: convert.convert_selected(t, "keep"), "Keep reps", dv)

    s = "Convert · edge states (§05 fixtures)"
    per_theme(g, s, "convert", "convert-return-off", lambda t: convert.convert_single(t, False), "1,000 m in 17.5 m, return off")
    per_theme(g, s, "convert", "convert-return-on", lambda t: convert.convert_single(t, True), "Return after each rep on")
    per_theme(g, s, "convert", "convert-exact", convert.convert_exact, "100 m in 33⅓ m, exact")
    per_theme(g, s, "convert", "convert-impossible", convert.convert_impossible, "1 × 10 m in 50 m, warning")
    per_theme(g, s, "convert", "convert-invalid", convert.convert_invalid, "Invalid distance")

    s = "Workout mode"
    per_theme(g, s, "workout", "workout-fixture", workout.workout_fixture, "Sample workout")
    per_theme(g, s, "workout", "workout-expanded", workout.workout_expanded, "Set expanded")
    per_theme(g, s, "workout", "workout-row-error", workout.workout_row_error, "Set error")
    per_theme(g, s, "workout", "workout-undo", workout.workout_undo, "Delete + undo")
    per_theme(g, s, "workout", "workout-confirm", workout.workout_confirm, "Confirm rep changes")
    per_theme(g, s, "workout", "workout-empty", workout.workout_empty, "Empty")
    per_theme(g, s, "workout", "workout-one-row", states.workout_one_row, "One set")
    per_theme(g, s, "workout", "workout-reorder", states.workout_reorder, "Reorder (drag)")
    per_theme(g, s, "workout", "workout-override", states.workout_override, "Per-set override")
    for dv in ("375", "440"):
        per_theme(g, s, "workout", "workout-fixture", workout.workout_fixture, f"Sample workout {dv} pt", dv, ("light",))
    g[s].append((write("screens/workout/workout-summary-states.svg", workout.summary_states_sheet()),
                 "Summary states", "sheet-narrow", None))

    s = "Pools sheet"
    per_theme(g, s, "pools", "pools-presets", pools.pools_presets, "Presets + saved pools")
    per_theme(g, s, "pools", "pools-custom", pools.pools_custom, "Custom 33.3 m")
    per_theme(g, s, "pools", "pools-custom-comma", lambda t: pools.pools_custom(t, ","), "Decimal comma", themes=("light",))
    per_theme(g, s, "pools", "pools-invalid", lambda t: pools.pools_custom(t, ".", "invalid"), "Invalid length")
    per_theme(g, s, "pools", "pools-named", states.pools_named, "Named pool")
    per_theme(g, s, "pools", "pools-delete", states.pools_delete, "Delete a pool")

    s = "Saved"
    per_theme(g, s, "saved", "saved-empty", saved.saved_empty, "Empty")
    per_theme(g, s, "saved", "saved-list", saved.saved_list, "Pinned + recent")
    per_theme(g, s, "saved", "saved-menu", saved.saved_menu, "Workout actions")
    per_theme(g, s, "saved", "saved-rename", saved.saved_rename, "Rename")
    per_theme(g, s, "saved", "saved-delete", saved.saved_delete, "Delete confirmation")
    per_theme(g, s, "saved", "saved-copy", saved.saved_copy, "Copy for another pool")
    per_theme(g, s, "saved", "saved-recovery", saved.saved_recovery, "File could not be read")
    per_theme(g, s, "saved", "saved-deeplink-fallback", saved.deeplink_fallback, "Widget link fallback")

    s = "Pin flow"
    per_theme(g, s, "pin", "pin-replace", share.pin_replace, "Replace the pinned plan?")
    per_theme(g, s, "pin", "pin-done", share.pin_done, "Stamp + Add widget hint")

    s = "Deck"
    per_theme(g, s, "deck", "deck-first", deck.deck_first, "First set")
    per_theme(g, s, "deck", "deck-middle", deck.deck_middle, "Middle set (Sprint)")
    per_theme(g, s, "deck", "deck-last", deck.deck_last, "Last set (Done)")
    per_theme(g, s, "deck", "deck-resume", deck.deck_resume, "Resume after interruption")
    per_theme(g, s, "deck", "deck-middle", deck.deck_middle, "Middle set 375 pt", "375", ("light",))
    per_theme(g, s, "deck", "deck-landscape", deck.deck_landscape, "Landscape", "852")

    s = "Summary"
    per_theme(g, s, "summary", "summary", deck.summary, "After the deck")

    s = "Pace"
    per_theme(g, s, "pace", "pace-empty", pace.pace_empty, "Empty")
    per_theme(g, s, "pace", "pace-valid", pace.pace_valid, "400 m in 8:00")
    per_theme(g, s, "pace", "pace-invalid", pace.pace_invalid, "Invalid seconds")

    s = "Settings"
    per_theme(g, s, "settings", "settings", settings.settings, "Settings")
    per_theme(g, s, "settings", "settings-erase", settings.settings_erase, "Erase all data")

    s = "Share"
    per_theme(g, s, "share", "share-preview", share.share_preview, "Preview, 1 page")
    per_theme(g, s, "share", "share-preview-multi", lambda t: share.share_preview(t, True), "Preview, 2 pages")
    per_theme(g, s, "share", "share-handoff", share.share_handoff, "System share sheet")
    s = "Widgets"
    g[s] = [(write("widgets/widgets-sheet.svg", widgets.widgets_sheet()), "Families, modes and states", "sheet", None)]
    for t in THEMES_:
        g[s].append((write(f"widgets/home-screen-393-{t}.svg", widgets.home_screen(t)), f"Home Screen · {t}", "phone", "393"))
    g[s].append((write("widgets/lock-screen-393.svg", widgets.lock_screen()), "Lock Screen", "phone", "393"))

    s = "App icon"
    g[s] = [(write("icon/icon-sheet.svg", icon.icon_sheet()), "Appearances and size test", "sheet", None)]
    for v in ("default", "dark", "tinted"):
        write(f"icon/icon-{v}-1024.svg", icon.master(v))

    sizes = [
        ("saved", "saved-empty", saved.saved_empty), ("saved", "saved-list", saved.saved_list),
        ("saved", "saved-menu", saved.saved_menu), ("saved", "saved-rename", saved.saved_rename),
        ("saved", "saved-delete", saved.saved_delete), ("saved", "saved-copy", saved.saved_copy),
        ("saved", "saved-recovery", saved.saved_recovery), ("saved", "saved-deeplink-fallback", saved.deeplink_fallback),
        ("pin", "pin-replace", share.pin_replace), ("pin", "pin-done", share.pin_done),
        ("deck", "deck-first", deck.deck_first), ("deck", "deck-middle", deck.deck_middle),
        ("deck", "deck-last", deck.deck_last), ("deck", "deck-resume", deck.deck_resume),
        ("summary", "summary", deck.summary),
        ("pace", "pace-empty", pace.pace_empty), ("pace", "pace-valid", pace.pace_valid),
        ("pace", "pace-invalid", pace.pace_invalid),
        ("settings", "settings", settings.settings), ("settings", "settings-erase", settings.settings_erase),
        ("share", "share-preview", share.share_preview),
        ("share", "share-preview-multi", lambda t: share.share_preview(t, True)),
        ("share", "share-handoff", share.share_handoff),
    ]
    for dv, label in (("375", "iPhone SE · 375 pt"), ("440", "Pro Max · 440 pt")):
        s = f"Round 4 screens · {label}"
        for folder, name, fn in sizes:
            if dv == "375" and name == "deck-middle":
                per_theme(g, s, folder, name, fn, name.replace("-", " "), dv, ("dark",))
                continue
            per_theme(g, s, folder, name, fn, name.replace("-", " "), dv)

    s = "Accessibility passes"
    a11y_screens = [
        ("convert-match", lambda t: convert.convert_selected(t, "match"), "Convert, Match distance"),
        ("workout-fixture", workout.workout_fixture, "Workout"),
        ("deck-middle", deck.deck_middle, "Deck, Sprint"),
        ("saved-list", saved.saved_list, "Saved"),
        ("settings", settings.settings, "Settings"),
    ]
    for key, label, kw in (("contrast", "Increase Contrast", dict(contrast=True)),
                           ("nocolor", "Differentiate Without Color", dict(nocolor=True))):
        for name, fn, cap in a11y_screens:
            per_theme(g, s, "a11y", f"{name}-{key}", with_a11y(fn, **kw), f"{cap} · {label}")

    s = "App Store frames"
    g[s] = [(write("store/store-sheet.svg", store.store_sheet()), "All five frames", "sheet", None)]
    for i, f in enumerate(store.FRAMES):
        g[s].append((write(f"store/frame-{f[0]}.svg", store.frame(i)), f"{i + 1}. {f[1]}", "sheet-narrow", None))

    s = "Live Activity (workout)"
    g[s] = [(write("live-activity/live-sheet.svg", live.live_sheet()), "All presentations", "sheet", None),
            (write("live-activity/storyboard-next-set.svg", live.storyboard_live()), "Next set storyboard", "sheet", None)]
    use_device("393")
    g[s].append((write("live-activity/island-compact-393.svg", live.island_home("compact")), "Home Screen · compact", "phone", "393"))
    g[s].append((write("live-activity/island-expanded-393.svg", live.island_home("expanded")), "Touch and hold · expanded", "phone", "393"))
    for t in ("light", "dark"):
        g[s].append((write(f"live-activity/lock-screen-393-{t}.svg", live.lock_phone(t)), f"Lock Screen · {t}", "phone", "393"))
    g[s].append((write("live-activity/lock-screen-notch-390.svg", live.lock_phone("light", notch=True)), "iPhone without Dynamic Island", "phone", "393"))

    write("prototype/index.html", prototype.prototype_html())

    s = "Motion"
    write("motion/motion.json", motion.motion_json())
    g[s] = [(write("motion/motion-sheet.svg", motion.motion_sheet()), "Spec", "sheet", None),
            (write("motion/storyboard-lane.svg", motion.storyboard_lane()), "Lane resolve", "sheet", None),
            (write("motion/storyboard-stamp.svg", motion.storyboard_stamp()), "Save / pin stamp", "sheet", None)]

    s = "Launch screen"
    for dv in ("375", "393", "440"):
        per_theme(g, s, "launch", "launch", ax.launch, f"{dv} pt", dv)

    s = "Large text (accessibility XL)"
    per_theme(g, s, "large-text", "convert-ax3", ax.convert_ax, "Convert")
    per_theme(g, s, "large-text", "deck-ax3", ax.deck_ax, "Deck")
    per_theme(g, s, "large-text", "saved-ax3", ax.saved_ax, "Saved")

    s = "Share"
    for name, svg in share.export_cards().items():
        g[s].append((write(f"export/{name}", svg), name.replace(".svg", "").replace("-", " "), "card", None))
    return g


PAGE = """<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>OddPool — Phase 1 design review</title>
<style>
  body {{ margin:0; background:#ECE6D6; color:#101C34; font-family: ui-rounded, "SF Pro Rounded", -apple-system, system-ui, sans-serif; }}
  header {{ padding:32px 40px 8px; }}
  h1 {{ margin:0; font-size:34px; font-weight:900; }}
  h2 {{ margin:40px 40px 12px; font-size:22px; }}
  header p {{ margin:8px 0 0; font-size:15px; opacity:.75; max-width:820px; }}
  .row {{ display:flex; flex-wrap:wrap; gap:28px; padding:0 40px; align-items:flex-start; }}
  figure {{ margin:0; }}
  figcaption {{ font-size:13px; font-weight:700; margin-top:10px; max-width:300px; }}
  img.phone {{ border-radius:40px; box-shadow:0 0 0 8px #101C34, 0 16px 32px rgba(16,28,52,.2); }}
  img.d375 {{ border-radius:18px; }}
  img.sheet {{ max-width:960px; width:100%; border:2.5px solid #101C34; border-radius:14px; background:#FFF8E8; }}
  img.sheet-narrow {{ width:393px; border:2.5px solid #101C34; border-radius:14px; }}
  img.card {{ width:270px; }}
  img.d852 {{ border-radius:40px; }}
</style>
</head>
<body>
<header>
  <h1>OddPool · Phase 1 design review</h1>
  <p>Direction A, Comic Print. Rounds 6–8 add motion, the copy deck, SE and Pro Max sizes, missing states, accessibility passes and App Store frames. Round 9 adds the workout Live Activity (Dynamic Island and Lock Screen) and a fully clickable prototype (prototype/index.html). Round 10 fixes the round-9 review findings.
  Phones are shown at 75% of their point size. Generated by design/tools/build_mockups.py; do not edit by hand.</p>
</header>
{sections}
<div style="height:60px"></div>
</body>
</html>
"""


def gallery_html(g):
    parts = []
    for section, items in g.items():
        figs = []
        for rel, cap, kind, dv in items:
            if kind == "phone":
                d = DEVICES[dv]
                size = f'width="{round(d.w * 0.75)}" height="{round(d.h * 0.75)}"'
                cls = f"phone d{dv}"
            else:
                size, cls = "", kind
            figs.append(f'<figure><img class="{cls}" {size} src="{rel}" alt="{esc(cap)}">'
                        f'<figcaption>{esc(cap)}</figcaption></figure>')
        parts.append(f'<h2>{esc(section)}</h2>\n<div class="row">\n' + "\n".join(figs) + "\n</div>")
    return PAGE.format(sections="\n".join(parts))


def main():
    g = build()
    write("index.html", gallery_html(g))
    n = sum(len(v) for v in g.values())
    print(f"{n} gallery items written; open design/index.html")


if __name__ == "__main__":
    main()
