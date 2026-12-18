# TODO — 2026-11-03 RunPool(limit,50)：16:34 起每一圈都 `RED LIGHT - FLOW failed`，0 勝（account2 視窗沒關、雙開變慢）

> 與 [done-limit-review-layout-20261030.md](done-limit-review-layout-20261030.md)（回顧版版面／選隊）、[todo-run-20261101-runpool-limit-review-enterbattle-fail-after-each-battle.md](todo-run-20261101-runpool-limit-review-enterbattle-fail-after-each-battle.md)（每場後 `Enter_battle FAIL`）分開記錄；本項是 11-03 才出現的「進得了清單、點牌組鈕後進不了準備畫面」。證據截圖在 [evidence-runpool-limit-redlight-20261103/](evidence-runpool-limit-redlight-20261103/)。

## 事實（`PokeCard_2026-11-03_Log.txt`，run 14:21:57 起，RunPool(limit,50) 16:34:32 START，account1）
- **最後正常推進點**：16:36:46 `Enter_personal OK` → 16:36:47 `FLOW start` → 16:37:02–16:37:21 `BattleRepeat wheel target`×4 → 16:37:25 `WheelToTarget list end without target` → `LimitPickReviewDeck: review layout -> click deck pill`。之後 90 秒（`PokeCard.py:702` `region.exists("1778060092404.png", 90)`）沒等到自動 OFF 樣板 → 16:38:56 `RED LIGHT - FLOW failed`。此後每圈重複。
- 截至 17:47：`FLOW start` 16 次、`RED LIGHT` 15 次、`WheelToTarget finish` 0、`win count` 0、`BattleResult` 0、`GREEN LIGHT` 0；`Enter_battle FAIL` 32 次（每圈 RED LIGHT 後固定 3 次，約 20 秒一次，`home verify=0`）。一圈約 5 分鐘，整段 16:34→17:47 約 73 分鐘 0 場戰鬥。
- 畫面證據（本機當場擷取，非腳本截圖）：17:45:52 點牌組鈕後 27 秒（17:46:19）與 78 秒（17:47:10），account1 視窗都仍是「復刻PROMO掉落活動2026」清單頁、牌組鈕在左下，**沒有進入準備畫面**；account2 視窗（右）整段都開著、停在首頁。腳本截圖 `165008_BackTitle_timeo.png`（RED LIGHT 後）同為清單頁。
- 同一函式前例：11-02 17:06–17:41 account2 同路徑 4／4 `GREEN LIGHT`，牌組鈕點擊到出現自動 OFF 約 66–81 秒；11-02 16:58:48 account1 在 RunPool 開始 6 分 26 秒即 `GREEN LIGHT`。11-03 12:40 單獨跑 `RunPool(limit,1)`（只啟動 account1）：12:45:07 點牌組鈕、12:46:23 起選隊、12:46:43 `WheelToTarget finish`。
- 本輪 selfPVP 尾端：account2 `mail_receive timeout -> STATUS_EXIT`（16:23:50）、`RunSelfPVP: secondary phase timed out for ['account2'] -> daily_reward NOT locked`（16:28:59）；11-02 同階段兩帳號正常 exit。`Reboot.bat`（16:29:02→16:34:29）之後 account2 視窗仍在畫面上。
- **使用者 2026-11-03 17:4x 口述**：「問題出在 account 2 沒有把視窗關閉；雙開反應慢進不去；雙開相容性還沒修好」。

## 不能說
- 「account2 視窗沒關」是使用者的判斷，log 沒有直接印出該視窗是否被關；本項只佐證了「右側視窗整段開著」與「點牌組鈕後畫面沒換」。
- 不能說牌組鈕「沒點到」還是「點了但載入超過 90 秒」——沒有點擊當下與等待期間的腳本截圖（`LimitPickReviewDeck` 內無 `CapturePic`）；上述兩張是 17:46–17:47 擷取，只涵蓋點後 78 秒內。
- 不能說這與 11-02 的 `Enter_battle FAIL`（每場後）有因果關係；也不能說與 11-03 14:02–14:15 的 log 空白有關。
- 不稱「已修復」。

## 待裁示（本次 review 未詢問、未動手）
1. 進 RunPool 前（或 account2 `STATUS_EXIT`／secondary timeout 之後）要不要確認 account2 視窗已關；目前看到的是 `exit` 狀態與視窗仍開著不一致，要先回 `RunSelfPVP`／`ExitAPP` 原始碼確認「exit」是否包含關視窗。
2. 連續 `RED LIGHT` 達 N 次時是否結束本輪（避免空轉到體力或時間耗盡）——這是新增結束條件，與使用者「最小幅度、不要多加 fallback」的偏好衝突，需先裁示。
3. 是否在 `LimitPickReviewDeck` 暫加 `#DBG` 截圖（點擊前、等待 30/60/90 秒）取得畫面證據；依 `sikulix-maintain-checklist` 群組 3，不先把 90 秒改長。

