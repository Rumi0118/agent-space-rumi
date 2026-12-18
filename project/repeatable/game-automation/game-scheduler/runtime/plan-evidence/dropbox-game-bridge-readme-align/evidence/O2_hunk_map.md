# O2(f) hunk 對照（舊檔行號；git diff --no-index --patience -U0，兩邊皆去 \r；core.autocrlf=false 以免 git 自行改行尾）

來源：evidence/README.before.md（135 行）→ work-script/dropbox-game-bridge/README.md（155 行）。

```
--- a/readme_before_lf.txt
+++ b/readme_after_lf.txt
@@ -4 +4 @@
@@ -6,2 +6,2 @@
@@ -14,0 +15,2 @@
@@ -16 +18,2 @@ $src     = "<DROPBOX-ROOT>\Game\Ankulua\0AutoLog"
@@ -17,0 +21,6 @@ $logFile = "<WORK-SCRIPT>\dropbox-game-bridge\push-log_run.log"
@@ -20,0 +30 @@ $srcDetail = "$src\Detail"
@@ -26 +36 @@ if (Test-Path $nasRecord) {
@@ -28 +38 @@ if (Test-Path $nasRecord) {
@@ -32 +42,3 @@ if (Test-Path $nasRecord) {
@@ -34 +46,2 @@ $dst = "<DROPBOX-ROOT>\Game"
@@ -36 +49 @@ robocopy $src $dst /E /XO /MT:2 /R:1 /W:2 /NFL /NDL /NP /NJH /NJS `
@@ -42,0 +56,2 @@ robocopy $src $dst /E /XO /MT:2 /R:1 /W:2 /NFL /NDL /NP /NJH /NJS `
@@ -58,0 +74,3 @@ shell.Run "powershell.exe -NoProfile -ExecutionPolicy Bypass -File """ & args(0)
@@ -69,2 +87,2 @@ function Register-BridgeTask {
@@ -82,0 +101,2 @@ Register-BridgeTask -Name "GameLogBridge_Pull" -Ps1 "pull-scripts.ps1" -Interval
@@ -111 +131 @@ New-BridgeShortcut -Path "$desktop\立即同步Game.lnk" -Ps1 "sync-both.ps1"
@@ -125 +145 @@ New-BridgeShortcut -Path "$desktop\立即同步Game.lnk" -Ps1 "sync-both.ps1"
@@ -130 +150 @@ New-BridgeShortcut -Path "$desktop\立即同步Game.lnk" -Ps1 "sync-both.ps1"
```

