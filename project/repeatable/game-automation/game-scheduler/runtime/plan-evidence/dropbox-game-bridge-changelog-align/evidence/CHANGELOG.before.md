# CHANGELOG — dropbox-game-bridge

## v1.3.0 — 2026-08-20
移除 push-log.ps1 的 DropboxRealSync 鏡像段落（`D:\DropboxRealSync` 未連接任何 Dropbox 客戶端、長期無效執行），並將 `GameLogBridge_Push` 排程頻率從每 **2 分鐘**降至每 **10 分鐘**。

**Purpose**：排除死程式碼；降低排程頻率以緩解 NAS Dropbox 認證被頻繁撤銷的問題（`/MINAGE:1` 篩選條件本身不受影響——改 2 分鐘或 10 分鐘跑一次結果相同，只有昨日以前的檔案才符合移動條件）。

**注意**：此修改不影響「今日 log 留在 Dropbox 供遠端瀏覽」的設計約束（`/MINAGE:1` 仍保留在 NAS 封存段）。

## v1.2.0 — 2026-07-31
push-log.ps1 新增 NAS 封存段落（/MOV /MINAGE:1），取代原本由 SikuliX Ending() 觸發的 MoveLog.bat，改由 Task Scheduler GameLogBridge_Push（每 2 分鐘）定期執行。

**Purpose**：Dropbox 容量快滿，根因是 MoveLog.bat 只在遊戲 session 結束才觸發；整合進 push-log.ps1 後，NAS 封存與鏡像一起由 Task Scheduler 定期處理，不再依賴 SikuliX。

**設計**：Detail 目錄先於主目錄封存（避免主目錄 /MOV 時抓到半寫子檔案）；Test-Path 守門（NAS 不通時靜默跳過，不中斷鏡像主流程）；/MINAGE:1 不可移除（今日 log 必須留在 Dropbox 供遠端瀏覽）。

## v1.1.0 — 2026-07-27
新增 sync-both.ps1（依序執行push-log.ps1+pull-scripts.ps1），桌面捷徑從兩個獨立(推送/拉回)改成一個合併捷徑「立即同步Game.lnk」。工具資料夾內原本的兩個獨立捷徑保留供除錯用。Task Scheduler排程(GameLogBridge_Push/Pull)本身未改動。

**Purpose**：桌面日常操作只需雙擊一次就能雙向同步，不用分別點兩個捷徑。

**結構**：新增1支腳本(sync-both.ps1)，桌面捷徑數量從2個變成1個。

## v1.0.0 — 2026-07-27
初版建立。取代 2026-07-24 因造成 Ankulua/Nox 當機而移除的「RebootV4.py 內建 robocopy /MIR 執行緒」做法，改為完全獨立於 Sikulix/RebootV4 之外、經 Windows工作排程器觸發、VBScript隱形視窗包裝的雙向橋接（推送log出、拉回script/圖片進）。

**Purpose**：在保持腳本運作資料夾與 Dropbox 同步資料夾實體分離的前提下，重建可靠的雙向資料橋接，且複製動作本身絕不能干擾 Nox/Sikulix 自動化運作。

**結構**：2 支 robocopy 腳本（push-log.ps1 / pull-scripts.ps1）+ 1 支隱形啟動器（_run-hidden.vbs）+ 1 支排程註冊腳本（register-tasks.ps1）+ 2 個 Task Scheduler 排程任務 + 2 個手動立即觸發捷徑。
