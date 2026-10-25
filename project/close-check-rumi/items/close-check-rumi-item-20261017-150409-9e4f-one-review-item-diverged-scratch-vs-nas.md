# one-review-per-stage item：scratch 版 Plan／gate-plan 紀錄與 NAS 資料夾版分歧

## 現象
- 本 session 在 `C:\ClaudeCode\scratch\item.md` 累積了 `## Tier 記錄`、`## Contract`、`## Plan`（B1–B5）、`## /gate-plan 第 1 輪`（FAIL：plan-4/6/7，與舊 gate 規則衝突）與使用者第三次裁示的 plan-15~18 對映，尚未發布。
- 同一 item 已被另一 session 的 `/project-run` 轉成資料夾形式 `asset-maintain/project-running-maintain/items/todo-one-review-per-stage-merge-overlapping-review-layers/`（item.md、history.md、execution/），HEAD agent-workspace a75d8f4d 起；該 session 記錄 agent-framework 本地 commit eb41035、4d019d8、b6cb65e、978f419 尚未 push。
- 本機 agent-workspace clone 另有 13 個本地獨有 commit（b47c9b6 等，Plan v3／3b round 5 FAIL）與未提交的 SPEC 修改，NAS 上沒有；本輪未動（clone 與 NAS 已分歧，有 WIP）。
- 3a 腳本對 AC 2、AC 7 為 RED（Plan 缺 AC 前導語）；`commands/gate-plan.md` 與部署副本差一個空白行。
- 重驗方式：`ssh -p 23231 root@rumi725p.synology.me "ls /home/jenkins/agent-workspace/asset-maintain/project-running-maintain/items/todo-one-review-per-stage-merge-overlapping-review-layers/"`；`git -C C:/Users/User/.claude/agent-workspace rev-list --count origin/master..HEAD` 非 0 即仍成立。

## 為什麼 agent 不能直接處理
兩個 session 併發改同一 item，覆蓋或 rebase 會毀掉對方 commit；本地獨有 commit 與 SPEC WIP 歸屬不明；agent-framework 發布需使用者關鍵字「允許發布 agent-framework」。

## 建議下一步
1. 由其中一個 session 為主，將 scratch 的 gate-plan 第 1 輪紀錄與 plan-15~18 對映手動併入 NAS 資料夾版 item.md（不覆蓋）。
2. 本機 agent-workspace 的 13 個獨有 commit 先備份分支再決定是否在 NAS 端重做。
3. 以使用者第三次裁示第 5 點處理 plan-4/6/7（舊規則與新流程衝突，記理由續行）。
4. 取得發布關鍵字後 push agent-framework 的 4 個本地 commit。

— 2026-10-21 補 reverify block，由本地 AI 轉換（原文未動）

```reverify
manual: unclear condition
manual: command not allowed
```

## 本地佇列

（2026-10-25 /auto-project-run 加入）

執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/close-check-rumi/items/close-check-rumi-item-20261017-150409-9e4f-one-review-item-diverged-scratch-vs-nas.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ccr-cls-9e4f | delegate/ccr-cls-9e4f/out/classify.tsv | 待回收 |

## State Tracker

- 2026-10-25：分類 task `ccr-cls-9e4f` 已上本地佇列，回收前不要自行製作。
