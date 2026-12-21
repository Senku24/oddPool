"""Clickable first-minute prototype (P1-12): sample → choose a strategy → selected → save.

One self-contained HTML file: no network, no libraries. Numbers are the app.md §03 fixture, hard-coded.
Flip comes from kit.flip() so the art matches the mockups. Motion follows design/motion/motion.json and
is skipped under prefers-reduced-motion.
"""
import json
from kit import *  # noqa: F401,F403
from motion import MOTION

POSES = [("pushoff", "right"), ("idle", "right"), ("turn", "right"), ("idle", "left"), ("landing", "left"),
         ("puzzled", "right")]
STRATEGIES = {
    "keep": dict(title="Keep reps", reps="8", dist="40", repsChanged=False, each="2 lengths each · 15 s rest",
                 total="320 m total", tail="80 m short", tailKind="short", badges=["Each rep 10 m shorter"],
                 compact="8 × 40 m · 320 m", note="Showing 1 rep of 8",
                 speak="Keep reps. 8 times 40 metres, 320 metres total, 80 metres short."),
    "match": dict(title="Match distance", reps="10", dist="40", repsChanged=True, each="2 lengths each · 15 s rest",
                  total="400 m total", tail="Matches the plan", tailKind="exact",
                  badges=["2 extra reps", "2 extra rest breaks"], compact="10 × 40 m · 400 m",
                  note="Showing 1 rep of 10",
                  speak="Match distance. 10 times 40 metres, 400 metres total, matches the plan. 2 extra reps."),
}


def flip_defs():
    out = []
    for pose, facing in POSES:
        out.append(f'<g id="flip-{pose}-{facing}">{flip(0, 0, 40, pose, facing, "light")}</g>')
    return "".join(out)


