# Nikke 運作細節（常駐文件，不隨 item 封存）

> 用途：每次 `/game-fix`、`/game-log-review` 修／查 Nikke 後，把「下次要用的運作細節」整理在這裡；item 只留該次事件過程。下次動手前先讀本檔。（2026-11-27 使用者：「細節都要存到專案方便下次查詢／都要照個樣做不要再只存到item 然後 done 救遺落了／要整理一份運作細節來記錄」）
> 規則來源與流程：`skills/game-fix` 規則 13。

## MissionSpe（限時活動）

### 現行活動：A.C.P.U. Ho Ho Hold It!（2026-12-03 換，大活動，最後一天 12-30）
- `MissionSpeEndDate`＝2026-12-31；`MissionSpeMissionEndDate`＝2026-12-17（12-12 使用者：「幫我更新missionspe的mission，這一輪一樣到禮拜四，禮拜三跑禮拜四不跑」）。12-12 換成本輪 STORY II 樣板（見下表），當天 17:53～18:00 單跑看到 `1-11 EVENT` 快速戰鬥結果頁，排程實跑未看到。
- 活動主頁是 3D 場景，底部固定選單：STORY I、STORY II、挑戰、小遊戲、簽到印章、商店。沒有入口頁（`MissionSpeEnterPage` 找不到屬正常）。點橫幅後有過場動畫，約 15 秒內到主頁。
- 樣板（0.90，皆裁自底部固定選單／按鈕，不裁 3D 場景內的標牌）：`MissionSpeIcon`＝`MissionSpeAcpuIcon.png`（大廳「作戰出擊」格的橫幅下半部）、`MissionSpeMission`＝`MissionSpeAcpuHome.png`（商店鈕）、`MissionSpeChallenge`＝`MissionSpeAcpuChallenge.png`、`MissionSpeDailyGet`＝`MissionSpeAcpuSignIn.png`（簽到印章）、`MissionSpeDailyGetCheck`＝`MissionSpeAcpuGetAll.png`（全部領取）。
- 挑戰新關卡：本活動詳情面板直接是「進入戰鬥」，沒有「進行戰鬥」，log 出現一次 `Failed: 1778204322415.png` 屬此原因（約多 10 秒）。
- 實跑確認（12-03 23:06–23:22 單跑）：挑戰打完（之後挑戰頁 0/1、1-1 CLEAR STAGE）、簽到領取（簽到頁 01 已領取）。領完後「全部領取」鈕仍在、樣板仍會命中。
- 啟動遊戲後大廳可能晚一步跳「公告」視窗蓋住橫幅，`MissionSpeEnter` 的下一圈 `BackTitle()` 會關掉。
- 量測踩雷：用 `SCREEN.exists(Pattern(..).similar(0.3), 0)` 取分數不可信（活動主頁上回 0.602，同一畫面的截圖用 `Finder` 比對是 0.997）；量樣板分數用截圖＋`Finder`。

### MISSION 段流程與樣板（`Nikke.py` `MissionSpe()`，變數區約 36–45 行）
| 步驟 | 變數／樣板 | 說明 |
|---|---|---|
| 進主頁 | `MissionSpeMission`＝`MissionSpeAcpuHome.png`（商店鈕，0.90） | 只是「已到活動主頁」的確認點 |
| 主頁→劇情頁 | `MissionSpeStory2`＝`MissionSpeAcpuStory2.png`（底部選單 STORY II，0.90） | 本輪（12-12 起）：STORY II → ENTER 頁（剩餘天數）→ 列表。離線比對 STORY I 列 0.857 |
| 劇情頁→關卡列表 | `MissionSpeMissionEnter`＝`MissionSpeAcpuEnter2.png`（ENTER 大字，0.90） | 列表打開後自動捲到最後幾關（1-9～1-12 可見），Normal 頁籤；Hard 要到約週四才開 |
| 選關 | `MissionSpeMissionRepeat`＝`MissionSpeAcpuEvent11s2.png`（第 11 關列圖，0.90） | **要打第 11 關**（2026-11-27 使用者）。離線比對 1-9 列 0.822、1-12 列 0.767 |
| 快速戰鬥 | `1778204300605.png`→MAX→`1778204311964.png`→`1778204322415.png`（進行戰鬥） | 按鈕灰（票 0/5）時 `mission not run`，屬預期 |

### 驗證方法
- 選關是否正確：看點下去後面板標題截圖（`1-11 EVENT`＝對；`1-9 EVENT`＝錯）。單跑時在 `pic_click(MissionSpeMissionRepeat…)` 後暫加 `common.CapturePic(...) #DBG`，**看完圖再刪截圖**（這次先刪了圖才補記，所以證據只留文字）。
- 快速戰鬥是否真的執行：MAX Found → 進行戰鬥被點 → 無 `mission not run`；票數 0/5 時按鈕為灰，無法驗證。

### 日期
- `MissionSpeMissionEndDate`＝下一個週四、`MissionSpeEndDate`＝活動結束日隔天；填法見 `limited-event-recapture-SOP.md`「日期填法」。目前值見上面「現行活動」。

### 已知事件（細節在 item）
- 2026-11-26 活動更新：舊樣板失效，換成 Hard／蛋形（見 `items/todo-missionspe-enddate-f6.md` 11-27 節）；同日使用者回報打到第 9 關，改為 Event 11 列樣板，單跑看到面板 `1-11 EVENT`。
- 2026-12-05 換 A.C.P.U. MISSION 段樣板，單跑看到 1-11 快速戰鬥結果頁；舊活動樣板已封存到 NAS `OldData\game-fix\nikke\2026-12-05\`。
- 2026-12-12 同一活動開 STORY II：三張 MISSION 樣板重抓，STORY I 版封存到 `OldData\game-fix\nikke\2026-12-12\`。同一活動出新劇情章節時，入口／ENTER／關卡列三張要重看。

## 單跑／測試的環境細節
- 排程的正式 Nikke 在跑時，命令列有 `-r ..\Nikke.sikuli` 的 java 存在，且鎖檔存在。
- 單跑 toggle 在 `Nikke.py` 檔尾 try 區塊（`#BackTitle() #MissionSpe() #ExitAPP() #exit(0)`），跑完要改回註解並 `ExitAPP()`。

## Launcher 登入畫面（2026-11-27）
- 症狀：launcher 停在登入畫面（信箱已填、密碼欄空白），上面可能疊「版本更新公告」彈窗；舊流程找不到開始鈕就走 `RebootRemoteByChrome` 繞圈（11-26 多耗約 1h37m）。
- 處理：`LauncherLoginNew()`（Nikke.py，`EnterGame()` 內），密碼由 `work-script\nikke-launcher-login\get-launcher-password.ps1` 以 DPAPI 解密後經 stdout 交給腳本（方法同 creditcard-statement-sync；2026-12-01 使用者指定）。密碼由使用者自己執行 `set-launcher-password.bat` 輸入一次（互動、綁本機＋本帳號，Claude 不執行不讀取）；未設定＝回 NoPw、不動作。密碼不進對話、log、截圖。樣板：`LauncherNoticeX.png`、`LauncherPwField.png`、`LauncherLoginBtn.png`、開始鈕 `1722238042816.png`。
- log 關鍵字：`LauncherLoginNew_Start`／`NoPw`／`Finish`／`Fail`。觀察中，尚無 live 確認。

