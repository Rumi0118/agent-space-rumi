def extract_blocks(text):
    lines = text.splitlines()
    blocks = []
    has_block = False
    state = "outside"
    cur = []
    for line in lines:
        if state == "outside":
            if line == "```reverify":
                has_block = True
                cur = []
                state = "reverify"
            elif line.startswith("```"):
                state = "ignored"
        elif state == "reverify":
            if line == "```":
                blocks.append(cur)
                state = "outside"
            else:
                cur.append(line)
        elif line == "```":
            state = "outside"
    if state == "reverify":
        blocks.append(cur)
    return (has_block, blocks)

def parse_lines(blocks):
    checks = []
    manuals = []
    errors = []
    for block in blocks:
        pending = None
        seen = False
        for line in block:
            s = line.strip()
            if s == "" or s.startswith("#"):
                continue
            seen = True
            if pending is not None:
                if s.startswith("still-true-if:"):
                    cond = s[len("still-true-if:"):].strip()
                    if cond in ("exit0", "exit-nonzero", "empty", "nonempty") or (
                        cond.startswith("contains ") and len(cond) > len("contains ")
                    ) or (
                        cond.startswith("not-contains ") and len(cond) > len("not-contains ")
                    ):
                        checks.append((pending, cond))
                    else:
                        errors.append("unknown condition")
                    pending = None
                    continue
                errors.append("check without still-true-if")
                pending = None
            if s.startswith("check:"):
                pending = s[len("check:"):].strip()
            elif s.startswith("manual:"):
                manuals.append(s[len("manual:"):].strip())
            elif s.startswith("still-true-if:"):
                errors.append("still-true-if without check")
            else:
                errors.append("bad line")
        if pending is not None:
            errors.append("check without still-true-if")
        if not seen:
            errors.append("empty block")
    return (checks, manuals, errors)

import re, shlex


NAS_ROOT = "/home/jenkins/"


def command_allowed(command):
    try:
        first = shlex.split(command)
    except ValueError:
        return "unparsable"
    if first and first[0] == "nas":
        if not first[1:] or first[1] == "nas":
            return "bad nas command"
        reason = _plain_allowed(command[command.index("nas") + 3:].strip())
        if reason:
            return reason
        words = first[1:]
        if any(w.startswith("~") for w in words):
            return "tilde in nas command"
        if any(".." in w.split("/") for w in words):
            return "dotdot in nas command"
        if not any(w.startswith(NAS_ROOT) for w in words):
            return "nas path outside root"
        return ""
    return _plain_allowed(command)


def _plain_allowed(command):
    if re.search(r'[;&|<>`$()\\]', command):
        return "forbidden character"
    try:
        words = shlex.split(command)
    except ValueError:
        return "unparsable"
    if not words:
        return "empty command"
    if words[0] not in ("ls", "test", "grep", "head", "wc", "cat", "stat", "git"):
        return "command not allowed"
    if any(w.startswith("--output") for w in words):
        return "output option"
    if words[0] == "git":
        rest = words[1:]
        if rest[:1] == ["-C"]:
            rest = rest[2:]
        if not rest or rest[0] not in ("log", "status", "rev-parse", "branch"):
            return "git subcommand not allowed"
        if rest[0] == "branch" and "--list" not in rest and "--show-current" not in rest:
            return "git branch not allowed"
    return ""

import json, os, shlex, subprocess

# Exit codes that mean "the command ran and gave an answer". Any other exit code
# means the check did not run cleanly (missing path, bad usage, repo error).
NORMAL_EXIT = {"grep": (0, 1), "test": (0, 1), "git": (0, 1)}


def expand_words(words):
    out = []
    for w in words:
        if w.startswith("~"):
            w = os.path.expanduser(w)
            if w.startswith("~"):
                return None
        out.append(w)
    return out


