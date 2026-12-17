# 白色任務進行中腳本被重載（10-25 23:14:45 最後一筆 → 23:18:18 Script Load）

建立：2026-10-26（第十輪 review，10-25 11:08 → 10-26 16:38 的第一個停止前進點）

## 2026-10-26 記錄

**事實**
- 10-25 23:00:00 `Mission Start: white, today: 0/4`（GunSell 後 23:06 `Mission Enter: Spe`，23:08–23:13 `EnterWhite Title/NoMissionEnter×2/Mission` 重試，23:13:35 `EnterWhite Mission.`）。
- Detail 最後一筆正常函式：23:14:45 `CancelSet Start`；其後無任何行，直到 23:18:18 `Script Load`、23:19:57 `Script Start`（間隔約 3 分 33 秒）。
- Nox 程序 PID 15448 的啟動時間為 10-25 23:15:04（在最後一筆 log 之後 19 秒）。
- 重載後腳本從頭跑一輪（ResourceCount 23:19:58 起，其中 23:19:58 → 23:28:20 無輸出約 8 分），23:50 AutoMissionGo，10-26 00:00 白圖才再次開始。
- 排程器 23:06–23:21 每 5 分鐘 tick 皆為 `Ankulua skip: already running`（PID 10528）；Stop-GameScripts 的 killed 9 process(es) 出現在 23:34:30（重載之後）。Ankulua log 該時段每分鐘 `Semaphore detected, waiting`。
- 23:00–23:14 之前（10-25 11:20 → 22:59）腳本正常推進：81n ×5、Mission 52 ×6、Mission 66 ×4（其中 20:35 與 21:39 各有一串 `GFMissionLongClickFail`，約 10 分鐘後自行離開），Round finish 16:25／19:20／22:17。

**不能說**
- 不能說是誰重啟了 Nox（23:15:04）：排程器 log 在該時間點沒有 kill／啟動紀錄，Nox 重啟與腳本中止的先後也只是時間相近。
- 不能說 `CancelSet` 與中止有關。
- 23:19:58 → 23:28:20 的 8 分鐘無輸出原因未查。

**待裁示**
- 是否要查 Nox 23:15:04 重啟的來源（Windows 事件、Nox 自身 log、排程器以外的程序）？

## 2026-12-06 `/game-fix --all GF` 盤點結案。證據（全 log 09-30~12-06，本機＋NAS 共 68 天）：此症狀的特徵（單場／單輪長時間無進展、log 停寫）在 11-23 之後未再出現——逐日最長無 log 間隔只剩 12-02（630 分，另有 todo-nox-process-gone-script-not-reloaded-1202 追蹤）與 12-05（272 分，PC 睡眠 09:37→10:54）；`RemainCheck, Use Time` 自 11-20 起最大 13 分（本 item 當時 251 分）；Mission 52 每日 6 場正常。事件已結束；若未來同型再發，另開新 item。通用防護缺口由 todo-gftitle-no-escape-for-unknown-dialog 追蹤。
