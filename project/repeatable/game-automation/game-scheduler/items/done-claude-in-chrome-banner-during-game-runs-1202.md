# Claude session 在遊戲執行中使用 claude-in-chrome，偵錯橫幅讓畫面下移（12-02）

建立：2026-12-02（`/game-log-review GF2`）。狀態：只有記錄與構想，未改任何東西。

## 事實
- 使用者原話（`finance/gmail-filter-rules/requirements-raw.md`）：「整個畫面顯示就往下了一段」「造成我現在按鈕點擊會出錯」「已經被你搞砸要重跑了 / 重跑要一個小時」。
- session 14824d34 的 claude-in-chrome 呼叫時間（本機時間）：08:40:58～08:50:40、09:27～09:42、10:21～10:26、11:48、12:05～12:08 等。
- 重疊的 GF2 事件：R1 調度室一鍵領取失敗 08:45:42～08:46:57（截圖 `084742_DispatchGuardFa.png` 有橫幅）→無 GF2Send→重跑；R2 在 12:10:21 被中止（使用者 12:10:07 的話）。
- 未驗證：橫幅下移是否就是各次比對失敗的原因；其他遊戲腳本是否受影響沒查。

## 構想（未實作）
- Claude session 要用 claude-in-chrome 前先看 `RemoteRun_lock.txt`，有鎖就先不做。出處：使用者 2026-11-22「重點是不要影響到每天排程進行的內容」。做在哪裡（hook 或規範）待處理時決定。

## 2026-12-03 補充（/game-log-review gf2）
- GF2 12-03 06:18:50、07:27:18 同症狀（一鍵領取找不到）發生時，Claude Code transcript 內 06:10~09:00 沒有 claude-in-chrome 呼叫，06:19:55 截圖無橫幅。→ 橫幅不是這兩次失敗的解釋；本 item 的「橫幅影響畫面」仍是另一個獨立問題。


## 2026-12-04 裁示與實作
- 使用者裁示（AskUserQuestion）：「加自動擋 (建議)」。
- 實作：`~\.claude\hooks\chrome-lock-guard\block-chrome-while-locked.ps1` + settings.json PreToolUse `mcp__claude-in-chrome__.*`。
- live：持鎖時呼叫 list_connected_browsers 被拒。沒鎖放行的 live 呼叫未做。
- 12-04 01:35 沒鎖時呼叫 list_connected_browsers 有放行（回傳 `[]`）。擋與放行兩向都 live 看到 → 本項結案。
