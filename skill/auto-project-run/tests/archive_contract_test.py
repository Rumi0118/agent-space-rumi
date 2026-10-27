"""Contract checks for the archive-prefix mechanism (stdlib only, pure ASCII).

Locks (1) the six generated functions of archive_item.py to their pre-change
source hashes and the stdlib-only / ASCII rules, and (2) the wording of
commands/auto-project-run.md steps 1 and 2 (three prefixes, drift check)."""
import ast
import hashlib
import os
import re
import sys
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
SCRIPT = os.path.join(HERE, "..", "script", "archive_item.py")
COMMAND = os.path.join(HERE, "..", "..", "..", "commands", "auto-project-run.md")

# sha256 (first 16 hex) of each generated function's source, taken at aafd189
# (append_done_row: the /local-item product ap-append-done-row-by-header-2).
SIX = {
    "locate_item": "ea85bda3dcae702b",
    "move_item": "4368cb53ffcc8a8e",
    "remove_pending_row": "f3db2a6355108e1c",
    "append_done_row": "6fdc508c3e3b5162",
    "rewrite_links": "1c64323df967225e",
    "rewrite_links_in_tree": "1c3c09adde56bda1",
}
# "rename to done-<slug>" in Chinese: the old shared sentence for done and dropped.
OLD_SHARED = "改名為 `done-<slug>`"


def read(path):
    with open(path, encoding="utf-8", newline="") as f:
        return f.read()


def section(text, n):
    m = re.search(r"(?ms)^## %d\. .*?(?=^## \d+\. |\Z)" % n, text)
    return m.group(0) if m else ""


class ScriptRules(unittest.TestCase):
    def test_six_functions_unchanged(self):
        src = read(SCRIPT)
        tree = ast.parse(src)
        got = {}
        for node in tree.body:
            if isinstance(node, ast.FunctionDef) and node.name in SIX:
                seg = ast.get_source_segment(src, node)
                got[node.name] = hashlib.sha256(seg.encode()).hexdigest()[:16]
        self.assertEqual(got, SIX)

    def test_pure_ascii(self):
        with open(SCRIPT, "rb") as f:
            data = f.read()
        data.decode("ascii")

    def test_stdlib_only(self):
        tree = ast.parse(read(SCRIPT))
        names = set()
        for node in ast.walk(tree):
            if isinstance(node, ast.Import):
                names.update(a.name.split(".")[0] for a in node.names)
            elif isinstance(node, ast.ImportFrom):
                names.add((node.module or "").split(".")[0])
        self.assertTrue(names <= set(sys.stdlib_module_names), names)

    def test_prefix_constant_present(self):
        self.assertIn("ARCHIVE_PREFIXES", read(SCRIPT))


class CommandWording(unittest.TestCase):
    def setUp(self):
        self.text = read(COMMAND)
        self.s1 = section(self.text, 1)
        self.s2 = section(self.text, 2)

    def test_sections_found(self):
        self.assertTrue(self.s1 and self.s2)

    def test_step1_maps_three_prefixes(self):
        for p in ("`done-`", "`dropped-`", "`merged-`"):
            self.assertIn(p, self.s1)

    def test_step2_uses_three_prefixes_and_flag(self):
        for p in ("`done-`", "`dropped-`", "`merged-`", "--prefix"):
            self.assertIn(p, self.s2)

    def test_old_shared_sentence_gone(self):
        self.assertNotIn(OLD_SHARED, self.text)

    def test_step2_requires_drift_check(self):
        self.assertIn("check_archive_prefixes.py", self.s2)
        self.assertIn("exit 1", self.s2)
        self.assertIn("exit 3", self.s2)

    def test_step1_names_asset_set_section(self):
        self.assertIn("asset-set", self.s1)


if __name__ == "__main__":
    unittest.main()
