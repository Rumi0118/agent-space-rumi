# TODO — `Enter_battle FAIL`（進不了戰鬥）整家合併追蹤（2026-11-10）

> 專案目標對應：RunPool 能穩定打完限時對戰。這是目前 log 裡最常見的失敗，原本散在 7 份紀錄、沒有人認領。本項是它們的**統一入口**；7 份舊紀錄保留作證據，不再各自追加待裁示。

## 合併範圍（7 份）
1. `todo-account1-runpool-limit-enterbattle-fail-loop-20261015.md`（account1 連續 1 小時 50 分進不了限時對戰）
2. `todo-enterbattle-fail-step-classification-20261017.md`（10-17 的 42 次，逐步驟分類，附三個修法方向）
3. `todo-enterbattle-home-screen-target-not-found.md`（站在正常 HOME 卻找不到目標）
4. `todo-run-20261101-runpool-limit-review-enterbattle-fail-after-each-battle.md`（回顧版每場戰鬥後）
5. `todo-run-20261103-runpool-limit-redlight-loop-account2-window-open.md`（11-03 RED LIGHT 迴圈）
6. `todo-battleenter-unowned-failure.md`（`BattleEnter` 型態 B，無人認領）
7. `todo-hoverpic-shortwait-scope-decision.md`（`WheelToTarget` 的 `hoverPic` 2 秒短等待，型態 C）
- 已修復的前身：`todo-enterbattle-fail-backtitle-loop.md`（「對戰分頁」子案例，09-29 修復／09-30 驗證）。

## 2026-11-10 `/game-fix --all pokecard` 盤點
### 事實（log 證據）
- 10-30～11-09 的 PokeCard 主 log 共 152 筆 `Enter_battle FAIL`；`RED LIGHT` 集中在 10-15、10-30／31、11-03，11-07、11-08 各 2 次。
- 11-07、11-08 RunPoolNew 兩輪的 `energy use out → Finish` 都正常；但 11-07 18:47:39 account1 有 `BattleReturn timeout BackTitle`、18:48:14 `WhileForceBreak_Reboot #1`（見 `todo-runpool-limit-battle-end-stall-after-energy-out-20261106.md`）。
- 11-08 的 15 張 `EBStuck` 截圖還沒逐張打開（舊的未結事項）。

### 不能說
- 不能說 152 次是同一個原因：10-17 分類時 `todo-enterbattle-fail-step-classification-20261017.md` 已寫「無主導型態」。
- 不能說 RunPoolNew 之後頻率會下降：只有兩輪樣本。

### 待裁示
- 無（2026-11-10 使用者已裁示合併查）。

### 裁示結果(2026-11-10)
- 使用者選「合併成一件來查 (Recommended)」→ 合併成本項。階段 C 做法：先打開 11-08 的 15 張 `EBStuck` 與近 3 輪 `Enter_battle FAIL` 對應截圖，按 `todo-enterbattle-fail-step-classification-20261017.md` 的步驟分類統計最常失敗的一步，再決定只加 `#DBG` 截圖或回原始碼找成因；程式碼改動走 `/game-fix` 步驟 0～10（先快照）。

## 2026-11-10 階段 C 唯讀調查結果（log＋截圖＋離線樣板比對；沒改任何程式碼、沒實跑）
### 事實
- **標籤大小寫要分開數**：`PersonalEnterLimit: Enter_battle FAIL`（大寫，本項對象，`PokeCard.py:721` 附近）與 selfPVP 狀態流程的小寫 `Enter_battle fail`（只在 Detail log）是兩個不同標籤；先前混算過，已改用大小寫敏感重數。主 log 大寫 FAIL 逐日：10-30=19、10-31=41、11-02=4、11-03=38、11-04=10、11-05=10、11-06=1、11-07=11、11-08=15、11-09=3（合計 152）。
- `Enter_battle`（`PokeCard.py:531–554`）失敗只有一個出口 `return False`；`PersonalEnterLimit` 收到 False 後印 `Enter_battle FAIL -> BackTitle`。
- 11-08／11-09 共 18 次 FAIL，依 log 序列分兩型：
  - **P1（6 次）**：11-08 20:33:18、20:51:27、21:27:26、21:33:30；11-09 18:08:13、18:27:55。序列＝首次點導覽圖示成功 → 等 `pvp_s1_ready_wanfa.png` 10 秒 Not Found → 重點 1 → 再等 10 秒 Not Found → 重點 2 → 導覽圖示 `Not Found`（等 15 秒）→ `break` → FAIL。11-09 18:27 時間線：18:27:15 點擊 → 18:27:25 ready NotFound → 18:27:26 重點 1 → 18:27:38 ready NotFound → 18:27:38 重點 2 → 18:27:54 nav NotFound → 18:27:55 FAIL。
  - **P2（12 次）**：第一步導覽圖示就 `Not Found`（畫面不在首頁）。包含 11-08 21:00～21:11 account2 連續數圈與 11-09 18:26:52。
