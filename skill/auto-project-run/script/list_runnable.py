#!/usr/bin/env python3
# run-1 of /auto-project-run --run: list the pending items of an Index+items
# project and say which are runnable. Runnable = still pending (under items/),
# has a current (not superseded) execution-instructions segment, and no open
# "- [ ]" entry under the pending-ruling heading. Read-only.
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from archive_item import infer_base  # noqa: E402

EXEC = "\u57f7\u884c\u6307\u793a"  # execution instructions heading
RULING = "\u5f85\u88c1\u6c7a"  # pending-ruling heading
SUPERSEDED = "\u53d6\u4ee3"  # "(superseded by <date>)" marker
ITEM_PREFIXES = ("todo-", "contract-", "plan-", "execute-", "qa-")
OPEN_ENTRY = re.compile(r"^\s*- \[ \]")


def find_items(items_dir):
    # (relative name, path) for file form <prefix>-x.md and folder form <prefix>-x/item.md.
    found = []
    for name in sorted(os.listdir(items_dir)):
        if not name.startswith(ITEM_PREFIXES):
            continue
        path = os.path.join(items_dir, name)
        if os.path.isfile(path) and name.endswith(".md"):
            found.append((name, path))
        elif os.path.isfile(os.path.join(path, "item.md")):
            found.append((name + "/item.md", os.path.join(path, "item.md")))
    return found


def sections(text):
    # Map each level-2 heading title to its body lines.
    out = {}
    current = None
    for line in text.split("\n"):
        if line.startswith("## "):
            current = line[3:].strip()
            out.setdefault(current, [])
        elif current is not None:
            out[current].append(line)
    return out


def has_current_instruction(lines):
    # A segment title (heading line, any level) that lacks the superseded marker.
    return any(l.startswith("#") and SUPERSEDED not in l for l in lines)


def classify(text):
    # "runnable", "no-instruction" or "open-ruling".
    secs = sections(text)
    if any(OPEN_ENTRY.match(l) for h, ls in secs.items() if h.startswith(RULING) for l in ls):
        return "open-ruling"
    if not any(has_current_instruction(ls) for h, ls in secs.items() if h.startswith(EXEC)):
        return "no-instruction"
    return "runnable"


def main(argv):
    base_arg = None
    pos = []
    k = 0
    while k < len(argv):
        if argv[k] == "--base" and k + 1 < len(argv):
            base_arg = argv[k + 1]
            k += 2
        else:
            pos.append(argv[k])
            k += 1
    if len(pos) != 1:
        sys.stderr.write("usage: list_runnable.py <project-root> [--base <folder>]\n")
        return 2
    root = pos[0].rstrip("/\\")
    state = os.path.join(root, "STATE.md")
    text = ""
    if os.path.isfile(state):
        with open(state, encoding="utf-8") as fh:
            text = fh.read()
    try:
        base = infer_base(root, text, base_arg)
    except ValueError as exc:
        sys.stderr.write(str(exc) + "\n")
        return 2
    items_dir = os.path.join(root, base, "items") if base else os.path.join(root, "items")
    if not os.path.isdir(items_dir):
        sys.stderr.write("no items/ under base: " + (base or ".") + "\n")
        return 2
    prefix = (base + "/" if base else "") + "items/"
    runnable = 0
    for rel, path in find_items(items_dir):
        with open(path, encoding="utf-8") as fh:
            kind = classify(fh.read())
        if kind == "runnable":
            runnable += 1
            print("RUNNABLE " + prefix + rel)
        else:
            print("SKIP " + kind + " " + prefix + rel)
    print("RUNNABLE-COUNT " + str(runnable))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
