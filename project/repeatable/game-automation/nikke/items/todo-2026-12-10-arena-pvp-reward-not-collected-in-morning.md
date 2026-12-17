# 競技場（PVP）獎勵早上沒領（使用者手動領掉）

- 狀態：todo（/game-fix --all 本輪處理）｜建立：2026-12-10｜來源：使用者「競技場也沒有領／因為滿了我手動領掉了」

## 證據（12-10 主 log + Detail 截圖）
- 07:32:20 `PVP_GetReward` → 07:32:55 `Failed: 1754626062761.png`（進方舟後第一個點擊）→ 07:33:11 `Failed: 1722242287861.png` → 07:33:50 `PVP_Rookie`。
- 截圖 `073255_1754626062761.p.png`、`073311_1722242287861.p.png` 皆停在大廳（方舟沒進去）；後面 `1722242359668.png`/`1749126183607.png`/`GetRewardClick()` 全落空，函式照走完，沒有重試。
- 程式 `PVP()`（Nikke.py ~1264）每步 `pic_click(wait, sec=14)` 失敗就往下走＝逾時跳過（規則 10）。
- 同日早上遊戲載入慢（05:15–05:27 LOADING 截圖，見 defense-base item），疑同源，未證實。

## 修法方向
- 改 state flow 的 `PVPNew`（規則 18）：check＝是否在競技場畫面，失敗由 `BackTitleNew` 復原後重試，不跳過（規則 10）。
- 單跑驗證 → ExitAPP → 放鎖 → 拔測試碼（規則 7、8c）。

## 2026-12-13 /game-fix：PVPNew() 接進主流程
- `PVP()` 改為 `PVPNew()`（state flow：競技場大廳→特殊競技場清單→領獎；沒走到就 `BackTitleNew` 重來，15 分鐘重開遊戲）。
- 最終版單跑 00:11:11 `PVPNew_Start`→00:14:09 `PVPNew_Finish`，三步都走到、無 `flow failed`；截圖為特殊競技場清單；simply-check yes。
- 舊 `PVP()` 保留到晉升。
觀察檢查：起算=2026-12-13 天數=5 事件=PVPNew_Finish