- P1 的 6 張 EBStuck／失敗當下截圖離線比對（Finder 對樣板）：`pvp_s1_ready_wanfa.png` 0.82～0.84、`pvp_others_battle_btn.png` 0.97～0.998 都有比到，也就是截圖當下對戰選單其實已載入，Enter_battle 才剛放棄。
- 11-09 18:27 的失敗過程截圖：首次點擊後 +10 秒仍是首頁（導覽圖示 0.959）；約 +23 秒是對戰橫幅轉場動畫中（導覽圖示 0.784，低於 0.80 門檻，ready 與按鈕都比不到）；約 +39 秒選單已載入。
- 原始碼觀察：重點迴圈裡 `if not pic_click(nav…): break` 離開時沒有再檢查一次 `ready`。
- P2 已打開的截圖（11-08 205020 account1、210042 account2）：卡住的那個視窗停在「復刻PROMO掉落活動2026」的牌組列表頁（底部導覽列可見，但導覽圖示未達 0.80）；同張圖另一視窗為牌組詳情頁／對戰結算頁。其餘 P2 截圖（211610 等）尚未逐張打開。11 張 P2 EBStuck 離線比對皆沒有 ready／按鈕 ≥0.5 的匹配。

### 不能說
- 不能說 P1 為什麼第一次點擊沒反應、或轉場為什麼超過 24 秒（11-09 當下另一帳號正在戰鬥，負載沒有證據）。
- 不能說 P2 的 12 次是同一個成因（只看了 2 張，其餘未開）。
- 不能說 10-15／10-17／10-21 的高峰屬於 P1 或 P2。
- 不能說任何修法有效；`break` 前補檢查 `ready` 只是由程式碼觀察推出的候選，沒有跑過。
- 不能說 152 次是同一件事。

### 待裁示
- （已裁示，見下方「裁示結果 2」）P1 要不要改程式：「`break` 離開前再檢查一次 `ready`」是行為改動（不是 `#DBG` 截圖），屬 10-15 規則與「最小幅度」要先問的範圍。另一個選項是只加 `#DBG`（導覽圖示失敗時記分數／存圖），再等自然事件。需要實跑到成功才能說修好，目前 `RemoteRun_lock.txt` 被他人的 java 行程持有。

### 裁示結果 2（2026-11-10）
- 使用者選「放棄前多看一眼 (Recommended)」→ 只針對 P1：在 `Enter_battle` 重點迴圈原本要 `break` 放棄的那一刻，多確認一次 `ready`（對戰選單）有沒有出現；有就繼續原流程，沒有照舊放棄。P2（12 次，不在首頁）不在這次改動內。改動走 `/game-fix` 步驟 0～10；實跑看到 log＋畫面成功前不寫已修復。

## 2026-11-12 實作記錄（P1，依裁示結果 2「放棄前多看一眼」）
- 快照：`D:\GameKnownGood\PokeCard\2026-11-12_0106`（230 檔，證據＝11-11 log `GREEN LIGHT complete run`）。
- 改動：PokeCard.py `Enter_battle` 的 step2 re-click 迴圈，導覽圖示 `pic_click` 失敗要 `break` 之前，先 `region.exists("pvp_s1_ready_wanfa.png", 0)` 看一次；有就設 `ready` 並寫 log `Enter_battle: ready appeared before give-up`，再走原流程；沒有就照舊放棄。P2（12 例，不在首頁）不在此改動範圍。
- 狀態：已改檔；尚未 live 實跑（01:09 起 GF2 的 java 佔鎖中，非我啟動，不動它）。P1 為偶發自然事件，單跑也不一定觸發新分支，所以**不能寫已修復**；要等 log 出現 `ready appeared before give-up` 並接續 `Enter_battle` 成功才算看到確認事件。
- 語法檢查：本機 python 為 stub，尚未取得語法驗證結果，待 SikuliX 實跑載入時確認。
- 01:20 驗證進度：SikuliX 內建 Jython `compile()` → `COMPILE OK`（語法通過）；6A dup-check（`-Function Enter_battle`）無重複；`#TMP/#DBG` 仍是 8 行（皆為原保留項，本次未新增）。
- 未做 live 單跑的原因：PokeCard 僅手動觸發（game-scheduler.ps1 註解），新增分支只在「導覽圖示找不到、但對戰選單已出現」時才會跑到，單跑正常路徑不會碰到改動行；故不算確認事件。**狀態＝已改檔、已過語法，待下次手動/排程跑 PokeCard 時在 log 觀察 `ready appeared before give-up`。**

