# git-snapshot-backup 在沒有 git 身分的 clone 上 commit-tree 失敗；上游 LOCK_TIMEOUT 時回 aligned:false 且不清樹

- 建立：2026-11-11（/git-fix Part A 執行時發現）
- 類型：腳本缺陷
- Priority：中

## 現象

2026-11-11 /git-fix 對 agent-workspace 暫存 clone（`~/.claude/tmp/tsc-20261111/aw`，未設 `user.name`／`user.email`）跑 `synology-agent-script.ps1 git-snapshot-backup -Align`：

1. 建快照時 `git commit-tree` 失敗：`Author identity unknown ... fatal: unable to auto-detect email address`，沒有建出 `backup/pre-sync-*` 分支。手動先設環境變數 `GIT_AUTHOR_NAME=c GIT_AUTHOR_EMAIL=c@x GIT_COMMITTER_NAME=c GIT_COMMITTER_EMAIL=c@x` 再跑才成功。
2. 第二次執行時，備份分支推上游遇到遠端 `LOCK_TIMEOUT`，腳本回報 `aligned:false`，工作樹沒有被重設與清理；之後要另跑 `git-sync-branches -Branches <backup-branch>` 讓該分支 `SYNCED`，再手動 `git checkout -B master origin/master` 對齊（且 `checkout -B` 保留了未提交的 M 檔，需再 `git checkout --` 還原）。

## 為什麼 agent 不能直接處理

兩者都是 `synology-agent-script` 的 `git-snapshot-backup` 行為：身分 fallback 與 LOCK_TIMEOUT 重試都要改腳本本體，屬 governed asset，修改要走 `/asset-set` + `/execute-division`，不在 /git-fix 的範圍；手設環境變數與手動對齊只是繞過。

## 建議下一步

在 `git-snapshot-backup` 內：
- 建快照前偵測 `git config user.email` 為空時，以 `-c user.name=<固定值> -c user.email=<固定值>`（或環境變數）帶入 commit-tree，不依賴 clone 的設定。
- 上游推送回 `LOCK_TIMEOUT` 時自動重試（有上限），全部失敗才回 `aligned:false`，並在輸出明確列出後續要跑的 `git-sync-branches -Branches <branch>` 指令。
- 加測試：無身分 clone、上游 LOCK_TIMEOUT 兩種情境。參照 [[todo-upload-ahead-refuses-on-others-dirty-files-needs-manual-stash-20261111]]。
