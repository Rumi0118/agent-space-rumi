---
source: done-sgb-upload-guard-upstream-baseline-20261022 收尾發布（2026-10-22）
original_date: 2026-10-22
status: todo
---

## 上傳 guard 讀共用主樹的 FETCH_HEAD，同儕同時 fetch 會讓它誤判

收尾時對 agent-workspace 做 `sync-upload-ahead -TempWorktree -BaseCommit` 第一次被拒：`upload-guard: ... upstream could not be checked (fail-closed). fetched 'origin' 'master' but FETCH_HEAD is not a commit`，原樣重跑即通過。`Get-UpstreamTip`（`upstream-baseline.ps1`）在共用的 NAS 主樹做 `git fetch -q <remote> <branch>` 再讀 `FETCH_HEAD^{commit}`；FETCH_HEAD 是主樹單一檔，同儕同時 fetch 其他分支或覆寫時，這裡可能讀到空值（目前表現為 fail-closed 拒絕，安全但誤報），也可能讀到別人的 commit（需評估是否會讓比對對錯誤的 tip）。方向：fetch 時用 `git fetch -q <remote> <branch>:refs/sgb/upstream-tip/<unique>` 之類的私有 ref 或 `git ls-remote`／`rev-parse` 取值，不依賴共用 FETCH_HEAD。非本次 Contract 範圍，只記錄。

Linked mechanism item: [done-sgb-upload-guard-upstream-baseline-20261022](../archive/done-sgb-upload-guard-upstream-baseline-20261022/item.md).

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-upload-guard-fetch-head-race-20261022.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-sgb-upload-guard-fetch-head-race | `delegate/ts-cls-sasm-sgb-upload-guard-fetch-head-race/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-sgb-upload-guard-fetch-head-race executor=mac-mini reason=same failure: [C5] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp3-sasm-sgb-upload-guard-fetch-head-race-2026102 | `delegate/sp3-sasm-sgb-upload-guard-fetch-head-race-2026102/out/split.tsv` | 待回收 |

## State Tracker

- 本地佇列：已回收 0、待回收 1、BLOCKED 1、取消 0；下一步：處理 BLOCKED

## Session Log

- 2026-10-28 collect ts-cls-sasm-sgb-upload-guard-fetch-head-race BLOCKED secs=162 model=ollama/qwen3.5-9b-16k J=0

- 2026-10-28 /auto-project-run 機制化：本項是機制缺口的症狀，機制 item 為 [todo-sgb-fetch-upstream-ref-stale-when-clone-origin-is-nas-main-tree-20261025](todo-sgb-fetch-upstream-ref-stale-when-clone-origin-is-nas-main-tree-20261025/item.md)。
- 2026-10-28 /auto-project-run 步驟 4：上佇列 sp3-sasm-sgb-upload-guard-fetch-head-race-2026102
