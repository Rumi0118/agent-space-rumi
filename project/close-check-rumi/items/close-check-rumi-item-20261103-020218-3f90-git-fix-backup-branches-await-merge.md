# git-fix 2026-11-03 留下的 backup/pre-sync 分支待原 session 或使用者合併

## 現象

2026-11-03 在 10202-DT-007 執行 `/close-check-rumi` 步驟 3（`/git-fix` 無例外版，agent-space-rumi 3556151）時，為了讓四 repo 三層對齊，把他人未發布的內容存成以下分支後對齊。四 repo 三層目前都是 0/0、乾淨，但這些分支的內容還沒有合回主線：

- 上游 agent-workspace `backup/pre-sync-20261103-013500`（168a92ed）：NAS 主樹上 191 檔他人 WIP（主要是 synocam、token-saving），其中 12 檔與當時上游內容衝突。
- 本地 agent-framework（10202-DT-007 clone，未推上游）`backup/pre-sync-20261103-014349`（54f490a）與 `backup/pre-sync-20261103-015241`（f20bcab）：他人 session 直接在本地 clone 做的 commit「project-run b5」，16 檔，兩個分支內容相同。
- 上游 agent-framework `backup/pre-sync-20261103-021608`（4ad6337）：02:08 出現在 NAS 主樹、未提交的 `skills/local-ai-delegate/{SKILL.md,USER-PROMPT.md,config/defaults.env}` 修改（3 檔 +26/-3，`DELEGATE_MODELS` 改為多個 opencode 免費模型、USER-PROMPT 追加原話）。02:16 收尾複查時發現，備份後已還原 NAS 主樹；檔案另複製一份在 NAS `/tmp/git-fix-20261103/fw-20261103-021608/`。可能與 [[close-check-rumi-item-20261031-135200-f7a3-fw-local-clone-dirty-local-ai-delegate-v0100-uncommitted]] 是同一份工作。
- 本地 agent-workspace clone 有一個空的 `backup/pre-sync-20261103-014349`（33abf9a3，與當時 HEAD 同內容），`git branch -D` 被 permission hook 擋下未刪。

```reverify
manual: 上游 agent-workspace `git ls-remote origin 'refs/heads/backup/pre-sync-20261103-013500'` 與上游 agent-framework `git ls-remote origin 'refs/heads/backup/pre-sync-20261103-021608'` 都已無結果（已合併後刪除）；10202-DT-007 上 `git -C ~/.claude/agent-framework branch --list 'backup/pre-sync-20261103-*'` 與 `git -C ~/.claude/agent-workspace branch --list 'backup/pre-sync-20261103-*'` 都為空
```

## 為什麼 agent 不能直接處理

- 分支裡是其他 session 的未完成工作，要不要合、衝突的 12 檔取哪一邊，需要原 session 或使用者判斷；收尾流程沒有人可以確認。
- agent-framework 的 b5 commit 是否要發布到 NAS，屬於該 session 的發布決定，git-fix 規定不可代為發布本地獨有內容。
- 刪除本地分支被 permission hook 攔截，需要使用者手動執行。

## 建議下一步

1. 在 NAS agent-workspace 查看 `git diff origin/master...backup/pre-sync-20261103-013500 --stat`，挑出仍要的檔案合回主線，處理完刪掉上游分支。
2. 在 NAS agent-framework 用 `git diff origin/master backup/pre-sync-20261103-021608` 檢視 local-ai-delegate 修改，由原 session 或使用者決定發布或捨棄，處理完刪掉上游分支。
3. 在 10202-DT-007 確認 project-run b5（f20bcab）是否已由原 session 另外發布；未發布就走 `synology-agent-script` `git-sync-upload-ahead`，之後刪除兩個本地 backup 分支。
4. 使用者手動執行 `git -C ~/.claude/agent-workspace branch -D backup/pre-sync-20261103-014349`。
5. 相關：[[todo-git-fix-snapshot-backup-branch-20261103]]（備份 plumbing 待腳本化）。