CSS = """
:root{--ink:#101C34;--paper:#FFF8E8;--water:#56DFF4;--cap:#FFDA44;--punch:#FF795D;--sec:rgba(16,28,52,.72);
--font:ui-rounded,"SF Pro Rounded",-apple-system,system-ui,sans-serif}
*{box-sizing:border-box}body{margin:0;background:#ECE6D6;font-family:var(--font);color:var(--ink);
display:flex;flex-wrap:wrap;gap:40px;justify-content:center;align-items:flex-start;padding:32px}
.notes{max-width:340px;font-size:15px;line-height:1.45}.notes h1{font-size:28px;margin:0 0 8px}
.notes code{font-size:13px}.notes button{font:inherit;font-weight:700;padding:10px 16px;border-radius:12px;
border:2.5px solid var(--ink);background:var(--paper);cursor:pointer;margin-top:12px}
.phone{flex-shrink:0;width:393px;height:852px;border-radius:55px;background:var(--paper);position:relative;overflow:hidden;
box-shadow:0 0 0 10px var(--ink),0 24px 48px rgba(16,28,52,.25)}
.status{height:54px;display:flex;justify-content:space-between;align-items:center;padding:0 32px;font-weight:700}
.island{width:124px;height:36px;border-radius:20px;background:#000}
.bar{display:flex;justify-content:space-between;padding:4px 16px}
.seg{display:flex;background:rgba(255,255,255,.78);border:1px solid rgba(16,28,52,.1);border-radius:20px;padding:3px}
.seg span{padding:7px 16px;border-radius:16px;font-weight:600;font-size:15px}.seg .on{background:rgba(16,28,52,.08);font-weight:800}
.gear{width:40px;height:40px;border-radius:20px;background:rgba(255,255,255,.78);border:1px solid rgba(16,28,52,.1);
display:grid;place-items:center;font-size:20px}
.chiprow{display:flex;justify-content:space-between;align-items:center;padding:10px 16px 0}
.chip{background:var(--cap);border:2.5px solid var(--ink);border-radius:16px;padding:5px 14px;font-weight:700;
box-shadow:3px 3px 0 var(--ink);font-size:15px}
.sticker{border:2px solid var(--ink);background:var(--paper);font-weight:900;font-size:12px;letter-spacing:1px;
padding:3px 8px;border-radius:6px;transform:rotate(-4deg);box-shadow:2px 2px 0 var(--ink)}
.hero{padding:14px 16px 0;font-weight:900;font-size:56px;font-variant-numeric:tabular-nums;line-height:1}
.hero small{font-size:28px}.sub{padding:4px 16px 0;color:var(--sec);font-weight:600;font-size:15px}
.panel{border:2.5px solid var(--ink);border-radius:14px;box-shadow:4px 4px 0 var(--ink);background:var(--paper)}
.lane{margin:14px 16px 0;background:var(--water);height:140px;position:relative}
.lane .t{position:absolute;left:16px;top:10px;font-weight:800;font-size:17px}
.lane .n{position:absolute;right:16px;top:13px;font-weight:600;font-size:13px}
.lane svg{position:absolute;left:0;top:0}
.panels{display:flex;gap:12px;padding:16px 16px 0}
.sq{flex:1 1 0;min-width:0;min-height:164px;padding:12px 14px;cursor:pointer;text-align:left;font:inherit;color:inherit;
transition:transform 90ms ease-out,box-shadow 90ms ease-out}
.sq:active,.row:active,.btn:active{transform:translate(3px,3px);box-shadow:1px 1px 0 var(--ink)}
.sq h3{margin:0;font-size:15px;font-weight:800}.big{font-weight:900;font-size:32px;margin-top:14px;font-variant-numeric:tabular-nums;white-space:nowrap}
.big .c{background:var(--punch);border:1.5px solid var(--ink);border-radius:8px;padding:0 4px}
.big small{font-size:18px}.sq .big{font-size:28px}.sq .big .c{padding:0 3px}.each{font-size:13px;font-weight:600;color:var(--sec)}
.foot{display:flex;gap:6px;align-items:center;margin-top:16px;font-weight:800;font-size:15px;white-space:nowrap}
.badge{white-space:nowrap;background:var(--punch);border:1.5px solid var(--ink);border-radius:12px;padding:2px 9px;font-weight:700;font-size:12px}
.sel{margin:14px 16px 0;background:var(--water);padding:12px 16px}
.sel .top{display:flex;justify-content:space-between;font-weight:800;font-size:17px}
.check{width:24px;height:24px;border-radius:12px;background:var(--ink);color:var(--paper);display:grid;place-items:center;font-size:14px}
.sel .big{font-size:48px;margin-top:6px}.sel .big .c{border-radius:10px;padding:0 6px}
.sel .line{display:flex;justify-content:space-between;font-weight:700;font-size:15px;margin-top:6px}
.sel .badges{display:flex;gap:6px;margin-top:10px;flex-wrap:wrap}
.sel .tot{display:flex;gap:8px;align-items:center;margin-top:12px;font-weight:800;font-size:17px}
.row{margin:12px 16px 0;padding:12px 16px;display:flex;justify-content:space-between;cursor:pointer;width:calc(100% - 32px);
font:inherit;color:inherit;font-weight:700;font-size:15px;transition:transform 90ms ease-out,box-shadow 90ms ease-out}
.hint{text-align:center;color:var(--sec);font-weight:600;font-size:13px;margin-top:16px}
.actions{position:absolute;left:16px;right:16px;bottom:104px;display:flex;gap:12px}
.btn{height:56px;border:2.5px solid var(--ink);border-radius:14px;box-shadow:4px 4px 0 var(--ink);font:inherit;
font-weight:800;font-size:17px;color:var(--ink);cursor:pointer;transition:transform 90ms ease-out,box-shadow 90ms ease-out}
.btn.sec{width:132px;background:var(--paper)}.btn.pri{flex:1;background:var(--cap)}
.btn:disabled{background:transparent;color:rgba(16,28,52,.4);border-color:rgba(16,28,52,.3);box-shadow:none;cursor:default}
.tabs{position:absolute;left:16px;right:16px;bottom:26px;height:62px;border-radius:31px;background:rgba(255,255,255,.78);
border:1px solid rgba(16,28,52,.1);display:flex;justify-content:space-around;align-items:center;font-size:11px;font-weight:600}
.tabs span{padding:8px 22px;border-radius:26px;text-align:center}.tabs .on{background:rgba(16,28,52,.08)}
.stamp{position:absolute;left:50%;top:150px;width:204px;height:56px;margin-left:-102px;background:var(--cap);
border:3px solid var(--ink);border-radius:12px;box-shadow:4px 4px 0 var(--ink);display:flex;align-items:center;
justify-content:center;gap:10px;font-weight:900;font-size:28px;letter-spacing:2px;transform:rotate(-7deg);opacity:0;pointer-events:none}
.stamp{transition:opacity 180ms}.stamp.show{animation:stamp 220ms cubic-bezier(.2,.9,.3,1) forwards}
@keyframes stamp{from{opacity:0;transform:rotate(-12deg) scale(1.3)}to{opacity:1;transform:rotate(-7deg) scale(1)}}
.roll{animation:roll 200ms ease-out}@keyframes roll{from{opacity:0;transform:translateY(30%)}to{opacity:1;transform:none}}
.sr{position:absolute;width:1px;height:1px;overflow:hidden;clip:rect(0 0 0 0)}
@media (prefers-reduced-motion: reduce){.roll,.stamp.show{animation:none}.stamp.show{opacity:1}
.sq,.row,.btn{transition:none}.sq:active,.row:active,.btn:active{transform:none;box-shadow:4px 4px 0 var(--ink);outline:4px solid var(--ink)}}
"""

