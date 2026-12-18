# dropbox-game-bridge — 使用說明

## 功能
在「腳本運作資料夾」(`<DROPBOX-ROOT>\Game\`) 與「Dropbox 實際同步資料夾」(`<DROPBOX-REAL-ROOT>\Game\`) 之間做兩條獨立的單向橋接，取代 2026-07-24 因造成 Ankulua/Nox 當機而移除的「寫在 RebootV4.py 執行緒裡的 robocopy /MIR」做法：

- **推送（out）**：`Ankulua\0AutoLog`（含 Detail、含 Keep）→ DropboxRealSync 鏡像，供離家用手機看 log。
- **拉回（in）**：DropboxRealSync 的 `Game`（排除 `Ankulua\0AutoLog`）→ 運作資料夾，供偶爾遠端改稿/圖片同步回本機，只在來源比本機新時才複製（`/XO`），不會蓋掉正在本機工作中的檔案。

兩個方向都完全獨立於 RebootV4/Sikulix/Ankulua 之外，不寫入任何 `.sikuli`/`.py` 檔案，避免重蹈 07-24 的覆轍。

## 檔案結構與完整內容（可據此重建，不必再推導）

### `push-log.ps1`
```powershell
$src     = "<DROPBOX-ROOT>\Game\Ankulua\0AutoLog"
$logFile = "<WORK-SCRIPT>\dropbox-game-bridge\push-log_run.log"

$nasRecord = "<NAS-SMB>\OldData\00 Old Game Log\Record"
$nasDetail = "$nasRecord\Detail"
$srcDetail = "$src\Detail"
if (Test-Path $nasRecord) {
    robocopy $srcDetail $nasDetail /MOV /MINAGE:1 /R:1 /W:3 /NFL /NJH /NJS "/LOG+:$logFile"
    robocopy $src       $nasRecord /MOV /MINAGE:1 /R:1 /W:3 /NFL /NJH /NJS "/LOG+:$logFile"
}
```
`/MOV /MINAGE:1`＝只搬昨日（含）以前的舊 log，今日 log 留在 Dropbox 供遠端瀏覽；Detail 先搬、主目錄後搬，避免抓到半寫子檔案；`Test-Path` 守門確保 NAS 不通時靜默跳過。

（v1.3.0 起已移除原有的 DropboxRealSync 鏡像段——該目錄未連接任何 Dropbox 客戶端，每次執行為死程式碼。）

### `pull-scripts.ps1`
```powershell
$src = "<DROPBOX-REAL-ROOT>\Game"
$dst = "<DROPBOX-ROOT>\Game"
$logFile = "<WORK-SCRIPT>\dropbox-game-bridge\pull-scripts_run.log"
robocopy $src $dst /E /XO /MT:2 /R:1 /W:2 /NFL /NDL /NP /NJH /NJS `
  /XD "<DROPBOX-REAL-ROOT>\Game\Ankulua\0AutoLog" `
  "/LOG+:$logFile"
```
刻意**不用** `/MIR`（拉回方向若鏡像刪除，遠端刪一個檔會連本機也刪掉，風險太高）；`/XO`＝只在來源比目的地新的時候才複製，絕不用過期遠端版本蓋掉本機正在工作中的較新檔案；`/XD` 排除 `Ankulua\0AutoLog`，因為 log 只走推送方向，不應該被拉回。

### `sync-both.ps1`（v1.1.0 新增：合併推送+拉回，供單一捷徑使用）
```powershell
$toolDir = "<WORK-SCRIPT>\dropbox-game-bridge"
& "$toolDir\push-log.ps1"
& "$toolDir\pull-scripts.ps1"
```
同一個 PowerShell 行程內依序呼叫，不需要巢狀兩層 `_run-hidden.vbs`；`_run-hidden.vbs` 只包這一層外殼即可。

### `_run-hidden.vbs`（給所有 ps1 共用的隱形啟動器，排程與手動捷徑都走這條路）
```vbscript
Set args = WScript.Arguments
Set shell = CreateObject("WScript.Shell")
shell.Run "powershell.exe -NoProfile -ExecutionPolicy Bypass -File """ & args(0) & """", 0, True
```
第二參數 `0`＝視窗樣式隱藏且不啟用/不搶焦點，第三參數 `True`＝同步等待完成。這是 Windows 上唯一保證「零視窗、零焦點搶奪」的做法（單純 `powershell -WindowStyle Hidden` 在 Windows 10 上仍可能閃一下 conhost 視窗）。

### `register-tasks.ps1`（建立/重建兩個 Task Scheduler 排程，可重複執行、會先移除同名舊工作再重建）
```powershell
$toolDir = "<WORK-SCRIPT>\dropbox-game-bridge"
$vbs = "$toolDir\_run-hidden.vbs"

function Register-BridgeTask {
    param([string]$Name, [string]$Ps1, [int]$IntervalMinutes, [int]$StartDelayMinutes)

    Unregister-ScheduledTask -TaskName $Name -Confirm:$false -ErrorAction SilentlyContinue

    $action = New-ScheduledTaskAction -Execute "wscript.exe" `
        -Argument "`"$vbs`" `"$toolDir\$Ps1`""
    # [TimeSpan]::MaxValue overflows the Task Scheduler XML duration schema (HRESULT 0x80041318,
    # actually hit during real validation) -- 3650 days (~10 years) is effectively indefinite and valid.
    $trigger = New-ScheduledTaskTrigger -Once -At (Get-Date).AddMinutes($StartDelayMinutes) `
        -RepetitionInterval (New-TimeSpan -Minutes $IntervalMinutes) `
        -RepetitionDuration (New-TimeSpan -Days 3650)
    $settings = New-ScheduledTaskSettingsSet -MultipleInstances IgnoreNew -Priority 7 `
        -ExecutionTimeLimit (New-TimeSpan -Minutes 5) -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries

    Register-ScheduledTask -TaskName $Name -Action $action -Trigger $trigger -Settings $settings `
        -Description "dropbox-game-bridge: $Ps1, every $IntervalMinutes min, hidden window, must not interfere with Nox/Sikulix"
}

Register-BridgeTask -Name "GameLogBridge_Push" -Ps1 "push-log.ps1"      -IntervalMinutes 10 -StartDelayMinutes 0
Register-BridgeTask -Name "GameLogBridge_Pull" -Ps1 "pull-scripts.ps1" -IntervalMinutes 10 -StartDelayMinutes 1
```
`-MultipleInstances IgnoreNew`＝上一輪還沒跑完就不疊加新的一輪；`-Priority 7`＝低於預設(8為背景;數字愈大優先權愈低，7是Below Normal等級)，降低跟 Nox 的 CPU 搶佔；Pull 排程刻意延後 1 分鐘啟動錯開兩者同時執行。**這支腳本只管兩個排程本身，跟桌面捷徑（下方另一節）是分開的兩件事，改捷徑不用重跑這支。**

### 立即手動觸發捷徑（`.lnk`）
- **工具資料夾內**（`<WORK-SCRIPT>\dropbox-game-bridge\`）：保留三個獨立捷徑供除錯/單獨測試——`立即推送Log.lnk`、`立即拉回Script.lnk`、`立即同步Game.lnk`。
- **桌面**：只放**一個**合併捷徑 `立即同步Game.lnk`（v1.1.0 起取代原本的兩個獨立捷徑），雙擊會依序執行推送再拉回。

建立方式（`WScript.Shell.CreateShortcut`）：
```powershell
$toolDir = "<WORK-SCRIPT>\dropbox-game-bridge"
$vbs = "$toolDir\_run-hidden.vbs"
$shell = New-Object -ComObject WScript.Shell

function New-BridgeShortcut {
    param([string]$Path, [string]$Ps1)
    $sc = $shell.CreateShortcut($Path)
    $sc.TargetPath = "wscript.exe"
    $sc.Arguments = "`"$vbs`" `"$toolDir\$Ps1`""
    $sc.WorkingDirectory = $toolDir
    $sc.Save()
}

New-BridgeShortcut -Path "$toolDir\立即同步Game.lnk" -Ps1 "sync-both.ps1"
$desktop = [Environment]::GetFolderPath("Desktop")
New-BridgeShortcut -Path "$desktop\立即同步Game.lnk" -Ps1 "sync-both.ps1"
```

## 使用方法
- **自動**：`GameLogBridge_Push` 每 2 分鐘、`GameLogBridge_Pull` 每 10 分鐘，登入期間持續執行（跟桌面捷徑無關，各自獨立運作）。
- **立即手動同步（桌面）**：雙擊桌面「立即同步Game.lnk」，會依序推送+拉回。
- **立即單獨觸發某一方向（除錯用）**：到工具資料夾內雙擊「立即推送Log.lnk」或「立即拉回Script.lnk」。
- **除錯用直接執行**：
  ```powershell
  powershell -ExecutionPolicy Bypass -File "<WORK-SCRIPT>\dropbox-game-bridge\push-log.ps1"
  powershell -ExecutionPolicy Bypass -File "<WORK-SCRIPT>\dropbox-game-bridge\pull-scripts.ps1"
  powershell -ExecutionPolicy Bypass -File "<WORK-SCRIPT>\dropbox-game-bridge\sync-both.ps1"
  ```
- **手動觸發已註冊的排程本身**：`schtasks /run /tn "GameLogBridge_Push"`（可用來測試零視窗閃現）。

## 使用限制
- 兩條路徑完全寫死在這台家用機，不可攜帶到其他機器，因此不進 workflow-backup 共用 repo 的「共用資產」慣例——不過使用者這次明確要求連本機專屬工具也一併備份進 workflow-backup（2026-07-27 決定，見 PURPOSE.md），所以本工具例外地也存在 `workflow-backup\work-script\dropbox-game-bridge\`。
- 拉回方向即使有 `/XO` 保護，仍建議避免在「同一個檔案本機正在編輯中」的當下手動觸發拉回——`/XO` 只比較時間戳，不是真正的鎖偵測。
- `Keep` 子資料夾（含密碼等敏感資訊）會被推送到 DropboxRealSync（即會上雲端），這是使用者明確選擇的決策，不是預設安全建議。
- 不處理 Dropbox 客戶端本身跟雲端的同步穩定性（DbxSvc 驅動問題）——這個工具只管本機兩個資料夾之間的複製。
- `sync-both.ps1` 是「依序」執行，不是平行——拉回會等推送完全跑完才開始，兩個動作加起來的時間比單獨跑一個久。

## 功能範圍
**涵蓋**：`Ankulua\0AutoLog` 單向推送、`Game`(排除0AutoLog) 單向拉回、排程自動觸發、手動立即觸發（桌面合併版+工具資料夾內個別方向版）。
**不涵蓋**：Sikulix-new 那邊的 log/debug.log、RebootV4 崩潰後的自動重啟機制本身、Dropbox 客戶端連線穩定性。

## 相關資產
- `work-script\game-log-query\`：唯讀查詢同一套 `Ankulua\0AutoLog` log 的工具，功能互補但不重疊。
- memory `home/project_sikulix_game_automation.md`：這套按鍵自動化系統與 Dropbox 同步問題的完整背景。
