/* OddPool clickable prototype. Not production code.
   Conversion follows app.md §05 with integer ticks; numbers are checked against the §05 fixtures on load. */
(() => {
'use strict';
const U = {m: 300000, yd: 274320};
const THIRD = 10000000;                       // 33⅓ m
const POOLS = [
  {id: '20m', label: '20 m', ticks: 20 * U.m, unit: 'm'},
  {id: '25m', label: '25 m', ticks: 25 * U.m, unit: 'm'},
  {id: '50m', label: '50 m', ticks: 50 * U.m, unit: 'm'},
  {id: '25yd', label: '25 yd', ticks: 25 * U.yd, unit: 'yd'},
  {id: '33m', label: '33⅓ m', ticks: THIRD, unit: 'm'},
];
const DEMO = [
  {label: 'Warm-up', reps: '1', dist: '200', unit: 'm', rest: '0', override: null},
  {label: 'Free', reps: '8', dist: '50', unit: 'm', rest: '15', override: null},
  {label: 'Back', reps: '4', dist: '100', unit: 'm', rest: '20', override: null},
  {label: 'Sprint', reps: '4', dist: '25', unit: 'm', rest: '30', override: null},
  {label: 'Easy', reps: '1', dist: '100', unit: 'm', rest: '0', override: null},
];
const SAMPLE = {label: 'Freestyle', reps: '8', dist: '50', unit: 'm', rest: '15', override: null};
const $ = id => document.getElementById(id);
const esc = s => String(s).replace(/[&<>"]/g, c => ({'&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;'}[c]));
const mq = matchMedia('(prefers-reduced-motion: reduce)');

let S;
function fresh() {
  return {
    tab: 'convert', mode: 'quick', pool: POOLS[0], customPool: '', sample: true,
    quick: {...SAMPLE}, choice: null, ret: false, savedQuick: false,
    rows: [{...SAMPLE, label: 'Free'}], wmode: 'keep',
    saved: [{id: 1, name: 'Saturday swim', pool: POOLS[0], rows: DEMO.map(r => ({...r})), mode: 'match', ret: false}],
    pinned: 1, nextId: 2,
    settings: {units: 'm', haptics: true, live: true, hideNames: false},
    deck: null, live: null, view: 'app', device: 'island', simReduce: false,
    sheet: null, alert: null, toast: null, anim: null, resume: {}, draftUndo: null, stampText: 'SAVED', touched: false,
  };
}
// Draft = everything on Convert. Replacing it is never silent: a changed draft gets an Undo.
// A draft counts as the user's once they edit a set or load content into it (S.touched).
const draftSnap = () => JSON.stringify({rows: S.rows, quick: S.quick, choice: S.choice, wmode: S.wmode, ret: S.ret, pool: S.pool, mode: S.mode, sample: S.sample, touched: S.touched});
function replaceDraft(change, msg) {
  const before = draftSnap(), dirty = S.touched;
  change(); S.touched = true;
  if (dirty && draftSnap() !== before) { S.draftUndo = before; toast(`${msg} Your earlier draft was replaced.`, 'undoDraft', 'Undo'); }
  else toast(msg);
}
const reduce = () => mq.matches || S.simReduce;

// ------------------------------------------------------------------ math (app.md §05)
function parseDist(str, unit) {
  const m = /^\s*(\d{1,6})(?:[.,](\d{1,2}))?\s*$/.exec(str || '');
  if (!m) return null;
  const frac = (m[2] || '').padEnd(2, '0');
  return Number(m[1]) * U[unit] + Math.round(Number(frac) * U[unit] / 100);
}
function parseInt0(str, lo, hi) {
  if (!/^\s*\d{1,4}\s*$/.test(str || '')) return null;
  const v = Number(str);
  return v >= lo && v <= hi ? v : null;
}
function validate(row) {
  const e = {};
  const R = parseInt0(row.reps, 1, 200);
  if (R === null) e.reps = 'Reps must be a whole number from 1 to 200.';
  const D = parseDist(row.dist, row.unit);
  if (D === null) e.dist = 'Enter a distance like 50 or 17.5.';
  else if (D < U.m || D > 10000 * U.m) e.dist = 'Distance must be 1 to 10,000 m.';
  const rest = parseInt0(row.rest === '' ? '0' : row.rest, 0, 600);
  if (rest === null) e.rest = 'Rest must be 0 to 600 seconds.';
  return {ok: !Object.keys(e).length, e, R, D, rest};
}
function solve(R, D, P, mode, ret) {
  const step = ret ? 2 : 1, T = R * D;
  const rs = [];
  if (mode === 'keep') rs.push(R); else for (let r = Math.ceil(R / 2); r <= Math.min(2 * R, 200); r++) rs.push(r);
  const cands = [];
  for (const r of rs) {
    const q = Math.floor(T / (r * P * step));
    for (const mult of new Set([Math.max(1, q), Math.max(1, q + 1)])) {
      const k = mult * step, rep = k * P;
      if (mode === 'match' && (2 * rep < D || 2 * rep > 3 * D)) continue;
      cands.push({r, k});
    }
  }
  if (!cands.length) return {...solve(R, D, P, 'keep', ret), fallback: true, mode: 'match'};
  const key = c => [Math.abs(c.r * c.k * P - T), Math.abs(c.k * P - D), Math.abs(c.r - R), c.k, c.r];
  cands.sort((a, b) => { const x = key(a), y = key(b); for (let i = 0; i < 5; i++) if (x[i] !== y[i]) return x[i] - y[i]; return 0; });
  const b = cands[0];
  return {r: b.r, k: b.k, rep: b.k * P, actual: b.r * b.k * P, T, R, D, delta: b.r * b.k * P - T, mode, fallback: false};
}
function fmt(t, unit) {
  const v = t / U[unit], r = Math.round(v * 100) / 100;
  const exact = Math.abs(r * U[unit] - t) < 0.5;
  return (exact ? '' : '≈ ') + r.toLocaleString('en-US', {maximumFractionDigits: 2});
}
const fmtU = (t, unit) => `${fmt(t, unit)} ${unit}`;
function poolTicks() { return S.pool.ticks; }
function wallAfter(startWall, lengths) { return lengths % 2 ? (startWall === 'Start' ? 'Far' : 'Start') : startWall; }
// The finish wall always describes the whole set (r × k lengths), never one rep.
const setEnd = (res, from = 'Start') => wallAfter(from, res.r * res.k);
const arrowWall = w => w === 'Start' ? '← Set ends at Start' : 'Set ends at Far →';
function repDetail(r, k, from = 'Start') {
  if (r === 1) return '';
  return k % 2 ? 'Reps alternate walls' : `Every rep ends at ${from}`;
}
const restTxt = rest => rest ? `${rest} s rest` : 'no rest';
const restDelta = (res, rest) => (res.r - res.R) * rest;
const signed = (n, txt) => `${n > 0 ? '+' : n < 0 ? '−' : ''}${txt}`;
// app.md §05: Match distance found no rep between half and 1.5 × the plan, so Keep reps is shown.
function impossibleWarn(v, pu) {
  const P = poolTicks(), unitStep = (S.ret ? 2 : 1) * P;
  const lo = fmtU(Math.ceil(v.D / 2), pu), hi = fmtU(Math.floor(v.D * 3 / 2), pu);
  const title = P * 2 > v.D * 3 ? 'This pool is longer than the set' : 'Match distance can’t fit this set';
  const why = P * 2 > v.D * 3
    ? `One length is ${fmtU(P, pu)}, ${Math.round(P / v.D * 10) / 10} times the plan.`
    : `With Return after each rep, every rep is a multiple of ${fmtU(unitStep, pu)}.`;
  return `<div class="warn panel" role="note"><b>${esc(title)}</b><br>${esc(why)} Match distance needs reps of ${esc(lo)} to ${esc(hi)}. Showing Keep reps.</div>`;
}
function quickChoice() {
  const v = validate(S.quick);
  if (!v.ok) return S.choice;
  const keep = solve(v.R, v.D, poolTicks(), 'keep', S.ret);
  return keep.delta === 0 && keep.rep === v.D ? 'keep' : S.choice;
}
// Quick → Workout keeps the input and the chosen strategy (as a per-set override when it differs).
function quickAsRow() {
  const c = quickChoice();
  return {...S.quick, label: S.quick.label || 'Set 1', override: c && c !== S.wmode ? c : null};
}
function selfTest() {
  const P20 = 20 * U.m, ok = [];
  const a = solve(8, 50 * U.m, P20, 'keep', false), b = solve(8, 50 * U.m, P20, 'match', false);
  ok.push(a.r === 8 && a.k === 2, b.r === 10 && b.k === 2);
  const c = solve(1, 1000 * U.m, 17.5 * U.m, 'keep', false), d = solve(1, 1000 * U.m, 17.5 * U.m, 'keep', true);
  ok.push(c.k === 57 && c.delta === -2.5 * U.m, d.k === 58);
  ok.push(solve(1, 100 * U.m, THIRD, 'keep', false).k === 3, solve(1, 100 * U.m, 33 * U.m, 'keep', false).k === 3);
  ok.push(solve(1, 100 * U.yd, 25 * U.yd, 'keep', false).k === 4, solve(1, 10 * U.m, 50 * U.m, 'keep', false).delta === 40 * U.m);
  ok.push(solve(4, 25 * U.m, P20, 'match', false).r === 5);
  return ok.every(Boolean);
}

// ------------------------------------------------------------------ workout model
function rowResult(row, mode, ret) {
  const v = validate(row);
  if (!v.ok) return {v};
  const m = row.override || mode;
  return {v, res: solve(v.R, v.D, poolTicks(), m, ret), m};
}
function workout(rows, mode, ret) {
  let wall = 'Start', len = 0, T = 0, A = 0;
  const out = rows.map(row => {
    const x = rowResult(row, mode, ret);
    if (!x.res) return {...x, row};
    const start = wall, lengths = x.res.r * x.res.k;
    wall = wallAfter(wall, lengths); len += lengths; T += x.res.T; A += x.res.actual;
    return {...x, row, start, end: wall, lengths};
  });
  return {rows: out, T, A, len, wall, ok: out.every(r => r.res)};
}

// ------------------------------------------------------------------ icons + lane
const ICON = {
  gear: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="3.2"/><path d="M12 2.5v3M12 18.5v3M2.5 12h3M18.5 12h3M5.3 5.3l2.1 2.1M16.6 16.6l2.1 2.1M5.3 18.7l2.1-2.1M16.6 7.4l2.1-2.1"/></svg>',
  convert: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><path d="M4 8h14l-3-3M20 16H6l3 3"/></svg>',
  saved: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round"><path d="M6 3h12v18l-6-4-6 4z"/></svg>',
  pace: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><circle cx="12" cy="13" r="8"/><path d="M12 13V8M10 2h4"/></svg>',
  goggles: c => `<svg viewBox="0 0 40 16" width="34" height="14" fill="none" stroke="${c}" stroke-width="2.6" stroke-linecap="round"><path d="M1 8h5M18 8h4M34 8h5"/><circle cx="12" cy="8" r="5.5"/><circle cx="28" cy="8" r="5.5"/></svg>`,
};
function laneSVG(o) {
  // o: {k, partial, marker, reverse, empty, dark, id}. Walls are inset from the panel corners; labels get their own strip.
  const W = 356, H = 120, Lw = 40, Rw = W - 40, Lx = Lw + 16, Rx = Rw - 16, top = 22, bot = 80;
  const ink = '#101C34', paper = '#FFF8E8';
  let s = `<svg viewBox="0 0 ${W} ${H}" role="img" aria-label="${esc(o.aria || '')}">`;
  for (const yy of [top - 10, bot + 8]) for (let i = 0; i <= 13; i++) {
    const x = Lw + 8 + i * ((Rw - Lw - 16) / 13);
    s += `<circle cx="${x.toFixed(1)}" cy="${yy}" r="2.6" fill="${paper}" stroke="${ink}" stroke-width="1.3"/>`;
  }
  s += `<rect x="${Lw - 10}" y="${top - 18}" width="10" height="${bot - top + 30}" rx="4" fill="${ink}"/>`;
  s += `<rect x="${Rw}" y="${top - 18}" width="10" height="${bot - top + 30}" rx="4" fill="${ink}"/>`;
  s += `<text x="${Lw - 5}" y="${H - 6}" font-size="13" font-weight="700" text-anchor="middle" fill="${ink}">Start</text>`;
  s += `<text x="${Rw + 5}" y="${H - 6}" font-size="13" font-weight="700" text-anchor="middle" fill="${ink}">Far</text>`;
  if (o.empty) return s + `<use href="#flip-idle-right" transform="translate(${Lx + 6},${(top + bot) / 2}) scale(.8)"/></svg>`;
  const whole = o.k, rowsN = o.partial ? whole + 1 : whole;
  const compress = rowsN > 3;
  const shown = compress ? (o.partial ? 3 : (whole % 2 ? 3 : 2)) : rowsN;
  const ys = shown === 1 ? [(top + bot) / 2] : Array.from({length: shown}, (_, i) => top + 6 + i * (bot - top - 12) / (shown - 1));
  let d = '', ltr = !o.reverse;
  let x0 = ltr ? Lx : Rx;
  d = `M${x0},${ys[0]}`;
  let end = null, dash = '';
  for (let i = 0; i < shown; i++) {
    const last = i === shown - 1, y = ys[i];
    const tx = ltr ? Rx : Lx;
    if (o.partial && last) {
      const px = ltr ? Lx + (Rx - Lx) * o.partial : Rx - (Rx - Lx) * o.partial;
      d += ` H${px}`; end = [px, y];
      dash = `<path d="M${px + (ltr ? 16 : -16)},${y} H${tx}" stroke="${ink}" stroke-width="3" stroke-dasharray="2 7" stroke-linecap="round"/>`;
      dash += `<path d="M${px},${top - 14} V${bot + 14}" stroke="${ink}" stroke-width="2" stroke-dasharray="3 3"/>`;
      if (o.marker) dash += `<text x="${Math.min(Math.max(px, Lw + 40), Rw - 40)}" y="${H - 6}" font-size="13" font-weight="700" text-anchor="middle" fill="${ink}">${esc(o.marker)}</text>`;
    } else if (last) {
      const ex = ltr ? tx - 10 : tx + 10;
      d += ` H${ex}`; end = [ex, y];
    } else {
      d += ` H${tx}`;
      const r = (ys[i + 1] - y) / 2;
      d += ` A${r},${r} 0 0 ${ltr ? 1 : 0} ${tx},${ys[i + 1]}`;
    }
    ltr = !ltr;
  }
  s += `<path id="${o.id}-route" d="${d}" fill="none" stroke="${ink}" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/>`;
  if (compress) s += `<rect x="${(W / 2) - 44}" y="${(ys[0] + ys[1]) / 2 - 11}" width="88" height="22" rx="11" fill="${paper}" stroke="${ink}" stroke-width="2"/>`
    + `<text x="${W / 2}" y="${(ys[0] + ys[1]) / 2 + 5}" font-size="13" font-weight="800" text-anchor="middle" fill="${ink}">${whole + (o.partial ? '+' : '')} lengths</text>`;
  s += dash;
  const pose = o.partial ? 'puzzled-right' : (ltr ? 'landing-left' : 'landing-right');
  s += `<g id="${o.id}-flip" transform="translate(${end[0]},${end[1] - 4}) scale(.78)" ${o.partial ? 'opacity=".6"' : ''}><use href="#flip-${pose}"/></g>`;
  return s + '</svg>';
}
function animateLane(id) {
  const route = document.getElementById(id + '-route'), g = document.getElementById(id + '-flip');
  if (!route || !g || reduce()) return;
  const use = g.querySelector('use'), endHref = use.getAttribute('href');
  const len = route.getTotalLength(), ms = 600, t0 = performance.now();
  route.style.strokeDasharray = `${len} ${len}`;
  if (S.anim) cancelAnimationFrame(S.anim);
  const step = now => {
    if (!document.body.contains(route)) return;
    const raw = Math.min(1, (now - t0) / ms), f = raw < .5 ? 2 * raw * raw : 1 - Math.pow(-2 * raw + 2, 2) / 2;
    route.style.strokeDashoffset = len * (1 - f);
    const p = route.getPointAtLength(len * f), q = route.getPointAtLength(Math.min(len, len * f + 2));
    const dx = q.x - p.x, face = dx < 0 ? 'left' : 'right';
    const pose = f < .12 ? `pushoff-${face}` : Math.abs(dx) < .8 ? `turn-${face}` : `idle-${face}`;
    use.setAttribute('href', raw >= 1 ? endHref : '#flip-' + pose);
    g.setAttribute('transform', `translate(${p.x},${p.y - 4}) scale(.78)`);
    if (raw < 1) S.anim = requestAnimationFrame(step); else { S.anim = null; route.style.strokeDasharray = ''; }
  };
  S.anim = requestAnimationFrame(step);
}

// ------------------------------------------------------------------ convert: quick
function quickView() {
  const q = S.quick, v = validate(q), P = poolTicks(), pu = S.pool.unit;
  let h = topBar() + `<div class="chiprow"><button class="chip press" data-act="pool" aria-label="Pool length ${esc(S.pool.label)}. Change pool">${esc(S.pool.label)} pool ▾</button>${S.sample ? '<span class="sticker">SAMPLE</span>' : ''}</div>`;
  const heroTxt = v.ok ? `${q.reps} × ${esc(q.dist)} <small>${q.unit}</small>` : '— × —';
  h += `<button class="herobtn" data-act="editQuick" aria-label="Set ${v.ok ? `${q.reps} times ${q.dist} ${q.unit}` : 'not complete'}. Edit"><span class="hero">${heroTxt}</span><span class="hero"><span class="edit">Edit</span></span></button>`;
  h += `<div class="sub">${esc(q.label || 'Set')} · ${v.ok ? v.rest : '—'} s rest</div>`;
  if (!v.ok) {
    h += lanePanel({empty: true, id: 'ql', title: 'Waiting for a distance', aria: 'Empty lane'});
    h += `<div class="warn panel" role="alert">${Object.values(v.e).map(esc).join('<br>')}</div>`;
    return h + actions(false);
  }
  const keep = solve(v.R, v.D, P, 'keep', S.ret), match = solve(v.R, v.D, P, 'match', S.ret);
  const fits = keep.delta === 0 && keep.rep === v.D;
  const whole = Math.floor(v.D / P), rem = v.D - whole * P;
  if (fits) {
    const end = setEnd(keep);
    h += lanePanel({k: keep.k, id: 'ql', title: `${keep.r > 1 ? 'Set ends' : 'Ends'} at ${end}`, note: keep.r > 1 ? `Showing 1 rep of ${keep.r}` : '',
      aria: `${keep.k} lengths per rep. The set ends at ${end}`});
    h += `<div class="panel sel" role="group"><div class="top">Fits the pool<span class="check">✓</span></div>`
      + `<div class="big">${keep.r} × ${fmt(keep.rep, pu)}<small> ${pu}</small></div>`
      + `<div class="line"><span>${keep.k} ${keep.k === 1 ? 'length' : 'lengths'} each${repDetail(keep.r, keep.k) ? ' · ' + repDetail(keep.r, keep.k) : ''}</span><span>${arrowWall(end)}</span></div>`
      + `<div class="tot">${fmtU(keep.actual, pu)} total <span class="check">✓</span> Matches the plan</div></div>`;
    h += retToggle();
    return h + actions(true);
  }
  const ptitle = rem ? `${fmt(v.D, q.unit)} ${q.unit} ends mid-pool` : 'Ends at Far';
  if (!S.choice) {
    h += lanePanel({k: whole, partial: rem ? rem / P : 0, marker: rem ? fmtU(rem, pu) : '', id: 'ql', title: ptitle,
      aria: `${q.dist} ${q.unit} is ${whole} lengths plus ${fmt(rem, pu)} ${pu}`});
    const same = match.r === keep.r && match.k === keep.k;
    h += '<div class="panels">' + strategyPanel('keep', keep, v, pu) + (same ? '' : strategyPanel('match', match, v, pu)) + '</div>';
    if (match.fallback) h += impossibleWarn(v, pu);
    else h += `<div class="hint">${same ? 'Match distance gives the same result here.' : 'Pick one to see where you finish.'}</div>`;
    h += retToggle();
    return h + actions(false);
  }
  const res = S.choice === 'keep' ? keep : match, other = S.choice === 'keep' ? match : keep;
  const end = setEnd(res);
  h += lanePanel({k: res.k, id: 'ql', title: `${res.r > 1 ? 'Set ends' : 'Ends'} at ${end}`, note: res.r > 1 ? `Showing 1 rep of ${res.r}` : '',
    aria: `${res.k} lengths per rep. The set ends at ${end}`});
  h += selectedPanel(res, v, pu);
  if (match.fallback) h += impossibleWarn(v, pu);
  if (!(other.r === res.r && other.k === res.k)) {
    h += `<button class="panel row press" data-act="choose" data-k="${S.choice === 'keep' ? 'match' : 'keep'}" aria-label="Switch to ${S.choice === 'keep' ? 'Match distance' : 'Keep reps'}, ${other.r} times ${fmt(other.rep, pu)} ${pu}">`
      + `<span>${S.choice === 'keep' ? 'Match distance' : 'Keep reps'}</span><span>${other.r} × ${fmt(other.rep, pu)} ${pu} · ${fmt(other.actual, pu)} ${pu} ⇄</span></button>`;
  }
  if (!S.savedQuick) h += `<button class="panel row press go" data-act="deckQuick"><span>Swim it now, no save</span><span>Open in Deck →</span></button>`;
  h += retToggle();
  return h + actions(true);
}
function lanePanel(o) {
  return `<div class="panel lane"><div class="head"><span class="t">${esc(o.title)}</span><span class="n">${esc(o.note || '')}</span></div>${laneSVG(o)}</div>`;
}
function badgesFor(res, v, pu) {
  const out = [];
  const dRep = res.rep - v.D, dR = res.r - v.R;
  if (dRep) out.push(`Each rep ${fmt(Math.abs(dRep), pu)} ${pu} ${dRep < 0 ? 'shorter' : 'longer'}`);
  if (dR) out.push(`${Math.abs(dR)} ${dR > 0 ? 'extra' : 'fewer'} ${Math.abs(dR) === 1 ? 'rep' : 'reps'}`,
    `${Math.abs(dR)} ${dR > 0 ? 'extra' : 'fewer'} rest ${Math.abs(dR) === 1 ? 'break' : 'breaks'}${v.rest ? ` (${signed(dR * v.rest, Math.abs(dR * v.rest) + ' s')})` : ''}`);
  if (Math.abs(res.delta) * 10 > res.T) out.push('Review: over 10% change');
  return out;
}
function totalTail(res, pu) {
  if (!res.delta) return '<span class="check">✓</span> Matches the plan';
  return `<span class="badge">${fmt(Math.abs(res.delta), pu)} ${pu} ${res.delta < 0 ? 'short' : 'over'}</span>`;
}
function strategyPanel(key, res, v, pu) {
  const name = key === 'keep' ? 'Keep reps' : 'Match distance';
  const rC = res.r !== v.R, dC = res.rep !== v.D;
  const tail = res.delta ? `<span class="badge">${fmt(Math.abs(res.delta), pu)} ${pu} ${res.delta < 0 ? 'short' : 'over'}</span>`
    : (rC ? `<span class="badge">${Math.abs(res.r - v.R)} ${res.r > v.R ? 'extra' : 'fewer'} ${Math.abs(res.r - v.R) === 1 ? 'rep' : 'reps'}</span>` : '<span class="check">✓</span>');
  const spoken = `${name}. ${res.r} times ${fmt(res.rep, pu)} ${pu}, ${fmt(res.actual, pu)} ${pu} total${res.delta ? `, ${fmt(Math.abs(res.delta), pu)} ${pu} ${res.delta < 0 ? 'short' : 'over'}` : ', matches the plan'}.`;
  return `<button class="panel sq press" data-act="choose" data-k="${key}" aria-label="${esc(spoken)}"><h3>${name}</h3>`
    + `<div class="big">${rC ? `<span class="c">${res.r}</span>` : res.r} × ${dC ? `<span class="c">${fmt(res.rep, pu)}</span>` : fmt(res.rep, pu)}<small> ${pu}</small></div>`
    + `<div class="each">${res.k} ${res.k === 1 ? 'length' : 'lengths'} each · ends at ${setEnd(res)}</div><div class="foot">${fmt(res.actual, pu)} ${pu} ${tail}</div></button>`;
}
function selectedPanel(res, v, pu) {
  const rC = res.r !== v.R, dC = res.rep !== v.D, roll = S.rollNext && !reduce() ? ' roll' : '';
  const name = res.mode === 'keep' || res.fallback ? 'Keep reps' : 'Match distance';
  const detail = repDetail(res.r, res.k);
  return `<div class="panel sel" role="group" aria-label="${esc(name)} selected"><div class="top">${name}<span class="check">✓</span></div>`
    + `<div class="big"><span class="${roll}">${rC ? `<span class="c">${res.r}</span>` : res.r} × ${dC ? `<span class="c">${fmt(res.rep, pu)}</span>` : fmt(res.rep, pu)}</span><small> ${pu}</small></div>`
    + `<div class="line"><span>${res.k} ${res.k === 1 ? 'length' : 'lengths'} each${detail ? ' · ' + detail : ''}</span><span>${arrowWall(setEnd(res))}</span></div>`
    + `<div class="badges">${badgesFor(res, v, pu).map(b => `<span class="badge">${esc(b)}</span>`).join('')}</div>`
    + `<div class="tot">${fmtU(res.actual, pu)} total ${totalTail(res, pu)}</div></div>`;
}
function retToggle() {
  return `<div class="toggleRow"><div><b id="retL">Return after each rep</b><span>Only even lengths, so every rep ends at the wall it started from.</span></div>`
    + `<button class="sw" role="switch" aria-checked="${S.ret}" aria-labelledby="retL" data-act="ret"></button></div>`;
}
function actions(canSave) {
  const quick = S.mode === 'quick';
  const saved = quick ? S.savedQuick : false;
  let pri;
  if (saved) pri = `<button class="btn pri go press" data-act="deckQuick">Open in Deck</button>`;
  else pri = `<button class="btn pri press" data-act="save" ${canSave ? '' : 'disabled'}>${quick ? 'Save plan' : 'Save workout'}</button>`;
  return `<div class="actions"><button class="btn sec press" data-act="addSet">+ Add a set</button>${pri}</div>`;
}
function topBar() {
  return `<div class="hgroup"><div class="seg" role="group" aria-label="Mode">`
    + `<button data-act="mode" data-k="quick" aria-pressed="${S.mode === 'quick'}">Quick</button>`
    + `<button data-act="mode" data-k="workout" aria-pressed="${S.mode === 'workout'}">Workout</button></div>`
    + `<button class="round" data-act="settings" aria-label="Settings">${ICON.gear}</button></div>`;
}

// ------------------------------------------------------------------ convert: workout
function workoutView() {
  const w = workout(S.rows, S.wmode, S.ret), pu = S.pool.unit;
  let h = topBar() + `<div class="chiprow"><button class="chip press" data-act="pool" aria-label="Pool length ${esc(S.pool.label)}. Change pool">${esc(S.pool.label)} pool ▾</button></div>`;
  h += `<div class="hgroup" style="margin-top:10px"><div class="seg" role="group" aria-label="Workout strategy">`
    + `<button data-act="wmode" data-k="keep" aria-pressed="${S.wmode === 'keep'}">Keep reps</button>`
    + `<button data-act="wmode" data-k="match" aria-pressed="${S.wmode === 'match'}">Match distance</button></div></div>`;
  w.rows.forEach((x, i) => {
    const row = x.row;
    if (!x.res) {
      h += `<button class="panel wrow press" data-act="editRow" data-i="${i}"><div class="r1"><span>${esc(row.label || 'Set ' + (i + 1))}</span><span class="badge">Fix</span></div><div class="r3"><span>${Object.values(x.v.e).map(esc).join(' ')}</span></div></button>`;
      return;
    }
    const r = x.res, rC = r.r !== r.R, dC = r.rep !== r.D;
    const changed = rC || dC;
    const flags = [];
    if (r.delta) flags.push(signed(r.delta, fmtU(Math.abs(r.delta), pu)));
    if (rC && x.v.rest) flags.push(`${signed(restDelta(r, x.v.rest), Math.abs(restDelta(r, x.v.rest)) + ' s')} rest`);
    if (Math.abs(r.delta) * 10 > r.T) flags.push('Review: over 10%');
    if (r.fallback) flags.push('Match can’t fit: kept reps');
    h += `<button class="panel wrow press" data-act="editRow" data-i="${i}" aria-label="${esc(`${row.label || 'Set'}: ${row.reps} times ${row.dist} ${row.unit} becomes ${r.r} times ${fmt(r.rep, pu)} ${pu}. ${flags.join('. ')}. ${x.lengths} lengths. Ends at ${x.end}. Edit`)}">`
      + `<div class="r1"><span>${i + 1}. ${esc(row.label || 'Set')}</span><span>${row.override ? `<span class="badge ok">${row.override === 'keep' ? 'Keep reps' : 'Match distance'}</span> ` : ''}${changed ? '<span class="badge">Changed</span>' : ''}</span></div>`
      + `<div class="r2">${changed ? `<span class="from">${row.reps} × ${esc(row.dist)} ${row.unit} → </span>` : ''}${rC ? `<span class="c">${r.r}</span>` : r.r} × ${dC ? `<span class="c">${fmt(r.rep, pu)}</span>` : fmt(r.rep, pu)} ${pu}</div>`
      + (flags.length ? `<div class="badges">${flags.map(f => `<span class="badge">${esc(f)}</span>`).join('')}</div>` : '')
      + `<div class="r3"><span>${x.lengths} lengths · ${x.v.rest} s rest</span><span>${x.end === 'Start' ? '← Ends at Start' : 'Ends at Far →'}</span></div></button>`;
  });
  h += `<div style="display:flex;justify-content:space-between;padding:4px 16px"><button class="textbtn" data-act="newRow">+ Add a set</button>`
    + (S.rows.length < 3 ? '<button class="textbtn" data-act="demo">Load the demo workout</button>' : '') + '</div>';
  h += retToggle();
  if (w.ok) {
    const diff = w.A - w.T;
    h += `<div class="panel wsum" role="status" aria-label="${esc(`Requested ${fmtU(w.T, pu)}, actual ${fmtU(w.A, pu)}, difference ${fmt(diff, pu)}, ${w.len} lengths, finishes at ${w.wall}`)}">`
      + `<div>Requested<b>${fmt(w.T, pu)}<small> ${pu}</small></b></div><div>Actual<b>${fmt(w.A, pu)}<small> ${pu}</small></b></div>`
      + `<div>Difference<b>${diff > 0 ? '+' : diff < 0 ? '−' : ''}${fmt(Math.abs(diff), pu)}<small> ${pu}</small></b></div><div>Finish<b>${w.wall === 'Start' ? '← Start' : 'Far →'}</b></div></div>`;
  }
  return h + `<div class="actions"><button class="btn sec go press" data-act="deckWorkout" ${w.ok ? '' : 'disabled'}>Open in Deck</button>`
    + `<button class="btn pri press" data-act="saveWorkout" ${w.ok ? '' : 'disabled'}>Save workout</button></div>`;
}

// ------------------------------------------------------------------ saved, pace
function savedView() {
  let h = '<div class="title">Saved</div>';
  if (!S.saved.length) {
    return h + `<div class="empty"><p style="font-weight:800;font-size:20px">Nothing saved yet</p><p style="color:var(--sec);font-weight:600">Saved workouts stay on this phone.</p><button class="btn pri press" data-act="loadSample" style="padding:0 24px">Try a 20 m pool</button></div>`;
  }
  const pinned = S.saved.find(x => x.id === S.pinned);
  const summ = x => { const w = workout(x.rows, x.mode, x.ret); return `${x.rows.length} ${x.rows.length === 1 ? 'set' : 'sets'} · ${fmtU(w.A, x.pool.unit)} · ${w.len} lengths · ${x.pool.label} pool`; };
  if (pinned) h += `<div class="section">Pinned to widget</div><button class="panel card press" data-act="openSaved" data-id="${pinned.id}"><div class="n">📌 ${esc(pinned.name)}</div><div class="m">${withPool(pinned, summ)}</div></button>`;
  h += '<div class="section">Recent</div>';
  for (const x of S.saved) if (x.id !== S.pinned) h += `<button class="panel card press" data-act="openSaved" data-id="${x.id}"><div class="n">${esc(x.name)}</div><div class="m">${withPool(x, summ)}</div></button>`;
  if (S.saved.length === 1 && pinned) h += '<div class="hint">Saved workouts you have not pinned show here.</div>';
  return h;
}
function withPool(x, f) { const keep = S.pool; S.pool = x.pool; const s = f(x); S.pool = keep; return s; }
function paceView() {
  const p = S.pace || (S.pace = {dist: '400', time: '8:00'});
  let h = '<div class="title">Pace</div><div style="padding:0 16px">';
  const D = parseDist(p.dist, 'm');
  const tm = /^\s*(\d{1,3}):([0-5]\d)\s*$/.exec(p.time || '');
  const secs = tm ? Number(tm[1]) * 60 + Number(tm[2]) : null;
  const eD = D === null || D === 0 ? 'Enter a distance above 0.' : '', eT = !secs ? 'Enter a time like 8:00.' : '';
  h += `<div class="pairs"><label class="field"><span>Distance (m)</span><input inputmode="decimal" data-pace="dist" value="${esc(p.dist)}" ${eD ? 'aria-invalid="true"' : ''}>${eD ? `<div class="err">${eD}</div>` : ''}</label>`
    + `<label class="field"><span>Time (min:sec)</span><input inputmode="numeric" data-pace="time" value="${esc(p.time)}" ${eT ? 'aria-invalid="true"' : ''}>${eT ? `<div class="err">${eT}</div>` : ''}</label></div>`;
  if (!eD && !eT) {
    const per = (ref) => { const s = Math.round(secs * ref / D); return `${Math.floor(s / 60)}:${String(s % 60).padStart(2, '0')}`; };
    h += `<div class="panel sel" role="status"><div class="top">Pace</div><div class="big">${per(100 * U.m)}<small> /100 m</small></div>`
      + `<div class="line"><span>Per ${esc(S.pool.label)} length</span><span>${per(S.pool.ticks)}</span></div></div>`
      + `<p class="hint">At a steady pace. Rest in your plan stays as written.</p>`;
  }
  return h + '</div>';
}

// ------------------------------------------------------------------ deck + live activity
function cardsFrom(rows, mode, ret, pool) {
  const keep = S.pool; S.pool = pool;
  const w = workout(rows, mode, ret);
  S.pool = keep;
  return w.rows.map((x, i) => ({label: x.row.label || `Set ${i + 1}`, r: x.res.r, k: x.res.k, rep: x.res.rep, rest: x.v.rest,
    start: x.start, end: x.end, lengths: x.lengths, unit: pool.unit, before: w.rows.slice(0, i).reduce((a, y) => a + y.lengths, 0),
    total: w.len, totalDist: w.A, pool: pool.label}));
}
function startDeck(cards, name, i) {
  S.deck = {cards, i, name, dir: 'slide'};
  if (S.settings.live) S.live = {i};
  S.view = 'app'; S.sheet = null; S.toast = null;
  say(`Deck. Set ${i + 1} of ${cards.length}.${S.settings.live ? ' Your current set also shows on the Lock Screen while you swim, even with the phone locked.' : ''}`);
}
function openDeck(cards, name) {
  const at = S.resume[name];
  S.sheet = null;
  if (at != null && at > 0 && at < cards.length) {
    ask('Pick up where you left off?', `You stopped at set ${at + 1} of ${cards.length}, ${cards[at].label}.`,
      [{label: 'Resume', bold: true, fn: () => startDeck(cards, name, at)}, {label: 'Start over', fn: () => { delete S.resume[name]; startDeck(cards, name, 0); }}]);
    return;
  }
  startDeck(cards, name, 0);
}
function deckView() {
  const d = S.deck, c = d.cards[d.i], n = d.cards.length;
  if (d.done) {
    const last = d.cards[n - 1];
    return `<div class="deck"><div class="top"><div><b>${esc(d.name)}</b><h2>Workout done</h2></div></div>`
      + `<div class="cardd"><div class="dbig">${fmt(last.totalDist, last.unit)}<small> ${last.unit}</small></div>`
      + `<div class="dl">${last.total} lengths · ${n} sets · ${esc(last.pool)} pool</div><div class="dl m">${last.end === 'Start' ? '← Ended at Start' : 'Ended at Far →'}</div></div>`
      + `<div class="dact"><button class="btn sec press" data-act="undoDone">Back to last set</button><button class="btn pri press" data-act="closeDeck">Close</button></div></div>`;
  }
  const prev = d.cards[d.i - 1], next = d.cards[d.i + 1];
  const name = c.label, detail = repDetail(c.r, c.k, c.start);
  const lane = `<div class="panel lane"><div class="head"><span class="t">${c.r > 1 ? 'Set ends' : 'Ends'} at ${c.end}</span><span class="n">${c.r > 1 ? `Rep 1 of ${c.r}` : ''}</span></div>${laneSVG({k: c.k, id: 'dl', reverse: c.start === 'Far', aria: `${c.k} lengths per rep. ${detail}. The set ends at ${c.end}`})}</div>`;
  return `<div class="deck"><div class="top"><div><b>Set ${d.i + 1} of ${n}</b><h2>${esc(name)}</h2></div><button class="x" data-act="endDeck" aria-label="End workout">✕</button></div>`
    + `<div class="cardd ${d.dir}" aria-live="polite"><div class="dbig">${c.r} × ${c.k} <small>${c.k === 1 ? 'length' : 'lengths'}</small></div>`
    + `<div class="dl">${fmtU(c.rep, c.unit)} each · ${restTxt(c.rest)}</div><div class="dl m">${c.end === 'Start' ? '← Set ends at Start' : 'Set ends at Far →'}</div>${lane}</div>`
    + `<div class="pn"><div>Before<b>${prev ? `${esc(prev.label)} ${prev.r} × ${fmt(prev.rep, prev.unit)}` : '—'}</b></div><div style="text-align:right">Next<b>${next ? `${esc(next.label)} ${next.r} × ${fmt(next.rep, next.unit)}` : 'Done'}</b></div></div>`
    + (d.i === 0 ? '<div class="livehint">Check the plan on dry land first.</div>' : '')
    + `<div class="dact"><button class="btn sec press" data-act="deckPrev" ${d.i ? '' : 'disabled'}>Previous set</button>`
    + `<button class="btn pri press" data-act="deckNext">${next ? 'Next set' : 'Done'}</button></div></div>`;
}
function deckStep(delta) {
  const d = S.deck;
  const n = d.cards.length;
  if (delta > 0 && d.i === n - 1) {
    const last = d.cards[n - 1];
    d.done = true; S.view = S.view === 'expanded' ? 'home' : S.view;
    delete S.resume[d.name];
    S.live = S.live ? {done: true, dist: last.totalDist, unit: last.unit, len: last.total, pool: last.pool} : null;
    stamp('DONE'); say('Workout done. The Lock Screen shows a summary for 15 minutes.');
    return;
  }
  d.i = Math.max(0, Math.min(n - 1, d.i + delta)); d.dir = delta > 0 ? 'slide' : 'fade';
  if (S.live) { S.live.i = d.i; S.live.roll = true; }
  S.laneAnim = 'dl';
  say(`Set ${d.i + 1} of ${n}, ${d.cards[d.i].label}.`);
}
function liveData() {
  const d = S.deck, c = d.cards[S.live.i], n = d.cards.length, next = d.cards[S.live.i + 1];
  const label = S.settings.hideNames ? `Set ${S.live.i + 1}` : c.label;
  return {c, n, next, label, setNo: S.live.i + 1};
}
function digits(no, n) { return `<span class="${S.live && S.live.roll && !reduce() ? 'roll' : ''}">${no}</span>/${n}`; }
function lockView() {
  const L = S.live && !S.live.done ? liveData() : null;
  let h = `<div class="sys lock" aria-label="Lock Screen"><div class="date">Saturday 21 December</div><div class="clock">9:41</div>`;
  if (S.live && S.live.done) {
    const t = document.body.classList.contains('darkla') ? 'dark' : 'light', D = S.live;
    h += `<div class="la ${t}" data-act="openFromLive" role="group" aria-label="${esc(`OddPool. Workout done. ${fmt(D.dist, D.unit)} ${D.unit}, ${D.len} lengths. Tap to see the summary.`)}">`
      + `<div class="h"><span>${ICON.goggles(t === 'light' ? '#101C34' : '#FFF8E8')} Workout done</span><span class="check">✓</span></div>`
      + `<div class="mid"><div class="lbig">${fmt(D.dist, D.unit)}<small> ${D.unit}</small></div></div>`
      + `<div class="l2">${D.len} lengths in a ${esc(D.pool)} pool</div>`
      + `<div class="l3"><span>Tap to see the summary. This clears in 15 minutes.</span></div></div>`;
  } else if (L) {
    const t = document.body.classList.contains('darkla') ? 'dark' : 'light';
    const each = `${L.c.k} ${L.c.k === 1 ? 'length' : 'lengths'} each · ${restTxt(L.c.rest)}`;
    h += `<div class="la ${t}" data-act="openFromLive" role="group" aria-label="${esc(`OddPool. Set ${L.setNo} of ${L.n}, ${L.label}. ${L.c.r} times ${fmt(L.c.rep, L.c.unit)} ${L.c.unit}. ${each}. Ends at ${L.c.end}. Tap to open Deck.`)}">`
      + `<div class="h"><span>${ICON.goggles(t === 'light' ? '#101C34' : '#FFF8E8')} ${esc(L.label)}</span><i>${L.c.before} of ${L.c.total} lengths done</i></div>`
      + `<div class="mid"><div class="lbig">${L.c.r} × ${fmt(L.c.rep, L.c.unit)}<small> ${L.c.unit}</small></div><button class="lbtn" data-act="liveNext">${L.next ? 'Next set' : 'Done'}</button></div>`
      + `<div class="l2">Set ${digits(L.setNo, L.n)} <span>· ${each}</span></div>`
      + `<div class="mini">${miniLane(L.c, t)}</div>`
      + `<div class="l3"><span>${L.next ? `Next: ${esc(S.settings.hideNames ? 'Set ' + (L.setNo + 1) : L.next.label)} ${L.next.r} × ${fmt(L.next.rep, L.next.unit)} ${L.next.unit}` : 'Last set'}</span><span>${L.c.end === 'Start' ? '← Ends at Start' : 'Ends at Far →'}</span></div></div>`;
  } else {
    h += `<div class="la light" style="cursor:default"><div class="h"><span>No Live Activity</span></div><div class="l3"><span>${S.settings.live ? 'Open a workout in Deck to see your set here.' : 'Turned off in Settings.'}</span></div></div>`;
  }
  return h + '<div class="tools"><span></span><span></span></div><div class="hb"></div></div>';
}
function miniLane(c, t) {
  const dark = t === 'island';
  const W = 331, H = 26, fill = dark ? 'rgba(86,223,244,.16)' : '#56DFF4', line = dark ? '#56DFF4' : '#101C34', wall = dark ? '#FFF8E8' : '#101C34';
  const xl = 20, xr = W - 24, y1 = 9, y2 = 18, r = (y2 - y1) / 2;
  let s = `<svg viewBox="0 0 ${W} ${H}" width="100%" aria-hidden="true"><rect x="1" y="1" width="${W - 2}" height="${H - 2}" rx="${dark ? 12 : 9}" fill="${fill}" ${dark ? '' : 'stroke="#101C34" stroke-width="2"'}/>`
    + `<rect x="8" y="5" width="4" height="${H - 10}" rx="2" fill="${wall}"/><rect x="${W - 12}" y="5" width="4" height="${H - 10}" rx="2" fill="${wall}"/>`;
  const ltr = c.start === 'Start';
  if (c.k % 2 === 0) {
    s += ltr ? `<path d="M${xl},${y1} H${xr} A${r},${r} 0 0 1 ${xr},${y2} H${xl + 10}" fill="none" stroke="${line}" stroke-width="2.2" stroke-linecap="round"/>`
      : `<path d="M${xr},${y1} H${xl} A${r},${r} 0 0 0 ${xl},${y2} H${xr - 10}" fill="none" stroke="${line}" stroke-width="2.2" stroke-linecap="round"/>`;
    s += `<use href="#flip-landing-${ltr ? 'left' : 'right'}" transform="translate(${ltr ? xl + 8 : xr - 8},${y2 - 1}) scale(.45)"/>`;
  } else {
    s += `<path d="M${xl},${(y1 + y2) / 2} H${xr - 10}" fill="none" stroke="${line}" stroke-width="2.2" stroke-linecap="round"/>`;
    s += `<use href="#flip-landing-${ltr ? 'right' : 'left'}" transform="translate(${ltr ? xr - 12 : xl + 12},${(y1 + y2) / 2 - 1}) scale(.45)"/>`;
  }
  return s + '</svg>';
}
function homeView() {
  let h = '<div class="sys home" aria-label="Home Screen"><div class="grid">';
  for (let i = 0; i < 20; i++) h += `<span class="${i === 5 ? 'op' : ''}"></span>`;
  h += '</div><div class="dock"></div>';
  if (S.live && S.live.done && S.device === 'island') {
    h += `<button class="island" data-act="openFromLive" aria-label="OddPool, workout done. Opens the summary."><span class="lead">${ICON.goggles('#56DFF4')}</span><span class="cam"></span><span>✓</span></button>`;
  } else if (S.live && S.device === 'island') {
    const L = liveData();
    if (S.view === 'expanded') {
      h += `<div class="island exp isx" role="group" aria-label="${esc(`OddPool expanded. Set ${L.setNo} of ${L.n}, ${L.label}`)}">`
        + `<div class="row1"><span>${ICON.goggles('#56DFF4')} ${esc(L.label)}<i>${L.c.lengths} lengths this set</i></span><span style="text-align:right"><i style="display:inline">Set</i> ${digits(L.setNo, L.n)}<i>${L.c.before} of ${L.c.total} lengths</i></span></div>`
        + `<div class="row2"><span class="ibig">${L.c.r} × ${fmt(L.c.rep, L.c.unit)}<small> ${L.c.unit}</small></span><button class="ibtn" data-act="liveNext">${L.next ? 'Next set' : 'Done'}</button></div>`
        + `<div class="row3"><span>${L.c.k} ${L.c.k === 1 ? 'length' : 'lengths'} each · ${restTxt(L.c.rest)}</span><b>${L.c.end === 'Start' ? '← Ends at Start' : 'Ends at Far →'}</b></div>`
        + `<div style="margin-top:4px">${miniLane(L.c, 'island')}</div></div>`;
      h += '<button class="sr" data-act="collapse">Close expanded view</button>';
    } else {
      h += `<button class="island" data-act="openFromLive" data-hold="1" aria-label="${esc(`OddPool, set ${L.setNo} of ${L.n}. Opens Deck. Touch and hold to expand.`)}">`
        + `<span class="lead">${ICON.goggles('#56DFF4')}</span><span class="cam"></span><span>${digits(L.setNo, L.n)}</span></button>`;
    }
  }
  return h + '</div>';
}

// ------------------------------------------------------------------ sheets + alerts
function sheetView() {
  const sh = S.sheet;
  if (!sh) return '';
  let body = '', title = '', done = '';
  if (sh.type === 'pool') {
    title = 'Pool length';
    body = POOLS.map(p => `<button class="opt" role="radio" aria-checked="${S.pool.id === p.id}" data-act="pickPool" data-id="${p.id}">${p.label}${S.pool.id === p.id ? ' <span class="check">✓</span>' : ''}</button>`).join('');
    const e = sh.err ? `<div class="err">${esc(sh.err)}</div>` : '';
    body += `<div class="pairs" style="align-items:flex-end"><label class="field"><span>Custom (metres, up to 2 decimals)</span><input id="customPool" inputmode="decimal" placeholder="17.5" value="${esc(S.customPool)}" ${sh.err ? 'aria-invalid="true"' : ''}>${e}</label>`
      + `<button class="btn press" data-act="customPool" style="height:48px;margin-bottom:12px">Use</button></div>`
      + '<p class="hint" style="margin:0">Changing the pool recomputes from your original sets.</p>';
  } else if (sh.type === 'row') {
    const r = sh.draft, v = validate(r);
    title = sh.i === -1 ? 'New set' : sh.i === 'quick' ? 'Edit set' : `Set ${sh.i + 1}`;
    done = `<button class="done" data-act="rowDone" ${v.ok ? '' : 'disabled aria-disabled="true"'}>Done</button>`;
    const f = (k, lab, mode, val) => `<label class="field"><span>${lab}</span><input data-f="${k}" inputmode="${mode}" value="${esc(val)}" ${v.e[k] ? `aria-invalid="true" aria-describedby="e-${k}"` : ''}>${v.e[k] ? `<div class="err" id="e-${k}">${esc(v.e[k])}</div>` : ''}</label>`;
    body = f('label', 'Stroke or label (optional)', 'text', r.label)
      + `<div class="pairs">${f('reps', 'Reps', 'numeric', r.reps)}${f('dist', 'Distance per rep', 'decimal', r.dist)}</div>`
      + `<div class="pairs"><label class="field"><span>Unit</span><select data-f="unit"><option value="m" ${r.unit === 'm' ? 'selected' : ''}>metres</option><option value="yd" ${r.unit === 'yd' ? 'selected' : ''}>yards</option></select></label>${f('rest', 'Rest (seconds)', 'numeric', r.rest)}</div>`;
    if (sh.i !== 'quick') {
      // app.md §04 "Expand a row for alternate choices": both results, tappable, inside the row's sheet.
      const pu = S.pool.unit, alt = k => {
        if (!v.ok) return '';
        const res = solve(v.R, v.D, poolTicks(), k, S.ret), on = (r.override || S.wmode) === k;
        const name = k === 'keep' ? 'Keep reps' : 'Match distance';
        const tail = res.delta ? signed(res.delta, fmtU(Math.abs(res.delta), pu)) : 'matches the plan';
        return `<button class="opt" role="radio" aria-checked="${on}" data-act="pickOverride" data-k="${k}"><span><b>${name}</b>${k === S.wmode ? ' <small>(workout setting)</small>' : ''}<br><small>${res.r} × ${fmt(res.rep, pu)} ${pu} · ${fmtU(res.actual, pu)} · ${tail}${res.fallback ? ' · Match can’t fit' : ''}</small></span>${on ? '<span class="check">✓</span>' : ''}</button>`;
      };
      body += v.ok ? `<div role="radiogroup" aria-label="Strategy for this set" style="margin:4px 0 8px"><div class="section" style="margin:6px 0;padding:8px 0 0">Strategy for this set</div>${alt('keep')}${alt('match')}</div>` : '';
      if (sh.i !== -1) body += `<div style="display:flex;gap:10px;flex-wrap:wrap"><button class="btn press" data-act="moveRow" data-d="-1" ${sh.i ? '' : 'disabled'}>Move up</button><button class="btn press" data-act="moveRow" data-d="1" ${sh.i < S.rows.length - 1 ? '' : 'disabled'}>Move down</button><button class="btn press" data-act="dupRow">Duplicate</button><button class="btn danger press" data-act="delRow" ${S.rows.length > 1 ? '' : 'disabled'}>Delete</button></div>`;
    }
  } else if (sh.type === 'settings') {
    title = 'Settings';
    const tg = (k, lab, note) => `<div class="toggleRow" style="margin:10px 0"><div><b id="st-${k}">${lab}</b><span>${note}</span></div><button class="sw" role="switch" aria-checked="${S.settings[k]}" aria-labelledby="st-${k}" data-act="setting" data-k="${k}"></button></div>`;
    body = tg('live', 'Show workout on Lock Screen', 'While Deck is open, your current set shows on the Lock Screen and in the Dynamic Island. Locking the phone or switching apps doesn’t end it; finishing or ending the workout does. It can also appear on a paired Apple Watch.')
      + tg('hideNames', 'Hide set names there', 'Shows "Set 2" instead of your label.')
      + tg('haptics', 'Haptics', 'One tap when you save or pin. Never while typing.')
      + `<div class="toggleRow" style="margin:10px 0"><div><b id="st-reduced">Reduced effects</b><span>Calmer lane and stamp animations. OddPool also follows Reduce Motion in iOS.</span></div><button class="sw" role="switch" aria-checked="${S.simReduce}" aria-labelledby="st-reduced" data-act="simReduce"></button></div>`
      + `<button class="opt" data-act="loadSample">Reset the sample</button><button class="opt" data-act="erase" style="color:#B3261E">Erase all data on this iPhone</button>`
      + '<p class="hint" style="margin:8px 0 0">No account. Nothing leaves your iPhone.</p>';
  } else if (sh.type === 'saved') {
    const x = S.saved.find(y => y.id === sh.id);
    title = 'Workout';
    const cards = cardsFrom(x.rows, x.mode, x.ret, x.pool);
    body = `<label class="field"><span>Name</span><input data-rename="${x.id}" value="${esc(x.name)}"></label>`
      + `<p style="font-weight:700;margin:6px 0">${x.pool.label} pool · ${x.mode === 'keep' ? 'Keep reps' : 'Match distance'} · ${fmtU(cards[cards.length - 1].totalDist, x.pool.unit)} · ${cards[0].total} lengths</p>`
      + cards.map((c, i) => `<div style="display:flex;justify-content:space-between;font-weight:700;font-size:15px;padding:6px 0;border-bottom:1px solid rgba(16,28,52,.1)"><span>${i + 1}. ${esc(c.label)} ${c.r} × ${fmt(c.rep, c.unit)} ${c.unit}</span><span>${c.end === 'Start' ? '← Start' : 'Far →'}</span></div>`).join('')
      + `<div style="display:flex;flex-direction:column;gap:10px;margin-top:14px"><button class="btn pri go press" data-act="deckSaved" data-id="${x.id}">Open in Deck</button>`
      + `<button class="btn press" data-act="pin" data-id="${x.id}" ${S.pinned === x.id ? 'disabled' : ''}>${S.pinned === x.id ? 'Pinned to widget' : 'Pin to widget'}</button>`
      + `<button class="btn press" data-act="dupSaved" data-id="${x.id}">Duplicate</button>`
      + `<button class="btn press" data-act="editSaved" data-id="${x.id}">Edit a copy</button>`
      + `<button class="btn press" data-act="share" data-id="${x.id}">Share image</button>`
      + `<button class="btn danger press" data-act="askDelete" data-id="${x.id}">Delete</button></div>`;
  } else if (sh.type === 'share') {
    title = 'Share';
    body = '<p style="font-weight:600;color:var(--sec);margin:0 0 8px">A picture of the workout. No pool name or notes unless you add them.</p>'
      + ['Messages', 'Mail', 'Save to Files', 'Copy', 'Print'].map(a => `<button class="opt" data-act="shareTo" data-k="${a}">${a}</button>`).join('')
      + '<p class="hint" style="margin:8px 0 0">There is no Save Image here: OddPool never asks for Photos access.</p>';
  } else if (sh.type === 'name') {
    title = 'Save workout';
    done = '<button class="done" data-act="saveNamed">Save</button>';
    body = `<label class="field"><span>Name</span><input id="wname" value="${esc(sh.name)}"></label>`;
  }
  return `<div class="scrim" data-act="scrim"><div class="sheet" role="dialog" aria-modal="true" aria-label="${esc(title)}"><div class="grab"></div>`
    + `<div class="bar"><button data-act="closeSheet">Cancel</button><h2>${esc(title)}</h2>${done || '<span style="width:56px"></span>'}</div>${body}</div></div>`;
}
function alertView() {
  const a = S.alert;
  if (!a) return '';
  return `<div class="alert" role="alertdialog" aria-modal="true" aria-label="${esc(a.title)}"><div class="box"><h2>${esc(a.title)}</h2><p>${esc(a.msg)}</p>`
    + a.buttons.map((b, i) => `<button class="${b.destructive ? 'destructive' : ''}" data-act="alertBtn" data-i="${i}" ${b.bold ? 'style="font-weight:900"' : ''}>${esc(b.label)}</button>`).join('') + '</div></div>';
}
function ask(title, msg, buttons) { S.alert = {title, msg, buttons}; }

// ------------------------------------------------------------------ render
function tabsView() {
  const t = (k, lab) => `<button data-act="tab" data-k="${k}" ${S.tab === k ? 'aria-current="page"' : ''}>${ICON[k]}<span>${lab}</span></button>`;
  return `<nav class="tabs" aria-label="Tabs">${t('convert', 'Convert')}${t('saved', 'Saved')}${t('pace', 'Pace')}</nav>`;
}
function render(focusSel) {
  const phone = $('phone');
  phone.classList.toggle('notch', S.device === 'notch');
  document.body.classList.toggle('rm', reduce());
  const inDeck = S.deck && S.view === 'app';
  const sys = S.view === 'lock' ? lockView() : (S.view === 'home' || S.view === 'expanded') ? homeView() : '';
  const statusLight = inDeck || S.view === 'lock';
  const screen = S.tab === 'convert' ? (S.mode === 'quick' ? quickView() : workoutView()) : S.tab === 'saved' ? savedView() : paceView();
  const old = phone.querySelector('.screen'), key = S.tab + S.mode;
  const keepScroll = old && phone.dataset.key === key ? old.scrollTop : 0;
  phone.dataset.key = key;
  phone.innerHTML = `<svg width="0" height="0" style="position:absolute" aria-hidden="true"><defs>${window.FLIP_DEFS}</defs></svg>`
    + `<div class="status ${statusLight ? 'light' : ''}"><span>9:41</span><span class="isl"></span><span class="bat"></span></div>`
    + `<div class="screen${S.tab === 'convert' && S.mode === 'workout' ? ' tall' : ''}" ${inDeck || S.view !== 'app' ? 'aria-hidden="true"' : ''}>${screen}</div>`
    + tabsView()
    + (S.deck ? deckView() : '') + sys + sheetView() + alertView()
    + `<div class="stamp" id="stamp" aria-hidden="true"><span class="check">✓</span>${esc(S.stampText)}</div>`
    + (S.toast && S.view === 'app' && !S.deck ? `<div class="toast" role="status"><span>${esc(S.toast.msg)}</span>${S.toast.act ? `<button data-act="${S.toast.act}">${esc(S.toast.label)}</button>` : ''}</div>` : '')
    + `<div class="sr" aria-live="polite" id="live">${esc(S.say || '')}</div>`;
  phone.querySelector('.screen').scrollTop = keepScroll;
  if (S.laneAnim) { const id = S.laneAnim; S.laneAnim = null; requestAnimationFrame(() => animateLane(id)); }
  S.rollNext = false; if (S.live) S.live.roll = false; if (S.deck) S.deck.dir = '';
  if (S.stampNow) { S.stampNow = false; const st = $('stamp'); requestAnimationFrame(() => { st.classList.add('show'); setTimeout(() => st.classList.remove('show'), reduce() ? 1600 : 1400); }); }
  const f = focusSel && phone.querySelector(focusSel) || (S.alert && phone.querySelector('.alert button')) || (S.sheet && !focusSel && phone.querySelector('.sheet input, .sheet .opt, .sheet button'));
  if (f) f.focus({preventScroll: true});
  syncNotes();
}
function say(msg) { S.say = msg; }
function stamp(text = 'SAVED') { S.stampNow = true; S.stampText = text; }
// app.md §04: confirm changed reps before pinning or exporting, with the rest change in seconds.
function changedRepsMsg(x) {
  const cards = cardsFrom(x.rows, x.mode, x.ret, x.pool);
  const lines = cards.map((c, i) => {
    const R = Number(x.rows[i].reps);
    if (c.r === R) return null;
    const dRest = (c.r - R) * c.rest;
    return `${c.label}: ${R} → ${c.r} reps${dRest ? ` (${signed(dRest, Math.abs(dRest) + ' s')} rest)` : ''}`;
  }).filter(Boolean);
  return lines.length ? `${lines.join(' · ')}. Rest per break stays as written.` : '';
}
function toast(msg, act, label) {
  S.toast = {msg, act, label};
  clearTimeout(S.toastT); S.toastT = setTimeout(() => { S.toast = null; render(); }, act ? 6000 : 3200);
}

// ------------------------------------------------------------------ actions
const A = {
  tab(el) { S.tab = el.dataset.k; S.sheet = null; },
  mode(el) {
    if (el.dataset.k === S.mode) return;
    if (el.dataset.k === 'workout' && S.rows.length === 1) S.rows = [quickAsRow()];
    S.mode = el.dataset.k;
  },
  settings() { S.sheet = {type: 'settings'}; },
  pool() { S.sheet = {type: 'pool'}; },
  pickPool(el) { S.pool = POOLS.find(p => p.id === el.dataset.id); S.sheet = null; S.savedQuick = false; say(`Pool ${S.pool.label}. Results recomputed from your sets.`); },
  customPool() {
    const v = $('customPool').value; S.customPool = v;
    const t = parseDist(v, 'm');
    if (t === null || t < 5 * U.m || t > 100 * U.m) { S.sheet.err = 'Pool must be 5 to 100 m, up to 2 decimals.'; return '#customPool'; }
    S.pool = {id: 'custom', label: `${fmt(t, 'm')} m`, ticks: t, unit: 'm'}; S.sheet = null; S.savedQuick = false;
  },
  editQuick() { S.sheet = {type: 'row', i: 'quick', draft: {...S.quick}}; },
  choose(el) {
    const first = !S.choice; S.choice = el.dataset.k; S.savedQuick = false;
    if (first) S.laneAnim = 'ql'; else S.rollNext = true;
    say(`${S.choice === 'keep' ? 'Keep reps' : 'Match distance'} selected.`);
  },
  ret() { S.ret = !S.ret; S.savedQuick = false; say(S.ret ? 'Return after each rep on. Only even lengths.' : 'Return after each rep off.'); },
  save() {
    const q = S.quick, choice = quickChoice();
    if (!choice) return;
    S.saved.unshift({id: S.nextId++, name: `${q.reps} × ${q.dist} ${q.unit} in ${S.pool.label}`, pool: S.pool, rows: [{...q, override: choice}], mode: choice, ret: S.ret});
    S.savedQuick = true; S.sample = false; stamp(); say('Saved. Find it in Saved.');
  },
  goSaved() { S.tab = 'saved'; S.toast = null; },
  addSet() {
    if (S.mode === 'quick') { S.rows = [quickAsRow()]; S.mode = 'workout'; }
    S.sheet = {type: 'row', i: -1, draft: {label: '', reps: '', dist: '', unit: S.settings.units, rest: '15', override: null}};
  },
  newRow() { A.addSet(); },
  editRow(el) { const i = Number(el.dataset.i); S.sheet = {type: 'row', i, draft: {...S.rows[i]}}; },
  rowDone() {
    const sh = S.sheet;
    if (!validate(sh.draft).ok) return;
    if (sh.i === 'quick') { S.quick = {...sh.draft}; S.choice = null; S.sample = false; S.savedQuick = false; }
    else if (sh.i === -1) S.rows.push({...sh.draft});
    else S.rows[sh.i] = {...sh.draft};
    S.sheet = null; S.touched = true;
  },
  moveRow(el) {
    const i = S.sheet.i, j = i + Number(el.dataset.d);
    [S.rows[i], S.rows[j]] = [S.rows[j], S.rows[i]]; S.sheet = null; S.touched = true; say(`Moved to position ${j + 1}. Walls updated.`);
  },
  dupRow() { S.rows.splice(S.sheet.i + 1, 0, {...S.rows[S.sheet.i]}); S.sheet = null; S.touched = true; say('Set duplicated.'); },
  delRow() {
    const i = S.sheet.i, gone = S.rows.splice(i, 1)[0]; S.sheet = null; S.touched = true;
    S.undo = {i, gone}; toast(`Deleted ${gone.label || 'set'}.`, 'undoRow', 'Undo');
  },
  undoRow() { if (S.undo) { S.rows.splice(S.undo.i, 0, S.undo.gone); S.undo = null; S.toast = null; } },
  demo() {
    replaceDraft(() => { S.rows = DEMO.map(r => ({...r})); S.wmode = 'match'; S.pool = POOLS[0]; }, 'Demo workout loaded.');
    say('Demo workout loaded. Match distance, 20 m pool.');
  },
  undoDraft() {
    if (!S.draftUndo) return;
    Object.assign(S, JSON.parse(S.draftUndo)); S.draftUndo = null; S.toast = null; say('Your earlier draft is back.');
  },
  pickOverride(el) { const k = el.dataset.k; S.sheet.draft.override = k === S.wmode ? null : k; },
  wmode(el) { S.wmode = el.dataset.k; },
  saveWorkout() { S.sheet = {type: 'name', name: 'My workout'}; },
  saveNamed() {
    const name = ($('wname').value || 'My workout').trim();
    S.saved.unshift({id: S.nextId++, name, pool: S.pool, rows: S.rows.map(r => ({...r})), mode: S.wmode, ret: S.ret});
    S.sheet = null; stamp(); say('Saved. Find it in Saved.');
  },
  deckWorkout() { openDeck(cardsFrom(S.rows, S.wmode, S.ret, S.pool), 'This workout'); },
  deckQuick() { const c = quickChoice(); openDeck(cardsFrom([{...S.quick, override: c}], c, S.ret, S.pool), `${S.quick.reps} × ${S.quick.dist} ${S.quick.unit}`); },
  openSaved(el) { S.sheet = {type: 'saved', id: Number(el.dataset.id)}; },
  deckSaved(el) { const x = S.saved.find(y => y.id === Number(el.dataset.id)); openDeck(cardsFrom(x.rows, x.mode, x.ret, x.pool), x.name); },
  pin(el) {
    const id = Number(el.dataset.id), cur = S.saved.find(x => x.id === S.pinned), x = S.saved.find(y => y.id === id);
    const doPin = () => { S.pinned = id; S.sheet = null; stamp('PINNED'); toast(`Pinned. Add the OddPool widget to see it.`); };
    const askReplace = () => cur ? ask(`Replace “${cur.name}”?`, `The widget will show “${x.name}” instead. “${cur.name}” stays in Saved.`,
      [{label: 'Replace', bold: true, fn: doPin}, {label: 'Cancel', fn: () => {}}]) : doPin();
    const msg = changedRepsMsg(x);
    if (msg) {
      ask('Pin with changed reps?', msg, [{label: 'Pin', bold: true, fn: askReplace}, {label: 'Cancel', fn: () => {}}]);
      return;
    }
    if (cur) ask(`Replace “${cur.name}”?`, `The widget will show “${x.name}” instead. “${cur.name}” stays in Saved.`,
      [{label: 'Replace', bold: true, fn: doPin}, {label: 'Cancel', fn: () => {}}]);
    else doPin();
  },
  editSaved(el) {
    const x = S.saved.find(y => y.id === Number(el.dataset.id));
    S.tab = 'convert'; S.sheet = null;
    replaceDraft(() => { S.rows = x.rows.map(r => ({...r})); S.wmode = x.mode; S.ret = x.ret; S.pool = x.pool; S.mode = 'workout'; },
      'Editing a copy. The saved one stays as it is.');
  },
  dupSaved(el) {
    const x = S.saved.find(y => y.id === Number(el.dataset.id)), name = `${x.name} 2`;
    S.saved.unshift({...x, id: S.nextId++, name, rows: x.rows.map(r => ({...r}))});
    S.sheet = null; toast(`Duplicated as “${name}”.`); say(`Duplicated as ${name}.`);
  },
  share(el) {
    const x = S.saved.find(y => y.id === Number(el.dataset.id)), msg = changedRepsMsg(x);
    if (msg) { ask('Share with changed reps?', msg, [{label: 'Share', bold: true, fn: () => { S.sheet = {type: 'share'}; }}, {label: 'Cancel', fn: () => {}}]); return; }
    S.sheet = {type: 'share'};
  },
  shareTo(el) { S.sheet = null; toast(`Shared with ${el.dataset.k}.`); },
  askDelete(el) {
    const id = Number(el.dataset.id), x = S.saved.find(y => y.id === id);
    ask(`Delete “${x.name}”?`, 'This cannot be undone.', [{label: 'Delete', destructive: true, fn: () => {
      S.saved = S.saved.filter(y => y.id !== id); if (S.pinned === id) S.pinned = null; S.sheet = null; say('Deleted.');
    }}, {label: 'Cancel', bold: true, fn: () => {}}]);
  },
  loadSample() {
    const keep = {saved: S.saved, pinned: S.pinned, nextId: S.nextId, settings: S.settings, device: S.device, simReduce: S.simReduce, resume: S.resume};
    const before = draftSnap(), dirty = S.touched;
    clearTimeout(S.toastT);
    S = {...fresh(), ...keep};
    if (dirty) { S.draftUndo = before; toast('Sample loaded. Your earlier draft was replaced.', 'undoDraft', 'Undo'); }
  },
  erase() {
    ask('Erase all data?', 'Saved workouts, pools and settings are removed from this iPhone. This cannot be undone.',
      [{label: 'Erase', destructive: true, fn: () => { const d = S.device; S = fresh(); S.saved = []; S.pinned = null; S.device = d; }}, {label: 'Cancel', bold: true, fn: () => {}}]);
  },
  setting(el) {
    const k = el.dataset.k; S.settings[k] = !S.settings[k];
    if (k === 'live' && !S.settings.live) { S.live = null; if (S.view !== 'app') S.view = 'app'; }
    if (k === 'live' && S.settings.live && S.deck && !S.deck.done) S.live = {i: S.deck.i};
  },
  closeSheet() { S.sheet = null; },
  scrim(el, ev) { if (ev.target === el) S.sheet = null; },
  alertBtn(el) { const b = S.alert.buttons[Number(el.dataset.i)]; S.alert = null; b.fn(); },
  deckNext() { deckStep(1); },
  deckPrev() { deckStep(-1); },
  endDeck() {
    ask('End workout?', 'Deck keeps your place if you open this workout again. The Lock Screen activity ends now.',
      [{label: 'End workout', destructive: true, fn: () => { S.resume[S.deck.name] = S.deck.i; S.deck = null; S.live = null; S.view = 'app'; }}, {label: 'Keep going', bold: true, fn: () => {}}]);
  },
  undoDone() {
    const d = S.deck, n = d.cards.length;
    d.done = false; d.i = n - 1; d.dir = 'fade';
    if (S.settings.live) S.live = {i: d.i};
    say(`Back on set ${n} of ${n}. The Lock Screen shows it again.`);
  },
  closeDeck() { S.deck = null; if (S.live && !S.live.done) S.live = null; S.view = 'app'; },
  liveNext(el, ev) { ev.stopPropagation(); deckStep(1); if (S.deck && S.deck.done) S.view = S.view === 'lock' ? 'lock' : 'home'; },
  openFromLive(el, ev) {
    if (S.holdFired) { S.holdFired = false; return; }
    S.view = 'app'; if (S.live && S.live.done) { S.live = null; say('Workout summary.'); return; }
    say(`Opened Deck at set ${S.deck.i + 1}.`);
  },
  collapse() { S.view = 'home'; },
  // notes panel
  simLock() { S.view = 'lock'; },
  simHome() { S.view = 'home'; },
  simHold() { if (S.live && !S.live.done && S.device === 'island') S.view = 'expanded'; },
  simApp() { S.view = 'app'; },
  simDevice(el) { S.device = el.dataset.k; if (S.view === 'expanded') S.view = 'home'; },
  simReduce() { S.simReduce = !S.simReduce; },
  simDark() { document.body.classList.toggle('darkla'); },
  reset() { const d = S.device; S = fresh(); S.device = d; },
};

function onClick(ev) {
  const el = ev.target.closest('[data-act]');
  if (!el || el.disabled) return;
  const fn = A[el.dataset.act];
  if (!fn) return;
  const focus = fn(el, ev);
  render(typeof focus === 'string' ? focus : null);
}
function onInput(ev) {
  const el = ev.target;
  if (el.dataset.f && S.sheet && S.sheet.draft) {
    S.sheet.draft[el.dataset.f] = el.value === '' && el.dataset.f === 'override' ? null : el.value;
    const pos = el.selectionStart, sel = `[data-f="${el.dataset.f}"]`;
    render(sel);
    const n = $('phone').querySelector(sel); if (n && n.setSelectionRange && pos != null) try { n.setSelectionRange(pos, pos); } catch (e) { /* select */ }
  } else if (el.dataset.pace) {
    S.pace[el.dataset.pace] = el.value;
    const pos = el.selectionStart, sel = `[data-pace="${el.dataset.pace}"]`;
    render(sel); const n = $('phone').querySelector(sel); if (n) n.setSelectionRange(pos, pos);
  } else if (el.dataset.rename) {
    const x = S.saved.find(y => y.id === Number(el.dataset.rename)); x.name = el.value;
  } else if (el.id === 'customPool') S.customPool = el.value;
}
let holdT = null;
function onDown(ev) {
  const el = ev.target.closest('[data-hold]');
  if (!el) return;
  holdT = setTimeout(() => { S.holdFired = true; A.simHold(); render(); }, 500);
}
function onUp() { clearTimeout(holdT); }
function onKey(ev) {
  if (ev.key !== 'Escape') return;
  if (S.alert) { S.alert = null; } else if (S.sheet) { S.sheet = null; } else if (S.view !== 'app') { S.view = 'app'; } else return;
  render();
}
function syncNotes() {
  const live = !!S.live;
  if ($('simHold')) $('simHold').disabled = !(live && !S.live.done && S.device === 'island');
  if ($('simApp')) $('simApp').disabled = S.view === 'app';
  document.querySelectorAll('[data-act="simDevice"]').forEach(b => b.setAttribute('aria-pressed', String(b.dataset.k === S.device)));
  if ($('simReduceBtn')) $('simReduceBtn').setAttribute('aria-pressed', String(S.simReduce));
  if ($('liveState')) $('liveState').textContent = live ? (S.live.done ? 'Done · summary clears in 15 minutes' : `Running · set ${S.live.i + 1} of ${S.deck.cards.length}`) : (S.settings.live ? 'Not running. Open a workout in Deck.' : 'Off in Settings');
  if ($('selfTest')) $('selfTest').textContent = selfTest() ? 'Fixtures pass' : 'Fixture check failed';
}

S = fresh();
document.addEventListener('click', onClick);
document.addEventListener('input', onInput);
document.addEventListener('change', onInput);
document.addEventListener('pointerdown', onDown);
document.addEventListener('pointerup', onUp);
document.addEventListener('keydown', onKey);
mq.addEventListener('change', () => render());
render();
})();
