# todo：App 改版後自對戰（self-PVP）私人房進入流程改寫（2026-10-29）

優先級：普通。
狀態：**已結案（2026-12-05），結案依據見檔尾「重新判定」段。**（下方「程式改動」「實測紀錄」為 10-29 房主／參加者分流版，已被 10-30 簡化版取代，保留作歷史。）
方法：`project/repeatable/game-automation/sikulix-maintain-method` 的 `sop-default-fix-flow.md`（單一函式 toggle 跑、自己迭代到實測成功）。使用者 10-29 裁示：「APP 改版了／這一段的步驟要改／中間多了好幾段 STEP」「反正舊的 FLOW 跑不了了 直接改舊的就好了」「可以，現在跑」（授權範圍：僅 `PersonalEnterSelfPVP` 這個 FLOW；跑時會接管滑鼠）。

## 事實

### 觀察到的新流程（點「私人對戰賽」之後）
- 房主（account1）：私人對戰賽頁 →「邀請」→ 設定頁（`pvp_setting_header`）→ 點「設定密語」→ 對話框（標題「設定密語」）→ 輸入框填 `zxcvbnml`、OK → 回設定頁（出現密語）→「開始」→ 房間頁。
- 參加者（account2）：私人對戰賽頁 →「加入」→ 加入頁（`pvp_join_header`）→ 點密語列 → 對話框（標題「輸入密語」）→ 填 `zxcvbnml`、OK → 房間頁。
- 舊的「使用密語」按鈕、舊 `Self_pvp_password()` 流程對應的畫面不再出現。

### 程式改動（`PokeCard.py`，備份 `PokeCard.py.bak_20261029` 在本 session scratchpad，之後會被清）
- `PersonalEnterSelfPVP` 的 FLOW 改寫：共用前三步（`Enter_battle`、`Enter_PVP`、`Enter_private_pvp`）後，依 `account_name` 分兩條：account1 走 `Enter_invite_setting`→`Open_password_dialog`→`Fill_password`→`Start_room`；其餘帳號走 `Enter_join_page`→`Open_join_password_dialog`→`Join_room`。每步各有自己的 `check`；`Self_pvp_password()` 已移除。
- 對話框偵測改用「標題」樣板（`pvp_password_setting_title.png`／`pvp_password_dialog_title.png`），不用輸入框佔位字樣。原因（有證據）：失敗截圖 `235308_pvp_password_in.png` 顯示輸入框已預填 `zxcvbnml`，空欄位佔位圖 `pvp_password_input_guest` 因此找不到。
- 填密碼前以標題為錨點點輸入框（相對偏移：設定密語 122px、輸入密語 150px，實測），按 `Key.BACKSPACE` 12 次清掉舊內容再 `slow_type`。
- 新增樣板：`pvp_invite_btn`、`pvp_join_btn`、`pvp_setting_header`、`pvp_join_header`、`pvp_join_pwd_row`、`pvp_start_btn`、`pvp_password_setting_title`、`pvp_password_dialog_title`。
- `handle_battle_self_ready`（要求 `pvp_password_ready_marker` 兩個帳號都在）未改。

### 實測紀錄（兩個 MuMu 視窗、單函式 harness，主 log 最新在前）
- 23:52：account1 25 秒完成；account2 失敗在 `Open_join_password_dialog`（輸入框預填，佔位圖找不到）。
- 23:59：account2 從對話框續跑 → 20 秒進房。
- 00:02：標題樣板版第一次整段重跑：account1 的 `Open_password_dialog` 之後對話框內沒有輸入，`PersonalEnterSelfPVP -> 0`；account2 因沒有房間出現「錯誤／無法參加」。同次發現：偏移量 150 對設定密語對話框是錯的（點在輸入框外）。
- 另一個獨立發現：`Key.DELETE` 經 Chrome 遠端桌面會被打成 `.` 字元（截圖 `zxcvbnmlzxc..........`），所以清欄位只能用 BACKSPACE。
- 00:03：兩個帳號都在對話框上（account2 預填 `zxcvbnmlz`）→ 兩邊 21／17 秒進房，marker=1 header=1。
- 00:05：兩個帳號都從「對戰」主頁出發的完整整段（兩個對話框都已記住密碼）：account1 27 秒、account2 23 秒，兩邊截圖都在房間頁、密語 `zxcvbnml`，marker=1 header=1。

## 不能說
- 只有上述幾次單函式實測。沒有看到排程整天 `RunSelfPVP` 實際跑、也沒有看到之後的對戰與 `handle_battle_self_ready` 的 marker 2 張檢查在這組新畫面下通過。
- 沒測：房間已存在時房主再按邀請會怎樣；房主沒開房、參加者先到時 `Join_room` 的失敗路徑（00:02 只看到遊戲端顯示「無法參加」，函式回傳 0）；`BackTitle` 救援路徑在新頁面上的行為。
- 輸入框偏移（122／150px）是依這兩個視窗的 516×965 區域實測，視窗大小若變就要重量。

## 待裁示
- 舊樣板 `pvp_use_password_btn.png`、`pvp_password_input_host.png`、`pvp_password_input_guest.png`（目前仍留在資料夾；掃過 `Sikulix-new` 底下所有 `.py`，已沒有任何程式碼引用這三張）是否刪除。
- 下一次排程實際跑到 self-PVP 時，是否讓我讀 log 補觀察。
- 舊 item `todo-selfpvp-password-state-flow-passive-observation.md` 對應的函式已被移除：使用者 10-30 裁示封存，已移到 `../archive/2026-10-30-done-items/`。

## 2026-10-30 簡化：兩邊都用「加入→輸入密語」（使用者提議「兩邊都用加入 然後輸入密語 也可以作用 你試試看 這樣會簡單很多」）

### 事實
- 手動實測：兩個帳號都走私人對戰賽→「加入」→密語列→輸入同一組密碼→OK，沒有任何一方先邀請／設定密語／開始；沒有預先存在的房間時，第一個加入者直接進房間頁；兩邊都按「對戰！」後被配對（先攻／後攻）並進入對戰。（房間頁本身不證明同房，是按「對戰！」後的配對證明。）
- `PersonalEnterSelfPVP` FLOW 改為：`Enter_battle`、`Enter_PVP`、`Enter_private_pvp`、`Enter_join_page`、`Open_join_password_dialog`、`Join_room`（兩帳號共用同一條，不再依 `account_name` 分流；`account_name` 仍給 `Enter_battle` 診斷標籤用）。已移除 `Enter_invite_setting`／`Open_password_dialog`／`Fill_password`／`Start_room`。
- 單函式 harness 實跑（兩個 MuMu 視窗、從「對戰」主頁出發，主 log 00:23–00:24）：account1 25 秒、account2 26 秒，兩邊 `PersonalEnterSelfPVP -> 1`，marker=1 header=1，截圖兩邊都在房間頁、密語 `zxcvbnml`。
- harness 本身缺陷（非產品程式）：需手動設 `acc["status_time"]`，否則偵測不到階段進 `BackTitle` 時 `TypeError`（主流程會先設，已在 harness 補）。
- 簡化後 `PokeCard.py` 內已無任何程式碼引用：`pvp_setting_header`、`pvp_start_btn`、`pvp_password_setting_title`、`pvp_password_set_btn`、`pvp_use_password_btn`、`pvp_password_input_host`、`pvp_password_input_guest`。`pvp_invite_btn` 仍用於「私人對戰賽」對話框偵測。

