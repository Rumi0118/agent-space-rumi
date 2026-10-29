# NAS 端 agent-space-rumi 領先 3 個 commit 與上游重整衝突（modify/delete），已備份分支後對齊上游，需確認內容是否已在上游

## 現象

2026-10-29 /close-check-rumi 步驟 2：NAS `/home/jenkins/agent-space-rumi` 的 `git status -sb` 為 `ahead 3, behind 14`（工作區乾淨）。3 個 NAS 本地 commit（`75825fc`、`3c55a02`、`0e2bfdd`，訊息皆為 `project-run: ...`）只改動 `project/memory-consolidate/items/todo-run-consolidate-via-close-check-rumi-and-merge-project-20261029/item.md`；上游已把 `memory-consolidate` 專案併入 close-check-rumi 並刪除該路徑，`git pull --rebase` 在第 1 個 commit 即回報 `CONFLICT (modify/delete)`。

處理：`git rebase --abort`，建立備份分支 `backup/pre-sync-20261029-1150`（指向 `0e2bfdd`），再 `git reset --hard origin/master`（工作區本來乾淨，commit 全留在備份分支），NAS 與本機 clone HEAD 皆為上游的 `41c41c6`。上游另有同訊息的 `113718a`（`make Contract criterion 11 objectively checkable, add handoff record`）與 `f986954`（`record Contract review PASS`），推測這 3 個 commit 的內容已以改寫形式進上游，但未逐行比對。

相關既有待辦：[[close-check-rumi-item-20261029-113200-7d9f-nas-space-repo-diverged-ahead3-behind4-peer-commits]]（同一個分歧現象的較早紀錄）。

```reverify
check: nas git -C /home/jenkins/agent-space-rumi branch --list backup/pre-sync-20261029-1150
still-true-if: contains backup/pre-sync-20261029-1150
```

## 為什麼 agent 不能直接處理

判斷 3 個 commit 的內容是否已完整存在於上游（或應該被丟棄）需要比對已被搬移、改名的 item 內容並了解 project-run 當時的意圖；若誤判丟棄，會遺失尚未進上游的 Contract／handoff 紀錄。備份分支只在 NAS 本地，未推上游。

## 建議下一步

在 NAS 端 `git diff backup/pre-sync-20261029-1150~3 backup/pre-sync-20261029-1150` 取得這 3 個 commit 的全部變更，與上游 `project/close-check-rumi/` 下合併後的對應 item 逐項比對；內容都已在上游 → 刪除備份分支並封存本 item；有缺漏 → 在 NAS 端以 `--only` commit 補進正確新路徑後 push。
