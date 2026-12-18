# todo-limit-review-layout-20261030 — 限時活動「特別回顧版」版面讓 PersonalEnterLimit 失效

## 使用者原文（2026-10-30）
限時活動有開啟，但現在是特別回顧版、不是常態。原本的寫法在常態應該可以通用，可是現在開的特別回顧版不能用，能夠寫成兩邊都通用嗎。（逐字原文見 `USER-PROMPT.md`）

## 事實（2026-10-30 實機觀察）
**兩種版面差異**
- 常態版：清單有「精英」列、隊伍選擇有「活動限時特攻」租借隊伍（`1782055866399.png`/`1782055851790.png`）。
- 回顧版（活動「復刻PROMO掉落活動2026」，到 2026/11/13）：清單全是「高級」列，沒有「精英」（`1779246395840.png` 對回顧畫面最高 0.68，永遠不到 0.90）；沒有租借隊伍，隊伍固定 01 無訓練家；任何一列（含已打勾列）都進準備畫面。
- 原寫法在回顧版：`WheelToTarget` 一直捲到 3 分鐘逾時，或準備畫面被誤開後 hoverPic 找不到而 RED LIGHT。

**修改（PokeCard.py，使用者要求範圍內，無 git）**
1. `WheelToTarget` 新增選用參數 `end_fallback`（其他呼叫端不傳，行為不變）；新增 `ListSnap`/`ListMoved`：每步滾輪後比對清單截圖，連續 2 次沒捲動且仍無目標 = 到底 → 呼叫 `end_fallback`。
2. 新增 `LIMIT_LAYOUT`、`LimitPick`（常態路徑照舊找「精英」，帶 `end_fallback=LimitPickReviewDeck`）、`LimitPickReviewDeck`（標記回顧版、點新樣板 `limit_review_deck_pill.png`、等自動 OFF 最多 90 秒）、`LimitBattleEnter`（回顧版跳過選隊直接點自動 OFF；否則原 `BattleEnter`）。`PersonalEnterLimit` 的 FLOW 兩步改呼叫它們。
3. `BattleResult`：剛點完「對戰！」的同一次呼叫不檢查 `Battle close`（`1778061107345.png`）。

**驗證結果**
- 第 1 次實跑（捲動截圖高 500）RED：截圖底部含會閃動的浮動按鈕（牌組／兌換處／任務），清單已靜止仍被判「有捲動」，到底沒被偵測，之後滾輪疊在最後一列上開出準備畫面 → hoverPic 失敗。第 2 次同樣失敗（有逐步截圖為證：190652/190722/190742 三張畫面完全相同但 moved=True）。
- 截圖高改 400（只含清單列）後第 3 次實跑 GREEN：13 步後連兩次 `moved=False` → `list end without target` → 點「高級」列 → `PersonalEnterLimit -> True in 196s review=True` → `BattleResult battle start`，同一次呼叫沒有 `Battle close`/`lose`；4 分鐘後畫面為「對手正在操作」（戰鬥進行中）。
- 之前（修改 BattleResult 前）同樣流程會在點完「對戰！」4 秒後被準備畫面的 X 誤判 `lose`；常態版歷史 log（10-21、10-24）`battle start` 後無 `Battle close`，故 guard 對常態版無影響。

## 不能說
- 常態版沒有實測（現在不開）；只能說常態路徑的程式沒動、`end_fallback` 只在「找不到精英且清單到底」才觸發。
- 沒觀察到戰鬥結束 → `BattleResult` win/lose → `BattleReturn` → 下一場的回顧版完整循環；自動對戰是否真的開啟也未驗證。
- 「滾輪疊在清單底會開出準備畫面」只觀察到現象（2 次），機制未確認。
- 回顧版 ListMoved 在中途曾出現孤立的 `moved=False`（早期 diff 序列有 0），目前靠「連續 2 次」過濾，是否總是足夠沒有更多證據。

## 待裁示
- 回顧版到底要捲約 13 步（約 87 秒）；是否需要縮短（例如直接點第一個可見「高級」列，不捲到底）——需證據顯示不影響常態版才做。
- 回顧版每打一場都走同一路徑，已打勾（已通關）列也會開準備畫面；若要換列或限制次數需使用者決定。

