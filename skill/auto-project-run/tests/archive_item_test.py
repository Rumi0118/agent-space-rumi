import os
import subprocess
import sys
import tempfile
import unittest

SCRIPT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "script", "archive_item.py")

STATE = (
    "# STATE\n\n## done\n\n| \u9805\u76ee | \u5b8c\u6210\u65e5\u671f | \u8aaa\u660e |\n|---|---|---|\n"
    "| [`done-x.md`](archive/done-x.md) | 2026-10-01 | old |\n\n"
    "## pending\n\n| item | note | file |\n|---|---|---|\n"
    "| Task a | n | [items/todo-a.md](items/todo-a.md) |\n"
    "| Task b | n | [items/todo-b/item.md](items/todo-b/item.md) |\n"
    "| Task c | n | [items/todo-c.md](items/todo-c.md) |\n"
)


COUNTED = (
    "# STATE\n\n## done (1 \u9805)\n\n| \u9805\u76ee | \u5b8c\u6210\u65e5\u671f | \u8aaa\u660e |\n|---|---|---|\n"
    "| [`done-x.md`](archive/done-x.md) | 2026-10-01 | old |\n\n"
    "## pending (3 \u9805)\n\n| item | note | file |\n|---|---|---|\n"
    "| Task a | n | [items/todo-a.md](items/todo-a.md) |\n"
    "| Task b | n | [items/todo-b/item.md](items/todo-b/item.md) |\n"
    "| Task c | n | [items/todo-c.md](items/todo-c.md) |\n"
)


def write(path, text):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8", newline="") as fh:
        fh.write(text)


def read(path):
    with open(path, encoding="utf-8", newline="") as fh:
        return fh.read()


class ArchiveItemTest(unittest.TestCase):
    def setUp(self):
        self._tmp = tempfile.TemporaryDirectory()
        self.root = self._tmp.name
        write(self.root + "/STATE.md", STATE)
        write(self.root + "/items/todo-a.md", "see [c](todo-c.md)\n")
        write(self.root + "/items/todo-b/item.md", "dir item\n")
        write(self.root + "/items/todo-c.md", "refs [a](todo-a.md)\n")
        write(self.root + "/archive/done-x.md", "x\n")

    def tearDown(self):
        self._tmp.cleanup()

    def run_script(self, slug, basis="basis", *extra):
        return subprocess.run([sys.executable, "-I", SCRIPT, self.root, slug, basis] + list(extra),
                              capture_output=True, text=True)

    def test_file_form(self):
        r = self.run_script("a", "merged")
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertTrue(os.path.isfile(self.root + "/archive/done-a.md"))
        self.assertFalse(os.path.exists(self.root + "/items/todo-a.md"))
        state = read(self.root + "/STATE.md")
        self.assertNotIn("items/todo-a.md", state)
        self.assertIn("(archive/done-a.md)", state)
        self.assertIn("merged", state)
        self.assertIn("items/todo-b/item.md", state)
        self.assertIn("done-a.md", read(self.root + "/items/todo-c.md"))

    def test_dir_form(self):
        r = self.run_script("b")
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertTrue(os.path.isfile(self.root + "/archive/done-b/item.md"))
        self.assertIn("(archive/done-b/item.md)", read(self.root + "/STATE.md"))

    def test_rerun_fails(self):
        self.assertEqual(self.run_script("a").returncode, 0)
        before = read(self.root + "/STATE.md")
        self.assertNotEqual(self.run_script("a").returncode, 0)
        self.assertEqual(read(self.root + "/STATE.md"), before)

    def test_missing_item(self):
        before = read(self.root + "/STATE.md")
        self.assertNotEqual(self.run_script("nope").returncode, 0)
        self.assertEqual(read(self.root + "/STATE.md"), before)

    def test_target_exists(self):
        write(self.root + "/archive/done-a.md", "taken\n")
        before = read(self.root + "/STATE.md")
        self.assertNotEqual(self.run_script("a").returncode, 0)
        self.assertEqual(read(self.root + "/STATE.md"), before)
        self.assertTrue(os.path.isfile(self.root + "/items/todo-a.md"))

    def test_no_state_row(self):
        write(self.root + "/items/todo-d.md", "d\n")
        before = read(self.root + "/STATE.md")
        r = self.run_script("d")
        self.assertEqual(r.returncode, 1)
        self.assertEqual(read(self.root + "/STATE.md"), before)
        self.assertTrue(os.path.isfile(self.root + "/items/todo-d.md"))

    def test_bad_args(self):
        r = subprocess.run([sys.executable, "-I", SCRIPT, self.root, "a", "bad|basis"],
                           capture_output=True, text=True)
        self.assertEqual(r.returncode, 2)

    def test_heading_counts_follow_rows(self):
        write(self.root + "/STATE.md", COUNTED)
        r = self.run_script("a", "merged")
        self.assertEqual(r.returncode, 0, r.stderr)
        state = read(self.root + "/STATE.md")
        self.assertIn("## done (2 \u9805)", state)
        self.assertIn("## pending (2 \u9805)", state)

    def test_wrong_heading_counts_are_corrected(self):
        write(self.root + "/STATE.md", COUNTED.replace("(3 \u9805)", "(9 \u9805)"))
        r = self.run_script("b")
        self.assertEqual(r.returncode, 0, r.stderr)
        state = read(self.root + "/STATE.md")
        self.assertIn("## done (2 \u9805)", state)
        self.assertIn("## pending (2 \u9805)", state)

    def test_prefix_dropped(self):
        r = self.run_script("a", "premise gone 2026-10-22", "--prefix", "dropped")
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertTrue(os.path.isfile(self.root + "/archive/dropped-a.md"))
        self.assertFalse(os.path.exists(self.root + "/archive/done-a.md"))
        state = read(self.root + "/STATE.md")
        self.assertIn("(archive/dropped-a.md)", state)
        self.assertNotIn("items/todo-a.md", state)
        self.assertIn("(dropped-a.md)", read(self.root + "/items/todo-c.md").replace("../archive/", ""))

    def test_prefix_merged_dir_form(self):
        r = self.run_script("b", "folded into todo-c", "--prefix", "merged")
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertTrue(os.path.isfile(self.root + "/archive/merged-b/item.md"))
        self.assertIn("(archive/merged-b/item.md)", read(self.root + "/STATE.md"))

    def test_prefix_done_explicit(self):
        r = self.run_script("a", "basis", "--prefix", "done")
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertTrue(os.path.isfile(self.root + "/archive/done-a.md"))

    def test_prefix_target_exists(self):
        write(self.root + "/archive/dropped-a.md", "taken\n")
        before = read(self.root + "/STATE.md")
        self.assertNotEqual(self.run_script("a", "basis", "--prefix", "dropped").returncode, 0)
        self.assertEqual(read(self.root + "/STATE.md"), before)
        self.assertTrue(os.path.isfile(self.root + "/items/todo-a.md"))

    def test_bad_prefix(self):
        before = read(self.root + "/STATE.md")
        for bad in ("execute", "done-x", ""):
            self.assertEqual(self.run_script("a", "basis", "--prefix", bad).returncode, 2)
        self.assertEqual(read(self.root + "/STATE.md"), before)
        self.assertTrue(os.path.isfile(self.root + "/items/todo-a.md"))

    def test_script_is_ascii(self):
        with open(SCRIPT, "rb") as fh:
            fh.read().decode("ascii")


if __name__ == "__main__":
    unittest.main()
