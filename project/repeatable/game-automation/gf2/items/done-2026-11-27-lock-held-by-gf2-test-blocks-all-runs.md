# 11-27 全部排程被 GF2 測試行程佔住鎖約 7.5 小時

**狀態**：已由使用者 10:04:27 按 tray Stop 解除（killed 7、semaphore cleared）；排程目前 `Scheduler paused`，是否恢復由使用者決定。根因／預防未處理。
**類型**：獨立症狀（與 launcher 登入畫面迴圈、MissionSpe 等 item 不併因果）。來源：2026-11-27 `/game-log-review nikke`（review 只記事實，不改程式）。

## 事實
- 鎖檔 `RemoteRun_lock.txt` 自 02:37:54 建立，持有者為 GF2 單跑測試 java 行程（PID 29756，`GF2_TestWaterNew5_Start`，02:37:14 啟動）。GF2 主 log 最後一行是 02:39:35 `EnterGame_StartGame`；Detail log 到 10:01 仍有 `Not Found` 迴圈。
- 被擋住的：Ankulua（04:02 起）、Nikke（04:03:34 起，另一實例 05:18:22 起）、Bahamut（07:47 起）。Nikke log 11-27 只有 `Semaphore detected, waiting` 每分鐘一行，沒有 `Nikke_Start`。
- 排程器正常（每 5 分鐘 Tick、`skip: already running`），沒有清鎖：依 game-sikulix-index，只有在「排程器沒追蹤到執行中行程且找不到 `java.exe -r`」時才清孤兒鎖；本次有 java 行程在，所以不清。
- 10:04:27 使用者按 Stop：`Stop-GameScripts: killed 7 process(es), semaphore cleared`；10:04 查時無 java 殘留、鎖檔不存在。
- 11-27 04:02:32 與 04:27:32 兩次 Nikke 觸發（PID 30684、22244）在 04:27:31／04:32:30 finished，結束原因 log 沒寫，沒查到。

## 不能說
- 為什麼 GF2 測試在 02:39 後停在 EnterGame 卻一直不結束：未查（GF2 專案範圍，非本 item）。
- 04:27、04:32 兩次 finished 是誰結束的：沒有證據。
- 早班是否會在鎖解除後補跑：scheduler 目前 paused，未觀察。

## 給後續 /game-fix 的線索（只是觀察，未裁示）
- 單跑測試行程沒有逾時上限，卡住就一直佔鎖（對照規則 14：沒有 ExitAPP 不放鎖，所以也不能由別的 session 直接刪）。要不要處理、怎麼處理，要走 `/game-fix` 並先經 simply-check。

## 2026-12-01 追記
12-01 05:04～05:06 Nikke 排程進行中，GF2 console 視窗蓋住 Nikke 畫面（PVP 入口 3 次 Failed，見 `todo-2026-11-20-simnew-start-fail-gf2-console-window-covers-button.md` 同日追記）。這代表 GF2 與 Nikke 同時在遠端機前操作，不只鎖被占的問題，連視窗都會互相遮擋；是否由排程器同時觸發未查。

- 2026-12-04：由 nikke 專案搬入（佔鎖者是 GF2 測試行程，game-fix 規則 2）。

## 結案（2026-12-05 /game-fix --all gf2）
- 使用者 11-28 裁示由 game-scheduler 每日 04:00 停 java、放鎖處理，已在該專案完成（game-scheduler/items/done-daily-0400-kill-java-release-lock-reboot-remote-1128.md）。
