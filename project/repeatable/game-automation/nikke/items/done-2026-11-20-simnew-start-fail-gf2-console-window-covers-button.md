# SimulationRoomQuickNew 今天沒打：GF2 的 console 視窗蓋住「開始模擬」鈕（2026-11-20）

使用者回報：今天模擬室看起來沒有打。對應專案目標：追蹤 fail／異常、查成因、決定修／接受／延後。
與 [todo-simulationroomquicknew-result-false-then-backtitle-timeout-1104.md](todo-simulationroomquicknew-result-false-then-backtitle-timeout-1104.md)（同樣是 `Start fail`，但那邊是已通關畫面／點了沒前進）分開記錄；與 [todo-2026-11-18-runcmd-fail-loop-remote-cmd-window.md](todo-2026-11-18-runcmd-fail-loop-remote-cmd-window.md)（遠端 CMD 視窗）也不同。

## 事實
- 11-20 早班（04:06:17–05:56:13，Start 1／End 1 乾淨）：`05:02:57 SimulationRoomQuickNew_Start` → `05:03:07 unknown stage` → `05:03:56 [wait] Failed: 1722245109236.png`（＝「開始模擬」鈕）→ `05:04:03 SimulationRoomQuickNew_Start fail` → `05:04:06 Result False`。模擬室今天早班沒打（`Result False` 無戰鬥紀錄）。
- 截圖 `050356_1722245109236.p.png`、`050403_SimNewStartFail.png`（證據副本 `evidence/1120_050403_SimNewStartFail_gf2-console-covers-start-button.png`）：模擬室首頁已在前景，但畫面左上有一個 `cmd.exe` 視窗（內容為 `game-scheduler>cd /d ...\SKL\ … runsikulix.cmd -r ..\GF2.sikuli`，游標停在最後），**蓋住「開始模擬」鈕所在的位置**；下方紅色「開始超頻」鈕沒被蓋住。
- 時間對應：`game-scheduler_2026-11-20_Log.txt` `[05:03:45] Triggered GF2 (PID=13448)`（同一 tick `Nikke running (PID=7232)`）；GF2 主 log `05:04:08 RemoteRun_lock.txt wait`，之後每分鐘 `Semaphore detected, waiting`。cmd 視窗出現（05:03:45）早於兩張失敗截圖（05:03:56、05:04:03）。
- 05:05:41 的 `050541_ArkMainDot.png`：cmd 視窗已不在畫面前景，方舟主畫面正常；後續 InterceptionBOSS 05:05:20 起正常。
- 前幾日 SimNew：11-12～11-16 早晚班 `Result True`；11-17 早班 `Result False`（`BIOS update reset`，另一個症狀，見 1104 item）；11-18、11-19 `Result True`。今天是 `Start fail` ＋視窗遮擋，不是 BIOS。
- 程式面：`SimulationRoomQuickNewStart()`（Nikke.py 約 1098 行）`pic_click("1722245109236.png", sec=5, method="wait")` 失敗後接 `SimulationRoomQuickNewSeen(1762249482858, 5)` 也找不到 → 回 False；`run_flow` 沒有「失敗後等一下重試」；結果 False 後 `BackTitle()` 收尾，本輪不再回來打模擬室（晚班另有一輪）。

## 不能說
- 不能說 GF2 console 視窗就是唯一原因：時間先後與截圖一致，但沒有拿掉視窗後重現／不重現的對照。
- 不能說這是每天的現象：只看了今天一次；11-12～11-19 早班 GF2 是否也在 Nikke 跑時被觸發、有沒有同樣遮擋，尚未逐日查。
- 不能說晚班會成功：今天晚班是否補打尚未發生（模擬室入口仍有紅點）。
- 不能說遠端機狀況有影響：截圖裡的 cmd 是 CRD 視窗上層的視窗（本機工作列有對應 cmd 圖示），沒證據與遠端 CMD 視窗問題相連。

## 待裁示
目標對應：SimNew 今天早班沒打（`Start fail`）。候選處理（動手前要裁示，因牽涉共用排程器或 Nikke.py 既有流程）：
- (a) 先觀察：等晚班與後續幾天的自然結果，並逐日查 GF2 觸發時間與 SimNew 結果是否重疊。
- (b) Nikke 側：`Start` 失敗時依規則 10 做「復原後重試」（例如等幾秒或點一下遊戲視窗讓它回前景後再找一次），不只回 False。
- (c) 排程器側：讓 `Invoke-Bat` 啟動的 console 視窗不要搶前景／最小化（改 game-scheduler，需走 `game-shared-change-guard.md`，不在本專案範圍）。

