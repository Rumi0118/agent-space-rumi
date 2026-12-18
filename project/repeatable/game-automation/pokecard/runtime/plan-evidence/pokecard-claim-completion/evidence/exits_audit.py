# -*- coding: utf-8 -*-
# exits_audit.py -- plan pokecard-claim-completion, O2 raw stage (E0, read-only).
# Reads the FROZEN baseline copy of PokeCard.py (evidence/baseline/PokeCard.py), records function ranges, and runs the
# frozen grep patterns G1..G8 (Contract O2 scope) over those ranges. Output: baseline/func_ranges.txt, exits_raw.txt
import re, io, os, sys, hashlib, collections

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(HERE, 'baseline', 'PokeCard.py')
EXPECT_SHA = 'A14498D7B4F8B1CB18EBAE7D1268CBADA30FFA6327C77EBBFB374E0C6C723376'
TARGETS = ['daily_get', 'daily_reward', 'daily_reward_v2', 'mail_receive', 'handle_daily_get', 'handle_daily_reward', 'handle_mail_receive']
G = collections.OrderedDict([
    ('G1', r'return True'),
    ('G2', r'write_log\(.*(done|complete)'),
    ('G3', r'_claimed"?\]?\s*=\s*True'),
    ('G4', r'\["status"\]\s*=\s*STATUS_'),
    ('G5', r'daily_reward_v2\('),
    ('G6', r'"check"\s*:\s*lambda'),
    ('G7', r'\breturn\b'),
    ('G8', r'final_ok\s*=\s*True'),
])

data = open(SRC, 'rb').read()
sha = hashlib.sha256(data).hexdigest().upper()
text = data.decode('utf-8')
lines = text.split('\n')
if lines and lines[-1] == '':
    lines.pop()
lines = [l.rstrip('\r') for l in lines]
out = []
out.append('PokeCard.py (baseline copy) sha256=%s expected=%s match=%s lines=%d' % (sha, EXPECT_SHA, sha == EXPECT_SHA, len(lines)))


def indent(s):
    return len(s) - len(s.lstrip(' '))

defs = []  # (lineno, indent, name)
for i, l in enumerate(lines, 1):
    m = re.match(r'^(\s*)def (\w+)\(', l)
    if m:
        defs.append((i, len(m.group(1)), m.group(2)))


def end_of(idx):
    ln, ind, name = defs[idx]
    j = ln  # 1-based line number of def; scan following lines
    last_code = ln
    for k in range(ln + 1, len(lines) + 1):
        s = lines[k - 1]
        if s.strip() == '':
            continue
        if indent(s) <= ind and not s.lstrip().startswith(('#',)):
            break
        if indent(s) <= ind and s.lstrip().startswith('#'):
            # comment at same/lower indent: top-level comment ends the function body for our purpose
            break
        last_code = k
    return last_code

ranges = []  # (start, end, name, indent)
for idx, (ln, ind, name) in enumerate(defs):
    ranges.append((ln, end_of(idx), name, ind))

out.append('')
out.append('## function ranges (start-end inclusive, 1-based; end = last non-blank line of the body)')
sel_top = {}
for (s, e, n, ind) in ranges:
    if ind == 0 and n in TARGETS:
        sel_top[n] = (s, e)
        out.append('top  %-22s %d-%d' % (n, s, e))
nested = []
for (s, e, n, ind) in ranges:
    if ind > 0:
        for tn, (ts, te) in sel_top.items():
            if ts < s <= te:
                nested.append((tn, n, s, e))
                out.append('nest %-22s %d-%d  (inside %s)' % (n, s, e, tn))
open(os.path.join(HERE, 'baseline', 'func_ranges.txt'), 'w', encoding='utf-8').write('\n'.join(out) + '\n')

# innermost function lookup
def owner(ln):
    best = None
    for (s, e, n, ind) in ranges:
        if s <= ln <= e and n in TARGETS + [x[1] for x in nested]:
            if best is None or s > best[0]:
                best = (s, e, n)
    return best[2] if best else None

def top_owner(ln):
    for tn, (ts, te) in sel_top.items():
        if ts <= ln <= te:
            return tn
    return None

in_range = [ln for ln in range(1, len(lines) + 1) if top_owner(ln)]
res = collections.OrderedDict()
raw = []
raw.append('# exits_raw: frozen patterns applied (python re, equivalent to ripgrep default regex for these patterns) to lines inside the function ranges above')
for g, pat in G.items():
    rx = re.compile(pat)
    hits = [ln for ln in in_range if rx.search(lines[ln - 1])]
    raw.append('')
    raw.append('## %s  pattern: %s   hits=%d' % (g, pat, len(hits)))
    for ln in hits:
        raw.append('%d:%s' % (ln, lines[ln - 1]))
        res.setdefault(ln, []).append(g)
raw.append('')
raw.append('## unique lines (G1-G8 union) = %d' % len(res))
raw.append('line\tinnermost_function\ttop_function\tG-ids\ttext')
for ln in sorted(res):
    raw.append('%d\t%s\t%s\t%s\t%s' % (ln, owner(ln), top_owner(ln), '+'.join(res[ln]), lines[ln - 1].strip()))
open(os.path.join(HERE, 'exits_raw.txt'), 'w', encoding='utf-8').write('\n'.join(raw) + '\n')
print('\n'.join(out))
print('unique lines', len(res))
print('per-G hits', {g: sum(1 for ln in res if g in res[ln]) for g in G})
