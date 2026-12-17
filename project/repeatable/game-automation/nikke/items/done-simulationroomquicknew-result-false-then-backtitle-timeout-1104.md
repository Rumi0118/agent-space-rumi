# 11-04 兩輪 SimulationRoomQuickNew 皆 Result False，之後 BackTitle 15 分鐘逾時

> 2026-11-06 /game-log-review nikke 建立。與舊 item [[todo-2026-10-23-simulationroom-buff-select-dialog-stuck]] 同一函式，但那份的觀察期結論是「True 不等於已處理」；這裡記 11-04 的失敗事實，另立。

## 事實
- 11-04 早、晚班各一次 `SimulationRoomQuickNew` 都 `Result False`，各自之後出現一次 `BackTitle_WhileForceBreak`（15 分鐘逾時）。（BackTitle 逾時共 5 次，其餘 3 次前面不是 SimulationRoom。）
- 開 `063736_BackTitleBreak.png`（06:37）：遊戲仍停在模擬室增益效果選擇對話框。
- 11-05 早（05:07 True）、晚（21:29 True）、11-06 早（05:26 True）三次皆 True。
- 本機 11-04 log 已被封存，`062231_SimNewConfirmFa.png`、`Confirm fail`／`SkipBuff still shown` 的原始行尚未回頭查。
## 不能說
- 不能說 11-05 起 True 代表已修好：沒有改過程式碼，只能說連續 3 次沒再失敗。
- 不能說增益對話框是 BackTitle 逾時的原因：06:37 截圖只證明逾時當下對話框還在，不證明誰先誰後。
- 不能說另外 3 次 BackTitle 逾時（04:21、05:02、07:31／19:56 其中不含 SimulationRoom 者）同一成因，Detail 截圖未逐張看。
## 待裁示
- 是否補查 11-04 NAS 的 `Confirm fail`／`SkipBuff` 行與 `062231_SimNewConfirmFa.png`，決定要不要改 `SimulationRoomQuickNew` 的確認步驟（需 /game-fix，不在此改）。

## 補查結果（2026-11-06 讀 NAS 11-03／11-04 log 與截圖）
### 事實
- 11-04 06:22:31 `Confirm fail` → Result False。`062231_SimNewConfirmFa.png`：遠端筆電上遊戲視窗整片白、中央只有載入圖示（方塊箭頭），沒有任何對話框。
- 11-04 19:41:31 `SkipBuff still shown` → 19:41:33 Result False。`194131_SimNewSkipBuffS.png`：「請選擇增益效果 1/3」彈窗還在，「不選擇」「確認」「跳過增益效果選擇」按鈕都可見。
- 11-03 05:24:03 還有一次 Result False（`BIOS update reset`，`052403_SimNewStartBIOS.png` 尚未開）。
- 所以 11-04 兩次 False 是兩個不同的失敗點（Confirm 逾時、SkipBuff 後彈窗未消失），不是同一個。
- 程式現況（Nikke.py:1059–1093）已經是完整 state flow：9 個 state（Start／Pick5／PickC／Quick／Confirm／SkipBuff／Battle／End／Finish），每步 `check` 是下一步要點的圖，`run_flow(FLOW, SimulationRoomQuickNewRecover)`；每步 action 結束都確認下一張圖有出現。
### 不能說
- 不能說 state flow 有缺 state：目前只能確認 9 個 state 的 check／action 對應是連續的；Confirm 逾時當下畫面是載入中白畫面，沒有任何一個 state 的 check 會在白畫面成立，所以 run_flow 回 False 是預期內，不是漏 state。
- 不能說 SkipBuff 彈窗不消失的成因：只知道點過 skip 圖（`1749690867047`，10 秒內）彈窗仍在；是沒點到、點到但伺服器慢、或點到別的按鈕，沒有證據。
### 裁示結果（2026-11-06）
- 使用者原話：「他應該要走 STATE FLOW，查一下是不是完整的 STATE FLOW」。
- 查證結論：已是完整 state flow（見上）。`待裁示` 已裁示。
- 下一步（defer，不動程式）：兩種失敗點各只出現 1 次，之後連續 3 次 True，先不改；若 Confirm 逾時（載入白畫面）或 SkipBuff 後彈窗未消失再出現，走 `/game-fix` 針對該 state 查。

