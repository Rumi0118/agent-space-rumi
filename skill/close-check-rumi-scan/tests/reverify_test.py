import os, shutil, subprocess, sys, tempfile, unittest

HERE = os.path.dirname(os.path.abspath(__file__))
SCRIPT = os.path.join(HERE, "..", "script", "reverify.py")
FIXTURE = os.path.join(HERE, "fixture")

EXPECTED = [
    ("todo-error-bad-condition.md", "ERROR"),
    ("todo-error-no-condition.md", "ERROR"),
    ("todo-error-not-whitelisted.md", "ERROR"),
    ("todo-error-redirect.md", "ERROR"),
    ("todo-error-semicolon.md", "ERROR"),
    ("todo-manual.md", "MANUAL"),
    ("todo-mixed.md", "STILL-TRUE"),
    ("todo-no-block.md", "NO-BLOCK"),
    ("todo-resolved.md", "RESOLVED"),
    ("todo-still-true-contains.md", "STILL-TRUE"),
    ("todo-still-true.md", "STILL-TRUE"),
]
MARKERS = ["evil-ran", "evil2-ran", "evil3-ran", "readme-ran", "note-ran", "decoy-ran"]


def snapshot(root):
    out = {}
    for base, _dirs, files in os.walk(root):
        for name in files:
            path = os.path.join(base, name)
            with open(path, "rb") as fh:
                out[os.path.relpath(path, root)] = fh.read()
    return out


def run(args, cwd):
    return subprocess.run([sys.executable, "-I", SCRIPT] + args, cwd=cwd,
                          stdin=subprocess.DEVNULL, stdout=subprocess.PIPE,
                          stderr=subprocess.PIPE, timeout=120)


class ReverifyTest(unittest.TestCase):
    def setUp(self):
        self.work = tempfile.mkdtemp(prefix="rv")
        shutil.copytree(os.path.join(FIXTURE, "items"), os.path.join(self.work, "items"))
        shutil.copytree(os.path.join(FIXTURE, "world"), os.path.join(self.work, "world"))

    def tearDown(self):
        shutil.rmtree(self.work, ignore_errors=True)

    def test_results_rows_and_no_side_effects(self):
        before = snapshot(self.work)
        p = run([os.path.join(self.work, "items")], self.work)
        self.assertEqual(p.returncode, 0)
        rows = [r.split("\t") for r in p.stdout.decode().splitlines()]
        self.assertTrue(all(len(r) == 3 for r in rows))
        self.assertEqual([(r[1], r[0]) for r in rows], EXPECTED)
        for marker in MARKERS:
            self.assertFalse(os.path.exists(os.path.join(self.work, "world", marker + ".txt")), marker)
        self.assertEqual(snapshot(self.work), before)
        self.assertNotIn("Traceback", p.stderr.decode())
        self.assertIn("items=11", p.stderr.decode())

    def test_bad_arguments_exit_2_with_empty_stdout(self):
        for args in ([], [os.path.join(self.work, "no-such-dir")]):
            p = run(args, self.work)
            self.assertEqual(p.returncode, 2)
            self.assertEqual(p.stdout, b"")


if __name__ == "__main__":
    unittest.main()
