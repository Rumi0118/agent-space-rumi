# TODO — 2026-10-05 第 2 輪（18:58 起）21:09:46 無預警結束：沒有例外、沒有完成標記，daily_reward 未鎖上（單次樣本）

## 現況（純事實）

- 第 2 輪 `RunSelfPVP(5)` 20:56:39 達 5/5（`win count: 5/5`），21:03 起兩帳號 `friend_click` 交替；最後一行主 log 為 21:09:05 `account2 friend_click`、21:09:07 `detect ProcessFriendQueue`，Detail log 最後動作 21:09:37 `[pic_click][click_all] Clicked 4 of 4: 1780562428575.png`。
- 21:09:46 主 log 與 Detail log 同時出現 `RemoteRun_lock.txt deleted.`（`finally: common.Semaphore(..."release")`），**之前沒有** `Exception…`、`All account idle, stop loop`、`MAIN: RunSelfPVP done -> RunPool`、`GREEN LIGHT`。對照 10-06 09:38:48 那次有 `Exception Error: …` 一行再 deleted（見 [todo-friendclick-region-none-exception-after-reboot.md](todo-friendclick-region-none-exception-after-reboot.md)）。
- 排程 log：21:09:40 `Triggered Nikke`／`Triggered GF2`（PokeCard 仍 `running (PID=18916)`，兩個新腳本等 semaphore），21:14:40 `PokeCard finished (PID=18916)`；10-05 18:00:22 之後排程 log 沒有 `Stop-GameScripts`（10-06 02:29 有一筆，killed 0）。
- 後果：`daily_reward` 沒鎖上（`Detail\` 無 `PokeCard_daily_reward_2026-10-05_Log.txt`），10-06 08:33 排程再跑一輪（`MAIN: daily_reward NOT done -> RunSelfPVP(5) then RunPool(limit,50)`）。

## 未確認（不是結論）

- 為什麼腳本在 21:09:46 結束：無證據指向手動中止（SikuliX 的中止熱鍵？使用者操作？）、被其他程序終止、或程式碼路徑（`Game_run` 的 `while True` 只有 `all idle` 才 `break`，未見其他出口）。21:09:40 與 21:09:46 差 6 秒的 Nikke／GF2 觸發是否相關，無證據。
- 該輪中途（19:13–20:03 配對卡住、20:25 Google Play 放大視窗重開機）是否間接造成，無證據。

## 待裁示

純記錄；若再出現，優先查是否有人／程式在該時間點操作（scheduler log、Windows 事件記錄）。


### 裁示結果(2026-11-10)
- 使用者在第 2 輪回答「以積極處理方向來說該怎麼規劃」→ 沒有選不處理。做法見 todo-phase-b-round2-active-plan-20261110.md 對應家族段：先唯讀查事實（原始碼逾時出口＋10-30 以後 log），有近期證據才排進階段 C，沒有證據只記最後發生日，不新增機制。此項 待裁示 視為已裁示。

## 2026-12-15 /game-fix --all pokecard（依 11-10 裁示：查原始碼與 10-30 以後 log）
- 缺 `daily_reward` 完成標記的日子最後是 12-01（成因未逐一查），12-02～12-14 全部都有。本項症狀最後發生日 10-05。
- 沒有近期發生證據 → 本輪只記最後發生日，不新增機制。