## 2026-11-08 /game-log-review nikke 追加（11-07 再現）
**事實**
- 11-07 21:05:09 SimulationRoomQuickNew_Start → 21:10:38 `Battle fail`、21:10:39 `Result False`；截圖 `211038_SimNewBattleFai.png`：遊戲視窗全白、中央載入圖示。其後 21:10 → 21:26:14 ExitAPP_Start 之間約 16 分鐘（`21:26:22 BackTitle_WhileForceBreak`，截圖 `212613_BackTitleBreak.png`），之後重啟遊戲。
**不能說**：白畫面成因（遊戲卡載入／網路／其他）未查；與 11-04 案例是否同因無證據。
**待裁示**：兩次（11-04、11-07）後是否升級處理（例如 Result False 後直接進救援，不等 BackTitle 逾時）；沿用本 item 既有待裁示。

## 裁示結果（2026-11-08）
- 使用者選：「再觀察一次」。決定：defer，下次再現再處理。待裁示 已裁示。

## 第三次出現（2026-11-08 /game-log-review，game day 11-08）

### 事實
- 05:46:40 SimulationRoomQuickNew_Start → 05:46:48 `unknown stage` → 05:50:25 `Battle fail` + `Result False`。
- 截圖 `055025_SimNewBattleFai.png`：遊戲視窗全白＋中間載入圖示（與 11-07 21:10 同樣畫面）。
- 05:50:25 之後 log 靜默，直到 06:06:21 `ExitAPP_Start` → 06:06:28 `BackTitle_WhileForceBreak`（約 16 分鐘無進展）。
- 截圖 `060620_BackTitleBreak.png`（06:06:20）：遊戲已不是白畫面，停在模擬室「SECTOR C CLEAR／FINAL REWARD／模擬結束」按鈕畫面（也就是遊戲本身已載完，畫面可操作）。
- 之後 06:06:47 啟動 launcher、06:08:39 `EnterGame RebootRemote`（11-08 這輪唯一一次）、06:14 再開 launcher，約 06:18 才續跑 InterceptionBOSS（約 12 分鐘救援）。

### 不能說
- 不能說白畫面是「戰鬥失敗」：白畫面是載入中，且 16 分鐘後畫面顯示的是通關結算（SECTOR C CLEAR），`Result False` 可能是在載入白畫面時誤判。
- 不能說靜默 16 分鐘的原因：這段 log 沒有任何行，不知道卡在哪個等待。
- 不能說 11-04、11-07、11-08 三次完全同因（僅現象相似）。

### 待裁示
- 這是第三次（11-04、11-07、11-08）。使用者 11-08 先前裁示「再觀察一次」已用完；是否進入 `/game-fix`：回原始碼確認 `Result False` 的判定條件與 05:50:25 後的等待迴圈（為何靜默 16 分鐘）。

### 裁示結果（2026-11-08，第二次 review 後）
- 使用者選「現在去查並修」。待裁示已裁示 → 決定：fix，走 `/game-fix`（回原始碼查 `Result False` 判定條件與靜默 16 分鐘的等待迴圈）。本次 review 只記錄，未改程式碼。


## /game-fix 處理記錄（2026-11-08，裁示「現在去查並修」之後）

