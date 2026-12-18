# O1 部分 A — CHANGELOG.before.md 逐行稽核（2026-10-14）

快照：`CHANGELOG.before.md`（29 行，sha256 `e80bd567…`，與 HEAD blob 一致，見 `O1_snapshot_hash.txt`）。事實來源：`O1_sources.txt`（四項）與 `O1_hunk_source.txt`。

分類規則（執行前即依 Contract 寫定）：與 HEAD／現行腳本或 wiki 矛盾＝「過時或缺漏」；有對應事實可核對且一致＝「相符」；git 與現況都無法核對＝「無可核對事實」。

| 行 | 內容摘要 | 分類 | 對照來源／說明 |
|---:|---|---|---|
| 1 | `# CHANGELOG — dropbox-game-bridge` | 相符 | 目錄名 `work-script/dropbox-game-bridge/` |
| 2 | （空白） | 無可核對事實 | 空白行 |
| 3 | `## v1.3.0 — 2026-08-20` | 無可核對事實 | 標題日期為 session 日期；wiki:322 支持「robocopy 已移除（2026-08-20）」，但 wiki:115 把「2→10 分鐘」標 2026-08-21，與此標題日期衝突，git 無法裁決 → F-05（defer） |
| 4 | v1.3.0 摘要：移除 DropboxRealSync 鏡像段落；Push 2→10 分鐘 | 過時或缺漏 | 「2→10 分鐘」相符（兩份 XML `<Interval>PT10M</Interval>`；2db121a register-tasks hunk）。「移除 … 鏡像段落」依 wiki:322 有依據，但現行 `push-log.ps1` 仍有 `robocopy $src $dst /MIR`（`$dst`＝`R:\CloudData\…`），讀者會誤以為鏡像步驟已不存在 → F-03（fix，於新條目釐清，不改原文） |
| 5 | （空白） | 無可核對事實 | 空白行 |
| 6 | Purpose：排除死程式碼；降頻緩解 NAS Dropbox 認證撤銷；`/MINAGE:1` 不受影響 | 相符 | wiki:115（原因：OAuth re-auth 導致 auth 被撤銷）；push-log.ps1 註解「2 分鐘時頻繁上傳會導致 NAS Cloud Sync auth 被撤銷」；NAS 段 `/MINAGE:1` 仍在 |
| 7 | （空白） | 無可核對事實 | 空白行 |
| 8 | 注意：不影響「今日 log 留在 Dropbox 供遠端瀏覽」，`/MINAGE:1` 仍保留在 NAS 封存段 | 相符 | `push-log.ps1` 步驟 2 兩個 robocopy 皆有 `/MINAGE:1` |
| 9 | （空白） | 無可核對事實 | 空白行。v1.3.0 條目（L3–L8）整體缺漏 F-01、F-02，見下方「缺漏 finding」 |
| 10 | `## v1.2.0 — 2026-07-31` | 無可核對事實 | session 日期；該條目內容於 690e8c4（2026-08-13）才進 git |
| 11 | v1.2.0：push-log 新增 NAS 封存段（/MOV /MINAGE:1），Push 每 2 分鐘 | 相符 | 690e8c4 hunk `@@ -7,0 +9,10 @@` 新增 NAS 段；當時 register-tasks（c6237d6）Push 為 2 分鐘。取代 MoveLog.bat／SikuliX Ending() 的部分無可核對，不影響整行判定 |
| 12 | （空白） | 無可核對事實 | 空白行 |
| 13 | Purpose：Dropbox 容量快滿、MoveLog.bat 只在 session 結束觸發 | 無可核對事實 | 設計動機，git 與現況皆無對應 |
| 14 | （空白） | 無可核對事實 | 空白行 |
| 15 | 設計：Detail 先於主目錄；Test-Path 守門；/MINAGE:1 不可移除 | 相符 | `push-log.ps1` 現況：`$srcDetail` 先於 `$src`、`if (Test-Path $nasRecord)`、`/MINAGE:1`；標題註解「⛔ 不可移除 /MINAGE:1」 |
| 16 | （空白） | 無可核對事實 | 空白行 |
| 17 | `## v1.1.0 — 2026-07-27` | 相符 | 077bce7 commit 日期 2026-07-27 |
| 18 | v1.1.0：新增 sync-both.ps1（依序 push 再 pull）；桌面捷徑合併；工具資料夾內原兩個獨立捷徑保留；排程未改 | 相符 | 077bce7 新增 sync-both.ps1；現況 sync-both.ps1 先 `push-log.ps1` 後 `pull-scripts.ps1`；工具資料夾內有 `立即同步Game.lnk`、`立即拉回Script.lnk`、`立即推送Log.lnk`。桌面捷徑無可核對（不影響判定） |
| 19 | （空白） | 無可核對事實 | 空白行 |
| 20 | Purpose：雙擊一次雙向同步 | 無可核對事實 | 設計動機 |
| 21 | （空白） | 無可核對事實 | 空白行 |
| 22 | 結構：新增 1 支腳本（sync-both.ps1），桌面捷徑 2→1 | 相符 | 077bce7 只新增 sync-both.ps1 一支腳本（`O1_hunk_source.txt` L75–86）；桌面捷徑數量無可核對 |
| 23 | （空白） | 無可核對事實 | 空白行 |
| 24 | `## v1.0.0 — 2026-07-27` | 相符 | c6237d6 commit 日期 2026-07-27 |
| 25 | v1.0.0：取代 2026-07-24 因當機而移除的 RebootV4.py 內建 robocopy /MIR 執行緒；雙向橋接、VBS 隱形視窗 | 相符 | c6237d6 commit 訊息：「Replaces the 2026-07-24 embedded robocopy /MIR thread (which was removed after it caused Ankulua/Nox to freeze)」；`_run-hidden.vbs` 以 `Run … , 0, True` 隱藏視窗 |
| 26 | （空白） | 無可核對事實 | 空白行 |
| 27 | Purpose：腳本資料夾與 Dropbox 資料夾實體分離 | 無可核對事實 | 設計動機 |
| 28 | （空白） | 無可核對事實 | 空白行 |
| 29 | 結構：2 支 robocopy 腳本 + 1 隱形啟動器 + 1 排程註冊腳本 + 2 排程任務 + 2 個手動捷徑 | 相符 | c6237d6 新增 push-log、pull-scripts、_run-hidden.vbs、register-tasks 四個檔；兩份排程 XML 存在（Push、Pull）。「2 個手動捷徑」的入庫時間（690e8c4）晚於此條目，無可核對，不影響判定 |

