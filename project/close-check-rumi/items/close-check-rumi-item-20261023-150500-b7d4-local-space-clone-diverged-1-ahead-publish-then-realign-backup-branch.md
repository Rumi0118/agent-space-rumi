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
2. 發布流程若在本機 clone 上提交，發布後本機必然分岔；考慮讓 /project-run 的發布步驟改為直接用 `git archive`／暫存 worktree 提交，或發布後自動對齊，從機制上避免。參見 [[close-check-rumi-item-20261023-010000-3f9a-local-space-clone-diverged-5-ahead-realigned-backup-branch]]、[[close-check-rumi-item-20261022-170000-8e5b-local-space-clone-diverged-dirty-realigned-backup-branch]]。
