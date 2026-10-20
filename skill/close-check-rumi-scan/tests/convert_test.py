import os, shutil, subprocess, sys, tempfile, unittest

HERE = os.path.dirname(os.path.abspath(__file__))
SCRIPT_DIR = os.environ.get("CCRS_SCRIPT_DIR") or os.path.join(HERE, "..", "script")
SCRIPT = os.path.join(SCRIPT_DIR, "convert_block.py")
FIXTURE = os.path.join(HERE, "fixture", "convert")

EXTRACT = [
    "1\tok\tgit -C ~/.claude/agent-space-rumi status --short",
    "2\tok\tls ~/.claude/skills/foo",
    "3\tssh\tssh nas \"ls x\"",
    "4\tunsafe\tls items/x.md",
    "5\tunsafe\tgrep -c needle /home/jenkins/a.md",
    "6\tdenied\tpowershell -File x.ps1",
]

BLOCK = """```reverify
check: git -C ~/.claude/agent-space-rumi status --short
still-true-if: nonempty
manual: unclear condition
manual: needs ssh
manual: local path not portable
manual: command not allowed
```
"""


def run(args, cwd):
    return subprocess.run([sys.executable, "-I", SCRIPT] + args, cwd=cwd,
                          stdin=subprocess.DEVNULL, stdout=subprocess.PIPE,
                          stderr=subprocess.PIPE, timeout=60)


class ConvertTest(unittest.TestCase):
    def setUp(self):
        self.work = tempfile.mkdtemp(prefix="conv")
        shutil.copytree(FIXTURE, os.path.join(self.work, "f"))
        self.f = os.path.join(self.work, "f")

    def tearDown(self):
        shutil.rmtree(self.work, ignore_errors=True)

    def path(self, name):
        return os.path.join(self.f, name)

    def read(self, name):
        with open(self.path(name), "rb") as fh:
            return fh.read().decode("utf-8")

    def test_extract(self):
        before = self.read("legacy-ok.md")
        p = run(["extract", self.path("legacy-ok.md")], self.work)
        self.assertEqual(p.returncode, 0)
        self.assertEqual(p.stdout.decode().splitlines(), EXTRACT)
        self.assertEqual(self.read("legacy-ok.md"), before)
        self.assertNotIn("Traceback", p.stderr.decode())

    def test_extract_no_commands(self):
        p = run(["extract", self.path("nocmd.md")], self.work)
        self.assertEqual(p.returncode, 0)
        self.assertEqual(p.stdout, b"")

    def test_cases_only_ok_commands_with_context(self):
        p = run(["cases", self.path("legacy-ok.md"), self.path("nocmd.md")], self.work)
        self.assertEqual(p.returncode, 0)
        lines = p.stdout.decode().splitlines()
        self.assertEqual(lines[0], "### legacy-ok.md")
        rows = [l.split("\t") for l in lines[1:] if not l.startswith("###")]
        self.assertEqual([r[0] for r in rows], ["1", "2"])
        self.assertEqual(rows[0][1], "git -C ~/.claude/agent-space-rumi status --short")
        self.assertIn("is empty means solved", rows[0][2])
        self.assertIn("### nocmd.md", lines)

    def test_assemble(self):
        p = run(["assemble", self.path("legacy-ok.md"), self.path("directions.tsv")], self.work)
        self.assertEqual(p.returncode, 0)
        self.assertEqual(p.stdout.decode(), BLOCK)

    def test_assemble_bad_direction_becomes_manual(self):
        d = self.path("d2.tsv")
        with open(d, "w") as fh:
            fh.write("legacy-ok.md\t1\tcontains foo\nlegacy-ok.md\t2\tnonempty\n")
        p = run(["assemble", self.path("legacy-ok.md"), d], self.work)
        out = p.stdout.decode()
        self.assertNotIn("contains foo", out)
        self.assertIn("check: ls ~/.claude/skills/foo\nstill-true-if: nonempty\n", out)
        self.assertIn("manual: unclear condition", out)

    def test_assemble_no_commands(self):
        d = self.path("empty.tsv")
        open(d, "w").close()
        p = run(["assemble", self.path("nocmd.md"), d], self.work)
        self.assertEqual(p.stdout.decode(), "```reverify\nmanual: no mechanical recheck method\n```\n")

    def test_apply_appends_and_keeps_original(self):
        before = self.read("legacy-ok.md")
        p = run(["apply", self.path("legacy-ok.md"), self.path("directions.tsv")], self.work)
        self.assertEqual(p.returncode, 0)
        self.assertIn("APPLIED", p.stdout.decode())
        after = self.read("legacy-ok.md")
        self.assertTrue(after.startswith(before))
        self.assertTrue(after.endswith(BLOCK))
        p2 = run(["apply", self.path("legacy-ok.md"), self.path("directions.tsv")], self.work)
        self.assertEqual(p2.returncode, 0)
        self.assertIn("SKIP", p2.stdout.decode())
        self.assertEqual(self.read("legacy-ok.md"), after)

    def test_apply_skips_item_with_block(self):
        before = self.read("hasblock.md")
        p = run(["apply", self.path("hasblock.md"), self.path("directions.tsv")], self.work)
        self.assertEqual(p.returncode, 0)
        self.assertIn("SKIP", p.stdout.decode())
        self.assertEqual(self.read("hasblock.md"), before)

    def test_applied_block_passes_reverify(self):
        run(["apply", self.path("nocmd.md"), self.path("directions.tsv")], self.work)
        sys.path.insert(0, SCRIPT_DIR)
        import reverify
        text = self.read("nocmd.md")
        has, blocks = reverify.extract_blocks(text)
        checks, manuals, errors = reverify.parse_lines(blocks)
        self.assertTrue(has)
        self.assertEqual((checks, errors), ([], []))
        self.assertEqual(manuals, ["no mechanical recheck method"])

    def test_bad_arguments(self):
        for args in ([], ["bogus"], ["extract"], ["extract", self.path("missing.md")],
                     ["assemble", self.path("nocmd.md")], ["apply", self.path("nocmd.md")]):
            p = run(args, self.work)
            self.assertEqual(p.returncode, 2, args)
            self.assertEqual(p.stdout, b"", args)


if __name__ == "__main__":
    unittest.main()
