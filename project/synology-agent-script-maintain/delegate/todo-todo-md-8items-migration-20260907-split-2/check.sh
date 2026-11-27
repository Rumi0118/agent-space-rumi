#!/bin/bash
# [C1] file exists, header line exact
# [C2] 1..20 rows (0..20 with input/accepted.tsv), 4 fields each, no sequential
# [C3] label is 本地 or 決定
# [C4] line is an existing line number of input/lines.tsv
# [C5] step not empty; a 決定 step ends in ？
[ -s out/split.tsv ] || { echo "[C1] [C2] [C3] [C4] [C5] out/split.tsv missing or empty"; exit 1; }
python3 - <<'PY'
import os, sys
lines = open("out/split.tsv", encoding="utf-8").read().replace("\r", "").split("\n")
while lines and lines[-1] == "":
    lines.pop()
known = set()
for l in open("input/lines.tsv", encoding="utf-8").read().replace("\r", "").split("\n"):
    if "\t" in l:
        known.add(l.split("\t", 1)[0])
bad = 0
def fail(tag, msg):
    global bad
    print("[%s] %s" % (tag, msg)); bad = 1
if not lines or lines[0] != "no\tline\tlabel\tstep":
    fail("C1", "first line is not the header no<TAB>line<TAB>label<TAB>step")
rows = lines[1:]
low = 0 if os.path.isfile("input/accepted.tsv") else 1
if not low <= len(rows) <= 20:
    fail("C2", "%d data lines, want %d..20" % (len(rows), low))
for i, line in enumerate(rows, 1):
    f = line.split("\t")
    if len(f) != 4:
        fail("C2", "line %d has %d fields, want 4" % (i, len(f))); continue
    no, ln, label, step = [x.strip() for x in f]
    if no != str(i):
        fail("C2", "line %d: no is %r" % (i, no))
    if label not in ("本地", "決定"):
        fail("C3", "line %d: label %r" % (i, label))
    if ln not in known:
        fail("C4", "line %d: %r is not a line number in input/lines.tsv" % (i, ln))
    if not step:
        fail("C5", "line %d: step is empty" % i)
    elif label == "決定" and not step.endswith("？"):
        fail("C5", "line %d: 決定 step does not end in ？" % i)
sys.exit(bad)
PY