### 不能說
- 只有上述單函式實測加一次手動配對；沒看到排程整天 `RunSelfPVP` 實跑，也沒看到 `handle_battle_self_ready`（要求 `pvp_password_ready_marker` 兩帳號共 2 張）在新流程下的實際通過、後續對戰流程與 `BackTitle` 在新頁面上的救援行為。
- 兩邊「同時先後」加入的時序競爭（誰先誰後、間隔多久仍能配對）沒測；手動那次兩邊間隔以人工操作為主。

### 待裁示
- 上列 7 張已無引用的舊樣板圖（`pvp_setting_header`、`pvp_start_btn`、`pvp_password_setting_title`、`pvp_password_set_btn`、`pvp_use_password_btn`、`pvp_password_input_host`、`pvp_password_input_guest`）是否刪除（我不自行刪）。
- 舊 item `todo-selfpvp-password-state-flow-passive-observation.md`：使用者 10-30 裁示封存，已封存。（7 張舊樣板圖：使用者 10-30 裁示刪除，已刪除。）
- 是否讓我在下一次排程實際跑到 self-PVP 時讀 log 補觀察。

## 2026-10-30 04:08 排程實跑觀察（簡化版上線後第一次整天 RunSelfPVP）

### 事實
- 排程在 01:52:45 啟動 `PokeCard`（`RunSelfPVP(5)`），持有 `RemoteRun_lock.txt`；04:08 仍在跑，沒有結束。同時間 Nikke／GF2／Ankulua／Bahamut 的 java 在 04:01 起各自啟動，卡在等 lock（它們各自的 `Semaphore wait` 無逾時）。
- 主 log（`PokeCard_2026-10-29_Log.txt`，01:52–04:08 共 1257 行）：`pvp_password_dialog_title.png` Found 45 次；`pvp_private_room_header.png` Found 0 次；`pvp_password_ready_marker.png` Found 0 次。約每 12 分鐘出現一次 `accountN ENTER timeout 10min -> STATUS_HOME`（02:40、02:52、03:05、03:18、03:30、03:43、03:54、03:57、04:06 …）。
- 失敗截圖 `Detail\040051_pvp_private_roo.png`（04:00:51）與 `040342_pvp_private_roo.png`（04:03:42）：左視窗（account1）為整片空白淺色頁（下方標籤列有）、右視窗（account2）停在「對戰」首頁（與他人對戰／單人對戰，與 10-29 之前的舊首頁相同）。兩張相同。
- 對照：同日 00:23–00:24 的單函式 harness（lock 手動持有）兩帳號都 25／26 秒進房、marker=1。

### 不能說
- 空白頁是載入中、被伺服器拒絕、還是輸入密碼／OK 沒生效，截圖不足以判定（只有失敗當下兩張，沒有 dialog 之後逐步截圖）。
- 不知道為何同一份程式 harness 成功、排程實跑 45 次嘗試 0 次成功；差異候選（排程重開模擬器後的狀態、密碼對話框預填內容、伺服器端狀態）都沒有證據，不推論。
- 右視窗的「對戰」首頁看起來是另一版畫面（有「單人對戰」「他人的牌組」），與我 00:23 看到的 `與他人對戰／私人對戰賽` 頁不同，是否為 `Enter_battle` 之後的中間頁沒確認。

### 待裁示
- 是否要我停掉這個還在跑的 PokeCard 排程 java（pid 9128/20080）以釋放 lock，之後重新單函式實跑除錯（停程序需你同意）。

### 2026-10-30 使用者指示：拿掉 enter 10 分鐘逾時
- 使用者說「把 12 min enter timeout 拿掉」。PokeCard.py 的 handle_enter 刪除 ENTER_TIMEOUT 檢查（超時就寫 `ENTER timeout 10min -> STATUS_HOME` 並轉 STATUS_HOME），同時刪掉只被它使用的常數 ENTER_TIMEOUT（全專案 grep 無其他引用）。已在跑的排程 java 載入的是舊程式，下一次啟動才生效。
- 不能說：拿掉後 enter 階段卡住時不會再自動轉 HOME 重來；是否會空轉到別的逾時（BACKTITLE_TIMEOUT、SECONDARY_TIMEOUT 不在 enter 路徑）沒有驗證。

### 2026-10-30 09:45 使用者提示「單帳號和雙帳號的讀取速度差很多」→ 房間頁等待 30→90 秒
- 事實：排程雙帳號實跑（04:00–09:42）Join_room 的 `pvp_private_room_header` 等待 30 秒用盡 0 次成功；失敗當下截圖（040051、040342、093933）account1 為整片空白淺色頁；單帳號 harness（00:23）同一程式 17 秒內進房（dialog title 00:23:39 → room header 00:23:56）。PokeCard.py Join_room 的 `pvp_private_room_header.png` find 等待由 30 改 90 秒（與 Enter_join_page 的 90 秒一致）。
- 不能說：雙帳號下房間頁實際需要多久載入沒有量測；90 秒夠不夠、空白頁是否就是載入中，都還沒有實跑證據。已在跑的排程 java 載入的是舊程式。

## 2026-10-30 09:53 停掉重跑（新碼：無 ENTER timeout、房間標頭等 90 s）

事實：
- 09:5x 已停排程的 PokeCard java（pid 17848/12724，08:59:41 啟動、跑舊碼）；`RemoteRun_lock.txt` 仍在（原由該 run 持有；Ankulua java 20400/18192 在等鎖，我沒刪鎖以免它搶滑鼠）。
- 重建 `PokeCardTest.sikuli` 測試腳本，以新碼依序對 account1/account2 呼叫 `PersonalEnterSelfPVP`：09:55:07 起 account1 `Enter_battle: step2 re-click 1、2` → `END account1 -> False elapsed=49`；account2 `unknown stage` → `END account2 -> False elapsed=45`。兩者皆未進到密語對話框，`pvp_private_room_header` 等待段完全沒執行到。
- 主控台輸出每次點擊都有 `RobotDesktop: checkMousePosition: should be L(x,y) but after move is L(365,950)`；用 PowerShell 直接 `SetCursorPos(900,500)` 回傳 False、游標固定 (365,950)（連續兩次）。此時前景視窗屬於 `remoting_desktop`（Chrome 遠端桌面 host，pid 10108）；`remoting_host` 啟動於 08:31:42。
- 即：這一輪的失敗是「本機滑鼠被鎖住、點擊沒送出」，不是 FLOW 或等待秒數的結果。

不能說：
- 90 s 等待是否足夠 —— 這輪沒走到那一步，沒有觀察。
- 08:59 與 01:52 起的排程失敗是否也是同一個滑鼠被鎖原因 —— 沒有該時段的 SetCursorPos/checkMousePosition 證據，不下結論（排程 run 的主控台輸出沒保留）。

待裁示：確認是否有人正連入本機（08:31 起的 CRD host 連線）並釋放後，再重跑；重跑前需決定孤立的 `RemoteRun_lock.txt` 要不要刪（刪了 Ankulua 會接手）。


