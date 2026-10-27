#!/bin/bash
# [C1] file exists, header line exact
# [C2] 1..15 rows, 5 fields each, no sequential
# [C3] class enum
# [C4] task "-" iff keep-claude/leave, else >= 15 chars; reason non-empty
# [C5] piece 6..120 chars and verbatim in input/item.md
[ -s out/classify.tsv ] || { echo "[C1] [C2] [C3] [C4] [C5] out/classify.tsv missing or empty"; exit 1; }
python3 - <<'PY'
import sys
lines = open("out/classify.tsv", encoding="utf-8").read().replace("\r", "").split("\n")
while lines and lines[-1] == "":
    lines.pop()
src = open("input/item.md", encoding="utf-8").read().replace("\r", "")
bad = 0
def fail(tag, msg):
    global bad
    print("[%s] %s" % (tag, msg)); bad = 1
if not lines or lines[0] != "no\tpiece\tclass\ttask\treason":
    fail("C1", "first line is not the header")
rows = lines[1:]
if not 1 <= len(rows) <= 15:
    fail("C2", "%d data lines, want 1..15" % len(rows))
for i, line in enumerate(rows, 1):
    f = line.split("\t")
    if len(f) != 5:
        fail("C2", "line %d has %d fields" % (i, len(f))); continue
    no, piece, cls, task, reason = [x.strip() for x in f]
    if no != str(i):
        fail("C2", "line %d: no is %r" % (i, no))
    if cls not in ("script", "local-ai", "keep-claude", "leave"):
        fail("C3", "line %d: class %r" % (i, cls)); continue
    if cls in ("keep-claude", "leave"):
        if task != "-":
            fail("C4", "line %d: task must be - for %s" % (i, cls))
    elif len(task) < 15:
        fail("C4", "line %d: task too short" % i)
    if not reason:
        fail("C4", "line %d: reason empty" % i)
    if not 6 <= len(piece) <= 120:
        fail("C5", "line %d: piece length %d" % (i, len(piece)))
    elif piece not in src:
        fail("C5", "line %d: piece not found verbatim in input/item.md" % i)
sys.exit(bad)
PY
