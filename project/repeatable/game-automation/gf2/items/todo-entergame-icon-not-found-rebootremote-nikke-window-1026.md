# EnterGame 開頭呼叫 RebootRemote（遊戲 PC 前景為 Nikke 視窗）

建立：2026-10-27（`/game-log-review gf2` 第十二次）。狀態：未結案，只有事實記錄。

## 事實（2026-10-27）

- 原始碼 `GF2.py` `EnterGame()`：找不到 `1758330873564.png`（遊戲桌面圖示）時呼叫 `utility.RebootRemoteByChrome()` 再 `OpenRemote()`（約 73–75 行）；迴圈超過 12 次也會呼叫（約 82–85 行）。
- 樣本 1，10-26 晚上 run：`18:38:36 StartGF2Launcher` → `18:39:19 EnterGame RebootRemote`。Detail log：5 張 RebootRemoteByChrome 圖都 Found（18:38:59–18:39:19），`OpenRemote ClickRemote` 18:44:23，`StartGame` 18:45:25。整段約 6 分鐘。截圖 `183851_RebootRemoteByC.png`：遊戲 PC 前景是 NIKKE 視窗（勝利女神：妮姬），派遣公告欄對話框開著（「目前沒有可進行的派遣任務」），蓋住桌面。
- 樣本 2，10-23：`07:22:53 GF2_Start`、`07:23:12 StartGF2Launcher`、`07:23:52 EnterGame RebootRemote`；NAS 截圖 `072326_RebootRemoteByC.png` 顯示 Nikke 大廳視窗在前景。
- NAS GF2 log 10-20～10-25：RebootRemote 次數除 10-23（1 次）外皆 0。兩個樣本之後 run 都乾淨結束。

## 不能說

- 不能說「圖示沒比對到」就是成因（只確認呼叫條件；兩次當下前景都是 Nikke 視窗，是觀察，不是已證實的因果）。
- 不能說是 Nikke 腳本沒收乾淨造成（沒有證據）。
- 不能說兩個樣本是同一原因。

## 待裁示

1. 是否要在 `EnterGame` 找不到圖示時，先記錄當下畫面以便區分「被視窗蓋住」與「圖示本身沒匹配」？（改程式碼，需裁示）
2. 觀察期：之後出現第三個樣本時再比對前一個 run 是否為 Nikke。


## 2026-10-30 review 追加：10-29 全日 5 輪皆未到 End
**事實**
- GF2_2026-10-29_Log.txt：Start 5 次（09:30:43、09:53:14、13:52:27、14:03:12、14:08:14）、End 0 次、0 Exception。
- 第一個停止前進點＝EnterGame_StartGF2Launcher（09:31:25／09:54:30）之後從未出現 StartGame；其後每約 5～7 分 EnterGame RebootRemote（09:32:25 起至 10:34:11 連續 9 次）。之後進入救援循環。10:39:43 鎖釋放後排隊。
- 10-30 白天的 toggle 單跑與 21:27 晚班可進入遊戲，晚班 StartGF2Launcher→StartGame 正常。
**不能說**
- 未開 10-29 失敗截圖，不判定是否與 Nikke 啟動器登入過期（
ikke/items/todo-launcher-login-expired-reboot-loop-1027.md）同因；兩者分開記錄。
**待裁示**：無

### 裁示結果（2026-11-09）
- 找不到 `1758330873564.png` 的當下先拍一張存證，只拍照不改流程。使用者選「加一張存證（Recommended）」。`待裁示` 第 1 點已裁示。待走 `/game-fix`。

### game-fix 進度（2026-11-09）
- 已改：`EnterGame()` 找不到 `1758330873564.png` 時，`RebootRemoteByChrome` 前 `CapturePic(_EnterGameNoIcon)`（保留）。只在失敗路徑，未驗證。


## 2026-11-21 /game-fix --all 本輪記錄（只讀 log，未改程式；來源：NAS GF2_2026-11-20、本機 GF2_2026-11-21）
- 事實：11-21 早輪 07:26:42 `EnterGame RebootRemote step not confirmed` 發生在 Guild 卡住後的 BackTitle 15 分鐘重開救援中（見 guild-noenter item），不是本 item 的「開頭找不到圖示」情境；今日無新的開頭 `1758330873564.png` 找不到記錄。

## 2026-12-11 review 追加：先前加的存證有抓到，成因是前一個 Nikke 的啟動器視窗
- 08:39:35、08:45:40 `EnterGameNoIcon` 存證（`0AutoLog\Detail\083935_EnterGameNoIcon.png`、`084540_EnterGameNoIcon.png`）：遠端桌面被 Nikke PC 啟動器（「正在運行」）全面蓋住，GF2 捷徑不可見 → `RebootRemote`（08:40:01 `step not confirmed`；08:46:12 再來一次）。
- 時間軸（GF2 log）：08:43:32 取得鎖 → 08:43:48 ClickRemote → 08:44:05 Click-ASUS → 08:45:26 StartGF2Launcher → 08:45:40 NoIcon → 08:46:12 RebootRemote → 08:48:41 使用者按停止；手動執行約 5.5 分鐘沒進遊戲。
- 成因在前一輪 Nikke（04:13:54 起卡在啟動器重試、未 End），已另立 Nikke item：`nikke\items\todo-2026-12-11-launcher-retry-loop-4h-no-end-leaves-launcher-window.md`（規則 2：歸屬 Nikke 的部分不留在本專案）。
- 對 GF2 的啟示（只記錄、不預設做法）：10-27 以來認定的「前景是 Nikke 視窗」現在有存證可佐證；是否要在 GF2 開頭先處理遮擋視窗，待 `/game-fix` 依規則 15 找出處再定。
- 另一個獨立觀察（規則 3，分開記）：OpenRemote 的 `Click-ASUS-BX303U` → `StartGF2Launcher` 這段，12-11 單跑 03:43:03→03:43:33 為 30 秒，08:44:05→08:45:26 為 81 秒、08:50:46→08:52:00 為 74 秒。只有 3 個樣本，先記錄不下結論。

### 2026-12-11 /game-fix --all 本輪處理
- 本輪不改 GF2 程式：成因在前一輪 Nikke 未收尾（見 Nikke item），Nikke 側修好此症狀即不再出現；GF2 另加遮擋視窗處理會是可被 Nikke 側修法取代的機制（simply-check 會擋）。
- Click-ASUS→啟動器間隔的獨立觀察已拆為 `done-openremote-to-launcher-gap-varies-11-81s-1211.md`（規則 3）。
- 現況 10:40：排程暫停中、無鎖、無 java；Nikke 另一個 session 正在處理（10:25 Nikke 單跑 ExitAPP 後放鎖）。

觀察檢查：起算=2026-12-11 天數=5 事件=EnterGame_LoginOk

## 2026-12-13 再現（單跑期間）
- 12:40～12:53 出現 4 次 `EnterGameNoIcon`（`Detail/124019、124320、125105、125331_EnterGameNoIcon.png`）。
- 124320 畫面：遠端桌面上妮姬視窗開在前景、蓋住 GF2 圖示（同 10-27 樣本）。125331 畫面是本機桌面（遠端視窗沒開起來），歸 `todo-utility-openremote-crd-window-not-appear-20261213.md`（規則 3）。
- 12:55:10 `EnterGame_LoginOk laps=4` 自行恢復。妮姬視窗殘留屬 Nikke 側，GF2 本輪不加遮擋處理。
