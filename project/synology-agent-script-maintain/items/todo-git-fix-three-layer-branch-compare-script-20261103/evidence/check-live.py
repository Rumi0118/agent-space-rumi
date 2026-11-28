#!/usr/bin/env python
# check-live.py <item.md>
# Asserts the recorded live git-sync-branches runs for agent-knowledge and agent-workspace. Pure ASCII.
import re
import sys

with open(sys.argv[1], 'rb') as f:
    text = f.read().decode('utf-8', errors='replace')
fails = []
for label in ('live-agent-knowledge', 'live-agent-workspace'):
    blocks = re.split(r'(?m)^Label: ', text)
    hit = [b for b in blocks if b.startswith(label + '\n') or b.startswith(label + ' ')]
    if not hit:
        print('FAIL ' + label + ' block missing')
        fails.append(label)
        continue
    b = re.split(r'(?m)^## ', hit[-1])[0]
    ok_exit = re.search(r'(?m)^exit=0\s*$', b) is not None
    ok_m = re.search(r'"missing_count"\s*:\s*0\b', b) is not None
    ok_x = re.search(r'"mismatch_count"\s*:\s*0\b', b) is not None
    for nm, ok in (('exit=0', ok_exit), ('missing_count 0', ok_m), ('mismatch_count 0', ok_x)):
        print(('OK   ' if ok else 'FAIL ') + label + ' ' + nm)
        if not ok:
            fails.append(label + ' ' + nm)
if fails:
    print('CHECK-LIVE FAIL %d' % len(fails))
    sys.exit(1)
print('CHECK-LIVE OK')
