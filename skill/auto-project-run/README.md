---
kind: functional
---

# auto-project-run

- 本資產只放個人指令 `commands/auto-project-run.md` 專用的腳本：`script/list_runnable.py` 與 Stop hook `hooks/hook-stop-auto-run-guard.ps1`。
- 封存機制（`archive_item.py`，含 `--base`，以及 `check_archive_prefixes.py`）屬公用機制，放在 agent-framework 的 `project-run`（`skills/project-run/script/`，SKILL 第 9 節），本資產不放（2026-11-02 使用者：機制類的應該要在 agent-framework，auto-project-run 只是個人習慣；原話見 `USER-PROMPT.md`）。
- `script/list_runnable.py` 是 run 模式 run-1 的列表：依 item 內的交接段判定每個待辦 item 是 `RUNNABLE` 或 `SKIP no-instruction|open-ruling`，最後印 `RUNNABLE-COUNT <N>`；只有 0 才能進 run-8，讓「還有可跑的 item 卻收尾」被腳本輸出擋住。自測 `tests/list_runnable_test.py` 全部通過。最後多印一行 `NEXT: <路徑>`（排最前面的 `RUNNABLE` 路徑，沒有可跑時是 `NEXT: run-8`），讓 run-1 之後的下一步直接寫在輸出裡。
- 自測 `tests/command_refs_test.py` 檢查 `commands/auto-project-run.md` 只路由到公用機制（review-2 指向 `skills/project-run/script/`、review-4 指向 `[[local-queue]]` 的 `/local-item`、run-2 沒有等待規則、run-3 指向 `/project-run` 的 `--handoff` 步驟、卡在限制時指向 `[[project-run]]` SKILL 第 6 節、run-5 只做路由），並檢查本資產的 `script/` 與 `tests/` 第一層只追蹤 `list_runnable.py`、`list_runnable_test.py` 與 `command_refs_test.py`。
- `hooks/hook-stop-auto-run-guard.ps1` 是 Stop hook，只讀 transcript：最後一個人輸入是 `/auto-project-run` 且參數含 `--run`、之後最後一次執行 `list_runnable.py` 的 Bash 指令印出的 `RUNNABLE-COUNT <N>` 還沒有或不是 0，就擋下結束回合；別的指令印出的數字不算，印過 0 之後 `list_runnable.py` 又印出非 0 會重新擋（2026-11-10 使用者：他上次跑也沒有跑到0就停下來了；原話見 `USER-PROMPT.md`）並在 reason 給 NEXT（run-4、run-6、run-7）；其他情況都不擋。它和 agent-framework 的 project-run hook 互不引用（2026-11-09 使用者：可以用 hook 但是兩個不要混在一起；原話見 `USER-PROMPT.md`）。自測 `tests/self/self-test-run-mode-stop-guard.ps1` 通過。
- 這個 hook 由 agent-space-rumi 的 `install/manifest/hooks-to-ensure.json` 註冊，`/space-install` 部署後 `ensure-hooks.ps1 -Check` 回報已註冊。