## 2026-11-12 /game-log-review（11-11 兩輪）
### 事實
- 對應目標項：selfPVP 對戰推進（daily_reward 前置）。
- run A：`Enter_battle FAIL` 22 筆（區分大小寫計）：14 筆連續落在 11:50–12:10，此時遠端桌面沒有 MuMu 視窗（`115034_account1EBStuck.png`；不是 P1／P2 情境）；另 8 筆在 12:46 恢復後，畫面為牌組列表／對戰結果頁（`125637_account1EBStuck.png`：account1 在「復刻PROMO掉落活動2026」牌組頁、account2 在「勝利！」結果頁；`132956_account2EBStuck.png`），都在數秒內靠 BackTitle 回來。
- run B：selfPVP 5/5 於 16:58:12 完成。
- P1（放棄前多看一眼）兩份 log 內 `Enter_battle: ready appeared before give-up` 都是 0 筆；P1 改動在 11-12 01:06 後，兩輪都在其之前，**未經 live 觀察**。
### 不能說
- 不能說後 8 筆的成因（畫面是結果頁／牌組頁，沒有逐筆分類）；不能說 P1 有效或無效。
### 待裁示
- 無（沿用裁示結果 2；等下一次實跑看 P1 事件）。

## 2026-11-27 /game-fix --all 階段 A 核對（live log，不是文件）
### 事實
- P1 新分支事件 `Enter_battle: ready appeared before give-up`：11-12 起各日筆數（NAS 與本機 log，grep 計）11-12×1、11-13×0、11-14×1、11-15×1、11-16×1、11-17×2、11-18×3、11-19×2、11-20×2、11-21×1、11-22×1、11-23×3、11-24×3、11-25×1、11-26×1。
- 看到確認事件：11-26 16:20:38 該事件 → 16:20:48 `PersonalEnterLimitNew: Enter_battle OK`；11-25 15:07:18 該事件 → 15:07:28 `run Enter_PVP`（導覽圖示步驟之後的進場）。
- 同期 `Enter_battle fail` 仍在：11-25 ×95、11-26 ×7（sig.txt 計數），P2（不在首頁）未動。
### 判定
- P1：live 已看到確認事件（兩例），進入 STATE.md 晉升追蹤（連續天數沿用上列各日筆數）。
- P2 與其餘 `Enter_battle fail` 仍在發生 → 本項保留，進階段 C。

## 2026-12-05 量測（`/game-fix --all`）：selfPVP `Enter_battle fail` 那 90 秒

資料：本機＋NAS **Detail** log，11-27～12-04（8 天）。

- selfPVP `Enter_battle fail` 103 次，**全部**前面都是第一下 `Not Found: P(1778119210457.png) S: 0.8`（底部列「對戰」未選取圖示）。
- 每天次數（損失秒）：11-27 5(455)、11-28 74(368)、11-29 4(365)、11-30 4(364)、12-01 0、12-02 6(543)、12-03 6(549)、12-04 4(363)；合計 3007 秒。11-28 多數是 0 秒那種（check 自己呼叫 `Enter_battle`）。
- 第一下結果×結局：找到→`run Enter_PVP` 43 次（15～57 秒）；沒找到→`Enter_battle fail` 103 次（0～92 秒）。**第一下沒找到而靠後面 90 秒等「玩法」鈕成功的：0 次**。
- 失敗當下截圖（`155452_account2EBSP.png`、`151844_account2EBSP.png`）：右窗骨架載入中、對戰圖示已是**選取**狀態（未選取樣板比不到）；`154455_account1EBSP.png`：「對戰」splash＋轉圈。
- 12-04 15:54:52→15:56:23 失敗後，下一輪 15:56:47 同一圖示 Found 並成功。
- 不知道：90 秒到期當下畫面是什麼（沒有截圖）；對戰圖示在那 90 秒內有沒有變回可點。

修法：另建 `EnterBattleSelfNew(acc, account_name)`：同一段 90 秒裡「玩法」鈕與對戰圖示兩個都看，圖示出現就再走一次 `Enter_battle`；到期截圖 `EBGiveUp`（`#DBG`，補上面的缺口）。pool／limit 呼叫端不動。

## 2026-12-05 實作與單跑結果（`EnterBattleSelfNew` 已接入 `PersonalEnterSelfPVP`）

舊版（FLOW 裡原本那行）保留註解；`Enter_battle` 本身沒改。快照 `D:\GameKnownGood\PokeCard\2026-12-05_0145`。

