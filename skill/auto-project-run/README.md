---
kind: functional
---

# auto-project-run

- `/auto-project-run <專案>` 從該專案所有待辦 item（前綴 `todo-`、`contract-`、`plan-`、`execute-`、`qa-`，不需要有執行指示）依排序考量挑一項，用 `/project-run` 執行，只 commit 與 push 該 item 的檔案，然後結束，不迴圈；沒有 `--run` 參數，也沒有 review 模式（2026-12-16 使用者：`--run` 就拿掉，`/auto-project-run project` 就是從 project 裡面挑一項 item 出來執行；原話見 `USER-PROMPT.md`）。
- 本資產不放腳本，也不放 hook；個人指令 `commands/auto-project-run.md` 只路由到公用機制（`/project-run` 與 `[[project-run]]` 的 `skills/project-run/script/`）。
- 封存機制（`archive_item.py`，含 `--base`，以及 `check_archive_prefixes.py`）屬公用機制，放在 agent-framework 的 `project-run`（`skills/project-run/script/`，SKILL 第 9 節），本資產不放（2026-11-02 使用者：機制類的應該要在 agent-framework，auto-project-run 只是個人習慣；原話見 `USER-PROMPT.md`）。
- 自測 `tests/command_refs_test.py` 與 `tests/self/` 檢查 `commands/auto-project-run.md` 沒有 `--run`、review-N、run-N，只挑一項並路由到 `/project-run`，且本資產沒有 `script/` 與 `hooks/`；`tests/self/` 的自測個數等於本 README 的目標 bullet 個數。
