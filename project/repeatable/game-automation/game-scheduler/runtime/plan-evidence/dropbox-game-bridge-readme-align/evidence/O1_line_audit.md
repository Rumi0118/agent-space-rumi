# O1 逐行審核 — `README.before.md`（135 行）對 8 個來源

- 快照：`evidence/README.before.md`（sha256 與 git hash-object 見 `O1_snapshot_hash.txt`）。
- 8 個來源（逐字內容見 `O1_sources.txt`）：① push-log.ps1 ② pull-scripts.ps1 ③ sync-both.ps1 ④ _run-hidden.vbs ⑤ register-tasks.ps1 ⑥ 兩份 `Export-ScheduledTask` XML（算 1）⑦ wiki `game-automation-system.md:113` ⑧ 四個 `.lnk`（算 1）。
- **checked：lines=135，sources=8。**分類計數：相符 64＋過時或缺漏 22＋無可核對事實 49＝135（見文末核對）。
- 「缺 N 行」＝該行錨點之後 diff 新側（磁碟檔）的 `+` 行數；置換型 hunk 的新側行數也計入。精確 old/new 行號在 O2 的 `O2_hunk_map.md`。
- 五個 fenced code block（第 14／31／42／50／58 行起）與磁碟檔的 diff 見 `O1_block_diff_before.txt`（正規化：去 `\r` 與行尾空白，磁碟檔忽略尾端空行）。結果：`_run-hidden.vbs` 空 diff；其餘四個非空 → F-05／F-08／F-09／F-10／F-11，處置一律 fix（改成磁碟檔內容，不 accept）。

## 一、逐行表（enumeration：每行一列）

