# todo：盤點時擱置的 item 需逐項裁示

來源：2026-10-07 `/project-run` 開頭盤點時不確定能否直接歸檔或處理的項目。

## 現象

擱置項目：2 個與核心文件有衝突的 item、3 個大致完成的 item、`stop-manual-identity-params`、`readme-goals-drift-check`。另需確認 `hook-pretooluse-block.ps1` 是否已註冊（關聯 `todo-execute-item-pretooluse-guard-unregistered-20261003`，避免重複）。

## 為什麼 agent 不能直接處理

與核心運作文件有落差，依使用者指示「有落差請先和我確認」，要使用者逐項裁示。

## 建議下一步

重讀各 item 對照核心文件，一次只提一項請使用者裁示：歸檔、改寫或保留。

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-held-back-items-decisions-20261007.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-held-back-items-decisions | `delegate/ts-cls-sasm-held-back-items-decisions/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-held-back-items-decisions executor=mac-mini reason=same failure: [C5] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp-sasm-held-back-items-decisions-20261007 | `delegate/sp-sasm-held-back-items-decisions-20261007/out/split.tsv` | BLOCKED（PRL BLOCKED task=sp-sasm-held-back-items-decisions-20261007 executor=mac-mini reason=same failure: [C4] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp2-sasm-held-back-items-decisions-20261007 | `delegate/sp2-sasm-held-back-items-decisions-20261007/out/split.tsv` | 已回收 |

2026-10-27 第 14 輪：ts-cls-sasm-held-back-items-decisions BLOCKED，依 Stuck 把失敗原因寫進 task.md，改用 Split 格式以新 id 重上佇列。

## 2026-10-27 使用者裁示

2026-10-27 `/auto-project-run` 第 13 輪步驟 4：同輪對同類裁示題，使用者回答「依照 SPEC 處理」，並指示「不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩」「遇到缺口先自己走現成的工具，不把工作轉給使用者」。本項原寫「需使用者裁示」的下一步，改由 `/project-run` 依 `Synology-git-backend-SPEC.md` 與本專案核心文件自行決定，不再回頭問使用者。

## State Tracker

- 本地佇列：已回收 1、待回收 0、BLOCKED 2、取消 0；下一步：處理 BLOCKED

## Session Log

- 2026-10-27 collect ts-cls-sasm-held-back-items-decisions BLOCKED secs=142 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 collect sp-sasm-held-back-items-decisions-20261007 BLOCKED secs=147 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 /auto-project-run 第 15 輪：sp-sasm-held-back-items-decisions-20261007 BLOCKED（[C4] 連兩輪 piece 非逐字或超出 6–120 字），加失敗原因與 input/lines.txt 後以 sp2-sasm-held-back-items-decisions-20261007 重上佇列
- 2026-10-28 collect sp2-sasm-held-back-items-decisions-20261007 已回收 secs=29 model=opencode/big-pickle J=263

## 簡化檢查（2026-10-27，/auto-project-run 第 14 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/todo-held-back-items-decisions-20261007.md | simply-1 | no | evidence: items/todo-held-back-items-decisions-20261007.md:11, :15, :27 | deviation: The quoted "有落差請先和我確認" does not appear in USER-PROMPT.md, and the line 27 ruling replaces the step of asking the user about each item.
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

## 2026-10-28 /auto-project-run：前提已不成立

前提已不成立：列名成員已各自結案或另有 item 追蹤（`archive/todo-backlog-stop-manual-identity-params.md`；block hook 已註冊於 settings.json；readme-goals-drift-check 本輪 dropped），其餘未具名；2026-10-27 使用者裁示「依照 SPEC 處理」已取代「逐項請使用者裁示」這個步驟。