## 視窗版面偏移（黑邊）診斷（2026-11-27）
- 症狀：遊戲視窗右／下多黑邊、內容上移約 36px（返回鈕 y≈889，正常 y≈925），點擊無反應、樣板比對失敗，`ExitAPP()` 重開才恢復。見 `items/todo-2026-10-20-nikke-window-black-border-layout-shift.md`。
- 診斷機制：`LayoutProbeNew(tag)` 在主流程各段之間截全螢幕到 `Detail\HHMMSS_LayoutProbe<tag>.png`，只截圖不做動作（使用者 2026-11-27 裁示「先只加診斷截圖」）。
- 判讀：看相鄰兩張，找版面從撐滿變偏移的區段；有證據後再決定偵測＋重開。結案後這 10 行呼叫與函式一併移除。

## 循環室升級（RecycleRoom）與 run_flow 的 `check` 語意（2026-11-28）

- **現行函式**：`FrontlineBase()` 內呼叫 `FrontlineBaseRecycleRoom()`（8 類：Elysion／Missilis／Tetra／Pilgirm／Abnormal／Att／Def／Sup，逐類 `FrontlineBaseRecycleRoomUpdateNew(img)`）。舊版 `FrontlineBaseRecycleRoom*` 暫留，依規則 11 觀察滿 5 個排程日後移除並把 New 正名。
- **`common.run_flow(FLOW, recover)` 的 `check` 語意**：`detect_stage` 由 FLOW 尾端往前，對每步呼叫 `step.get("check", step["action"])`，第一個為真的步驟視為「已完成」，從下一步開始跑。所以 `check` 必須寫成「**這步已完成**」＝**下一步的目標畫面看得到**，不是這步自己的目標。**沒寫 `check` 時會拿 `action` 當探測**，每個沒偵測到的步驟都是一次 25 秒 `pic_click(wait)`。
- **根因（每日浪費約 2 分 50 秒以上）**：舊 `FrontlineBaseRecycleRoomUpdateEnter` 的 FLOW 沒有 `check`，從大廳進來時 3 步各等 25 秒探測，才 `unknown stage` → `recover()` → 再偵測。這就是「`1753454920453` Failed ×10」的真因，不是樣板過期，也不是好友對話框殘留（11-28 截圖 `Detail\090354_1753454920453.p.png` 為乾淨大廳，假說已推翻）。
- **New 版 check**：Enter_recycle_room＝看得到「進入」鈕（`1753454523555`）；Enter_upgrade_tab＝看得到該類別（Item）；Select_category＝`lambda: False`（最後一步，一律執行）。
- **11-28 實測（單跑，同一天同一台）**：舊版 Elysion 09:03:22→09:07:36＝4m14s，循環室全程 8m27s；New 最終版（含 Sup）Elysion 1m57s，Sup 36s，之後 ExitAPP 放鎖，無 Failed／Exception，僅預期的一次 `unknown stage`。
- **同型問題掃描（2026-11-28）**：Nikke.py 全部 `run_flow` FLOW 中，只有舊 `FrontlineBaseRecycleRoomUpdateEnter`（約 830 行）沒寫 `check`，其餘皆有；新增 FLOW 時必須寫 `check`。

## MissionSpe MISSION 段與 click_away（2026-11-30）
- 現行函式：`MissionSpeMissionNew()`（Nikke.py，`MissionSpe()` 的 MISSION 段呼叫它）。流程：MissionSpeEnter → Story2 → Hard 頁籤 → 點 Event 11 列（**不 click_away**）→ 確認面板按鈕 `1778204300605.png` 出現 → 快速戰鬥；面板沒出現就記 `mission panel not open, retry`、BackTitle 後整段重來（規則 10，無跳過）。
- `common.pic_click(..., click_away=True)` 會在點完＋delay 後再點 (100,100)（common.py `_do_click`）。點 Event 11 列後面板展開，delay=10 秒後 click_away 點到面板外 → 面板被關掉，下一步找不到 `1778204300605.png` → `Failed` + `mission not run`。
- 證據：11-29 早 05:49、晚 20:34 兩場截圖皆為列表頁無面板；11-30 00:53 拿掉該步 click_away 單跑，面板展開（截圖顯示 1-11 EVENT 面板含「快速戰鬥」），無 Failed、無 `mission not run`（快速戰鬥有點到）。
- 新增活動畫面若再出現「點了卻沒反應」，先查該步有沒有 click_away。
- 觀察期（規則 11）：11-30 起連續 5 個排程日 MISSION 段有確認事件後，函式正名 `MissionSpeMission`、舊 known-good 不用管。

## 前哨基地同步器升級（FrontlineBaseLevelUp）與「點完睡太久」（2026-11-30）
- 現行函式：`FrontlineBaseLevelUp()`（2026-12-11 晉升，舊版已移除）（Nikke.py，主流程在 OpenBox2 之後、InfinitePassNew 之前呼叫）。流程：FrontlineBaseEnterBase → 點同步器圖示 `1777956425943.png`（**delay=2**）→ 等「進入」`1753454523555.png` → 增強鈕 → 使用消耗道具 → 自動選擇 → 開始增強 → GetRewardClick → BackTitle。其餘各步仍是 delay=14、click_away=True（與舊 `FrontlineBaseLevelUp` 相同）。
- 症狀：同步器那步點完後原本 `delay=14`，之後等「進入」逾時，連帶後四張圖全 Failed，畫面停在前哨基地主畫面。11-29 晚、11-30 早場、11-30 單跑 11:14／11:25 四次都出現。
- 證據：點同步器後 1 秒畫面仍是前哨主畫面（鏡頭拉近動畫中），10 秒時「同步器」彈窗與「進入」鈕已出現（探針截圖，11-30 11:35）。把同步器那步 delay 改成 2、其餘不動，單跑 11:44～11:48 五步全過、無 Failed、ExitAPP 與放鎖完成。
- 單變數對照：拿掉 click_away 但 delay 仍 14 → 仍 Failed（11:25），所以 click_away 不是原因；探針版（delay=0＋約 10 秒內取樣）→ 全過。
- 未證實：彈窗為何在 14 秒後不見（推測是彈窗閒置一段時間後自行關閉），沒有直接畫面證據。若之後又 Failed，先在這一步加探針截圖，不要先加長 timeout。
- 觀察期已滿並於 2026-12-11 晉升完成（正名、舊函式移除）。