| 行 | 內容（前 36 字） | 分類 | 對照來源 | 發現 | 備註 |
|---:|---|---|---|---|---|
| 1 | # dropbox-game-bridge — 使用說明 | 無可核對事實 | - | - | 標題 |
| 2 | (空行) | 無可核對事實 | - | - |  |
| 3 | ## 功能 | 無可核對事實 | - | - | 標題 |
| 4 | 在「腳本運作資料夾」(`D:\Dropbox\ImageShare\Dr… | 過時或缺漏 | wiki:113; push-log.ps1; pull-scripts.ps1 | F-01 | 目的端寫成 <DROPBOX-REAL-ROOT>\Game\，磁碟與 wiki 為 <NAS-DROPBOX-ROOT>\Game\ |
| 5 | (空行) | 無可核對事實 | - | - |  |
| 6 | - **推送（out）**：`Ankulua\0AutoLog`（含 D… | 過時或缺漏 | push-log.ps1:$dst; wiki:113 | F-02 | 推送目的端寫成 DropboxRealSync；push-log.ps1 的 $dst＝R:\CloudData\...\Ankulua\0AutoLog，/MIR |
| 7 | - **拉回（in）**：DropboxRealSync 的 `Game… | 過時或缺漏 | pull-scripts.ps1:$src; wiki:113 | F-03 | 拉回來源寫成 DropboxRealSync；pull-scripts.ps1 的 $src＝<NAS-DROPBOX-ROOT>\Game |
| 8 | (空行) | 無可核對事實 | - | - |  |
| 9 | 兩個方向都完全獨立於 RebootV4/Sikulix/Ankulua … | 過時或缺漏 | pull-scripts.ps1 (robocopy /E /XO into Game folder) | F-04 | 「不寫入任何 .sikuli/.py」與拉回會把來源較新的檔案（含 .py）複製進運作資料夾不一致；屬 v1.0.0 起既有措辭，非路徑漂移 → defer |
| 10 | (空行) | 無可核對事實 | - | - |  |
| 11 | ## 檔案結構與完整內容（可據此重建，不必再推導） | 無可核對事實 | - | - |  |
| 12 | (空行) | 無可核對事實 | - | - |  |
| 13 | ### `push-log.ps1` | 無可核對事實 | - | - | heading |
| 14 | ```powershell | 過時或缺漏 | - | F-05 | 缺漏：此行之後（fence 開頭行則為區塊首行前）缺 2 行磁碟檔內容 |
| 15 | $src     = "D:\Dropbox\ImageShare\Dr… | 相符 | push-log.ps1 | - | 與磁碟檔逐行相同 |
| 16 | $logFile = "<CLAUDECODE-ROOT>\work-scrip… | 過時或缺漏 | push-log.ps1 | F-05 | 磁碟檔無此行或內容不同（置換/刪除）；另於其後缺 2 行（F-05） |
| 17 | (空行) | 過時或缺漏 | push-log.ps1 | F-05 | 缺漏：此行之後（fence 開頭行則為區塊首行前）缺 6 行磁碟檔內容 |
| 18 | $nasRecord = "<NAS-SMB>\OldDat… | 相符 | push-log.ps1 | - | 與磁碟檔逐行相同 |
| 19 | $nasDetail = "$nasRecord\Detail" | 相符 | push-log.ps1 | - | 與磁碟檔逐行相同 |
| 20 | $srcDetail = "$src\Detail" | 過時或缺漏 | push-log.ps1 | F-05 | 缺漏：此行之後（fence 開頭行則為區塊首行前）缺 1 行磁碟檔內容 |
| 21 | if (Test-Path $nasRecord) { | 相符 | push-log.ps1 | - | 與磁碟檔逐行相同 |
| 22 |     robocopy $srcDetail $nasDetail /… | 相符 | push-log.ps1 | - | 與磁碟檔逐行相同 |
| 23 |     robocopy $src       $nasRecord /… | 相符 | push-log.ps1 | - | 與磁碟檔逐行相同 |
| 24 | } | 相符 | push-log.ps1 | - | 與磁碟檔逐行相同 |
| 25 | ``` | 無可核對事實 | - | - | fence close |
| 26 | `/MOV /MINAGE:1`＝只搬昨日（含）以前的舊 log，今日 … | 過時或缺漏 | push-log.ps1 (step 1 /MIR; step 2 /MOV /MINAGE:1) | F-06 | 只說明 NAS 封存段；漏寫步驟 1 的 /MIR 鏡像（寫入 R:\CloudData\...）及其不可移除註解 |
| 27 | (空行) | 無可核對事實 | - | - |  |
| 28 | （v1.3.0 起已移除原有的 DropboxRealSync 鏡像段—… | 過時或缺漏 | push-log.ps1; CHANGELOG v1.3.0; wiki:113 | F-07 | 「v1.3.0 起已移除 DropboxRealSync 鏡像段」易讀成『已無鏡像』；磁碟檔仍有 /MIR（目的端 R:\CloudData\...，非 DropboxRealSync） |
| 29 | (空行) | 無可核對事實 | - | - |  |
| 30 | ### `pull-scripts.ps1` | 無可核對事實 | - | - | heading |
| 31 | ```powershell | 無可核對事實 | - | - | fence open |
| 32 | $src = "<DROPBOX-REAL-ROOT>\G… | 過時或缺漏 | pull-scripts.ps1 | F-08 | 磁碟檔無此行或內容不同（置換/刪除）；另於其後缺 3 行（F-08） |
| 33 | $dst = "D:\Dropbox\ImageShare\Dropbo… | 相符 | pull-scripts.ps1 | - | 與磁碟檔逐行相同 |
| 34 | $logFile = "<CLAUDECODE-ROOT>\work-scrip… | 過時或缺漏 | pull-scripts.ps1 | F-08 | 磁碟檔無此行或內容不同（置換/刪除）；另於其後缺 2 行（F-08） |
| 35 | robocopy $src $dst /E /XO /MT:2 /R:1… | 相符 | pull-scripts.ps1 | - | 與磁碟檔逐行相同 |
| 36 |   /XD "<DROPBOX-REAL-ROOT>\Ga… | 過時或缺漏 | pull-scripts.ps1 | F-08 | 磁碟檔無此行或內容不同（置換/刪除）；另於其後缺 1 行（F-08） |
| 37 |   "/LOG+:$logFile" | 相符 | pull-scripts.ps1 | - | 與磁碟檔逐行相同 |
| 38 | ``` | 無可核對事實 | - | - | fence close |
| 39 | 刻意**不用** `/MIR`（拉回方向若鏡像刪除，遠端刪一個檔會連本機… | 相符 | pull-scripts.ps1 | - | 無 /MIR、/XO、/XD 排除 0AutoLog 三點皆與磁碟檔一致 |
| 40 | (空行) | 無可核對事實 | - | - |  |
| 41 | ### `sync-both.ps1`（v1.1.0 新增：合併推送+拉… | 無可核對事實 | - | - | heading |
| 42 | ```powershell | 過時或缺漏 | - | F-09 | 缺漏：此行之後（fence 開頭行則為區塊首行前）缺 2 行磁碟檔內容 |
| 43 | $toolDir = "<CLAUDECODE-ROOT>\work-scrip… | 相符 | sync-both.ps1 | - | 與磁碟檔逐行相同 |
| 44 | & "$toolDir\push-log.ps1" | 相符 | sync-both.ps1 | - | 與磁碟檔逐行相同 |
| 45 | & "$toolDir\pull-scripts.ps1" | 相符 | sync-both.ps1 | - | 與磁碟檔逐行相同 |
| 46 | ``` | 無可核對事實 | - | - | fence close |
| 47 | 同一個 PowerShell 行程內依序呼叫，不需要巢狀兩層 `_run… | 相符 | sync-both.ps1 | - | 依序呼叫 push→pull 與磁碟檔一致 |
| 48 | (空行) | 無可核對事實 | - | - |  |
| 49 | ### `_run-hidden.vbs`（給所有 ps1 共用的隱形啟… | 無可核對事實 | - | - | heading |
| 50 | ```vbscript | 無可核對事實 | - | - | fence open |
| 51 | Set args = WScript.Arguments | 相符 | _run-hidden.vbs | - | 區塊與磁碟檔逐行相同（見 block diff） |
| 52 | Set shell = CreateObject("WScript.Sh… | 相符 | _run-hidden.vbs | - | 區塊與磁碟檔逐行相同（見 block diff） |
| 53 | shell.Run "powershell.exe -NoProfile… | 相符 | _run-hidden.vbs | - | 區塊與磁碟檔逐行相同（見 block diff） |
| 54 | ``` | 無可核對事實 | - | - | fence close |
| 55 | 第二參數 `0`＝視窗樣式隱藏且不啟用/不搶焦點，第三參數 `True`… | 相符 | _run-hidden.vbs | - | 視窗樣式 0、同步等待 True 與磁碟檔一致；「唯一保證」為作者斷言（無可核對事實部分未採信亦未改） |
| 56 | (空行) | 無可核對事實 | - | - |  |
| 57 | ### `register-tasks.ps1`（建立/重建兩個 Tas… | 無可核對事實 | - | - | heading |
| 58 | ```powershell | 過時或缺漏 | - | F-10 | 缺漏：此行之後（fence 開頭行則為區塊首行前）缺 3 行磁碟檔內容 |
| 59 | $toolDir = "<CLAUDECODE-ROOT>\work-scrip… | 相符 | register-tasks.ps1 | - | 與磁碟檔逐行相同 |
| 60 | $vbs = "$toolDir\_run-hidden.vbs" | 相符 | register-tasks.ps1 | - | 與磁碟檔逐行相同 |
| 61 | (空行) | 相符 | register-tasks.ps1 | - | 與磁碟檔逐行相同 |
| 62 | function Register-BridgeTask { | 相符 | register-tasks.ps1 | - | 與磁碟檔逐行相同 |
| 63 |     param([string]$Name, [string]$Ps… | 相符 | register-tasks.ps1 | - | 與磁碟檔逐行相同 |
| 64 | (空行) | 相符 | register-tasks.ps1 | - | 與磁碟檔逐行相同 |
| 65 |     Unregister-ScheduledTask -TaskNa… | 相符 | register-tasks.ps1 | - | 與磁碟檔逐行相同 |
| 66 | (空行) | 相符 | register-tasks.ps1 | - | 與磁碟檔逐行相同 |
| 67 |     $action = New-ScheduledTaskActio… | 相符 | register-tasks.ps1 | - | 與磁碟檔逐行相同 |
| 68 |         -Argument "`"$vbs`" `"$toolD… | 相符 | register-tasks.ps1 | - | 與磁碟檔逐行相同 |
| 69 |     # [TimeSpan]::MaxValue overflows… | 過時或缺漏 | register-tasks.ps1 | F-11 | 磁碟檔無此行或內容不同（置換/刪除） |
| 70 |     # actually hit during real valid… | 過時或缺漏 | register-tasks.ps1 | F-11 | 磁碟檔無此行或內容不同（置換/刪除）；另於其後缺 2 行（F-11） |
| 71 |     $trigger = New-ScheduledTaskTrig… | 相符 | register-tasks.ps1 | - | 與磁碟檔逐行相同 |
| 72 |         -RepetitionInterval (New-Tim… | 相符 | register-tasks.ps1 | - | 與磁碟檔逐行相同 |
| 73 |         -RepetitionDuration (New-Tim… | 相符 | register-tasks.ps1 | - | 與磁碟檔逐行相同 |
| 74 |     $settings = New-ScheduledTaskSet… | 相符 | register-tasks.ps1 | - | 與磁碟檔逐行相同 |
| 75 |         -ExecutionTimeLimit (New-Tim… | 相符 | register-tasks.ps1 | - | 與磁碟檔逐行相同 |
| 76 | (空行) | 相符 | register-tasks.ps1 | - | 與磁碟檔逐行相同 |
| 77 |     Register-ScheduledTask -TaskName… | 相符 | register-tasks.ps1 | - | 與磁碟檔逐行相同 |
| 78 |         -Description "dropbox-game-b… | 相符 | register-tasks.ps1 | - | 與磁碟檔逐行相同 |
| 79 | } | 相符 | register-tasks.ps1 | - | 與磁碟檔逐行相同 |
| 80 | (空行) | 相符 | register-tasks.ps1 | - | 與磁碟檔逐行相同 |
| 81 | Register-BridgeTask -Name "GameLogBr… | 相符 | register-tasks.ps1 | - | 與磁碟檔逐行相同 |
| 82 | Register-BridgeTask -Name "GameLogBr… | 過時或缺漏 | register-tasks.ps1 | F-10 | 缺漏：此行之後（fence 開頭行則為區塊首行前）缺 2 行磁碟檔內容 |
| 83 | ``` | 無可核對事實 | - | - | fence close |
| 84 | `-MultipleInstances IgnoreNew`＝上一輪還沒… | 過時或缺漏 | register-tasks.ps1:-Priority 7; Export-ScheduledTask XML (無 <Priority>) | F-12 | 「Priority 7＝低於預設」：XML 無 <Priority> 元素（預設值），宣稱與實況不一致；IgnoreNew 與 Pull 延後 1 分鐘（StartBoundary 17:55:11 vs 17:56:12）相符。→ 契約 Background 已定 defer |
| 85 | (空行) | 無可核對事實 | - | - |  |
| 86 | ### 立即手動觸發捷徑（`.lnk`） | 無可核對事實 | - | - |  |
| 87 | - **工具資料夾內**（`<CLAUDECODE-ROOT>\work-scr… | 相符 | lnk×4 | - | 工具資料夾 3 個 .lnk（立即推送Log／立即拉回Script／立即同步Game）存在 |
| 88 | - **桌面**：只放**一個**合併捷徑 `立即同步Game.lnk`… | 相符 | lnk×4 | - | 桌面僅 1 個 立即同步Game.lnk，Arguments 指向 sync-both.ps1 |
| 89 | (空行) | 無可核對事實 | - | - |  |
| 90 | 建立方式（`WScript.Shell.CreateShortcut`）… | 無可核對事實 | - | - |  |
| 91 | ```powershell | 無可核對事實 | - | - |  |
| 92 | $toolDir = "<CLAUDECODE-ROOT>\work-scrip… | 相符 | lnk×4 | - | Arguments／WorkingDirectory 與 .lnk 屬性一致；TargetPath 'wscript.exe' 解析為 C:\Windows\system32\wscript.exe |
| 93 | $vbs = "$toolDir\_run-hidden.vbs" | 相符 | lnk×4 | - | Arguments／WorkingDirectory 與 .lnk 屬性一致；TargetPath 'wscript.exe' 解析為 C:\Windows\system32\wscript.exe |
| 94 | $shell = New-Object -ComObject WScri… | 相符 | lnk×4 | - | Arguments／WorkingDirectory 與 .lnk 屬性一致；TargetPath 'wscript.exe' 解析為 C:\Windows\system32\wscript.exe |
| 95 | (空行) | 無可核對事實 | - | - |  |
| 96 | function New-BridgeShortcut { | 相符 | lnk×4 | - | Arguments／WorkingDirectory 與 .lnk 屬性一致；TargetPath 'wscript.exe' 解析為 C:\Windows\system32\wscript.exe |
| 97 |     param([string]$Path, [string]$Ps… | 相符 | lnk×4 | - | Arguments／WorkingDirectory 與 .lnk 屬性一致；TargetPath 'wscript.exe' 解析為 C:\Windows\system32\wscript.exe |
| 98 |     $sc = $shell.CreateShortcut($Pat… | 相符 | lnk×4 | - | Arguments／WorkingDirectory 與 .lnk 屬性一致；TargetPath 'wscript.exe' 解析為 C:\Windows\system32\wscript.exe |
| 99 |     $sc.TargetPath = "wscript.exe" | 相符 | lnk×4 | - | Arguments／WorkingDirectory 與 .lnk 屬性一致；TargetPath 'wscript.exe' 解析為 C:\Windows\system32\wscript.exe |
| 100 |     $sc.Arguments = "`"$vbs`" `"$too… | 相符 | lnk×4 | - | Arguments／WorkingDirectory 與 .lnk 屬性一致；TargetPath 'wscript.exe' 解析為 C:\Windows\system32\wscript.exe |
| 101 |     $sc.WorkingDirectory = $toolDir | 相符 | lnk×4 | - | Arguments／WorkingDirectory 與 .lnk 屬性一致；TargetPath 'wscript.exe' 解析為 C:\Windows\system32\wscript.exe |
| 102 |     $sc.Save() | 相符 | lnk×4 | - | Arguments／WorkingDirectory 與 .lnk 屬性一致；TargetPath 'wscript.exe' 解析為 C:\Windows\system32\wscript.exe |
| 103 | } | 相符 | lnk×4 | - | Arguments／WorkingDirectory 與 .lnk 屬性一致；TargetPath 'wscript.exe' 解析為 C:\Windows\system32\wscript.exe |
| 104 | (空行) | 無可核對事實 | - | - |  |
| 105 | New-BridgeShortcut -Path "$toolDir\立… | 相符 | lnk×4 | - | Arguments／WorkingDirectory 與 .lnk 屬性一致；TargetPath 'wscript.exe' 解析為 C:\Windows\system32\wscript.exe |
| 106 | $desktop = [Environment]::GetFolderP… | 相符 | lnk×4 | - | Arguments／WorkingDirectory 與 .lnk 屬性一致；TargetPath 'wscript.exe' 解析為 C:\Windows\system32\wscript.exe |
| 107 | New-BridgeShortcut -Path "$desktop\立… | 相符 | lnk×4 | - | Arguments／WorkingDirectory 與 .lnk 屬性一致；TargetPath 'wscript.exe' 解析為 C:\Windows\system32\wscript.exe |
| 108 | ``` | 無可核對事實 | - | - |  |
| 109 | (空行) | 無可核對事實 | - | - |  |
| 110 | ## 使用方法 | 無可核對事實 | - | - |  |
| 111 | - **自動**：`GameLogBridge_Push` 每 2 分鐘… | 過時或缺漏 | Export-ScheduledTask XML Push (Interval PT10M) | F-13 | 「Push 每 2 分鐘」；XML 為 PT10M（v1.3.0 起每 10 分鐘） |
| 112 | - **立即手動同步（桌面）**：雙擊桌面「立即同步Game.lnk」，… | 相符 | lnk×4 | - | 桌面捷徑→sync-both.ps1 |
| 113 | - **立即單獨觸發某一方向（除錯用）**：到工具資料夾內雙擊「立即推送… | 相符 | lnk×4 | - | 工具資料夾捷徑存在 |
| 114 | - **除錯用直接執行**： | 無可核對事實 | - | - |  |
| 115 |   ```powershell | 無可核對事實 | - | - |  |
| 116 |   powershell -ExecutionPolicy Bypass… | 相符 | push-log.ps1/pull-scripts.ps1/sync-both.ps1 | - | 被呼叫的腳本檔存在於該路徑 |
| 117 |   powershell -ExecutionPolicy Bypass… | 相符 | push-log.ps1/pull-scripts.ps1/sync-both.ps1 | - | 被呼叫的腳本檔存在於該路徑 |
| 118 |   powershell -ExecutionPolicy Bypass… | 相符 | push-log.ps1/pull-scripts.ps1/sync-both.ps1 | - | 被呼叫的腳本檔存在於該路徑 |
| 119 |   ``` | 無可核對事實 | - | - |  |
| 120 | - **手動觸發已註冊的排程本身**：`schtasks /run /t… | 相符 | Export-ScheduledTask XML Push (URI \GameLogBridge_Push) | - | 排程名稱存在 |
| 121 | (空行) | 無可核對事實 | - | - |  |
| 122 | ## 使用限制 | 無可核對事實 | - | - |  |
| 123 | - 兩條路徑完全寫死在這台家用機，不可攜帶到其他機器，因此不進 work… | 無可核對事實 | - | - |  |
| 124 | - 拉回方向即使有 `/XO` 保護，仍建議避免在「同一個檔案本機正在編… | 相符 | pull-scripts.ps1 | - | /XO 存在 |
| 125 | - `Keep` 子資料夾（含密碼等敏感資訊）會被推送到 Dropbox… | 過時或缺漏 | push-log.ps1:$dst; wiki:113 | F-14 | Keep 被推送到 DropboxRealSync；實際為 /MIR 鏡像到 R:\CloudData\...\Ankulua\0AutoLog（含 Keep） |
| 126 | - 不處理 Dropbox 客戶端本身跟雲端的同步穩定性（DbxSvc … | 無可核對事實 | - | - |  |
| 127 | - `sync-both.ps1` 是「依序」執行，不是平行——拉回會等… | 相符 | sync-both.ps1 | - | 依序執行 |
| 128 | (空行) | 無可核對事實 | - | - |  |
| 129 | ## 功能範圍 | 無可核對事實 | - | - |  |
| 130 | **涵蓋**：`Ankulua\0AutoLog` 單向推送、`Game… | 過時或缺漏 | push-log.ps1 (step 2 NAS 封存) | F-15 | 「涵蓋」清單未列 NAS 封存（push-log.ps1 步驟 2，CHANGELOG v1.2.0 起），而本檔 L26 已有說明；僅補一句 |
| 131 | **不涵蓋**：Sikulix-new 那邊的 log/debug.lo… | 無可核對事實 | - | - |  |
| 132 | (空行) | 無可核對事實 | - | - |  |
| 133 | ## 相關資產 | 無可核對事實 | - | - |  |
| 134 | - `work-script\game-log-query\`：唯讀查詢… | 無可核對事實 | - | - | game-log-query 資料夾存在（ls 驗證），但不在 8 個來源內 |
| 135 | - memory `home/project_sikulix_game_… | 無可核對事實 | - | - |  |

## 二、發現清單（每個「過時或缺漏」皆有 id 與處置）

| id | 舊檔行號 | 事實（來源） | disposition | 預定修法（O2） |
|---|---|---|---|---|
| F-01 | 4 | 目的端寫成 `<DROPBOX-REAL-ROOT>\Game\`；wiki:113 與兩支腳本為 `<NAS-DROPBOX-ROOT>\Game\`（`D:\DropboxRealSync` 是舊死路徑） | fix | 目的端改為 `<NAS-DROPBOX-ROOT>\Game\`，名稱改「NAS Cloud Sync 同步資料夾」 |
| F-02 | 6 | 推送目的端；`push-log.ps1` `$dst`＝`<NAS-DROPBOX-ROOT>\Game\Ankulua\0AutoLog`，`/MIR` | fix | 改寫為鏡像到該 `R:\` 路徑 |
| F-03 | 7 | 拉回來源；`pull-scripts.ps1` `$src`＝`<NAS-DROPBOX-ROOT>\Game` | fix | 來源改為該 `R:\` 路徑 |
| F-04 | 9 | 「不寫入任何 .sikuli/.py」vs 拉回 `/E /XO` 會把較新的 .py 複製進運作資料夾 | defer | 不改：v1.0.0 起既有措辭，非路徑漂移，語意由作者裁決；記入 `O1_out_of_scope.md` |
| F-05 | 14–20（錨點 14、16、17、20；區塊 15–24） | push-log 區塊缺磁碟檔的 2 行標頭註解、`$dst`、步驟 1 `/MIR` 及註解、步驟 2 註解、空行；`$logFile` 路徑不同 | fix | 區塊整段換成磁碟檔內容 |
| F-06 | 26 | 說明文只談 NAS 封存；漏寫步驟 1 `/MIR` 鏡像與其「不可移除」「頻率 10 分鐘」註解 | fix | 補一句 `/MIR` 說明（取自腳本註解，不加推論） |
| F-07 | 28 | 「v1.3.0 起已移除 DropboxRealSync 鏡像段」易誤讀為已無鏡像；磁碟檔仍有 `/MIR` 到 `R:\CloudData\...` | fix | 改寫為：v1.3.0 移除的是指向 `D:\DropboxRealSync` 的舊鏡像段；現行 `/MIR` 目的端為 `R:\CloudData\...`（見步驟 1） |
| F-08 | 31–37（錨點 32、34、36） | pull 區塊 `$src`、`$logFile`、`/XD` 路徑為舊值；缺 2 行標頭註解與空行 | fix | 區塊整段換成磁碟檔內容 |
| F-09 | 42（錨點） | sync-both 區塊缺 2 行標頭註解 | fix | 區塊整段換成磁碟檔內容 |
| F-10 | 58、82（錨點） | register-tasks 區塊缺 3 行標頭註解與結尾 `Write-Output "Registered: ..."` | fix | 區塊整段換成磁碟檔內容 |
| F-11 | 69–70 | register-tasks 區塊第 2 組註解文字與磁碟檔不同 | fix | 同上（區塊整段換成磁碟檔內容） |
| F-12 | 84 | 「`-Priority 7`＝低於預設」：Export XML 沒有 `<Priority>`（等於預設值），宣稱與實況不一致 | defer | 不改：契約 Background 已列 defer；記入 `O1_out_of_scope.md` |
| F-13 | 111 | 「Push 每 2 分鐘」；兩份 XML `Repetition/Interval`＝`PT10M` | fix | 改為「每 10 分鐘」（Push、Pull 皆是） |
| F-14 | 125 | Keep 被推送到 DropboxRealSync；實際 `/MIR` 鏡像到 `R:\CloudData\...\Ankulua\0AutoLog`（含 Keep，會上雲） | fix | 路徑改為 `R:\CloudData\...`，保留「使用者明確選擇」原句 |
| F-15 | 130 | 「涵蓋」未列 NAS 封存（push-log 步驟 2，CHANGELOG v1.2.0 起） | fix | 補「NAS 封存（`/MOV /MINAGE:1`）」一語 |

## 三、強制涵蓋區域核對（O1 (4)）

| 區域 | 對應發現／反證 |
|---|---|
| L4、L6、L7 | F-01、F-02、F-03 |
| L13–25 | F-05（L14／16／17／20 錨點） |
| L26 | F-06 |
| L28 | F-07 |
| L31–38 | F-08（L32／34／36） |
| L41–47 | F-09（L42）；L47 為「相符」，反證＝`sync-both.ps1` 的 `& "$toolDir\push-log.ps1"` 後接 `pull-scripts.ps1`（`O1_sources.txt` 逐字） |
| L57–83 | F-10（L58、L82）、F-11（L69–70） |
| L111 | F-13 |
| L125 | F-14 |