def condition_holds(cond, code, out):
    if cond == "exit0":
        return code == 0
    if cond == "exit-nonzero":
        return code != 0
    if cond == "empty":
        return out.strip() == ""
    if cond == "nonempty":
        return out.strip() != ""
    if cond.startswith("contains "):
        return cond[len("contains "):] in out
    if cond.startswith("not-contains "):
        return cond[len("not-contains "):] not in out
    return False


def nas_argv(words):
    host = os.environ.get("REVERIFY_NAS_HOST", "root@rumi725p.synology.me")
    port = os.environ.get("REVERIFY_NAS_PORT", "23231")
    try:
        base = json.loads(os.environ.get("REVERIFY_SSH_ARGV", '["ssh"]'))
    except ValueError:
        base = ["ssh"]
    remote = " ".join(shlex.quote(w) for w in words)
    return base + ["-p", port, "-o", "BatchMode=yes", "-o", "ConnectTimeout=10", host, "--", remote]


def run_check(command, cond):
    words = shlex.split(command)
    is_nas = words[0] == "nas"
    if is_nas:
        words = words[1:]
        argv = nas_argv(words)
    else:
        words = expand_words(words)
        if words is None:
            return (False, "cannot expand ~")
        argv = words
    try:
        p = subprocess.run(argv, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.PIPE, timeout=30)
    except subprocess.TimeoutExpired:
        return (False, "timeout")
    except (OSError, ValueError):
        return (False, "cannot start")
    if is_nas and p.returncode == 255:
        return (False, "ssh failed")
    out = p.stdout.decode("utf-8", "replace")
    holds = condition_holds(cond, p.returncode, out)
    # A true condition stays STILL-TRUE (the unsafe error is a false RESOLVED).
    # A false condition after an abnormal exit proves nothing: the check did not run.
    if not holds and p.returncode not in NORMAL_EXIT.get(words[0], (0,)):
        return (False, "check failed exit %d" % p.returncode)
    return (holds, "")

def decide(has_block, errors, n_checks, n_true, n_manual):
    detail = "checks=%d true=%d manual=%d" % (n_checks, n_true, n_manual)
    if errors:
        return ("ERROR", errors[0])
    if n_true > 0:
        return ("STILL-TRUE", detail)
    if n_manual > 0:
        return ("MANUAL", detail)
    if n_checks > 0:
        return ("RESOLVED", detail)
    if not has_block:
        return ("NO-BLOCK", "no reverify block")
    return ("ERROR", "no result")

def evaluate(text):
    has_block, blocks = extract_blocks(text)
    checks, manuals, errors = parse_lines(blocks)
    for command, cond in checks:
        reason = command_allowed(command)
        if reason:
            errors.append(reason)
    n_true = 0
    if not errors:
        for command, cond in checks:
            ok, err = run_check(command, cond)
            if err:
                errors.append(err)
                break
            if ok:
                n_true += 1
    result, detail = decide(has_block, errors, len(checks), n_true, len(manuals))
    detail = "".join(ch if 32 <= ord(ch) < 127 else "?" for ch in detail)
    return (result, detail)

import os, sys


def main(argv):
    if len(argv) < 2 or not os.path.isdir(argv[1]):
        print("usage: reverify.py ITEMS_DIR", file=sys.stderr)
        return 2
    items_dir = argv[1]
    counts = {}
    n = 0
    for name in sorted(os.listdir(items_dir)):
        if not name.endswith(".md"):
            continue
        if name == "README.md" or name.startswith("_"):
            continue
        path = os.path.join(items_dir, name)
        if not os.path.isfile(path):
            continue
        data = open(path, "rb").read()
        text = data.decode("utf-8", "replace")
        result, detail = evaluate(text)
        print("%s\t%s\t%s" % (result, name, detail))
        counts[result] = counts.get(result, 0) + 1
        n += 1
    line = "items=%d" % n
    for word in sorted(counts):
        line += " %s=%d" % (word, counts[word])
    print(line, file=sys.stderr)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