## 相關但獨立的症狀（各自分開，不歸因於本項）
- A：單人對戰點擊被吞／`Enter_personal` 90 秒後固定回 True。
- B：`Enter_battle` 間歇失敗、需 step2 re-click（今日 18:37、19:04 又見 1 次 step2 re-click；18:57 一次 FAIL）。
- C：account2 視窗停在 OK 對話框／標題畫面；`1782186057673.png` wait Failed 未查。

## 殘留
- 測試用 `PokeCardTest.sikuli` 已刪除。
- 新資產：`PokeCard.sikuli/limit_review_deck_pill.png`。

## 追加 2026-10-31 18:25（排程跑 14:33 起，account1 在 PersonalEnterLimit 空轉）
**事實**
- 14:33 排程啟動的 PokeCard run 仍在跑（java 19072/1752），持鎖；Ankulua 14:36 起排隊。主 log 當日 RED LIGHT 26 次、`Enter_battle FAIL` 29 次。
- 17:27 回顧版第一場：`list end without target` → `LimitPickReviewDeck` → `GREEN LIGHT` → 17:28 `battle start` → 17:33:25 `Battle win`（`win count 6/50`）→ `BattleReturn` → 17:33:47 重新進入。**這是回顧版完整循環第一次被觀察到（battle start → win → 回清單）。**
- 17:33 之後每一輪（17:34、18:20…）：`WheelToTarget clickCheck fail break` 後約 25 次 `BattleRepeat wheel target`（約 6.5 秒一次，約 3 分鐘）→ 沒有 `list end without target` → `RED LIGHT` → `Enter_battle FAIL → BackTitle` → 重進，反覆。
- 18:24 實機截圖：清單已在最底（最後一列有已通關勾），4 張間隔 3 秒的截圖畫面靜止；用 `ListMoved` 同款演算法（y+330、高 400）比對：0% / 1.79% / 4.07% / 6.46%（門檻 1%）→ 判成「有捲動」。差異點集中在截圖範圍最上緣（y 333–357，即藍色活動橫幅下緣）。改成 y+400、高 340 後四組比對全是 0.00%。
**不能說**
- 為什麼 17:27 那一輪橫幅沒有造成誤判（同一版面、同樣程式）——橫幅下緣是否間歇動畫沒有證據。
- 修正後（y+400、高 340）捲動中的清單是否仍被判 moved：只用靜止畫面驗證，尚未實跑。
- 17:33 後的 `clickCheck fail break` 與本問題的關係未確認（獨立症狀，另記）。
**待裁示**
- 是否把 `ListSnap` 改為 y+400、高 340 並實跑驗證（需先停掉目前卡住的排程 run；停止需走 `stop-java-with-lock.ps1`）。

**18:30 使用者裁示「只改程式，不停目前的 run」→ 已改 `ListSnap`：`region.y + 330, 高 400` → `region.y + 400, 高 340`（僅此一行）。** 目前排程 run 已載入舊程式，仍會空轉直到下次排程；修改後的捲動中清單判定、整輪循環**尚未實跑**。SikuliX IDE（javaw PID 292，09:59 啟動）可能開著舊版 PokeCard.py，勿從 IDE 存檔以免覆蓋。

## 2026-11-01 23:05–23:41 回顧版整輪實跑（game-log-review pokecard）
### 事實
- `RunPool(limit,50)` account1：4 場戰鬥全部走 `LimitPickReviewDeck` → `GREEN LIGHT - FLOW complete`（23:10、23:19、23:28、23:33），沒有 `RED LIGHT`、沒有 `WheelToTarget` 的 3 分鐘逾時；`WheelToTarget list end without target` 後點「高級」列開戰，4 場結果 3 勝 1 敗（敗場 6:57）。這是 10-30 修改後第一次完整的 RunPool 樣本。
- 每場後的 `Enter_battle FAIL` 另記於 [runpool-limit-review-enterbattle-fail](todo-run-20261101-runpool-limit-review-enterbattle-fail-after-each-battle.md)。
### 不能說
- 4 場 GREEN LIGHT 不能說「已通用」；只有一天一帳號的樣本，且沒有常態版對照。
### 待裁示
- 無。

