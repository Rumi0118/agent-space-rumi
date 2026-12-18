# O2(c) 新條目逐句對照（2026-10-14）

對象：`CHANGELOG.md` 第 3–9 行的 v1.3.1 條目。每個事實敘述一列，來源行號皆為 `evidence/O1_sources.txt` 的檔內行號（以 `tr -d '\r' < O1_sources.txt | grep -n` 取得；來源 2 的第 1 行在檔內第 86 行，即現況腳本行號 = 檔內行號）。「舊」指 `2db121a` diff 的 `-` 行，「新」指 `+` 行。

| # | 新條目敘述（所在行） | 來源 | 對應 finding |
|---:|---|---|---|
| 1 | `push-log.ps1` 的 `$dst` 由 `<DROPBOX-REAL-ROOT>\Game\Ankulua\0AutoLog` 改為 `<NAS-DROPBOX-ROOT>\Game\Ankulua\0AutoLog`（第 4 行） | 舊：來源 1 第 392 行；新：第 394 行、現況腳本第 91 行（`$dst     = "<NAS-DROPBOX-ROOT>\Game\Ankulua\0AutoLog"`） | F-01 |
| 2 | `pull-scripts.ps1` 的 `$src` 由 `<DROPBOX-REAL-ROOT>\Game` 改為 `<NAS-DROPBOX-ROOT>\Game`（第 4 行） | 舊：第 379 行；新：第 380 行、現況第 112 行 | F-01 |
| 3 | 同檔 `/XD` 排除的 0AutoLog 路徑同步改為 `<NAS-DROPBOX-ROOT>\Game\Ankulua\0AutoLog`（第 4 行） | 舊：第 385 行；新：第 386 行、現況第 117 行 | F-01 |
| 4 | 兩支腳本的 `$logFile` 由 `<WORK-SCRIPT>\dropbox-game-bridge` 底下的 `push-log_run.log`、`pull-scripts_run.log`（第 4 行） | 舊：pull 第 382 行、push 第 393 行（`<WORK-SCRIPT>\dropbox-game-bridge\*_run.log`） | F-02 |
| 5 | …改到 `<DROPBOX-ROOT>\Game\Ankulua\0AutoLog`（第 4 行） | 新：pull 第 383 行、push 第 395 行；現況 push 第 92 行（`…\0AutoLog\push-log_run.log`）、pull 第 114 行（`…\0AutoLog\pull-scripts_run.log`） | F-02 |
| 6 | **Purpose**：記錄 v1.3.0 之後腳本實際使用的位置，避免只看 CHANGELOG 時誤以為仍在使用 `D:\DropboxRealSync`（第 6 行） | 目的陳述，非腳本行為；動機依據 wiki 第 113 行（來源 4，檔內第 254 行：舊路徑 `D:\DropboxRealSync` 是 Smart Sync placeholder） | F-01 |
| 7 | 該目錄未連接任何 Dropbox 客戶端，從未實際同步（第 6 行） | wiki 第 322 行（檔內第 258 行：「`D:\DropboxRealSync` 從未連接任何 Dropbox 客戶端」）與第 113 行（檔內第 254 行：「從未實際同步」） | F-01 |
| 8 | **注意**：v1.3.0 移除的是指向 `D:\DropboxRealSync` 的舊鏡像段（第 8 行） | wiki 第 322 行（檔內第 258 行：「`push-log.ps1` 對它的 robocopy 已移除（2026-08-20）」）；既有 v1.3.0 L4 | F-03 |
| 9 | 現行 `push-log.ps1` 步驟 1 的 `robocopy $src $dst /MIR` 仍存在（第 8 行） | 現況腳本第 97 行（`robocopy $src $dst /MIR /MT:2 …`） | F-03 |
| 10 | 目的端是 `<NAS-DROPBOX-ROOT>\Game\Ankulua\0AutoLog`（第 8 行） | 現況第 91 行（同 #1） | F-03 |
| 11 | 腳本註解標明此步驟「不可移除」（第 8 行） | 現況第 95 行（`# ⚠️ 此步驟是今日 log 遠端可視性的唯一路徑，不可移除`） | F-03 |

## 覆蓋核對

- 新條目共 11 個事實敘述，每一個都有來源行號，無「無來源」列。
- 每個 disposition＝fix 的 finding 至少被一列對應：F-01 ← #1 #2 #3 #6 #7；F-02 ← #4 #5；F-03 ← #8 #9 #10 #11。共 3 個 fix finding，3 個皆被命中。
- 新條目沒有「僅註解」類說法，也沒有對 F-04～F-07（defer／accept）所涉內容作任何敘述（未提及 690e8c4 的目錄搬遷、未改 v1.3.0 日期、未描述註解改寫為行為變更）。
- 新條目不含頻率、`/XO`、`/E`、旗標等本案未核對的說法。