## 2026-10-30 10:00–10:25 「停掉重跑」「再重跑一次」實跑觀察（新碼：header 等 90 s、無 ENTER timeout）

### 事實
- 已停掉排程的 PokeCard java；暫用 `PokeCardTest.sikuli` harness 重跑。第一次兩帳號 False（49 s／45 s），當時滑鼠被鎖（`SetCursorPos` False、游標卡 365,950、前景 `remoting_desktop`），不是流程問題；10:00 前後恢復。
- MuMu 視窗不在 → `EnterGame()` 開兩視窗耗 265 s；視窗開了 ≠ 遊戲載入完，兩帳號都在骨架畫面／標題畫面「點擊畫面開始遊戲」停留很久（我的 harness 當時只等首頁標記、沒人點標題，帳號2 因此一直停在標題；改成迴圈呼叫 `BackTitle(acc)` 後 account1 27 s、account2 101 s 到首頁）。
- 10:07:37 account1 到密語對話框、輸入密語後，`pvp_private_room_header` 90 s 內沒找到（`END account1 -> False elapsed=145`）；截圖當下 account1 是空白淡色頁；10:17 截圖 account1 已是房間頁（顯示密語 zxcvbnml、對戰！鈕）——即房間頁有出現，只是晚於 90 s。
- 兩帳號都在首頁後再跑一次：10:21:44 account1 到密語對話框，10:23:31 `END account1 -> False elapsed=140`（header 90 s 內沒找到）；失敗截圖 `Detail\102331_pvp_private_roo.png` 顯示 account1 空白頁；10:24 截圖 account1 已是房間頁（對戰！鈕在）。同時 account2 在 10:23:49 `Enter_battle` 失敗（elapsed=18；截圖 `Detail\102349_account2EBSP.png` 顯示對戰分頁「牌組」鈕還沒渲染完）。
- 對照：00:23 同一組函式 harness，account1 對話框 00:23:39 → 房間 header 00:23:56（17 s）。
- 我已手動按返回＋OK 讓 account1 離開房間，兩邊目前在對戰分頁。

### 不能說
- 不能說 90 s 不夠是「因為另一個帳號未載入」：第二次兩邊都在首頁仍然超過 100 s。
- 不能說原因是伺服器、遠端筆電負載或雙視窗；沒有直接證據。00:23 與 10:xx 的差別（時間、Ankulua java 等 lock、遠端筆電狀態）未分離。
- 不能說整個 FLOW 在現在狀態可通；兩次 False 之後兩帳號都沒有完成 `PersonalEnterSelfPVP -> 1`。

### 待裁示
- 房間頁載入時間今天兩次 >100 s（00:23 為 17 s）。候選：(a) 先量時間分佈再決定等待值（harness 只量 header 出現所需秒數，不改產品碼）；(b) 把等待改成更長（會碰「精準度優先於延長 timeout」）；(c) 維持 90 s，失敗後交給 `BackTitle`／下一圈重試。使用者決定。
- 暫時的 `PokeCardTest.sikuli` 尚未刪（供下次重跑）；孤兒 `RemoteRun_lock.txt` 仍在（刪了 Ankulua java 會取得滑鼠）；`pvp_setting_pwd_filled.png` 是否刪除。


## 2026-10-30 11:51–12:17 「你自己重試到進房間成功」實跑觀察（header 等 300 s、Enter_battle 步驟補等 90 s）

### 事實
- 兩處改動都只在 `PersonalEnterSelfPVP` 內：(1) Join_room 的 `pvp_private_room_header.png` find 等待 90→300 s；(2) FLOW 步驟 Enter_battle 的 action 改為 `Enter_battle(...) or bool(region.exists("pvp_s1_ready_wanfa.png", 90))`（共用的 `Enter_battle` 未動）。依據：前一輪失敗截圖顯示 header 超時後房間頁才出現、account2 對戰分頁超時後才渲染完。
- 實跑（暫時 harness，從首頁／對戰分頁起跑，每次用 `BackTitle` 確認兩帳號在首頁）：
  - 12:02:33 account1 `-> True`（header 在密語對話框後 139 s 出現）。
  - 12:09:10 account2 單獨 `-> True`（elapsed=200，header 在對話框後 156 s）。
  - 一次完整兩帳號連續執行（12:10:41 起）：account1 12:13:34 `END -> True elapsed=172`（header 在對話框後約 139 s）、account2 12:17:06 `END -> True elapsed=211`（header 在對話框後約 155 s；其間 `unknown stage`、`Enter_battle: step2 re-click 1`）。
  - 12:17 截圖：兩個 MuMu 視窗都在「私人對戰賽」房間頁，密語 zxcvbnml，各有「對戰！」鈕。
- 房間頁出現秒數 139–156 s，仍遠大於 00:23 的 17 s。

### 不能說
- 房間頁載入慢的原因（伺服器／遠端筆電負載／雙視窗）沒有證據；300 s 是依觀察上限（≈156 s）留的餘量，不是量測出的上限。
- 沒有觀察：兩邊按「對戰！」後的配對、`handle_battle_self_ready` marker==2、`BackTitle` 在新頁面的行為、整天排程 `RunSelfPVP` 流程、第二天以上是否仍是這個延遲。
- 4 次實跑（共 4 個帳號次）全 True，不等於穩定；樣本都在 12:02–12:17 同一段時間。

### 待裁示
- 300 s 與「Enter_battle 步驟補等 90 s」是依觀察加的等待，與「精準度優先於延長 timeout」方向有張力；使用者決定是否保留，或改成量時間分佈後再定。
- 孤兒 `RemoteRun_lock.txt` 仍在（Ankulua java 18192/20400 等它，刪了會取得滑鼠）；何時刪由使用者決定。
## 2026-11-01 17:24–18:14 實跑觀察（game-log-review pokecard）
### 事實
- 17:10 於 `handle_battle_self_ready` else 分支加了「密碼標記不符 → 離開私人房間」3 行（快照 `D:\GameKnownGood\PokeCard\2026-11-01_1705`）。
- 17:24:58 起新一輪（含該改動）：account1 17:34:38 密碼視窗 → 17:36:32 `Found pvp_password_ready_marker.png` + `pvp_private_room_header.png` → 17:41:13 `battle self start`；之後 17:52、17:58、18:05、18:11 共 5 次 `battle self start`，18:14:22／18:14:27 兩帳號 `Finish -> win count: 5/5`。
- Detail log 沒有 `password marker mismatch -> leave room`（本輪該分支沒被觸發）。
- 17:36:34 至 17:41:13 間有一段 `battle self ready` ↔ `account2 not ready` 等待（約 4.7 分鐘，account2 當時尚在 `enter`/`unknown stage`）。
### 不能說
- 不能說新增的 3 行已被驗證有效——本輪沒觸發它。不能說 16:xx 那輪的少打 `x` 已解決：本輪兩帳號都打對密碼，無法分辨是修了什麼，還是這輪剛好沒掉鍵。
- 不能說修改前後差異造成這次成功（無對照）。
### 待裁示
- 3 行改動保留與否；若之後仍有「少一個字元」類事件，再看是否需要追查掉鍵原因（本項目前無資料）。

