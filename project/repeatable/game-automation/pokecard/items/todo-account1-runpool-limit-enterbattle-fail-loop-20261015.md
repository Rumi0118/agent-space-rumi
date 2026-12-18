# account1 在 `RunPool(limit,50)` 連續 1 小時 50 分進不了限定戰（2026-10-15 16:42–18:32，之後 log 靜默到 19:51）

> 純事實記錄，無因果結論。與既有 [todo-enterbattle-fail-backtitle-loop.md](todo-enterbattle-fail-backtitle-loop.md)（對戰分頁子案例，已結案）、[todo-enterbattle-home-screen-target-not-found.md](todo-enterbattle-home-screen-target-not-found.md)（HOME 子案例，待查）分開記錄——本件是同一個 run 內持續 1 小時 50 分、0 次成功完成限定戰的樣本，不併入。

## 事實（`PokeCard_2026-10-15_Log.txt` 主 log，14:48 起的 run）

- 14:48:12 `daily_reward NOT done` → `RunSelfPVP(5)` → 16:42:23 `RunSelfPVP COMPLETE`；16:42:27 `RunPool START target=limit win_target=50`、`account1 START`。
- 16:42:27–18:32:06（主 log 該區段 1231 行）計數：`Enter_battle FAIL` 83、`Enter_battle OK` 26、`RED LIGHT - FLOW failed` 25、`GREEN LIGHT` **0**、`ENTER timeout 10min -> STATUS_HOME` 9（16:55:52、17:07:08、17:17:31、17:28:02、17:40:51、17:51:58、18:03:14、18:13:33、18:24:24，間隔約 10–12 分）、`BackTitle ad found` 43、`unknown stage` 10、`CRD gone` 0、`find_games TIMEOUT`／`WhileForceBreak` 0。account2 在此區段沒有任何 tick（RunPool 依序跑，account1 未結束）。
- 失敗形式（取 18:20–18:32 片段）：`Enter_battle OK`／`Enter_personal OK`／`CRD found -> FLOW start` → `WheelToTarget clickCheck fail break` → 約 29 次 `BattleRepeat wheel target`（每約 6 秒一次）→ `WheelToTarget hoverPic fail break` → `PersonalEnterLimit: RED LIGHT - FLOW failed`；另有 `Enter_battle FAIL -> BackTitle` 每 16 秒一輪（18:27:55–18:28:42 三輪）。`18:29:29 WheelToTarget find: P(1789386974332.png) S: 0.7 T: -96,-2`＝該 run 已載入工作副本的 `1789386974332.png` 樣板（`PokeCard.py` 工作副本 WIP 把 `1781452332517.png` 換成它）。
- **主 log 最後一行是 18:32:06 `BattleRepeat wheel target`**，其後無 `RunPool COMPLETE`、無 `GREEN LIGHT complete run`、無鎖刪除行；下一行為 19:51:45 手動 `PokeCard start`（`RemoteRun_lock.txt wait` → `Semaphore released`）。該 run 為何停在 18:32:06（被手動停止、被排程器終止、或當掉）**無證據**；本次未讀 `game-scheduler_2026-10-15_Log.txt`。
- 截圖（本機仍在）：`164741_account1EBStuck.png`（16:47:41）account1 視窗在遊戲首頁（活動橫幅、牌組／兌換處／任務鈕）、account2 視窗在「禮物盒」空頁（「沒有可領取的道具」）；`182841_account1EBStuck.png`（18:28:41）account1 視窗在「對戰」頁（與他人對戰／單人對戰兩張卡）、account2 仍在同一個空「禮物盒」頁。兩張間 account2 畫面沒變。
- 對照：19:51:45 手動重啟 `RunPool(limit,50)` 後，account1 於 20:00:23 第一次 `GREEN LIGHT - FLOW complete`，之後 21:51:43 `WIN TARGET REACHED 99/50`；account2 於 23:19:43 同樣 `99/50`、23:19:47 `RunPool COMPLETE target=limit`。
- `99/50`：`PokeCard.py:446` 在偵測到「體力用盡」樣板（`BattleResult energy use out`）時把 `acc["win_count"]` 設成 99，所以 `WIN TARGET REACHED 99/50` 代表體力用盡，不是贏了 99 場。

## 不能說
- 為何 account1 這 1 小時 50 分進不了、而 19:51 重啟後可以：無證據（兩次之間 `PokeCard.py` 是否改過、19:51 起的 run 載入的是哪一版，本次都沒確認）。
- 16:47 的「首頁」與 18:28 的「對戰頁」是否為同一成因：無證據。
- 18:32:06 之後 log 為何中斷：無證據。

## 待使用者裁示／可做的下一步（未動）
- 這 1 小時 50 分是否為你手動介入前的狀況／你是否在 18:32 後手動停止？
- 若要查：讀 `game-scheduler_2026-10-15_Log.txt` 18:30–19:51；`Enter_battle FAIL` 的圖（`1778119210457.png` 之外）要不要在失敗時多拍一張。需先過 `sikulix-maintain-checklist.md`。

## 2026-10-17 補記
10-17 的 `Enter_battle FAIL` 已用 detail log 拆到步驟層級（步驟① 23／步驟② 19／步驟③ 0，畫面對應與 `BackTitle` 恢復路徑核對），見 [todo-enterbattle-fail-step-classification-20261017.md](todo-enterbattle-fail-step-classification-20261017.md)。10-15 那 1 小時 50 分是否同一型態：無證據（10-15 的 detail log 沒有拆過），兩件事分開記。

## 裁示結果(2026-11-10,/game-fix --all pokecard)
- 使用者選「合併成一件來查 (Recommended)」→ 本項併入統一追蹤項 [todo-enterbattle-fail-family-merged-20261110.md](todo-enterbattle-fail-family-merged-20261110.md);本項保留作證據,`待裁示` 標為已裁示(統一在合併項處理),不再各自追加待裁示。

## 2026-12-05 `/game-fix --all pokecard`
- 本項是證據紀錄，狀態追蹤在 [todo-enterbattle-fail-family-merged-20261110.md](todo-enterbattle-fail-family-merged-20261110.md)（11-10 裁示合併）。
- 本輪合併項有動到的是 selfPVP 進場（`EnterBattleSelfNew`，12-05 接入）；本項記的症狀不在那次改動裡。
- 現況（主 log，11-01 起）：限定戰 `PersonalEnterLimit: Enter_battle FAIL` 最後一次 11-21，`RED LIGHT` 最後一次 11-21。
