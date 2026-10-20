"""convert_block.py - add a reverify block to legacy close-check-rumi items.

The script extracts candidate commands, a model only answers the direction
(still-true-if) per candidate, and the script assembles the block.

usage:
  convert_block.py extract ITEM
  convert_block.py cases ITEM [ITEM ...]
  convert_block.py assemble ITEM DIRECTIONS.tsv
  convert_block.py apply ITEM DIRECTIONS.tsv
DIRECTIONS.tsv rows: item-name TAB N TAB direction
direction: exit0 exit-nonzero empty nonempty unclear
apply appends the block; the original bytes are never changed.
Exit 0 ok, 1 invalid block, 2 bad arguments (stdout empty).
"""
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import reverify  # noqa: E402

FIRST_WORDS = set("ls test grep head wc cat stat git ssh python python3 powershell pwsh bash sh curl pgrep find sed awk sort tail echo rm cd".split())
DIRECTIONS = ("exit0", "exit-nonzero", "empty", "nonempty")
SPAN_RE = re.compile(r"`([^`\n]+)`")
MANUAL_REASON = {
    "ssh": "needs ssh",
    "denied": "command not allowed",
    "unsafe": "local path not portable",
}


def read_text(path):
    return open(path, "rb").read().decode("utf-8", "replace")


def status_of(command):
    words = command.split()
    if words[0] == "ssh":
        return "ssh"
    if reverify.command_allowed(command):
        return "denied"
    if "/home/" in command:
        return "unsafe"
    if words[0] != "git" and any("/" in w and not w.startswith("~/") for w in words[1:]):
        return "unsafe"
    return "ok"


def candidates(text):
    """Return [(n, status, command, context_line)] numbered from 1."""
    found = []
    seen = set()
    in_fence = False
    for line in text.splitlines():
        if line.startswith("```"):
            in_fence = not in_fence
            continue
        if in_fence:
            continue
        for m in SPAN_RE.finditer(line):
            cmd = m.group(1).strip()
            words = cmd.split()
            if not words or words[0] not in FIRST_WORDS or cmd in seen:
                continue
            seen.add(cmd)
            found.append((len(found) + 1, status_of(cmd), cmd, line.strip().replace("\t", " ")))
    return found


def load_directions(path, name):
    result = {}
    for line in read_text(path).splitlines():
        parts = line.split("\t")
        if len(parts) != 3 or parts[0] != name or not parts[1].isdigit():
            continue
        result[int(parts[1])] = parts[2].strip()
    return result


def assemble(text, directions):
    cands = candidates(text)
    checks = []
    manuals = []
    for n, status, cmd, _ctx in cands:
        if status == "ok":
            d = directions.get(n, "unclear")
            if d in DIRECTIONS:
                checks.append("check: %s\nstill-true-if: %s" % (cmd, d))
                continue
            reason = "unclear condition"
        else:
            reason = MANUAL_REASON[status]
        if reason not in manuals:
            manuals.append(reason)
    if not cands:
        manuals.append("no mechanical recheck method")
    lines = checks + ["manual: " + r for r in manuals]
    return "```reverify\n" + "\n".join(lines) + "\n```\n"


def valid_block(block):
    has, blocks = reverify.extract_blocks(block)
    checks, manuals, errors = reverify.parse_lines(blocks)
    for command, _cond in checks:
        reason = reverify.command_allowed(command)
        if reason:
            errors.append(reason)
    return has and not errors and bool(checks or manuals)


def main(argv):
    sys.stdout.reconfigure(newline="\n")
    cmd = argv[1] if len(argv) > 1 else ""
    args = argv[2:]
    if cmd == "extract" and len(args) == 1 and os.path.isfile(args[0]):
        for n, status, command, _ctx in candidates(read_text(args[0])):
            print("%d\t%s\t%s" % (n, status, command))
        return 0
    if cmd == "cases" and args and all(os.path.isfile(a) for a in args):
        for path in args:
            print("### " + os.path.basename(path))
            for n, status, command, ctx in candidates(read_text(path)):
                if status == "ok":
                    print("%d\t%s\t%s" % (n, command, ctx))
        return 0
    if cmd in ("assemble", "apply") and len(args) == 2 and os.path.isfile(args[0]) and os.path.isfile(args[1]):
        name = os.path.basename(args[0])
        text = read_text(args[0])
        if cmd == "apply" and reverify.extract_blocks(text)[0]:
            print("SKIP %s block exists" % name)
            return 0
        block = assemble(text, load_directions(args[1], name))
        if cmd == "assemble":
            sys.stdout.write(block)
            return 0
        if not valid_block(block):
            print("INVALID %s" % name)
            return 1
        data = open(args[0], "rb").read()
        sep = b"" if data.endswith(b"\n") else b"\n"
        with open(args[0], "ab") as fh:
            fh.write(sep + b"\n" + block.encode("ascii", "replace"))
        print("APPLIED %s" % name)
        return 0
    print("usage: convert_block.py extract|cases|assemble|apply ...", file=sys.stderr)
    return 2


if __name__ == "__main__":
    sys.exit(main(sys.argv))
