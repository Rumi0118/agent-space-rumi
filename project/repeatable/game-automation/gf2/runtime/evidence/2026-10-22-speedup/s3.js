// S1: per-step time attribution for GF2 complete runs. Read-only.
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
// S3: Detail logs. Per template: count, found/notfound, seconds spent until next detail line. Per-run GetRewardClick-first-probe count = BackTitle/GetRewardClick passes.
const DNAS = NAS + '/Detail', DLOC = LOC + '/Detail';
function readDetail(file) {
  for (const p of [path.join(DNAS, file), path.join(DLOC, file)]) { try { return fs.readFileSync(p, 'utf8').split(/\r?\n/); } catch (e) {} }
  return null;
}
const cache = {};
const tpl = {}; let usedRuns = 0, skippedRuns = 0; const passCounts = [];
const picRe = /^\[pic_click\]\[(\w+)\] (Found|Not Found): (?:P\()?(?:[^ ]*[\/])?([0-9]+(?:-1)?\.(?:png|pn))/;
for (const r of runs) {
  const f = r.file; if (!(f in cache)) { const raw = readDetail(f); cache[f] = raw; }
  const raw = cache[f]; if (!raw) { skippedRuns++; continue; }
  const ents = []; for (const l of raw) { const m = tre.exec(l); if (m) ents.push({ s: +m[1] * 3600 + +m[2] * 60 + +m[3], t: m[4] }); }
  ents.reverse();
  const base = Math.floor(r.start / 86400) * 86400;
  const win = ents.filter(e => e.s + base >= r.start && e.s + base <= r.end);
  if (win.length < 5) { skippedRuns++; continue; }
  usedRuns++;
  let pass = 0;
  for (let i = 0; i < win.length; i++) {
    const m = picRe.exec(win[i].t); if (!m) continue;
    const dt = i > 0 ? win[i].s - win[i - 1].s : 0;
    const k = m[3].replace(/.pn$/, '.png') + ' ' + m[1];
    const o = tpl[k] = tpl[k] || { f: 0, nf: 0, sec: 0, runs: new Set() };
    if (m[2] === 'Found') o.f++; else o.nf++;
    o.sec += Math.max(0, dt); o.runs.add(r.start);
    if (m[3] === '1753837175128.png') pass++;
  }
  passCounts.push(pass);
}
const rows = Object.keys(tpl).map(k => [k, tpl[k].f, tpl[k].nf, tpl[k].sec / usedRuns]).sort((a, b) => b[3] - a[3]).slice(0, 30);
const o = ['runs with detail=' + usedRuns + ' skipped=' + skippedRuns, 'GetRewardClick-first-probe (1753837175128.png) per run: mean=' + (passCounts.reduce((a, b) => a + b, 0) / passCounts.length).toFixed(1) + ' min=' + Math.min(...passCounts) + ' max=' + Math.max(...passCounts),
  'template+method\tFound\tNotFound\tsec_before_line_per_run'];
for (const r of rows) o.push([r[0], r[1], r[2], r[3].toFixed(1)].join('\t'));
fs.writeFileSync('s3-result.txt', o.join('\n') + '\n'); console.log(o.join('\n'));
// BackTitle-iteration templates (from GF2.py L187-215 + EnterGame/LoginCheck/GetRewardClick/FinishMission it calls)
const BT = ['1758791257304','1763977167769','1753837251289','1753847651417','1764217243900','1753837333869','1753947942083','1755150371864','1753837222969','1753839090102','1766018300684','1753838850004','1753836949990','1753836960206','1753836972243','1753837175128','1753840890885','1754361946024','1765280699141','1780297936792','1753932378459-1'];
let btSec = 0, btN = 0; const per = [];
for (const k of Object.keys(tpl)) { if (!k.endsWith(' exist')) continue; const id = k.split(' ')[0].replace('.png', ''); if (BT.includes(id)) { btSec += tpl[k].sec; btN += tpl[k].f + tpl[k].nf; } }
const l = ['', 'BackTitle-family exist probes: total seconds-since-previous-line per run = ' + (btSec / usedRuns / 60).toFixed(1) + ' min; probes per run = ' + (btN / usedRuns).toFixed(0)];
fs.appendFileSync('s3-result.txt', l.join('\n') + '\n'); console.log(l.join('\n'));
