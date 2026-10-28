# 本機 agent-space-rumi clone 被另一個 session 的 /project-run 寫入中：space-verify DIRTY、space-install 拒絕、本機落後 NAS 2 個 commit

## 現象

- 2026-10-29 00:0x `/close-check-rumi` 步驟 2、4：本機 `C:\Users\Synology\.claude\agent-space-rumi` 的 HEAD 是 `6f30044`，NAS／上游是 `203c172`（本機落後 2 個 commit、沒有獨有 commit）。
- 本機有 1 個未提交修改：`project/synology-agent-script-maintain/items/todo-sgb-sync-upload-ahead-auto-read-baseline-20261021/item.md`（+50 行，最後修改 2026-10-28 23:51:51），內容是 `PROJECT-RUN-MARK: start at=2026-10-28T23:49:15+08:00` 之後的 baseline 紀錄，表示另一個 session 正對該 item 跑 `/project-run`，而且距檢查只有約十分鐘。
- 因此 `/space-verify` 同步層回 `DIRTY`、`/space-install`（`bootstrap-install.ps1`）回 `RESULT: REFUSED (sync-status=DIRTY)`，沒有動任何部署項目；hook 三項都是 `REGISTERED`。本機 clone 未快轉。

```reverify
check: git -C /c/Users/Synology/.claude/agent-space-rumi status --porcelain
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理

依 /close-check-rumi 步驟 2「他人併發未提交內容一律不碰」：該檔是正在進行中的 /project-run 寫的，不能 commit、stash、checkout 或快轉蓋過；移動 HEAD 也可能讓那個 session 的發布比對出錯。要等它自己發布完成。

## 建議下一步

- 等該 /project-run（`todo-sgb-sync-upload-ahead-auto-read-baseline-20261021`）發布後，本機 `git -C ~/.claude/agent-space-rumi fetch` + `merge --ff-only`，再跑 `/space-verify`；非 `OK` 才 `/space-install`。
- 若那個 session 已結束但檔案仍未提交：對照 NAS 上該 item 的內容判斷是否已發布，已發布就 `git checkout -- <該檔>` 後快轉；未發布則由 NAS 端重做該紀錄。
