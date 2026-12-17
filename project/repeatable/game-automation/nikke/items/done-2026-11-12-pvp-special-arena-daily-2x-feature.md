# PVP 特殊競技場：用掉每天 2 次挑戰（新功能）

狀態：todo（需求已記錄，未動工）｜日期：2026-11-12｜來源：使用者口述

## 需求
- PVP 內有「特殊競技場」，每天有 2 次挑戰次數；希望腳本自動用掉。這是之前沒做過的新功能。

## 事實（以原始碼為準）
- Nikke.py 的 PVP 相關函式：`PVP()`（:811）、`PVProokie()`（:821）、`PVPchampion()`（:878）；沒有特殊競技場函式。

## 待確認（動工前用畫面證據確認）
- 進入路徑與樣板圖、2 次次數的剩餘判斷、隊伍編成／對手選擇、次數用完後的畫面。
- 與現有 `PVP_Rookie`／`PVP_Champion` 的接法（新函式 `XxxNew` 並存，接進主流程需使用者許可）。

## 待裁示
無。動工走 `/game-fix`（先 known-good 快照）。

## 裁示結果（2026-11-21 /game-fix --all 階段 B）
- 問題：這項要不要列「本輪不動」？使用者選「都要處理」＝本輪不得跳過。做法：先做我能做的部分（唯讀查證、取證、規劃），需使用者在遠端 PC 動手／提供資料／走 game-shared-change-guard 的部分寫進 `待裁示`，收尾集中問。

## 進度（2026-11-30 /game-fix --all）
- 根因：功能從未實作（11-21 使用者裁示「都要處理」）。
- 已建 `PVPSpecialNew()`（Nikke.py，PVProokie 之後），未接主流程；樣板：`PVPspecial_tile/freepill/go/result/list.png`。
- 未驗證：點結算畫面後的回清單流程（今日免費 2/2 已被探針用完）。待免費次數重置後單跑；成功後接進主流程（PVProokie／PVPchampion 之間，規則 6），進 5 排程日觀察（規則 11）。
- 運作細節已寫入 `runtime/OPERATION-DETAILS.md`「特殊競技場每日免費 2 場」。

## 進度（2026-12-01 /game-fix --all）
- 14:28 單跑：2 場免費都打完（14:35:00、14:37:12），ExitAPP 後放鎖（14:38:26）。
- 修正：`PVPspecial_freepill.png` 太細會誤匹配，改用 `PVPspecial_free.png`（`.similar(0.85).targetOffset(0,14)`）；`battles()` 在進入戰鬥／結算沒命中時 return False，不計場數。
- 已接進主流程（PVProokie 與 PVPchampion 之間），測試碼已拿掉、測試截圖已清。觀察期 0/5（規則 11），首次排程日 12-02。
- 注意：接進主流程的最終版沒有再整段單跑一次（函式本體自 14:28 起未改，僅拿掉 TMP 與接線）；以 12-02 排程為準。
- 相依的遠端前置條件（CMD 視窗、英文輸入法、Edge 不蓋住）見 OPERATION-DETAILS.md，與本功能無關但會讓排程卡住。

## 2026-12-03 /game-fix --all：免費鈕樣板會配到付費鈕（已改，待 live 確認）
- 事實：12-01 詳細 log 同一天打了 4 場（14:35、14:37 單跑；19:55、19:57 晚班），超過每日免費 2 場。
- 量測（離線 Finder，素材 `141725_PVPspecial_go.p.png`，把三列「免費」藍標塗掉模擬沒免費的狀態）：舊樣板 `PVPspecial_free.png` 仍有 0.883～0.905 分，高於門檻 0.85；只裁藍標的樣板有免費 0.917～1.0、沒免費最高 0.554。
- 推測（未證實）：晚班那 2 場是付費挑戰。沒有扣款畫面可佐證。
- 改動：`PVPSpecialNew` 的 `FREE` 改用 `PVPspecial_freeblue.png`（`.similar(0.80).targetOffset(0,28)`）。改前快照 `D:\GameKnownGood\Nikke\2026-12-03_0012`。
- 12-02 兩輪 6 次 `List fail`：當時特殊競技場在賽季空檔（12-01 14:17 畫面 SEASON 剩 13小時42分；12-02 格子顯示「離下一賽季」），預計 12-03 04:00 後重開。
- 未驗證（規則 7）：新樣板還沒 live 跑過。確認事件＝12-03 早班 `PVPSpecialNew_battle 1`、`battle 2`，晚班同函式 0 場。觀察期重新從 0/5 算。
- 待做：賽季空檔時直接略過（現在會重試 3 次空轉約 5 分鐘），下一個空檔約兩週後。

## 2026-12-03 早班 live（排程）
log：04:57:17 PVP_Special → 05:00:02 PVPSpecialNew_battle 1 → 05:02:52 battle 2 → 05:03:59 PVP_Champion。符合每日免費 2 場，觀察期 1/5。晚班應為 0 場，尚未看。中間 04:57:19 有一行 unknown stage（從標題起步的正常復原）。

## 2026-12-04 觀察
12-03 晚班無 `PVPSpecialNew_battle` 行（0 場，符合預期）；12-04 早班 battle 1、battle 2。觀察期 2/5。主流程入口現在是 `PVPSpecialOffSeasonNew()`（賽季中呼叫 `PVPSpecialNew()`）。

觀察檢查：起算=2026-12-03 天數=5 事件=PVPSpecialNew_battle

## 2026-12-11 晉升收尾（/game-fix --all）
觀察期 5/5 已滿，已晉升：舊版移除（前線基地舊版兩支）、New 正名（函式名與 log 標籤去掉 New／FlowNew，事件改為去掉 New 後的名稱）、測試備註拿掉。最終版單跑 23:10–23:29（PVPSpecial battle 1/2、FrontlineBaseLevelUp finish、RemotePrep done、BalalinkLogin avatar not found、ExitAPP、鎖已放）。