## 2026-11-01 22:14–23:41 這輪（game-log-review pokecard）
### 事實
- 22:14:33 `RunSelfPVP START win_target=5`，同刻 `daily_win_count` 檔 `count = 5`，兩帳號不需再打 SelfPVP；22:22:06 起進入 `enter`→`friend_click`，沒有 `battle_self_ready`／開戰。22:14–23:41 主 log 沒有 `password marker mismatch`。
### 不能說
- 17:10 加的 3 行（離房）本輪仍沒被觸發，不能說已驗證；只有在新的一天 SelfPVP 打到密碼不符時才會是第一個樣本。
### 待裁示
- 無。

## 2026-11-02 14:52–15:53 這輪（game-log-review pokecard）
### 事實
- 15:04:50 account1 `battle self ready` → **15:04:51 `account1 password marker mismatch -> leave room`**（17:10 加的離房 3 行第一次被觸發，本輪僅 1 次）→ 15:05:01 `account1 not ready`；account2 當時在 `enter`／`unknown stage`／`BackTitle ad found`（15:05:02–15:05:07）、`Enter_battle step2 re-click 1`（15:05:45）。
- 15:08:35 `account1 enter`、`detect Join_room` → 15:08:36 account2 `battle self ready`、`battle self ready`（沒有第二次 mismatch）→ 15:08:45 `battle self start`；離房到 `battle self start` 約 3:54。之後 5 場 `win count` 1/5→5/5（15:10:49、15:23:14、15:33:06、15:40:07、15:52:23），兩帳號 5/5（15:52:59／15:53:18）。
- 已開截圖：沒有開（15:04–15:08 只有 `150538_pvp_s1_ready_wa.png`、`150545_account2EBSP.png`，沒開）。
### 不能說
- 不能說離房 3 行有效：只有 1 個樣本，離房後約 3:54 才 `battle self start`，期間 account2 也在做 `Enter_battle` 重點（15:05:45）；不能分辨是離房後重輸入密碼成功，還是 account2 剛好此時到位。
- 不能說「少打字元」成因已知：本輪沒開當時畫面，不知道是少打或其他不符。
- 本輪 selfPVP 全程 14:52→16:46:47（含 friend_click 約 32 分、daily_reward v2、mail_receive），`friend_click` 與每日任務不屬於本項。
### 待裁示
- 3 行改動保留與否：本輪 1 次觸發後同輪內配對成功；是否要為下一次觸發加取證截圖（只加截圖）由使用者決定。
## 2026-11-04 23:00 selfPVP 兩個行為修回（使用者回報：點擊無效／對戰沒同時按）

事實
- 使用者回報兩點：(1) 「與他人對戰」圖出現後前 10 秒點擊無效；(2) 兩帳號都找到密語標記後必須同時按對戰，只按一個無效。使用者表示曾自行處理過，之後被後續修改蓋掉；不追究，要求修好現況。
- 現行碼：`Enter_battle` 找到 `pvp_others_battle_btn` 後有 `wait(10)`，但 `PersonalEnterSelfPVP` 的 `Enter_PVP` 步驟看到圖就直接點，沒有等；`Enter_battle` 開頭 `pvp_s1_ready_wanfa` 已存在時也直接 return True（不經 wait(10)）。
- `common.pic_click(method="click_all")`：`_do_click` 點完 `sleep(delay)`，迴圈再 `sleep(delay)`，delay 預設 1 → 兩帳號對戰鈕實際相隔約 2 秒。
- 3 份快照（11-01_0145／11-01_1705／11-03_1752）的 `Enter_PVP` 與 `click_all` 寫法與現行相同，查不到使用者原版；原版未留在這幾份快照內，無法還原，只能依行為重建。
- 修改（PokeCard.py）：`Enter_PVP` 改為 find「與他人對戰」→ `wait(10)` → 點擊 → 找私人對戰鈕；開戰 `click_all` 加 `delay=0`。快照：`D:\GameKnownGood\PokeCard\2026-11-04_2259`（forced，內容＝11-03_1752 加準備畫面 180 秒）。
- 鎖由 Ankulua（pid 6348，22:38 起）持有，未啟動 PokeCard 驗證；22:48:23 後上一輪 PokeCard java 已不在。

不能說
- 不能說已修好：兩處都未 live 驗證。「相隔約 2 秒」是程式碼推算，並非遊戲端確認的失敗原因。
- 不能說這就是使用者原本的寫法。

待驗證（下一輪 selfPVP 的 log）
- `Enter_PVP` 之後 `Found: pvp_private_pvp_btn` 是否首次就成功、不需 Enter_battle 重跑。
- `battle self start` 之後兩帳號是否都進 `battle`（`Status: battle`），而非退回 `battle_self_ready`。

待裁示
- 若仍失敗，需使用者說明他原本的寫法（等待位置、同時按的做法）。

## 2026-11-04 23:16 selfPVP 兩個行為修回：live 驗證結果（更正上一節的設計與鎖狀況）

更正
- 上一節寫的「`Enter_PVP` 改為 wait(10) 後點擊」已被取代：採使用者建議的 retry。`PokeCard.py` `PersonalEnterSelfPVP` 內新增巢狀函式 `click_others_battle_until_private_btn()`：找到「與他人對戰」→ 點擊 → 等私人對戰鈕最多 5 秒 → 沒出現就再點，最多 6 輪，總長自然超過 10 秒。`Enter_PVP` 的 `check` 為 `pvp_private_pvp_btn.png` 是否存在（零等待），`action` 才呼叫該函式。
- 上一節的「鎖由 Ankulua 持有」不正確：鎖檔 `RemoteRun_lock.txt` 是 22:33:45 留下的孤兒鎖（內容 lock，4 bytes），當時 0 個 PokeCard java；使用者選擇「我來清鎖並跑 live 驗證」後由我刪除（刪除前確認 0 個 PokeCard java）。刪鎖後 Ankulua 等待者於 23:04 取得並跑完，PokeCard 23:04:22 啟動、23:05:43 取得鎖。

事實（本輪 23:04–23:16 的 log＋截圖，`PokeCard_2026-11-04_Log.txt`）
- 修改 1（點擊延遲）：account1 `Enter_PVP` 23:07:22 找到「與他人對戰」→ 23:07:23 第 1 次點擊 → 23:07:29 第 2 次點擊 → 23:07:31 找到 `pvp_private_pvp_btn.png`（約 9 秒）。account2 23:10:20 找到 → 23:10:33 找到私人對戰鈕（約 13 秒）。兩帳號都沒有靠 `Enter_battle` 重跑。
- 修改 2（同時按對戰）：23:13:16 account1 `battle_self_ready` → 23:13:18 `find_all(pvp_password_ready_marker)` count 2 → 23:13:21 `click_all` `Clicked 2 of 2: 1780300945077.png`。截圖 `231326_battle_not_foun.png`（23:13:27）兩個視窗同時顯示「正在尋找對戰對手……」、密語 zxcvbnml；`231408_battle_not_foun.png`（23:14:08）兩個視窗同時進入載入畫面。
- 後續：23:14:54 `BattleResult surrender`；23:15:38 起 `Status: battle_end`。
- 備註：`battle self BattleSurrender` 在載入期間反覆印出 `Battle_menu fail` / `BattleResult fail, battle not found`（每約 14 秒一次，約 85 秒），之後成功投降；這是原有的等待載入行為，與本項兩個修改無關，本輪沒有動它。

