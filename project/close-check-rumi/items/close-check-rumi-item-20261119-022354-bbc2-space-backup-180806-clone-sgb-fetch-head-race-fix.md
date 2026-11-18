# 2026-11-19 步驟 3：agent-space-rumi 的備份分支 backup/pre-sync-20261118-180806-clone 保留 sgb FETCH_HEAD 競態修正（未發布），待原 session 合併

## 現象

`/close-check-rumi` 步驟 3 對 agent-space-rumi 對齊三層後，保留了分支 `backup/pre-sync-20261118-180806-clone`。

- 分支 tip：acadeaca。commit 訊息是 `backup: snapshot of uncommitted clone tree`。由其他機器在 2026-11-19 02:08 建立。
- 三層都已同步（本機 clone、NAS、上游都有這條分支，tip 相同）。
- 只改 2 個檔：
  - `skill/synology-git-backend/upstream-baseline.ps1`（+13／-6）
  - `skill/synology-git-backend/tests/self/upstream-baseline-behavior.ps1`（+11）
- 內容是 sgb 的 FETCH_HEAD 競態修正（v2.31.1 草稿）：fetch 上游 tip 時改寫到私有 ref `refs/sgb/upstream-tip/<guid>`，不再讀共用的 FETCH_HEAD。
- 歸屬：synology-agent-script-maintain 的 `todo-sgb-upload-guard-fetch-head-race-20261022`。
- master 目前是 sgb v2.32.0，沒有這個修正。因為是其他 session 的未發布異動，本輪沒有合併，也沒有刪除。

```reverify
check: git -C C:/Users/Synology/.claude/agent-space-rumi branch -a --list *backup/pre-sync-20261118-180806-clone
still-true-if: contains backup/pre-sync-20261118-180806-clone
```

## 為什麼 agent 不能直接處理

sgb 是 governed asset，修正只能走 /asset-set + /execute-division 發布，並要補 tests、對齊 v2.32.0 改過的同一支檔。這份草稿是否完成、要不要用，屬於原 session 或使用者的判斷。收尾中直接合併或刪除，都可能遺失進行中的工作。

## 建議下一步

1. 由 `todo-sgb-upload-guard-fetch-head-race-20261022` 的執行 session，用 `git diff master backup/pre-sync-20261118-180806-clone -- skill/synology-git-backend/upstream-baseline.ps1 skill/synology-git-backend/tests/self/upstream-baseline-behavior.ps1` 取出修正，走 /asset-set + /execute-division 併入 sgb（版本接在 v2.32.0 之後）。
2. 併入後，依 /git-fix step 9 量吸收率；若因 rebase 達不到 100%，用 `git-delete-branches -Bundle` 關閉三層分支。分支消失後，本 item 由 reverify 轉 RESOLVED。
3. 若判定草稿不用，直接用 `-Bundle` 關閉分支，並在該 todo 記一筆。
