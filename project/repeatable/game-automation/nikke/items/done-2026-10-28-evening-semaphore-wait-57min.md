# 2026-10-28 晚 Nikke 18:37～19:34 等 RemoteRun_lock 約 57 分鐘

來源：與 [[todo-2026-10-28-evening-missionspe-dailyget-backtitle-stall]] 同一晚、**不同症狀**，分開記錄、不編成同一因果。

## 事實
- 排程器 18:36:52 `Triggered Nikke (PID=15516)`；Nikke 主 log 18:37:16 起每分鐘 `Semaphore detected, waiting for it to be released...`，到 19:33:20 共 57 行，19:34:20 `Semaphore released` ＋ `Nikke_Start`。
- 同一時段排程器每 5 分鐘 `Triggered Ankulua`（17:01 起每次都觸發新的 Ankulua，例如 18:36:52 PID 15292、18:41:54 PID 12844…），Ankulua 主 log 17:02～17:12 每次約 10 秒就 `RemoteRun_lock.txt deleted`。
- 18:31:52 `Nikke evening reset: cleared done signal (local+NAS)`，Nikke 於 18:36:52 觸發。
### 不能說
- 不能說誰持有 lock 57 分鐘（18:37～19:33 的 Ankulua／GF2 log 本輪沒逐段讀）；不能說是 Ankulua 還是 GF2；也不能說與 [[done-2026-10-22-scheduler-gap-and-remoterun-lock-wait]] 同因（只連結，未比對內容）。
### 待裁示
- 是否查 18:37～19:33 的 lock 持有者（讀 Ankulua／GF2 主 log，不動程式）；處置建議：defer 到使用者要處理此項時。
## 裁示結果（2026-11-21 /game-fix --all 階段 B）
- 問題：這項要不要列「本輪不動」？使用者選「都要處理」＝本輪不得跳過。做法：先做我能做的部分（唯讀查證、取證、規劃），需使用者在遠端 PC 動手／提供資料／走 game-shared-change-guard 的部分寫進 `待裁示`，收尾集中問。

## 2026-12-04 /game-fix --all
- 持鎖者查明：GF2 正常輪次（GF2_2026-10-28_Log 18:38:13 取得鎖、19:34:17 GF2_End 放鎖）。Nikke 是排隊，不是故障。結案。
