# 新增待辦（2026-10-02）

## 現象

`C:\Users\User\.claude\executions\` 累積了大量歷史 `execute-item` 執行產物（透過 Glob `**/*` 粗估共 1292 個檔案），包含各次 `exec-YYYYMMDD-<slug>` 的 coverage artifacts（`.ps1` 驗證腳本、`.bullet.txt` coverage 擷取檔）、`compliance-manifest.md`、以及頂層 `ei-meta-process.log`／`ei-meta-coverage.log` 等。這是跨 session、長期累積的目錄，不是單一 session 造成。

## 為什麼不能直接處理

無法僅憑檔案存在與否判斷哪些已經可以安全刪除——`[[execute-item]]` 的 completion 流程在每次執行完成（COMPLETE）時只會刪除該次的 Execution Context 檔案本身並在 `_audit.log` append 一行稽核紀錄，不會自動清理對應的 artifacts 目錄。要安全判斷「哪些 artifacts 目錄已經完成且可清理」，必須把 `_audit.log` 裡的 COMPLETE 紀錄（含 `execution_id`）逐一比對實際 artifacts 目錄是否仍被其他地方引用或仍在使用中，這類交叉比對不適合臨時用 Bash 手動掃，需要一個專用腳本做系統性比對，不應該憑單次 session 的片面判斷就動手刪除或搬移。

## 建議下一步

寫一個稽核腳本（建議放進 `synology-agent-script` 或等效工具的腳本集合），邏輯為：讀取 `~/.claude/executions/_audit.log` 所有 COMPLETE 紀錄，取出每筆的 `execution_id`，比對 `~/.claude/executions/` 底下對應的 artifacts 目錄（例如 `cov-artifacts/<execution_id>/`、`artifacts/<execution_id>/`）是否仍存在；若存在且已確認無其他路徑引用，才視為可清理候選，依照 `/close-check-rumi` 規則 3（只刪零價值本地檔；有疑慮時用 `archive-move` 而非直接刪除）處理——優先用 `synology-agent-script` 的 `archive-move` action（壓縮→搬到 NAS 網路分享→雜湊核對→核對通過才清空本機），而非直接刪除。本項僅記錄需求，不在本次 session 內實作或執行清理動作。

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-executions-dir-audit-cleanup-script-20261002.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-executions-dir-audit-cleanup-script | `delegate/ts-cls-sasm-executions-dir-audit-cleanup-script/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-executions-dir-audit-cleanup-script executor=mac-mini reason=same failure: [C2][C5] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp-sasm-executions-dir-audit-cleanup-script-2026 | `delegate/sp-sasm-executions-dir-audit-cleanup-script-2026/out/split.tsv` | BLOCKED（PRL BLOCKED task=sp-sasm-executions-dir-audit-cleanup-script-2026 executor=mac-mini reason=same failure: [C4] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp2-sasm-executions-dir-audit-cleanup-script-2026 | `delegate/sp2-sasm-executions-dir-audit-cleanup-script-2026/out/split.tsv` | 已回收 |

2026-10-27 第 14 輪：ts-cls-sasm-executions-dir-audit-cleanup-script BLOCKED，依 Stuck 把失敗原因寫進 task.md，改用 Split 格式以新 id 重上佇列。
| sp3-sasm-executions-dir-audit-cleanup-script-2026 | `delegate/sp3-sasm-executions-dir-audit-cleanup-script-2026/out/split.tsv` | BLOCKED（PRL BLOCKED task=sp3-sasm-executions-dir-audit-cleanup-script-2026 executor=mac-mini reason=same failure: [C4] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| todo-executions-dir-audit-cleanup-script-20261002-split | `delegate/todo-executions-dir-audit-cleanup-script-20261002-split/out/` | 待回收 |

## 執行指示

（2026-11-27，/auto-project-run review-5）

# 第 1 段：提供稽核腳本，依 `_audit.log` 的 COMPLETE 紀錄列出可清理的 executions 產物

- 目標：提供稽核腳本，依 `_audit.log` 的 COMPLETE 紀錄列出可清理的 executions 產物。
- 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。
- 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa。
- 做法：動手前先依 `[[simply-check]]`「Fixing a no」刪掉 item 裡沒有出處的限制，再依剩下的內容做。 腳本放 synology-agent-script，只列出與搬移後壓縮，不直接刪。
- 已裁決：（無）

## State Tracker

- 本地佇列：已回收 1、待回收 1、BLOCKED 3、取消 0；下一步：等佇列回收 todo-executions-dir-audit-cleanup-script-20261002-split
- 回收前不要自行製作

## Session Log

- 2026-10-27 collect ts-cls-sasm-executions-dir-audit-cleanup-script BLOCKED secs=158 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 collect sp-sasm-executions-dir-audit-cleanup-script-2026 BLOCKED secs=150 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 /auto-project-run 第 15 輪：sp-sasm-executions-dir-audit-cleanup-script-2026 BLOCKED（[C4] 連兩輪 piece 非逐字或超出 6–120 字），加失敗原因與 input/lines.txt 後以 sp2-sasm-executions-dir-audit-cleanup-script-2026 重上佇列
- 2026-10-28 collect sp2-sasm-executions-dir-audit-cleanup-script-2026 已回收 secs=72 model=opencode/big-pickle J=417
- 2026-10-28 /auto-project-run 步驟 4：review sp2-sasm-executions-dir-audit-cleanup-script-2026：3 列全退回（標題行標成本地）→ 改任務後重上 sp3-sasm-executions-dir-audit-cleanup-script-2026
- 2026-11-27 collect sp3-sasm-executions-dir-audit-cleanup-script-2026 BLOCKED secs=216 model=ollama/qwen3.5-9b-16k J=

## 簡化檢查（2026-10-27，/auto-project-run 第 14 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/todo-executions-dir-audit-cleanup-script-20261002.md | simply-1 | no | evidence: items/todo-executions-dir-audit-cleanup-script-20261002.md:13 | deviation: The deletion limit cites close-check-rumi rule 3, which is not a named source, and the old "不在本次 session 內實作" limit can be deleted under the 2026-10-27 ruling.
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

## 2026-10-28 /auto-project-run 簡化檢查（simply-check）

simply-1 | no | evidence: items/todo-executions-dir-audit-cleanup-script-20261002.md:9, :13 | deviation: The deletion limit cites close-check-rumi rule 3, which is not a named source. The "不應憑單次 session…" and "不在本次 session 內實作" limits have no SPEC or user-ruling source.