## 2026-11-03 18:00 實測：點牌組 pill 後準備畫面等待時間（使用者裁示：取消 90 秒、量實際耗時、上限先設 180 秒）

事實：
- 使用者指示停掉 RunPool 並量測；LimitPickReviewDeck 暫改為等 900 秒並記 prepare wait {N}s。單跑 RunPool(limit, win_target=1) 只跑 account1，account2 視窗維持原狀（雙開狀態）。
- log：17:58:10 LimitPickReviewDeck: review layout -> click deck pill；18:00:25 LimitPickReviewDeck: prepare wait 133s found=1。準備畫面 133 秒後出現，原上限 90 秒不足。
- 之後 18:03:42 PersonalEnterLimit: GREEN LIGHT - FLOW complete、18:03:45 BattleResult battle start、18:14:48 BattleResult: win、18:15:36 WIN TARGET REACHED 1/1。
- 使用者裁示後，程式碼改為上限 180 秒（PokeCard.py LimitPickReviewDeck 末行），註解標 11-03 實測 133s。已停掉測試 java（pid 13184、5144），用 stop-java-with-lock.ps1 釋放鎖。

不能說：
- 只有一次量測（133 秒），不知道分布；不能說 180 秒一定夠。
- 不能說 133 秒是雙開造成的（單開的對照量測沒做）；使用者的歸因仍是使用者歸因。
- 不稱「已修復」：180 秒是否讓 11-03 的 RED LIGHT 迴圈消失，要正式排程跑到 limit 才知道。

待裁示：
1. 180 秒 vs 133 秒的餘裕（不到 1.4 倍）；日後 RED LIGHT 若仍出現，需再量測或加截圖。
2. 原 3 項待裁示未動。

## 2026-11-03 18:34–19:51 雙開實測（兩帳號同時 enable、同一個 Game_run 交錯，target=limit、win_target=1）

事實：
- 18:26 先誤跑成 RunPool（一次一個帳號，非雙開），約 30 秒後停掉，不計入結果。
- 雙開測試 18:33:56 TMP dual limit START。啟動過程：18:34:27 啟 account1 → 18:36:26 啟 account2 → 18:48:33 EnterGame retry missing: ['account2'] → 18:55:39 EnterGame fail（約 21 分鐘兩個視窗沒到齊）→ 18:56:14 / 18:58:13 重啟 → 19:01:13 EnterGame OPEN 302s。
- 準備畫面等待（上限 180 秒，兩次都在上限內出現）：19:06:02 prepare wait 140s found=1（19:03:40 pill 起；19:09:21 GREEN LIGHT）；19:13:20 prepare wait 104s found=1（19:11:34 pill 起；19:13:21 GREEN LIGHT）。兩次分屬哪個帳號 log 沒標，未判定。
- 贏場：19:18:12 win count 1/1、19:18:59 account1 WIN TARGET REACHED；19:23:05 win、19:27:52 account2 WIN TARGET REACHED。兩帳號都沒出現 RED LIGHT。
- 達標後腳本仍繼續 friend_click / daily_get（win_target 達成不會結束 Game_run）；19:50 停掉測試 java（stop-java-with-lock.ps1）。
- 測試前後三次量測：單開 133 秒；雙開 140 秒、104 秒。均 < 180 秒。

不能說：
- 樣本只有 3 個，不能說 180 秒一定夠；不能說雙開比單開慢（104～140 與 133 同量級）。
- 雙開「進入遊戲」本身很慢（EnterGame fail、約 21 分鐘才到齊）是事實，但與 11-03 16:37 起的 RED LIGHT 迴圈（當時視窗是 RunSelfPVP 後 account2 留著）是否同一機制，沒有證據。
- 不稱「已修復」：正式排程尚未跑到 limit。

待裁示：
1. 雙開 EnterGame 到齊時間（302 秒～21 分鐘）是否要另開 item 處理。
2. 收尾：測試 java 停掉後 Nikke 先拿到鎖，ExitAPP 單跑排隊中，遊戲視窗暫時留在遠端，待 Nikke 放鎖後由該單跑關閉（見 PROCESS_LOG）。
## 2026-11-03 20:05 收取（mail_receive）又失敗、之後 limit 跑完仍進 friend_click（game-log-review）