## 特殊競技場每日免費 2 場（PVPSpecial，2026-11-30 建；12-01 起經 PVPSpecialOffSeason 接主流程）
- 入口：EnterArk → 競技場入口 `1754626062761.png` → 等菜鳥格 `1749126293768.png` + sleep 3 → 特殊競技場格 `PVPspecial_tile.png` → 對手清單（3 位，每位右側「免費／進入戰鬥」鈕）。
- 免費鈕判定：用「免費」藍色小標 `PVPspecial_freepill.png`（similar 0.90，點擊偏移 (0,28) 落在按鈕文字上）。不要用含「進入戰鬥」字樣的整鈕圖：免費用完後鈕變成純「進入戰鬥」，整鈕圖仍可能被模糊配到而誤點付費入口（11-30 探針 7 觀察到免費標消失、清單剩三顆「進入戰鬥」）。
- 點免費鈕 → 備戰視窗（3 回合、快速戰鬥開關預設關）→ `PVPspecial_go.png`（進入戰鬥）→ 載入 → 戰鬥 3 回合自動打完約 2 分鐘 → 結算畫面「SPECIAL ARENA [WIN/DEFEAT]」，底部「點擊進行下一步 ESC」= `PVPspecial_result.png`（點此進下一步）。
- 清單頂部標題 `PVPspecial_list.png`（SPECIAL ARENA 藍白字樣）供判斷回到清單。
- 11-30 探針 5、6 各打了一場免費，今日 2/2 用完，所以「點結算後回到哪、有無獎勵畫面」尚未觀察到；待免費次數重置後單跑驗證（單跑方法：`#TMP` 呼叫 `PVPSpecial()`，之後 `ExitAPP()`）。
- 11-30 22:49 探針期間 CRD 網頁轉圈（「作業時間過長」）致 RunCMD 啟動器連續 Fail，約 20 分鐘後自行恢復；屬 CRD 現象，非本功能問題。

## 模擬室超頻 BIOS 更新重置彈窗（2026-12-01）
- 每 14 天一次（10-06、10-20、11-03、11-17、12-01），開模擬室時跳「模擬室超頻的獎勵紀錄已重置」＋確認鈕。
- 舊行為：`SimulationRoomQuickNewStart` 偵測到（`1774354692715.png`）記 log `BIOS update reset` 後直接 return False，當次模擬室整個沒跑，要等晚間排程補。
- 新行為：偵測到後點 `SimBiosConfirm.png`（確認鈕）再往下走；點完彈窗仍在才 return False。log 關鍵字仍是 `BIOS update reset`。
- 驗證狀態：12-01 09:12 單跑 Result True，但當時彈窗已不在，BIOS 分支尚未實測。下次彈窗預計 12-15，屆時看 log 有 `BIOS update reset` 且同次 `SimulationRoomQuickNew_Result True` 才算確認。

## PersonalChallengeNew 無入口圖示提早結束（2026-12-01）
- 單人突襲沒開放時桌面入口圖示（`1793000000015.png`）不在，`SoloRaidEnter` 每次 not detact；舊行為重試 3 輪空耗約 1.5 分鐘。
- 新行為：第一輪「入口圖示、挑戰鈕、隊伍畫面都看不到」就記 `no entry icon, event not open` 並結束；有入口時流程與重試不變。
- 驗證：12-01 09:34 單跑，09:38:47 出現 `no entry icon, event not open`，隨後 ExitAPP、鎖釋放，無 Exception。入口存在時的路徑沒有動，待下一期開放時由排程觀察。

## PersonalChallengeFlowNew（state flow 版，2026-12-01，未接主流程）

- 依 game-fix 規則 18 另建，與接在主流程的 `PersonalChallengeNew` 並存。步驟：Enter／Challenge／Team／Result／After 五個 FLOW 步驟（`PCNFlow*`），狀態放 `PCN` 字典。
- 單跑驗證：只驗到「活動未開放、無入口圖示」路徑（log `PersonalChallengeFlowNew_no entry icon, event not open`，之後 ExitAPP、放鎖，12-01 09:59）。
- 入口存在的整段（挑戰／確認／隊伍切換／結果）尚未實跑，等單人突襲下次開放才能驗；驗到之前不接主流程、不說已修復。
- 重複片段檢查：新函式無重複項。

## MoneyBuy（state flow 版，2026-12-01 接主流程；2026-12-12 晉升正名）
- 起因：12-01 05:09 付費商店載入慢，`1722240339630`（禮物分頁圖示）等 10 秒逾時，日／週／月三個分頁都沒領（11-08 同症狀、11-10 裁示「先不換，再觀察」，本次即「下次回報沒領到」）。
- 量測：12-01 11:56 單跑探針，商店載入後禮物圖示相似度 0.972（樣板沒問題；紅點在樣板範圍外），所以問題是載入時序，不是樣板圖。
- 作法：`MoneyBuyTab` 三步 FLOW（Shop／GiftTab／Claim），`Shop` 步看不到禮物分頁圖示時自己點大廳入口 `1722240300991`（入口只在這裡點，recover 是 `BackTitleNew`）；失敗就 `ExitAPP` 重開遊戲再做。沒有放棄出口：還沒看過能確認「確實做不下去」的畫面，依 12-04 裁示重試並留截圖 `MoneyBuyFlowFail<Daily|Weekly|Monthly>`。（2026-12-05 改，取代 3 輪次數上限）
- 大廳不適合用整張畫面比對判斷「沒變」：同樣是大廳的兩次截圖只有 0.982（入口按鈕局部 0.986）（2026-12-05 量）。
- 剛進遊戲後第一下大廳點擊可能沒生效（失敗截圖仍是大廳、log 無該圖 `Failed`）：12-05 08:40 方舟按鈕、11:51 付費商店入口各一次，成因未查。
- 遊戲畫面停住時點擊全部無效（12-05 05:42～05:56），重開遊戲是復原手段。
- 驗證：12-01 12:02 單跑 Daily（unknown stage→復原→進商店）、Weekly／Monthly（detect GiftTab）全程無 Failed，ExitAPP 後放鎖。尚未看到「領取後畫面」證據；觀察期看隔日 05:09 同位置無 Failed。
- 2026-12-12 晉升：12-01～12-12 無 Failed；舊函式移除，`MoneyBuyFlowNew`→`MoneyBuy`、`MoneyBuyFlowNewTab`→`MoneyBuyTab`。正名後尚未排程實跑。

## GetDailyMissionNew（state flow 版，2026-12-01，已接主流程，觀察期自 12-01）
- 原因：舊 `GetDailyMission` 第一組成就點擊（`1762249843561`）相似度只有 0.607，每次必失敗、浪費約 19 秒；第二組（`1722407987892`，0.959）才有效。
- 做法：`FLOW=[Mail, Achievement]`，check 皆 `lambda: False`（每步必跑），recover＝`BackTitle()`＋`EnterArk(True)`，最多重試 3 次，失敗抓圖 `*_GetDailyMissionFlowFail`。
- 驗證：12-01 單跑無 Failed、ExitAPP 後放鎖。
- 晉升條件：連續 5 個排程日 log 有 `GetReward_GetMail`、`GetReward_GetAchievement`，且無 Failed／`flow failed 3 tries`。