### 事實
- known-good 快照：`D:\GameKnownGood\Nikke\2026-11-08_1034`（388 檔，依據 11-08 04:06–07:28 乾淨跑完的 log）。
- 11-07 21:10 與 11-08 05:50 兩次 `Battle fail` 的當下截圖都是**白畫面＋載入圖示**（證據副本：`items/evidence/1107_211038_...`、`1108_055025_...`）。「模擬結束」樣板圖（`1749691022536.png`）在同日成功的輪次有比對到，且失敗後約 15 分鐘的截圖顯示該按鈕在畫面上 → 樣板圖本身沒問題，是載入延遲，符合方法論 3 可延長等待的條件。
- 改動：`Nikke.py` `SimulationRoomQuickNewBattle()` 內 `SimulationRoomQuickNewSeen("1749691022536.png",10,"Battle")` 等待 10→60 秒（一行註解指向本 item）。`exists()` 找到即返回，正常路徑耗時不變；只有失敗路徑多等最多 50 秒。
- **單跑驗證失敗，原因不在改動本身**：今天模擬室已通關（SECTOR C CLEAR，證據 `1108_110439_...`），「開始模擬」按鈕不存在，Start 步驟必定失敗，單跑走不到 Battle 步驟。三次單跑（10:45、10:52、10:59）結果都是 `Start fail` → `Result False`。
- **重現了 16 分鐘靜默**：第三次單跑 `Start fail` 後 `BackTitle()` 空轉 15 分鐘 → `BackTitleBreak`（11:20:22）→ `ExitAPP`；截圖停在 SECTOR C CLEAR（證據 `1108_112020_...`）。即 `BackTitle()` 在模擬室「已通關」畫面出不來，這與 11-07、11-08 的 BackTitleBreak 截圖畫面相同。
- 已清理：`#TMP`/`#DBG` 全部拿掉（grep 無輸出）、測試截圖已清、遊戲已 `ExitAPP`、鎖已釋放。

### 不能說
- 不能說「已修復」：60 秒是否足夠、白畫面實際持續多久，沒有資料（白畫面無法按需重現）。要等排程實際遇到白畫面，看 log 是否 `Battle` 通過。
- 不能說白畫面的成因（網路／遊戲載入／CRD 重繪）。
- `FinishBattle("1722242925650")` 少 `.png`（Nikke.py:1061，其他呼叫處都有 `.png`）：沒有證據顯示它造成這次問題，**沒動**，只記錄。

### 待裁示
1. `BackTitle()` 在模擬室 SECTOR C CLEAR 畫面出不來（約 15 分鐘空轉）。可行做法：(a) 不處理，靠步驟 Battle 等待加長減少進入此狀況；(b) 在 `SimulationRoomQuickNew` 結果為 False 時，先點一次「模擬結束」再 `BackTitle()`（只改這個函式）；(c) 在 `BackTitle()` 的 Normal Check 加一條（共用函式，影響所有呼叫者）。尚未動手，等使用者裁示。
2. 明天排程（game day 11-09 04:00 後）第一次 SimNew 若又出現 `Battle fail`，看 `HHMMSS_SimNewBattleFai` 截圖是否仍為白畫面；若 60 秒內通過則記為 live 成功。

## 2026-11-09 /game-log-review nikke 追加
**事實**
- 11-08 晚（game day 11-08）：`00:37:52 SimNew Start fail → Result False`，截圖 `003751_SimNewStartFail.png` ＝ SECTOR C CLEAR／「模擬結束」對話框（已通關）。其後 `BackTitle` 空轉到 `00:53:06 ExitAPP`（約 15 分鐘），截圖 `005305_BackTitleBreak.png` 仍是同一個 SECTOR C CLEAR 畫面。這是本 item 待裁示 1 的第二次出現（第一次為 11-08 白天我自己的單跑，三次都同畫面）。
- 該失敗點是 `Start`，不是 `Battle`：本次**沒有走到 Battle 步驟**，所以 60 秒等待沒被這案例驗證。
- 11-09 早上排程（`05:13:16`）：`SimNew Result True`，無 Battle fail，60 秒等待同樣沒被行使（未遇白畫面）。
**不能說**
- 不能說 60 秒等待有效或無效（兩輪都沒遇到白畫面）。
- 不能說「Start fail」的原因：同一天晚上在已通關狀態重跑 SimNew 是否為排程設計（晚間第二輪）尚未查；本次只是記錄「已通關畫面上 Start 找不到 → BackTitle 出不來」再現。
**待裁示**：沿用上方待裁示 1（(a) 不處理／(b) 結果 False 時先點「模擬結束」再 BackTitle／(c) 改共用 BackTitle），加一個新事實：晚間第二輪每天都會走到這個已通關畫面的話，(a) 代價是每天一次 15 分鐘空轉。

