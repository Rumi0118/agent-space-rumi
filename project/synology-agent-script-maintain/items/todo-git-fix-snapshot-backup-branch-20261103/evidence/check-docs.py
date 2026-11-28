#!/usr/bin/env python
# check-docs.py <agent-space-rumi root>
# Asserts the delivered snapshot-backup state in docs and scripts. Pure ASCII.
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
m = re.search(r"ValidateSet\(([^)]*)\)", sgb[sgb.index('[ValidateSet(') - 5:] if '[ValidateSet(' in sgb else sgb)
vs = [x for x in re.findall(r"\[ValidateSet\(([^)]*)\)\]", sgb) if "'stash-list'" in x]
need('sgb-docs', bool(vs) and "'snapshot-backup'" in vs[0], 'backend ValidateSet has snapshot-backup')
caps = re.search(r"capabilities\s*=\s*@\(([^)]*)\)", sgb)
need('sgb-docs', bool(caps) and "'snapshot-backup'" in caps.group(1), 'describe capabilities has snapshot-backup')
sk = rd('skill/synology-git-backend/SKILL.md')
rm = rd('skill/synology-git-backend/README.md')
v1 = re.search(r'^version:\s*(v\d+\.\d+\.\d+)', sk, re.M)
v2 = re.search(r'(v\d+\.\d+\.\d+)', rm[rm.index('Header'):] if 'Header' in rm else rm)
need('sgb-docs', bool(v1) and bool(v2) and v1.group(1) == v2.group(1),
     'SKILL version %s equals README version line %s' % (v1 and v1.group(1), v2 and v2.group(1)))

# sas-docs
sas = rd('skill/synology-agent-script/script/synology-agent-script.ps1')
sasv = re.search(r"ValidateSet\(([^)]*)\)", sas, re.S)
need('sas-docs', 'git-snapshot-backup' in sas[sas.index('ValidateSet'):sas.index('ValidateSet') + 2500], 'sas ValidateSet has git-snapshot-backup')
ssk = rd('skill/synology-agent-script/SKILL.md')
srm = rd('skill/synology-agent-script/README.md')
need('sas-docs', 'git-snapshot-backup' in ssk, 'sas SKILL.md has git-snapshot-backup')
need('sas-docs', 'git-snapshot-backup' in srm, 'sas README.md has git-snapshot-backup')
need('sas-docs', '-Align' in ssk and 'snapshot: null' in ssk, 'sas SKILL.md has -Align and snapshot: null')

# gitfix-callers
gf = rd('skill/git-fix/SKILL.md')
need('gitfix-callers', 'snapshot-backup -Align' in gf and 'git-snapshot-backup -Align' in gf,
     'git-fix SKILL.md has both -Align calls')
for w in ('read-tree', 'commit-tree', 'update-ref', 'ssh '):
    need('gitfix-callers', w not in gf, 'git-fix SKILL.md does not contain [' + w + ']')

# spec
spec = rd('skill/synology-git-backend/Synology-git-backend-SPEC.md') if False else None
try:
    spec = rd('project/synology-agent-script-maintain/Synology-git-backend-SPEC.md')
except Exception:
    spec = ''
need('spec', 'snapshot-backup -Align' in spec, 'SPEC has snapshot-backup -Align')

if fails:
    print('CHECK-DOCS FAIL %d' % len(fails))
    sys.exit(1)
print('CHECK-DOCS OK')
