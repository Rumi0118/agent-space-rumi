#!/bin/bash
# [C1] out/split.tsv exists, header line exact
# [C2] 1..15 rows, 3 fields each, no sequential
# [C3] label is 本地 or Claude
# [C4] piece 6..120 chars and verbatim in input/item.md
[ -s out/split.tsv ] || { echo "[C1] [C2] [C3] [C4] out/split.tsv missing or empty"; exit 1; }
python3 - <<'PY'
import sys
lines = open("out/split.tsv", encoding="utf-8").read().replace("\r", "").split("\n")
while lines and lines[-1] == "":
    lines.pop()
src = open("input/item.md", encoding="utf-8").read().replace("\r", "")
LOCAL = "本地"
bad = 0
def fail(tag, msg):
    global bad
    print("[%s] %s" % (tag, msg)); bad = 1
if not lines or lines[0] != "no\tpiece\tlabel":
    fail("C1", "first line is not the header")
rows = lines[1:]
if not 1 <= len(rows) <= 15:
    fail("C2", "%d data lines, want 1..15" % len(rows))
for i, line in enumerate(rows, 1):
    f = line.split("\t")
    if len(f) != 3:
        fail("C2", "line %d has %d fields" % (i, len(f))); continue
    no, piece, label = [x.strip() for x in f]
    if no != str(i):
        fail("C2", "line %d: no is %r" % (i, no))
    if label not in (LOCAL, "Claude"):
        fail("C3", "line %d: label %r" % (i, label))
    if not 6 <= len(piece) <= 120:
        fail("C4", "line %d: piece length %d" % (i, len(piece)))
    elif piece not in src:
        fail("C4", "line %d: piece not found verbatim in input/item.md" % i)
sys.exit(bad)
PY