## Launcher 卡「正在登入遊戲…」轉圈（2026-12-01 觀察；下方 12:07/12:24/12:33 的成因待重評：同日 13:05 起的停滯已查明是遠端無 CMD 視窗／Edge 蓋住視窗，見後面兩節與 item `todo-2026-12-01-remote-prereq-cmd-ime-edge-after-reboot`，轉圈是否為獨立現象尚無證據）
- 12-01 12:07、12:24、12:33 三次單跑，launcher 停在「正在登入遊戲…」轉圈超過 2 分鐘，沒到 StartGame，走 RebootRemote；重開機後才進得去（12:15、12:42）。畫面不是密碼欄，所以 `LauncherLoginNew`（DPAPI）不會觸發，log 無 `LauncherLoginNew` 行。
- 同日 04:14 排程跑正常（04:16:43 進入）。尚未查出為何單跑連續遇到；列為獨立症狀，見 `todo-launcher-login-expired-reboot-loop-1027.md` 追記。

## 遠端 CMD 視窗缺失 → RunCMD 打進 Windows 搜尋框（2026-12-01 實測）
- 症狀：單跑停在 `EnterGame_StartGame` 後，launcher 沒啟動（Nikke.py:125、:2367 的 `RunCMD(...nikke_launcher_hmt.exe...)`）。
- **2026-12-01 16:20 更正**：`RunCMD` 點的樣板 `1734311968999.png` 是遠端工作列「搜尋（放大鏡）」圖示，指令是打進 Windows 搜尋框執行，**不需要 CMD 視窗**（單跑 `RunCMD("notepad")` 實測開出記事本）。下面「CMD 視窗缺失」「CMD 視窗」的說法是誤讀；真正的前置條件只有：遠端輸入法為英文、搜尋框可點到、Edge 沒蓋住視窗。
- 原因（舊說法，已更正）：`utility.RunCMD`（utility.py:112）依賴遠端桌面事先開好的 CMD 視窗；遠端重開後視窗消失，樣板仍「命中」，字被打進搜尋框。同 wiki「game-automation-system § RunCMD 依賴 CMD 視窗」。
- 12-01 遠端被重開兩次（12:42 我的單跑、13:37 ExitAPP 在無 Nikke 視窗時 right click fail×10 → WhileForceBreak → RebootRemoteByChrome）。
- 開 CMD 失敗的真因：遠端輸入法停在注音（中）模式，打出的字被轉成注音；且本機 Win 鍵在 CRD 沒焦點時送到本機。可行做法：`utility.OpenRemote()` → 點遠端桌面背景（取得焦點，第一下點擊只負責對焦）→ 點遠端工作列搜尋圖示 → 確認輸入法為「英」（Shift 切換中／英）→ `common.slow_type('cmd')` → Enter。12-01 13:55 用此法開出 `C:\Users\ASUS>`，RunCMD 恢復。這是臨時座標，永久修法（RunCMD 前檢查 CMD 視窗＋確保英文輸入法）尚未做，需動共用 utility.py，要使用者裁示。
- 單跑教訓：遠端無遊戲視窗時不要 ExitAPP（會重開遠端、清掉 CMD 視窗）。

## 遠端 Edge 蓋住 launcher／遊戲視窗（2026-12-01 實測）
- 症狀：RunCMD 成功、launcher 與遊戲其實已開（遠端工作列有兩個 Nikke 圖示），但腳本停在 `EnterGame_StartGame` 之後沒有任何 log，BackTitle 15 分鐘逾時；12-01 13:05、13:18、13:31、13:55 的單跑都是這個現象，先前誤判為「launcher 轉圈」。
- 原因：遠端重開後 Edge 自動啟動並最大化在最前面，由 CMD 啟動的 launcher／遊戲視窗開在它後面，腳本看不到畫面。
- 處置：把遠端 Edge 最小化後，視窗露出，腳本照常往下走（14:16 進入 PVP_Special）。
- 永久修法（2026-12-01 16:20 實測成功）：`utility.RemotePrep()`（新函式、既有函式未動，使用者裁示「新建函式在 utility」）——最小化遠端 Edge（`RemoteEdgeMin.png`，只在右上角區域比對）→ 點桌面對焦 → 點遠端工作列搜尋圖示（`RemoteTaskbarSearch.png`，只在左下遠端區域比對，本機工作列有相似圖）→ 輸入法不是英（`RemoteImeEn.png`，托盤區比對）就按 Shift → Esc 關搜尋框。測試：先把遠端輸入法切成「中」，RemotePrep 記 `IME toggled to EN`，之後 `RunCMD("notepad")` 開出記事本。已接進 `Nikke.py EnterGame()` 的 launcher 啟動迴圈（RunCMD 前）；接入後整體單跑 EnterGame→ExitAPP 通過（16:21–16:24）。限制：該次單跑時 Edge／輸入法本來就正常，沒有再次重現「Edge 在前＋注音」的組合，兩條路徑分別在 16:19 測試驗證。GF2／PokeCard 的 RunCMD 尚未接入。

## 特殊競技場每日免費 2 場 PVPSpecial（2026-12-01 單跑驗證）
- state flow：Lobby → List → Battles，`tmp<2` 上限；「進入戰鬥」`PVPspecial_go.png` 或結算 `PVPspecial_result.png` 沒命中即 return False（不計場數）。
- 14:28 單跑：unknown stage → recover → 14:35:00 battle 1、14:37:12 battle 2 → ExitAPP 放鎖（14:38:26）。
- 踩雷：原 `PVPspecial_freepill.png`（930 bytes 的細條）會誤匹配到別處，點到遠端開始功能表／獎勵資訊彈窗，改用 `PVPspecial_free.png`（免費＋進入戰鬥）targetOffset(0,14)。
- 12-01 已接進主流程（PVProokie 與 PVPchampion 之間），觀察期自 12-01，0/5。

## MissionSpe 大廳橫幅樣板（2026-12-02）
- `MissionSpeIcon`（Nikke.py 第 39 行）用 `MissionSpeSkyIcon3.png`（100x32，橫幅下半部），不再用含上半部「Sky」字樣的舊圖：活動最後一天（不到 24 小時，此門檻為推測）橫幅左下角會出現沙漏＋倒數徽章，蓋住上半部，舊樣板對該畫面只有 0.606（門檻 .similar(0.90)），`MissionSpeEnter` 每圈 BackTitle 後仍找不到而空轉 15:09–17:41（160+ 次 Failed）。
- 新樣板 12-02 21:45–21:52 live 通過（有徽章畫面，MissionSpe 全段約 6 分鐘、無 Failed）。
- 重抓限時活動樣板時避開倒數徽章區的規則見 `limited-event-recapture-SOP.md` 步驟 3A。
- 離線驗證方法：SikuliX `Finder` 對現場截圖比對（探針放在 `.sikuli` 資料夾內跑 `runsikulix.cmd -r`），不佔遠端鎖。

