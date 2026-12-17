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
const hhmm = s => { s %= 86400; return String(Math.floor(s / 3600)).padStart(2, '0') + ':' + String(Math.floor(s % 3600 / 60)).padStart(2, '0'); };
const agg = {};
const out = [];
out.push('run\tstart\tend\tminutes');
for (const r of runs) {
  const per = {};
  for (let i = 0; i < r.ents.length - 1; i++) {
    const dt = r.ents[i + 1].abs - r.ents[i].abs;
    const k = prefix(r.ents[i].t);
    per[k] = (per[k] || 0) + dt;
  }
  r.per = per; r.dur = (r.end - r.start) / 60;
  out.push([r.file.replace('_Log.txt', ''), hhmm(r.start), hhmm(r.end), r.dur.toFixed(1)].join('\t'));
  for (const k in per) { (agg[k] = agg[k] || []).push(per[k] / 60); }
}
const durs = runs.map(r => r.dur);
out.push('');
out.push('complete runs=' + runs.length + ' excluded=' + excluded.length);
for (const e of excluded) out.push('EXCLUDED ' + e[0] + ' ' + e[1] + ' start=' + hhmm(e[2]));
out.push('dur mean=' + (durs.reduce((a, b) => a + b, 0) / durs.length).toFixed(1) + ' min=' + Math.min(...durs).toFixed(1) + ' max=' + Math.max(...durs).toFixed(1));
out.push('');
out.push('step\tmean_per_run(over all ' + runs.length + ')\tn_runs\tmin\tmax');
const rows = Object.keys(agg).map(k => {
  const a = agg[k]; const sum = a.reduce((x, y) => x + y, 0);
  return [k, sum / runs.length, a.length, Math.min(...a), Math.max(...a)];
}).sort((a, b) => b[1] - a[1]);
for (const r of rows.slice(0, 25)) out.push([r[0], r[1].toFixed(1), r[2], r[3].toFixed(1), r[4].toFixed(1)].join('\t'));
fs.writeFileSync('s1-result.txt', out.join('\n') + '\n');
console.log(out.join('\n'));

// ---- finer: key = normalized full line text (digits->#, first 48 chars)
const agg2 = {};
for (const r of runs) {
  const per = {};
  for (let i = 0; i < r.ents.length - 1; i++) {
    const dt = r.ents[i + 1].abs - r.ents[i].abs;
    let k = r.ents[i].t.replace(/\d+/g, '#').slice(0, 48);
    if (/^[A-Za-z]:\\/.test(r.ents[i].t)) k = '(path-line)';
    per[k] = (per[k] || 0) + dt;
  }
  for (const k in per) (agg2[k] = agg2[k] || []).push(per[k] / 60);
}
const rows2 = Object.keys(agg2).map(k => { const a = agg2[k]; const sum = a.reduce((x, y) => x + y, 0); return [k, sum / runs.length, a.length, Math.min(...a), Math.max(...a)]; }).sort((a, b) => b[1] - a[1]);
const o2 = ['line\tmean_per_run\tn_runs\tmin\tmax'];
for (const r of rows2.slice(0, 40)) o2.push([r[0], r[1].toFixed(2), r[2], r[3].toFixed(1), r[4].toFixed(1)].join('\t'));
fs.writeFileSync('s1-lines.txt', o2.join('\n') + '\n');
console.log('\n' + o2.join('\n'));