JS = """
const S = __STRATEGIES__, M = __MOTION__;
const reduce = matchMedia('(prefers-reduced-motion: reduce)').matches;
let chosen = null, saved = false, anim = null;
const $ = id => document.getElementById(id);
const L = {x0: 52, x1: 309};

function routes(problem) {
  const [a, b] = [L.x0, L.x1];
  if (problem) {
    const r = 10.5, mid = (a + b) / 2;
    const d = `M${a},58 H${b} A${r},${r} 0 0 1 ${b},79 H${a} A${r},${r} 0 0 0 ${a},100 H${mid - 14}`;
    return {line: d, move: d, mid};
  }
  const r = 21, base = `M${a},58 H${b} A${r},${r} 0 0 1 ${b},100 `;
  return {line: base + `H${a + 46}`, move: base + `H${a + 10}`};
}

function drawLane(problem) {
  const p = routes(problem);
  let ropes = '';
  for (let i = 0; i <= 14; i++) {
    const x = 40 + i * (281 / 14);
    ropes += `<circle cx="${x}" cy="42" r="2.6" fill="#FFF8E8" stroke="#101C34" stroke-width="1.3"/>`
           + `<circle cx="${x}" cy="122" r="2.6" fill="#FFF8E8" stroke="#101C34" stroke-width="1.3"/>`;
  }
  let extra = '';
  if (problem) {
    extra = `<path d="M${p.mid},46 V118" stroke="#101C34" stroke-width="2" stroke-dasharray="3 3"/>`
          + `<path d="M${p.mid + 16},100 H${L.x1}" stroke="#101C34" stroke-width="3" stroke-dasharray="2 7" stroke-linecap="round"/>`
          + `<text x="${p.mid}" y="134" font-size="13" font-weight="700" text-anchor="middle">10 m</text>`;
  } else {
    const e = L.x0 + 46;
    extra = `<path id="arrowhead" d="M${e + 8},94 L${e},100 L${e + 8},106" fill="none" stroke="#101C34" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/>`;
  }
  $('lanesvg').innerHTML = `<rect x="24" y="34" width="10" height="96" rx="4" fill="#101C34"/>`
    + `<rect x="327" y="34" width="10" height="96" rx="4" fill="#101C34"/>` + ropes
    + `<text x="29" y="134" font-size="13" font-weight="700" text-anchor="middle">Start</text>`
    + `<text x="332" y="134" font-size="13" font-weight="700" text-anchor="middle">Far</text>`
    + `<path id="route" d="${p.line}" fill="none" stroke="#101C34" stroke-width="3" stroke-linecap="round"/>`
    + `<path id="move" d="${p.move}" fill="none" stroke="none"/>`
    + extra + `<g id="swimmer"><use id="flipuse" href="#flip-idle-right"/></g>`;
  const route = $('route'), move = $('move'), len = route.getTotalLength(), mlen = move.getTotalLength();
  const place = (f, pose) => {
    const pt = move.getPointAtLength(mlen * f);
    $('flipuse').setAttribute('href', '#flip-' + pose);
    $('swimmer').setAttribute('transform', `translate(${problem ? p.mid + 2 : pt.x},${pt.y - 4}) scale(0.85)`);
    if (problem) $('swimmer').setAttribute('opacity', 0.6);
  };
  if (anim) cancelAnimationFrame(anim);
  if (reduce || problem) { place(1, problem ? 'puzzled-right' : 'landing-left'); return; }
  const ms = 600, t0 = performance.now(), head = $('arrowhead');
  route.style.strokeDasharray = `${len} ${len}`;
  head.style.opacity = 0;
  const step = now => {
    const raw = Math.min(1, (now - t0) / ms), f = raw < .5 ? 2 * raw * raw : 1 - Math.pow(-2 * raw + 2, 2) / 2;
    route.style.strokeDashoffset = len * (1 - Math.min(1, f * mlen / len));
    const pose = f < .2 ? 'pushoff-right' : f < .42 ? 'idle-right' : f < .58 ? 'turn-right' : f < .97 ? 'idle-left' : 'landing-left';
    place(f, pose);
    if (raw < 1) anim = requestAnimationFrame(step); else { anim = null; head.style.opacity = 1; }
  };
  anim = requestAnimationFrame(step);
}

function hero(s, cls) {
  const r = s.repsChanged ? `<span class="c">${s.reps}</span>` : s.reps;
  return `<div class="big ${cls || ''}">${r}&thinsp;×&thinsp;<span class="c">${s.dist}</span><small>&thinsp;m</small></div>`;
}

function render(swap) {
  const body = $('body');
  if (!chosen) {
    $('lanet').textContent = '50 m ends mid-pool'; $('lanen').textContent = '';
    drawLane(true);
    body.innerHTML = '<div class="panels">' + ['keep', 'match'].map(k => {
      const s = S[k];
      const tail = s.tailKind === 'exact' ? `<span class="badge">${s.badges[0]}</span>` : `<span class="badge">${s.tail}</span>`;
      return `<button class="panel sq" data-k="${k}" aria-label="${s.speak}"><h3>${s.title}</h3>${hero(s)}`
        + `<div class="each">2 lengths each</div><div class="foot">${s.total.replace(' total', '')} ${tail}</div></button>`;
    }).join('') + '</div><div class="hint">Pick one to see where you finish.</div>';
  } else {
    const s = S[chosen], o = S[chosen === 'keep' ? 'match' : 'keep'];
    $('lanet').textContent = 'Back at start'; $('lanen').textContent = s.note;
    if (!swap) drawLane(false);
    const tot = s.tailKind === 'exact' ? `<span class="check">✓</span> ${s.tail}` : `<span class="badge">${s.tail}</span>`;
    body.innerHTML = `<div class="panel sel" role="group" aria-label="${s.speak} Ends at Start."><div class="top">${s.title}<span class="check">✓</span></div>`
      + hero(s, swap && !reduce ? 'roll' : '')
      + `<div class="line"><span>${s.each}</span><span>← Ends at Start</span></div>`
      + `<div class="badges">${s.badges.map(b => `<span class="badge">${b}</span>`).join('')}</div>`
      + `<div class="tot">${s.total} ${tot}</div></div>`
      + `<button class="panel row" data-k="${chosen === 'keep' ? 'match' : 'keep'}" aria-label="Switch to ${o.title}">`
      + `<span>${o.title}</span><span>${o.compact} ⇄</span></button>`;
    $('live').textContent = s.speak + ' Ends at Start.';
  }
  $('save').disabled = !chosen || saved;
  $('save').textContent = saved ? 'Saved' : 'Save plan';
  body.querySelectorAll('[data-k]').forEach(b => b.onclick = () => {
    const first = !chosen; chosen = b.dataset.k; saved = false; render(!first);
  });
}

$('save').onclick = () => {
  saved = true;
  $('save').disabled = true; $('save').textContent = 'Saved';
  const st = $('stamp'); st.className = 'stamp'; void st.offsetWidth; st.classList.add('show');
  $('live').textContent = 'Saved. Find it in Saved.';
  setTimeout(() => { st.className = 'stamp'; }, reduce ? 1600 : 1400);
};
$('reset').onclick = () => { chosen = null; saved = false; $('stamp').classList.remove('show'); render(); };
render();
"""