## 2026-11-02 00:30–00:55 回顧版「為什麼沒選到隊伍」（使用者問；game-log-review pokecard 第三次）
### 事實
- 程式：`LimitBattleEnter`（PokeCard.py:708）在 `LIMIT_LAYOUT["review"]` 為真時只做「找自動 OFF → 點」，**完全不執行選隊**（常態才走 `BattleEnter`→`BattleTeam`，那條要找「活動限時特攻」字樣 `1782055866399.png`/`1782055851790.png`，並點 offset(-141,-218) 開隊伍清單、滾到目標、點確認）。回顧版沒選隊是 10-30 的設計，前提寫在本 item 事實段：「沒有租借隊伍，隊伍固定 01 無訓練家」。
- log 對應（account2，00:47:19 → 00:48:19）：`pic_click Found: limit_review_deck_pill.png`（點「高級」列，**不記是哪一列**）→ 約 56 秒後 `run BattleEnter` → `Found: 1778060092404.png`（自動 OFF）→ `GREEN LIGHT` → 3 秒後 `Found: P(1778060103485.png)`（對戰！）→ `BattleResult battle start`。三步之間沒有任何選隊動作或選隊 log。
- 同輪結果：account1 00:35 開戰、00:38:41 win；00:40 那場開戰 2 秒後 `BattleResult energy use out`（`win_count` 被程式設為 99，`account1 WIN TARGET REACHED 99/50`，RunPool account1 DONE）；account2 00:48 開戰、00:55:37 win。23:05–23:41 的 4 場為 3 勝 1 敗。
- 這輪 00:55:58 又有 `Stop-GameScripts: killed 3`（scheduler log），PokeCard（PID 9528，00:30:51 起）在 account2 `Finish -> win count: 1/50` 後被終止。
### 不能說
- 不能說實際用了哪個隊伍、也不能說那個隊伍「不正確」：`Detail` 與 NAS（10-30 起）都沒有回顧版準備畫面的截圖，程式也沒有任何印隊伍的 log；「隊伍固定 01 無訓練家」是 10-30 實機觀察的文字記錄，沒有留存的畫面佐證。
- 不能說回顧版準備畫面完全沒有可選隊伍的入口——常態版的入口是準備畫面上自動 OFF 左上方（offset -141,-218），回顧版同位置沒有被實跑點過。
- 不能說 `limit_review_deck_pill.png`（「高級」字樣）每次點到的是同一列；樣板在清單底部可能同時對到多列，命中哪列沒有記錄，這也影響「對手牌組」是哪一個。
### 待裁示
- 是否在 `LimitBattleEnter` 回顧版分支、點自動 OFF 之前加一張準備畫面截圖（`CapturePic`，只加截圖不加動作，用完即拔，見 `sop-default-fix-flow.md` 7.5），先取得「實際隊伍與可選項」的畫面證據，再決定要不要做選隊。
- 使用者想要的「正確隊伍」是哪一個（常態版的活動限時特攻租借隊伍？還是自己的某個牌組？）；這在回顧版沒有證據前無法寫成選隊步驟。

**2026-11-02 01:15 使用者裁示「加截圖看實際隊伍」→ 已加 1 行（PokeCard.py `LimitBattleEnter` 回顧版分支，點自動 OFF 之前）：`common.CapturePic("{HHMMSS}_LimitReviewPrep")  #DBG`。** 只加截圖，沒加動作／函式／fallback。IDE（PID 16464）已先正常關閉再改。尚未實跑，下一場回顧版戰鬥才會產生 `Detail\*_LimitReviewPrep.png`。拔除時機：看到畫面、確定隊伍後立即刪這一行（`sop-default-fix-flow.md` 7.5）。

