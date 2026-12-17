# GetShareD 沒有記錄執行時間，8 小時間隔形同無效（2026-12-08）

## 現象與證據
- `GirlsFrontlineInfoRoom.lua` 呼叫端有 `MissionEndcheck("Check","GetShareD",28800)`，全專案沒有任何 `MissionEndcheck("Set","GetShareD",...)`（其他定時功能 GetMail／GetHeart／GetInfoPoint／GetRewardSearch／GetDataMade／GetLimitQuest 都有）。
- log `GetShareD Check Pass: 1796704567`：秒差等於整個時間戳＝從沒讀到紀錄。
- 舊版（`D:\GameKnownGood\GF\2026-12-06_1131`）同樣沒有，屬原本就有的缺漏。
- 每次執行後固定 `GFExitGameStateNew()` + `GFTitle()` 重開遊戲。12-07 實測 10 次，合計 39 分鐘（單次 2.2～12.2 分鐘）。

## 處理
- 12-08 13:0x：`GFGetShareDNew` 在 RunFlow 成功後補 `MissionEndcheck("Set","GetShareD","NA")`，間隔值沿用原有的 28800 秒。

## 驗證
- [x] 單跑：13:53:46 `Set GetShareD` → 13:53:50 `GetShareD Need Wait, End in:21:53:45`、`recheck=nil`（`TestRun End: success`）
- [x] 正式：12-08 15:17:01、16:00:20 `GetShareD Need Wait, End in:21:53:45`

## 2026-12-09 結案（game-fix --all gf）
- 正式排程 00:11:25 `Set GetShareD`，02:57、07:41 `Need Wait`。
