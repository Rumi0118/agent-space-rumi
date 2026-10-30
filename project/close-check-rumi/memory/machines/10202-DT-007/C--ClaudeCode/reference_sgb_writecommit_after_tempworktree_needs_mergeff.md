---
name: reference-sgb-writecommit-after-tempworktree-needs-mergeff
description: sync-upload-ahead -TempWorktree 之後 NAS main tree 落後 upstream，緊接著的 write-commit 會 pull --rebase 衝突；先 merge-ff，卡住時用 write + rebase-continue 收尾
metadata:
  node_type: memory
  type: reference
  originSessionId: c48baed4-b624-4afd-ad60-c183e31f05fe
  modified: 2026-10-29T07:37:20.734Z
---

`synology-git-backend` 對 NAS repo（agent-workspace、agent-framework）：

- `sync-upload-ahead -TempWorktree` 提交後，NAS main tree 落後 upstream（SKILL 寫過，實測會咬人）。接著對同一檔做 `write-commit`，上傳的檔放進落後的 main tree、commit 後 `pull --rebase` 與自己剛推的版本衝突，回 `SSH_FAILED`、main tree 停在 rebase 中（`status` 顯示 `UU`）。
- 預防：兩種上傳混用時，每次 `write-commit` 之前先 `-Action merge-ff -BranchName origin/master`（main tree 沒髒的 tracked 檔就能 ff）。
- 已卡住時：`-Action write -BranchName master -RemotePath <p> -LocalFile <f> -BaseCommit <upstream tip>`（不帶 `-BranchName` 會 `cannot determine the branch`），再 `-Action rebase-continue -BranchName master -Paths <p>`，最後 `verify-published`。
- 要列 NAS 專案目錄的檔名（`list`）前，同樣先 `merge-ff`，否則看到的是落後的舊結構。
- `-IgnoreNoise` 對 agent-workspace 的 peer `ci.pid` 雜訊是已授權的做法（[[feedback-auto-publish-workspace-space-rumi]]）。

相關：`record-command.ps1` 的 `-ItemPath` 會被程式自己的 `-ItemPath` 參數吃掉（`ParameterAlreadyBound`），要跑帶 `-ItemPath` 的腳本時包成 `-Exe bash -c "..."`，路徑用正斜線。
