# agent-framework 本機 clone 有他人未提交修改與 stash，/framework-install 未執行

## 現象

- 2026-10-18 `/close-check-rumi` 步驟 3：`/framework-verify` 的 `sync-status.ps1` 對 `~/.claude/agent-framework` 回報 `DIRTY`。
- 原因：`M skills/project-run/tests/self/cov-agent-framework-6.ps1`（檔案 mtime 2026-10-18 09:52，晚於 HEAD 最後 commit 09:42，內容把判斷改成讀 install manifest 的 `project-run-skill` 項目），另有 `stash@{0}: On master: pre-existing uncommitted tier-split leftovers (predates contract-check task)`。
- 部署層：framework 與 agent-space-rumi 的 manifest 每個項目 `deploy-item.ps1 -Op check` 皆 OK，hook 三項 REGISTERED，無 STALE。所以 `DIRTY` 只來自上述兩項，不是部署落差。
- 重驗方式：`git -C ~/.claude/agent-framework status --short` 無輸出且 `git -C ~/.claude/agent-framework stash list` 為空，即現象不成立。

## 為什麼 agent 不能直接處理

- 兩者都不是本 session 寫的（本 session 的 Contract 機制已發布為 upstream e00c8b9，與此檔無關）。檔案修改時間很新，可能有其他 session 仍在改，依「他人併發未提交內容一律不碰」不 commit、不 stash、不 checkout。
- stash 內容是早先 tier-split 殘留，是否仍有價值需要原作者或使用者判斷；`/framework-install` 無法在不動這兩項的前提下把 DIRTY 變成 OK，所以本輪不執行。

## 建議下一步

1. 確認 cov-agent-framework-6.ps1 的修改作者與是否完成：完成就在 NAS 端 `git commit --only` 並 push，本機再 `merge --ff-only`；放棄就由使用者決定還原。
2. 檢視 `git stash show -p stash@{0}`，有價值就在 NAS 端重做，沒價值用 archive 方式處理後再丟。
3. 兩者清掉後重跑 `/framework-verify` 應回 OK。
