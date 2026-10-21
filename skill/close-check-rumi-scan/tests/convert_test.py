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
    "5	nas	nas grep -c needle /home/jenkins/a.md",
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
        self.assertEqual([r[0] for r in rows], ["1", "2", "5"])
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

    def test_nas_conversions(self):
        d = self.path("nas.tsv")
        with open(d, "w") as fh:
            fh.write("legacy-nas.md\t1\texit0\nlegacy-nas.md\t2\tnonempty\n"
                     "legacy-nas.md\t3\texit-nonzero\nlegacy-nas.md\t4\texit0\n"
                     "legacy-nas.md\t5\tempty\n")
        p = run(["extract", self.path("legacy-nas.md")], self.work)
        self.assertEqual(p.stdout.decode().splitlines(), [
            "1\tnas\tnas git -C /home/jenkins/repo status --short",
            "2\tnas\tnas ls /home/jenkins/d | grep alpha",
            "3\tnas\tnas ls /home/jenkins/d | grep beta",
            "4\tnas\tnas cat /home/jenkins/d/a.txt",
            "5\tssh\tssh macmini \"ls /home/jenkins/x\"",
            "6\tssh\tssh nas \"ps aux\"",
            "7\tssh\tssh nas \"ls /home/jenkins/a | wc -l\"",
        ])
        p = run(["assemble", self.path("legacy-nas.md"), d], self.work)
        out = p.stdout.decode()
        self.assertIn("check: nas git -C /home/jenkins/repo status --short\nstill-true-if: exit0\n", out)
        self.assertIn("check: nas ls /home/jenkins/d\nstill-true-if: contains alpha\n", out)
        self.assertIn("check: nas ls /home/jenkins/d\nstill-true-if: not-contains beta\n", out)
        self.assertIn("check: nas cat /home/jenkins/d/a.txt\nstill-true-if: exit0\n", out)
        self.assertIn("manual: needs ssh", out)
        self.assertEqual(out.count("check:"), 4)
        run(["apply", self.path("legacy-nas.md"), d], self.work)
        sys.path.insert(0, SCRIPT_DIR)
        import reverify
        has, blocks = reverify.extract_blocks(self.read("legacy-nas.md"))
        checks, manuals, errors = reverify.parse_lines(blocks)
        self.assertEqual(errors, [])
        for c, _ in checks:
            self.assertEqual(reverify.command_allowed(c), "", c)

    def test_nas_form_rules(self):
        sys.path.insert(0, SCRIPT_DIR)
        import convert_block as cb
        self.assertEqual(cb.nas_form("cd /home/jenkins/r && git log -1"), "nas git -C /home/jenkins/r log -1")
        self.assertEqual(cb.nas_form("cd /home/jenkins/r; git status"), "nas git -C /home/jenkins/r status")
        self.assertEqual(cb.nas_form("cd /home/jenkins/r && git log | head"), "")
        self.assertEqual(cb.nas_form("ls /home/jenkins/d | grep 'x.md'"), "nas ls /home/jenkins/d | grep x.md")
        self.assertEqual(cb.nas_form("ls /home/jenkins/d | wc -l"), "")
        self.assertEqual(cb.nas_form("cat /home/jenkins/a > /tmp/x"), "")
        self.assertEqual(cb.nas_form("cat /home/jenkins/a"), "nas cat /home/jenkins/a")

    def test_reapply_replaces_machine_block_only(self):
        d = self.path("n.tsv")
        with open(d, "w") as fh:
            fh.write("legacy-nas.md\t1\texit0\nlegacy-nas.md\t2\tnonempty\n")
        old = self.read("legacy-nas.md")
        with open(self.path("legacy-nas.md"), "ab") as fh:
            fh.write(b"\n```reverify\nmanual: needs ssh\n```\n")
        stale = self.read("legacy-nas.md")
        p = run(["reapply", self.path("legacy-nas.md"), d], self.work)
        self.assertIn("REAPPLIED", p.stdout.decode())
        new = self.read("legacy-nas.md")
        self.assertTrue(new.startswith(old))
        self.assertNotEqual(new, stale)
        self.assertIn("check: nas ls /home/jenkins/d\nstill-true-if: contains alpha\n", new)
        self.assertEqual(new.count("```reverify"), 1)
        p = run(["reapply", self.path("legacy-nas.md"), d], self.work)
        self.assertIn("UNCHANGED", p.stdout.decode())
        self.assertEqual(self.read("legacy-nas.md"), new)

    def test_reapply_skips_hand_written_block(self):
        before = self.read("hasblock.md")
        p = run(["reapply", self.path("hasblock.md"), self.path("directions.tsv")], self.work)
        self.assertIn("SKIP", p.stdout.decode())
        self.assertEqual(self.read("hasblock.md"), before)
        with open(self.path("hasblock.md"), "ab") as fh:
            fh.write(b"\nmore text after\n")
        p = run(["reapply", self.path("hasblock.md"), self.path("directions.tsv")], self.work)
        self.assertIn("SKIP", p.stdout.decode())

    def test_olddirs(self):
        run(["apply", self.path("legacy-ok.md"), self.path("directions.tsv")], self.work)
        p = run(["olddirs", self.path("legacy-ok.md")], self.work)
        self.assertEqual(p.stdout.decode().splitlines(), ["legacy-ok.md\t1\tnonempty"])

    def test_reapply_never_drops_existing_check(self):
        with open(self.path("legacy-nas.md"), "ab") as fh:
            fh.write(b"\n```reverify\ncheck: ls C:/ClaudeCode\nstill-true-if: exit0\nmanual: needs ssh\n```\n")
        before = self.read("legacy-nas.md")
        d = self.path("n2.tsv")
        with open(d, "w") as fh:
            fh.write("legacy-nas.md\t1\texit0\n")
        p = run(["reapply", self.path("legacy-nas.md"), d], self.work)
        self.assertIn("SKIP", p.stdout.decode())
        self.assertEqual(self.read("legacy-nas.md"), before)

    def test_bad_arguments(self):
        for args in ([], ["bogus"], ["extract"], ["extract", self.path("missing.md")],
                     ["assemble", self.path("nocmd.md")], ["apply", self.path("nocmd.md")]):
            p = run(args, self.work)
            self.assertEqual(p.returncode, 2, args)
            self.assertEqual(p.stdout, b"", args)


if __name__ == "__main__":
    unittest.main()