不能說
- 只有 1 輪（2 個帳號各 1 次）樣本；不能說「2 秒間隔」就是過去失敗的原因（原因仍是程式碼推算）；不能說已跨多輪穩定。
- 不能說這就是使用者原本的寫法。

待驗證
- 本輪後續回合（win_target=5）的 `Enter_PVP` 與開戰是否持續成功。

## 2026-11-05 01:06 selfPVP 兩個行為修回：整輪 live 結果（接上 2026-11-04 23:16 節）

事實（同一次正式 run，`PokeCard_2026-11-04_Log.txt`，23:04 起）
- 共 5 回合（每回合 2 帳號）：`Enter_PVP` 每回合都靠 `click_others_battle_until_private_btn()` 在約 8–13 秒（1–2 次點擊）內找到私人對戰鈕；`handle_battle_self_ready` 每回合 `find_all(marker)==2` 後 `click_all` 印 `Clicked 2 of 2`。沒有任何一回合退回 `battle_self_ready` 重跑。
- 畫面證據：第 1、2 回合有截圖（兩視窗同時進入配對／載入）；第 3–5 回合只有 log 證據，沒有逐回合截圖。保留的證據截圖：`Detail\231326_battle_not_foun.png`、`231408_battle_not_foun.png`、`232441_battle_not_foun.png`（正式 run 既有的投降等待迴圈產生，非測試用 CapturePic）。
- 結果：`account2 WIN TARGET REACHED 5/5`＝23:54:06；`account1 WIN TARGET REACHED 5/5`＝23:56:29。
- 之後同一輪的後續階段（皆為原有流程，本項沒有改）：`friend_click` 23:54:24–00:37:10（約 43 分鐘；11-03 同階段約 38 分鐘）；`daily_reward` 兩帳號 `DRv2 end total_claims=5 final_ok=True`（account2 00:36:59、account1 00:43:27）；`mail_receive` 兩帳號都沒有成功，靠逾時離開：account1 00:37:35→`mail_receive timeout -> STATUS_EXIT` 00:51:14，account2 00:43:49→00:57:47，期間每約 26 秒重進一次、每次接 `unknown stage`（形態與 11-03 16:15–16:28 相同）。
- 00:57:49 `RunSelfPVP: secondary phase timed out for ['account2', 'account1'] -> daily_reward NOT locked`、`RunSelfPVP COMPLETE`；接著 `MAIN: RunSelfPVP done -> RunPool(limit,50)`，00:57:53 `EnterGame Reboot.bat`，01:03:16 起再次 `EnterGame`（`OPEN 129s`），01:06 account1 到 `home`。
- 觀察到但未歸因的慢點（沒動）：重新進遊戲約 2 分鐘；`Join_room`→marker 最久約 2.5 分鐘；投降前載入等待約 85–130 秒並反覆印 `Battle_menu fail / battle not found`。

不能說
- 5 回合（10 次帳號回合）是一次正式 run 的樣本；不能說已跨日、跨排程穩定。
- 不能說「兩帳號 click 間隔約 2 秒」就是過去失敗的成因（程式碼推算，未有過去失敗當下的對照）；不能說這就是使用者原本的寫法（原碼無從還原）。
- `mail_receive` 逾時、`daily_reward NOT locked` 兩件是各自獨立的現象，這一輪同時出現不代表有因果關係；與本項兩個修改無關。

待裁示
- 這輪在 `RunSelfPVP` 之後接著跑 `RunPool(limit,50)`，會長時間持有鎖；是否讓它跑完或另行處理，由使用者決定（見本次回覆）。

## 2026-11-05 16:50–17:15 手動正式 run（起 16:14:21）selfPVP 第 1 回合：account1 已到密語畫面，account2 停在「雖結束了遊戲」對話框（game-log-review pokecard，run 尚在進行，0 勝）
### 事實
- 16:53:26 account1 到私人對戰房、`battle self ready`；account2 仍是 `home`。16:54:05 起每約 24 秒一輪（account1 `battle self ready`→account2 `home`）直到 16:56:56。
- 截圖 `Detail\165327_BackTitle_timeo.png`（16:53）與 `165656_BackTitle_timeo.png`（16:56）（已開）：左窗 account1 在「私人對戰賽」畫面，密語 zxcvbnml、有「對戰！」鈕；右窗 account2 停在「雖結束了遊戲，但道具已正常獲得／OK」對話框，兩張相同（account2 在這段時間畫面沒變）。
- 16:56:56 `account2 home timeout -> recover`（`HOME_TIMEOUT = 20*60`，PokeCard.py:132）→ 16:56:58 `BackTitle WhileForceBreak_Reboot #2` → 17:02:26 `EnterGame Reboot.bat`（本 run 第 3 次重開機）。
- 重開機後 17:02:28（Reboot.bat 行之後 2 秒、`EnterGame launching account1` 17:03:38 之前）出現 `account1 battle self ready` → `account1 password marker mismatch -> leave room`，17:02:39 `account1 not ready`。
- 重新進遊戲後：17:08:40 `OPEN` 完成並 account1 `enter`（截圖 `170845` 兩窗為遊戲標題畫面／空白）；17:11:23 account1 enter；17:14:07 account1 找到 `pvp_password_ready_marker.png`；17:14:09 `account2 not ready`；17:14:10 account2 `enter`，17:14:55–17:15:25 account2 依序 Found `pvp_others_battle_btn`→`private_pvp_btn`→`invite_btn`→`join_header`→`password_dialog_title`（進行中，尚無 `battle self start`）。
### 不能說
- 不能說「雖結束了遊戲…OK」對話框是怎麼出現的（沒有該時刻之前的畫面）；不能說為何 account2 的 `home` 處理沒把它關掉（尚未讀 `handle_home` 之外的點擊路徑，也沒有證據該對話框有對應樣板圖）。
- 不能說 `password marker mismatch` 的畫面是什麼：17:02:28 沒有截圖；只能說它發生在重開機之後、遊戲重新啟動之前，且狀態沿用 `battle_self_ready`。
- 不能說本次兩個修改（「與他人對戰」後 retry、兩帳號同時按對戰）成功或失敗：這輪 selfPVP 還沒走到 `battle self start`（至 17:15 為止）。
- 與 [todo-mumu-store-window-covers-account2-startup-reboot.md](todo-mumu-store-window-covers-account2-startup-reboot.md) 同日節（開頭 Google Play、空桌面）是不同症狀，沒有已證因果。
### 待裁示
- account2 停在「雖結束了遊戲，但道具已正常獲得」對話框、account1 已就緒時，要不要讓腳本認得並按 OK（需要新樣板圖與處理位置）；或維持現狀由 20 分鐘 `home timeout` 重開機收場（本次代價：16:53→17:08 約 15 分鐘＋1 次 Reboot.bat）。
- 重開機後狀態沿用 `battle_self_ready` 造成 `marker mismatch -> leave room` 這一行，要不要處理，先決定它是否算問題（目前只確認有發生一次）。

### 裁示結果（2026-11-05）
- 使用者選擇：「讓腳本按掉」（account2 停在「雖結束了遊戲，但道具已正常獲得」OK 對話框時，讓腳本自己按 OK）。
- 下一步：fix，走 `/game-fix`（需另截該對話框樣板圖，並先確認處理位置）。本次只記錄，沒動程式碼。
- 上方 `待裁示` 第 1 點＝已裁示；第 2 點（重開機後 `marker mismatch` 那一行）使用者未被詢問，仍為待裁示。

