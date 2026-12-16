# synology-git-backend 持鎖者要有 heartbeat，下一個要求來時檢查持鎖者是否已死

來源：`todo-sgb-outbox-lock-holder-drains-20261215` 完成後，使用者追加需求。

使用者原話（2026-12-16）：「這邊還希望加上一個東西 / 就是持鎖要有 heartbeat，避免拿著然後死掉了 / 然後下一個要求來的時候檢查 / 加一個 item 記錄這個需求 / 然後用 /project-run 執行」

起點觀察（建 item 時讀 `skill/synology-git-backend/synology-git-backend.ps1`，不是結論）：
- NAS 鎖已有 heartbeat 機制：每個 SSH／scp 步驟之間呼叫 `Update-RemoteLockHeartbeat`（約 1108 行）；超過 600 秒沒有 heartbeat，下一個取鎖者以 `STOLE_STALE` 接手（檔頭註解約 428-433 行）。
- 排隊表（`git-queue-sheet.ps1`）每列有 heartbeat 欄，超過 600 秒的 wait／hold 列標成「逾時」（約 478-482 行）。
- 本 item 要先確認：現有機制對「持鎖者消化 outbox（一直消化到沒有待處理）時死掉」是否已涵蓋；沒涵蓋的部分才是這次要加的，已涵蓋的不重做。

## State Tracker

- 目前步驟：待辦，尚未開始。