## 分類統計

逐列計數（行號清單照上表列出，合計必須等於快照行數 29）：

```
相符            L1 L6 L8 L11 L15 L17 L18 L22 L24 L25 L29  = 11
過時或缺漏      L4                                         = 1
無可核對事實    L2 L3 L5 L7 L9 L10 L12 L13 L14 L16 L19 L20 L21 L23 L26 L27 L28 = 17
合計 11 + 1 + 17 = 29
```

## 缺漏 finding（現況有、CHANGELOG 沒寫；位置＝v1.3.0 條目之後、L9 空白行處，即新條目的插入點之前）

這兩項無法對應到既有任何一行，故獨立列出（細節與 hunk 對照見 `O1_hunk_audit.md`）。

## Finding 清單（兩部分合併編號）

| id | 內容 | 來源 | disposition | 理由／處置 |
|---|---|---|---|---|
| F-01 | `$dst`（push-log）、`$src` 與 `/XD`（pull-scripts）由 `D:\DropboxRealSync\…` 改指 `<NAS-DROPBOX-ROOT>\Game\…`，CHANGELOG 沒有任何一條記載 | 2db121a 的 4 個 hunk（hunk audit #9、#11、#12）；wiki:113；現行腳本 | fix | 新條目 v1.3.1 補記，路徑寫完整 |
| F-02 | 兩支腳本的 `$logFile` 由 `<WORK-SCRIPT>\dropbox-game-bridge\*_run.log` 改到 `<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\push-log_run.log`／`pull-scripts_run.log`，CHANGELOG 沒有記載 | 2db121a 的 hunk（hunk audit #10、#12）；commit 訊息「logFile 路徑改至 0AutoLog」 | fix | 新條目 v1.3.1 補記 |
| F-03 | L4「移除 … 鏡像段落」與現行 `push-log.ps1` 仍有 `/MIR` 鏡像步驟（目的端 `R:\CloudData\…`）之間的落差 | L4；現行 push-log.ps1；wiki:322 | fix | 新條目以一句釐清「v1.3.0 移除的是指向 `D:\DropboxRealSync` 的舊段；現行 `/MIR` 鏡像目的端是 `R:\CloudData\…`」；不改 v1.3.0 原文、不宣稱 v1.3.0 有誤、不宣稱鏡像何時被恢復 |
| F-04 | 690e8c4 的 restructure（`work-script/` 併入 workflow-backup、`archive/v1.0.0/`、三個 `.lnk` 入庫）沒有條目 | 690e8c4 `--name-status` | defer | 屬目錄搬遷，非腳本行為變更；是否補條目另案，不在本 Contract |
| F-05 | v1.3.0 標題日期 2026-08-20 與 wiki:115 對「2→10 分鐘」標的 2026-08-21 不一致 | L3；wiki:115、wiki:322 | defer | git 無法裁決（兩個 session 在 2db121a 才一起進 git），不改既有條目日期 |
| F-06 | 2db121a push-log 步驟 1 註解改寫並加「不可移除」警語（hunk audit #13） | 2db121a | accept | 僅註解，不是行為變更；警語所指的「鏡像步驟仍存在」已由 F-03 的釐清句涵蓋 |
| F-07 | 690e8c4 push-log 的對齊空白與 `# 1.` 註解（hunk audit #6、#7） | 690e8c4 | accept | 僅空白／註解，無行為變更 |
