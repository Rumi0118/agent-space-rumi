import os, subprocess, sys, tempfile, shutil, unittest

HERE = os.path.dirname(os.path.abspath(__file__))
SCRIPT_DIR = os.environ.get("CCRS_SCRIPT_DIR") or os.path.join(HERE, "..", "script")
SCRIPT = os.path.join(SCRIPT_DIR, "check_block.py")
FIXTURE = os.path.join(HERE, "fixture", "gate")

P = "close-check-rumi-item-"
EXPECTED = [
    ("OK", P + "20261021-100000-aaaa-good-check.md"),
    ("OK", P + "20261021-100100-bbbb-good-manual.md"),
    ("FAIL", P + "20261021-100200-cccc-no-block.md"),
    ("FAIL", P + "20261021-100300-dddd-bad-whitelist.md"),
    ("FAIL", P + "20261021-100400-eeee-empty-block.md"),
    ("FAIL", P + "20261021-100500-ffff-bad-condition.md"),
]


def snapshot(root):
    out = {}
    for base, _d, files in os.walk(root):
        for name in files:
            with open(os.path.join(base, name), "rb") as fh:
                out[os.path.relpath(os.path.join(base, name), root)] = fh.read()
    return out


def run(args, cwd):
    return subprocess.run([sys.executable, "-I", SCRIPT] + args, cwd=cwd,
                          stdin=subprocess.DEVNULL, stdout=subprocess.PIPE,
                          stderr=subprocess.PIPE, timeout=60)


class GateTest(unittest.TestCase):
    def setUp(self):
        self.work = tempfile.mkdtemp(prefix="gate")
        self.items = os.path.join(self.work, "items")
        shutil.copytree(FIXTURE, self.items)

    def tearDown(self):
        shutil.rmtree(self.work, ignore_errors=True)

    def rows(self, p):
        return [tuple(r.split("\t")[:2]) for r in p.stdout.decode().splitlines()]

    def test_default_cutoff(self):
        before = snapshot(self.work)
        p = run([self.items], self.work)
        self.assertEqual(p.returncode, 1)
        self.assertEqual(self.rows(p), EXPECTED)
        for line in p.stdout.decode().splitlines():
            self.assertEqual(len(line.split("\t")), 3)
        err = p.stderr.decode()
        self.assertIn("enforced=6", err)
        self.assertIn("fail=4", err)
        self.assertIn("skipped=2", err)
        self.assertNotIn("Traceback", err)
        self.assertEqual(snapshot(self.work), before)

    def test_reasons(self):
        p = run([self.items], self.work)
        text = p.stdout.decode()
        self.assertIn("NO-BLOCK", text)
        self.assertIn("command not allowed", text)
        self.assertIn("empty block", text)
        self.assertIn("unknown condition", text)

    def test_all_pass_exit_zero(self):
        for name in os.listdir(self.items):
            if "-cccc-" in name or "-dddd-" in name or "-eeee-" in name or "-ffff-" in name:
                os.remove(os.path.join(self.items, name))
        p = run([self.items], self.work)
        self.assertEqual(p.returncode, 0)
        self.assertEqual(self.rows(p), EXPECTED[:2])

    def test_from_option_enforces_older_items(self):
        p = run([self.items, "--from", "20261008-000000"], self.work)
        self.assertEqual(p.returncode, 1)
        names = [r[1] for r in self.rows(p)]
        self.assertIn(P + "20261008-162500-7b3e-old-no-block.md", names)
        self.assertNotIn("close-check-rumi-item-0043-legacy.md", names)
        self.assertIn("skipped=1", p.stderr.decode())

    def test_only_option_limits_to_named_files(self):
        only = P + "20261021-100200-cccc-no-block.md"
        p = run([self.items, "--only", only], self.work)
        self.assertEqual(p.returncode, 1)
        self.assertEqual(self.rows(p), [("FAIL", only)])
        ok = P + "20261021-100000-aaaa-good-check.md"
        p = run([self.items, "--only", ok], self.work)
        self.assertEqual(p.returncode, 0)
        self.assertEqual(self.rows(p), [("OK", ok)])

    def test_checks_are_not_executed(self):
        marker = os.path.join(self.work, "ran.txt").replace("\\", "/")
        path = os.path.join(self.items, P + "20261021-110000-abcd-would-write.md")
        with open(path, "w") as fh:
            fh.write("```reverify\ncheck: ls " + marker + "\nstill-true-if: exit0\n```\n")
        p = run([self.items], self.work)
        self.assertFalse(os.path.exists(marker))
        self.assertIn(("OK", os.path.basename(path)), self.rows(p))

    def test_bad_arguments(self):
        for args in ([], [os.path.join(self.work, "missing")], [self.items, "--from"], [self.items, "--bogus"]):
            p = run(args, self.work)
            self.assertEqual(p.returncode, 2)
            self.assertEqual(p.stdout, b"")


if __name__ == "__main__":
    unittest.main()
