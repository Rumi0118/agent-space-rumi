# 跳出視窗擋住螢幕點擊：跨專案盤點與統一解法（2026-12-02）

建立：2026-12-02。使用者原話：「你現在跳出視窗卡住我在跑的行程／會害我螢幕點擊跑不到／到時候可能又要重跑多浪費一個小時」；「也協助看哪些專案會有這些跳出視窗擋到的問題／幫我做一個跨專案的統一解法」。

## 事件（game-scheduler session，12-02 12:23–12:36）
- 我（Claude）用 WMI 啟動 `SKL\RemoteReboot.bat` 測試，排隊等 `RemoteRun_lock`（log 12:24、12:30、12:36 皆 `wait`）。啟動時沒指定視窗樣式，cmd／java 視窗可能跳到前景。使用者回報它卡住正在跑的行程、害螢幕點擊跑不到。
- 處理：12:3x 砍掉排隊中的 cmd／java（0 殘留，鎖未動）；已 send_message 告知 GF2 session；改用隱藏視窗（ShowWindow=0）重排（PID 15348）。
- 不能說：哪個視窗實際搶了焦點、GF2 當時有沒有點擊落空——沒有看截圖或 GF2 log 驗證，只是使用者回報加時間吻合。

## 盤點：會擋點擊的視窗來源（有 item／原始碼出處才列）
| 類 | 來源 | 出處 | 現況 |
|---|---|---|---|
| A 本機 cmd 視窗 | 排程器 `Invoke-Bat` | `game-scheduler.ps1:226-234`，v1.4.4 起 Ankulua Hidden、其餘 Minimized（原 Normal） | 11-20 GF2 console 蓋 Nikke「開始模擬」鈕（nikke `todo-2026-11-20-simnew-start-fail-gf2-console-window-covers-button.md`）；12-01 PVPchampion 失敗同因（game-scheduler AGENT「腳本視窗最小化」） |
| A | `gs-start.ps1:32` | 手動／agent 單跑入口 | **仍是 `Normal`**（只有 Ankulua Hidden），沒跟 v1.4.4 對齊 |
| A | Claude 自己 WMI／Start-Process 啟動測試 | 本次事件 | 沒指定樣式＝預設可見 |
| B 遠端畫面 | Win10 終止支援全螢幕通知 | nikke `todo-2026-11-01-windows10-eol-...HIGH.md` | 腳本有 `DismissWin10EolNew` |
| B | 遠端 Edge 最大化蓋住 launcher | `utility.RemotePrepNew` | 有最小化處理 |
| B | 遠端遊戲全螢幕蓋工作列，點不到搜尋框 | 使用者 12-02 | 未解決。鍵盤（Win 鍵）路線不可用：Win 鍵進本機，12-02 把本機重開了（見 game-scheduler AGENT）；`RunCMD` 呼叫仍走點工作列 |
| B | 遠端殘留測試程式（記事本未儲存）擋關機 | game-scheduler 12-02 04:05 | 見 game-fix `items/done-test-leftovers-on-remote-not-cleaned-20261202.md` |
| C 遊戲內／模擬器視窗 | MuMu 商店視窗蓋住 account2 | pokecard `todo-mumu-store-window-covers-account2-startup-reboot.md` | PokeCard 專案自己處理 |
| C | 遊戲公告／彈窗（日期變更、重複登入、公告） | pokecard／nikke 各 `*popup*` item | 各專案自己處理 |
- 已澄清非風險：空白 SikuliX IDE 長期存活（gf2 `done-f5-blank-sikulix-ide.md`，accept）。
- 本表 A 類是「我們自己啟動的視窗」，可以統一解；B、C 是遠端／遊戲自己的彈窗，各專案已有處理，不納入統一啟動解法。

## 統一解法（使用者：「幫我做一個跨專案的統一解法」；樣式待使用者裁示後才動手）
- 內容：A 類（我們自己啟動的視窗）所有啟動點——排程器 `Invoke-Bat`、`gs-start.ps1:32`、Claude 臨時啟動測試——視窗樣式一致，且不搶前景（出處：使用者原話「跳出視窗卡住我在跑的行程／會害我螢幕點擊跑不到」）。
- 現況落差：`Invoke-Bat` 是 Minimized（v1.4.4），`gs-start.ps1:32` 是 Normal，兩處不一致。
- 樣式選擇（Hidden 或 Minimized）牽涉舊裁示 CHANGELOG「方便確認誰在跑與手動終止」，所以要先問使用者。
- 未查證：Minimized 是否仍會搶焦點，沒有量測。


## 2026-12-04 視窗樣式裁示
- 使用者裁示：「跟排程器一致 (建議)」→ gs-start.ps1 非 Ankulua 改 Minimized（已改，語法檢查通過，尚未實際啟動驗證）；agent 臨時測試啟動用 Hidden。

## 2026-12-11 `/game-fix --all game-fix` 查證
- 讀 `game-scheduler/gs-start.ps1:32`：`$ws = if ($Game -eq "Ankulua") { "Hidden" } else { "Minimized" }`，與排程器一致，12-04 的修改仍在檔內（只讀確認，沒有啟動任何東西）。
- 實際啟動時是否搶焦點：改由排程日常啟動的 log／使用者回報驗證，不另外單跑。

## 2026-12-13 歸屬
- 自 `game-fix/items/` 移入：內容是遊戲端修改，由本專案處理（game-fix SKILL 規則 2）。

## 2026-12-14 本機也跳出 Win10 終止支援全螢幕通知
- 16:11 NIKKE 單跑關掉遠端視窗後的本機截圖：Rumi_v4 出現「已終止支援 Windows 10」全螢幕通知（稍後提醒我／深入了解），當時在 Nox 視窗後面，Ankulua 正在跑。原盤點表 B 類只記了遠端筆電這一台。
- 未看到它造成點擊失敗；沒有點它（避免打斷正在跑的 Ankulua）。