- 單跑 1（02:12–02:27，測試副本直接呼叫新函式）4/4 成功。自然情況兩例：account1 三次點擊都 Found 但畫面停在首頁（`022105_account1EBSP.png`），1 秒後圖示出現 → 再點 → 成功（58 秒；舊寫法會空等 90 秒「玩法」鈕後失敗）；account2 對戰分頁轉圈，90 秒迴圈內「玩法」出現 → 成功（43 秒，與舊行為相同）。另兩例是測試碼假造第一下失敗，只證明分支可走。
- 單跑 2（02:29:28–02:48:41，接進主流程的最終版，兩帳號 `PersonalEnterSelfPVP` 進私人房、不開打）：account1 `result=1` 252 秒、account2 `result=1` 275 秒；account2 自然走到 `EnterBattleSelfNew: nav icon appeared after 1s`（02:44:37）。畫面：`024058_account1EBTest2.png`、`024830_account2EBTest2.png` 都在私人房（密碼、「對戰！」鈕）。兩帳號 `ExitAPP` 完成、鎖已刪、無 java。
- 未走到：90 秒到期放棄（截圖 `EBGiveUp`）。
- 未量到：排程流程實際省下的時間（要下一次每日流程的 log）。
- 02:12–02:49 這兩段是單跑，寫進了 `PokeCard_2026-12-04_Log.txt`，log review 不要算成排程輪。
- 12-05 11:31（信件測試副本，非排程，不計晉升天數）：account2 第一次 `Enter_battle` 兩次補點仍失敗 → `11:31:44 EnterBattleSelfNew: nav icon appeared after 1s` → 第二次 `Enter_battle` → 11:32:20 找到對戰頁按鈕 `pvp_others_battle_btn.png`，沒有走 `BackTitle`。截圖 `113142_account2EBSP.png`。同樣寫在 `PokeCard_2026-12-04_Log.txt`。

## 2026-12-05 `/game-fix --all` 階段 A：15:52 排程輪的 4 次 `Enter_battle fail`（`EnterBattleSelfNew` 版本）

資料：`PokeCard_2026-12-05_Log.txt`（Detail）＋同時段截圖。該輪 `run Enter_PVP` 10 次、`Enter_battle fail` 4 次，4 次都是 account2，時機都在兩帳號打完對戰、account2 以 `unknown stage` → recover 重新進場。

- 第 1～3 次（16:12:01、16:21:11、17:25:10）：第一下對戰圖示 `Not Found`；`EnterBattleSelfNew` 在 87／85／78 秒看到圖示，`Enter_battle` 點 3 次（約隔 12 秒），每次 10 秒內都沒看到 `pvp_s1_ready_wanfa.png`。截圖 `161134` 首頁仍在載入、`161147` 大致載入、`161159`／`161200_account2EBGiveU`／`172509_account2EBGiveU` 為載入完成的首頁（點擊沒有可見效果）。
- 第 4 次（18:18:37）：`181836_account2EBGiveU`／`181837_account1BEDbg` 顯示 account2 **已在對戰分頁**（圖示是選取狀態），骨架載入＋轉圈，「玩法」與未選取圖示樣板都比不到，持續約 90 秒。
- 4 次之後的下一輪重試都進場成功（16:12:27、16:21:44、17:25:31、18:19:34）。

不能說：第 1～3 次點擊為什麼沒反應（log 不記點擊座標）；慢載入的成因；後面重試成功是因為重試本身。

`EnterBattleSelfNew` 晉升：該日有 `Enter_battle fail`，不計天數（0）。

### 本輪結論（2026-12-06）：不改行為

- 第 1～3 次的點擊發生在首頁仍在載入時；到放棄時首頁已載入完成，下一輪約 20 秒進場成功。第 4 次是已在對戰分頁的骨架載入。
- 不改的理由：目前沒有「載入中」的樣板可判斷；不用拉長等待當修法（`/initiative`）。
- 下一次要補的資料：放棄時的 `EBGiveUp` 截圖已經有，累積到可裁出「載入中」樣板時再評估。
- 省時成效未量到。

## 2026-12-06 清單抓圖單跑的一筆（測試副本，非排程）

- 02:51 account1 在首頁：導覽圖示 `1778119210457.png` 三次都 Found 並點擊（02:51:10、02:51:23 補點、02:51:34 補點），`pvp_s1_ready_wanfa.png` 一直沒出現，02:51:46 畫面仍是首頁 → `Enter_battle` 失敗。
- 不知道點擊為什麼沒有效果；本輪結論不變（不改行為）。