使用者問：「今天收取又失敗了嗎／怎麼又要跑 friend click」。查 `PokeCard_2026-11-03_Log.txt` ＋ `PokeCard.py`（`handle_enter` 1249–1271、`handle_daily_reward`／`handle_mail_receive` 1387–1416、`mail_receive` 1164）。

### 事實

- 正式排程 run（14:21:57 起，`MAIN: daily_reward NOT done -> RunSelfPVP(5) then RunPool(limit,50)`）：
  - 14:27:04 `EnterGame OPEN 278s`；account2 15:25:43、account1 15:29:59 達 `WIN TARGET REACHED 5/5`。
  - 兩帳號之後都走 friend_click（15:30:10 起，兩帳號交替各約 1～3 分鐘一次），到 16:01:54 才轉 daily_get：friend_click 階段約 31 分鐘。
  - daily_get 16:01:54～16:10:52 done；daily_reward（DRv2）account2 16:04:48～16:09:28（`total_claims=5 final_ok=True`），account1 16:11:19 起。
- **收取（mail_receive）account2 失敗**：16:10:04 進 `mail_receive`，16:23:50 `account2 mail_receive timeout -> STATUS_EXIT`（14 分鐘，`SECONDARY_TIMEOUT`），同時截 `162350_account2MRStuck.png`。
  - 該張截圖：兩個 MuMu 視窗都在主畫面（首頁卡包／得卡挑戰），沒有信箱面板、沒有彈窗、沒有錯誤畫面。
  - 16:10:04～16:23 這段 log 只有每約 25 秒一次的 `Status: mail_receive` ＋ `unknown stage`（16:10～16:23 共 24 筆 `unknown stage`），沒有 `detect OpenMailPanel`／`detect ClaimAllMail`。
- account1 的 mail_receive 也很慢：16:15:52 進入，16:27:53 才第一次出現 `detect OpenMailPanel`，16:28:31 `mail_receive get card`，16:28:57 `detect ClaimAllMail`，16:28:59 `account1 exit`；約 13 分鐘，離 14 分鐘上限不到 1.5 分鐘。account1 為何前 12 分鐘一直 `unknown stage` 後來才找到信箱面板，log／截圖都沒有直接答案。
- 16:28:59 `RunSelfPVP COMPLETE`；`RunSelfPVP: secondary phase timed out for ['account2'] -> daily_reward NOT locked`（原始碼：只要任一帳號 `secondary_timeout` 就不鎖 `daily_reward`）。
- friend_click 觸發條件（原始碼 `handle_enter` win-target 分支）：`acc["win_count"] >= acc["win_target"]` 時，若 `common.CheckDailyFinish('daily_reward','exists')` 為否 → `STATUS_FRIEND_CLICK`，其後 friend_click → daily_get → daily_reward → mail_receive。也就是「達標＝進 friend_click」不看 target 是 self_pvp 還是 limit，只看 `daily_reward` 今天有沒有鎖。
- 因為 16:28:59 沒鎖，之後我的 limit 實測（win_target=1，18:15:36 起單開；18:34 起雙開）一達標就依上面分支進 friend_click：log 18:18:07、18:19:11 `Status: friend_click`、`detect ProcessFriendQueue`（18:19 的 friend_click 發生在雙開實測，最後於 19:50 我手動停）。這是 `daily_reward` 沒鎖的後果，不是新加的程式碼。
- 今天 `Detail\PokeCard_daily_reward_2026-11-03_Log.txt` 不存在（log 內 15:25:43、15:29:59、14:15:29 都有 `not exists`）。

### 不能說

- 不能說 mail_receive 慢／卡的原因：log 在 `unknown stage` 期間沒有任何偵測事件；截圖只顯示主畫面。是 `OpenMailPanel` 的第一步 `pic_click(1778643797854.png …)` 沒命中、還是信箱圖示被雙開視窗位置影響，沒有證據。
- 不能說這次失敗跟 limit 測試的 90→180 秒修改、或雙開 EnterGame 慢有關（時間上 mail_receive 是 16:10～16:28，早於所有測試）。
- 不能說「昨天以前也都這樣」：本次只讀了今天 log，沒對照昨天的 `mail_receive` 紀錄。
- 不能說 friend_click 是 bug：它是現行 `handle_enter` 的設計路徑（見事實）。

### 待裁示

