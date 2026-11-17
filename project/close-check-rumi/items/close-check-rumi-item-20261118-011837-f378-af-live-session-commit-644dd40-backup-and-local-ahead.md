# agent-framework clone 被執行中 session 重新推進到未發布的 644dd40，git-fix 對齊後無法維持三層一致

- 建立：2026-11-18（/close-check-rumi 步驟 3～4，10401-DT-010）

## 現象

- /close-check-rumi 步驟 3 發現 agent-framework 本機 clone 有一個沒發布的 commit：`644dd40`（project-run v3.17.13：check-references 照名字掃描已刪除的路徑；inv-4 涵蓋已刪除路徑）。
- 處理方式：
  - 依 git-fix Part A 第 5 點建了 `backup/pre-sync-20261118-010044`（`644dd40e6dcabafbee04b242ede7a59f7b8eea4d`）。本機、NAS、上游三層都是 SYNCED。
  - 然後把 clone 對齊 `origin/master` `324d73b8`。
- 對齊之後，執行中的 session [execute-item-tdd-maintain]（`local_64c461bc-1bc5-4913-a0c6-3e31bdb4fc76`，`isRunning: true`）又把 clone fast-forward 回 `644dd40`。這個 session 正在跑 v3.17.13 的 self-test。
- 結果：
  - `git-sync-branches -PruneStale` 回報 `mismatch_count 1`（master：clone `644dd40`、NAS／上游 `324d73b8`，`nas-checked-out-behind-clone`）。
  - `/framework-verify` 回報同步狀態 `LOCAL_AHEAD`；部署層 46 項全部 `OK`。
- 本輪沒有再次重設，也沒有代為發布，避免打斷對方正在跑的 self-test。已用 SendMessage 通知對方（排在佇列中，id `25499d73-ff6d-446d-ad3f-66041d9328c2`）。
- 擁有者專案的還原待辦：agent-workspace `asset-maintain/project-running-maintain/items/todo-restore-check-references-run-from-backup-branch-20261118.md`（commit `b744c2eb`）。它同時列出 agent-workspace 的兩個備份分支 `backup/pre-sync-20261117-165331-clone`、`backup/pre-sync-20261117-165804-clone`。

```reverify
check: git -C C:/Users/User/.claude/agent-framework branch --list backup/pre-sync-20261118-010044
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理

- `644dd40` 是另一個 session 還在進行的工作，它的 self-test 與 gate 是否通過只有原 session 知道。收尾 session 代為發布，等於替它宣告完成。
- 再次重設會打斷對方的測試，而且對方的下一個動作可能又把 clone 推進。
- git-fix SKILL 目前沒有規定「對齊後同一 clone 仍被執行中 session 寫入」該怎麼收斂：例如等待、偵測對方是否執行中、或允許以備份分支為準記錄 mismatch。這個缺口需要調整 SKILL 規則。

## 建議下一步

1. 照 project-running-maintain 的還原 item 處理：
   - 原 session 或下一輪 `/auto-project-run --run` 跑完 v3.17.13 的 self-test 與 gate 後，用 `git-sync-upload-ahead -Branch master` 發布 `644dd40`。
   - 再用 `git-delete-branches` 刪掉 `backup/pre-sync-20261118-010044`。分支刪除後，本 item 的 reverify 會變成 RESOLVED，可以自行封存。
2. 在 agent-space-rumi `skill/git-fix/SKILL.md` Part A 補一條規則：對齊前先查 `list_sessions` 是否有執行中的 session 使用同一 clone。若有，只建備份分支並記待辦，不重設；完成標準允許「有執行中 session 且已有備份分支」的 mismatch。改 SKILL 前依 project-run 流程取得授權。
