# 10-13 Mission 52 連續重跑，`today: 1/6` 計數不前進

**狀態**：待辦（open）——純觀察，原因未知，**未讀程式碼**
**發現日期**：2026-10-13（/game-log-review ankulua）

## 事實（主 log，10-13）
- 08:50:47 `Mission Start: 52, today: 0/6` → 09:01:00 `today: 1/6`，之後 09:13:23、09:23:47、09:34:09、09:44:43、09:55:35 每次開場仍顯示 `today: 1/6`；每場約 10–12 分鐘（`RemainCheck` 正常結束，Result 88/89）。
- 每場結尾 `Today Fight: 7 ,Mission 52 Fight: 1` 不變，`Friend Call` 1→2→3→4→5（至 10:04 為 7）遞增。
- 對照：同日 02:00–02:51 Mission 66 計數 0/4→1/4→2/4→3/4 正常前進；未見 Runtime Error。
- 與 10-05 `RemainCheck` 251 分鐘空等（[done-mission52-remaincheck-251min-1005.md](done-mission52-remaincheck-251min-1005.md)）是不同症狀，不合併。

## 未做
- 沒讀 Mission 52 計數與 `Mission Fight` 的來源程式碼；沒看 Detail／截圖；是否仍在進行：10:05 仍在跑（Friend Call 7）。
- 是否為預期行為（例如 52 圖設計為重複場）：未知，需看原始碼與使用者確認。

**disposition**：open。

## 2026-10-17 追加
- 10-17 11:41、12:35、13:22 `TeamInStartfail` 後又 `Mission Start: 52, today: 1/6`；11:05~13:29 的 4 輪 Reset 鏈使 Mission 52 重跑且 `today` 未前進。這是 Reset 鏈造成的重跑，與 10-13 的「計數不前進」是否同因未證實。細節見 todo-change3fail-chain-precedes-leader-empty.md 的 2026-10-17 段。


## 2026-12-06 `/game-fix --all GF` 盤點結案。證據（全 log 09-30~12-06，本機＋NAS 共 68 天）：此症狀的特徵（單場／單輪長時間無進展、log 停寫）在 11-23 之後未再出現——逐日最長無 log 間隔只剩 12-02（630 分，另有 todo-nox-process-gone-script-not-reloaded-1202 追蹤）與 12-05（272 分，PC 睡眠 09:37→10:54）；`RemainCheck, Use Time` 自 11-20 起最大 13 分（本 item 當時 251 分）；Mission 52 每日 6 場正常。事件已結束；若未來同型再發，另開新 item。通用防護缺口由 todo-gftitle-no-escape-for-unknown-dialog 追蹤。
