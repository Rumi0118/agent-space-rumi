"""check_block.py - gate: new close-check-rumi items must carry a valid reverify block.

usage: check_block.py ITEMS_DIR [--from YYYYMMDD-HHMMSS] [--only NAME,NAME]
Rows on stdout: OK|FAIL <TAB> name <TAB> detail (sorted by name).
stderr: enforced=N fail=N skipped=N.  Exit 0 all ok, 1 any FAIL, 2 bad args.
Executes nothing and writes nothing.
"""
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import reverify  # noqa: E402

ENFORCE_FROM = "20261021-000000"
NAME_RE = re.compile(r"^close-check-rumi-item-(\d{8}-\d{6})-[0-9a-f]{4}-")
STAMP_RE = re.compile(r"^\d{8}-\d{6}$")


def check_text(text):
    has_block, blocks = reverify.extract_blocks(text)
    if not has_block:
        return ("FAIL", "NO-BLOCK no reverify block")
    checks, manuals, errors = reverify.parse_lines(blocks)
    for command, _cond in checks:
        reason = reverify.command_allowed(command)
        if reason:
            errors.append(reason)
    if errors:
        return ("FAIL", "BAD-BLOCK " + errors[0])
    if not checks and not manuals:
        return ("FAIL", "BAD-BLOCK empty block")
    return ("OK", "block ok")


def parse_args(argv):
    if len(argv) < 2 or not os.path.isdir(argv[1]):
        return None
    cutoff = ENFORCE_FROM
    only = None
    rest = argv[2:]
    i = 0
    while i < len(rest):
        if rest[i] == "--from" and i + 1 < len(rest) and STAMP_RE.match(rest[i + 1]):
            cutoff = rest[i + 1]
            i += 2
        elif rest[i] == "--only" and i + 1 < len(rest) and rest[i + 1]:
            only = set(n for n in rest[i + 1].split(",") if n)
            i += 2
        else:
            return None
    return (argv[1], cutoff, only)


def main(argv):
    sys.stdout.reconfigure(newline="\n")
    parsed = parse_args(argv)
    if parsed is None:
        print("usage: check_block.py ITEMS_DIR [--from YYYYMMDD-HHMMSS] [--only NAME,...]", file=sys.stderr)
        return 2
    items_dir, cutoff, only = parsed
    enforced = fail = skipped = 0
    for name in sorted(os.listdir(items_dir)):
        if not name.endswith(".md") or name == "README.md" or name.startswith("_"):
            continue
        path = os.path.join(items_dir, name)
        if not os.path.isfile(path):
            continue
        if only is not None and name not in only and name[:-3] not in only:
            continue
        m = NAME_RE.match(name)
        if not m or m.group(1) < cutoff:
            skipped += 1
            continue
        text = open(path, "rb").read().decode("utf-8", "replace")
        status, detail = check_text(text)
        detail = "".join(ch if 32 <= ord(ch) < 127 else "?" for ch in detail)
        print("%s\t%s\t%s" % (status, name, detail))
        enforced += 1
        if status == "FAIL":
            fail += 1
    print("enforced=%d fail=%d skipped=%d" % (enforced, fail, skipped), file=sys.stderr)
    return 1 if fail else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
