# TODO — 10-06 09:38:48 `'NoneType' object has no attribute 'exists'` 腳本終止（重開機後 account1 `friend_click`，單次樣本）

## 現況（純事實）

- 08:33:10 排程第 3 輪啟動（15:33、18:58、08:33）（`daily_reward NOT done`）；09:31:36 account1 `friend_click`→`unknown stage`→`find_games, found =1`（×11）→`find_games TIMEOUT: expected 2 but got 1`（09:32:10）→`BackTitle WhileForceBreak_Reboot #1`→`RunCMD C:\Tools\Reboot.bat`（09:32:12），整台遠端機重開。截圖 `093142_BackTitle_timeo.png`：account1 左窗被放大的「MuMu商店」視窗蓋住（見 [todo-mumu-store-window-covers-account2-startup-reboot.md](todo-mumu-store-window-covers-account2-startup-reboot.md) 補記），account2 在遊戲首頁。
- 09:37:36 `EnterGame Reboot.bat XXXX…`（CRD 重連）後：09:37:38–09:38:13 `ProcessFriendQueue`／`EnterFriendListEntry fail`；09:38:14 account2 `daily_get`；09:38:44 account1 `friend_click` → `check ProcessFriendQueue` → `check EnterOthersCollectionPage` → **09:38:48 `ExceptionException Error: 'NoneType' object has no attribute 'exists'`**，腳本結束（lock deleted）；排程 09:39:40 `PokeCard finished`。
- `BackTitle` 在 Reboot 分支把該帳號 `acc["region"] = None`（程式碼：`acc["region"] = None  # 清掉 region，下一輪走 EnterGame 重啟遊戲`）；`friend_click()` 開頭 `region = acc["region"]` 並在 FLOW 的 `check` lambda 直接呼叫 `region.exists(...)`，沒有 None 防呆。
- 同一天 08:49:51 也有一次同型態重開機（account2 被 MuMu商店 視窗蓋住），之後 08:55:20 account1 `friend_click` 沒有例外、08:57:06 `EnterGame launching account1`——同樣流程那次沒爆。

## 未確認（不是結論）

- 這次 account1 的 `region` 是 None（由例外訊息推得，沒有直接印出）；為什麼上次同流程沒爆（`region` 是否被 `find_games`／`DetectWindows` 在重開機前後重設過）未查。
- 是否與 10-04 的 `EnterGame`（`DetectWindows` 只設定「找到的帳號」、不清別人的）／`BackTitle` 改動有關：沒有驗證。

## 待裁示

純記錄；與 [todo-run-ended-silently-mid-friendclick-2109.md](todo-run-ended-silently-mid-friendclick-2109.md)（無例外的結束）是不同症狀，分開記錄。

## 2026-10-06 處置

使用者指示用 `/project-run` 處理，已完成 Contract［`plans/pokecard-morning-run-completion-regression`］：O1 審計確認根因為「`Game_run` 對 `acc["region"] is None` 沒有守衛、8 個 status 的真實 handler 會丟同一例外」，E1 與 E3 差別在被清 region 的帳號當時狀態是 `home`（可恢復）或 `friend_click`（崩潰）；`acc["region"]=None` 一行在 `6f132ef` 即存在，非 `eb38844`／`cbdda75` 所加。已在 `Game_run()` 加守衛（commit `a3c16bc`），細節與限制見 [done-region-none-guard-in-game-run.md](done-region-none-guard-in-game-run.md)。**O3 待觀察。**「未確認」中「為什麼 08:49 同流程沒爆」已由 O1 回答（被清 region 的是 `home` 狀態的 account2）；「是否與 10-04 的 EnterGame／BackTitle 改動有關」：否（`6f132ef` 即存在，可達性來自 WIP 刪除 friend_click 出口）。


