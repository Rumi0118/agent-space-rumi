import os
import subprocess
import sys
import tempfile
import unittest

SCRIPT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "script", "list_runnable.py")

EXEC = "## \u57f7\u884c\u6307\u793a\n\n"
RULING = "## \u5f85\u88c1\u6c7a\n\n"
CURRENT = "### 2026-10-30 (review-5)\n\n- goal\n\n"
SUPERSEDED = "### 2026-10-29 (review-5)\uff08\u5df2\u88ab 2026-10-30 \u53d6\u4ee3\uff09\n\n- old goal\n\n"
OPEN = "- [ ] 2026-10-30 stuck\n"
CLOSED = "- [x] 2026-10-29 asked\n  ruling\n"


def write(path, text):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8", newline="") as fh:
        fh.write(text)


class ListRunnableTest(unittest.TestCase):
    def run_script(self, root, *extra):
        proc = subprocess.run([sys.executable, SCRIPT, root] + list(extra),
                              capture_output=True, text=True, encoding="utf-8")
        return proc.returncode, proc.stdout.splitlines()

    def make(self, files, base=""):
        root = tempfile.mkdtemp()
        prefix = base + "/" if base else ""
        write(os.path.join(root, "STATE.md"), "# STATE\n\n| item |\n|---|\n| [a](" + prefix + "items/todo-a.md) |\n")
        os.makedirs(os.path.join(root, prefix + "items"), exist_ok=True)
        for rel, text in files.items():
            write(os.path.join(root, prefix + rel), text)
        return root

    def test_classification(self):
        root = self.make({
            "items/todo-run.md": "# run\n\n- [ ] main todo line is not a ruling\n\n" + EXEC + SUPERSEDED + CURRENT,
            "items/todo-closed.md": "# closed\n\n" + EXEC + CURRENT + RULING + CLOSED,
            "items/todo-open.md": "# open\n\n" + EXEC + CURRENT + RULING + CLOSED + OPEN,
            "items/todo-old.md": "# old\n\n" + EXEC + SUPERSEDED,
            "items/todo-none.md": "# none\n",
            "items/todo-flat.md": "# flat\n\n" + EXEC + "- goal without dated segment\n",
            "items/todo-h4.md": "# h4\n\n" + EXEC + "#" + CURRENT,
            "items/contract-mid.md": "# mid\n\n" + EXEC + CURRENT,
            "items/todo-dir/item.md": "# dir\n\n" + EXEC + CURRENT,
            "items/README.md": EXEC + CURRENT,
            "archive/done-x.md": EXEC + CURRENT,
        })
        code, out = self.run_script(root)
        self.assertEqual(code, 0)
        self.assertEqual(sorted(out), sorted([
            "RUNNABLE items/contract-mid.md",
            "RUNNABLE items/todo-closed.md",
            "RUNNABLE items/todo-dir/item.md",
            "RUNNABLE items/todo-h4.md",
            "RUNNABLE items/todo-run.md",
            "SKIP no-instruction items/todo-flat.md",
            "SKIP no-instruction items/todo-none.md",
            "SKIP no-instruction items/todo-old.md",
            "SKIP open-ruling items/todo-open.md",
            "RUNNABLE-COUNT 5",
            "NEXT: items/contract-mid.md",
        ]))
        self.assertEqual(out[-2], "RUNNABLE-COUNT 5")
        first = [ln for ln in out if ln.startswith("RUNNABLE ")][0]
        self.assertEqual(out[-1], "NEXT: " + first[len("RUNNABLE "):])

    def test_empty_list(self):
        root = self.make({"items/todo-open.md": EXEC + CURRENT + RULING + OPEN})
        code, out = self.run_script(root)
        self.assertEqual((code, out), (0, ["SKIP open-ruling items/todo-open.md", "RUNNABLE-COUNT 0", "NEXT: run-8"]))

    def test_base_subfolder(self):
        root = self.make({"items/todo-a.md": EXEC + CURRENT}, base="runtime")
        code, out = self.run_script(root)
        self.assertEqual((code, out), (0, ["RUNNABLE runtime/items/todo-a.md", "RUNNABLE-COUNT 1", "NEXT: runtime/items/todo-a.md"]))
        code, out = self.run_script(root, "--base", "runtime")
        self.assertEqual(out[-2], "RUNNABLE-COUNT 1")

    def test_bad_arguments(self):
        self.assertEqual(self.run_script(tempfile.mkdtemp())[0], 2)
        proc = subprocess.run([sys.executable, SCRIPT], capture_output=True, text=True)
        self.assertEqual(proc.returncode, 2)


if __name__ == "__main__":
    unittest.main()
