# agent-workspace 備份分支 backup/pre-sync-20261118-014953-clone：另一個 session 的 asset-maintenance delegate 檔

- 建立：2026-11-18（/close-check-rumi 步驟 3，10401-DT-010）

## 現象

- 步驟 3 對 agent-workspace 做 `git-sync-upload-ahead` 時，本機 clone 工作樹有 158 個未提交檔案（asset-maintenance 專案的 `delegate/*/check.sh` 等本地佇列產出，換行與內容與 master 不同）。
- 依 git-fix Part A 第 4 點，用 `git-snapshot-backup -Align` 存成 `backup/pre-sync-20261118-014953-clone`（commit `6171361c`，本機、NAS、上游三層 SYNCED），tar 副本在 `C:\ClaudeCode\tmp\.trash\20261118\agent-workspace-20261118-014953`，clone 已對齊 `origin/master` 並乾淨。
- 同批還存在兩個前一輪的備份分支 `backup/pre-sync-20261117-165331-clone`、`backup/pre-sync-20261117-165804-clone`，歸屬見 [[close-check-rumi-item-20261118-011837-f378-af-live-session-commit-644dd40-backup-and-local-ahead]]。

```reverify
check: git -C C:/Users/User/.claude/agent-workspace branch --list backup/pre-sync-20261118-014953-clone
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理

- 內容是其他 session（asset-maintenance 的本地佇列）的未完成產出，分支與 master 的 diff 含大量換行差異，無法機械判斷哪些是有價值的新內容、哪些只是重寫同一份檔案；`branch-absorb.py` 對這類備份分支只量得出 0/0，不可信（見 [[close-check-rumi-item-20261117-104511-4422-branch-absorb-backup-only-branch-reported-100-percent]]）。
- 判斷為零價值才能刪，確認要靠擁有該佇列的 session 或使用者。

## 建議下一步

1. asset-maintenance 的擁有者先確認佇列 task 是否仍在跑；已完成且產出已回收到 master 的，用 `git-delete-branches -Bundle -Branches backup/pre-sync-20261118-014953-clone` 封存刪除。
2. 仍有未回收的 task 產出，從該分支 `git checkout backup/pre-sync-20261118-014953-clone -- <路徑>` 取回後依 `/local-item` 的 collect 流程處理。