## 2026-11-02 09:04 回顧版準備畫面截圖（使用者：「剛剛檢查 limit 一樣選錯隊伍」；game-log-review pokecard 第四次）
### 事實
- 新一輪 08:57:41 起（account1，RunPool limit）。`Detail\090401_LimitReviewPrep.png`（09:04:01，點自動 OFF 之前）是第一張有畫面的回顧版準備畫面：
  - 上方對手牌組「火箭隊的拉普拉斯牌組（火箭隊的野心）」，下方我方隊伍槽「01」，卡盒圖為一個藍色卡盒、標籤「無訓練家」；沒有「活動限時特攻」字樣。
  - 底部：消耗 1 的體力、「對戰！」、X、「自動 OFF」（右側有勾）。
  - 隊伍槽「01」的位置約在自動 OFF 左上方（螢幕約 (550,753)，自動 OFF 約 (688,945)；offset 約 (-138,-192)），與常態版 `BattleTeam` 點的 offset(-141,-218) 相近（相近是座標比對，沒實測點下去）。
- 對手列是「火箭隊的野心」那一列：與 11-01 清單截圖（`003922_account1EBStuck.png`）列名「烈空坐ex牌組（特別活動2025）」「超級大比鳥ex牌組（超級崛起）」同屬回顧清單的不同列，`limit_review_deck_pill.png` 點到哪列沒有 log。
- log：09:04:03 `GREEN LIGHT` → 09:04:06 `battle start` → 09:10:32 win；之後 09:11:45、09:12:28 兩次 `Enter_battle FAIL -> BackTitle`；09:12:35 scheduler `Stop-GameScripts: killed 6`，PokeCard（PID 4196）被終止（Ankulua PID 10212 當時在跑）。
### 不能說
- 不能說「正確隊伍」是什麼：截圖只證明回顧版準備畫面存在隊伍槽「01」（藍色卡盒、無訓練家），看不出是哪副牌、有沒有可換的隊伍，也沒有看過點隊伍槽後的選擇清單。
- 不能說「回顧版沒有租借隊伍」（10-30 前提）成立或不成立：該前提沒有選擇清單的畫面證據。
- 不能說贏／輸與隊伍有關：本輪只有 1 場結果（win）。
### 待裁示
- 取證下一步：在回顧版分支點自動 OFF 之前，再加「點隊伍槽（offset 約 -141,-218）→ 截圖選擇清單 → 關閉」。這會新增一個點擊動作，超出 10-15「只加截圖、不新增動作」的範圍，需使用者許可才加。
- 使用者要的隊伍：請在上述截圖看到清單後（或直接告訴我想用清單裡的哪一個）決定；目前 `#DBG` 截圖保留（還沒答完「實際隊伍有哪些可選」，不拔）。