完整 hunk 內容：
```diff
@@ -4 +4 @@
-在「腳本運作資料夾」(`<DROPBOX-ROOT>\Game\`) 與「Dropbox 實際同步資料夾」(`<DROPBOX-REAL-ROOT>\Game\`) 之間做兩條獨立的單向橋接，取代 2026-07-24 因造成 Ankulua/Nox 當機而移除的「寫在 RebootV4.py 執行緒裡的 robocopy /MIR」做法：
+在「腳本運作資料夾」(`<DROPBOX-ROOT>\Game\`) 與「NAS Cloud Sync 同步資料夾」(`<NAS-DROPBOX-ROOT>\Game\`) 之間做兩條獨立的單向橋接，取代 2026-07-24 因造成 Ankulua/Nox 當機而移除的「寫在 RebootV4.py 執行緒裡的 robocopy /MIR」做法：
@@ -6,2 +6,2 @@
-- **推送（out）**：`Ankulua\0AutoLog`（含 Detail、含 Keep）→ DropboxRealSync 鏡像，供離家用手機看 log。
-- **拉回（in）**：DropboxRealSync 的 `Game`（排除 `Ankulua\0AutoLog`）→ 運作資料夾，供偶爾遠端改稿/圖片同步回本機，只在來源比本機新時才複製（`/XO`），不會蓋掉正在本機工作中的檔案。
+- **推送（out）**：`Ankulua\0AutoLog`（含 Detail、含 Keep）→ `<NAS-DROPBOX-ROOT>\Game\Ankulua\0AutoLog` 鏡像（`/MIR`），供離家用手機看 log。
+- **拉回（in）**：`<NAS-DROPBOX-ROOT>\Game`（排除 `Ankulua\0AutoLog`）→ 運作資料夾，供偶爾遠端改稿/圖片同步回本機，只在來源比本機新時才複製（`/XO`），不會蓋掉正在本機工作中的檔案。
@@ -14,0 +15,2 @@
+# push-log.ps1
+# See README.md for full explanation of flags and design rationale.
@@ -16 +18,2 @@ $src     = "<DROPBOX-ROOT>\Game\Ankulua\0AutoLog"
-$logFile = "<WORK-SCRIPT>\dropbox-game-bridge\push-log_run.log"
+$dst     = "<NAS-DROPBOX-ROOT>\Game\Ankulua\0AutoLog"
+$logFile = "<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\push-log_run.log"
@@ -17,0 +21,6 @@ $logFile = "<WORK-SCRIPT>\dropbox-game-bridge\push-log_run.log"
+# 1. 鏡像（MIR）— <NAS-DROPBOX-ROOT>（NAS Cloud Sync 監控路徑）→ Dropbox cloud → 手機
+# ⚠️ 此步驟是今日 log 遠端可視性的唯一路徑，不可移除
+# 頻率由 Task Scheduler 控制（現為每 10 分鐘），2 分鐘時頻繁上傳會導致 NAS Cloud Sync auth 被撤銷
+robocopy $src $dst /MIR /MT:2 /R:1 /W:2 /NFL /NDL /NP /NJH /NJS "/LOG+:$logFile"
+
+# 2. NAS 封存（MOV）— Detail 先於主目錄（⛔ 不可移除 /MINAGE:1）
@@ -20,0 +30 @@ $srcDetail = "$src\Detail"
+
@@ -26 +36 @@ if (Test-Path $nasRecord) {
-`/MOV /MINAGE:1`＝只搬昨日（含）以前的舊 log，今日 log 留在 Dropbox 供遠端瀏覽；Detail 先搬、主目錄後搬，避免抓到半寫子檔案；`Test-Path` 守門確保 NAS 不通時靜默跳過。
+步驟 1 `/MIR`＝把整個 `0AutoLog` 鏡像到 `<NAS-DROPBOX-ROOT>\Game\Ankulua\0AutoLog`（NAS Cloud Sync 監控路徑→Dropbox cloud→手機），是今日 log 遠端可視的唯一路徑，不可移除；頻率由 Task Scheduler 控制（現為每 10 分鐘），過頻上傳會導致 NAS Cloud Sync auth 被撤銷。步驟 2 `/MOV /MINAGE:1`＝只搬昨日（含）以前的舊 log，今日 log 留在 Dropbox 供遠端瀏覽；Detail 先搬、主目錄後搬，避免抓到半寫子檔案；`Test-Path` 守門確保 NAS 不通時靜默跳過。
@@ -28 +38 @@ if (Test-Path $nasRecord) {
-（v1.3.0 起已移除原有的 DropboxRealSync 鏡像段——該目錄未連接任何 Dropbox 客戶端，每次執行為死程式碼。）
+（v1.3.0 移除的是指向 `D:\DropboxRealSync` 的舊鏡像段——該目錄未連接任何 Dropbox 客戶端，每次執行為死程式碼；現行步驟 1 的 `/MIR` 目的端是 `<NAS-DROPBOX-ROOT>\Game\Ankulua\0AutoLog`，不是被移除的那一段。）
@@ -32 +42,3 @@ if (Test-Path $nasRecord) {
-$src = "<DROPBOX-REAL-ROOT>\Game"
+# pull-scripts.ps1
+# See README.md for full explanation of flags and design rationale.
+$src = "<NAS-DROPBOX-ROOT>\Game"
@@ -34 +46,2 @@ $dst = "<DROPBOX-ROOT>\Game"
-$logFile = "<WORK-SCRIPT>\dropbox-game-bridge\pull-scripts_run.log"
+$logFile = "<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\pull-scripts_run.log"
+
@@ -36 +49 @@ robocopy $src $dst /E /XO /MT:2 /R:1 /W:2 /NFL /NDL /NP /NJH /NJS `
-  /XD "<DROPBOX-REAL-ROOT>\Game\Ankulua\0AutoLog" `
+  /XD "<NAS-DROPBOX-ROOT>\Game\Ankulua\0AutoLog" `
@@ -42,0 +56,2 @@ robocopy $src $dst /E /XO /MT:2 /R:1 /W:2 /NFL /NDL /NP /NJH /NJS `
+# sync-both.ps1
+# Runs push then pull sequentially. See README.md for design rationale.
@@ -58,0 +74,3 @@ shell.Run "powershell.exe -NoProfile -ExecutionPolicy Bypass -File """ & args(0)
+# register-tasks.ps1
+# Idempotent: unregisters same-named tasks before recreating.
+# See README.md for full explanation of each setting.
@@ -69,2 +87,2 @@ function Register-BridgeTask {
-    # [TimeSpan]::MaxValue overflows the Task Scheduler XML duration schema (HRESULT 0x80041318,
-    # actually hit during real validation) -- 3650 days (~10 years) is effectively indefinite and valid.
+    # [TimeSpan]::MaxValue overflows the Task Scheduler XML duration schema (HRESULT 0x80041318).
+    # 3650 days (~10 years) is effectively indefinite for this tool and stays within the valid range.
@@ -82,0 +101,2 @@ Register-BridgeTask -Name "GameLogBridge_Pull" -Ps1 "pull-scripts.ps1" -Interval
+
+Write-Output "Registered: GameLogBridge_Push (every 10 min), GameLogBridge_Pull (every 10 min, +1 min offset)"
@@ -111 +131 @@ New-BridgeShortcut -Path "$desktop\立即同步Game.lnk" -Ps1 "sync-both.ps1"
-- **自動**：`GameLogBridge_Push` 每 2 分鐘、`GameLogBridge_Pull` 每 10 分鐘，登入期間持續執行（跟桌面捷徑無關，各自獨立運作）。
+- **自動**：`GameLogBridge_Push` 與 `GameLogBridge_Pull` 皆每 10 分鐘，登入期間持續執行（跟桌面捷徑無關，各自獨立運作）。
@@ -125 +145 @@ New-BridgeShortcut -Path "$desktop\立即同步Game.lnk" -Ps1 "sync-both.ps1"
-- `Keep` 子資料夾（含密碼等敏感資訊）會被推送到 DropboxRealSync（即會上雲端），這是使用者明確選擇的決策，不是預設安全建議。
+- `Keep` 子資料夾（含密碼等敏感資訊）會被 `/MIR` 鏡像到 `<NAS-DROPBOX-ROOT>\Game\Ankulua\0AutoLog`（即會上雲端），這是使用者明確選擇的決策，不是預設安全建議。
@@ -130 +150 @@ New-BridgeShortcut -Path "$desktop\立即同步Game.lnk" -Ps1 "sync-both.ps1"
-**涵蓋**：`Ankulua\0AutoLog` 單向推送、`Game`(排除0AutoLog) 單向拉回、排程自動觸發、手動立即觸發（桌面合併版+工具資料夾內個別方向版）。
+**涵蓋**：`Ankulua\0AutoLog` 單向推送（含 NAS 封存 `/MOV /MINAGE:1`）、`Game`(排除0AutoLog) 單向拉回、排程自動觸發、手動立即觸發（桌面合併版+工具資料夾內個別方向版）。
```
