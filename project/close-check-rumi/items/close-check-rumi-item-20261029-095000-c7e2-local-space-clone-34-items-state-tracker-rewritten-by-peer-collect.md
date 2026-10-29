# 本機 agent-space-rumi clone 有 34 個 item 被改寫「本地佇列」狀態行，來源是別的 session 的 /local-item collect

## 現象
- 2026-10-29 `/close-check-rumi` 步驟 2、4：本機 `~/.claude/agent-space-rumi` 的 HEAD 與 NAS、上游都是 `e5cc97e`，但 `git status` 有 34 個 `M`（`project/synology-agent-script-maintain/items/` 與 `archive/` 的 item；例如 `todo-write-baseline-third-recurrence-20260908.md` 第 48 行「下一步：回收」被改成「下一步：處理 BLOCKED」，另有檔尾空行被刪）。
- 這些檔案的 mtime 是 2026-10-29 09:36（本步驟開始前幾分鐘），內容不是本 session 寫的（本 session 的 collect 只動一個 item，且已發布）；形態與 `queue.py collect` 更新 State Tracker 的寫法一致，判斷是別的 session 在這個 clone 裡跑 `/local-item`。
- 結果：`/space-verify` 同步層回 `DIRTY`，部署層檢查與 `/space-install` 都不能進行；本輪沒有清除這些變更。

```reverify
check: git -C /c/Users/Synology/.claude/agent-space-rumi status --porcelain
still-true-if: contains M project/synology-agent-script-maintain/items
```

## 為什麼 agent 不能直接處理
- 這些是別的 session 很可能還在寫的未提交檔案（mtime 只有幾分鐘），依「他人併發未提交內容一律不碰」不能 checkout、stash 或覆蓋；本 clone 又是唯讀鏡像，把它們 commit 要經 NAS 端，歸屬與內容完整性都判不準。
- `queue.py collect` 是否該在 clone 內改寫多個 item，屬 local-queue 的行為設計，不是收尾步驟的範圍。

## 建議下一步
1. 等該 session 結束後，確認這批變更是否已由它自己發布；已發布或無價值就 `git checkout -- project` 後重跑 `/space-verify`，轉 `OK` 再 `/space-install`。
2. 另開 local-queue 的 item：`queue.py collect --item <一個 item>` 只該更新該 item，不應改寫其他 item；若是別的路徑造成，查明來源。
3. 與 [[close-check-rumi-item-20261029-000500-b31e-local-space-clone-dirty-by-peer-project-run]] 同類，一起處理。
