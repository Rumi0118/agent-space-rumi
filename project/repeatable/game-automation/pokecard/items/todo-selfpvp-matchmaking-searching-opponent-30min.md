# TODO — self_pvp 開戰後兩帳號停在「正在尋找對戰對手…」30 分鐘（2026-10-05 19:13–19:43，單次樣本）

## 現況（純事實，log＋截圖）

遊戲日 10-05 第 2 輪（15:33 為第 1 輪、18:00 手動停止；18:58:42 排程再觸發）`RunSelfPVP`：
- 19:12:57 兩帳號進 `battle_self_ready`、19:13:05 `battle self start`（兩帳號同時 `status=battle`）。
- 之後 account2 每 ~8 秒 `battle self BattleSurrender`、account1 `battle self wait another BattleSurrender`，兩者每個 tick 都接著 `BattleResult fail, battle not found`（Detail log 19:13:12 起，19:33:07–19:43:07 視窗 155 行／約 105 個 tick）。
- 截圖 `191311_battle_not_foun.png`（19:13）：**兩個視窗都停在「正在尋找對戰對手……」轉圈畫面**（密語 `zxcvbnml`，有「取消」鈕）。
- 19:43:03 截圖 `194303_battle_not_foun.png`：account1 彈窗「即將結束先前未正常結束的對戰。此對戰將視為敗戰。」＋OK；account2 彈窗「配對錯誤 沒有找到對戰對手。請確認應用程式是否已更新至最新版本。」＋OK。
- 19:43:07 兩帳號 `battle timeout -> STATUS_HOME`（`plans/pokecard-battle-status-timeout-exit` 的新出口，距開戰 30m02s）。
- 19:13:05–19:43:07 沒有任何勝負字樣（`Battle win`／`Battle defeated`／`Battle close`／`Battle draw`／`BattleResult: win|lose`／`Finish -> win count`）。

## 未確認（不是結論）

1. 為什麼配對一直找不到對手：兩個帳號用同一組密語在同一台機器上，之前這輪的 16:37 事件（見 [done-selfpvp-battle-status-no-exit-when-game-left-battle.md](done-selfpvp-battle-status-no-exit-when-game-left-battle.md)）與本次是不同畫面狀態，是否有關無證據。
2. account1 的彈窗「先前未正常結束的對戰」是否反映伺服器端殘留對戰紀錄（例如 18:00 使用者手動停止腳本時的未結束對戰）——只是彈窗文字的字面意思，沒有其他證據。
3. 遊戲自己的配對逾時是否剛好約 30 分鐘（19:43:03 對話框早於腳本逾時 19:43:07 四秒，是否巧合無法判斷）。

## 後續處理與關係

- 逾時出口已由 `battle` 狀態新出口接住，見 [done-battle-status-timeout-exit.md](done-battle-status-timeout-exit.md)（O3 第一次真實事件）。
- 轉 HOME 之後 20 分鐘沒能離開彈窗畫面，另列 [todo-backtitle-matchmaking-error-dialogs-not-dismissed-20min.md](todo-backtitle-matchmaking-error-dialogs-not-dismissed-20min.md)，不合併。

## 待裁示

純記錄；若再出現，在配對卡住當下（`BattleResult fail` 連續出現時）趁現場截圖，並確認兩視窗是否仍為「尋找對手」。


### 裁示結果(2026-11-10)
- 使用者在第 2 輪回答「以積極處理方向來說該怎麼規劃」→ 沒有選不處理。做法見 todo-phase-b-round2-active-plan-20261110.md 對應家族段：先唯讀查事實（原始碼逾時出口＋10-30 以後 log），有近期證據才排進階段 C，沒有證據只記最後發生日，不新增機制。此項 待裁示 視為已裁示。



## 2026-11-14 追加：17:23 再次出現（兩帳號都進「正在尋找對戰對手……」，之後跳「即將結束先前未正常結束的對戰」只有 OK 的框）
### 事實
- `battle self start` 17:23:29 起，兩個帳號畫面都是「正在尋找對戰對手……」（畫面 `Detail\172332_battle_not_foun.png`，密語欄顯示 zxcvbnml，輸入正確）。
- 17:40 看到的畫面（`Detail\174002_battle_not_foun.png`）：兩個帳號都停在「即將結束先前未正常結束的對戰。此對戰將視為敗戰。」只有一顆 OK 的框，背景是對戰前的畫面。
- 腳本沒當掉：java 行程活著、主 log 持續前進，約每 8–10 秒一輪 `battle self BattleSurrender`／`battle self wait another BattleSurrender`／`unknown stage`；`BattleSurrender` 找不到對戰選單圖（`1778133451268.png`）→ 每輪產生一張 `battle_not_foun` 截圖（17:40 時已約 120 張）。
- 這個 PokeCard 行程自 17:07:11 起持有 `RemoteRun_lock.txt`；`handle_battle` 的 `BATTLE_FORCE_TIMEOUT`＝30 分鐘，預估 17:53:29 轉 `STATUS_HOME`。
- 與 10-05 同型態（見本 item 上方）；近期證據現在有了。11-10 裁示「先查事實、有近期證據再排修」→ 條件已滿足。
### 不能說
- 不能說為什麼對手一直配不到：沒有對手端資料；兩個帳號都在自己房裡「尋找對手」，是否因為互相沒進同一房、密碼流程或伺服器狀態，沒有證據。
- 不能說「先前未正常結束的對戰」是哪一場：可能是 17:20 前那輪 mismatch→離房→重進造成，也可能是別的；未查。
- 不能說 BackTitle 會處理這個框：已知 BackTitle 沒有此框的 OK 分支（見 todo-backtitle-matchmaking-error-dialogs-not-dismissed-20min.md）；30 分鐘轉 HOME 之後會怎樣尚未觀察。
- 不能說已修復。
### 待裁示
- 這個框（只有 OK）要不要讓腳本在對戰迴圈（`handle_battle`／`BattleSurrender`）看到就按 OK；本輪卡住的 run 要不要現在介入。見 AskUserQuestion。