## 2026-11-02 09:20–09:50 使用者裁示「解決他沒有選我設定的隊伍／用 game method 處理」→ 第一次取證單跑（未取得選隊清單畫面）
### 事實
- 流程：`sop-default-fix-flow.md`。已知良好快照被拒（`known-good.ps1`：11-02 無 PokeCard log、11-01 log 無 `_End`），沒有強制建立；改前整檔備份在 scratchpad（`PokeCard.py.bak_20261102_0925`，內容＝含 `#DBG` 截圖的版本）。
- 暫時改動（全標 `#TMP`）：`LimitBattleEnter` 回顧版分支點隊伍槽 `Pattern("1778060092404.png").targetOffset(-141,-218)`（同 `BattleTeam`）→ `wait(10)` → `CapturePic("..._LimitReviewTeamList")` → `exit(0)`；主流程 `RunPool(target="limit", win_target=1, run_account2=False)`＋`exit(0)`。
- 09:25:06 單跑（`SKL\runsikulix.cmd -r ..\PokeCard.sikuli`；第一次啟動路徑寫成 `Sikulix-new\runsikulix.cmd` 不存在，沒有跑起來）。啟動前另一個 session 的 `NikkeRecon4` 持有鎖，等它放鎖（09:24:47）才啟動。
- 本輪 log（`PokeCard_2026-11-01_Log.txt`，主 log 檔名仍是 11-01）：09:25:27 拿鎖 → 09:26:01 EnterGame account1 → 09:28:57 `EnterGame OPEN 179s` → 09:28:57–09:36 約每 19 秒一圈 `account1 home`（遊戲沒到首頁）→ 09:38:17 `Enter_battle OK` → 09:38:20 `Enter_personal OK` → 09:38:51 `WheelToTarget list end without target`、`LimitPickReviewDeck: review layout -> click deck pill` → **09:40:23 `RED LIGHT - FLOW failed`**（點「高級」後 90 秒內沒出現自動 OFF，所以沒走進 `LimitBattleEnter` 回顧版分支，`LimitReviewTeamList` 截圖沒有產生）→ 之後 09:40–09:45 每約 80 秒一圈 `Enter_battle: step2 re-click 1/2` → `Enter_battle FAIL -> BackTitle`。
- 09:45:43 `account1EBStuck.png`：MuMu 視窗停在「對戰」入口畫面，中央一個載入轉圈圖示；同畫面右側是 Nikke 視窗。
- 09:25:22 起 `Nikke.sikuli`、09:26:59 起 `Ankulua.sikuli` 的 java 也在排鎖（Nikke log 每分鐘 `Semaphore detected, waiting`）；它們是等鎖，不在這期間操作遠端機。
- 09:45 手動停掉本輪 java（`stop-java-with-lock.ps1 -ProcessId 8784,20992 -Lock Release`），鎖釋放；`PokeCard.py` 已從備份還原，`#TMP` 為 0，`#DBG`（`LimitReviewPrep`）仍在。
### 不能說
- 不能說選隊清單長什麼樣、有沒有可選隊伍：本輪沒有走到點隊伍槽那一步。
- 不能說 09:38:51 點「高級」後沒進準備畫面的原因：沒有那段的畫面（`LimitPickReviewDeck` 的 90 秒 `exists` 沒有失敗截圖）；09:02 與 00:47 的同一路徑則成功進入準備畫面。只能說「這次載入慢或沒進去」，不編因果。
- 09:40 之後的 `Enter_battle FAIL` 循環與既有 item `todo-run-20261101-runpool-limit-review-enterbattle-fail-after-each-battle.md` 的症狀相同，本次沒有新證據證明是否同一原因，不合併。
### 待裁示
- 無（取證單跑要等遠端機空出來；Nikke／Ankulua 正排鎖，鎖空出後再單跑一次）。

## 2026-11-02 09:48–10:20 第二次取證單跑（再次沒走到選隊清單；觸發 Reboot.bat，已停）
### 事實
- 09:48:04 啟動（同一組 `#TMP` 暫時改動；`PokeCard start` 後已從備份還原 `PokeCard.py`）。09:48:23–09:54:24 在 `Semaphore` 排鎖（另一 session 持鎖），09:54:24 拿鎖 → `RunPool START target=limit`。
- 09:54:33 起每約 19 秒一圈 `account1 home`，到 10:14:50 都沒有離開 `home`（20 分鐘，`BackTitle` 一直沒回 True）。10:09:34 `BackTitle_timeo` 截圖與 10:14:55 `RebootRemote` 截圖：MuMu 視窗停在遊戲「RANKING」頁（左下有「返回」與首頁鈕）。
- 10:14:50 `account1 home timeout -> recover` → `ExitAPP` → `BackTitle WhileForceBreak_Reboot #1` → 10:14:57 `RunCMD cmd: C:\Tools\Reboot.bat`（重開遠端機，未被授權的副作用，SOP 必須停下來的例外）。
- 10:20:23 `EnterGame Reboot.bat XXXX`、10:20:31 `P(1785172034659.png` Failed；該張截圖是本機桌面（遠端桌面視窗已不在畫面上），遠端機重開後 CRD 視窗沒有回來。
- 10:20 手動停掉本輪 java（`stop-java-with-lock.ps1 -ProcessId 19356,17216 -Lock Release`），鎖釋放；Ankulua java（17048/19556）仍在，會接著拿鎖。
- 本輪沒有產生 `LimitReviewTeamList` 截圖：沒走到 `LimitPickReviewDeck`／準備畫面。
### 不能說
- 不能說遊戲為什麼停在 RANKING 頁、`BackTitle` 為什麼 20 分鐘離不開：沒有進入該頁的操作紀錄；與第一次單跑（09:40–09:45 `Enter_battle FAIL`）症狀不同，不合併。
- 已停的單跑不算「修復」，隊伍選擇仍未動工。
### 待裁示
- 遠端機剛被 Reboot.bat 重開、CRD 視窗不在：下一次單跑前要先把遠端桌面與兩個 MuMu 視窗開起來，才能再取選隊清單畫面。（使用者已授權用 EnterGame 自行恢復，見下一節。）