## 裁示結果（2026-11-09）
- 使用者選：「只改模擬室函式（Recommended）」＝(b) 結果 False 時先點「模擬結束」再 `BackTitle()`，只動 SimNew 函式，不改共用 `BackTitle()`。待裁示已裁示；下一步走 `/game-fix`（本次 review 不動碼）。

## /game-fix 處理記錄（2026-11-09 17:18～19:11，裁示 (b)）
### 改動
- `Nikke.py` `SimulationRoomQuickNew()` 結尾：`Result False` 時先 `pic_click("1749691022536.png")`（模擬結束）與 `pic_click("1749691040762.png")`（其後確認），皆 `method="exist"`，再 `BackTitle()`。共用 `BackTitle()` 未動。快照 `D:\GameKnownGood\Nikke\2026-11-09_1718`。
### 單跑（NikkeSimRoomNewTest，排隊 1 小時 45 分等 PokeCard 放鎖）
- 事實：19:04:35 Start → 19:08:23 SimNew Start → 19:09:27 `Start fail` → `Result False` → 19:10:35 End／ExitAPP → 19:10:42 鎖已刪；我的 java 已結束。`Result False` 之後到收尾約 1 分鐘（先前同情境 BackTitle 空轉 15 分鐘）。
- 這次 False 的畫面**不是 SECTOR C CLEAR**：`190927_SimNewStartFail.png`（證據副本 `items/evidence/1109_190927_SimNewStartFail_start-page-click-not-advance.png`）是模擬室首頁，「開始模擬」鈕在；stdout 顯示最後一次點擊位置 (973,625) 之前有 `RobotDesktop: checkMousePosition` 警告（滑鼠位置與預期不符）。點完 5 秒內沒進到下一頁。
- 新增的兩個 exist 點擊在 `Result False` 與後續 BackTitle 點擊之間**沒有任何 CLICK 紀錄**（畫面上沒有「模擬結束」鈕）→ **新分支這次沒被觸發**。
### 不能說
- 不能說已修復：SECTOR C CLEAR 已通關畫面的情境沒被實測，新分支點「模擬結束」是否有效、點完會不會誤觸，沒有 live 證據。
- 不能說 `Start fail` 的成因：滑鼠位置警告是否導致點擊沒送達，只是並存的事實，沒證據相連。這次是另一種 `Start fail`（首頁點了沒前進），與 11-08 的已通關畫面不同。
- 「BackTitle 這次 1 分鐘完成」只說明首頁情境，不代表 SECTOR C CLEAR 情境會好。
### 後續
- 測試資料夾 `NikkeSimRoomNewTest.sikuli` 保留（尚需再測已通關畫面），已補上結尾 `ExitAPP()`。等 live 實測 SECTOR C CLEAR 或排程自然遇到後再封存。
- 測試截圖 `190927_SimNewStartFail.png` 已依規則 9 封存到 OldData（MANIFEST 已寫）。

## 2026-11-18 /game-fix --all 盤點（唯讀，未改程式）
**事實**：11-18 早班（Start 04:xx／End 1/1）本機 log：`InterceptionBOSS battle 1–5 result:True`（05:18:53–05:20:28）、`PVProokie_Daily 5 battles done`（04:58:05）、OpenBox 完整跑完（06:00–06:02）；無 Exception、無 BackTitle／RebootRemote（14:39 的 RebootRemote Fail 是我單跑 ExitAPP 測試所致，非排程）。11-17 的 `BackTitle_WhileForceBreak` 11:22:34 是單跑測試窗，不是排程。
**不能說**：今天沒有症狀不等於已修好；各 item 原本的待驗證條件（晚班 DailyDone Skip、`not enter` 分支、模擬室白畫面等）仍待自然排程事件。
**待裁示**：無。本輪未動程式碼，維持觀察。

## 2026-12-04 /game-fix --all nikke 現況
12-02～12-04 各輪 Result True；另有 `SimulationRoomQuickRetryNew` 已接線，重試分支等自然事件。

## 2026-12-12 /game-fix --all 查證
12-05～12-12 SimulationRoomQuick Result True 41 次、Result False 0 次。