### 第二次單跑（03:07–03:20，遊戲剛啟動不久）
- 03:09:50 account1 `Enter_battle` 失敗：放棄當下 account1 仍在首頁、account2 在遊戲標題畫面；03:12 的截圖上 account1 的對戰分頁已完整載入（點擊有效果，只是慢）。
- 03:12:26 account2 失敗：放棄當下 account2 在對戰分頁但按鈕區還沒畫出來；03:15 已完整。
- 03:16:37 account2 失敗：最後一次判定 03:16:36 沒找到「玩法」鈕；放棄後立即截的圖上「玩法」鈕已在畫面（同一張圖離線比對 `pvp_s1_ready_wanfa.png` 0.829，高於預設門檻 0.7），「牌組」鈕還沒出現。推斷按鈕是判定結束前後才畫出來，不是樣板圖對不上。
- 探測單跑（03:33:35）：03:31:04 點導覽圖示後，等 150 秒「與他人對戰」鈕沒出現。同一輪 03:28:38 另一個帳號 8 秒就出現。
- 以上都是「對戰分頁還沒載入完」；為什麼這麼慢未查明。截圖：`<NAS-SMB>\OldData\game-fix\pokecard\2026-12-06\wc\run2\`。
- 同一輪另有「單人對戰點了沒反應」，另記 [item](todo-enter-personal-click-no-effect-20261206.md)。

## 2026-12-07 /game-log-review pokecard：首次完整一輪（17:39:40→19:56:38，`EnterBattleSelfNew` 已接入）
### 事實（Detail log；Detail 截圖）
- `Enter_battle fail` 5 次：18:23:53、18:40:01、18:49:23、18:58:01、19:07:37。`EnterBattleSelfNew: nav icon appeared after 88s／90s` 2 次（18:39:14、18:48:46）。12-05（同檔 NAS 歸檔）為 fail 4 次、nav icon appeared 3 次。
- 兩種型態：
  - 18:40、18:49：導覽圖示 90 秒內出現，補點 2 次後 `pvp_s1_ready_wanfa.png` 仍 `Not Found`，放棄。
  - 18:23、18:58、19:07：導覽圖示 `1778119210457.png` 整個 90 秒都 `Not Found`，放棄。
- 放棄當下截圖：`184922_account2EBGiveU.png` account1（左）在私人房頁、account2（右）在首頁；`190737_account2EBGiveU.png` 兩視窗都是整頁灰色骨架（載入中、沒有內容）；`182352_account2EBGiveU.png` 一視窗在標題畫面、另一視窗空白。
- 每次放棄約佔 90～95 秒；5 次共約 8 分，不含放棄後的復原與重進（log 上每次放棄到下一次放棄約 8～10 分一輪）。
### 不能說
- 不能說 `EnterBattleSelfNew` 有沒有減少失敗：樣本只有這一天、前一個排程輪（12-05）又是 4 次；省下的時間**尚未量到**。
- 不能說載入慢的原因（網路、MuMu 資源、遊戲伺服器）：骨架畫面只說明「畫面還沒載完」。
- 這 5 次和同日 18:02 的重開機後復原（見 find_games 項）是各自的事件，沒有證據證明彼此有因果。
## 2026-12-08 `/game-fix --all pokecard`：`EnterRecoverNew`

- 12-08 整輪 `Enter_battle fail` 5 次。12 張失敗截圖裡 9 張是對戰分頁還在轉圈載入（帶 EBSP 標籤的 9 張裡 8 張）；舊復原 `BackTitle` 會點回首頁，下一次又要重新載入對戰分頁。
- 修法：`PersonalEnterSelfPVP` 的 recover 改 `EnterRecoverNew`：對戰分頁已選中（`nav_battle_selected.png` 0.90）且畫面沒有返回鈕、距進入狀態不超過 `BACKTITLE_TIMEOUT` → 留在原頁繼續等；其他情況照舊 `BackTitle`。舊 lambda 留成註解。
- 樣板離線比對：選中畫面 0.977–1.000，其他畫面 0 命中。
- 代價：轉圈真的卡死時，要等到既有的 15 分鐘階梯才會回首頁。觀察 `#DBG` 截圖 `*EnterKeep`。
- 沒涵蓋：`171859_account2EBSP`（首頁已載完仍失敗）那一型。
- 成效尚未量到（要看之後排程輪的 `Enter_battle fail` 次數；基線 12-02 起每天 4–6 次）。