## 2026-11-02 10:45–11:43 第三次取證單跑（EnterGame 自行恢復成功；點牌組鈕後仍沒進準備畫面；已停）
### 事實
- 10:45:43 啟動後在 `Semaphore` 排鎖約 32 分鐘（10:23:10 起的鎖由別的腳本持有，log 不記持鎖者），11:18:10 拿鎖 → 11:18:44 `EnterGame launching account1` → 11:22–11:31 約每 20 秒一圈 `account1 home`。
- 11:34:15 `Enter_battle OK` → `Enter_personal OK` → 11:34:25 `WheelToTarget clickCheck fail break` → 11:35:00 `WheelToTarget list end without target`、`LimitPickReviewDeck: review layout -> click deck pill` → **11:36:32 `RED LIGHT - FLOW failed`**（90 秒內沒出現自動 OFF；與 09:38:51→09:40:23 同一位置同一結果）。
- 11:36:50 `account1EBStuck.png`：MuMu 停在「復刻PROMO掉落活動2026」清單頁，列出多個「高級」牌組列（烈空坐ex牌組（特別活動2025）、超級大比鳥ex牌組（超級崛起）、第三列超…ex牌組）；第一列右下有大勾勾。沒有進入準備畫面。
- 11:36 之後每約 40 秒一圈 `Enter_battle FAIL -> BackTitle`（8 圈以上）；11:42:34 的 `EBStuck` 截圖顯示 MuMu 視窗被 NIKKE 遊戲視窗蓋住（只露出左緣）。
- 11:43 手動停掉本輪 java（`stop-java-with-lock.ps1 -ProcessId 2948,20184 -Lock Release`），鎖釋放（持鎖 25 分鐘）；`PokeCard.py` 在 `PokeCard start` 後已還原，`#TMP` 0 筆。
- 使用者提醒：PokeCard 的 MuMu 視窗留在遠端機上、被 NIKKE 蓋住（本輪沒跑到 `ExitAPP`）。
### 不能說
- 不能說點牌組鈕沒進準備畫面的原因：00:47、09:02 同一路徑成功，09:38、11:35 失敗；清單第一列有勾勾，但沒有證據說明點的就是那一列、也沒有證據說勾勾列不能進入。
- 不能說 11:36 之後的 `Enter_battle FAIL` 是 NIKKE 視窗蓋住造成的：只有 11:42 那一張截圖看到蓋住，不知道是誰把 NIKKE 提到前面、何時開始。
- 隊伍選擇仍未動工，沒有「已修復」。
### 待裁示
- 先查「為什麼點牌組鈕進不了準備畫面」（目前擋在選隊之前），還是你要我改成直接照你指定的牌組列去點。

