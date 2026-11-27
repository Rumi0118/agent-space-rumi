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
    "只是我習慣的入口，理論上不會給其他人用",
    "機制類的應該要在 /home/jenkins/agent-framework",
    "幫我在審核檢查一下有沒有放錯位置",
    "記成 item，跟主 item 一起處理",
    "記得依照 SPEC 做事",
    "公用機制和私人習慣分界在 SPEC",
    "SPEC 裡面的內容應該都在  /home/jenkins/agent-framework",
    "我自己個人習慣才歸到 /home/jenkins/agent-space-rumi/commands/auto-project-run.md",
]

RULING_2026_11_27 = [
    "不要用封堵的方式去做，看有沒有辦法用引導的或者其他方法",
    "跑的 session 回下面的內容不做事",
    "我們要處理機制讓他不再這樣做",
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
        for word in ("待處理", "處理中", "不選", "不等"):
            self.assertNotIn(word, s2)
        s3 = section_starting(self.secs, "run-3")
        self.assertIn("--handoff", s3)
        self.assertIn("[[project-run]]", s3)

    def test_tool_limit_section_points_to_skill_section_6(self):
        s = section_starting(self.secs, "卡在工具或規則限制時")
        self.assertIn("[[project-run]]", s)
        self.assertIn("第 6 節", s)

    def test_review1_maps_three_prefixes(self):
        s = section_starting(self.secs, "review-1")
        for p in ("`done-`", "`dropped-`", "`merged-`"):
            self.assertIn(p, s)
        self.assertIn("asset-set", s)

    def test_old_shared_sentence_gone(self):
        self.assertNotIn("改名為 `done-<slug>`", self.text)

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

    def test_run1_points_to_next_line_and_run2_executes_it(self):
        s1 = section_starting(self.secs, "run-1")
        self.assertIn("NEXT:", s1)
        s2 = section_starting(self.secs, "run-2")
        self.assertIn("NEXT:", s2)

    def test_record_and_resume_paragraph_is_positive(self):
        s = section_starting(self.secs, "每一步的記錄")
        for word in ("寫回", "下次 `--run`", "自動壓縮", "NEXT:"):
            self.assertIn(word, s)
        banned = ("不得", "禁止", "不可", "不要", "不准", "嚴禁")
        for name in ("run-1", "run-2", "每一步的記錄"):
            body = section_starting(self.secs, name)
            for word in banned:
                self.assertNotIn(word, body)

    def test_personal_habit_sections_are_kept(self):
        self.assertIn("處理原則（使用者原話）", self.text)
        self.assertIn("不使用 AskUserQuestion", self.text)
        self.assertIn("一次一題", self.text)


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

    def test_asset_docs_record_next_line_version_and_ruling(self):
        skill = read(os.path.join(ASSET, "SKILL.md"))
        m = re.search(r"^version: v(\d+)\.(\d+)\.(\d+)$", skill, re.M)
        self.assertTrue(m)
        self.assertGreater(tuple(int(x) for x in m.groups()), (0, 8, 1))
        self.assertIn("NEXT:", skill)
        self.assertIn("NEXT:", read(os.path.join(ASSET, "README.md")))
        prompt = read(os.path.join(ASSET, "USER-PROMPT.md"))
        for line in RULING_2026_11_27:
            self.assertIn(line, prompt)


if __name__ == "__main__":
    unittest.main()
