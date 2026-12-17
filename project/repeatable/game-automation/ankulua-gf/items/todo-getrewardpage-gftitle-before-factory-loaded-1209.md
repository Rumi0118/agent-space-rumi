# 12-09 領任務獎勵：工廠頁還沒出現就按返回，任務頁找不到，每次空等 5 分鐘

**狀態**：已接進主流程，觀察中（12-09 起）
**來源**：2026-12-09 `/game-log-review gf`（只讀 log／截圖／Lua，未改碼、未跑腳本）

## 事實
- 程式 `GirlsFrontlineInfoRoom.lua:51-68` `GFGetRewardPage`：`GFTitle` → 點 `FactoryIcon.png` → `GFTitle` → 點 `GetRewardPage.png` → 等 `GetRewardRunning/Finish.png`，最多 300 秒。
- log 12-09 02:58:10 點 `FactoryIcon.png`，同秒 `GFTitle Start`，1 秒就 `BackToTitle`（沒有按任何返回）；02:58:21 `Snapshot: Wait_GetRewardPage.png_0258`；到 03:03:36 才進下一步。
- 截圖 `0AutoLog\Detail\GirlsFrontlineWait_GetRewardPage.png_0258.png`：畫面停在工廠頁。
- 次數（每次空等約 5 分 10 秒）：12-08 2 次（07:34、07:41）；12-09 到 09:13 為 5 次（00:18、00:36、02:58、03:04、03:09），約 26 分。
- 呼叫端：`GFGetReward` 內 149、155、165、210 行；`GFGetReward` 由 `GirlsFrontline.lua:624、645` 呼叫。

## 判讀
- 第二個 `GFTitle` 看到畫面上還有 `CombatIcon.png`（工廠頁還沒蓋上來）就當作已在大廳，之後工廠頁才出現。03:15:42 那次 `GFTitle` 有按到 `Back.png`，接著任務頁就點到了。
- 03:04、03:09 兩張截圖沒有逐張看。

## 修法構想（未實作）
- 另建 `GFGetRewardPageNew`（state flow，game-fix 規則 6、18）：點工廠 → 看到 `FactoryPage.png` 才返回大廳 → 點任務 → 看到 `GetRewardRunning/Finish.png` 才算到；沒到就重新偵測畫面再走。
- 依據：同檔第 7 行 `GFGetRewardLimitQuest` 已是 `GFIntoPage("FactoryIcon.png","FactoryPage.png")` 再 `GFTitle()` 的寫法；第 147 行註解寫明點工廠是為了收合左側部隊狀態。
- 驗收：單跑看到工廠頁→大廳→任務頁；正式排程不再出現 `Wait_GetRewardPage.png`。

## 2026-12-09 game-fix 本輪做法
查證：任務頁判斷圖可靠，12-09 點到任務頁的 3 次都在 4～10 秒內認到 `GetRewardFinish.png`。
做法（另建 `GFGetRewardPageNew`，state flow，舊函式保留；game-fix 規則 6、18）：
1. 回大廳 → 點工廠 → 看到 `FactoryPage.png`。
2. 回大廳 → 點任務。
3. 看到 `GetRewardRunning.png` 或 `GetRewardFinish.png` 才算到；沒到就回大廳重來，不設放棄出口（game-fix 規則 10）。
4. 單跑成功後把 `GFGetReward` 內 4 個呼叫點改成新版。
5. 2026-12-09 完成接線：單跑兩次成功（10:00、10:24，第二次是接線後的最後版本，`TestRun End: success`、任務頁截圖已目視），4 個呼叫點已改新版。待正式排程確認不再出現 `Wait_GetRewardPage.png`。