## 2026-12-08 23:40–23:52 單跑
- `EnterRecoverNew: battle tab selected, keep page` 兩帳號都出現（單跑直接呼叫，不是真的 Enter_battle 失敗後觸發）。
- 兩帳號第一輪 `Enter_battle` 都失敗，靠 `EnterBattleSelfNew` 重跑才進去。
- 新事實：失敗的三次點擊（account1 23:48:09／:22／:34，account2 23:50:51／23:51:03／:15）期間畫面一直是**載好的首頁**、首頁圖示仍反白，沒有換頁；樣板 `1778119210457.png` 在截圖上比對到的就是對戰分頁圖示（score 0.97–0.99）。是點對位置但遊戲沒換頁，不是分頁轉圈。第 4～5 次點擊後才進去。
- 今天排程輪（16:50–19:19）：`run Enter_battle` 13 次、第一輪沒進去靠重跑救回 8 次、`Enter_battle fail` 5 次。
- 下一步（我的）：把排程輪逐次失敗截圖 `pvp_s1_ready_wa` 依帳號分成「沒換頁」與「分頁轉圈」兩類；「沒換頁」佔多數就針對點擊沒生效另建 XxxNew 單跑。
- 單跑截圖封存：`<NAS-SMB>\OldData\game-fix\pokecard\2026-12-08\singlerun\screenshots\`

## 2026-12-09 00:00 排程輪逐次失敗分類（12-08 16:50–19:19，`pvp_s1_ready_wa` 35 張）
- 25 張：account1 在私人對戰房等人、account2 停在首頁沒換到對戰分頁（首頁已載好 20 張、首頁載入中 5 張）。
- 6 張：已在對戰分頁、內容還沒出來（4 張兩帳號都在對戰分頁、2 張只有 account1）。
- 4 張：175916–175941（account1 首頁載入中、account2 重複登入框）3 張、191707（兩窗狀態不同、無法判定操作哪窗）1 張。
- 主因是「點了分頁沒換」，不是分頁轉圈。做對照實驗（一般點擊 vs 按住 0.3 秒），副本 `PokeCardTapExp.sikuli`。
## 2026-12-09 00:02–00:19 對照實驗結果（一般點擊 vs 按住 0.3 秒）
- account2（首頁剛出現後交替點對戰分頁圖示）：第 1 下按住 0s 沒換、第 2 下一般 7s 沒換、第 3 下按住 14s 沒換、第 4 下一般 21s 換頁（約 1 秒內偵測到）。
- account1 沒取得樣本（被 Google Play 分頁蓋住，另記 [窄版分頁](todo-googleplay-signin-tab-narrow-20261209.md)）。
- 單一樣本的讀法：按住沒有幫助；比較像首頁出現後約 20 秒內遊戲不收輸入。依據不足，沒改程式碼。
- 下一步（我的）：下一次 `/game-fix` 單跑同一量法再取樣本（兩帳號、各量「首頁出現到第一次換頁成功」秒數），樣本一致才改 `Enter_battle` 的進場時機。
- 實驗副本與截圖：`<NAS-SMB>\OldData\game-fix\pokecard\2026-12-08\tapexp\`

## 2026-12-12 `/game-log-review pokecard`（審 12-11 遊戲日；唯讀）

逐行數 detail log 的 `Enter_battle fail`，再看同一帳號下一次偵測到的畫面（「keep page 之後」＝該行前 60 行內有 `EnterRecoverNew: battle tab selected, keep page`）：

| 遊戲日 | fail | keep page 之後 | 其中下一次偵測到私人房（`Join_room`） |
|---|---|---|---|
| 12-08 | 5 | 0 | 0 |
| 12-09 | 12 | 10 | 8 |
| 12-10 | 10 | 8 | 6 |
| 12-11 | 6 | 6 | 6 |

12-11 六次放棄時的截圖（`*EBGiveU`）：
- 4 次兩個視窗都是空白、只有下方導覽列（010806、011433、012326、012809）。之後該帳號沒有任何操作，下一次輪到時就偵測到私人房（相隔 6、8、9、100 秒）。
- 2 次放棄當下兩個視窗已經在私人房（010951、012945）。

事實整理：keep page 之後載出來的是私人房，而 `EnterBattleSelfNew` 的等待迴圈只認「對戰分頁首頁（`pvp_s1_ready_wanfa`）」和「未選取的導覽圖示」，私人房出現也不會離開等待。
不知道的：90 秒內私人房是第幾秒出現的；空白為何這麼久；`EnterRecoverNew` 讓整輪時間變長或變短。

構想（給 `/game-fix pokecard`，未實作）：`EnterBattleSelfNew` 的等待迴圈加認私人房畫面（沿用 `Join_room` 步驟現有的判斷圖），一出現就離開等待，交給下一輪 `detect_stage` 接手（不能回 `True`，否則 `run_flow` 會接著跑 `Enter_PVP`）。依據：使用者「重點在於讓他流程要做對／而不是在事後補救」。效益上限約 6 次 × 93 秒 ≈ 9 分（12-11，估算），實際省多少未知。

## 2026-12-14 review：12-12～12-14
| 遊戲日 | fail | keep page 之後 | 下一步偵測到私人房 | 下一步 `unknown stage` |
|---|---|---|---|---|
| 12-12 | 9 | 9 | 6 | 3 |
| 12-13 | 9 | 9 | 5 | 4 |
| 12-14 | 8 | 8 | 5 | 3 |

12-12 節的構想（等待迴圈加認私人房）維持，未實作。

## 2026-12-15 `/game-fix --all pokecard`：等待迴圈認私人房（已改 `PokeCard.py`，未實跑）

- 改動：`EnterBattleSelfNew` 等待迴圈多看 `pvp_private_room_header.png`（`Join_room` 步驟現用的判斷圖），命中就記 log `EnterBattleSelfNew: private room shown, stop waiting`、回 `False`；下一輪由 `detect_stage` 認到 `Join_room` 後進 `battle_self_ready`（本節 `PersonalEnterSelfPVP` 回傳不改）。
- 出處：使用者「重點在於讓他流程要做對／而不是在事後補救」。90 秒上限沿用原值。
- 規則 18：`EnterBattleSelfNew` 是 `PersonalEnterSelfPVP` 既有 state flow 裡單一頁面的等待步驟，不再拆。
- 兩邊證據（離線）：`181022_account2EBGiveU.png` 右窗在房內，樣板 0.992 命中；同一張左窗還在載入，不命中。
- live 確認事件：log 有 `private room shown, stop waiting`，之後該帳號下一輪 `detect Join_room` → `battle_self_ready`。
- 快照：`D:\GameKnownGood\PokeCard\2026-12-15_0029\`。
## simply-check 紀錄（2026-12-15）

- simply-1-B | no | evidence: PokeCard.py:743-746、1089-1090、1173；libs\common.py:739-775；agent\PROJECT.md §10；requirements-raw.md:156-157 | deviation: `PersonalEnterSelfPVP` 的 `or room_ready()` 可直接刪（下一輪 detect_stage 認到 Join_room 就回 True，只晚一輪），且它讓任何步驟失敗只要在房內就算成功。
- 2026-12-15 已處理：`or room_ready()` 已刪，`PersonalEnterSelfPVP` 回傳同快照。

## 2026-12-15 晉升收尾（舊版移除、新函式正名，已改 PokeCard.py，未實跑）

- simply-1（晉升收尾：EnterRecover、friend_click 列尾偵測）| no | deviation: `_process_friend_queue` 的 500 秒門檻與 loop_start_time 計時 log 沒有出處
- 2026-12-15 已修：刪掉該 3 行（loop_start_time、> 500、chunk long duration log）

## 2026-12-15 單跑（私人房停等）

- 兩帳號都看到確認事件：`PokeCard_2026-12-14_Log.txt` 01:04:20、01:07:56 `EnterBattleSelfNew: private room shown, stop waiting`，回傳 False，畫面停在私人房。
- 兩帳號離房、收禮物盒、`ExitAPP` 正常（01:10:59 `SINGLERUN done`）。
- 尚缺：排程輪中該帳號下一圈 `detect Join_room` → `battle_self_ready`。

## 2026-12-15 單跑看到：按對戰分頁鈕沒換頁

- 01:24:29 `Enter_battle` 按 `1778119210457.png`（S 0.8）後重按 2 次，`pvp_s1_ready_wanfa.png` 三次都沒出現，回 False；`012440`／`012452`／`012503` 截圖停在首頁。
- 離線比對 `012440`、`012503`：樣板落在兩帳號首頁的對戰鈕上（account1 0.984、account2 0.996），認到的是正確圖示。
- `Enter_battle: step2 re-click` 在 10-30 起的排程 log 每天 1～32 次。原因未查明。
- 截圖封存 `<NAS-SMB>\OldData\game-fix\pokecard\2026-12-15\SingleRun_promo_shots`。

## 2026-12-15 `EnterRecover` 最後版單跑

- 03:53:50 `account1 Enter_battle = 1` → `EnterRecover: battle tab selected, keep page`、回 True；`035351_account1SRBattl.png` 停在對戰頁。兩帳號 `ExitAPP` 後放鎖。

## 2026-12-17 `/game-log-review pokecard`（審 12-16、12-17；唯讀，沒改程式、沒跑腳本）

### 事實（主 log `PokeCard_2026-12-16_Log.txt`、`PokeCard_2026-12-17_Log.txt`）
- `Enter_battle FAIL`（大寫，`PersonalEnterLimitNew`）：12-16 共 6 次、12-17 共 41 次（15 時 3、16 時 37、17 時 1）；12-12～12-14 的 selfPVP 小寫 fail 為 9／9／8（另一個標籤，不和本列相加）。
- 12-17 的 limit 段：`RunPoolNew START target=limit` 15:55:35 → `COMPLETE` 17:02:24，約 67 分。同段內 16:45:51 `find_games TIMEOUT: expected 2 but got 1` → `Reboot.bat`（16:46:01→16:51:25，約 5.5 分）→ EnterGame 重開 16:52:24→16:57:26（`OPEN 305s`）。12-16 同段 21:25:25→21:35:14 約 10 分、6 次 FAIL。
- 結局：兩帳號最後都是 `no limit event -> skip (STATUS_EXIT)`（account2 16:38:16、account1 17:01:42）。也就是 12-17 這 67 分是在「確認今天沒有限時活動」，兩帳號各只需進到個人頁一次。
- 每一圈的 log 序列相同：`account N enter` → +13～14 秒 `step2 re-click 1` → +17 秒 `Enter_battle FAIL -> BackTitle` → +33 秒 `BackTitle diag: home verify=1` → 換另一帳號。整圈約 65～70 秒，兩帳號交替。12-17 `step2 re-click 1` 51 次、`re-click 2` 8 次、`ready appeared before give-up` 2 次、`Enter_battle OK` 2 次。
- 兩次成功都是「慢，不是不會成功」：16:37:30 進場 → 16:37:59 `ready appeared before give-up`（29 秒）→ 16:38:10 OK；17:00:43 進場 → 17:01:26 同事件（43 秒；有 `re-click 1`、`re-click 2`）→ 17:01:36 OK。第一次點導覽圖示到對戰選單出現約 29～43 秒；失敗那些圈放棄點約在 30 秒內。
- 截圖 `Detail\155747_account2EBStuck.png`（15:57:47，放棄當下）：account2 已在對戰頁，「玩法」「與他人對戰」「單人對戰」都已畫出（兩個對戰鈕有紅色「!」）；`155730_pvp_s1_ready_wa.png`（15:57:31）同一視窗還在轉圈、按鈕未出。account1（左）在首頁。EBStuck 共 41 張（15:57:48–17:00:03），其餘 40 張沒逐張打開。
- 重開機前後對比：重開機（16:51）後只剩 1 次 FAIL（17:00:03），之前 16 時 37 次。重開機前遠端機負載或遊戲狀態為何拖慢載入：沒有證據。
- 其他 `PokeCard start`：12-16 19:07:43（第二個 `daily_reward NOT done`，距 18:50:11 的第一個只 17 分；18:50:11 log 與 19:07:43 之間有 `Enter_battle step2 re-click`／`EnterBattleSelfNew: nav icon appeared after 42s`）、12-16 22:55:42 與 12-17 17:53:04（皆 `RunPoolNew START target=random win_target=20`，是每日完成後的 random 池，不是異常）。19:07:43 為何重啟：未查（本次沒開 18:50–19:07 那段 log 與排程器紀錄）。12-16 檔案最後修改 12-17 04:00:15（`BattleRepeat wheel target`，random 池在打）。

### 不能說
- 不能說成因是遠端機負載、網路或遊戲伺服器；不能說 41 次都同一型（只看了 2 張截圖＋整體序列）。
- 不能說放棄點太早「就是」主因：有兩次成功落在 29、43 秒，但沒有逐圈量「從點擊到選單出現」的秒數，失敗圈的選單其實何時出現不知道。
- 不能說 P1 分支（`ready appeared before give-up`）有害或無效：它在這兩天各出現 1、2 次，都接著 OK。
- 不能說 12-16 與 12-17 差異來自程式：兩天程式碼同版。

### 構想（給 `/game-fix pokecard`；未實作、未跑 simply-check 子代理，進 `/game-fix` 步驟 3 時補）
- 方向：`PersonalEnterLimitNew` 的進場，沿用 12-05 已被使用者 AskUserQuestion 採用、live 已確認的「同一段等待裡同時看對戰選單與導覽圖示」做法（`EnterBattleSelfNew`，`PokeCard.py:732`），而不是點兩次就走 `BackTitle` 回首頁重來。依據：使用者 2026-11-18「重點在於讓他流程要做對／而不是在事後補救」與 2026-12-08 `EnterRecover` 同一精神（選單載入中就留在原頁等）。
- 預期效果上限：12-17 的 limit 段 67 分壓回 12-16 的約 10 分；實際省多少未知，要 live 看。
- 要先決定的事（`/game-fix` 開頭問）：等待上限沿用 `EnterBattleSelfNew` 的 90 秒，還是照 規則 10 只做「逾時→復原再試」。

### 待裁示
- 無（本次只記錄）。
