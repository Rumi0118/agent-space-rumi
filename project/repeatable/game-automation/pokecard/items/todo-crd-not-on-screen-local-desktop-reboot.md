# TODO — 整機重開後 `find_games` 仍 `got -1`，截圖是本機桌面（CRD 視窗不在畫面），又觸發第二次整機重開（2026-10-04 發現，累計2次）

## 現況（純事實，不編因果）

`BackTitle()` 15 分鐘 escalation 的 `RunningCheck()` 失敗路徑（`find_games TIMEOUT: expected 2 but got -1`）→ `WhileForceBreak_Reboot`。兩次事件的 `*_BackTitle_timeo.png` 截圖拍到的都是**本機桌面**，不是 CRD 遠端桌面畫面：

| 時間 | 呼叫者 | 截圖（已開檔） | 內容 |
|---|---|---|---|
| 10-03 遊戲日 15:56:33 | account2（前一行 15:55:42 `account2 home`） | `155542_BackTitle_timeo.png` | 本機桌面，前景是 cmd 視窗與記事本，無遊戲視窗、CRD 視窗不在畫面 |
| 10-04 10:20:40 | 另一帳號（`WhileForceBreak_Reboot #1`，緊接在 10:14:26 第一次整機重開之後） | `101955_BackTitle_timeo.png` | 本機桌面，前景是 SikuliX IDE 與命令列視窗（log 顯示 `RunCMD`），CRD 視窗不在畫面 |

10:20 這次的前後：10:19:53 `EnterGame Reboot.bat`（第一次整機重開完成）→ 10:19:57 `OpenRemote ClickRemote` → 10:20:09 `OpenRemote Click-ASUS-BX303U` → 10:20:40 `find_games TIMEOUT: expected 2 but got -1` → 10:20:42 `RunCMD cmd: C:\Tools\Reboot.bat`（第二次整機重開）→ 10:26:07 完成。第二次整機重開約 6 分鐘。

## 待查證（未確認，不是結論）

1. 截圖當下 CRD 視窗為什麼不在畫面（被關／最小化／被別的視窗蓋住）——兩次都沒有當下的 CRD 狀態證據。10:20 的截圖顯示使用者的 SikuliX IDE 在前景，但這只是截圖內容，不能推出因果。
2. `OpenRemote()` 回傳後（log 有 `Click-ASUS-BX303U`）到 `find_games` 的 30 秒內，CRD 是否真的已回到前景並連線；`find_games` 的 `findAll` 錨點需要 CRD 內的 MuMu 視窗在畫面。
3. 與 [todo-mumu-store-window-covers-account2-startup-reboot.md](todo-mumu-store-window-covers-account2-startup-reboot.md)（MuMu 視窗被商店／Google Play 放大）是**不同症狀**（那邊畫面是 CRD 內的放大視窗，這邊畫面根本不是 CRD），依方法論 5 分開記錄。

## 與新階梯的關係

`plans/pokecard-backtitle-home-recover-unify` 不涵蓋本項：非 `force` 的 15 分鐘 `RunningCheck()` 失敗路徑維持 `RebootRemote()`。

## 待裁示

純記錄，未修復。下次重演時趁現場截全螢幕，確認 CRD 視窗狀態。

## 2026-10-05 第3次（啟動階段）

15:55:34 `find_games TIMEOUT: expected 2 but got -1` → `WhileForceBreak_Reboot #1`（第一次整機重開 15:54:43 完成後約50秒）。`155447_BackTitle_timeo.png`（已開檔）：本機桌面，前景是 cmd 視窗（`RunCMD` 的 log）與工作管理員，背景是另一個遊戲視窗（Nox 類），CRD 視窗不在畫面。累計3次（10-03 15:56、10-04 10:20、10-05 15:55）。


### 裁示結果(2026-11-10)
- 使用者在第 2 輪回答「以積極處理方向來說該怎麼規劃」→ 沒有選不處理。做法見 todo-phase-b-round2-active-plan-20261110.md 對應家族段：先唯讀查事實（原始碼逾時出口＋10-30 以後 log），有近期證據才排進階段 C，沒有證據只記最後發生日，不新增機制。此項 待裁示 視為已裁示。


## 2026-11-22 `/game-log-review pokecard`：第 4 次類似症狀，但畫面是 CRD 裝置清單頁，且 15 分鐘後靠 `OpenRemote` 自己接回（沒有重開機）

### 事實

