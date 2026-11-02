# 本機 agent-space-rumi clone 有另一個 session 的未提交 WIP，收尾未碰

## 現象

2026-11-03 /close-check-rumi 步驟 3、5 時，本機 `~/.claude/agent-space-rumi` 工作區有不是本 session 寫的未提交異動：

- `project/close-check-rumi/STATE.md`（modified，mtime 約 02:30）。
- 四個 close-check-rumi item 從 `archive/` 被刪除、並以未追蹤檔案回到 `items/`（等於把封存退回待辦）：
  - `...20261030-112928-0514-local-ai-delegate-v0100-unpublished-framework-clone-dirty`
  - `...20261031-135200-f7a3-fw-local-clone-dirty-local-ai-delegate-v0100-uncommitted`
  - `...20261103-002001-1d03-f7a3-reverify-resolved-but-local-ai-delegate-patch-unpublished`
  - `...20261103-021800-c5d2-lad-v0100-moved-to-wip-branch-nas-peer-v097-wip-both-unpublished`
- `project/synology-agent-script-maintain/archive/done-sgb-push-files-leftovers-block-tempworktree-realign-20261102/item.md`（modified，mtime 約 02:44）。

NAS 端與上游沒有這些異動；本 session 對本機 clone 只 fetch 並以 `git worktree` 從 `origin/master` 取乾淨副本寫入，沒有動這些檔案。`/space-verify` 的 sync-status 因此維持 DIRTY。

```reverify
manual: local path not portable
```

## 為什麼 agent 不能直接處理

- 歸屬不明、mtime 近，可能是另一個 session 仍在寫；收尾規則規定他人併發 WIP 一律不碰（不 stash、不 checkout、不 commit）。
- 四個 item 被退回待辦，卻沒有證據顯示是有意的（reverify 對其中三個回報 RESOLVED，與退回待辦矛盾），只有該 session 的作者能確認。

## 建議下一步

1. 之後在這台機器開 session 時，先看 `git -C ~/.claude/agent-space-rumi status --porcelain`，確認異動是否仍在、mtime 是否已很舊。
2. 若確認作者 session 已結束：內容完整就依 `synology-git-backend` 發布，否則 `git checkout -- <path>` 還原四個封存與兩個修改檔，刪除未追蹤的四個 items 副本。
3. 還原後重跑 `/space-verify` 確認 sync-status 回到 OK。關聯：[[close-check-rumi-item-20261103-002006-a22c-local-space-clone-peer-sgb-wip-diverged]]。
