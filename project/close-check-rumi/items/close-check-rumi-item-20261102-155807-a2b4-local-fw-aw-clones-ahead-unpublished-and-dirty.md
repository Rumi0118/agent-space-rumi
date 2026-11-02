# 本機 agent-framework 領先 9 筆、agent-workspace 領先 54 筆未發布 commit，兩個 clone 都有 dirty 內容，無法對齊 NAS

## 現象

2026-11-02 /close-check-rumi 步驟 3、4（10401-DT-010）：

- agent-framework 本機 clone（`C:\Users\User\.claude\agent-framework`）：相對本機 `origin/master` 領先 9 筆（`ee72b1f`、`87eb96d`、`3d051f3`、`3da881a`、`96f370e`、`d61c0ab`、`87a64d3`、`56ff179`、`25a43c7`，含 local-queue v0.9.0–v0.9.2 與第二至六輪）、落後 1 筆（NAS／上游為 `757a4ea`）。另有他 session 未提交的 v0.8.4 WIP 3 檔：`skills/local-queue/SKILL.md`、`skills/local-queue/script/queue.py`、`skills/local-queue/tests/run-all.sh`。`/framework-verify` 判 `sync=DIRTY`，`/framework-install` 的 `restore-published.ps1` 回 `UNPUBLISHED ... KEPT: unpublished=3`（exit 1），依流程拒絕執行。
- agent-workspace 本機 clone（`C:\Users\User\.claude\agent-workspace`）：相對本機 `origin/master` 領先 54 筆（含 project-running-maintain 的 `b551f11f` 主項封存、`1386f0e8` mechanisms item），工作區 149 個 dirty 項目，其中 147 個在 `asset-maintain/project-running-maintain/delegate/`（本地佇列試跑產物）、2 個在 `.../slides/`。
- 兩個 clone 都因工作區不乾淨，本輪未建備份分支、未 `checkout -B` 對齊。

```reverify
check: git -C C:/Users/User/.claude/agent-framework log --oneline origin/master..HEAD
still-true-if: nonempty
check: git -C C:/Users/User/.claude/agent-workspace log --oneline origin/master..HEAD
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理

- 本機 clone 是唯讀鏡像，不能直接 push；本地獨有 commit 要不要、以什麼方式經 NAS 端重做發布，需使用者裁示（見 [[close-check-rumi-item-20261102-193000-a3f9-local-commits-ahead-of-nas-need-nas-side-publish]]）。
- agent-framework 的 3 個 dirty 檔屬他 session 的 v0.8.4 WIP，歸屬與完整性無法判定，依「他人併發未提交內容一律不碰」不還原、不 stash。
- agent-workspace 的 `delegate/` 產物屬進行中的本地佇列試跑（[[todo-local-queue-trial-run-task-followups-20261102]]），清理時機要等那些 task 回收；NAS 主樹又被 synocam WIP 擋住（[[close-check-rumi-item-20261102-111518-2ee5-aw-nas-ahead24-behind80-synocam-wip-blocks-realign]]）。

## 建議下一步

1. agent-framework：依 [[todo-auto-project-run-mechanisms-belong-in-agent-framework-20261102]] 待做第 3 點，經 `synology-git-backend` `sync-upload-ahead -TempWorktree` 發布 9 筆 commit（只帶這些 commit 的路徑，不夾帶 v0.8.4 WIP）；v0.8.4 WIP 的作者 session 結束後由該 session 自行收尾或另記。
2. agent-workspace：等 2ee5 的 NAS 主樹對齊後，再發布 54 筆本地 commit；`delegate/` 試跑產物在試跑 item 結案時清理或 `archive-move`。
3. 都發布後，建備份分支（見 [[close-check-rumi-item-20261102-113500-c1d4-backup-branches-hold-unpublished-local-commits]]）再 `checkout -B master origin/master` 對齊，重跑 `/framework-verify` 為 `OK` 才算結案。
