import json, os, shlex, subprocess, sys

# Fake ssh for tests: logs argv, maps /home/jenkins to NAS_FAKE_ROOT, runs the command locally.
argv = sys.argv[1:]
log = os.environ.get("NAS_FAKE_LOG")
if log:
    with open(log, "a") as fh:
        fh.write(json.dumps(argv) + "\n")
if os.environ.get("NAS_FAKE_FAIL"):
    sys.stderr.write("ssh: connect failed\n")
    sys.exit(255)
root = os.environ["NAS_FAKE_ROOT"]
words = shlex.split(argv[-1])
words = [root + w[len("/home/jenkins"):] if w.startswith("/home/jenkins") else w for w in words]
p = subprocess.run(words, stdin=subprocess.DEVNULL)
sys.exit(p.returncode)
