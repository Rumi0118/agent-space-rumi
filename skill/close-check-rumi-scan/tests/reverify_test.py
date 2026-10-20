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


def item(*pairs):
    lines = ["# t", "", "```reverify"]
    for cmd, cond in pairs:
        lines += ["check: " + cmd, "still-true-if: " + cond]
    lines += ["```", ""]
    return "\n".join(lines)


class CheckNotRunTest(unittest.TestCase):
    """A check that did not run cleanly must never be judged RESOLVED."""

    def setUp(self):
        self.work = tempfile.mkdtemp(prefix="rvn")
        os.makedirs(os.path.join(self.work, "items"))
        shutil.copytree(os.path.join(FIXTURE, "world"), os.path.join(self.work, "world"))
        self.home = os.path.join(self.work, "home")
        os.makedirs(self.home)
        with open(os.path.join(self.home, "mine.txt"), "w") as fh:
            fh.write("x\n")

    def tearDown(self):
        shutil.rmtree(self.work, ignore_errors=True)

    def result(self, *pairs):
        with open(os.path.join(self.work, "items", "todo-x.md"), "w") as fh:
            fh.write(item(*pairs))
        env = dict(os.environ, HOME=self.home, USERPROFILE=self.home)
        p = subprocess.run([sys.executable, "-I", SCRIPT, os.path.join(self.work, "items")],
                           cwd=self.work, env=env, stdin=subprocess.DEVNULL,
                           stdout=subprocess.PIPE, stderr=subprocess.PIPE, timeout=120)
        self.assertEqual(p.returncode, 0)
        return p.stdout.decode().split("\t")[0]

    def test_existing_path_ran_condition_false_is_resolved(self):
        self.assertEqual(self.result(("ls world/present.txt", "exit-nonzero")), "RESOLVED")

    def test_existing_path_condition_true_is_still_true(self):
        self.assertEqual(self.result(("ls world/present.txt", "exit0")), "STILL-TRUE")

    def test_missing_path_not_resolved(self):
        for cmd, cond in (("ls world/nope.txt", "exit0"), ("cat world/nope.txt", "nonempty"),
                          ("head -n 1 world/nope.txt", "contains abc"), ("wc -l world/nope.txt", "nonempty")):
            self.assertEqual(self.result((cmd, cond)), "ERROR", cmd)

    def test_missing_path_absence_check_still_true(self):
        self.assertEqual(self.result(("ls world/nope.txt", "exit-nonzero")), "STILL-TRUE")

    def test_tilde_is_expanded(self):
        self.assertEqual(self.result(("ls ~/mine.txt", "exit0")), "STILL-TRUE")

    def test_tilde_missing_path_not_resolved(self):
        self.assertEqual(self.result(("ls ~/nope-xyz.txt", "exit0")), "ERROR")

    def test_grep_no_match_is_normal(self):
        self.assertEqual(self.result(("grep zzz-no-such-text world/data.txt", "exit0")), "RESOLVED")
        self.assertEqual(self.result(("grep zzz-no-such-text world/data.txt", "exit-nonzero")), "STILL-TRUE")

    def test_grep_missing_file_not_resolved(self):
        self.assertEqual(self.result(("grep abc world/nope.txt", "exit0")), "ERROR")

    def test_test_false_is_normal(self):
        self.assertEqual(self.result(("test -e world/nope.txt", "exit0")), "RESOLVED")
        self.assertEqual(self.result(("test -e world/nope.txt", "exit-nonzero")), "STILL-TRUE")

    def test_git_failure_not_resolved(self):
        self.assertEqual(self.result(("git -C world log -1", "exit0")), "ERROR")


if __name__ == "__main__":
    unittest.main()
