# NAS agent-workspace 主 tree 有 2 個未推送本機 commit（含他人 WIP），且本機 framework clone 有 3 個本機獨有 commit 已備份

**狀態**：待辦
**記錄日期**：2026-10-30
**來源**：`/close-check-rumi` 步驟 3（四 repo 三層同步）。與 [[close-check-rumi-item-20261030-013100-c3d4-nas-agent-workspace-untracked-wip-skipped-20261030]]、[[close-check-rumi-item-20261029-223600-5c1e-agent-workspace-nas-untracked-wip-skipped]] 同屬 agent-workspace 他人 WIP；本項補的是「未推送 commit」。framework 備份分支另見 [[close-check-rumi-item-20261030-013200-e5f6-framework-backup-pre-sync-20261030-005111-9-local-only-commits]]。

## 現象
- NAS `/home/jenkins/agent-workspace` 主 tree：`master...origin/master [ahead 2, behind 4]`，兩個本機 commit 都沒有進上游：
  - `65ad5caf`（2026-10-30 11:02，本 session 的 `/auto-project-run --run` 留下）：內容與已用 `sync-upload-ahead -TempWorktree` 發布到上游的版本相同（搬 stray inbox note、改 SNQ-WIKI-ARCHITECTURE §3.2、記待裁決），rebase 時預期被丟掉。
  - `7a50710d`（2026-10-30 11:04，另一個 session 的 `project-run: bad-bytes line assertion item - withdraw local queue task, add Contract`）：不確定有沒有發布到上游。
- 同一個 tree 還有他人 WIP：`synocam/synocam-web-ui-autotest/runtime/items/todo-phase4-fc600-fisheye-probe/item.md` 已修改、`runtime/round-20261030a/` 與 `home/` 未追蹤、兩份 `00-SNQ-wiki/inbox/session-2026102*`／`2026103*` 未追蹤。
- 本機 `~/.claude/agent-framework` 原本 `ahead 4, behind 3`；`git cherry` 顯示 `f13ac1c`、`b429bbc`、`7b30e8c`（asset-set tests/self 修復）不在上游。工作區乾淨，已建立備份分支 `backup/pre-sync-20261030-111741` 後對齊 `origin/master`。

```reverify
check: git -C C:/Users/rumilu/.claude/agent-framework branch --list backup/pre-sync-20261030-111741
still-true-if: contains backup/pre-sync-20261030-111741
```

## 為什麼 agent 不能直接處理
- 收尾規則：他人併發未提交內容一律不碰。要把 NAS 主 tree 的 commit 推上去必須先 `pull --rebase`，autostash 會動到上面那些他人 WIP；`7a50710d` 的作者 session 在 11:04 才 commit，很可能仍在跑，無法確認它是否已發布。
- 本機 framework 獨有 commit 的內容是否要經 NAS 端重做，是使用者的取捨；本機 clone 是唯讀鏡像，不能直接推。

## 建議下一步
1. 等 `7a50710d` 作者 session 結束、NAS 主 tree 沒有他人 WIP 後：先用 `git log origin/master -- <該 commit 改的路徑>` 確認 `65ad5caf` 與 `7a50710d` 的內容是否已在上游；已在的就讓 NAS tree 對齊上游，不在的在 NAS 端 `pull --rebase` 後 push。
2. 看備份分支：`git diff origin/master backup/pre-sync-20261030-111741 --stat`，內容仍需要的，經 NAS 端重做後發布；不需要的刪備份分支後封存本項。