## 特殊競技場免費鈕判定（2026-12-03 更正，取代 11-30／12-01 的樣板說明）
- 現用 `PVPspecial_freeblue.png`（只裁「免費」藍標，`.similar(0.80).targetOffset(0,28)`）。
- 含「進入戰鬥」的整鈕圖禁用：沒有免費藍標的按鈕仍有 0.88～0.91 分，會點到付費挑戰。
- 賽季空檔：競技場大廳特殊競技場格右上顯示「離下一賽季」，點了不會進清單。冠軍競技場格也有同樣字樣，做略過樣板時要限定在特殊競技場格。
### 2026-12-04 補記：A.C.P.U. 活動踩雷（A.C.P.U. Ho Ho Hold It!）
- 活動 3D 主頁左上小地圖有白色 X，`BackTitle()` 的 `1734404568608.png`（InfinitePass 關閉鈕）會命中它（實測只關小地圖）。因此 log 裡看到這個 X 命中＝當時畫面不是簽到頁。
- 底部選單「小遊戲」就在「簽到印章」正上方。小遊戲頁（MECHA PATROL DRIFT）有返回／首頁鈕，但 12-04 00:36–00:44 點了沒反應；正式流程遇到時靠 `BackTitle()` 15 分鐘上限 `ExitAPP()` 脫離。
- 證據與未解問題：`items/todo-missionspe-enddate-f6.md` 12-03／12-04 節。

## 啟動階段的兩個裁示（2026-12-04，/game-fix --all 階段 B）

- Launcher 要求更新（只有「更新」鈕）：`LauncherUpdateNew()` 未實跑即接進 `EnterGame()`（使用者選「先接進去」）。下次改版用 log `LauncherUpdateNew_Start`→`_Finish` 驗證。
- 遊戲維修中（「通知／正在維護中」彈窗）：認到後 `ExitAPP()` → 放鎖、**不建當天完成檔**，排程下一輪重跑（使用者選「關遊戲放鎖，下一輪再試」）。樣板來源截圖 `Detail\Nikke_Maintenance_20261203_101000.png`。

## 攔截戰（InterceptionBOSSNew，2026-12-04 接主流程）
- 「快速戰鬥」後可能跳次數視窗，要再按「進行戰鬥」（`1778204322415.png`，與 MissionSpe 共用）。
- 當日完成的唯一判準：畫面灰色「剩餘攔截次數 0/5」。它出現在兩顆鈕上：打完後的「進入戰鬥」（`InterceptionBOSS_zero.png`）、進場時次數已用完的「挑戰」（`InterceptionBOSS_zero_challenge.png`），皆 similar 0.90；任一命中就不打、記完成。沒看到就不記完成（使用者 2026-12-03 裁示「不記完成」；逾時只重試不跳過）。
- 單跑需先移開當天 `Detail\Nikke_InterceptionBOSS_module_<日期>_Log.txt`。

## 冠軍競技場（PVPchampionCheckNew，2026-12-04 接主流程，觀察期自 2026-12-04）
- `PVPchampion()` 兩張卡都呼叫 `PVPchampionCheckNew`；未開放時印 `PVPchampion_skip locked`／`skip champion locked`，不再空等。
- 冠軍爭霸賽未開放用「變暗卡片」樣板 `PVPchampion_champ_locked.png`（similar 0.90）判定。這是反向判定：亮起狀態當時拿不到，所以沒有做「開放中」正向樣板。
- live 驗證：09:41–09:48、09:55–10:01 兩次單跑（後者為接線版）兩張卡都走 skip。
- 尚未 live 驗證：開放中打到 `PVPchampion_Complete`、`skip ended`。

## 遊戲視窗失焦：第一下點擊只取回焦點（2026-12-04 實測）
- `common.pic_click(..., click_away=True)` 點完會點 (100,100)（遊戲視窗外），遊戲視窗因此失焦。
- 失焦後對遊戲視窗的第一下點擊只取回焦點，不會觸發按鈕（`FrontlineBaseLevelUp` 第一版 10:16:23 `SyncPopup fail`，畫面仍在基地、標題列才剛變黑）。
- 做法：進第一個點擊前先 `pic_click("NikkeTitleBar.png", method="exist", delay=1, click_away=False)` 點標題列取回焦點；樣板在失焦與有焦點畫面都命中 0.998 以上、位置固定。10:26 單跑一次通過。

## ARK 排名獎勵（ArkRankReward，2026-12-04 查清）
- 早班多半是灰鈕（沒獎勵可領）屬正常；有獎勵時多由晚班領到（11-09～12-01 共 7 次命中，6 次在晚班）。
- 確認事件：Detail log `Found: P(1793000000010.png)`（只代表按鈕命中並點擊）。

## 心動諮詢劇情選項（2026-12-04）
- 劇情中的選項左側有「1」鍵框；右上 SKIP 的「]」鍵框外觀相近，寬鬆樣板（0.7）會先認到右上那個。
- 單一選項時沒有愛心標記，只能靠「1」鍵框定位；選項中心在鍵框中心右側約 180 px。

## 重試與放棄出口（RetryUntilDoneNew，2026-12-04）
- 攔截戰、同步器升級、模擬室共用 `RetryUntilDoneNew(name, attempt)`：失敗就重試，沒有次數上限；每次失敗先查維修公告（`MaintenanceCheckNew`），再存 `<時間>_<name>Retry` 截圖、記 `retry`。
- 放棄出口只接「確實做不下去」的畫面證據（維修公告；攔截戰 `NEED_MANUAL_WIN`）。使用者 12-04：「要跳出可以／但是要有 "確實沒辦法完成" 的證據／而不是被動的嘗試次數來規定」。12-04 14:34 `NEED_MANUAL_WIN` 誤判一次：實際次數 0/5、灰鈕是「挑戰」，當時只認「進入戰鬥」樣板；已補第二張樣板。
- 曾加「超過 15 分鐘就 `ExitAPP` 重開」，當天拿掉：`BackTitle()` 本身已有 15 分鐘重開；該段把開遊戲時間算進去，第一次暫時失敗就觸發，並連帶重開遠端機（見 item `todo-2026-12-04-exitapp-rightclick-opens-taskbar-menu`）。
- 回首頁交給 `run_flow` 認不出畫面時的 `recover`，`attempt` 不另外呼叫 `BackTitle`（否則重試截圖拍不到失敗畫面）。
- 已知風險：某一步持續失敗、`BackTitle` 卻成功、又沒有可認的畫面時，會一直持鎖重試。

## 2026-12-04 結尾提問的裁示與接線（/game-fix --all）

