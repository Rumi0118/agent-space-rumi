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

## 2026-10-29 再現（/close-check-rumi 收尾，agent-space-rumi）

同一天對 agent-space-rumi 跑 `synology-agent-script -Action git-sync-upload-ahead` 兩次遇到 `fetched 'origin' 'master' but FETCH_HEAD is not a commit`：
1. 第一次在上傳前被擋成 `BLOCKED UPLOAD_BASE_STALE`，沒有上傳（安全的誤報）。
2. 原樣重跑時已推上 upstream（`0dbe319..ffa7241`），但 wrapper 收尾的 verify-published 又撞到同一錯誤，回報 `ok:false reason:verify-published-failed`，本機 clone 沒有對齊。改跑 backend `verify-published -Commit ffa7241…` 獨立確認為 OK。
新增情境：誤報不只發生在上傳前的 guard，也會發生在推送後的驗證，讓呼叫端誤以為沒發布。修正方向不變（不讀共用 FETCH_HEAD）。

## 合併（2026-11-27，/auto-project-run review-3）

- merged：併入 [todo-sgb-fetch-upstream-ref-stale-when-clone-origin-is-nas-main-tree-20261025](../items/todo-sgb-fetch-upstream-ref-stale-when-clone-origin-is-nas-main-tree-20261025/item.md)；理由：同一個機制缺口：fetch-upstream-ref 取落後的 NAS 主工作樹。
