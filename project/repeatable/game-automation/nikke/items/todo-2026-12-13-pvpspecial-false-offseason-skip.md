# 特殊競技場：賽季中被判成休賽，免費 2 場沒打

- 狀態：todo（觀察中）｜建立：2026-12-13 `/game-fix --all nikke`
## 事實
- 12-12 04:54、19:01 `PVPSpecial_skip offseason`；12-13 00:22 大廳畫面 SPECIAL 卡顯示「距離賽季結束 剩餘3天3小時、每日免費次數 2/2」→ 當時在賽季中。
- `PVPspecial_offseason.png`（「離下一賽季」）未指定相似度（預設 0.7），在賽季中畫面的「距離賽季結束」上得 0.701；休賽畫面 `140905_PVPSpecialFlowF.png` 得 1.0（12-04 紀錄 6 張 0.981–1.0）。
## 處理
- 新函式 `PVPSpecialOffSeasonNew()`（state flow；樣板相似度 0.90），已接主流程；simply-check yes。
- 單跑 00:32:46 `PVP_Special` → `battle 1`、`battle 2` → 00:37 收尾放鎖。
- 尚未驗：下一次休賽期間的 skip 分支（離線比對 0.90 命中）。舊函式保留到晉升。
觀察檢查：起算=2026-12-13 天數=5 事件=PVPSpecial_battle 2
