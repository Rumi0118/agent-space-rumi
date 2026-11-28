# git-sync-branches 在 queue 等待後回報 NOT_SYNCED 且 upstream 為空、不附原因；backend push-branch 推同一分支卻成功

## 現象

- 2026-11-28 /close-check-rumi 步驟 3（agent-workspace，`-PruneStale` 後同步備份分支）：wrapper `synology-agent-script -Action git-sync-branches -RepoName agent-workspace -Branches <backup 分支>` 先印 `QUEUE: waiting behind 10206-DT-016`，排到後回報該分支 `NOT_SYNCED`，`upstream:""`，輸出沒有任何失敗原因。
- 緊接著直接呼叫 backend `synology-git-backend.ps1 -Action push-branch -BranchName <同一分支> -RemoteRoot /home/jenkins/agent-workspace`，回 `PUSHED`；再跑 `git-sync-branches` 該分支即為 `SYNCED`。
- 推測：queue 等待期間（他機持有 NAS 鎖）wrapper 取上游 tip 的那一步失敗或逾時，結果被當成空字串，沒有重試也沒有印出原因。未逐行查證 wrapper 原始碼。
- 每次碰到都要手動改走 backend，繞過 wrapper 的單一入口。
- 同一輪另一個相關缺口：在一個沒有設定 `core.longpaths` 的暫存 clone（`git clone` 本機 clone 而來，倉庫內有超過 260 字元的路徑）上跑 `git-sync-upload-ahead -Branch master`，rebase 衝突後 wrapper 回報「the rebase was aborted and the local branch is unchanged」，實際上 `git rebase --abort` 因 `Filename too long` 失敗，clone 仍停在 `interactive rebase in progress`、index 有 `UU` 衝突。手動 `git config core.longpaths true` 後 abort 才成功。

```reverify
manual: 需在 NAS 鎖被他機持有時重現 git-sync-branches 的 queue 等待，無法以唯讀指令機械重驗
```

## 為什麼 agent 不能直接處理

修正屬 synology-agent-script 的版本變更（需重現、寫測試、改 git-sync-branches 的上游查詢與錯誤回報），要走本專案的 /project-run 流程；收尾流程只負責記錄，「動手解決」要使用者另外裁示。

## 建議下一步

- 讀 `git-sync-branches` 在 queue 等待後查上游 tip 的程式段，確認 `upstream` 為空時的來源（backend 回傳非 0、逾時、或解析失敗）。
- 修正方向：上游查詢失敗時印出 backend 的 exit code 與 stderr，並重試一次；仍失敗則狀態用 `UPSTREAM_QUERY_FAILED` 之類可辨識的值，而非 `NOT_SYNCED`＋空字串。
- `git-sync-upload-ahead` 的 rebase／abort 一律帶 `-c core.longpaths=true`，abort 後檢查 exit code 與 `.git/rebase-merge` 是否還在，失敗時如實回報，不印「已中止」。
- 補測試：用假 backend 模擬「queue 等待後第一次上游查詢失敗」，斷言輸出含原因且會重試。
