# 2026-10-23 收尾：本機 agent-space-rumi clone 分岔（ahead 1／behind 3），因 /project-run 在本機 clone 提交後經 backend 發布，已備份後對齊

## 現象
步驟 2 時本機 agent-space-rumi clone（本地唯讀鏡像）為 `master...origin/master [ahead 1, behind 3]`。1 個本機獨有 commit 是 count-header item 的收尾（本機 `git commit`，再 rebase 到 `eb6ec41`），同內容已由 `sync-upload-ahead -TempWorktree` 以上游 commit `19202f2` 發布，所以本機 commit 與上游內容重複（`git diff --ignore-space-at-eol origin/master...backup/pre-sync-20261023-1` 只剩已發布的 20 個檔案，上游已有）。工作區乾淨。已建備份分支 `backup/pre-sync-20261023-1`，並以 `git checkout -B master origin/master` 對齊（本輪 permission hook 未擋）。另外：NAS 主樹的 `git ls-remote origin master` 顯示的是落後的 `eb6ec41`，要用 ssh 在 NAS 對上游 `git ls-remote` 才看到 `19202f2`，且 `fetch-upstream-ref` 當時抓不到 `19202f2`。

```reverify
check: git -C C:/Users/rumilu/.claude/agent-space-rumi log origin/master..backup/pre-sync-20261023-1 --oneline
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理
備份分支的去留規則上由使用者日後裁示；本機獨有 commit 的產生是「在本機 clone 提交再發布」這個流程造成，不是 agent 單次能消除的。

## 建議下一步
1. 確認上游 `19202f2` 內容完整後，移除備份分支 `backup/pre-sync-20261023-1`。
2. 發布流程若在本機 clone 上提交，發布後本機必然分岔；考慮讓 /project-run 的發布步驟改為直接用 `git archive`／暫存 worktree 提交，或發布後自動對齊，從機制上避免。參見 [[merged-close-check-rumi-item-20261023-010000-3f9a-local-space-clone-diverged-5-ahead-realigned-backup-branch]]、[[merged-close-check-rumi-item-20261022-170000-8e5b-local-space-clone-diverged-dirty-realigned-backup-branch]]。

## 2026-10-25 /auto-project-run 合併

以下 item 併入本項，已封存為 merged-；本項處理時一併涵蓋：

- [merged-close-check-rumi-item-20261022-170000-8e5b-local-space-clone-diverged-dirty-realigned-backup-branch.md](../archive/merged-close-check-rumi-item-20261022-170000-8e5b-local-space-clone-diverged-dirty-realigned-backup-branch.md)：本機 space clone 分歧且 dirty、對齊後留 backup 分支
- [merged-close-check-rumi-item-20261023-010000-3f9a-local-space-clone-diverged-5-ahead-realigned-backup-branch.md](../archive/merged-close-check-rumi-item-20261023-010000-3f9a-local-space-clone-diverged-5-ahead-realigned-backup-branch.md)：本機 space clone 5 ahead、對齊後留 backup 分支
- [merged-close-check-rumi-item-20261020-235000-8c3d-local-space-clone-dirty-blocks-sync.md](../archive/merged-close-check-rumi-item-20261020-235000-8c3d-local-space-clone-dirty-blocks-sync.md)：本機 space clone dirty 擋住同步
- [merged-close-check-rumi-item-20261021-173500-e4a7-space-local-clone-dirty-install-refused-and-nas-peer-wip.md](../archive/merged-close-check-rumi-item-20261021-173500-e4a7-space-local-clone-dirty-install-refused-and-nas-peer-wip.md)：本機 space clone dirty 使 install 被拒；NAS WIP 部分已消失

## 本地佇列

（2026-10-25 /auto-project-run 加入）

執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/close-check-rumi/items/close-check-rumi-item-20261023-150500-b7d4-local-space-clone-diverged-1-ahead-publish-then-realign-backup-branch.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ccr-cls-b7d4 | delegate/ccr-cls-b7d4/out/classify.tsv | 待回收 |

## State Tracker

- 2026-10-25：分類 task `ccr-cls-b7d4` 已上本地佇列，回收前不要自行製作。