### 裁示結果（2026-11-14 17:4x，/game-fix 處理現在卡住的問題）
- 使用者選「對戰迴圈看到就按 OK」→ 決定：fix。上一段 `待裁示` 標為已裁示。
- 使用者選「我幫你停掉這輪並釋放鎖」→ 授權終止目前卡住的 PokeCard java 行程並清鎖（本次終止為使用者授權）。
- 範圍：`handle_battle`／`BattleSurrender` 迴圈內，看到「即將結束先前未正常結束的對戰」OK 框就點 OK，之後走既有流程；逾時仍是重試（規則 10），不跳過。最小幅度，不動 `libs/common.py`；先做 known-good 快照；不說已修復，除非 live 看到此框被點掉且流程繼續。

### 實作記錄（2026-11-14 17:4x，/game-fix 處理現在卡住的問題）
- 還原點：`D:\GameKnownGood\PokeCard\2026-11-14_1744`（強制快照：當天 live 檔含 OK 點擊／0.85／region 防呆等改動，未經完整 run 驗證；最後經完整 run 驗證的是 `2026-11-13_1530`）。
- 先處理卡住的 run：使用者授權後停掉 PokeCard java（17:42），清掉遺留的孤兒 `RemoteRun_lock.txt`（17:43:12），排隊中的 Ankulua 17:43:57 接手、12 秒跑完（17:44:09）。
- 改動（`PokeCard.py` `handle_battle`，`BATTLE_FORCE_TIMEOUT` 判斷之後、`BattleSurrender` 之前）共 5 行：`acc["region"].exists("pvp_unfinished_battle_dialog_text.png", 0)` 成立 → 印 `<帳號> unfinished battle dialog -> OK` → `common.pic_click("pvp_unfinished_battle_ok_btn.png", method="wait", sec=5, region=acc["region"])` → `return`（下一輪再走既有流程）。新圖兩張（從 `174002_battle_not_foun.png` 裁出）：`pvp_unfinished_battle_dialog_text.png`（262x50，文字「即將結束先前未正常結束的對戰。此對戰將視為敗戰。」）、`pvp_unfinished_battle_ok_btn.png`（202x58）。沒有新函式、沒有新 fallback，沒有動 `libs/common.py`，沒有任何逾時改成跳過。
- 單跑驗證（臨時 `#TMP` 區塊只呼叫 `handle_battle` 一次，已拔掉）：17:46:46 account2、17:46:53 account1 各印 `unfinished battle dialog -> OK`；點完 3 秒後截圖（`evidence-unfinished-battle-dialog-20261114\174652_account2_TMPaft.png`、`174658_account1_TMPaft.png`）：兩邊的框都消失，回到首頁底部導覽列（內容還在載入）。之後 `ExitAPP` 兩個帳號（log `ExitAPP closeMUMU`、無 Fail），鎖 17:47:04 已刪、無 java 殘留。
- 與快照的 diff 只有上述 5 行；`grep "#TMP\|#DBG"` 無輸出；`dup-check -Function handle_battle` 無重複。測試截圖 4 張已封存 `\<NAS-IP>\OldData\game-fix\pokecard\2026-11-14\`（含 MANIFEST）；證據圖 4 張（卡住前 2＋點掉後 2）留在 `items\evidence-unfinished-battle-dialog-20261114\`。
### 驗證狀態（不寫已修復）
- 已 live 驗證：框出現時 `handle_battle` 能找到並點掉（兩帳號）。
- **未驗證**：①自然走完整個自我對戰迴圈（框出現→點 OK→之後流程繼續→對戰完成）；②「為什麼配不到對手」的成因仍未知（本修法只處理卡在框上的空轉）；③`BackTitle` 路徑遇到此框仍無處理（見 todo-backtitle-matchmaking-error-dialogs-not-dismissed-20min.md，本次未動）。判準：下次自然出現 `unfinished battle dialog -> OK` 後，同帳號 log 有往下的 `battle self`／`BattleResult` 推進，而不是回到同一個框。

## 已搬至（2026-12-05 領域規則掃描）

- agent/PROJECT.md §7
