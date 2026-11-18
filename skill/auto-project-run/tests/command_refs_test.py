import os
import re
import subprocess
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
ASSET = os.path.normpath(os.path.join(HERE, ".."))
ROOT = os.path.normpath(os.path.join(HERE, "..", "..", ".."))
COMMAND = os.path.join(ROOT, "commands", "auto-project-run.md")

QUOTE = [
    "/home/jenkins/agent-space-rumi/commands/auto-project-run.md",
    "\u53ea\u662f\u6211\u7fd2\u6163\u7684\u5165\u53e3\uff0c\u7406\u8ad6\u4e0a\u4e0d\u6703\u7d66\u5176\u4ed6\u4eba\u7528",
    "\u6a5f\u5236\u985e\u7684\u61c9\u8a72\u8981\u5728 /home/jenkins/agent-framework",
    "\u5e6b\u6211\u5728\u5be9\u6838\u6aa2\u67e5\u4e00\u4e0b\u6709\u6c92\u6709\u653e\u932f\u4f4d\u7f6e",
    "\u8a18\u6210 item\uff0c\u8ddf\u4e3b item \u4e00\u8d77\u8655\u7406",
    "\u8a18\u5f97\u4f9d\u7167 SPEC \u505a\u4e8b",
    "\u516c\u7528\u6a5f\u5236\u548c\u79c1\u4eba\u7fd2\u6163\u5206\u754c\u5728 SPEC",
    "SPEC \u88e1\u9762\u7684\u5167\u5bb9\u61c9\u8a72\u90fd\u5728  /home/jenkins/agent-framework",
    "\u6211\u81ea\u5df1\u500b\u4eba\u7fd2\u6163\u624d\u6b78\u5230 /home/jenkins/agent-space-rumi/commands/auto-project-run.md",
]


def read(path):
    with open(path, encoding="utf-8") as f:
        return f.read().replace("\r\n", "\n")


def sections(text):
    out = {}
    key = None
    for line in text.split("\n"):
        if line.startswith("## "):
            key = line[3:].strip()
            out[key] = []
        elif key is not None:
            out[key].append(line)
    return {k: "\n".join(v) for k, v in out.items()}


def section_starting(secs, prefix):
    for k, v in secs.items():
        if k.startswith(prefix):
            return v
    raise AssertionError("no section starting with " + prefix)


class CommandRoutingTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.text = read(COMMAND)
        cls.secs = sections(cls.text)

    def test_review2_paths_point_to_framework_project_run(self):
        s = section_starting(self.secs, "review-2")
        self.assertIn("skills/project-run/script/check_archive_prefixes.py", s)
        self.assertIn("skills/project-run/script/archive_item.py", s)
        self.assertNotIn("skill/auto-project-run/script/archive_item.py", self.text)
        self.assertNotIn("skill/auto-project-run/script/check_archive_prefixes.py", self.text)

    def test_review4_points_to_local_item(self):
        s = section_starting(self.secs, "review-4")
        self.assertIn("[[local-queue]]", s)
        self.assertIn("/local-item", s)

    def test_review4_uses_split_all(self):
        s = section_starting(self.secs, "review-4")
        self.assertIn("split-all", s)

    def test_run2_has_no_waiting_rule_and_run3_points_to_handoff(self):
        s2 = section_starting(self.secs, "run-2")
        for word in ("\u5f85\u8655\u7406", "\u8655\u7406\u4e2d", "\u4e0d\u9078", "\u4e0d\u7b49"):
            self.assertNotIn(word, s2)
        s3 = section_starting(self.secs, "run-3")
        self.assertIn("--handoff", s3)
        self.assertIn("[[project-run]]", s3)

    def test_tool_limit_section_points_to_skill_section_6(self):
        s = section_starting(self.secs, "\u5361\u5728\u5de5\u5177\u6216\u898f\u5247\u9650\u5236\u6642")
        self.assertIn("[[project-run]]", s)
        self.assertIn("\u7b2c 6 \u7bc0", s)

    def test_review1_maps_three_prefixes(self):
        s = section_starting(self.secs, "review-1")
        for p in ("`done-`", "`dropped-`", "`merged-`"):
            self.assertIn(p, s)
        self.assertIn("asset-set", s)

    def test_old_shared_sentence_gone(self):
        self.assertNotIn("\u6539\u540d\u70ba `done-<slug>`", self.text)

    def test_review2_requires_drift_check(self):
        s = section_starting(self.secs, "review-2")
        self.assertIn("check_archive_prefixes.py", s)
        self.assertIn("exit 1", s)
        self.assertIn("exit 3", s)
        self.assertIn("[[project-run]]", s)

    def test_run5_is_routing_only(self):
        s = section_starting(self.secs, "run-5")
        self.assertIn("[[project-run]]", s)
        self.assertNotIn("-Approach", s)

    def test_run5_points_to_own_stop_guard(self):
        s = section_starting(self.secs, "run-5")
        self.assertIn("skills/auto-project-run/hooks/hook-stop-auto-run-guard.ps1", s)
        self.assertTrue(os.path.isfile(os.path.join(ASSET, "hooks", "hook-stop-auto-run-guard.ps1")))

    def test_stop_guard_does_not_use_project_run_files(self):
        t = read(os.path.join(ASSET, "hooks", "hook-stop-auto-run-guard.ps1"))
        for word in ("project-run-state", "run-mark", r"skills\project-run", "skills/project-run"):
            self.assertNotIn(word, t)

    def test_personal_habit_sections_are_kept(self):
        self.assertIn("\u8655\u7406\u539f\u5247\uff08\u4f7f\u7528\u8005\u539f\u8a71\uff09", self.text)
        self.assertIn("\u4e0d\u4f7f\u7528 AskUserQuestion", self.text)
        self.assertIn("\u4e00\u6b21\u4e00\u984c", self.text)

    def test_both_modes_end_with_plain_language_ask(self):
        s = section_starting(self.secs, "收尾提問")
        for word in ("AskUserQuestion", "一次一題", "口語化", "授權題一次問完", "寫回 item"):
            self.assertIn(word, s)
        self.assertIn("共用「收尾提問」", section_starting(self.secs, "review-8 收尾提問"))
        r9 = section_starting(self.secs, "run-9 收尾提問")
        self.assertIn("共用「收尾提問」", r9)
        self.assertIn("不回 run-1", r9)
        self.assertIn("review-7 輸出", self.secs)

    def test_both_modes_end_with_four_repo_sync(self):
        s = section_starting(self.secs, "收尾同步")
        self.assertIn("/close-check-rumi", s)
        self.assertIn("## 3. 四個 repo 的三層完全同步", s)
        for row in ("review-8 收尾提問 → 收尾同步 |", "run-9 收尾提問 → 收尾同步 |"):
            self.assertIn(row, self.text)
        ref = read(os.path.join(ROOT, "commands", "close-check-rumi.md"))
        self.assertIn("## 3. 四個 repo 的三層完全同步", ref)


class AssetShapeTest(unittest.TestCase):
    def test_tracked_files_hold_no_archive_mechanism(self):
        r = subprocess.run(["git", "-C", ASSET, "ls-files", "--cached", "--others", "--exclude-standard", "--", "script", "tests"],
                           capture_output=True, text=True, encoding="utf-8")
        self.assertEqual(r.returncode, 0, r.stderr)
        names = [ln for ln in r.stdout.split("\n") if ln.strip()]
        self.assertTrue(names)
        for n in names:
            self.assertNotIn("archive_item", n)
            self.assertNotIn("check_archive_prefixes", n)
        top = [n for n in names if n.startswith("script/") or (n.startswith("tests/") and n.count("/") == 1)]
        self.assertEqual(sorted(top), ["script/list_runnable.py", "tests/command_refs_test.py",
                                       "tests/list_runnable_test.py"])

    def test_skill_has_no_archive_sections_and_points_to_project_run(self):
        t = read(os.path.join(ASSET, "SKILL.md"))
        self.assertNotIn("## archive_item.py", t)
        self.assertNotIn("## check_archive_prefixes.py", t)
        self.assertIn("[[project-run]]", t)

    def test_readme_has_no_archive_script_bullet(self):
        t = read(os.path.join(ASSET, "README.md"))
        for line in t.split("\n"):
            self.assertFalse(re.match(r"\s*[-*]\s*`(archive_item|check_archive_prefixes)\.py`", line), line)

    def test_user_prompt_holds_the_quote_verbatim(self):
        t = read(os.path.join(ASSET, "USER-PROMPT.md"))
        for line in QUOTE:
            self.assertIn(line, t)


if __name__ == "__main__":
    unittest.main()
