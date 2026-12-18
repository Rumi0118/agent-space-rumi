# TODO — 遊戲彈出「偵測到此帳號已透過其他裝置登入。將結束遊戲。」（2026-10-05 16:39，單次）

## 現況（純事實）

遊戲日 10-05 16:39:32，`163932_battle_not_foun.png`（已開檔）：左側 account1 視窗（X≈292）顯示彈窗「偵測到此帳號已透過其他裝置登入。將結束遊戲。」與「OK」鈕；右側 account2 視窗為白屏。時間點緊接在 16:39:29 第2場 `Battle win`（account1 贏）之後3秒。

之後 account1 繼續運作（`battle_end` → 16:52:29 `BattleReturn timeout BackTitle` → `home` → 重新建房），account2 則停在標題畫面並造成 [done-selfpvp-battle-status-no-exit-when-game-left-battle.md](done-selfpvp-battle-status-no-exit-when-game-left-battle.md) 的約80分鐘空轉。

## 待查證（未確認，不是結論）

1. 「此帳號已透過其他裝置登入」的來源：另一台裝置（例如使用者手機）登入同一帳號，或同一帳號在兩個 MuMu 實例同時登入，沒有證據。
2. 這個彈窗與 account2 白屏、回標題畫面是否有關聯，沒有證據，依方法論 5 不假設因果。
3. 彈窗出現後 account1 怎麼回到可用狀態（`BackTitle`／`PassClick` 清單有沒有處理「OK」）：log 只顯示 16:39→16:52 `battle_end` 逾時後轉 `home`，沒有直接記錄。

## 待裁示

純記錄，單次樣本，未修復。


### 裁示結果(2026-11-10)
- 使用者在第 2 輪回答「以積極處理方向來說該怎麼規劃」→ 沒有選不處理。做法見 todo-phase-b-round2-active-plan-20261110.md 對應家族段：先唯讀查事實（原始碼逾時出口＋10-30 以後 log），有近期證據才排進階段 C，沒有證據只記最後發生日，不新增機制。此項 待裁示 視為已裁示。


## 2026-12-08 再次發生（account2）

- `Detail\175550_battle_not_foun.png`（已開檔）：右窗 account2「偵測到此帳號已透過其他裝置登入。將結束遊戲。」＋OK；左窗為載入白屏。`175340_` 兩窗都是白屏。
- 之後 18:19 account2 停在遊戲標題畫面；account2 在 `battle` 狀態空轉到 18:23:42 逾時轉出（見 done-battle-status-timeout-exit.md）。
- 不能說：哪一台裝置登入的，沒有證據。

## 2026-12-08 `/game-fix --all pokecard`：接上處理

- 樣板 `pvp_dup_login_text.png`（框內文字；OK 鈕在其下方 202px，用 `targetOffset(0,202)` 點）。175550／175609／180330 為 1.000，其他畫面 0 誤中。
- 加進共用清單 `ERROR_DIALOG_PAIRS`：對戰狀態（`handle_battle_new2`）與 `BackTitle` 都會點。
- live 尚未遇到，確認事件：log `battle error dialog ... -> click, STATUS_HOME` 或該框在 `BackTitle` 路徑被點掉後流程接續。點 OK 後遊戲回到標題畫面是推測（18:19 account2 停在標題），未證實。
