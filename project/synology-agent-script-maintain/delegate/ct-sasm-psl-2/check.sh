#!/bin/bash
# [C1] out/task/body.md: first line expected-output-lines 1..60, five sections in order, not empty
# [C2] Steps 1..7 numbered, Done criteria 1..6 bullets tagged [Cn], no path outside the task dir, named input files exist
# [C3] out/task/check.sh has a "# [Cn]" line per criterion; out/task/input holds 1+ files, under 20000 bytes and 250 lines
# [C4] assembled task: check.sh fails on an empty product and prints a [Cn] line
# [C5] out/ref holds only out/ files; with it the assembled check.sh exits 0
# [C6] out/bad holds only out/ files; with it the assembled check.sh exits non-zero
[ -s out/task/body.md ] || { echo "[C1] [C2] [C3] [C4] [C5] [C6] out/task/body.md missing or empty"; exit 1; }
python3 - <<'PY'
import os, re, shutil, subprocess, sys, tempfile
bad = 0
def fail(tag, msg):
    global bad
    print("[%s] %s" % (tag, msg)); bad = 1
def rd(p):
    return open(p, encoding="utf-8").read().replace("\r", "")
task_id = rd("input/task-id.txt").strip()
body = rd("out/task/body.md")
lines = body.split("\n")
m = re.match(r"^expected-output-lines:\s*([0-9]+)\s*$", lines[0])
eol = int(m.group(1)) if m else 0
if not 1 <= eol <= 60:
    fail("C1", "first line must be expected-output-lines: 1..60")
names = ["Goal", "Input", "Steps", "Output format", "Done criteria"]
secs, cur, order = {}, None, []
for l in lines[1:]:
    if l.startswith("## "):
        cur = l[3:].strip(); order.append(cur); secs[cur] = []
    elif cur:
        secs[cur].append(l)
if order != names:
    fail("C1", "sections are %r, want %r" % (order, names))
for n in names:
    if not "".join(secs.get(n, [])).strip():
        fail("C1", "section %s empty" % n)
steps = [l for l in secs.get("Steps", []) if re.match(r"^[0-9]+\. ", l)]
if not 1 <= len(steps) <= 7:
    fail("C2", "%d numbered steps, want 1..7" % len(steps))
dl = [l for l in secs.get("Done criteria", []) if l.startswith("- ")]
tags = [re.match(r"^- \[(C[0-9]+)\] ", l) for l in dl]
if not 1 <= len(dl) <= 6 or not all(tags):
    fail("C2", "Done criteria need 1..6 bullets each starting with [Cn]")
tags = [t.group(1) for t in tags if t]
if re.search(r"(^|[ `(])(\.\./|/[A-Za-z]|~/)[A-Za-z0-9._/-]*", body, re.M):
    fail("C2", "body.md names a path outside the task dir")
for ref in sorted(set(re.findall(r"input/[A-Za-z0-9._/-]*[A-Za-z0-9_]", body))):
    if not os.path.exists(os.path.join("out/task", ref)):
        fail("C2", "body.md names %s but out/task/%s does not exist" % (ref, ref))
chk = rd("out/task/check.sh") if os.path.isfile("out/task/check.sh") else ""
if not chk.strip():
    fail("C3", "out/task/check.sh missing or empty")
for t in tags:
    if "# [%s]" % t not in chk:
        fail("C3", "check.sh has no '# [%s]' line" % t)
files = []
for dp, dn, fn in os.walk("out/task/input"):
    files += [os.path.join(dp, f) for f in fn]
nb = sum(os.path.getsize(f) for f in files)
nl = sum(rd(f).count("\n") for f in files)
if not files or nb > 20000 or nl > 250:
    fail("C3", "out/task/input: %d files, %d bytes, %d lines" % (len(files), nb, nl))
if bad:
    sys.exit(1)
fm = "---\ntask-id: %s\nrunner: ollama\nmodel: -\ntimeout-sec: 900\nallowed-write: out/, result.md\nexpected-output-lines: %d\n---\n" % (task_id, eol)
tail = ("## Result file\nWrite result.md exactly like this:\n```\n---\ntask-id: %s\nstatus: done\nmodel: <model-id>\n"
        "started: <time>\nfinished: <time>\n---\n## Summary\nAt most 20 lines.\n## Problems\n- None, or list them\n```\n"
        "## On failure\nIf you cannot do it, write result.md with status: failed and the reason. Do not guess, do not widen scope. "
        "Write only under out/ and result.md.\n") % task_id
def assemble(dest):
    os.makedirs(dest)
    open(os.path.join(dest, "task.md"), "w", encoding="utf-8", newline="\n").write(fm + "\n".join(lines[1:]).rstrip("\n") + "\n" + tail)
    open(os.path.join(dest, "check.sh"), "w", encoding="utf-8", newline="\n").write(chk)
    shutil.copytree("out/task/input", os.path.join(dest, "input"))
def run(dest):
    p = subprocess.run(["bash", "check.sh"], cwd=dest, capture_output=True, text=True, timeout=120)
    return p.returncode, p.stdout + p.stderr
def overlay(src, dest, tag):
    ok = True
    for dp, dn, fn in os.walk(src):
        for f in fn:
            rel = os.path.relpath(os.path.join(dp, f), src).replace("\\", "/")
            if not rel.startswith("out/"):
                fail(tag, "%s holds %s, only out/ files are allowed" % (src, rel)); ok = False; continue
            os.makedirs(os.path.dirname(os.path.join(dest, rel)), exist_ok=True)
            shutil.copy(os.path.join(dp, f), os.path.join(dest, rel))
    return ok
root = tempfile.mkdtemp()
try:
    keep = os.environ.get("ASSEMBLE_TO")
    if keep:
        assemble(keep)
    d0 = os.path.join(root, "empty"); assemble(d0)
    rc, out = run(d0)
    if rc == 0 or not re.search(r"\[C[0-9]+\]", out):
        fail("C4", "on an empty product check.sh rc=%d and must fail printing [Cn]" % rc)
    for src, tag, want_ok in (("out/ref", "C5", True), ("out/bad", "C6", False)):
        d = os.path.join(root, tag); assemble(d)
        if not os.path.isdir(src):
            fail(tag, "%s missing" % src); continue
        if not overlay(src, d, tag):
            continue
        rc, out = run(d)
        if want_ok and rc != 0:
            fail(tag, "with out/ref check.sh rc=%d: %s" % (rc, out.strip().splitlines()[:3]))
        if not want_ok and rc == 0:
            fail(tag, "with out/bad check.sh rc=0, the wrong product must fail")
finally:
    shutil.rmtree(root, ignore_errors=True)
sys.exit(bad)
PY