## 第四次取證單跑（2026-11-02 12:23–12:30，game-fix）
事實：
- 12:29:22 `LimitPickReviewDeck` 點牌組鈕；點前（122922_LimitPillBefore）與點後 5 秒（122929_LimitPillAfter5）畫面都還是活動列表頁（高級牌組列，勾選框皆未勾）；約 12:30:18 才進到準備畫面（123018_LimitReviewPrep：超級烈咬陸鯊ex牌組，隊伍欄位 01／無訓練家、自動 OFF）。本次從點擊到準備畫面約 56 秒，在 90 秒等待內，所以這次沒 RED LIGHT。
- 點隊伍欄位（`1778060092404.png` 偏移 -141,-218）後 10 秒（123031_LimitReviewTeam）：出現「選擇牌組」清單，分頁「我的牌組／租用牌組」；清單有「建立」、01（無訓練家，目前打勾）、02、03（及其下方可能還有）。
- 測試結尾走 `ExitAPP`（12:30:31–36 `ExitAPP finish`），鎖 12:30:38 已刪，CRD 視窗已關；之後的 java 為 Ankulua 的，非我的行程。
不能說：
- 09:38／11:35 兩次點牌組鈕後 90 秒沒進準備畫面的原因：本次顯示載入可能很慢（約 56 秒），但尚不能斷定先前就是同一原因。
- 「我設定的隊伍」是清單中哪一個（02？03？其他）：未知。
待裁示：請使用者指定要選的隊伍（01／02／03／其他）；確認後才實作選隊。

## 第五～六次單跑與修法（2026-11-02 12:33–12:46，game-fix）
變更（PokeCard.py `LimitBattleEnter`）：拿掉「回顧版跳過選隊直接點自動 OFF」分支，回顧版與常態版同走 `BattleEnter(acc, Pattern("1782055866399.png").similar(0.90), Pattern("1782055851790.png").similar(0.90))`。理由：使用者指出應跑這一段；原分支註解「回顧版沒有活動限時特攻隊伍可選」與實況不符（準備畫面有隊伍欄位、點下去有「選擇牌組」清單）。
實跑結果：
- 第五次（12:33–12:38）：測試碼 `raise SystemExit` 被 `run_flow` 的 `detect_stage` 以 `LimitBattleEnter` 當探測時在單人對戰頁誤觸發，沒走到選隊；不算驗證（測試設計問題，不是修法問題）。
- 第六次（12:40–12:46）：12:45:07 回顧版點牌組鈕→12:46:23–12:46:35 `BattleRepeat wheel target`×3→12:46:43 `WheelToTarget finish`→選完隊伍後畫面（evidence-limit-review-layout-20261030/20261102_team_selected_after_fix.png）：隊伍欄位 15／「活動限時特攻」、自動 ON。`ExitAPP finish` 12:46:49，鎖 12:46:52 已刪。
證據保留：`evidence-limit-review-layout-20261030/` 下 `20261102_prep_before_fix.png`（修前準備畫面：01／無訓練家、自動 OFF）、`20261102_team_list.png`（選擇牌組清單：我的牌組／租用牌組分頁）、`20261102_team_selected_after_fix.png`（修後）。`090401_LimitReviewPrep.png` 已從 Detail 刪除，內容由 `20261102_prep_before_fix.png` 取代。
已拿掉：全部 `#TMP`／`#DBG`（含 `LimitReviewPrep` 截圖與牌組鈕前後截圖）；Detail 內本次測試截圖（`_LimitPill*`、`_LimitReviewPrep`、`_LimitReviewTeam`、`_LimitTeamAfter`、單跑期間 `pvp_s1_ready_wa` 4 張）。`grep "#TMP\|#DBG" PokeCard.py` 無輸出。
不能說：
- 只驗證到「選隊步驟會執行、選到 15／活動限時特攻」一次；沒有驗證戰鬥本身、戰鬥結束後循環、以及隊伍已是目標時 `BattleTeam` 的 `team_check` 略過分支。
- 這次選到的隊伍是否就是使用者要的，依 `1782055851790.png` 樣板圖（使用者原本設定）；樣板圖內容我沒有另外核對。
- 12:39（第四次）曾出現「點牌組鈕約 56 秒才進準備畫面」；09:38／11:35 兩次 90 秒內沒進入的原因仍未確認，第六次 12:45:07→12:46:23 約 76 秒（在 90 秒內，但接近上限）。
待裁示：點牌組鈕後等待上限 90 秒是否要加長（近兩次實測 56 秒、約 76 秒，已有 09:38／11:35 超過 90 秒的先例）；加長前先走精準度排查（方法論 3）。