- 要不要看 `mail_receive` 為何會連續 `unknown stage`（要先決定：是否在該函式加 `#DBG` 截圖，或用 FLOW 偵測圖逐步核對）。
- `daily_reward` 沒鎖時，limit 達標後是否仍該走 friend_click（現況：是；若要改成「只有 self_pvp 才走」是行為變更，要使用者裁示）。
- mail_receive 超時後 `daily_reward` 不鎖，會讓下一次 run 重跑 `RunSelfPVP(5)`（含 friend_click／daily_get／daily_reward）；是否要把「daily_reward 完成但 mail_receive 超時」拆開記錄，由使用者決定。
- 昨天以前的 mail_receive 結果是否要補查。
## 2026-11-03 21:40 收尾：ExitAPP 單跑排隊被 Stop 殺掉、遊戲視窗未由我關閉

### 事實

- 19:50 我手動停掉雙開實測後，19:51:38 啟動 `PokeCard.sikuli`（臨時切換只呼叫 `ExitAPP(accounts["account1"])`，目的：關 MuMu、釋放鎖）。
- `PokeCard_2026-11-03_Log.txt` 在 19:51:38 `PokeCard start`、`RemoteRun_lock.txt wait.` 後，只有每分鐘一行 `Semaphore detected, waiting for it to be released...`，一路到 21:37:45。**沒有** `Semaphore released`、`ExitAPP start`、`ExitAPP finish`。
- 這段期間持鎖者不是 PokeCard：`Nikke_2026-11-03_Log.txt` 最後修改 19:54:16；`game-scheduler_2026-11-03_Log.txt` 21:37:01 連續警告 `Nikke／Ankulua／GF2 screen unchanged for 20 ticks (~100min), possible freeze`；GF2、Ankulua 的 log 同時段也都在 `Semaphore detected` 等待。
- 21:38:33 scheduler log：`Stop-GameScripts: killed 11 process(es), semaphore cleared`（使用者按 Stop，並口述「我把它強制關掉了」）。我那個排隊中的 PokeCard 單跑一起被殺，背景工作 exit=0 但沒有執行 ExitAPP。
- 21:38 之後查到：`RemoteRun_lock.txt` 不存在、沒有任何 java 行程、`PokeCard.py` 內 `#TMP`／`#DBG` 為 0、主流程切換已還原為原樣。
- 遠端機 MuMu 視窗是否仍開著：**未驗證**。最後一次有畫面證據是 16:23 的 `162350_account2MRStuck.png`；19:50 停測時視窗是開的，之後沒有任何關閉動作的 log。
- 這次排隊約 106 分鐘（19:51→21:38）沒有任何進展，我沒有在中途去看 scheduler log 的凍結警告，也沒有處理持鎖者。

### 不能說

- 不能說 MuMu 現在開或關：沒有畫面證據。
- 不能說 Nikke／Ankulua／GF2 卡住的原因：只有 scheduler 的「畫面 20 tick 未變」警告與 log 停在等待，沒讀它們的內容，也不是本 item 的症狀。
- 不能說 `ExitAPP` 單跑的行為是否正常：它從未執行到。

### 待裁示

- 遠端機若仍有 MuMu 視窗，是否由使用者手動關，或另行單跑 `ExitAPP`（找不到圖示會觸發 `RebootRemote`，且 scheduler 每 5 分鐘會重新拉起其他腳本，要先看鎖）。
- 之後單跑測試若鎖被別人持有，是否改成「先查持鎖者與 scheduler 凍結警告，再決定要不要排隊」，不無限等待。
- Nikke／Ankulua／GF2 在 19:54 前後凍結約 100 分鐘，是否另開 item（不屬本 item）。
## 裁示結果(2026-11-10,/game-fix --all pokecard)
- 使用者選「合併成一件來查 (Recommended)」→ 本項併入統一追蹤項 [todo-enterbattle-fail-family-merged-20261110.md](todo-enterbattle-fail-family-merged-20261110.md);本項保留作證據,`待裁示` 標為已裁示(統一在合併項處理),不再各自追加待裁示。

## 2026-12-05 `/game-fix --all pokecard`
- 本項是證據紀錄，狀態追蹤在 [todo-enterbattle-fail-family-merged-20261110.md](todo-enterbattle-fail-family-merged-20261110.md)（11-10 裁示合併）。
- 本輪合併項有動到的是 selfPVP 進場（`EnterBattleSelfNew`，12-05 接入）；本項記的症狀不在那次改動裡。
- 現況（主 log，11-01 起）：限定戰 `PersonalEnterLimit: Enter_battle FAIL` 最後一次 11-21，`RED LIGHT` 最後一次 11-21。