### 裁示結果(2026-11-10)
- 使用者在第 2 輪回答「以積極處理方向來說該怎麼規劃」→ 沒有選不處理。做法見 todo-phase-b-round2-active-plan-20261110.md 對應家族段：先唯讀查事實（原始碼逾時出口＋10-30 以後 log），有近期證據才排進階段 C，沒有證據只記最後發生日，不新增機制。此項 待裁示 視為已裁示。


## 2026-11-13 追加：同類例外再出現在 `PersonalEnterSelfPVP`（`Enter_battle`，新位置）
### 事實
- 11-13 17:16:30 主 log `Exception Error: 'NoneType' object has no attribute 'exists'`，run 結束（lock deleted 17:16:30）。traceback 在 `PokeCard_launch_output.txt` 尾端：`RunSelfPVP`(1634) → `Game_run`(1498) `handler(account_name, acc)` → `handle_enter`(1305) → `PersonalEnterSelfPVP`(898) → `common.run_flow`(772) `step["action"]()` → `PokeCard.py:853` lambda → `Enter_battle`(537) `if region.exists("pvp_s1_ready_wanfa.png", 0):`。
- 前因（log＋程式碼對得上）：17:11:00 `find_games TIMEOUT` → `BackTitle WhileForceBreak_Reboot #1`（`PokeCard.py:369-373`，`acc["region"] = None` 之後 `utility.RebootRemote()`）→ 17:11:02 `RunCMD C:\Tools\Reboot.bat` → 17:16:26 `EnterGame Reboot.bat XXXX…`（CRD 重連完）→ 17:16:30 例外。
- 程式碼機制（已讀）：`PersonalEnterSelfPVP` 開頭 `region = acc["region"]`（820），FLOW 的 `check` lambda 用這個閉包變數；`run_flow` 在 `detect_stage` 得 -1 時呼叫 `recover()`＝`BackTitle(acc)`，其重開機分支把 `acc["region"]` 清成 None 並返回；`run_flow` 不看 `recover()` 的回傳、再 `detect_stage`（用閉包內舊 region，不會丟例外）→ 仍 -1 → 跑 step 0 的 action，`Enter_battle(acc, …)` 重新讀 `acc["region"]`（None）→ 例外。
- `Game_run` 的 None 防呆（`PokeCard.py:1487`，done item `done-region-none-guard-in-game-run.md`）只在每個帳號輪到時檢查一次；本次 region 是在 handler 執行途中才被清掉，防呆沒有機會擋。
- 與 10-06 的差別：10-06 是 `friend_click` 的 `check` lambda、重開機發生在前一個 tick；本次是同一個 handler 呼叫內，`BackTitle` 當 `recover` 先清掉 region、後面的步驟立刻讀它。兩次例外類別相同、位置不同。

### 不能說
- 不能說這是 O3 已驗證的反例或正例：O3 判準是「`region missing in` log 出現後同 run 無例外」，本次沒有 `region missing in` 行（防呆沒被觸發）。
- 不能說其他用同樣「`recover=BackTitle` ＋ 開頭 `region = acc["region"]`」寫法的 FLOW（`PersonalEnterLimit`／`PersonalEnterRandom`／`friend_click` 等）都會爆：只讀了本條路徑；其他路徑未逐一核對。
- 不能說例外造成什麼損失：本次例外時當天 selfPVP 勝場 0、之前已有 find_games／Reboot 迴圈，無法分離影響。
- 不能說已修復。

### 待裁示
- 是否處理：候選（皆需 `/game-fix`＋快照，不動 `common.py`）——A. `BackTitle` 重開機分支之後，讓 `PersonalEnterSelfPVP` 不再往下跑 step（例如 recover 後重新取 region、region 仍 None 就 `return False`）；B. 先 defer，等 `RunPool`／其他路徑也出現再一次修；C. 不處理（例外只是結束 run，使用者再手動啟動）。需使用者裁示。

