---
source: project-run todo-sgb-read-ref-test-spec-markers-20261021
original_date: 2026-10-21
status: todo
---

## 2026-10-21 新增待辦：backend v2.21.0 的 `verify-published` 一律失敗（`Get-ShQuote` 無法辨識）

### 觀察到的現象
`synology-git-backend.ps1 -Action verify-published -Commit <sha>`（v2.21.0，repo 內版本）以明確連線參數執行，錯誤為 `Get-ShQuote 詞彙無法辨識`，位置 `synology-git-backend.ps1:623`（`New-RemoteGitRunner` 內的 scriptblock）。

### 機制缺口
`New-RemoteGitRunner` 回傳 `{ ... Get-ShQuote ... }.GetNewClosure()`。`GetNewClosure()` 建出的動態模組看不到定義在腳本範圍的函式（`Get-ShQuote` 在第 1115 行才定義，且屬腳本範圍），scriptblock 一執行就找不到它。`verify-published` 是發布後的驗證動作，它永遠失敗，等於發布後沒有 backend 認可的驗證路徑；本次 run 只能用 `fetch-upstream-ref` 加 `git fetch origin +refs/remotes/origin/master:...` 讀上游代替。

### 方向
讓 runner 內不依賴腳本範圍函式（把 quote 函式內嵌進 scriptblock，或在 `GetNewClosure` 前把函式放進 scriptblock 可見的範圍），並在 `tests/self` 補一個會執行 `verify-published` 路徑的測試（目前沒有任何測試走到 `New-RemoteGitRunner`，所以 v2.21.0 發布時沒被攔下）。同時查 `rev-parse` 預設參數是否走同一路徑（本 run 第一次呼叫也撞到同一個錯誤）。

## 追加（2026-10-22，/auto-project-run 第 6 輪）

- 重現失敗：在本機部署副本（與 repo 內 `skill/synology-git-backend/synology-git-backend.ps1` 內容相同，`GetNewClosure` 仍在第 631 行）以 SKILL 規定的呼叫形式 `powershell -NoProfile -File "<home>\.claude\skills\synology-git-backend\synology-git-backend.ps1" -Action verify-published -Commit f3dcef5 -RemoteHost … -Port 23231 -SshUser root -SshKey … -RemoteRoot /home/jenkins/agent-space-rumi` 執行，結果 `OK verify-published`、exit 0；同樣參數的 `-Action rev-parse`（不帶 `-Ref`）也 exit 0。
- 也就是說錯誤只在某些呼叫條件下出現（原 run 的呼叫形式、被呼叫的 repo、或 PowerShell 宿主未記錄）。修之前先寫出能穩定重現的測試（記下呼叫形式與 repo），沒有重現就不能證明修好；本項不封存。

## 追加（2026-10-22，/project-run item-created-without-state-row）

- 重現了：`verify-published -Commit 386ee9a... -BranchName master -RemoteRoot /home/jenkins/agent-space-rumi`（緊接在 `sync-upload-ahead -TempWorktree` 發布之後，用 `-File` 與 `& script` 兩種形式）在 script 第 623 行拋 `Get-ShQuote` not found；同一 run 較早對 agent-framework 與 agent-space-rumi 的 verify-published 都成功。失敗那次是對 agent-space-rumi 的第二次發布驗證。run 改以 `git fetch origin` 確認 `origin/master` 含發布 sha 作為證據。

## 追加（2026-10-22，/auto-project-run 第 7 輪）

- 同一部署副本、`-File` 形式、帶 `-BranchName master` 重跑 `verify-published -Commit f33e284 -RemoteRoot /home/jenkins/agent-space-rumi`：`OK`、exit 0（當時主樹 HEAD 與 origin 一致）。
- 三次成功都在主樹與上游一致時；唯一重現的失敗是緊接 `sync-upload-ahead -TempWorktree` 發布之後（主樹落後上游）。`New-RemoteGitRunner` 對所有路徑都會被呼叫，所以差別可能在主樹落後時 `Test-CommitPublished` 走到的分支／呼叫次數；Plan 時以「TempWorktree 發布後立即 verify-published」為重現條件寫測試。

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-verify-published-shquote-closure-20261021.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-sgb-verify-published-shquote-closure | `delegate/ts-cls-sasm-sgb-verify-published-shquote-closure/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-sgb-verify-published-shquote-closure executor=mac-mini reason=same failure: [C5] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |

## State Tracker

- 本地佇列：已回收 0、待回收 0、BLOCKED 1、取消 0；下一步：處理 BLOCKED

## Session Log

- 2026-10-28 collect ts-cls-sasm-sgb-verify-published-shquote-closure BLOCKED secs=242 model=ollama/qwen3.5-9b-16k J=0

## 2026-10-28 /auto-project-run：併入

併入 [done-sgb-upload-guard-upstream-baseline-20261022](../archive/done-sgb-upload-guard-upstream-baseline-20261022/item.md)：`New-RemoteGitRunner` 的 `.GetNewClosure()` 已移除（synology-git-backend.ps1:747 註解），`tests/self/upload-guard-runner-scope.ps1` RED→GREEN，該 item `GATE qa PASS`。