## 裁示結果(2026-11-06)
- 問題:`password marker mismatch -> leave room`(密語對不上就離開房間)該如何處理。使用者選「走 /game-fix 處理」→ 決定:fix,另走 `/game-fix`;本 review 未動程式碼。

### 裁示結果(2026-11-06 18:15,/game-fix「讓腳本按掉這個 OK 對話框」)
- 使用者選「可以，加在 BackTitle 清單裡」→ 決定:fix。在 PokeCard.py `BackTitle` 既有「看到彈窗就點掉」清單末段(`1782186046130.png` 區塊之後、stuck-tab 區塊之前)新增一段 `exists(OK對話框樣板) → pic_click(OK樣板, region=region)`;不新增函式、不改其他邏輯;需另存對話框樣板圖。
- 使用者選「改好後留給正式排程，等下次出現看 log」→ 驗證方式:單跑只驗不誤點、程式無例外;真正按到 OK 要等對話框下次自然出現;在那之前**不說已修復**。
- 當下狀態(18:13):PokeCard 該輪已結束(log 最後一行 18:11:43、無 PokeCard java、鎖不在),遠端桌面為空,無對話框可即時重現。

### 2026-11-06 18:40 /game-fix 實作記錄(尚未 live 驗證,不說已修復)
- 改動(PokeCard.py `BackTitle` 第 390–392 行,共 3 行,其餘逐行 diff 與改動前備份相同):
  `region.exists(Pattern("1793960941610.png").similar(0.85),0)` 為「雖結束了遊戲…」對話框文字樣板(gate);命中才 `common.pic_click(Pattern("1793960941611.png").similar(0.80), method="wait", delay=10, region=region)` 點 OK 按鈕樣板。兩處都保留 `region=region`(只看該帳號視窗)。
