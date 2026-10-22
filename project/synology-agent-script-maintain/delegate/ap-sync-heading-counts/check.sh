#!/bin/bash
# check.sh for ap-sync-heading-counts: run from the task dir, judges out/sync_heading_counts.py.
PY=$(command -v python3 || command -v python)
[ -n "$PY" ] || { echo "[C1] no python on this machine"; exit 1; }
f=out/sync_heading_counts.py
[ -f "$f" ] || { echo "[C1] no out/sync_heading_counts.py"; exit 1; }
"$PY" -I - "$f" <<'PYEOF'
import ast
import sys

L, R, U = chr(0xff08), chr(0xff09), chr(0x9805)
bad = []


def fail(n, msg):
    bad.append('[C%d] %s' % (n, msg))


def finish():
    for b in bad:
        print(b)
    sys.exit(1 if bad else 0)


raw = open(sys.argv[1], 'rb').read()
# [C1]
try:
    src = raw.decode('ascii')
except Exception:
    fail(1, 'file is not ASCII only')
    finish()
try:
    tree = ast.parse(src)
except Exception as e:
    fail(1, 'syntax error: %s' % e)
    finish()
funcs = [n for n in tree.body if isinstance(n, ast.FunctionDef)]
imps = [n for n in tree.body if isinstance(n, ast.Import)]
if len(tree.body) != 2 or len(funcs) != 1 or len(imps) != 1 or funcs[0].name != 'sync_heading_counts' or [a.name for a in imps[0].names] != ['re']:
    fail(1, 'top level must be exactly "import re" and def sync_heading_counts')
    finish()
ns = {}
try:
    exec(compile(src, 'product', 'exec'), ns)
except Exception as e:
    fail(1, 'cannot import: %s' % e)
    finish()
fn = ns['sync_heading_counts']


def head(n, a=L, b=R):
    return '## Pending %s%s %s%s' % (a, n, U, b)


def check(c, name, text, want):
    try:
        got = fn(text)
    except Exception as e:
        fail(c, '%s: raised %r' % (name, e))
        return
    if got != want:
        fail(c, '%s: got %r want %r' % (name, got, want))


TBL = '\n\n| a | b |\n|---|---|\n| 1 | 2 |\n| 3 | 4 |\n\nend\n'
# [C2]
check(2, 'wrong count too high', '# Index\n\n' + head(3) + TBL, '# Index\n\n' + head(2) + TBL)
check(2, 'wrong count too low', head(1) + TBL, head(2) + TBL)
# [C3]
check(3, 'count already right', head(2) + TBL, head(2) + TBL)
check(3, 'no count in heading', '## Pending' + TBL, '## Pending' + TBL)
check(3, 'no table', 'x\n' + head(3) + '\ntext only\n', 'x\n' + head(3) + '\ntext only\n')
check(3, 'empty text', '', '')
# [C4]
check(4, 'crlf', (head(3) + TBL).replace('\n', '\r\n'), (head(2) + TBL).replace('\n', '\r\n'))
# [C5]
two = '## A %s%s %s%s\n\n| h |\n|---|\n| 1 |\n| 2 |\n\n## B %s%s %s%s\n\n| h |\n|---|\n| 1 |\n'
check(5, 'two tables', two % (L, 5, U, R, L, 7, U, R), two % (L, 2, U, R, L, 1, U, R))
# [C6]
check(6, 'paragraph between', head(9) + '\n\nsome text\n\n| a |\n|---|\n| 1 |\n| 2 |\n', head(2) + '\n\nsome text\n\n| a |\n|---|\n| 1 |\n| 2 |\n')
far = head(7) + '\n\n### Near\n\n| a |\n|---|\n| 1 |\n'
check(6, 'nearer heading without count', far, far)
# [C7]
check(7, 'ascii brackets', '## P (3 %s)\n\n| a |\n|---|\n| 1 |\n' % U, '## P (1 %s)\n\n| a |\n|---|\n| 1 |\n' % U)
check(7, 'spaces inside', '## P %s 3 %s %s\n\n| a |\n|---|\n| 1 |\n' % (L, U, R), '## P %s 1 %s %s\n\n| a |\n|---|\n| 1 |\n' % (L, U, R))
# [C8]
notab = head(3) + '\n\n| a | b |\nnot a separator\n| 1 | 2 |\n'
check(8, 'second line not a separator', notab, notab)
check(8, 'header and separator only', head(3) + '\n\n| a |\n|---|\n', head(0) + '\n\n| a |\n|---|\n')
finish()
PYEOF
