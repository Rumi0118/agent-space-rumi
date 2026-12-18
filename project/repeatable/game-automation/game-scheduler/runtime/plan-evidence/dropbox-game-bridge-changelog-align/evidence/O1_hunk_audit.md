# O1 部分 B — 五支腳本 git 歷史 hunk 稽核（2026-10-14）

範圍命令與原始輸出：`O1_hunk_source.txt`（`grep -c '^@@'` = 15；各 commit 的 hunk 數：c6237d6＝4、077bce7＝1、690e8c4＝3、2db121a＝7）。commit 完整訊息：`O1_sources.txt` 來源 1。

「涵蓋」判準：實質改動（路徑、頻率、旗標、檔案新增）在條目文字中找得到對應敘述；僅註解／空白者標「僅註解」、不標涵蓋。

| # | commit | 檔案 | hunk 標頭 | 改了什麼 | CHANGELOG 涵蓋 | finding／disposition |
|---:|---|---|---|---|---|---|
| 1 | c6237d6 | `_run-hidden.vbs` | `@@ -0,0 +1,3 @@` | 新增檔：以 `shell.Run … , 0, True` 隱藏視窗執行 PowerShell | 涵蓋：v1.0.0 L25（VBScript 隱形視窗包裝）、L29（1 支隱形啟動器） | — |
| 2 | c6237d6 | `pull-scripts.ps1` | `@@ -0,0 +1,9 @@` | 新增檔：`$src=<DROPBOX-REAL-ROOT>\Game`、robocopy `/E /XO`、`/XD` 0AutoLog | 涵蓋：v1.0.0 L25（拉回 script／圖片進）、L29（2 支 robocopy 腳本） | — |
| 3 | c6237d6 | `push-log.ps1` | `@@ -0,0 +1,7 @@` | 新增檔：`robocopy $src $dst /MIR` 到 `D:\DropboxRealSync\…` | 涵蓋：v1.0.0 L25（推送 log 出）、L29 | — |
| 4 | c6237d6 | `register-tasks.ps1` | `@@ -0,0 +1,29 @@` | 新增檔：註冊 Push（2 分鐘）、Pull（10 分鐘）排程 | 涵蓋：v1.0.0 L29（1 支排程註冊腳本、2 個排程任務）；Push 2 分鐘見 v1.2.0 L11 | — |
| 5 | 077bce7 | `sync-both.ps1` | `@@ -0,0 +1,5 @@` | 新增檔：依序執行 push-log、pull-scripts | 涵蓋：v1.1.0 L18、L22 | — |
| 6 | 690e8c4 | `push-log.ps1` | `@@ -3,2 +3,2 @@` | `$src`、`$dst` 兩行僅對齊空白 | 僅註解（僅空白） | F-07 accept |
| 7 | 690e8c4 | `push-log.ps1` | `@@ -6,0 +7 @@` | 新增註解行 `# 1. 鏡像（MIR）— DropboxRealSync 同步` | 僅註解 | F-07 accept |
| 8 | 690e8c4 | `push-log.ps1` | `@@ -7,0 +9,10 @@` | 新增 NAS 封存段（Detail 先於主目錄、`Test-Path` 守門、`/MOV /MINAGE:1`） | 涵蓋：v1.2.0 L11、L15 | — |
| 9 | 2db121a | `pull-scripts.ps1` | `@@ -3 +3 @@` | `$src`：`<DROPBOX-REAL-ROOT>\Game` → `<NAS-DROPBOX-ROOT>\Game` | **未涵蓋** | F-01 fix |
| 10 | 2db121a | `pull-scripts.ps1` | `@@ -5 +5 @@` | `$logFile`：`<WORK-SCRIPT>\dropbox-game-bridge\pull-scripts_run.log` → `<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\pull-scripts_run.log` | **未涵蓋** | F-02 fix |
| 11 | 2db121a | `pull-scripts.ps1` | `@@ -8 +8 @@` | `/XD`：`D:\DropboxRealSync\…\0AutoLog` → `<NAS-DROPBOX-ROOT>\Game\Ankulua\0AutoLog` | **未涵蓋** | F-01 fix |
| 12 | 2db121a | `push-log.ps1` | `@@ -4,2 +4,2 @@` | `$dst` → `<NAS-DROPBOX-ROOT>\Game\Ankulua\0AutoLog`；`$logFile` → `<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\push-log_run.log` | **未涵蓋** | F-01 fix、F-02 fix（同一 hunk 含兩件事） |
| 13 | 2db121a | `push-log.ps1` | `@@ -7 +7,3 @@` | 步驟 1 註解改寫為「<NAS-DROPBOX-ROOT>（NAS Cloud Sync 監控路徑）→ Dropbox cloud → 手機」，加「⚠️ … 不可移除」與頻率說明 | 僅註解 | F-06 accept（鏡像步驟仍存在的事實由 F-03 的釐清句涵蓋） |
| 14 | 2db121a | `register-tasks.ps1` | `@@ -26 +26 @@` | Push 的 `-IntervalMinutes 2` → `10` | 涵蓋：v1.3.0 L4（2→10 分鐘） | — |
| 15 | 2db121a | `register-tasks.ps1` | `@@ -29 +29 @@` | `Write-Output` 字串由「Push (every 2 min)」改成「(every 10 min)」 | 涵蓋：v1.3.0 L4（隨 #14 的頻率變更；此為輸出字串，不是註解） | — |

## 統計

- 15 列＝`grep -c '^@@'` 的 15。
- 涵蓋 8（#1 #2 #3 #4 #5 #8 #14 #15）；僅註解 3（#6、#7、#13）；未涵蓋 4（#9、#10、#11、#12）。8 + 3 + 4 = 15。
- 未涵蓋 4 個 hunk 全部 disposition＝fix（F-01：#9、#11、#12；F-02：#10、#12）。

## (5a)(5b)(5c) 強制涵蓋核對

- (5a) `$dst`／`$src`／`/XD` 改指 `R:\CloudData\…` 未被涵蓋：成立 → F-01，disposition fix（無反證）。
- (5b) `$logFile` 搬到 `0AutoLog` 未被涵蓋：成立 → F-02，disposition fix（無反證）。
- (5c) v1.3.0 L4「移除 … 鏡像段落」與現行 `/MIR` 鏡像步驟的落差：成立 → F-03，disposition fix（釐清句）。