| 函式 | 接在哪 | 使用者裁示 |
|---|---|---|
| `MaintenanceCheckNew` | `EnterGame` 的 StartGame 迴圈開頭；看到維修公告 → 截圖、`ExitAPP`、結束 | 「先接進去（建議）」；維修處理「關遊戲放鎖，下一輪再試（建議）」 |
| `utility.CrdOfflineRetryNew` | `EnterGame` launcher 迴圈，`RemotePrep` 之前 | 「先接進去（建議）」 |
| `MissionSpeQuickBattleNew` | `MissionSpeChallengeNew` 過關分支，取代原 4 行 | 「先接進去（建議）」 |
| `FrontlineBaseGetHeartChoiceNew` | `FrontlineBaseGetHeartPeopleAskNew` 的劇情選項處；同函式 4 行 `#DBG` 移除 | 「先接進去（建議）」 |
| `BackTitleNew` | 量測後接線：主流程 71 個 `BackTitle()` 呼叫＋3 個 `run_flow` 參照改呼叫它（舊 `BackTitle` 保留，觀察期 12-04 起） | 「做，另建 BackTitleNew 實測（建議）」 |

前四項接線時沒有 live 實跑到各自的觸發畫面。

`BackTitleNew` 與 `BackTitle` 唯一差別：點完首頁鍵後立刻用迴圈頂端同一個首頁判斷，成立就結束；不成立照原清單跑。接線後最後版本 12-04 18:37～18:52 單跑：方舟→大廳 `home=True`（`Detail` 截圖＋log `BTFinal round 2`），該輪提早結束未觸發；提早結束的觸發紀錄是 18:23、18:31、18:32 三次量測（接線前，函式內容相同）。

## Balalink 按讚／瀏覽任務（BalalinkLikeFlowNew，2026-12-05 接主流程，觀察期自 2026-12-05）
- 目標與完成判準：任務頁 https://www.blablalink.com/mission 的「瀏覽5個貼文」「按讚5個貼文」都是 5/5；腳本自己的計數不算。使用者 12-05：「我們初衷就是點好五次讚，其他衍生出來都是次要的」。任務日 08:00 (UTC+8) 重置。
- 只在本機 Chrome 跑（不開遠端遊戲）；單跑這段不要呼叫 `ExitAPP()`。
- 流程：開首頁（含 `BalalinkLogin`）→ 點貼文 → 判斷按讚 → 返回列表；每新按到一個讚就另開分頁讀任務頁，讀完關掉。
- 樣板：`nikke-blabla-like-row.png`／`nikke-blabla-browse-row.png`／`nikke-blabla-5of5.png`（任務頁）；`nikke-blabla-share.png`（貼文按讚列定位，留言列沒有分享圖示）；`1778040700414.png` 灰讚、`1794000000002.png` 藍讚。按下變藍才算按到。
- 踩雷：留言的灰讚圖示跟貼文讚相同；`Alt+Left` 退不回列表，要按頁內返回箭頭 `1778037886190.png`；任務頁用滾輪捲（PageDown 無效）；舊版在捲完找讚後才做 URL 判重，重訪長貼文很花時間。
- 踩雷（SikuliX／Jython，四支腳本通用）：比對兩張截圖像素要用 `a == b`／`a != b`。`java.util.Arrays.equals(a, b)` 對 `getRGB` 回來的 `array.array` 比的是物件本身，內容完全相同也回 False，「畫面沒變」的判斷永遠不成立（2026-12-05 實測：單跑停在 404 頁約 11 分鐘無限重讀；同一對陣列 `a == b` 為 True、`Arrays.equals` 為 False）。
- 放棄出口（2026-12-05 定版）：
  - 列表認不出：重開首頁後停住的畫面跟重開前一模一樣。
  - 任務頁讀不到：重開後停住的畫面一模一樣。
  - 沒有新貼文：捲到底後**重開過列表**，這一輪仍沒有任何新貼文。
  - 按讚沒變藍且登不進去：目前 `BalalinkLogin` 失敗一次就放棄（simply-check 指為靠次數；非本次重點，不另處理）。
- 「捲到底」判準：捲兩次（停 1.5 秒、5 秒）畫面都不變。使用者 12-05 裁示維持：「重點是要按到讚／其他的規則什麼的都是額外的不是重點」。
- 排程時段：每天兩輪。04 時後一輪（`Balalink` 約 06:00，任務日 08:00 重置前，算前一任務日）；18:30 清完成檔後一輪（`Balalink` 約 21:20）。同一任務日晚班沒按滿，隔天早班會再跑。早班看到「已滿、沒按讚」多半是前一晚已完成，不是故障。
- `FLOW` 只有 `done` 一步；測「沒滿」路徑要直接呼叫 `like_until_done()`，任務已 5/5 時 `run_flow` 會略過動作。
- 舊函式 `BalalinkPostClickNew` 保留、未呼叫。

## 方舟地圖競技場入口樣板（`1754626062761.png`，2026-12-05）
- 入口方塊下半部會出現活動橫幅（冠軍爭霸賽「進行中」）、右上角會有紅點；樣板只裁 ARENA 標誌（76x56），不要含橫幅、紅點區域。
- 失效徵兆：`Failed: 1754626062761.png` 多筆＋ PVP 系列 `flow failed`。單筆且失敗截圖停在大廳＝方舟按鈕沒生效，不是樣板問題。12-05 單跑已驗證換圖後可進入；紀錄見 `items/todo-2026-12-05-pvp-arena-tile-template-champion-banner.md`。

