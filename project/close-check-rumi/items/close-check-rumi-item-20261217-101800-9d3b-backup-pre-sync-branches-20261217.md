# 2026-12-17 收尾留下六個他人內容的 backup/pre-sync 分支待合併

來源：/close-check-rumi 收尾（2026-12-17，機器 User 帳號）。歸屬：本專案（`/git-fix` SKILL 的 Leftovers 要求歸給產出內容的專案；第 1、2 項找不到 commit 可追，第 3 至 6 項的 commit 訊息指向 space-install 的 `auto-project-run pick one item` 與 synology-agent-script-maintain 的 sgb 項目，但它們是同一個進行中 session 混在同一個 clone 的產出，分支沒有只屬於某一專案，故留在本專案；出處：本專案 `README.md` 歸屬範圍、`/git-fix` SKILL 的 Leftovers 一節；`reverify` 區塊格式出處 `[[close-check-rumi-scan]]`）。

## 現象

```reverify
check: git -C C:/Users/User/.claude/agent-workspace branch --list backup/pre-sync-20261217-015922
still-true-if: nonempty
check: git -C C:/Users/User/.claude/agent-workspace branch --list backup/pre-sync-20261217-020238-clone
still-true-if: nonempty
check: git -C C:/Users/User/.claude/agent-space-rumi branch --list backup/pre-sync-20261217-020416-clone
still-true-if: nonempty
check: git -C C:/Users/User/.claude/agent-space-rumi branch --list backup/pre-sync-20261217-100534
still-true-if: nonempty
check: git -C C:/Users/User/.claude/agent-space-rumi branch --list backup/pre-sync-20261217-022553-clone
still-true-if: nonempty
check: git -C C:/Users/User/.claude/agent-space-rumi branch --list backup/pre-sync-20261217-102642-commits
still-true-if: nonempty
```

收尾步驟 2 對齊三層時，把其他 session 尚未發布的內容原樣存成備份分支（六個分支三層皆 `SYNCED`），再把各層對齊到上游主分支：

1. `agent-workspace` `backup/pre-sync-20261217-015922`（NAS 樹未提交）：`synology-office/snq-auto-verification/items/todo-nano-6375.md`。NAS 端 tar 複本：`/tmp/git-fix-20261217/agent-workspace-20261217-015922.tar`。
2. `agent-workspace` `backup/pre-sync-20261217-020238-clone`（本機 clone 未提交）：`asset-maintain/project-running-maintain/slides/project-run-operation/build.js` 的修改。
3. `agent-space-rumi` `backup/pre-sync-20261217-020416-clone`（本機 clone 未提交與 staged 刪除）：`commands/auto-project-run.md`、`install/manifest/hooks-to-ensure.json`、`project/space-install/items/todo-auto-project-run-pick-one-item-no-run-flag-20261216/evidence/*`，以及 `skill/auto-project-run/` 下數個被刪除的檔（hook、`list_runnable.py`、tests）。
4. `agent-space-rumi` `backup/pre-sync-20261217-100534`：本機 clone 獨有的 15 個 commit，tip `8e3933a9`（`sgb item: final check round 1, BLOCKED pending qs-1 confirmation`），內容是 2026-12-16 起的 `run 2026-12-16` 系列（synology-agent-script-maintain 的 sgb 項目與 space-install 的 auto-project-run pick-one 項目）。

5. `agent-space-rumi` `backup/pre-sync-20261217-022553-clone`（本機 clone 第二次未提交內容）：`skill/synology-git-backend/` 下的 README、SKILL、`git-queue-sheet.ps1`、`synology-git-backend.ps1` 與多個 tests 的修改，以及 `project/synology-agent-script-maintain/items/todo-sgb-queue-sheet-write-hangs-no-timeout-20261215/item.md`。
6. `agent-space-rumi` `backup/pre-sync-20261217-102642-commits`：本機 clone 第二批獨有的三個 commit，tip `2f613595`（含 `auto-project-run: pick one item, drop --run/review/stop-hook (branch command-and-cleanup)`）。

這些分支的作者是仍在同一個 clone 工作的 session（收尾期間該 clone 在備份對齊後又連續出現新的未提交檔與新 commit，共對齊了三次），內容是否完成要等該 session 結束才能判斷。收尾最後一次對齊後，四個 repo 三層 HEAD 一致、`git status` 乾淨。

## 為什麼 agent 不能直接處理

作者 session 還在進行，`/git-fix` Part A 步驟 5 的發布條件（作者 session 已結束且內容完整）此時不成立，所以只做備份後對齊（步驟 2、5）。

## 建議下一步

作者 session 結束後，逐分支處理（`/git-fix` Part A 步驟 5、9 與 Leftovers）：

1. `agent-workspace` 的兩個分支（第 1、2 項）：作者找不到，先跑 `branch-absorb.py` 量測，已吸收則關閉，否則用 `git merge-tree --write-tree master <branch>` 試合併，能套用就合併到 `master`，衝突就存 bundle 後關閉。
2. `agent-space-rumi` 的四個分支（第 3 至 6 項）：作者 session 結束後，把其中屬於 `auto-project-run pick one item` 與 sgb 項目的 commit 合併到 `agent-space-rumi` 的 `master`，順序為第 4 項的 `8e3933a9` 以前的 15 個 commit，其後第 6 項的 3 個 commit，最後第 3、5 項的未提交內容；同樣先 `branch-absorb.py` 量測，衝突者存 bundle 後關閉。

## 補註（2026-12-17，主機 10202-DT-005 的 /close-check-rumi 收尾）

另一台機器寫這筆 item 的同時，本機也跑了收尾，並且已處理第 1 至 4 項的分支（用 `branch-absorb.py` 量測後收掉）：

- 第 1、2 項（agent-workspace 的 `backup/pre-sync-20261217-015922`、`-020238-clone`）：兩條都是 100% 已吸收（lines=0/0），已用 `git-delete-branches` 在三層刪除。
- 第 3、4 項（agent-space-rumi 的 `backup/pre-sync-20261217-020416-clone`、`-100534`）：吸收率 96%（686/709 行，1 個檔案已不在 master），與 master 衝突（`git merge-tree --write-tree` 在 space-install 的 auto-project-run item evidence 檔上 add/add 衝突），所以用 `git-delete-branches -Bundle` 存 bundle 後刪除，bundle 在 NAS：
  - `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-sync-20261217-020416-clone-55347ca72539.bundle`
  - `/home/jenkins/git-bundles/agent-space-rumi/backup__pre-sync-20261217-100534-8e3933a9377e.bundle`
- 第 5、6 項的分支本機 clone 看不到，沒有動。

若作者 session 日後要這些內容，從上面兩個 bundle 取（`git fetch <bundle> <ref>`）。本機收尾結束時，四個 repo 三層 HEAD 一致、只剩 master。
