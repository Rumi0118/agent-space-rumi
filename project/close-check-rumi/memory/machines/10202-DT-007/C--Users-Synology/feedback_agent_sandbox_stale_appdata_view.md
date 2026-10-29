---
name: feedback-agent-sandbox-stale-appdata-view
description: 這個 Claude Code session（含所有 Bash/PowerShell 工具呼叫）疑似跑在 Claude Desktop 自己的 Windows 沙盒虛擬檔案系統裡，導致我用工具查 %APPDATA% 底下的檔案可能查到卡住的舊影子副本，不是真正即時狀態
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 14ca7e1b-7df2-405a-9f93-07debcc63f67
  modified: 2026-07-31T01:55:26.611Z
---

## 現象

在這台機器（10202-DT-007，帳號 Synology）上，用 Bash/PowerShell/Read 工具查
`%APPDATA%\<某 app 識別碼>\...` 底下的檔案（例如 `claude-usage-monitor` 的
`usage.sqlite3`），修改時間可能**長時間卡在某個舊的時間點不動**，即使實際上
那個 app 的真實視窗程式明明剛剛才成功寫入過。

2026-07-31 實測：透過 Bash/PowerShell 查 `usage.sqlite3` 的 mtime 一路卡在
`07/31 02:15`，即使程式明確已經又跑了好幾次成功的 refresh（log 也證實了）。
請使用者直接用 **File Explorer**（完全不透過我）打開同一個路徑
`%APPDATA%\com.rumilu.claudeusagemonitor` 確認，Explorer 顯示的修改時間卻是
**剛剛的即時時間**——證實程式本身完全正常，是我自己工具查到的視圖是舊的。

## 根因（推測，未 100% 逆向證實，但高度吻合證據）

在 `AppData\Local\Packages\Claude_pzs8sxrjxfjjc\LocalCache\` 底下發現了
`npm-cache`、`pip\cache`、`vcpkg\archives`、`tauri\NSIS`、`tauri\WixTools314`
這些**明顯是本 session 建置專案用到的工具快取**——代表這整個 Claude Code
session（含每一次 Bash/PowerShell 工具呼叫）疑似是跑在 **Claude Desktop 自己
的 Windows AppContainer 沙盒虛擬檔案系統**裡的。

Windows 對沙盒內程式存取 `%APPDATA%` 這類共用資料夾的行為：**讀取通常會穿透
看到真正的檔案**，但沙盒內程式對同一路徑做開啟/查詢動作時，Windows 可能在背
後悄悄接到一份獨立的虛擬 shadow 副本，而且完全不會告知。也在
`Claude_pzs8sxrjxfjjc\LocalCache\Roaming\<app 識別碼>\` 底下找到一份跟真實
Roaming 路徑內容一模一樣（但同樣卡住不動）的鏡像副本，強化了這個推測。

## Why

一旦誤信自己工具查到的「舊」狀態，會導致誤判某個正常運作的程式「壞了」，浪費
大量時間做無謂的程式碼層級除錯（2026-07-31 這次花了非常多輪工具呼叫去查一個
根本不存在的 DB 寫入 bug）。

## How to apply

- 之後只要需要判斷「這台機器上某個 Windows 應用程式的 AppData 檔案是不是**剛
  剛真的被寫入過**」這種即時性問題時，**不要只信自己 Bash/PowerShell/Read 工
  具查到的 mtime/內容**——先用這個線索交叉檢查，若懷疑卡住，直接請使用者用
  File Explorer（或使用者自己開的、非我呼叫的終端機）確認一次。
- 兩者不一致時，以使用者自己開的視窗（Explorer / 他自己的終端機）為準,不要
  堅持己見。
- 這不只影響 `claude-usage-monitor` 這一個專案，是**這台機器上任何 AppData
  路徑**都可能受影響的通用現象，未來遇到類似「程式明明有動作但我查到的檔案
  沒變」的情況，優先懷疑這個，而不是先假設程式本身有 bug。
