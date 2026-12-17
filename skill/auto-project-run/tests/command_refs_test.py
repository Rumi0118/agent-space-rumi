import os
import re
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
ASSET = os.path.normpath(os.path.join(HERE, ".."))
ROOT = os.path.normpath(os.path.join(HERE, "..", "..", ".."))
COMMAND = os.path.join(ROOT, "commands", "auto-project-run.md")

QUOTE_2026_12_16 = [
    "\u5e6b\u6211\u4fee\u6539 /home/jenkins/agent-space-rumi/commands/auto-project-run.md \u7684\u884c\u70ba",
    "\u539f\u672c\u662f\u6383\u63cf\u5168\u90e8",
    "\u7136\u5f8c --run \u662f\u8dd1\u5168\u90e8",
    "--run \u5c31\u62ff\u6389",
    "\"/auto-project-run project\" \u5c31\u662f\u5f9e project \u88e1\u9762\u5e6b\u6211\u6311\u4e00\u9805 item \u51fa\u4f86\u57f7\u884c",
]


def read(path):
    with open(path, encoding="utf-8") as f:
        return f.read()


class CommandRefsTest(unittest.TestCase):
    def setUp(self):
        self.cmd = read(COMMAND)

    def test_no_run_flag(self):
        self.assertNotIn("--run", self.cmd)
        self.assertIsNone(re.search(r"review-\d|run-\d", self.cmd))
        self.assertNotIn("review \u6a21\u5f0f", self.cmd)

    def test_picks_one_item(self):
        for prefix in ("todo-", "contract-", "plan-", "execute-", "qa-"):
            self.assertIn(prefix, self.cmd)
        self.assertIn("\u6311\u4e00\u9805", self.cmd)
        self.assertIn("/project-run", self.cmd)
        self.assertIn("\u4e0d\u56de\u982d\u6311\u4e0b\u4e00\u9805", self.cmd)
        self.assertNotIn("\u57f7\u884c\u6307\u793a", self.cmd)

    def test_routes_to_shared_mechanisms(self):
        self.assertIn("[[project-run]]", self.cmd)
        self.assertIn("SKILL \u7b2c 6 \u7bc0", self.cmd)
        self.assertIn("synology-git-backend", self.cmd)

    def test_asset_ships_no_script_or_hook(self):
        self.assertFalse(os.path.exists(os.path.join(ASSET, "script")))
        self.assertFalse(os.path.exists(os.path.join(ASSET, "hooks")))
        top = sorted(os.listdir(HERE))
        self.assertEqual([n for n in top if n.endswith(".py")], ["command_refs_test.py"])

    def test_asset_holds_no_archive_mechanism(self):
        for dirpath, _dirs, files in os.walk(ASSET):
            for name in files:
                self.assertNotIn(name, ("archive_item.py", "check_archive_prefixes.py"))

    def test_user_prompt_holds_the_quote_verbatim(self):
        text = read(os.path.join(ASSET, "USER-PROMPT.md"))
        for line in QUOTE_2026_12_16:
            self.assertIn(line, text)


if __name__ == "__main__":
    unittest.main()
