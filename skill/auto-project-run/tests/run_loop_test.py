import os
import sys
import unittest

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "script"))
import run_loop  # noqa: E402


def fake(outputs):
    # Invoke stub that returns the given (rc, text) pairs in order and records prompts.
    calls = []

    def invoke(prompt, n):
        calls.append(prompt)
        return outputs[n - 1]
    return invoke, calls


class RunLoopTest(unittest.TestCase):
    def go(self, outputs):
        invoke, calls = fake(outputs)
        lines = []
        rc = run_loop.run_loop("/home/jenkins/p", invoke, lines.append)
        return rc, lines, calls

    def test_runs_until_none(self):
        rc, lines, calls = self.go([
            (0, "work\nAUTO-RUN-ONE DONE /home/jenkins/p/items/todo-a.md\n"),
            (0, "AUTO-RUN-ONE RULING /home/jenkins/p/items/todo-b.md\n"),
            (0, "AUTO-RUN-ONE BLOCKED /home/jenkins/p/items/todo-c.md\n"),
            (0, "nothing left\nAUTO-RUN-ONE NONE\n"),
        ])
        self.assertEqual(rc, 0)
        self.assertEqual(len(calls), 4)
        self.assertTrue(all(c == "/auto-project-run /home/jenkins/p --run --one" for c in calls))
        self.assertEqual(lines[0], "ITEM 1 DONE /home/jenkins/p/items/todo-a.md")
        self.assertEqual(lines[-1], "LOOP-END none-runnable runs=3")

    def test_stops_without_result_line(self):
        rc, lines, calls = self.go([(0, "Want me to go ahead?\n")])
        self.assertEqual(rc, 1)
        self.assertEqual(lines, ["LOOP-STOP no-result run=1 rc=0"])

    def test_stops_on_nonzero_exit(self):
        rc, lines, _ = self.go([(1, "AUTO-RUN-ONE DONE /x\n")])
        self.assertEqual(rc, 1)
        self.assertTrue(lines[0].startswith("LOOP-STOP no-result"))

    def test_stops_when_item_repeats(self):
        rc, lines, calls = self.go([
            (0, "AUTO-RUN-ONE BLOCKED /home/jenkins/p/items/todo-a.md\n"),
            (0, "AUTO-RUN-ONE BLOCKED /home/jenkins/p/items/todo-a.md\n"),
        ])
        self.assertEqual(rc, 1)
        self.assertEqual(lines[-1], "LOOP-STOP repeated /home/jenkins/p/items/todo-a.md")
        self.assertEqual(len(calls), 2)

    def test_last_result_line_wins(self):
        self.assertEqual(run_loop.parse_result("AUTO-RUN-ONE DONE /a\nAUTO-RUN-ONE NONE\n"), ("NONE", ""))
        self.assertIsNone(run_loop.parse_result("AUTO-RUN-ONE MAYBE /a\n"))


if __name__ == "__main__":
    unittest.main()
