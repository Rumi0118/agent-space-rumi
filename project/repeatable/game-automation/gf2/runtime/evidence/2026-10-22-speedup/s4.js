// S1: per-step time attribution for GF2 complete runs. Read-only.
const hhmm = s => { s %= 86400; return String(Math.floor(s / 3600)).padStart(2, "0") + ":" + String(Math.floor(s % 3600 / 60)).padStart(2, "0"); };
const fs = require('fs');
const path = require('path');
const NAS = '//192.168.14.14/OldData/00 Old Game Log/Record';
const LOC = 'D:/Dropbox/ImageShare/Dropbox/Game/Ankulua/0AutoLog';
const files = [];
for (const f of fs.readdirSync(NAS).filter(f => /^GF2_\d{4}-\d\d-\d\d_Log\.txt$/.test(f)).sort()) files.push([f, path.join(NAS, f)]);
for (const f of fs.readdirSync(LOC).filter(f => /^GF2_\d{4}-\d\d-\d\d_Log\.txt$/.test(f)).sort()) {
  if (!files.find(x => x[0] === f)) files.push([f, path.join(LOC, f)]);
}
const tre = /^(\d\d):(\d\d):(\d\d)_(.*)$/;
function prefix(t) {
  if (t.startsWith('[')) return t.slice(0, t.indexOf(']') + 1);
  if (/^[A-Za-z]:\\/.test(t)) return '(path-line)';
  const i = t.indexOf('_');
  return i < 0 ? t.slice(0, 20) : t.slice(0, i);
}
const runs = [];
const excluded = [];
for (const [name, p] of files) {
  const raw = fs.readFileSync(p, 'utf8').split(/\r?\n/);
  const ents = [];
  for (const l of raw) {
    const m = tre.exec(l);
    if (m) ents.push({ s: +m[1] * 3600 + +m[2] * 60 + +m[3], t: m[4], l });
  }
  ents.reverse(); // chronological
  let cur = null;
  let day = 0, last = null;
  for (const e of ents) {
    if (last !== null && e.s + day * 86400 < last - 3600) day++; // midnight wrap guard
    e.abs = e.s + day * 86400;
    last = e.abs;
    if (/^GF2_Start/.test(e.t)) {
      if (cur) excluded.push([name, 'Start without End before next Start', cur.start]);
      cur = { file: name, start: e.abs, ents: [e] };
      continue;
    }
    if (cur) {
      cur.ents.push(e);
      if (/^GF2_End/.test(e.t)) { cur.end = e.abs; runs.push(cur); cur = null; }
    }
  }
  if (cur) excluded.push([name, 'Start without End (file end)', cur.start]);
}
// S4: (A) BackTitle passes per context function, (B) true appear latency of 1753837175128, (C) Market-Week-free pre-context
const DNAS = NAS + '/Detail', DLOC = LOC + '/Detail';
function det(file) { for (const p of [path.join(DNAS, file), path.join(DLOC, file)]) { try { return fs.readFileSync(p, 'utf8').split(/\r?\n/); } catch (e) {} } return null; }
const passByFn = {}, lat = [], latNF = [], preMarket = [];
let used = 0;
for (const r of runs) {
  const raw = det(r.file); if (!raw) continue; used++;
  const base = Math.floor(r.start / 86400) * 86400;
  const d = []; for (const l of raw) { const m = tre.exec(l); if (m) d.push({ s: +m[1] * 3600 + +m[2] * 60 + +m[3] + base, t: m[4] }); }
  d.reverse();
  const w = d.filter(e => e.s >= r.start && e.s <= r.end);
  const mainNamed = r.ents.filter(e => /^[A-Za-z]+_/.test(e.t) && !e.t.startsWith('['));
  const ctxAt = t => { let c = '(start)'; for (const e of mainNamed) { if (e.abs <= t) c = e.t.split('_')[0]; else break; } return c; };
  for (let i = 0; i < w.length; i++) {
    if (/^OpenRemote already open/.test(w[i].t)) {
      const c = ctxAt(w[i].s); const o = passByFn[c] = passByFn[c] || { n: 0, runs: new Set() }; o.n++; o.runs.add(r.start);
    }
    // (B) latency: prev line is LoginCheck 3rd probe Not Found, this is the GetRewardClick first probe
    if (i > 0 && w[i].t.indexOf('1753837175128.png') > 0 && w[i].t.indexOf('[exist]') > 0 && w[i - 1].t.indexOf('1753836972243.png') > 0) {
      const g = w[i].s - w[i - 1].s; (w[i].t.indexOf('Not Found') > 0 ? latNF : lat).push(g);
    }
  }
  // (C) passes between 'unknown stage' after Market_Week free and 'unknown after recover'
  const mw = r.ents.find(e => e.t === 'Market_Week free');
  if (mw) {
    const a = w.findIndex(e => e.s >= mw.abs && e.t === 'unknown stage');
    const b = a < 0 ? -1 : w.findIndex((e, j) => j > a && /^unknown after recover|^current stage/.test(e.t));
    if (a >= 0 && b > a) {
      const seg = w.slice(a, b); const prevMain = r.ents.filter(e => e.abs < mw.abs && /^[A-Za-z]+_/.test(e.t)).pop();
      preMarket.push({ run: r.file.slice(4, 14) + ' ' + hhmm(r.start), passes: seg.filter(e => /^OpenRemote already open/.test(e.t)).length, secs: w[b].s - w[a].s, prev: prevMain ? prevMain.t.slice(0, 40) : '' });
    }
  }
}
const q = (a, p) => { if (!a.length) return '-'; a = a.slice().sort((x, y) => x - y); return a[Math.min(a.length - 1, Math.floor(p * a.length))]; };
const o = ['detail runs=' + used, '', '(A) OpenRemote-already-open (= EnterGame call inside BackTitle pass) by main-log context', 'fn\ttotal\truns\tper_run_mean'];
for (const k of Object.keys(passByFn).sort((a, b) => passByFn[b].n - passByFn[a].n)) o.push([k, passByFn[k].n, passByFn[k].runs.size, (passByFn[k].n / used).toFixed(2)].join('\t'));
o.push('', '(B) 1753837175128 probe latency, only when prev line = 1753836972243 probe (gap = this probe alone)', 'Found n=' + lat.length + ' p50=' + q(lat, .5) + ' p90=' + q(lat, .9) + ' p99=' + q(lat, .99) + ' max=' + q(lat, 1) + ' ; values: ' + lat.slice().sort((a, b) => a - b).join(','), 'NotFound n=' + latNF.length + ' p50=' + q(latNF, .5) + ' p90=' + q(latNF, .9) + ' min=' + q(latNF, 0));
o.push('', '(C) Market Week free: BackTitle passes in recover', 'run\tpasses\tsecs\tprev main line');
for (const p of preMarket) o.push([p.run, p.passes, p.secs, p.prev].join('\t'));
const dist = {}; preMarket.forEach(p => dist[p.passes] = (dist[p.passes] || 0) + 1); o.push('passes distribution: ' + JSON.stringify(dist));
fs.writeFileSync('s4-result.txt', o.join('\n') + '\n'); console.log(o.join('\n'));
