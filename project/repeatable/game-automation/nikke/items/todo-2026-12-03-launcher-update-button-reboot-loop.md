# todo — 版本更新後啟動器的「更新」鈕沒人按，一直重開遠端機

專案目標：維護 Nikke 24h 點擊腳本，記錄異常、查原因，再決定修／接受／延後。

## 2026-12-03 晚班觀察
- 排程 19:32:13 開始、22:20:26 結束；19:33～20:35 約 1 小時卡在啟動器。
- log：`EnterGame RebootRemote` 19:35:41、19:44:23、19:50:42（Fail）、19:53:17、20:01:40、20:07:46、20:15:20、20:28:15。20:35:28 才出現 `EnterGame_StartNikkeLauncherEnter`。
- 畫面 `0AutoLog\Detail\193512_RebootRemoteByC.png`：啟動器顯示「當前版本 NIKKE.PC_Offcial_HMT_154.8.6」＋金色「更新」鈕。
- 原因：`EnterGame()` 只認「啟動遊戲」（`1722238042816.png`）與更新完成的「確定」（`1782985532182.png`），沒有認「更新」鈕，落到最後的 `RebootRemoteByChrome()`。
- 20:28～20:35 之間鈕是怎麼過的，log 沒有記錄。

## 2026-12-03 已做（尚未接進主流程、尚未實跑）
- 新樣板圖 `Nikke.sikuli\LauncherUpdateBtn.png`。離線比對（similar 0.5 掃描）：6 張卡住畫面 193512／194356／195249／200113／201451／202751 分數 0.999～1.000，其他 9 張當晚 Detail 圖沒有命中。「啟動遊戲」鈕畫面沒有比對過。
- 新函式 `LauncherUpdateNew()`（`Nikke.py`，在 `LauncherLoginNew` 前）：state flow「點更新 → 等到啟動遊戲（途中出現更新完成就按確定）」；沒看到更新鈕回 False。等待上限沿用 `EnterGame` 既有 126 分鐘，逾時回 False，落到既有的重開重試。
- 編譯檢查通過。

## 待處理
- 接進 `EnterGame()`（`elif LauncherUpdateNew(): pass`）：下次版本更新前無法實跑，是否未實跑先接入需使用者裁示。
- 接入後下次版本更新看 `LauncherUpdateNew_Start`→`LauncherUpdateNew_Finish`。

## 裁示 2026-12-04（/game-fix --all 階段 B）
使用者選「先接進去（建議）」：`LauncherUpdateNew()` 未實跑即接進 `EnterGame()`，下次改版看 log `LauncherUpdateNew_Start`→`LauncherUpdateNew_Finish` 驗證。


## 2026-12-04 已接線
`elif LauncherUpdateNew(): pass` 已加進 `EnterGame()`（在 `LauncherLoginNew()` 之後、重開遠端機之前）；Jython 編譯通過。09:28 單跑走的是正常啟動分支，更新分支尚未實跑，等下次改版看 `LauncherUpdateNew_Start/Finish`。

## 2026-12-05 /game-fix --all：對照 Nikke.py 現行程式
- 上面「尚未接進主流程」已過時：`LauncherUpdateNew` 已接在 `EnterGame` launcher 分支（Nikke.py:176）。live 觸發畫面尚未看到。

## 2026-12-11 game-fix 移交（規則 2；來源 game-fix `todo-fix-plan-omitted-state-flow-rule18-20261206.md` 12-07 待查）
- `LauncherUpdateNew`（Nikke.py 約 113–117）用 `common.run_flow`，但兩個 `check` 都是 `lambda: False`、`recover` 是 no-op，實際等於依序執行 `ClickUpdate`→`WaitDone`，沒有「判斷目前在哪個畫面」的作用（`common.run_flow` 行為見 common.py:748）。算不算規則 18 要的 state flow 由 Nikke 實作該函式時判斷；每個 `check` 要看哪張畫面，要由本 item 實測決定。

## 2026-12-12 /game-fix --all 查證
12-05～12-12 LauncherUpdate 分支未觸發；check 為 lambda False 的缺口保留，需更新畫面才能寫真正的 check。
