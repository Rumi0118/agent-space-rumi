# /auto-project-run run 模式還沒到 RUNNABLE-COUNT 0 就結束回合（機制）

- 建立：2026-11-09（使用者指示，原文見 `skill/auto-project-run/USER-PROMPT.md` 2026-11-09 段）
- 類型：機制

## 現象

2026-11-09 使用者在新 session 只下 `/auto-project-run /home/jenkins/agent-workspace/asset-maintain/token-saving --run`。session 做完 run-1 列表（`RUNNABLE-COUNT 27`）、run-2 選題、run-3 `--handoff` 前置後就結束回合，還用 `wrap_up` 把「下一步由你決定」丟回使用者，沒有打 `/project-run` 的 `start` 標記。

同樣的停法 2026-10-29 已發生過一次（「跑了一項就停下來」），當時補了 `commands/auto-project-run.md` run-5「不呼叫 wrap_up、不輸出總結」。這次 session 自承 run-4、run-5、run-7 都讀到，仍沒照做。文字規則攔不住。

## 機制缺口

agent-framework 的 `hook-stop-project-run-guard.ps1` 只在單一 `/project-run` 的 `start`／`resume` 標記到 `end` 標記之間擋下結束回合。run 模式的 run-1～run-3、各項之間的 run-6～run-7 都沒有機械攔阻；這次就停在 `start` 之前。

## 方向（2026-11-09 使用者裁示：可以用 hook，但 project-run 與 auto-project-run 不要混在一起）

- project-run 是共用的，在 agent-framework（`/framework-install`）；auto-project-run 是個人習慣，在 agent-space-rumi（`/space-install`）。本項只改 agent-space-rumi，不動 agent-framework 的 hook、`run-mark.ps1`、`project-run-state.ps1`。
- 新增 `skill/auto-project-run/hooks/hook-stop-auto-run-guard.ps1`（Stop hook），只讀 transcript：最後一個人輸入的指令是 `/auto-project-run` 且參數含 `--run`，之後 tool 結果裡沒有單獨一行 `RUNNABLE-COUNT 0`，也沒有新的人輸入，就回 `decision: block`，reason 給 NEXT（run-4 寫進待裁決、run-6 發布、run-7 回 run-1）。其他情況都不擋。
- 不新增標記腳本：結束條件直接用 `list_runnable.py` 本來就印的 `RUNNABLE-COUNT 0`，模型不必記得打標記。
- 用 `install/manifest/hooks-to-ensure.json` 註冊，`ensure-hooks.ps1` 部署。
- `commands/auto-project-run.md` 不加新文字規則；run-5 那條保留作出處，補一句指向這個 hook。

## 驗收

- hook 測試：用假 transcript 驗證以下情況：`--run` 後未見 COUNT 0 → block；見 COUNT 0 → 放行；review 模式（無 `--run`）→ 放行；`--run` 後有新的人輸入 → 放行；transcript 讀不到 → 放行。
- `ensure-hooks.ps1 -Check` 回 REGISTERED。
- `/simply-check` PASS。

## State Tracker

- 目前階段：完成。局外 QA 驗收、/simply-check 第二輪 SIMPLY PASS、`ensure-hooks.ps1 -Check` 回 `auto-project-run-stop-guard: REGISTERED`。

## Session Log

- 2026-11-09 建立 item。
- 2026-11-09 實作 hook、self-test（9 案例）、manifest 註冊、run-5 指向 hook、README／SKILL v0.7.0／USER-PROMPT／command_refs_test。execute-target：`target-20261109-apr-run-stop-guard`。
- 2026-11-09 局外 QA（qa-coverage-verifier）：hook 行為正確，真實半途 transcript（9a6867a8）會 block，31 個對抗假 transcript 沒有找到誤擋或漏擋。依它的 minor 修正：參數含 `<` 時沒進入擋下狀態 → 改成 `(?s)<command-args>(.*?)</command-args>`；大 transcript 太慢 → 改用 StreamReader 逐行讀加前置過濾，以 FileShare.ReadWrite 開檔，50 MB 從 11.7 秒降到約 2 秒；`command_refs_test.py` 的 `\p` 改成 raw string；SKILL limits 補上 PowerShell hook，以及「不看 stop_hook_active（出處 run-7）、不檢查是哪個指令印出 COUNT 0（比對的是 run-1 的輸出）」。
- 2026-11-09 /simply-check 第一輪 SIMPLY FAIL：有三處沒有出處——SKILL limits 寫「by design, see item」、「任何 tool 結果有 COUNT 0 就放行」寫成另一條規則、「任何錯誤都放行（fail-open）」。處理：前兩處改成指向 run-7 和 run-1；fail-open 從 README、SKILL、item 刪掉，因為它不是另外的規則，hook 沒輸出本來就不會擋。
- 2026-11-09 /simply-check 第二輪（新的局外 agent）：SIMPLY PASS。測試全綠（self-test 5/5、command_refs_test、list_runnable_test、ensure-hooks.tests）。`ensure-hooks.ps1` 部署：`auto-project-run-stop-guard: UNREGISTERED -> REGISTERED`，`-Check` 回 REGISTERED；新 session 才生效。封存。
- 2026-11-09 驗收途中，close-check-rumi session 同步 repo，未提交的改動被收進 `backup/pre-sync-20261109-072125-clone`（ffc2e37）。確認這些路徑在 HEAD 沒有被動過，已從該 commit 還原。
