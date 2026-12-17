import os
import re
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
ASSET = os.path.normpath(os.path.join(HERE, ".."))
ROOT = os.path.normpath(os.path.join(HERE, "..", "..", ".."))
COMMAND = os.path.join(ROOT, "commands", "auto-project-run.md")

QUOTE_2026_12_16 = [
    "幫我修改 /home/jenkins/agent-space-rumi/commands/auto-project-run.md 的行為",
    "原本是掃描全部",
    "然後 --run 是跑全部",
    "--run 就拿掉",
    "\"/auto-project-run project\" 就是從 project 裡面幫我挑一項 item 出來執行",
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
        self.assertNotIn("review 模式", self.cmd)

    def test_picks_one_item(self):
        for prefix in ("todo-", "contract-", "plan-", "execute-", "qa-"):
            self.assertIn(prefix, self.cmd)
        self.assertIn("挑一項", self.cmd)
        self.assertIn("/project-run", self.cmd)
        self.assertIn("不回頭挑下一項", self.cmd)
        self.assertNotIn("執行指示", self.cmd)

    def test_routes_to_shared_mechanisms(self):
        self.assertIn("[[project-run]]", self.cmd)
        self.assertIn("SKILL 第 6 節", self.cmd)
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
