#!/usr/bin/env python3
# Outer loop of /auto-project-run run mode: every item gets a fresh claude
# process, so nothing from the previous item stays in context. Each process
# runs "/auto-project-run <project> --run --one", handles one item and ends
# with one result line; this script reads that line and starts the next one.
import os
import re
import shutil
import subprocess
import sys

RESULT = re.compile(r"^AUTO-RUN-ONE (DONE|RULING|BLOCKED|NONE)(?: (\S.*))?\s*$")


def parse_result(text):
    # (kind, item) from the last result line in the process output, or None.
    found = None
    for line in text.splitlines():
        m = RESULT.match(line.strip())
        if m:
            found = (m.group(1), (m.group(2) or "").strip())
    return found


def run_loop(project, invoke, out):
    # invoke(prompt) -> (returncode, output text). Returns the exit code.
    prompt = "/auto-project-run " + project + " --run --one"
    seen = []
    n = 0
    while True:
        n += 1
        rc, text = invoke(prompt, n)
        res = parse_result(text)
        if rc != 0 or res is None:
            out("LOOP-STOP no-result run=" + str(n) + " rc=" + str(rc))
            return 1
        kind, item = res
        if kind == "NONE":
            out("LOOP-END none-runnable runs=" + str(n - 1))
            return 0
        if not item:
            out("LOOP-STOP no-item run=" + str(n))
            return 1
        if item in seen:
            out("LOOP-STOP repeated " + item)
            return 1
        seen.append(item)
        out("ITEM " + str(n) + " " + kind + " " + item)


def main(argv):
    model = "sonnet"
    claude = None
    log_dir = None
    extra = []
    pos = []
    k = 0
    while k < len(argv):
        a = argv[k]
        if a == "--":
            extra = argv[k + 1:]
            break
        if a in ("--model", "--claude", "--log-dir") and k + 1 < len(argv):
            if a == "--model":
                model = argv[k + 1]
            elif a == "--claude":
                claude = argv[k + 1]
            else:
                log_dir = argv[k + 1]
            k += 2
            continue
        pos.append(a)
        k += 1
    if len(pos) != 1:
        sys.stderr.write("usage: run_loop.py <project NAS path> [--model sonnet] [--claude <exe>]"
                         " [--log-dir <dir>] [-- <extra claude args>]\n")
        return 2
    exe = claude or shutil.which("claude")
    if not exe:
        sys.stderr.write("claude executable not found; pass --claude <exe>\n")
        return 2
    if log_dir:
        os.makedirs(log_dir, exist_ok=True)

    def invoke(prompt, n):
        cmd = [exe, "-p", prompt, "--model", model] + extra
        proc = subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
        text = proc.stdout.decode("utf-8", errors="replace")
        if log_dir:
            with open(os.path.join(log_dir, "run-" + str(n) + ".log"), "w", encoding="utf-8") as fh:
                fh.write(text)
        return proc.returncode, text

    def out(line):
        print(line, flush=True)

    return run_loop(pos[0], invoke, out)


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