## 2026-11-02 14:52–17:41 第一次完整排程跑（game-log-review pokecard；12:46 修法之後）
### 事實
- 主 log `PokeCard_2026-11-02_Log.txt`（14:52:24 起，同一輪）：selfPVP 5/5（14:52→16:46:47）→ 每日任務 → 16:46:50 `Reboot.bat` → 16:52:22 `RunPool(limit,50)`；17:41:13 `ExitAPP`、17:41:15 `RemoteRun_lock.txt deleted`，有 `GREEN LIGHT` 且 0 筆 `Exception`／`RebootRemote`／`WhileForceBreak`。
- account1（16:52:22–16:59:02）：16:57:47 `LimitPickReviewDeck` 點牌組鈕 → 16:58:48 `GREEN LIGHT`（61 秒），隨即 16:58:50 `BattleResult energy use out`、`win count: 99/50`；沒有打戰鬥。
- account2（16:59:02–17:41:15）：`LimitPickReviewDeck` 點牌組鈕 5 次（17:04:20、17:14:01、17:24:01、17:32:18、17:39:51）。第 1 圈：點鈕後約 81 秒才出現第一行 `BattleRepeat wheel target`（17:05:41），17:06:10 `GREEN LIGHT`（共 110 秒含選隊）；第 2～4 圈點鈕→`GREEN LIGHT` 66／68／69 秒（17:15:07、17:25:09、17:33:27）；第 5 圈 67 秒（17:40:58）後 `energy use out`。account1 同一步驟 61 秒。4 場戰鬥全勝：17:06:11→17:11:33（5:22，6/50）、17:15:09→17:21:44（6:35，7/50）、17:25:11→17:30:11（5:00，8/50）、17:33:29→17:37:46（4:17，9/50）；17:41:00 `energy use out`（99/50）結束。
- `WheelToTarget finish`（選隊）只出現在第 1 圈（17:05:41–17:06:06 `BattleRepeat wheel target`×4 → 17:06:06 `WheelToTarget finish`）；第 2～4 圈點牌組鈕之後 log 沒有 `WheelToTarget`／`BattleRepeat wheel target` 行，直接 `GREEN LIGHT`。
- `LimitBattleEnter` 呼叫 `BattleEnter(...)` 的程式碼與 12:46 相同（本輪沒有改碼）。
### 不能說
- 不能說 4 場戰鬥用的是使用者設定的隊伍：本輪沒有任何準備畫面／戰鬥畫面截圖（`Detail` 只有 `EBStuck`／`BTpre`／`BTpost`／`pvp_s1_ready_wa`），log 也沒印隊伍編號。第 1 圈有選隊 log、第 2～4 圈沒有，是否就是 `BattleTeam` 的 `team_check` 略過分支（隊伍已是目標）只是依程式碼的推論，沒有畫面佐證。
- account1 因體力用盡（99/50）沒打戰鬥：它的隊伍選擇沒有被觀察到。
- 不能說「已修復」：12:46 只驗證到「選隊步驟會執行一次」；這輪是排程完整跑完、無例外，但選到的隊伍沒有畫面證據。
### 待裁示
- 要不要在 `BattleTeam`／`BattleEnter` 之後暫時加 `LimitReviewPrep` 類截圖（只加截圖、不改動作，依 game-fix 規則）下一輪取證，才能確認戰鬥用的隊伍。
- 牌組鈕後等待上限 90 秒：本輪點鈕到「準備畫面出現」的樣本 61／81（第 1 圈，由選隊 log 起點推得）／66／68／69／67 秒，都在 90 秒內、最大 81 秒；加長與否仍沿用上一節的待裁示（先走精準度排查）。
## 裁示結果(2026-11-10,/game-fix --all pokecard)
- 使用者選「這輪不處理 (Recommended)」→ 標為「效率類、之後再說」並移出本輪;不改程式碼;待裁示標為已裁示(延後)。


## 2026-12-08 結案

- 審核版活動已於 2026-11-13 結束；要求的兩種版面支援已交付，11-02 跑完整排程輪。
- 剩下的兩點（牌組鈕 90 秒等待、隊伍截圖）要下一次審核版活動才驗得到，屆時另開 item。
