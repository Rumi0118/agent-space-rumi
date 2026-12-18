# TODO — `BattleReturn timeout BackTitle` 在 `battle_end` 第一個 tick 就觸發（status_time 沿用舊值），11-07～11-23 共 11 次（2026-11-24 新開）

> 一個症狀一個 item。與 [runpool-limit-battle-end-stall](todo-runpool-limit-battle-end-stall-after-energy-out-20261106.md)、[surrender-battle-end-stall-13min](todo-selfpvp-surrender-battle-end-stall-13min.md) 的「battle_end 空轉」是**不同的 log 訊號**；同樣出現在 battle_end 不代表同因。

## 目標對應
維護 PokeCard 點擊腳本、追蹤 log 的 fail／異常，直到兩個帳號的每日任務都收完 → 贏一場後帳號被送回 HOME 走 `BackTitle`，多花時間，且可能把剛贏的結果頁當成「卡住」處理。

## 事實（2026-11-24，/game-fix --all pokecard 重新判定舊 item 時查到）
- 原始碼：`BattleReturn(acc)`（`PokeCard.py:594`）用 `time.time() - acc["status_time"] > Battle_Return_TIMEOUT`（15 分，`:132`）判逾時，逾時就 `acc["status"] = STATUS_HOME` 並寫 `BattleReturn timeout BackTitle`。`handle_battle` 判到勝負後 `acc["status"] = STATUS_BATTLE_END`（約 `:1520`）**沒有重設 `status_time`**；`handle_battle_end`（`:1522`）也只在 `BattleReturn` 回 True 之後才重設。所以 `battle_end` 的逾時是從更早某個狀態的 `status_time` 算起，不是從進入 `battle_end` 算起。
- log：11-07～11-23 這 17 天裡 11 天出現，共 11 次（11-07／08／09／13／16／18／19／21 各 1，11-11／11-20／11-23 各 2；11-10、11-12、11-14、11-15、11-17、11-22 沒有），最近一次 11-23 22:38:44。
- 4 個樣本（11-20 04:35:03、11-20 02:12:20、11-21 15:35:05、11-23 09:53:40、11-23 22:38:44 共 5 筆已看前後文）都是 **`account N battle end` 剛出現的同一秒** 就寫 timeout，前一秒在 `Battle win`／`BattleResult: win`／`win count`；沒有任何一筆先有 15 分鐘的 `battle end` 空轉。
- 11-23 22:38:44 之後：該帳號 22:38:51 `home` → 22:39:11 `pic_click ... Failed` → 22:39:29 `BackTitle generic: back key (miss x4)` → 22:39:40 `home verify=0` → 22:39:46 `home`，即剛贏完就走一次 `BackTitle`，約 1 分鐘。09:53:40 那筆之後 `home` ↔ `battle end` 交替約 2 分鐘。
### 不能說
- 不能說成因是「舊 `status_time` 超過 15 分鐘」：這是讀原始碼的推論，沒有在出事當下印過 `status_time` 的值；上面事實只證明「timeout 與 `battle_end` 第一個 tick 同秒」。
- 不能說造成勝場沒算到：`win count` 在 `battle_end` 之前就寫了。
- 不能說跟 [runpool-limit-battle-end-stall](todo-runpool-limit-battle-end-stall-after-energy-out-20261106.md) 同因：該項是體力用完後停在 `battle_end` 的空轉。
- 不能說「已修復」：沒有任何修改。
## 候選修法（未動手，走 `/game-fix`，規則 6 用 `XxxNew`）
- 進入 `STATUS_BATTLE_END` 的那一刻重設 `acc["status_time"]`（與同檔其他狀態轉換如 `:1530`、`:1574`、`:1582` 的既有寫法一致）。**不新增任何時間或次數門檻**，`Battle_Return_TIMEOUT` 沿用原值。
- 驗證條件（規則 7）：最後交付版 live 跑到自然出現 `battle_end` 之後，log 沒有「與 `battle end` 同秒的 `BattleReturn timeout`」，且該帳號直接 `Finish -> win count`。

## 2026-11-24 進度（/game-fix --all pokecard）
- 步驟 0：known-good 快照 `2026-11-24_0912`（今天改動前）已存在。
- 已新增 `handle_battle_new(account_name, acc)`（`PokeCard.py`，`handle_battle_end` 上方）：呼叫舊 `handle_battle`，若狀態轉為 `STATUS_BATTLE_END` 就 `acc["status_time"] = time.time()`。**沒有新增任何時間或次數門檻**。舊 `handle_battle` 保留，**尚未接進 `STATUS_HANDLER`**（規則 6：實跑成功後才接）。
- 編譯（SikuliX Jython `CompileChk`）COMPILE OK；dup-check 無新增重複（既有 14／15 筆是別處的）。
- **待做**：live 單跑一場對戰走到 `battle_end`，確認 log 沒有與 `battle end` 同秒的 `BattleReturn timeout`、且 `Finish -> win count`；成功後接進 `STATUS_HANDLER[STATUS_BATTLE]`、再單跑最後那一版（規則 7）。**狀態：未驗證，不能說已修復。**

## 2026-11-24 13:39–14:00 單跑結果與接入（事實）
- 單跑 `RunPoolNew(target="random", win_target=1)`（暫時加在主流程，已拿掉）：兩帳號 13:52 起 `battle`、13:59:54 前持續 `battle` 輪詢，**14:00:06 `Battle win` → 14:00:07 `win count 1/1` → 14:00:09 `DayChanged … force ExitAPP and end script`**，14:00:14 `ExitAPP finish`、鎖已刪、java 已結束。換日在 `battle_end` 之前結束單跑，**這次沒走到 `battle_end`，所以沒有取得確認事件**。
- 同時看到：這一場從 13:52 開打到 14:00 只有約 8 分鐘（舊 `status_time` 到勝利不到 15 分鐘），舊程式本來也不會觸發 timeout；要區分新舊，必須是**對戰超過 15 分鐘才勝利**的自然場次，無法用單跑安排。
- 已接入：`STATUS_HANDLER[STATUS_BATTLE] = handle_battle_new`（`handle_battle` 保留）。接入版編譯 COMPILE OK，單跑期間 `battle` 狀態輪詢正常、無 Exception。測試用 `#TMP-BN` 三行已移除（grep 0 筆）、重新編譯 OK。
- 狀態：**待觀察，不能說已修復**。確認事件＝某天出現 `Battle win`／`BattleResult: win` 後 `battle end` 的同時**沒有** `BattleReturn timeout`，且對戰時間超過 15 分鐘（對照 `battle` 起始時間）。已登記晉升追蹤（STATE.md，計數 0）。

## 2026-12-05 /game-fix --all pokecard（晉升樣本查核）

- 掃 `PokeCard_2026-11-24`～`12-04` 主 log：各帳號從第一個 `battle` tick 到第一個 `battle end` 的秒數。超過 900 秒只有 1 場（11-28），整段期間 `BattleReturn timeout` 0 筆。
- 該場（`PokeCard_2026-11-28_Log.txt`，account2）：`account2 battle` 10:20:08 起持續在 battle 狀態 → `Battle win` 10:34:27 → `account2 battle end` 10:35:15（907 秒）→ `account2 Finish -> win count: 5/20` 10:35:45。
- 意義：舊 `handle_battle` 沿用開戰時的 `status_time`，這個長度在 `battle end` 第一個 tick 會超過 15 分鐘門檻；實際沒有出現 timeout。這是交付版的第一個自然確認事件。
- 不能說：只有 1 場樣本，晉升條件（連續 5 個排程日）未達。晉升追蹤計數記 1。