## 裁示結果（2026-11-20）
- 使用者選：「改排程器：視窗別蓋住遊戲」＝(c)。`待裁示` 已裁示。
- 據此決定：defer 到 game-scheduler 的修改流程（共用檔，不在 Nikke 專案內動手）；動手前依 `commands/game-shared-change-guard.md` 與 `Skill("game-scheduler-index")` 走一遍。這次 /game-log-review 沒有改任何程式碼。
- 仍未證實：視窗遮擋是否為唯一原因；改完後以排程輪「GF2 在 Nikke 跑時被觸發」當天 SimNew 是否仍 `Start fail` 作為驗證依據。

## 2026-11-20 晚班追加（log review）
**事實**
- 晚班 `SimulationRoomQuickNew_Start` 20:18:30 → `Result True` 20:21:16（約 2 分 46 秒）；晚班沒有 `Start fail`。本日 Nikke_Start 2／Nikke_End 2，無 Exception／RebootRemote／鎖檔殘留。
- 晚班 run（19:40:34～21:14:55）沒有 GF2 console 重疊的證據可查（未讀排程器 log，scheduler log 尾端輸出亂碼未取得）。

**不能說**
- 不能說「晚班成功＝早班失敗就是視窗遮擋」：晚班沒有對照到 GF2 觸發時間。
- 計數：從晚班 `Result True` 重算為 1／5（早班失敗已歸零），仍要連續 5 個排程日。
**待裁示**：無新增（原 (c) 已裁示，排程器修改 deferred）。

## 2026-12-01 追記：GF2 console 蓋住 Nikke 視窗（PVPchampion 失敗）
**事實**
- 12-01 早班 05:05:01 `Failed: 1754626062761.png`（PVP 入口）、05:05:17 `Failed: 1755568851442.png`、05:05:32 `Failed: 1782454331501.png`；截圖 `050501_1754626062761.p.png`、`050602_PVPchampion Fai.png` 顯示畫面被 GF2 console 視窗覆蓋。05:07:09 之後 ArkRank_GetReward 才恢復。
- 與本 item 同一類（GF2 console 蓋住按鈕），但發生在 PVPchampion 而非 SimNew。
**不能說**：GF2 console 是由哪個排程動作開啟、為何重疊 Nikke 排程：未查排程器 log。計數：不影響 SimNew 的 1／5，但 12-01 早班 PVPchampion 受害。

## 2026-12-01 處理（/game-fix --all）：執行 (c)
- 使用者已選 (c)「改排程器：視窗別蓋住遊戲」，11-20 與 12-01 各發生一次（SimNew、PVPchampion），不再 deferred。
- 改動：`game-scheduler.ps1` `Invoke-Bat` 的視窗樣式，Ankulua 以外由 `Normal` 改 `Minimized`（單一字串；Ankulua 仍 `Hidden`）。語法檢查 0 錯誤。ListAgents 時其他 session 皆 idle。
- 生效條件：常駐的排程器行程要重啟才載入新版（目前兩個 powershell 行程為 11-27／11-28 啟動的舊版）；我沒有砍行程，避免打斷執行中的遊戲追蹤。重啟後下一次 `Triggered ...` 起生效。
- 驗證：重啟後連續 5 個排程日，GF2 與 Nikke 重疊時 Nikke 無「console 蓋住按鈕」的 Failed（0/5）。

## 2026-12-04 /game-fix --all nikke 現況
12-02～12-04 各輪 `SimulationRoomQuickNew_Result True`。排程器載入新版的時間點本輪未查，觀察計數不更新。

## 2026-12-05 /game-fix --all
- 排程器已載入新版：game-scheduler 的 powershell 行程於 12-05 09:38 啟動，晚於 ps1 修改時間（12-03 23:23）。觀察計數自 12-05 起算。

## 2026-12-12 /game-fix --all 查證
排程器 12-05 起載入新版；12-05～12-12 每日 Result True、無 Result False（超過 5 日）。
