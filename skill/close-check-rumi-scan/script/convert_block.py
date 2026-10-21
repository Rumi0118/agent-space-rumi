"""convert_block.py - add a reverify block to legacy close-check-rumi items.

The script extracts candidate commands, a model only answers the direction
(still-true-if) per candidate, and the script assembles the block.

usage:
  convert_block.py extract ITEM
  convert_block.py cases ITEM [ITEM ...]
  convert_block.py assemble ITEM DIRECTIONS.tsv
  convert_block.py apply ITEM DIRECTIONS.tsv
  convert_block.py olddirs ITEM
  convert_block.py reapply ITEM DIRECTIONS.tsv
DIRECTIONS.tsv rows: item-name TAB N TAB direction
direction: exit0 exit-nonzero empty nonempty unclear
apply appends the block; the original bytes are never changed.
olddirs prints the directions already recorded in a machine-made trailing block.
reapply replaces a machine-made trailing block (only check/still-true-if lines and
converter manual reasons, nothing after it); a hand-written block is never touched.
Exit 0 ok, 1 invalid block, 2 bad arguments (stdout empty).
"""
import os
import re
import shlex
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


_CD_GIT_RE = re.compile(r'^cd (/\S+)\s*(?:&&|;)\s*git (.+)$')
_LS_GREP_RE = re.compile(r"^(ls /\S+)\s*\|\s*grep ['\"]?([A-Za-z0-9._-]+)['\"]?$")
_FORBIDDEN = ";&|<>$()" + chr(92) + chr(96)
NAS_HOSTS = ("root@rumi725p.synology.me", "rumi725p.synology.me", "NAS", "nas", "...")


def nas_form(remote):
    """Rewrite a remote one-liner into reverify nas form ('' if not possible)."""
    remote = remote.strip()
    m = _CD_GIT_RE.match(remote)
    if m:
        d, rest = m.group(1), m.group(2)
        if not any(c in rest for c in _FORBIDDEN):
            return "nas git -C " + d + " " + rest
    m = _LS_GREP_RE.match(remote)
    if m:
        return "nas " + m.group(1) + " | grep " + m.group(2)
    if any(c in remote for c in _FORBIDDEN):
        return ""
    return "nas " + remote


def nas_allowed(form):
    """True when the nas form (possibly 'nas ls X | grep lit') passes the reverify gate."""
    base = form.split(" | grep ")[0]
    return form.startswith("nas ") and reverify.command_allowed(base) == ""


def ssh_to_nas(command):
    try:
        words = shlex.split(command)
    except ValueError:
        return ""
    rest = words[1:]
    while rest[:1] and rest[0].startswith("-"):
        if rest[0] == "-p" and rest[1:2] == ["23231"]:
            rest = rest[2:]
        else:
            return ""
    if len(rest) < 2 or rest[0] not in NAS_HOSTS:
        return ""
    form = nas_form(" ".join(rest[1:]))
    return form if form and nas_allowed(form) else ""


def nas_split(form):
    """Return (check_command, literal or None) for a nas form."""
    if " | grep " in form:
        base, lit = form.split(" | grep ", 1)
        return base, lit
    return form, None


def status_of(command):
    words = command.split()
    if words[0] == "ssh":
        return "nas" if ssh_to_nas(command) else "ssh"
    if words[0] != "cd" and "/home/jenkins/" in command and reverify.command_allowed("nas " + command) == "":
        return "nas"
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
            status = status_of(cmd)
            if status == "nas":
                cmd = ssh_to_nas(cmd) if words[0] == "ssh" else "nas " + cmd
            found.append((len(found) + 1, status, cmd, line.strip().replace("\t", " ")))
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
        if status in ("ok", "nas"):
            d = directions.get(n, "unclear")
            if d in DIRECTIONS:
                if status == "nas":
                    cmd, lit = nas_split(cmd)
                    if lit is not None:
                        d = ("contains " if d in ("exit0", "nonempty") else "not-contains ") + lit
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


MACHINE_MANUALS = set(MANUAL_REASON.values()) | {"unclear condition", "no mechanical recheck method"}


def trailing_machine_block(data):
    """Return the byte offset of a machine-made trailing reverify block, else -1."""
    text = data.decode("utf-8", "replace")
    start = text.rfind("\n```reverify\n")
    if start < 0:
        return -1
    body = text[start + 1:]
    lines = body.rstrip().split("\n")
    if lines[0] != "```reverify" or lines[-1] != "```" or body.count("```") != 2:
        return -1
    for line in lines[1:-1]:
        if line.startswith("check: ") or line.startswith("still-true-if: "):
            continue
        if line.startswith("manual: ") and line[len("manual: "):] in MACHINE_MANUALS:
            continue
        return -1
    return len(text[:start + 1].encode("utf-8"))


def old_directions(text, name):
    """Map the old block's checks back to candidate numbers (ok candidates only)."""
    has, blocks = reverify.extract_blocks(text)
    checks, _m, _e = reverify.parse_lines(blocks)
    by_cmd = {}
    for command, cond in checks:
        by_cmd.setdefault(command, cond)
    rows = []
    for n, status, cmd, _ctx in candidates(text):
        if status == "ok" and by_cmd.get(cmd) in DIRECTIONS:
            rows.append("%s\t%d\t%s" % (name, n, by_cmd[cmd]))
    return rows


def main(argv):
    sys.stdout.reconfigure(newline="\n", encoding="utf-8")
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
                if status in ("ok", "nas"):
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
    if cmd == "olddirs" and len(args) == 1 and os.path.isfile(args[0]):
        for row in old_directions(read_text(args[0]), os.path.basename(args[0])):
            print(row)
        return 0
    if cmd == "reapply" and len(args) == 2 and os.path.isfile(args[0]) and os.path.isfile(args[1]):
        name = os.path.basename(args[0])
        data = open(args[0], "rb").read()
        off = trailing_machine_block(data)
        if off < 0:
            print("SKIP %s no machine-made trailing block" % name)
            return 0
        head = data[:off]
        block = assemble(head.decode("utf-8", "replace"), load_directions(args[1], name))
        if not valid_block(block):
            print("INVALID %s" % name)
            return 1
        old_checks = reverify.parse_lines(reverify.extract_blocks(data[off:].decode("utf-8", "replace"))[1])[0]
        new_checks = reverify.parse_lines(reverify.extract_blocks(block)[1])[0]
        if any(pair not in new_checks for pair in old_checks):
            print("SKIP %s would drop an existing check" % name)
            return 0
        if block.encode("ascii", "replace") == data[off:].rstrip() + b"\n":
            print("UNCHANGED %s" % name)
            return 0
        with open(args[0], "wb") as fh:
            fh.write(head + block.encode("ascii", "replace"))
        print("REAPPLIED %s" % name)
        return 0
    print("usage: convert_block.py extract|cases|assemble|apply|olddirs|reapply ...", file=sys.stderr)
    return 2


if __name__ == "__main__":
    sys.exit(main(sys.argv))