def prototype_html():
    strategies = json.dumps(STRATEGIES, ensure_ascii=False)
    js = JS.replace("__STRATEGIES__", strategies).replace("__MOTION__", json.dumps(MOTION, ensure_ascii=False))
    return f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>OddPool · first minute prototype</title>
<style>{CSS}</style>
</head>
<body>
<div class="notes">
  <h1>First minute</h1>
  <p>Sample → choose a strategy → selected → save. Tap a panel, then tap the other option to switch. Numbers are the
  app.md §03 fixture: Keep reps 8 × 40 m (320 m, 80 m short), Match distance 10 × 40 m (400 m).</p>
  <p>Motion follows <code>design/motion/motion.json</code>: press 90 ms, numbers 200 ms, lane 600 ms, stamp 220 ms.
  With Reduce Motion on, the lane and stamp appear in their end state.</p>
  <p>Not production code. Generated by <code>design/tools/prototype.py</code>.</p>
  <button id="reset">Start over</button>
</div>
<div class="phone" aria-label="OddPool prototype">
  <svg width="0" height="0" style="position:absolute" aria-hidden="true"><defs>{flip_defs()}</defs></svg>
  <div class="status"><span>9:41</span><span class="island"></span><span>●●● ▮</span></div>
  <div class="bar"><div class="seg"><span class="on">Quick</span><span>Workout</span></div><div class="gear" aria-label="Settings">⚙</div></div>
  <div class="chiprow"><span class="chip">20 m pool ▾</span><span class="sticker">SAMPLE</span></div>
  <div class="hero" aria-label="8 times 50 metres">8 × 50 <small>m</small></div>
  <div class="sub">Freestyle · 15 s rest</div>
  <div class="panel lane"><span class="t" id="lanet"></span><span class="n" id="lanen"></span>
    <svg id="lanesvg" width="361" height="140" viewBox="0 0 361 140" aria-hidden="true"></svg></div>
  <div id="body"></div>
  <div class="stamp" id="stamp" aria-hidden="true"><span class="check">✓</span>SAVED</div>
  <div class="actions"><button class="btn sec">+ Add a set</button><button class="btn pri" id="save" disabled>Save plan</button></div>
  <div class="tabs"><span class="on">⇄<br>Convert</span><span>▢<br>Saved</span><span>◷<br>Pace</span></div>
  <div class="sr" aria-live="polite" id="live"></div>
</div>
<script>{js}</script>
</body>
</html>
"""