- 樣板圖:自 `Detail\175658_BackTitle_timeo.png`(11-06 17:56,右視窗 account2)裁切,已存入 `PokeCard.sikuli\`;文字樣板 190×135、按鈕樣板 166×46。
- 離線比對(`Finder` 對已存截圖,不碰遠端畫面):文字樣板在 11-06 的 173005／173819／174801／175658／175726 五張有對話框的截圖皆命中(分數 0.919～1.0),按鈕樣板皆命中(0.86～1.0);`180257_P(1785172034659.png`(無對話框)兩者皆未命中。
- 還原點:`D:\GameKnownGood\_unverified\PokeCard_2026-11-06_1815\`(改動前現況備份,**非**已驗證 known-good;最後一份有完成證據的是 `2026-11-06_0944`,接線 RunPoolNew 之前)。
- 6A 重複檢查:`BackTitle` 內重複片段皆在第 372–389 行(使用者既有的『exists→pic_click』連續區塊,四組各 2 次、4 行),不含本次新增 3 行;**候選抽取(不改,待裁示)**:把『exists(標記)→pic_click(按鈕, wait, 10)』抽成 `(標記, 按鈕)` 參數的共用函式,建議簽名 `ClickIfExists(region, marker, button, similar=0.80)`。
- 驗證方式依裁示:不做 live 單跑(對話框無法即時重現);等下次對話框自然出現時看 log 是否出現該段的 `wait` 命中並接續進入 `enter`。**在那之前狀態 = 已實作、離線樣板比對通過、未經 live 驗證。**
- 不能說:這個對話框是 account2 在 RunPoolNew 沒開打的唯一原因(尚未證實);改動只處理「對話框蓋住時 BackTitle 沒有對應清單項」這一點。

- 離線誤判掃描(18:45):文字樣板(0.80 門檻)對 `Detail` 最新 350 張截圖掃描,共命中 8 張,檔名時間 17:27～17:57(172738、172740、173005、173257、173819、174801、175658、175726),打開 172738、173257、175658 確認皆為該對話框(account2 右視窗);其餘 342 張未命中 → 這 350 張內無誤判。附帶事實:該對話框在 account2 視窗最早出現在 17:27(172738 截圖),早於先前記的 17:30。

### 2026-11-08 /game-log-review 追加：OK 對話框處理（BackTitle，11-06 18:15 加）自然出現一次
- 事實（Detail log，11-07）：account2 在 15:30–15:39 持續 `account2 home`（約每 22–25 秒一輪，15:31:52 一次 `home timeout -> recover`），每輪 `P(1790755161824.png) S:0.85 T:-216,394` 為 Found；15:39:19 `[pic_click][wait] Found: P(1793960941611.png) S: 0.8`（新加的 OK 鈕樣板，只有這處會點它）。之後 15:39:36 同一輪的 `P(1790755161824.png)` 變成 Not Found，account2 之後 15:46:06 起有 `win count: 1/5`。
- 不能說：這次處理是否真的按到對話框並讓畫面回到正常——沒有截圖（`wait` 找到不截圖，前一個文字樣板 `…610` 用裸 `exists`，不寫 log）；`P(1790755161824.png)` 由 Found 變 Not Found 與 15:46 開始有勝利，只是時間順序上的觀察，沒有畫面佐證，也沒查這張圖代表什麼。
- 結論：**新增了「自然出現過一次」的證據，但仍不說已修復**；若要升級為驗證通過，需要出現對話框當下的畫面（例如下一次出現時留下截圖）。
- 待裁示：是否在這個處理處加 `#DBG` 截圖（只加截圖）以取得畫面證據（候選：加／先不加，等 log 再出現幾次）。

### 裁示結果（2026-11-08）
- 使用者選「加截圖 (Recommended)」→ 決定：fix（只在 BackTitle 的 OK 對話框處理處加 `#DBG` 截圖，不新增動作／函式／fallback），之後走 `/game-fix` 處理；本 review 未動程式碼。上面 `待裁示` 已裁示。

### 實作記錄（2026-11-08 00:35 /game-fix：OK 對話框處理加 `#DBG` 截圖）
- 做法：`PokeCard.py` BackTitle 的 OK 對話框處理（`…610` 命中後）前後各加一行 `common.CapturePic(...)  #DBG`，標籤 `_BackTitleOKpre`（點之前，應看到對話框）、`_BackTitleOKpost`（點之後，應看到對話框消失）。只加截圖，沒有新增動作／函式／fallback，原本的 `exists`＋`pic_click` 兩行沒動。
- 動手前：known-good 快照 `D:\GameKnownGood\PokeCard\2026-11-08_0031`（226 檔，依據 11-07 `GREEN LIGHT complete run`）。當時沒有 `java` 行程、`RemoteRun_lock.txt` 不存在。
- 驗證（只做到靜態）：與快照 diff 只多 2 行；Jython 編譯（`sikulix.jar` 內建）通過。**沒有 live 驗證**：這個對話框只在遊戲結束提示出現時才會觸發，無法主動製造，所以沒有單跑；這次沒開遊戲、沒動鎖、沒產生任何測試截圖。
- 這兩行 `#DBG` **刻意保留在現役腳本**（使用者 2026-11-08 裁示：等下次出現留下畫面）。拿掉條件：下一次 log 出現 `_BackTitleOKpre`／`_BackTitleOKpost` 截圖並看過畫面後，再拿掉這兩行並清掉那些截圖。
- 下次判讀：`0AutoLog\Detail` 找 `HHMMSS_BackTitleOKpre.p.png`（或 `.png`）與 `…OKpost`；pre 要看得到「遊戲結束提示」對話框，post 要看不到。兩張都符合才能說這個處理有效；只有 pre 沒有 post、或 post 仍有對話框，就是沒按掉。
- 不能說：這個處理已有效（仍無畫面證據）；不能說已修復。

## 裁示結果(2026-11-09,item 狀態盤點)
- 使用者選「密語對不上離開房間 / Google Play 蓋視窗」→ 決定:沿用 11-06 裁示,本輪走 /game-fix(密語對不上＝password marker mismatch -> leave room)。本次只記錄,尚未動程式碼;依序走 /game-fix,每個 item 各自一輪,不合併。

## 2026-11-09 順帶觀察：OK 對話框 `#DBG` 已在 live 出現一次（第 3 輪測試期間）
- 事實：單跑期間 12:35:24 命中遊戲結束提示 OK 對話框，`_BackTitleOKpre` 看到對話框（「雖結束了遊戲，但道具已正常獲得。可在「選單>持有物」確認獲得的道具。」＋OK 鈕），`_BackTitleOKpost`（點後 13 秒）對話框已消失、畫面為載入中。兩張都符合 11-08 實作記錄裡「下次判讀」的標準。證據：`items/evidence/backtitle_ok_dialog_pre_20261109.png`、`backtitle_ok_dialog_post_20261109.png`。
- 依 11-08 裁示的拿掉條件（出現並看過畫面後拿掉），已把 `PokeCard.py` 兩行 `_BackTitleOKpre`／`_BackTitleOKpost` `#DBG` 拿掉（其餘 OK 對話框處理程式不動）。
- 不能說：這個處理對 11-06 的實際停滯有效（只有一次出現、且是單跑情境）；不能說這與「密語對不上離開房間」有因果（尚未查）。
- 待裁示：無。

## 2026-11-09 /game-fix（第 4a 輪：密語對不上離開房間 加 `#DBG` 截圖）
- 做法：`handle_battle_self_ready` 的 `password marker mismatch -> leave room` 分支加 2 行 `#DBG`：`acc["pwdbg"]` 計次，前 3 次各拍一張 `_<帳號>PwMismatch<n>`（在點離開房間之前拍）。只加截圖，沒有新動作／函式／fallback。快照沿用 `D:\GameKnownGood\PokeCard\2026-11-09_1207\`。
- 事實（驅動單跑 account1：`EnterGame()` 後直接呼叫 `handle_battle_self_ready`，13:22 起）：13:26:48 `account1 battle self ready` → 13:26:49 `account1 password marker mismatch -> leave room` → 13:27:00 `account1 not ready` → ExitAPP 13:27:00–13:27:02、鎖 13:27:02 已刪，無 Exception。截圖 `132649_account1PwMisma.png` 有產生。
- 截圖內容：遠端桌面上 MuMu 視窗是**一片空白**（遊戲還沒載入完），不是 11-02／11-05 那種「重開機後密語標記對不上」的畫面。證據：`items/evidence/pwmismatch_dbg_driver_blank_mumu_20261109.png`。
- 結論範圍：**偵測程式碼 live 驗證可執行、截圖機制有效**。這次觸發是驅動的人為情境（沒進房間就叫 ready 處理），不能當作真實 mismatch 的成因證據。
- 不能說：密語對不上的原因；不能說這張空白畫面代表 11-02 15:04:51、11-05 17:02:28 兩次的畫面；不能說已修復（沒有改任何行為）。11-05 的第二個待裁示（重開機後 marker 對不上要不要處理）仍未直接問過使用者。
- 保留 `#DBG`（2 行）的理由：等下次自然出現 mismatch 時留下畫面；看過畫面後再拿掉。
- 殘留：無（驅動 `#TMP` 已拔、測試截圖已從 Detail 移到 evidence、ExitAPP 與鎖皆已收；PokeCard.py 與快照差異＝+8 行 DBG、−2 行 BackTitleOK DBG）。
- 待裁示：無新增。


## 2026-11-14 16:37 使用者回報「卡住了」：selfPVP 密語不符迴圈 ＋「取消對戰」確認框一直沒按 OK（/game-log-review 同輪唯讀查證，未動程式碼）
### 事實
- 11-14 15:42:17 PokeCard 啟動（java PID 13284，`-r ..\PokeCard.sikuli`，15:42:01 建立），`RemoteRun_lock.txt` 在、仍持有鎖；另有 `-r ..\Ankulua.sikuli` java（PID 5360，15:43:37 起）同時存在（是否在等鎖：未查 Ankulua log）。
- 15:52:32 account1 `Join_room` 的 `pvp_private_room_header.png`／`pvp_password_ready_marker.png`（`find`）皆 Found；15:52:56 第一次 `account1 password marker mismatch -> leave room`；之後約每 12–25 秒一圈（`enter` → `detect Join_room` → `battle self ready` → mismatch → `not ready`），到 16:36:26 為止共 141 次；勝場 0，無 Exception、無 `battle self start`。
- 截圖：`155256_account1PwMisma.png`（點離開之前拍，房間密語顯示 `cvbnml`，少 `zx`）；`155749_account1PwMisma.png`（15:57:50）、`162805_account2PwMisma.png`（16:28）、`163311_account2PwMisma.png`（16:33）：account1 左窗都是同一個「取消對戰／確定要結束對戰嗎？／取消／OK」確認框，15:57→16:33 沒變；155749 時 account2 右窗在自己的房間，密語 `zxcvbnml`、對手欄「無訓練家」。
- 原始碼：`PokeCard.py:1352-1360` mismatch 分支只 `pic_click("1789122209416.png")`（返回箭頭，全檔只有 1287、1359 兩處用）再把狀態設回 `STATUS_ENTER`；以文字／圖名 grep 沒找到處理這個確認框的程式碼（OK 鈕若用數字檔名圖，grep 不到，未逐一核對 `handle_enter` 之後的路徑）。
- 歷史：11-01 加此分支時（PROCESS_LOG 2518 節）已把「離房後 `detect_stage` 是否真的回到 Enter_join_page 並重打密碼」列為未確認；本 item 先前記過使用者「手動按返回＋OK」讓 account1 離房。

### 不能說
- 不能說第一次少打 `zx` 的原因（11-01 少 `x`、這次少 `zx`；遠端掉鍵是否隨機未知，`type_password_and_ok` 的 BACKSPACE×12＋`slow_type` 為什麼會掉字未查）。
- 不能說迴圈靠什麼維持：「確認框蓋住畫面，`room_ready`（預設相似度、0 秒）隔著遮罩仍判 Join_room，marker 0.90 又比不到」只是由 log（`detect Join_room`）與截圖推得的假說，未驗證。
- 不能說 16:31 account2 視窗的 MuMu「Sign In」視窗（`163125_account2EBSP.png`）與本迴圈有關——同時間窗不代表因果；該視窗需使用者本人處理。
- 不能說已修復。

### 待裁示
- 這一輪：讓它繼續／停掉（停掉要處理 java 13284 與鎖，且 Ankulua java 5360 在後面）。
- 修不修：候選（皆需 `/game-fix`＋快照）A. mismatch 分支離房後補按確認框 OK（需確認既有 OK 樣板圖）；B. 先不改，等 `#DBG` 截圖再累積；C. 另查少打字元的原因。需使用者裁示。


### 裁示結果（2026-11-14 16:45，使用者答 AskUserQuestion）
- 「這一輪怎麼辦」→ 使用者自由輸入：「/game-fix 處理這個卡住的問題」（未選「停掉／手動按 OK／不動」）。「要不要修」→「用 /game-fix 處理」。據此決定：fix，走 `/game-fix` 步驟 0–10；`待裁示` 標為已裁示。
- 範圍：只處理「mismatch 離房後確認框沒按 OK 造成的迴圈」；少打字元的原因（候選 C）不在本輪，只記錄。不新增逾時跳過（規則 10）；最小幅度。
- 還原點：沿用 `D:\GameKnownGood\PokeCard\2026-11-13_1530`（其後僅有本專案 11-13 兩處已記錄的未驗證改動：`PokeCard.py:803` 0.85、`:853` region-None 守衛）。

### 實作記錄（2026-11-14 16:47，/game-fix）
- 還原點：沿用 `D:\GameKnownGood\PokeCard\2026-11-13_1530`（早於今天改動）。
- 改動 1 處：`PokeCard.py` `handle_battle_self_ready` 離房分支，在點返回箭頭 `1789122209416.png` 之後加一行 `pic_click("pvp_leave_confirm_ok_btn.png", sec=5, method="wait", region=acc["region"])`，按掉「取消對戰／確定要結束對戰嗎？」的 OK；新樣板圖 `pvp_leave_confirm_ok_btn.png`（115x46）裁自 `155749_account1PwMisma.png`。行尾一行註解指回本 item。沒有新函式、沒有跳過任何逾時（OK 等不到時 wait 失敗會截圖並留 log，狀態仍回 `STATUS_ENTER` 由既有流程重試）。
- 動作：停掉卡住的 PokeCard 行程（java 13284，約 54 分鐘佔鎖）；鎖檔沿用不刪、改由測試持有，測試結束由 `finally` 釋放。測試期間 Ankulua（java 5360）、Nikke（java 11312）在等鎖，測試約 1 分鐘，結束後鎖由等待者取得。
- live 驗證（只驗 OK 點擊這一段）：兩個帳號畫面當時都停在「取消對戰」框。測試碼 `EnterGame()` 後各帳號 `pic_click(OK, wait)`：account1 命中 S:0.96、account2 命中 S:0.95；點後 3 秒兩帳號 `dialog_gone=1`，截圖（已封存 OldData）兩邊都回到「對戰」選單頁（活動／級別／私人／隨機對戰賽）。
- **未 live 驗證**：「密碼不符 → 返回箭頭 → 確認框 → OK → 重新 Join_room 並成功對戰」整條自然流程；測試是人工停在框上直接點，不是由 `handle_battle_self_ready` 的 mismatch 分支觸發。判準＝下次 log 出現 `password marker mismatch -> leave room` 後，Detail 有 `[pic_click][wait] Found: ...pvp_leave_confirm_ok_btn.png`，且接著 `Join_room` 成功、不再連續重複 mismatch。因此本項不寫「已修復」。
- 6A 重複檢查（`-Function handle_battle_self_ready`）：無 ≥4 行重複，無需抽取。
- 拔測試碼：`#TMP` 全部移除（grep 無輸出）。保留的 `#DBG`：`pwdbg`／`PwMismatch`（每次執行最多 3 張）——理由：第一次不符是真實掉字（密碼打成 `cvbnml`），成因仍未知（候選 C），需要這些截圖；其餘 `MRDbg`／`BEDbg` 屬別的 item，不動。
- 範圍外只記錄：`handle_enter`（`PokeCard.py:1287`，win-target 路徑）同樣「點返回箭頭後沒有按確認框 OK」，未改；密碼掉字原因未查。
- 收尾：測試截圖 `164719_account1TmpAfte.png`、`164721_account2TmpAfte.png` 已封存到 `\<NAS-IP>\OldData\game-fix\pokecard\2026-11-14\`（含 MANIFEST）。遊戲未用 `ExitAPP()` 關閉：此時鎖已被 Ankulua 取得，不能再碰遠端畫面；遊戲停在「對戰」選單頁，PokeCard 下一輪 `EnterGame`／`run_flow` 可直接接續。

## 重新判定（2026-12-05，`/game-fix --all pokecard`）→ 結案

### 結案條件與事實
- 條件（本檔上一節）：自然發生 `password marker mismatch -> leave room` 後，Detail 有 `[wait] Found: pvp_leave_confirm_ok_btn.png`，之後 `Join_room` 成功且沒有重複 mismatch。
- 11-16（遠端視窗在畫面上）：`155041_account2PwMisma.png` 兩帳號都在私人對戰賽房間、密語 zxcvbnml、對手欄「無訓練家」；畫面上方有 Chrome「已開始為這個瀏覽器偵錯」橫幅。15:50:41 account2 mismatch → 15:50:46 `Found`；15:50:47 account1 mismatch → 15:50:51 `Found`；15:57:51–15:58:35 `Join_room` 成功（密語核對通過、ready 標記 2 個），15:58:37 開戰，之後沒有重複 mismatch。**條件成立。**
- 11-17 15:22:14（account1）、11-18 15:05:03（account2）兩次 mismatch **不是密語不符**：截圖 `152214_account1PwMisma.png`、`152230_pvp_leave_confi.png`、`150503_account2PwMisma.png`、`150519_pvp_leave_confi.png` 拍到的是本機桌面（Nox 與 `PokeCard.bat` 視窗），遠端視窗不在畫面上；都在 `EnterGame Reboot.bat`（15:22:11／15:04:59）後 3～4 秒。確認鈕 `Failed` → `home` → `OpenRemote` → `EnterGame`，現行流程自行恢復（OPEN 355 秒／283 秒），這段多花約 16 秒。
- 整天排程：12-02、12-03、12-04 `RunSelfPVP` COMPLETE＋GREEN LIGHT（本檔開頭「尚未在排程整天觀察」已過時）。
- 11-14 以後其他日期只有 `password typed mismatch attempt 1 -> clear and retype`（自行修正）。
- 11-05 留下、沒問出口的第二題（重開機後狀態沿用 `battle_self_ready` 造成 mismatch 要不要處理）：11-17／11-18 是同類情境樣本，現行流程自行恢復，不改。

### 記錄下來、沒有查的事
- `handle_enter` 勝場達標路徑點返回箭頭後沒有按確認框 OK（`PokeCard.py:1465-1475`），是否有影響未查。
- 密語掉字成因未查。
- 11-16 `pvp_invite_btn.png` 連續 3 次 `Not Found`（各約 90 秒）；11-14 以後的 log 只有這天發生，成因未查。

### 不能說
- 不能說 11-05 17:02:28 那次與 11-17／11-18 是同一情形（那次沒有截圖）。

## 已搬至（2026-12-05 領域規則掃描）

- agent/AGENT.md 規則 18；agent/PROJECT.md §7；runtime/OPERATION-DETAILS.md §4
