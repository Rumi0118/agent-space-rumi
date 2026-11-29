#!/usr/bin/env python
# check-evidence.py <item.md>
# Asserts the "current-state acceptance" section of the item. Pure ASCII;
# CJK strings are built from code points.
import re
import sys


def u(*cps):
    return ''.join(chr(c) for c in cps)


# headings / labels (CJK built from code points)
H = '## ' + u(0x73FE, 0x6CC1, 0x9A57, 0x6536)            # current-state acceptance
COLON = u(0xFF1A)
L_SGB = 'synology-git-backend' + COLON
L_SAS = 'synology-agent-script' + COLON
L_GF = 'git-fix' + COLON
L_REF = [u(0x5C0D, 0x7167) + x + COLON for x in (
    u(0x76EE, 0x6A19),                                   # goal
    u(0x6838, 0x5FC3, 0x904B, 0x4F5C, 0x6587, 0x4EF6),   # core docs
    u(0x9644, 0x5E36, 0x898F, 0x5247),                   # attached rules
    u(0x505A, 0x6CD5))]                                  # method
L_GAP = u(0x7F3A, 0x53E3) + COLON                        # gap

with open(sys.argv[1], 'rb') as f:
    text = f.read().decode('utf-8', errors='replace')
lines = text.split('\n')
fails = []
idx = [i for i, l in enumerate(lines) if l.strip() == H]
if not idx:
    print('FAIL heading missing')
    sys.exit(1)
sec = []
for l in lines[idx[0] + 1:]:
    if l.startswith('## '):
        break
    sec.append(re.sub(r'^[-*]\s+', '', l.strip()))


def find(prefix):
    for l in sec:
        if l.startswith(prefix):
            return l
    return None


for p in (L_SGB, L_SAS, L_GF):
    l = find(p)
    ok = bool(l) and re.search(r'v\d+\.\d+\.\d+', l) and re.search(r'\b[0-9a-f]{7,}\b', l)
    print(('OK   ' if ok else 'FAIL ') + 'version+commit line ' + p.encode('ascii', 'replace').decode())
    if not ok:
        fails.append(p)
for p in L_REF + [L_GAP]:
    ok = find(p) is not None
    print(('OK   ' if ok else 'FAIL ') + 'line present ' + p.encode('ascii', 'replace').decode())
    if not ok:
        fails.append(p)
if fails:
    print('CHECK-EVIDENCE FAIL %d' % len(fails))
    sys.exit(1)
print('CHECK-EVIDENCE OK')
