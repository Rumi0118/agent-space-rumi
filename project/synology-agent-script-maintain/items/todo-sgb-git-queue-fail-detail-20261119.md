# sgb 發布排隊表：失敗列的資訊不夠除錯，補摘要／細節／持有時間／工作識別／版本欄

- 建立：2026-11-19（一般 session，使用者要求檢查排隊表的 Fail 紀錄）
- 類型：功能增強（synology-git-backend，延續 [todo-sgb-git-queue-sheet-20261118](todo-sgb-git-queue-sheet-20261118.md)）
- Priority：中

## 使用者原話

> 確認一下這邊記錄的 Fail 資訊足夠 debug 和改進嗎 https://office.synology.com/oo/r/16hxfbz5j4kWqgimnzrCbcQAGCzTOnHu#tid=16 如果不夠該怎麼增強

> 開 item 並實作

## 現況（2026-11-19 讀表＋讀碼）

- 「git 排隊」分頁 A～H 只有號碼牌｜機器｜repo｜動作｜狀態｜進場｜心跳｜結果；結果欄只寫代碼（`FAIL:UPLOAD_BASE_STALE`、`SHEET_DOWN` 等），sgb 的錯誤訊息（`Write-SgbResult -Message`）沒有記下。
- 實例：DT-007 在 18:27～18:28 連續三列 FAIL，PID 各不相同，看不出是不是同一個工作的重試、卡在哪一步、當時 base 與上游 tip 各是什麼。
- 只有進場與心跳時間，算不出等了多久、拿到鎖後持有多久。
- 各台 sgb 版本可能不同（space-install 部署時間不一），表上看不出是哪一版寫的。
- `SHEET_DOWN` 的原因只印在 stderr；補記（backlog）回表時原因已丟失。

## 使用者裁示（2026-11-19）

1. 結果欄（H）維持短代碼，方便篩選；新增欄位放細節（本 session 提案，使用者回「開 item 並實作」）。

## 設計

- 表頭延伸到 A～M，新增：
  - I 摘要：sgb 錯誤訊息第一行，去掉密碼／token 類字串，最多 200 字；OK 列留空。`SHEET_DOWN` 補記列無其他訊息時填其原因。
  - J 細節：`branch=<分支> base=<-BaseCommit 前 7 碼> commit=<前 7 碼> after=<最後一筆 side effect，最多 80 字>`，有值的才寫；`after=` 代表失敗前做到哪一步。
  - K 持有時間：拿到 NAS 鎖、列標「持有」的 UTC 時間；等待＝K−F，持有＝G−K。
  - L 工作識別：環境變數 `SGB_QUEUE_NOTE`（item slug、session id 等，最多 80 字）；沒設就空白。
  - M 版本：sgb 版本（與 `describe` 相同）。
- 舊 8 欄的列照常讀得懂（不足 13 格補空）；空表或舊表頭時把表頭寫成 13 欄。
- backlog 每行多帶 i/j/k/l/v，補記時一起寫回；`SHEET_DOWN` 原因（已截 200 字）記進該列 I。
- 不放本機 log 路徑（別台看不到）。
- 版本 bump v2.33.0。

## 執行指示

# 第 1 段：排隊表新增 I～M 欄

依 `[[asset-set]]` + `[[execute-division]]` 修改 `agent-space-rumi/skill/synology-git-backend`（governed asset，不直接改）：以上方設計為 Contract，TDD 實作 `git-queue-sheet.ps1`／`synology-git-backend.ps1`，補 tests（13 欄寫入、舊 8 欄列相容、摘要去密與截斷、`SGB_QUEUE_NOTE`、持有時間、backlog 帶新欄與 SHEET_DOWN 原因），SPEC（`Synology-git-backend-SPEC.md`）同步，最後 /sgb-spec-gate；發布後把正式表的表頭補到 M。

## 待裁決

（無）

## State Tracker

| 日期 | 狀態 | 說明 |
|---|---|---|
| 2026-11-19 | OPEN | 開 item、記錄 Fail 資訊缺口與 I～M 欄設計；尚未動 sgb |
| 2026-11-19 | DONE | sgb v2.33.0 已發布（upstream 17953da）：git 排隊 tab 新增 I..M（摘要/細節/持有時間/工作識別/版本），H 維持短碼，舊 8 欄相容，backlog 帶新欄位；測試 C0..C8＋qfd-9、run-offline 22/22、self-tests 32/34（2 RED=fixtures 競態＋既知 timeout）、spec-gate mismatches=0；live sheet 表頭 I1:M1 已寫入 |
| 2026-11-19 | NOTE | 操作失誤紀錄：發布後對本機 clone 做 `git reset --hard origin/master`，但 NAS main tree 尚未追上 upstream（51df4d6 對 17953da），clone 一度退回舊 commit；用 backup/local-6a11e55 還原並 `realign-main-tree`，無資料遺失。已記到「git 排隊」tab 第 71 列與 claude-fail-count（scope-confirmation-before-action）。機制缺口：發布後沒有任何自動步驟提醒／檢查 NAS 與 clone 是否已對齊 |
