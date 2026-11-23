# 2026-11-19 步驟 3：agent-workspace clone 被執行中的 asset-maintenance session 弄髒，已備份未對齊

## 現象

2026-11-19 /close-check-rumi（10401-DT-010）步驟 3 時，本機 agent-workspace clone 有 4 個未提交檔，全部屬於同一台機器上仍在執行中的 asset-maintenance session（`local_c039a606…`，正逐項跑 agent-workspace-maintain 的 item，跑完一項就自己 commit 並發布，例如 bullet-41 item 已於 `37f316fe` 封存 done）：

- `asset-maintain/agent-workspace-maintain/delegate/todo-framework-sync-1cb849c-unrelated-12-files-20261030-split/out/split.tsv`、`prl-run.log`、`review.tsv`
- `asset-maintain/agent-workspace-maintain/items/todo-framework-sync-1cb849c-unrelated-12-files-20261030.md`

已用 `git-snapshot-backup`（不帶 `-Align`）備份到 `backup/pre-sync-20261118-180031-clone`（`472aa2fe`，clone／NAS／上游三層一致）。另有上一輪同情況的 `backup/pre-sync-20261118-085910-clone`（bullet-41 item 的 `item.md` 與 `_audit.log`；該 item 已由原 session 封存，`branch-absorb.py` 因只有 `backup:` snapshot commit 而回 0/0）。步驟 8 前最終檢查時 clone 只剩 1 個修改檔（item.md），再補一次快照 `backup/pre-sync-20261118-182010-clone`（`13422ab6`，三層一致）；該 session 當時仍 `isRunning`。同時該 session 在 clone 有 1 個尚未發布的本地 commit（`1f8c8ff4`），NAS 已被另一台機器推進到 `745fb501`，master 處於 clone／NAS 分岔。

```reverify
check: git -C C:/Users/User/.claude/agent-workspace status --porcelain
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理

檔案正被另一個執行中的 session 寫入；`-Align` 會在它工作途中把檔案重設，造成那個 session 的狀態錯亂，它的本地 commit 也應由它自己用 `git-sync-upload-ahead` 發布。兩條備份分支裡的內容是否已被原 session 以較新版本取代，只有原 session 能判斷。

## 建議下一步

1. asset-maintenance session 結束後，跑 `/git-fix` Part A：clone 若仍 dirty → `git-snapshot-backup -Align`；clone ahead／分岔 → `git-sync-upload-ahead -Branch master`。
2. 比對兩條備份分支與 master：`git diff master backup/pre-sync-20261118-180031-clone -- asset-maintain/agent-workspace-maintain/`；內容已在 master（或對應 item 已封存 `done-`）→ `git-delete-branches -Bundle -Branches backup/pre-sync-20261118-085910-clone,backup/pre-sync-20261118-180031-clone,backup/pre-sync-20261118-182010-clone`。
3. 相關：[[close-check-rumi-item-20261112-104621-2110-aw-clone-dirtied-by-live-split-all]]（同類情況）。
