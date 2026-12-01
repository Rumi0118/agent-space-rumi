# agent-knowledge 的 verify-published 在別的 session 推送途中暫態失敗，兩種失敗字串都不是真未發布

## 現象
- 2026-10-27 `/close-check-rumi` 步驟 2 對 agent-knowledge 連跑三次 `verify-published`：第一次回 `NOT PUSHED TO UPSTREAM: commit 21fdfb6e... is not in origin/master (c59e5f74...)`；第二次回 `fetched 'origin' 'master' but FETCH_HEAD is not a commit`（`upstream-baseline.ps1:30`）；第三次回 `OK`，NAS HEAD 與上游 tip 都是 21fdfb6e。三次之間沒有人為動作，只有另一個 session 正在推送（本地 clone 隨後 fetch 看到 c59e5f7 到 21fdfb6，5 個檔案，與本 session 無關）。
- 第一次錯誤時 NAS HEAD 已是新 commit 但上游還沒收到，第二次是 fetch 與對方推送競爭；這兩種都是對方推送途中的暫態，呼叫端無法從錯誤字串判斷是真未發布或暫態。

```reverify
manual: transient race against a peer push, no stable mechanical check
```

## 為什麼 agent 不能直接處理
- 是否要在 backend 內對這兩種字串自動重試、重試幾次與間隔，會改變「不要把未上游的內容回報為已發布」這條防線的鬆緊，屬 backend 規格決策（`Synology-git-backend-SPEC.md`），需要日後裁示；本輪已用重試通過並確認 HEAD 與上游相同，沒有未發布內容。

## 建議下一步
- 相關既有項目：[[close-check-rumi-item-20261021-171000-c3e8-sgb-tempworktree-verify-published-false-negative]]（TempWorktree 路徑的 false negative）。
- 評估在 `verify-published` 對 `FETCH_HEAD is not a commit` 與「NAS HEAD 比上游新」這兩種狀況做最多 3 次、間隔數秒的重試，並在仍失敗時把輸出區分成「暫態，建議重試」與「確定未發布」兩類。驗收：用模擬的慢速推送重現上述兩種序列，重試後回 `OK`，真未發布時仍失敗。

## 2026-12-01 範疇檢查：移出

- 原專案：`agent-space-rumi/project/close-check-rumi`
- 判定不在範圍的依據：要評估在 backend `verify-published` 遇到 `FETCH_HEAD is not a commit` 等暫態錯誤時自動重試、並區分輸出，屬 sgb 規格
- 移往：`agent-space-rumi/project/synology-agent-script-maintain/items/`（檔名不變）
