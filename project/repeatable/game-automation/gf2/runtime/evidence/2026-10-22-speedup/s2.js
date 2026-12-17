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
// S2: re-attribute generic lines to the nearest previous named (Function_text) line.
const fnRe = /^([A-Za-z]+)_/;
const generic = t => t.startsWith('[') || /^[A-Za-z]:\\/.test(t) || /^(unknown stage|Button found|number |NumberOCR|detect |OpenRemote)/.test(t) || !fnRe.test(t);
const aggF = {}, aggG = {}, aggGctx = {};
for (const r of runs) {
  const perF = {}, perG = {}; let cur = '(before-first)'; let curTag = '';
  for (let i = 0; i < r.ents.length - 1; i++) {
    const t = r.ents[i].t, dt = r.ents[i + 1].abs - r.ents[i].abs;
    if (!generic(t)) { cur = fnRe.exec(t)[1]; curTag = t.slice(0, 60); }
    perF[cur] = (perF[cur] || 0) + dt;
    if (/^unknown stage/.test(t) || /^Button found/.test(t)) {
      const k = (t.startsWith('unk') ? 'unknown stage' : 'Button found') + ' <= ' + curTag.replace(/\d+/g, '#');
      perG[k] = (perG[k] || 0) + dt;
    }
  }
  for (const k in perF) (aggF[k] = aggF[k] || []).push(perF[k] / 60);
  for (const k in perG) (aggG[k] = aggG[k] || []).push(perG[k] / 60);
}
const fmt = (agg, top) => Object.keys(agg).map(k => { const a = agg[k]; return [k, a.reduce((x, y) => x + y, 0) / runs.length, a.length, Math.min(...a), Math.max(...a)]; }).sort((a, b) => b[1] - a[1]).slice(0, top).map(r => [r[0], r[1].toFixed(2), r[2], r[3].toFixed(1), r[4].toFixed(1)].join('\t'));
const o = ['== by function, generic lines inherited from previous named line (mean min/run over ' + runs.length + ')', 'fn\tmean\tn\tmin\tmax', ...fmt(aggF, 25), '', '== generic lines (unknown stage / Button found) by context', 'ctx\tmean\tn\tmin\tmax', ...fmt(aggG, 20)];
fs.writeFileSync('s2-result.txt', o.join('\n') + '\n'); console.log(o.join('\n'));
