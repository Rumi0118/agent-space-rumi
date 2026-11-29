#!/usr/bin/env python
# check-docs.py <agent-space-rumi root>
# Asserts the delivered three-layer branch compare state in docs and scripts. Pure ASCII.
import re
import sys

root = sys.argv[1].rstrip('/\\')
fails = []


def rd(rel):
    with open(root + '/' + rel, 'rb') as f:
        return f.read().decode('utf-8', errors='replace')


def need(label, cond, msg):
    print(('OK   ' if cond else 'FAIL ') + label + ' ' + msg)
    if not cond:
        fails.append(label + ' ' + msg)


# sgb-docs
sgb = rd('skill/synology-git-backend/synology-git-backend.ps1')
vs = [x for x in re.findall(r"\[ValidateSet\(([^)]*)\)\]", sgb) if "'stash-list'" in x]
caps = re.search(r"capabilities\s*=\s*@\(([^)]*)\)", sgb)
for act in ('branch-heads', 'push-branch'):
    need('sgb-docs', bool(vs) and ("'" + act + "'") in vs[0], 'backend ValidateSet has ' + act)
    need('sgb-docs', bool(caps) and ("'" + act + "'") in caps.group(1), 'describe capabilities has ' + act)
sk = rd('skill/synology-git-backend/SKILL.md')
rm = rd('skill/synology-git-backend/README.md')
v1 = re.search(r'^version:\s*(v\d+\.\d+\.\d+)', sk, re.M)
v2 = re.search(r'(v\d+\.\d+\.\d+)', rm[rm.index('Header'):] if 'Header' in rm else rm)
need('sgb-docs', bool(v1) and bool(v2) and v1.group(1) == v2.group(1),
     'SKILL version %s equals README version line %s' % (v1 and v1.group(1), v2 and v2.group(1)))

# sas-docs
sas = rd('skill/synology-agent-script/script/synology-agent-script.ps1')
i = sas.index('ValidateSet')
need('sas-docs', 'git-sync-branches' in sas[i:i + 4000], 'sas ValidateSet has git-sync-branches')
ssk = rd('skill/synology-agent-script/SKILL.md')
srm = rd('skill/synology-agent-script/README.md')
need('sas-docs', 'git-sync-branches' in ssk, 'sas SKILL.md has git-sync-branches')
need('sas-docs', 'git-sync-branches' in srm, 'sas README.md has git-sync-branches')
need('sas-docs', '-PruneStale' in ssk and 'missing_count' in ssk, 'sas SKILL.md has -PruneStale and missing_count')

# gitfix-callers
gf = rd('skill/git-fix/SKILL.md')
need('gitfix-callers', 'git-sync-branches' in gf and '-PruneStale' in gf,
     'git-fix SKILL.md has git-sync-branches and -PruneStale')
for w in ('read-tree', 'commit-tree', 'update-ref', 'ssh '):
    need('gitfix-callers', w not in gf, 'git-fix SKILL.md does not contain [' + w + ']')

# spec
try:
    spec = rd('project/synology-agent-script-maintain/Synology-git-backend-SPEC.md')
except Exception:
    spec = ''
for w in ('branch-heads', 'push-branch', 'git-sync-branches'):
    need('spec', w in spec, 'SPEC has ' + w)

if fails:
    print('CHECK-DOCS FAIL %d' % len(fails))
    sys.exit(1)
print('CHECK-DOCS OK')
