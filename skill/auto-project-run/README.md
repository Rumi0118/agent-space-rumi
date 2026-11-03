---
kind: functional
---

# auto-project-run

- 本資產只放個人指令 `commands/auto-project-run.md` 專用的腳本：`script/list_runnable.py`。
- 封存機制（`archive_item.py`，含 `--base`、`--rename`，以及 `check_archive_prefixes.py`）屬公用機制，放在 agent-framework 的 `project-run`（`skills/project-run/script/`，SKILL 第 9 節），本資產不放（2026-11-02 使用者：機制類的應該要在 agent-framework，auto-project-run 只是個人習慣；原話見 `USER-PROMPT.md`）。
- `script/list_runnable.py` 是 run 模式 run-1 的列表：依 item 內的交接段判定每個待辦 item 是 `RUNNABLE` 或 `SKIP no-instruction|open-ruling`，最後印 `RUNNABLE-COUNT <N>`；只有 0 才能進 run-8，讓「還有可跑的 item 卻收尾」被腳本輸出擋住。自測 `tests/list_runnable_test.py` 全部通過。
- 自測 `tests/command_refs_test.py` 檢查 `commands/auto-project-run.md` 只路由到公用機制（review-2 指向 `skills/project-run/script/`、review-4 指向 `[[local-queue]]` 的 `/local-item`、run-2 沒有等待規則、run-3 指向 `/project-run` 的 `--handoff` 步驟、卡在限制時指向 `[[project-run]]` SKILL 第 6 節、run-5 只做路由），並檢查本資產只追蹤 `list_runnable.py` 與 `list_runnable_test.py`。
