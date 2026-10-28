# todo：close-check-rumi 步驟 5「封存已解決 item＋改 STATE 列＋新增 item」固定動作包成 wrapper（2026-10-22）

## 現象
2026-10-22 `/close-check-rumi` 步驟 5 要把一筆 RESOLVED 的 item 從 `items/` 搬到 `archive/`、把它在 `STATE.md` 的列改指 `archive/` 並標已解決、再新增一筆 item 與其 STATE 列，全部在同一個 commit 發布。本輪是手寫 Python 改 STATE 列（讀檔、assert 該列唯一、換路徑、換狀態欄、在最後一列後插入新列、保留原換行風格），再手組 `fm.json`，用 `synology-git-backend.ps1 -Action sync-upload-ahead -TempWorktree -FileMapFile ... -DeletePaths <舊路徑> -BaseCommit <上游 sha>` 發布。整串不需要 LLM 判斷，每次收尾都會重寫一次。
- 重驗方式：manual: 需要人確認要不要做成 wrapper action（共享腳本資產）；固化後 `synology-agent-script` 或 `synology-git-backend` 的 action 清單應出現對應 verb（例如 archive-resolved-item）。

## 為什麼 agent 不能直接處理
這是新增 `synology-agent-script`／`synology-git-backend` 的 action，屬共享腳本資產的設計取捨，需要使用者決定值不值得做；與既有 `todo-archive-item-helper-header-mismatch-20261021`、`todo-nas-item-file-publish-wrapper-20261008` 的範圍要先釐清是否合併。收尾流程不能順手改共享腳本。

## 建議下一步
1. 先對照上述兩個既有 item，決定合併或獨立。
2. 若做：輸入為「要封存的 item 路徑、已解決說明、新 item 檔案清單」，輸出為單一 `sync-upload-ahead` 發布，內部自動讀最新上游 sha 當 `-BaseCommit`，並跑 `check-state-items-consistency.ps1 -FixOrphan` 後才發布。
3. 同時在 `close-check-rumi` 與 `framework-lifecycle` 的說明補上：NAS 主樹快轉用 `merge-ff -BranchName origin/master`（不是 `master`），見 [[close-check-rumi-item-20261022-133000-7e3a-a1f4-f3c9-phenomena-superseded-merge-ff-origin-master]]。

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-close-check-step5-archive-resolved-item-publish-wrapper-20261022.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-close-check-step5-archive-resolved-item | `delegate/ts-cls-sasm-close-check-step5-archive-resolved-item/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-close-check-step5-archive-resolved-item executor=mac-mini reason=same failure: [C3] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp-sasm-close-check-step5-archive-resolved-item | `delegate/sp-sasm-close-check-step5-archive-resolved-item/out/split.tsv` | BLOCKED（PRL BLOCKED task=sp-sasm-close-check-step5-archive-resolved-item executor=mac-mini reason=same failure: [C4] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |

2026-10-27 第 14 輪：ts-cls-sasm-close-check-step5-archive-resolved-item BLOCKED，依 Stuck 把失敗原因寫進 task.md，改用 Split 格式以新 id 重上佇列。

## 2026-10-27 使用者裁示

2026-10-27 `/auto-project-run` 第 13 輪步驟 4：同輪對同類裁示題，使用者回答「依照 SPEC 處理」，並指示「不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩」「遇到缺口先自己走現成的工具，不把工作轉給使用者」。本項原寫「需使用者裁示」的下一步，改由 `/project-run` 依 `Synology-git-backend-SPEC.md` 與本專案核心文件自行決定，不再回頭問使用者。

## State Tracker

- 本地佇列：已回收 0、待回收 0、BLOCKED 2、取消 0；下一步：處理 BLOCKED

## Session Log

- 2026-10-27 collect ts-cls-sasm-close-check-step5-archive-resolved-item BLOCKED secs=186 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 collect sp-sasm-close-check-step5-archive-resolved-item BLOCKED secs=147 model=ollama/qwen3.5-9b-16k J=0

## 簡化檢查（2026-10-27，/auto-project-run 第 14 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/todo-close-check-step5-archive-resolved-item-publish-wrapper-20261022.md | simply-1 | no | evidence: items/todo-close-check-step5-archive-resolved-item-publish-wrapper-20261022.md:5, :8, :12, :25; STATE.md:255 | deviation: The proposed archive wrapper repeats the existing STATE.md:255 item (todo-remote-item-archive-one-command-via-backend), so the two can be merged, and the line 25 ruling replaces the old "需使用者決定" limits.
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

## 封存（2026-10-28，/auto-project-run 第 15 輪）

併入 [todo-remote-item-archive-one-command-via-backend-20261025](../items/todo-remote-item-archive-one-command-via-backend-20261025.md)：close-check 第 5 步封存已解決 item 的發布：用同一條「遠端 item 一次封存」動作完成，不另寫 wrapper。