出處：`0AutoLog\PokeCard_2026-11-21_Log.txt`（13:00 那輪，經 `#TMP` 入口的 C-2 `target=limit` 單跑）、`Detail\` 截圖（已開檔：`130849_BTbackpre`、`131542_BackTitle_timeo`、`131840_account1EBStuck`；未開：`130901`／`131208`／`131220`／`131525`／`131537`）。

1. 13:04:56 account2 `exit`、`ExitAPP start`，13:04:57 `ExitAPP finish`。之後 account1 每約 20 秒印一次 `account1 home`，沒有任何狀態前進。
2. 13:05:26 `BackTitle ad found`；**13:06:09 `BackTitle close GooglePlay tab`**（該樣板當下在畫面上比對到，表示這一刻遠端畫面還在）。
3. 13:08:49 `BackTitle generic: back key (miss x13)` → 13:09:01 `home verify=0`；13:12:09 `miss x22` → 13:12:20 `home verify=0`；13:15:26 `miss x31` → 13:15:37 `home verify=0`。
4. `130849_BTbackpre.png`（本機時鐘 下午 01:08）與 `131542_BackTitle_timeo.png`（下午 01:15）：整個畫面是**本機 Chrome 遠端桌面的「遠端裝置」清單頁**（ASUS-BX303U 線上、SVQ-10305DT005 線上、這個裝置 Rumi_V4 線上），沒有遠端桌面畫面，所以 `home verify=0` 與返回鍵都落在空處。
5. 13:15:42 `*_BackTitle_timeout` 截圖（`BACKTITLE_TIMEOUT` 15 分鐘，`PokeCard.py:128`、`BackTitle` 內 `time.time() - acc["status_time"] > timeout`）→ `RunningCheck()` → `utility.OpenRemote()`：13:15:44 `OpenRemote Click-ASUS-BX303U`。之後 `RunningCheck` 沒回 False，沒有 `WhileForceBreak_Reboot`、沒有 `RunCMD`／`Reboot.bat`。
6. `131840_account1EBStuck.png`（13:18）：遠端桌面已回來，兩個 MuMu 視窗都在，account1 在「對戰」分頁、account2 在首頁。13:18:03 account1 `enter`，13:18:16／13:18:28 `Enter_battle: step2 re-click 1／2`，13:18:41 `Enter_battle FAIL -> BackTitle`，13:19:19 `Enter_battle OK`，13:19:51 `account1 exit`，13:19:56 鎖在 `ExitAPP finish` 之後刪除。
7. 損失：account2 已收完、account1 在 13:04:57→13:18:03 之間沒有進展（約 13 分鐘，鎖一直被這輪持有）。

### 不能說

- 不知道 CRD 為什麼掉到裝置清單頁：13:06:09 畫面還在、13:08:49 已是清單頁，這中間沒有任何截圖。
- 不能說跟 13:04:57 account2 的 `ExitAPP` 有關（那之後 13:06:09 畫面還在）。
- 不能說跟 10-03／10-04／10-05 三次是同一個原因：那三次截圖是本機**桌面**（CRD 視窗不在畫面），這次是 CRD **裝置清單頁**；依方法論 5 分開記，只是都落在「CRD 遠端畫面不在」這個大類。
- 不能說已修復：這次結束靠的是既有 15 分鐘逾時，不是新機制。

### 待裁示

候選（需使用者決定，未動手）：`BackTitle` 在「返回鍵連續落空」時，順便判斷畫面是不是 CRD 裝置清單頁，是的話立刻 `OpenRemote()` 重連，不等滿 15 分鐘。這是「復原後再試」，符合規則 10，不是跳過；代價是 `BackTitle` 多一個偵測與一張樣板圖。證據只有這 1 次（累計 4 次類似、3 次是桌面、1 次是清單頁）。

### 裁示結果（2026-11-22）
- 使用者選「改，走 /game-fix」（選項：在返回鍵落空時加偵測並立刻重連，要新增一張樣板圖）。上方 `待裁示` 已裁示。
- 下一步：fix。只記錄，這次 review 不動程式碼；排進 `/game-fix --all pokecard` 的階段 C（C-2 之後），依流程做 known-good 快照、單跑實測、規則 10（只能重試不能跳過）。


### 裁示結果（2026-11-22 `/game-fix --all pokecard` 收尾）：本輪不動
- 使用者在收尾 AskUserQuestion 選「這輪先不動（Recommended）」（題目：裝置清單頁偵測修法，下一步怎麼走）。
- 效力只有一輪（game-fix `--all` 限制：本輪不用動的裁示效力只有一輪）。**程式碼沒動**，下次 `--all` 這項仍要重新處理。
- 與同日稍早「改，走 /game-fix」的裁示並存：那次是決定要修，這次是決定這輪不排進階段 C，兩者不衝突。

## 2026-12-05 `/game-fix --all pokecard`：補兩筆樣本（11-17、11-18）

- 11-17 15:22:14 account1、11-18 15:05:03 account2 的 `password marker mismatch -> leave room`，截圖 `152214_account1PwMisma.png`、`152230_pvp_leave_confi.png`、`150503_account2PwMisma.png`、`150519_pvp_leave_confi.png` 拍到本機桌面（Nox＋`PokeCard.bat` 視窗），遠端視窗不在畫面。
- 兩次都在 `EnterGame Reboot.bat`（15:22:11／15:04:59）後 3～4 秒：重開遠端之後，迴圈接著處理另一個帳號時對著本機桌面操作。
- 兩次都自行恢復（離房確認鈕 `Failed` → `home` → `OpenRemote` → `EnterGame`；OPEN 355 秒／283 秒），這段多花約 16 秒。

## 2026-12-05 `/game-fix --all pokecard`：裝置清單頁立即重連（進行中，`PokeCard.py` 未改）

- 離線比對：不用新樣板。既有 `libs/utility.sikuli` 的 `Enter_chrome_BX303-1.png`（`OpenRemote` 點的那張）在 7 張裝置清單頁樣本全部命中 0.985、位置 (616,170)；約 149 張非清單頁截圖分數最高 0。
- 做法：新函式 `RemoteListReconnectNew()`（偵測到清單列 → 記 log、截圖 `CrdList`、`utility.OpenRemote()`），在 `BackTitle` 開頭呼叫一次；呼叫後不 return，原有 15 分鐘逾時階梯照舊。
- 涵蓋範圍：只涵蓋 11-21 那種裝置清單頁。**本機桌面子情況（10-03、10-04、10-05、11-17、11-18）不涵蓋**，那些畫面上沒有清單列。
- 測試副本 `Sikulix-new\PokeCardCrdListTest.sikuli` 離線編譯通過，尚未實跑。測試時把 `PassClick` 換成空動作（避免在沒開遊戲的遠端桌面亂點），其餘 `BackTitle` 路徑照原樣。
- 確認事件：log `RemoteListReconnectNew device list -> OpenRemote` → `OpenRemote Click-ASUS-BX303U`；已連線與遠端畫面下呼叫回 False。

### 2026-12-05 11:0x 遠端筆電離線，測試未跑
- ASUS-BX303U 在 CRD 清單顯示灰色離線、「上次上線時間：上午10:39」（11:06、11:10 兩次截圖 `111033_CleanupPre.png`，已封存 `<NAS-SMB>\OldData\game-fix\pokecard\2026-12-05\MailTest_shots`）。離線原因沒有證據。當天遠端上最後一次排程是 Nikke（08:56 結束）。
- **清單樣板對離線列也會命中**：11:10:12 在離線清單上 `OpenRemote Click-ASUS-BX303U`，而且 `OpenRemote` 回 True。所以 (1) `RemoteListReconnectNew` 在筆電離線時會每次 `BackTitle` 都點一次離線列（點了沒反應，15 分鐘逾時階梯照舊）；(2) log 出現 `OpenRemote Click-ASUS-BX303U` **不能**當成已連線的證據。
- 判斷「沒連上」的做法（已實跑）：`OpenRemote` 後等 15 秒，清單樣板仍在＝沒連上（`runtime/OPERATION-DETAILS.md` §7）。
- 待筆電上線後跑 `PokeCardCrdListTest`；確認事件要加看截圖，清單頁之後要真的進到遠端桌面。

### 2026-12-05 12:02–12:08 live 通過，已接進 `PokeCard.py`
- 接法：`def BackTitle` 前新增 `RemoteListReconnectNew()`，`BackTitle` 開頭呼叫一次；其餘未改。編譯通過，重複片段檢查無新增。`BackTitle` 是每次呼叫只做一個動作的畫面分派（本身就是復原路徑），未改寫成 state flow。
- 單跑 1（12:02:55–12:04:43，接入前的測試副本）：預期各行都出現；`120356_CrdList.png` 清單頁、`120433_CTestAfter.png` 回到遠端桌面。
- 單跑 2（12:06:48–12:08:00，測試副本由接入後的正式檔重建、只換主區塊）：遠端畫面下回 False（`CTEST negative` 兩次皆 0）→ 清單頁 → `RemoteListReconnectNew device list -> OpenRemote` → `OpenRemote Click-ASUS-BX303U`；`120725_CrdList.png` 清單頁（ASUS-BX303U 線上）、`120756_CTestAfter.png` 已回到遠端桌面（兩張都開檔看過）。無 Traceback，鎖已刪。
- 限制：(1) 只涵蓋 11-21 型的裝置清單頁，本機桌面子情況仍未處理；(2) 筆電離線時每次 `BackTitle` 會點一次灰色列，15 分鐘階梯照舊；(3) 測試時 `PassClick` 換成空動作；(4) 排程輪裡自然出現的清單頁還沒看到（觀察中，見 `STATE.md` 晉升追蹤）。
- 測試副本與上面各張截圖已封存 `<NAS-SMB>\OldData\game-fix\pokecard\2026-12-05`（`PokeCardCrdListTest.sikuli`、`CrdList_shots`），核對雜湊後刪本機與 `R:` 鏡像。

## 2026-12-11 `/game-log-review pokecard`：12-10 重開機後 CRD 被本機桌面蓋住（唯讀，只記錄）
### 事實
- 12-10 23:57:54 `235752_account2PwMisma.png`（已開檔）：重開機後（23:57:39 遠端回來）CRD 視窗被本機桌面蓋住，前景是 Claude 桌面 app 與檔案總管。
- log：`CrdFrontNew remote desktop not on screen -> click CRD icon`，之後 23:58:11 `RemoteListReconnectNew device list -> OpenRemote`，流程接回，輪次最後 `GREEN`。12-09 同樣 `CrdFrontNew` ×2、12-10 ×2（12-08 為 0）。
### 不能說
- 不能說前景視窗是誰開的：使用者當時可能在用本機，無證據。
- 不能說 `CrdFrontNew` 已驗證：這兩日各有觸發並接回，但未逐次對照截圖，晉升計數不變。
