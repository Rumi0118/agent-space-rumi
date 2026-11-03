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


RT_STATE = (
    "# STATE\n\n## phase\n\n| phase | item |\n|---|---|\n"
    "| 1 | [`done-p.md`](runtime/archive/done-p.md) |\n\n"
    "## pending\n\n| item | note | file |\n|---|---|---|\n"
    "| Task a | n | [runtime/items/todo-a.md](runtime/items/todo-a.md) |\n"
    "| Task b | n | [runtime/items/todo-b/item.md](runtime/items/todo-b/item.md) |\n\n"
    "## done (1 \u9805)\n\n| \u65e5\u671f | item | \u7d50\u6848\u4f9d\u64da |\n|---|---|---|\n"
    "| 2026-10-01 | [`done-x.md`](runtime/archive/done-x.md) | old |\n"
)


class RuntimeLayoutTest(unittest.TestCase):
    def setUp(self):
        self._tmp = tempfile.TemporaryDirectory()
        self.root = self._tmp.name
        write(self.root + "/STATE.md", RT_STATE)
        write(self.root + "/runtime/items/todo-a.md", "see [b](todo-b/item.md)\n")
        write(self.root + "/runtime/items/todo-b/item.md", "dir item\n")
        write(self.root + "/runtime/archive/done-x.md", "x\n")
        write(self.root + "/runtime/archive/done-p.md", "p\n")
        write(self.root + "/runtime/archive/done-todo-r.md", "r\n")
        write(self.root + "/runtime/archive/done-todo-d/item.md", "d\n")

    def tearDown(self):
        self._tmp.cleanup()

    def run_script(self, *args):
        return subprocess.run([sys.executable, "-I", SCRIPT, self.root] + list(args),
                              capture_output=True, text=True)

    def test_base_inferred_file_form(self):
        r = self.run_script("a", "merged")
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertTrue(os.path.isfile(self.root + "/runtime/archive/done-a.md"))
        self.assertFalse(os.path.exists(self.root + "/runtime/items/todo-a.md"))
        state = read(self.root + "/STATE.md")
        self.assertNotIn("runtime/items/todo-a.md", state)
        self.assertIn("runtime/items/todo-b/item.md", state)
        self.assertIn("(runtime/archive/done-a.md)", state)

    def test_row_follows_header_column_order(self):
        self.assertEqual(self.run_script("a", "merged").returncode, 0)
        rows = [l for l in read(self.root + "/STATE.md").split("\n") if "done-a.md" in l]
        self.assertEqual(len(rows), 1)
        cells = [c.strip() for c in rows[0].strip().strip("|").split("|")]
        self.assertRegex(cells[0], r"^\d{4}-\d{2}-\d{2}$")
        self.assertEqual(cells[1], "[`done-a.md`](runtime/archive/done-a.md)")
        self.assertEqual(cells[2], "merged")

    def test_phase_table_untouched(self):
        self.assertEqual(self.run_script("a", "basis").returncode, 0)
        state = read(self.root + "/STATE.md")
        self.assertIn("| 1 | [`done-p.md`](runtime/archive/done-p.md) |", state)
        self.assertEqual(len([l for l in state.split("\n") if "done-a.md" in l]), 1)

    def test_dir_form_and_explicit_base(self):
        r = self.run_script("b", "basis", "--base", "runtime")
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertTrue(os.path.isfile(self.root + "/runtime/archive/done-b/item.md"))
        self.assertIn("(runtime/archive/done-b/item.md)", read(self.root + "/STATE.md"))
        self.assertIn("done-b/item.md", read(self.root + "/runtime/items/todo-a.md"))

    def test_bad_explicit_base(self):
        before = read(self.root + "/STATE.md")
        self.assertEqual(self.run_script("a", "basis", "--base", "nowhere").returncode, 2)
        self.assertEqual(read(self.root + "/STATE.md"), before)

    def test_rename_file(self):
        write(self.root + "/STATE.md", RT_STATE.replace(
            "| 1 | [`done-p.md`](runtime/archive/done-p.md) |",
            "| 1 | [`done-todo-r.md`](runtime/archive/done-todo-r.md) |"))
        before_rows = read(self.root + "/STATE.md").count("\n")
        r = self.run_script("r", "--rename")
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertTrue(os.path.isfile(self.root + "/runtime/archive/done-r.md"))
        self.assertFalse(os.path.exists(self.root + "/runtime/archive/done-todo-r.md"))
        state = read(self.root + "/STATE.md")
        self.assertNotIn("(runtime/archive/done-todo-r.md)", state)
        self.assertIn("(runtime/archive/done-r.md)", state)
        self.assertEqual(state.count("\n"), before_rows)

    def test_rename_dir(self):
        r = self.run_script("d", "--rename")
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertTrue(os.path.isfile(self.root + "/runtime/archive/done-d/item.md"))
        self.assertFalse(os.path.exists(self.root + "/runtime/archive/done-todo-d"))

    def test_rename_missing_or_taken(self):
        before = read(self.root + "/STATE.md")
        self.assertEqual(self.run_script("nope", "--rename").returncode, 1)
        write(self.root + "/runtime/archive/done-r.md", "taken\n")
        self.assertEqual(self.run_script("r", "--rename").returncode, 1)
        self.assertTrue(os.path.isfile(self.root + "/runtime/archive/done-todo-r.md"))
        self.assertEqual(read(self.root + "/STATE.md"), before)


SUMMARY_STATE = (
    "# STATE\n\n## done\n\n| \u9805\u76ee | \u6458\u8981 | \u6a94\u6848 |\n|---|---|---|\n"
    "| Old task | 2026-10-01 done: old | [archive/done-x.md](archive/done-x.md) |\n\n"
    "## pending\n\n| \u9805\u76ee | \u4e00\u53e5\u8a71 | \u6a94\u6848 |\n|---|---|---|\n"
    "| Task a title | n | [items/todo-a.md](items/todo-a.md) |\n"
)


class SummaryFileLayoutTest(unittest.TestCase):
    def test_done_row_uses_title_summary_and_file_link(self):
        with tempfile.TemporaryDirectory() as root:
            write(root + "/STATE.md", SUMMARY_STATE)
            write(root + "/items/todo-a.md", "a\n")
            write(root + "/archive/done-x.md", "x\n")
            r = subprocess.run([sys.executable, "-I", SCRIPT, root, "a", "proof here", "--base", ""],
                               capture_output=True, text=True)
            self.assertEqual(r.returncode, 0, r.stderr)
            text = read(root + "/STATE.md")
            rows = [ln for ln in text.split("\n") if "archive/done-a.md" in ln]
            self.assertEqual(len(rows), 1, text)
            cells = [c.strip() for c in rows[0].strip().strip("|").split("|")]
            self.assertEqual(cells[0], "Task a title")
            self.assertTrue(cells[1].endswith(" proof here") and cells[1][:2] == "20", cells[1])
            self.assertEqual(cells[2], "[archive/done-a.md](archive/done-a.md)")
            self.assertNotIn("items/todo-a.md", text)


if __name__ == "__main__":
    unittest.main()
