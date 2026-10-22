import os
import subprocess
import sys
import tempfile
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
CHECK = os.path.join(HERE, "..", "script", "check_archive_prefixes.py")
ASSET_SET = os.path.join(os.path.expanduser("~"), ".claude", "skills", "asset-set", "SKILL.md")

TEXT = (
    "version: v9.9.9\n\n**Archive-only prefixes.** more.\n"
    "    - `merged-<slug>`: folded.\n    - `dropped-<slug>`: gone.\n"
)


def run(*args):
    return subprocess.run([sys.executable, "-I", CHECK] + list(args), capture_output=True, text=True)


class CheckArchivePrefixesTest(unittest.TestCase):
    def setUp(self):
        self._tmp = tempfile.TemporaryDirectory()
        self.dir = self._tmp.name

    def tearDown(self):
        self._tmp.cleanup()

    def put(self, name, text):
        path = os.path.join(self.dir, name)
        with open(path, "w", encoding="utf-8", newline="") as fh:
            fh.write(text)
        return path

    def test_current_asset_set_matches(self):
        r = run("--asset-set", ASSET_SET)
        self.assertEqual(r.returncode, 0, r.stdout + r.stderr)

    def test_fixture_matches(self):
        self.assertEqual(run("--asset-set", self.put("a.md", TEXT)).returncode, 0)

    def test_extra_upstream_prefix_is_drift(self):
        text = TEXT + "    - `superseded-<slug>`: replaced.\n"
        r = run("--asset-set", self.put("a.md", text))
        self.assertEqual(r.returncode, 1, r.stdout)
        self.assertIn("superseded", r.stdout)

    def test_removed_upstream_prefix_is_drift(self):
        r = run("--asset-set", self.put("a.md", TEXT.replace("    - `dropped-<slug>`: gone.\n", "")))
        self.assertEqual(r.returncode, 1, r.stdout)

    def test_unparsable_asset_set(self):
        self.assertEqual(run("--asset-set", self.put("a.md", "nothing here\n")).returncode, 3)
        self.assertEqual(run("--asset-set", os.path.join(self.dir, "missing.md")).returncode, 3)

    def test_unparsable_script(self):
        r = run("--asset-set", self.put("a.md", TEXT), "--script", self.put("s.py", "x = 1\n"))
        self.assertEqual(r.returncode, 3)

    def test_script_is_ascii(self):
        with open(CHECK, "rb") as fh:
            fh.read().decode("ascii")


if __name__ == "__main__":
    unittest.main()