### 裁示結果（2026-11-13，/game-fix --all pokecard 階段 B）
- 使用者選「重開後重新抓位置（建議）」→ 決定：fix（候選 A）。`待裁示` 標為已裁示。
- 範圍：`PersonalEnterSelfPVP`（FLOW 內的 handler 用閉包 `region`，與 `Enter_battle` 重讀 `acc["region"]` 不一致）；`BackTitle` 重開機後 `acc["region"]` 為 None 時，重新取得 region，取不到就走既有重試路徑，不得讓 `NoneType` 例外中斷整輪。
- 約束：最小幅度，不新增動作／新函式以外的 fallback；先做 known-good 快照；其他 FLOW 是否有同樣問題只記進本 item，不擴大範圍（規則 2、6）；不得說「已修復」，除非 live 看到重開後該 handler 繼續跑。

### 實作記錄（2026-11-13 23:59，/game-fix --all pokecard 階段 C）
- 還原點：沿用 `D:\GameKnownGood\PokeCard\2026-11-13_1530`（早於今天所有改動；此刻 `RemoteRun_lock.txt` 被使用者 23:54 啟動的 PokeCard 行程佔用，不另做快照，也不動該行程）。
- 改動 1 處：`PokeCard.py:853`（`PersonalEnterSelfPVP` FLOW 第 0 步 `Enter_battle` 的 `action` lambda）前面加 `acc["region"] is not None and (...)`，行尾一行註解指回本 item。region 被 `BackTitle` 重開機分支清成 None 時，該步回 False → `run_flow` 回 False → `handle_enter` 不進下一狀態 → `Game_run` 下一圈既有守衛（`PokeCard.py:1487`）把狀態轉 `STATUS_HOME` → `BackTitle` region 為 None 分支 → `EnterGame()` 重新抓視窗。沒有新函式、沒有新 fallback、沒有跳過任何逾時。
- 範圍外（只記錄，規則 2／6）：`PersonalEnterLimit`／`PersonalEnterRandom`／`friend_click` 等同樣「`recover=BackTitle` ＋開頭 `region = acc["region"]`」的 FLOW 沒有同樣防呆，未逐一核對是否會爆。
- 驗證：**未 live 驗證**，不寫已修復。此情境需要 `BackTitle` 走重開機分支（`RebootRemote`，未授權副作用），不主動製造；判準＝下次自然發生 `WhileForceBreak_Reboot` 之後，同一輪 log 有 `region missing in … -> STATUS_HOME`／`EnterGame` 且無 `NoneType` 例外。語法：僅目視括號與換行（lambda 內括號換行，Jython 可吃），未跑單檔解析。

### 2026-11-27 /game-fix --all 階段 A 核對（live log，不是文件）
- 11-13 守衛之後的自然 `WhileForceBreak_Reboot`：11-17 15:16:42、11-18 14:59:31（兩次都在 `find_games TIMEOUT` 之後）；11-22 17:27:35、11-23 15:27:19、11-24 11:24:32、11-25 22:24:16／22:25:30／22:50:52／22:56:26（都在 `account? home timeout -> recover` 之後）。11-15～11-26 主 log 的 `Exception`／`NoneType` 都是 0。
- 這些 Reboot 沒有一次發生在 `PersonalEnterSelfPVP` 的 FLOW 之內（前一行是 `find_games` 或 `home` 狀態的 `BackTitle`），所以 `PokeCard.py:853` 的 `acc["region"] is not None and (...)` 守衛**沒有被實測過**；log 也沒有 `region missing in` 行。
- 判準（2026-11-13 實作記錄）＝「Reboot 發生在 `PersonalEnterSelfPVP` 之內，之後同一輪無 `NoneType`」：**尚未滿足**。沒有 `NoneType` 只能說明其他路徑沒爆，不能說明守衛有效。
- 處置：保留本 item；不收尾。

## 2026-12-15 /game-fix --all pokecard

- 11-15～12-14 排程輪沒有新的 `NoneType`（11-27 那次是我的單跑）；守衛仍沒有自然觸發過，維持保留。
