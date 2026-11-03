import subprocess, sys
# usage: branch-absorb.py <clone> [<main-branch>]
# Read-only. Per branch, per authored commit (subject not starting with backup:/sync:) whose
# patch is not in the main branch (git cherry '+'): count added lines (stripped, len>3) that
# exist verbatim in the main branch's version of the same file. 100% = already absorbed.
# Lines in files the main branch no longer has are counted under gone-files, not as missing.
# archive/* branches (closed by git-archive-branches) are skipped.
L = sys.argv[1]
MAIN = sys.argv[2] if len(sys.argv) > 2 else 'master'
sys.stdout.reconfigure(encoding='utf-8')
def g(*a):
    return subprocess.run(['git', '-C', L] + list(a), capture_output=True).stdout.decode('utf-8', 'replace')
heads = [b for b in g('for-each-ref', '--format=%(refname:short)', 'refs/heads').split() if b != MAIN and not b.startswith('archive/')]
cache = {}
def master_lines(p):
    if p not in cache:
        r = subprocess.run(['git', '-C', L, 'show', MAIN + ':' + p], capture_output=True)
        cache[p] = None if r.returncode else set(x.strip() for x in r.stdout.decode('utf-8', 'replace').splitlines())
    return cache[p]
for b in heads:
    cs = [l.split()[1] for l in g('cherry', MAIN, b).splitlines() if l.startswith('+')]
    tot = hit = 0; gone = set(); bad = []
    for c in cs:
        s = g('log', '-1', '--format=%s', c).strip()
        if s.startswith(('backup:', 'sync:')):
            continue
        ct = ch = 0
        f = None
        for line in g('diff', '--no-color', '-U0', c + '^', c).splitlines():
            if line.startswith('+++ '):
                f = line[6:] if line.startswith('+++ b/') else None
            elif line.startswith('+') and f and len(line[1:].strip()) > 3:
                m = master_lines(f)
                if m is None:
                    gone.add(f); continue
                ct += 1; ch += line[1:].strip() in m
        tot += ct; hit += ch
        if ct and ch < ct:
            bad.append('%s %d/%d %s' % (c[:8], ch, ct, s[:60]))
    pct = 100 * hit // tot if tot else 100
    print('%3d%% %s lines=%d/%d gone-files=%d' % (pct, b, hit, tot, len(gone)))
    for x in bad:
        print('      ' + x)