## 遠端筆電「您即將完成電腦設定」畫面（2026-12-05）
- 畫面按鈕：「繼續」與「3 天後提醒我」（pokecard item `todo-mail-receive-unswipeable-promo-pack.md`，15:35:47 截圖）。
- 使用者原話（2026-12-05，在 PokeCard session 說、經轉達；已用 transcript 搜尋核對）：「先想辦法用reg讓他不跳，如果還是跳了我記得可以先點繼續再點取消，他可以撐幾個月不出現的樣子」。後半句是再跳出來時的手動備案。
- reg 值（`HKCU\Software\Microsoft\Windows\CurrentVersion` 下，設 REG_DWORD 0）：`UserProfileEngagement\ScoobeSystemSettingEnabled`、`ContentDeliveryManager\SubscribedContent-310093Enabled`、`ContentDeliveryManager\SubscribedContent-338389Enabled`。
- **12-05 23:06～23:15 已寫入並讀回確認**（寫入前 → 寫入後）：`ScoobeSystemSettingEnabled` 不存在 → `0x0`；`SubscribedContent-310093Enabled` 不存在 → `0x0`；`SubscribedContent-338389Enabled` `0x1` → `0x0`。CMD 已關、遠端桌面已回乾淨桌面、鎖已釋放。
- 還原方式：前兩個值 `reg delete <鍵> /v <值名> /f`，第三個 `reg add ... /d 1 /f`。
- 畫面是否不再跳出**尚未證實**：要看之後至少 3 次重開機或 7 天以上（自 12-05 23:15 起算）。
- 腳本經驗：剛開遠端桌面時遠端區域可能全黑（22:21），先點一下等 15 秒再做 `RemotePrep` 就過。
- 過程紀錄：22:19 第一次啟動失敗（Git Bash 下 `cmd //c runsikulix.cmd` 相對名稱找不到，要用完整路徑；SikuliX 沒啟動、遠端未動），22:20 第二次因遠端區域全黑、前置檢查沒過，一字未打；23:05 第三次成功。截圖 8 張（含 `230958_Scoobe2Before`、`231458_Scoobe4After`）封存 `\\192.168.14.14\OldData\game-fix\nikke\2026-12-05\Scoobe\`。
- 2026-12-06：寫入 registry 後第一次重開（04:06）沒有擋住流程（04:50 `RemotePrep done`，無人手動點）。累計 1 次重開；觀察到 ≥3 次重開或 12-12 23:15 以後才下結論。

## 2026-12-07 `EnterGameLauncherNew`（launcher 啟動段 state flow）

- 接在哪：`EnterGame()` 的 `if not exists(遊戲中圖)` 區塊內，取代原 while 迴圈＋launcher 升級／登入／更新／重開機 elif 鏈。
- 狀態：Launch（`CrdOfflineRetryNew`、`OpenRemote`、`RunCMD` launcher（內含打字前置 `RemotePrepRecover`）、UAC「是」）→ WaitReady。畫面有「正在登入遊戲…」(`LauncherLoggingIn.png`) 就只等（正常約 57–69 秒），不重開機；沒有任何已知畫面連續 30 秒（沿用原 `exists(..,30)`）才當這輪失敗，`run_flow` recover 後重跑，不跳過（規則 10）。
- 重開機條件：`RunCMD` 回傳 False（重連後遠端仍操作不了），才 `RebootRemoteByChromeNew`（使用者 2026-10-03：「有問題是重開視窗，過久就重開機」）。
- 起因：12-06 19:54 launcher 正在「正在登入遊戲…」，原 30 秒等待到期就走重開機分支，整輪多耗約 8 分鐘。
- 觀察期自 2026-12-07；log 驗證點：`EnterGame_StartNikkeLauncherEnter` 出現、無 `RebootRemote`／`EnterGameLauncherNew_Retry`；連續 5 個排程日後做規則 11 晉升收尾（舊 `RebootRemoteByChrome` 呼叫已不在 `EnterGame`）。

- 2026-12-07 simply-check 結果：EnterGameLauncherNew 的 30 秒「看不到已知畫面就重跑一輪」沿用舊 EnterGame 原本的 exists(..,30) 等待，不是新增限制，且只觸發從頭重跑（規則 10 的重試），不是跳過；similar(0.85) 沿用 utility 既有慣用相似度；Retry 迴圈內多餘的 CapturePic 已刪（savelog 已記 Retry）。30 秒仍無使用者原話出處，觀察期若要改成「有證據才重跑」再議。

- 2026-12-08 追加：登入中持續滿 15 分鐘 → `LauncherCloseNew()`（工作列啟動器圖示 `1729579032719.png` 右鍵→結束 `1729579070985.png`，同 `ExitAPP`；登入中點視窗 X 沒反應）→ 本輪回傳 False，迴圈用 RunCMD 重開。log：`LauncherCloseNew_Start`／`Done`／`Fail`；截圖 `*_LauncherStuck`、`*_LauncherClosed`。15:07 單跑成功（複本門檻 0）；真正卡死滿 15 分鐘尚未在排程遇到。

## Mission Pass 與活動任務領取（2026-12-08 接主流程，觀察期自 2026-12-08）
- 順序：`FrontlineBaseLevelUp` → `MissionSpeTaskClaim` → `MissionPassClaimNew` → `InfinitePass`。
- Pass：錨點是大廳右上角圖示列 `1780481418063.png`（約 1704,126）；紅點＝橫幅 (lx+52, ly+87)、回轉圖示 (lx-100, ly+106)。橫幅每幾秒自動輪播，看到紅點要立刻點。大廳被彈窗壓暗時樣板照樣比得到，用像素亮度（`LobbyDimmedNew`）判斷。
- Pass 視窗紅點相對「獎勵」分頁字樣：任務 (+330,-14)、獎勵 (+104,-14)；「全部領取」(+113,+540)。灰按鈕且仍有紅點＝記 log 抓圖後換下一個。
- 活動任務：右上角「任務」圖示 → 每日任務／成就兩頁，「全部領取」第一下領單項、第二下領累積箱。樣板 `MissionSpeAcpuTask*.png`，換活動要重抓。
- 目前大廳橫幅循環只有兩張（聖誕 pass、Hidden Badge），回轉圖示 (lx-112, ly+115) 每點一次切一張，不會自動輪播。剛關掉 pass 彈窗後點回轉可能被吞，橫幅沒換就命中 `seen` 會誤判整圈看完（2026-12-11 事故）；命中 `seen` 時若別處還有紅點，會再點回轉，連續 3 次都沒輪到新橫幅才收（`banner cycle done`）。
- 冠軍競技場戰鬥期間應援視窗有「戰鬥期間無法變更應援對象」→ 關掉、`PVPchampion_skip cheer locked`。

## 晉升（2026-12-08，規則 11）
`BuyNormal`、`BuyNormalRefresh`、`FrontlineBaseMissionSetOff`、`SimulationRoomQuick`、`SimulationRoomQuickRetry`、`GetDailyMission` 現在就是原本的 `...New` 版；舊版已刪。上面各節寫的 `...New` 名稱與 log 字串自本日起去掉 `New`。

## 普通／競技場商店購買（`BuyShop`，2026-12-09 接主流程，2026-12-14 晉升）
- `Buy()` 呼叫 `BuyNormal()`、`BuyPVP()`；舊版已於 2026-12-14 移除、新版正名（快照 `D:\GameKnownGood\Nikke\2026-12-14_1002`）。
- 起因：點大廳「商店」或「購買全部」有時沒生效、商店頁還在載入就動作，舊版不檢查就往下，整批沒買（12-04～12-09 早班）。
- 三步 FLOW：Page（商店標題 0.90 在畫面上）→ Select（有 SOLD OUT＝不用買；勾「購買全部」與各卡，勾選框 16x16 藍色像素 ≥40 才算勾上；沒勾上且價格紅字像素 ≥60＝資金不足、整批不買）→ Buy（彈窗金額樣板 0.90 對上才按確認，之後要看到 SOLD OUT）。失敗存 `*_BuyFlowFail<name>`、`BackTitleNew` 後重做。
- 門檻量測（12-04 競技場選取畫面）：勾選框藍色像素 80～87（未勾 0）；紅字價格 206～221（一般 0）。
- log：`Buy_BuyNormal bought|soldout`、`Buy_BuyPVP bought|soldout`、`... funds short, buy nothing`、`... not selected N`、`... Buy check fail`（彈窗金額不符：抓 `*_BuyCheckFail<name>`、按取消、結果記 `skip`、照常往下）；普通商店重置是 `BuyNormal refreshed|skip|no free refresh`。
- 重置只在標籤列看到橘色 FREE 標（`1796800000001.png` 0.90；離線量測有標 1.000、無標最高 0.62）時才點；看不到抓 `*_BuyNoFree`、不點（AGENT 硬性規則 14）。
- 彈窗金額樣板：普通 `1788792084895.png`（鑽石 0）、競技場 `1788792297259.png`（13,000）；品項或價格變動要重抓。
- 軀體標籤商店（鑽石圖示分頁，`BuyDiamondNew`）：花的是軀體標籤不是鑽石，但普通商店有同一張「高品質憑證 x5」要 450 鑽，所以必須先比到標題 `1796800000003.png`（0.90）才買，否則抓 `*_BuyDiamondPage`、不買（2026-12-09 實跑：標題比對成功，未誤判）。
- 前哨基地快速殲滅（`GetRewardQuickNew`）：付費時「進行殲滅」被價格框擠到右邊（與 `1796800000002.png` 取消鈕中心水平距約 262），免費預期置中（約 204，容許 ±20）才按；其餘不按並抓 `*_GetResourceQuickSkip`。付費畫面實跑確認不按（2026-12-09 14:33）；免費畫面尚未見過，2026-12-10 早上第一次實跑須確認有按到，沒按就看截圖調整。冷啟動時 `GetRewardOpen` 的 5 分鐘計時會被啟動遊戲吃掉（見 backtitle-timer item）。
- 12-09 實測：10:33 普通買到 2 項、10:35 競技場買到 4 項；11:01／11:05 最後版本 `Buy()` 兩家 `soldout`。重置後第二輪購買、資金不足兩條路徑尚未遇到。

## 2026-12-11 `EnterGameLauncherNew`：登入器顯示「正在運行」（舊遊戲殘留在背景）
- 現象：登入器按鈕寫「正在運行」、工作列兩個 Nikke 圖示；`wait_ready` 認不得（只認開始／登入中／升級／登入／更新），30 秒後回 False、外層 Retry，原本永遠空轉（12-11 一輪 58 次、約 4 小時、持鎖擋住 GF2／Ankulua）。
- 處理：外層迴圈每次 `Retry` 後先 `LauncherCloseNew()`（工作列圖示右鍵→結束），再由 flow 的 Launch 步驟用 RunCMD 重開登入器。不加分鐘門檻、不重開遠端機、不新增樣板圖。依據：使用者 12-11「重點是要符合我們專案運作的目標／能夠成功點擊／能夠完整跑完／在成功跑完的前提下減少運作時間」（見 game-fix USER-PROMPT）。
- 不用 12-04 那種「超過 15 分鐘 ExitAPP」：該段曾把開遊戲時間算進去而誤觸發並連帶重開遠端機。這裡只在已進入 Retry（30 秒認不得任何畫面）才關登入器，關登入器不碰遠端機。
- 單跑驗證 12-11 09:39：先開起遊戲造出同一畫面（與 08:39 存證一致）→ 09:46:59 Retry → `LauncherCloseNew_Fail`（登入器仍在）→ 09:49:27 Retry → `LauncherCloseNew_Done` → RunCMD 重開 → 09:51:18 `StartNikkeLauncherEnter`，共 408 秒進到開始鈕。第一次關閉會失敗、第二次才成功，原因未查（待觀察）。
- log 驗證點：`EnterGameLauncherNew_Retry` 後接 `LauncherCloseNew_Done` 且之後出現 `EnterGame_StartNikkeLauncherEnter`。

## 任務視窗分頁領取（`GetDailyMissionTabsNew`，2026-12-13 接主流程，觀察期自 2026-12-14）
- 方舟 → 任務視窗有「每日任務／週任務／主線任務／成就」四分頁，要領的是**每日任務、週任務、成就**三頁（使用者 2026-12-13）。有東西沒領時開窗會自己跳到那一頁。
- 錨點＝「全部領取」樣板 `1722408019183.png` 中心（1920×1080 約 1135,886）；分頁中心 x＝錨點 −305（每日）／−210（週）／+20（成就）、y＝錨點−633。
- 領不領看「全部領取」鈕（`ClaimActiveNew`：亮就按、灰就完）。**不看分頁紅點**：各分頁紅點與中心的相對位置不同，固定偏移 (+50,−16) 在每日分頁偏了 20px，12-13 整頁沒領。
- 完成標記：`GetReward_GetAchievement` 之後有 `MissionTabDaily_claim all`／`MissionTabWeekly_claim all`／`MissionTabAchievement_claim all` 代表該頁有領到；沒有代表當時無可領。


## 2026-12-14 防禦獎勵彈窗與循環室升級（改為 state flow，已接主流程，觀察期自 2026-12-15）

- `GetRewardDefenseNew`：Popup（`GetRewardOpenNew` 開到 `1722241833191.png`）→ Claim。主流程仍呼叫兩次（使用者原設計）。舊 `GetRewardDefense` 暫留。
- `GetRewardOpenNew`：遊戲載入中（`NikkeLoading.png` 0.90，裁的是進度條）繼續等、不按首頁；卡住超過 15 分鐘 ExitAPP 重開。第一次啟動遊戲的時間不算在 15 分鐘內。依據見 item `todo-2026-12-11-morning-defense-popup-wont-open`。
- `FrontlineBaseRecycleRoomUpdateNew`：回收室 → 升級頁籤 → 選類別 → Max（`1773938865658.png` 0.85）→ 升級（`1773938873653.png`）；失敗重做，超過 15 分鐘 ExitAPP 重開。
- 持有材料不到 50 時升級鈕是灰的，流程照常走完（2026-12-14 13:27～13:33 八類實跑，無重試）。
- 實跑：13:20～13:40 全段（防禦頁 36 秒）、13:43～13:49 領取後保管箱 0.0%。

## 2026-12-14 遠端前置條件（共用 `utility.py`，所有遊戲腳本適用）

- 遠端機狀態類的前置條件放在共用入口，不放在某支遊戲腳本（使用者：「這一類的要放在共用的地方，要讓他通用」）。
- `OpenRemote`：最後一步 `RemoteEdgeMin`（右上角看到 Edge 最小化鈕才點）。
- `RunCMD`：`RemotePrep`（點遠端工作列空白 (1100,1016) 對焦 → 開搜尋框 → 輸入法非英就 Shift → Esc；找不到搜尋圖示就關掉 CRD 重連再做一次）→ 打指令 → 處理提示框。回傳 False＝遠端操作不了，Nikke launcher 段據此重開遠端機。
