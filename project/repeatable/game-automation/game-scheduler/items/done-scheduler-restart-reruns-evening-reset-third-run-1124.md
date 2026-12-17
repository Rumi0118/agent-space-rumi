# 排程器重啟後晚間重置被重做，GF2 一天跑了第三輪（11-24）

建立：2026-11-25（`/game-log-review gf2`）。狀態：未結案，只有事實記錄；review 不改程式。

## 事實（2026-11-24，來源：`game-scheduler_2026-11-24_Log.txt`、`GF2_2026-11-24_Log.txt`、`game-scheduler.ps1`）
- 11-24 GF2 跑了三輪：早輪（06:17 起，07:24 結束）、晚輪（18:38:56 `Triggered GF2`，實際 19:04:51 進遊戲，20:23:53 結束）、第三輪（20:55:23 `Triggered GF2`，22:28:02 進遊戲，23:17:49 `GF2_End`）。
- 排程器 log：`18:33:55／18:33:56` Nikke、GF2 `evening reset: cleared done signal` → 18:38 觸發晚輪（設計內的每日晚輪，`game-scheduler.ps1:393-409`，18:30 起、每日一次）。
- `20:50:19 GameScheduler started (interval: 5 min)`（排程器在 20:48:55 的 tick 之後重新啟動），20:50:54 又出現 `GF2 evening reset: cleared done signal (local+NAS)`（此時 GF2 完成檔 20:23 起已存在，`GF2 skip: done today` 是 20:50:53），20:55:23 `Triggered GF2`。
- 程式（`game-scheduler.ps1:395-397`）：「每日只重置一次」靠記憶體變數 `$script:EveningResetDate`；排程器重啟後該變數歸零，18:30 之後的第一個 tick 就會再清一次完成檔。
- 第三輪結果：22:28:32 StartGame×1、23:01:52 PeakWeekly_Start→23:04:52 skip（3 分）、23:06:50 Market_Start、23:17:49 GF2_End；無 Fail／Exception。也就是整輪重跑了一次每日內容。

## 不能說
- 不能說為什麼 20:50 排程器會重啟（log 只有 started 一行；誰／什麼動作重啟，沒有證據）。
- 不能說這在別天也發生；只看了 11-24（11-22、11-23 的排程器 log 本機只剩 11-24、11-25 兩份，其他日未驗）。
- 不能說第三輪有害或無害：它佔用 RemoteRun_lock 約 22:28～23:17，期間其他腳本（Ankulua）是否被延後，沒量。

## 待裁示
- 無（只記錄）。若要處理，屬 `game-scheduler` 專案（`--all` 範圍可含），走 `/game-fix`；GF2 專案不改該腳本。

## 2026-11-26 /game-log-review gf2（第二次發生：11-25）
- 事實（`game-scheduler_2026-11-25_Log.txt`、`GF2_2026-11-25_Log.txt`）：11-25 晚輪 18:35:21 觸發、18:36:55 起跑、19:31:26 結束（約 55 分）。之後 21:00:21 Nikke／Ankulua 觸發，`21:06:01 Stop-GameScripts: killed 2 process(es), semaphore cleared`、`21:06:03 Scheduler paused`、`21:07:24 GameScheduler started`、`21:07:38 paused`、`21:07:40 resumed`、`21:08:00 GF2 evening reset: cleared done signal`、`21:12:25 Triggered GF2 (PID=22580)`。
- 該第三輪 PID 22580 從 21:12 起等鎖，到 `23:08:01 Stop-GameScripts: killed 8 process(es), semaphore cleared`（又一次 Stop）；`23:12:25 Triggered GF2 (PID=5108)`，23:14:02 進入執行、23:59:38 `GF2_End`（約 46 分，StartGame×1、無 Fail／Exception）。
- 對照 11-24（20:50 重啟，log 沒有 Stop／paused 行）：兩天同型態——排程器重啟後 18:30 之後的第一個 tick 再清一次完成檔，GF2 當天多跑第三輪。程式面原因（記憶體變數 `$script:EveningResetDate`）同上。
- 11-26（今日，21:11 時點）：排程器 log 無 `GameScheduler started`，晚輪 18:37:26 觸發、19:29:43 結束，之後沒有第三輪。
- 新增事實：11-25 重啟前有 `Stop-GameScripts` 與 `Scheduler paused`（托盤操作的痕跡）；11-24 的重啟沒有這些行，原因仍未知。不推斷使用者操作的目的，也不說第三輪有害（影響待量：11-25 第三輪 21:12→23:14 等鎖約 2 小時）。
- 仍未動程式；處理屬 `game-scheduler`（走 `/game-fix`）。依 review 規則 5／6，若要提修法：把「今天已晚間重置過」寫到磁碟檔（與完成檔同位置）而非記憶體變數，使重啟不重做；本建議未加任何數字或門檻，來源是 `game-scheduler.ps1:395-397` 的「每日一次」既有意圖；待使用者裁示，未實作。

## 2026-11-28 /game-fix --all game-scheduler
- 使用者裁示「寫到磁碟（建議）」。已改：標記檔 `Detail\game-scheduler_evening_<日期>.txt`，v1.4.3 15:09 部署（見 game-scheduler `agent/AGENT.md`「晚間 reset 標記寫磁碟」）。
- 狀態：已實作，待 2026-11-28 18:30 後 live 驗證，通過前不說已修復。

## 2026-12-01 歸屬搬移
- 由 gf2 items/ 搬來（/game-log-review gf2 規則 8：歸屬其他專案的 item 搬到負責專案）；內容未改。

## 2026-12-03 重啟實測（live 通過）
- 18:34:30 當日晚間重置一次（標記檔 `Detail\game-scheduler_evening_2026-12-03.txt`）。23:23:35 用 `deploy.ps1` 重啟排程器（PID 7868，本機）。
- 重啟後第一輪 tick（23:24:09-23:24:10）：Nikke、GF2、Bahamut `skip: done today`，只觸發 Ankulua；今天 `evening reset` 仍只有 18:34 的 2 行；Nikke、GF2 完成檔時間未變（22:20:26、19:30:51）。
- 範圍：同一天 18:30 後的重啟。跨午夜的重啟沒測。結案。
