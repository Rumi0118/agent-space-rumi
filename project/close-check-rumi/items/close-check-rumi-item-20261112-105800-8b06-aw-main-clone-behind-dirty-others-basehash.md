# 本機 agent-workspace clone（C:\ClaudeCode\agent-workspace）落後 NAS 且有 505 個他人未追蹤檔，未對齊（2026-11-12）

- 建立：2026-11-12（/close-check-rumi 步驟 3／6）
- 類型：使用者限制＋他 session 併發
- 關聯：[[close-check-rumi-item-20261112-104621-2110-aw-clone-dirtied-by-live-split-all]]

## 現象

- 10:55 時，本機 clone `C:\ClaudeCode\agent-workspace` 的 HEAD 是 `03654d95`，NAS 與上游都是 `0a6c25b9`；NAS 在本輪內從 `7cab50b7` 又前進到 `0a6c25b9`，表示有其他 session 正在發布。
- `git status --porcelain` 共 505 行，內容如下：
  - 他人留下的 `*.basehash` 未追蹤檔，約 461 個。
  - 只有換行差異的 `asset-maintain/asset-maintenance/delegate/am-sp-eol-1106/check.sh`。
  - `asset-maintain/execute-item-tdd-maintain/archive/` 與 `delegate/` 兩個目錄。
  - 另一個 session 剛寫的 `asset-maintain/token-saving/items/todo-split-wip-backed-up-to-pre-sync-20261112-020336-clone.md`。
- `git-sync-ff -Branch master` 回 `fast-forward not possible ... local has diverged`。`local_only_commits` 為空，擋住 fast-forward 的是這些未追蹤檔。
- 分支 `backup/pre-sync-20261112-020336-clone`（`41bd111a`）在三層都是 SYNCED。它屬於另一個 session（item 2110）正在進行的工作，本輪沒有關閉。
- NAS 與上游的 master 一致（nas-rev-sync：ahead 0、behind 0、dirty false）。

```reverify
check: git -C C:/ClaudeCode/agent-workspace status --porcelain
still-true-if: nonempty
```

## 為什麼 agent 不能直接處理

- 使用者明訂不得動他人的 `*.basehash` 檔；`git-snapshot-backup -Align` 會把它們搬走並清空工作樹，違反這條限制。
- 另一個 session 的 split 迴圈還在往 agent-workspace 寫入（見 item 2110），現在對齊會碰到它正在寫的檔案。

## 建議下一步

1. 確認 item 2110 的 split 迴圈已經結束：`queue.py split-all`、`run-split-one` 都不在行程中。
2. 由使用者決定 `*.basehash` 的處置：要保留就加進 `.gitignore`，不保留就移到 `C:\ClaudeCode\tmp\.trash\`。
3. 處置完後對這個 clone 跑 `synology-agent-script git-snapshot-backup -Align`，再跑 `git-sync-ff -Branch master`。備份分支依 `/git-fix` Leftovers 規則在 token-saving 專案寫待合併 item。最後跑 `git-sync-branches`，確認 `missing_count` 與 `mismatch_count` 都是 0。
