# 排程器 12-02 09:56 被 Claude 桌面 app 更新重啟砍掉（12-02）

建立：2026-12-02（使用者：「Game scheduler 好像停止運行不見了／早上八點多我看他還在」）。

## 事實
- `game-scheduler.ps1` PID 13760（12-01 16:29 由 deploy.ps1 以 `Start-Process powershell.exe` 啟動）在 12-02 09:56:06 消失（gs-watcher log：`EXITED PID=13760 exitCode= (unknown)`）。最後 tick 09:54:12。
- 同時間 Claude 桌面 app 全部 `claude` 行程 09:56:28 起重新啟動（Application log 09:56:20／27 CoworkVMService servicing 事件）；Nikke 腳本當時 09:55:37 還在跑（FrontlineBase_PeopleCheck），java 一併消失，留下孤兒鎖。
- 該排程器是從 Claude session 內啟動的，行程樹掛在 Claude app 底下，app 更新重啟時被一起結束（推論，與時間吻合；父行程已不存在，無法再直接驗證）。
- 11:37:57 以 WMI `Win32_Process.Create` 脫離 Claude 行程樹重啟（新 PID 23732，父行程 9792 = WMI host）；11:38:30 排程器自己 `Orphan lock cleared`，同輪觸發 Nikke／GF2／Ankulua（Bahamut 今日已完成）。
- 開機啟動捷徑 `GameScheduler.lnk` 存在，但只在登入時啟動，app 重啟不會觸發。

## 待處理
- deploy.ps1 / gs-start 啟動排程器的方式會繼承 Claude 行程樹，每次 Claude 更新／重啟都會砍排程器。

## 2026-12-02 11:44 處理
- simply-check：「deploy 啟動改脫離行程樹」yes（只換啟動方式）；「清孤兒鎖前先單跑 NikkeExitOnlyTest」no（排程器本來就會自清孤兒鎖，且該腳本要先取鎖，順序顛倒）→ 後者不做。
- deploy.ps1 第 5 步 `Start-Process` 改為 `Invoke-CimMethod Win32_Process.Create`（備份 `deploy.ps1.bak-1202`）。實跑 deploy：新排程器 PID 28956，父行程 9792（WMI host，不在 Claude 行程樹），11:44:58 `GameScheduler started`。
- 仍待：下次 Claude app 更新／重啟後排程器仍存活，才算驗證；deploy 第 6 步印的是 12-01 log 的最後行（既有問題，未動）。

## 另一次發生：2026-10-22 00:19:10（由 nikke 10-22 item 移記，2026-12-04）
- gs-watcher：`EXITED PID=2420 exitCode= (unknown)`；到 08:56:40 才重新啟動，Nikke 04:00 缺跑。成因未判定，不能說與 12-02 同因。

## 2026-12-04 18:3x 驗證通過，結案
- Claude app 行程最早啟動時間 12-04 06:29:55（本 session 約 02:00 時 app 在跑，故期間重啟過）。
- 排程器 PID 7868 自 12-03 23:23:30 持續存活，父行程 WmiPrvSE.exe（不在 Claude 行程樹）。
