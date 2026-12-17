# F7 — `game-sikulix-index` SKILL 架構數字過期

**狀態**：SKILL 內由 R 命中的 24 行中 15 行已依 live 更正（2026-10-14 已 commit 於 workflow-backup `7e0545c`、未 push）；2 行 defer；D-1、D-3 與 2026-08-29 裁示字面不同，使用者 2026-10-14 已接受；`agent/PROJECT.md` §7 與 wiki 未更正
**發現日期**：2026-08-29

## 內容（原 `RESUME.md` F7 逐字保留）

`Skill("game-sikulix-index")` v1.3.4：架構數字過期 4 處（RebootV4 狀態／tick 週期／semaphore skip vs queue／push-log 頻率），詳見 `agent/PROJECT.md` §7。

**disposition**：fix（使用者 2026-08-29 裁定以 wiki 為準；已在 `agent/PROJECT.md` §7 標註。**SKILL 本身尚未修**）（2026-10-14 已於工作區更正 R 命中的 15 行，見下方追加段）

## 待使用者決定

- `game-sikulix-index` SKILL 與 wiki 的錯誤要不要一併更正？（跟 [[todo-wiki-line-number-stale-f8]] 一起評估）

## 2026-10-14 更正記錄（`/project-run`，Contract：`plans/nikke-sikulix-index-skill-stale-f7/`）

稽核範圍：`skills/game-sikulix-index/SKILL.md` 由凍結 regex R 命中的 24 行（逐行逐主張對 live 判定，列舉表與 live 輸出原文在該 plan 的 `evidence/`）。**基準是 live，不是 wiki**（見下方「與裁示字面不同之處」）。

**已於工作區更正（共 15 行；各只改單行，每處加註「2026-10-14 實測」）**
- 行 37、41、89、169：tick 間隔 15 分鐘 → 5 分鐘（live：`game-scheduler.ps1` `$IntervalMin = 5`）。
- 行 39：只改末句。push-log 現為工作排程器 `GameLogBridge_Push` 每 10 分鐘（`PT10M`）、目的地 `R:\CloudData\ImageShare\Dropbox\Game\Ankulua\0AutoLog`、NAS 封存 `/MOV /MINAGE:1`；並註明 `game-scheduler.ps1` 另有獨立的 `Invoke-SyncAndArchive`（兩條同步通道）。行首 `(legacy)` 的 RebootV4 5-min loop 敘述原樣保留。
- 行 122：路徑 `D:\DropboxRealSync\…` 不存在（`Test-Path` False）→ 改為 push-log 的 `$dst`（`Test-Path` True）。
- 行 106：「排程器遇 semaphore 忙碌就跳過 tick、下次重試」→ 改寫為實際行為：排程器不等鎖也不排隊（v1.4.0 已移除排隊層）；`Invoke-Bat` 只擋同專案重複啟動（`skip: already running`）；等待由各腳本自己的 `common.Semaphore(..., "wait")`（無 timeout）負責；排程器有殘留鎖清理。
- 行 35、69：「SikuliX/Ankulua 交集只有 RebootV4」→ 獨立 SKL `Ankulua.py` 也用同兩張圖（第 69、72、145、148 行）。
- 行 36、49、164、168：RebootV4「24/7 常駐」「Active (resident)」「常駐的 RebootV4 系統」「正常狀態」→ 改為只寫 live 事實：執行中程序 CommandLine、工作排程器 Actions、開機啟動資料夾（使用者與全使用者）、Run 機碼（HKCU／HKLM）四個面向皆未發現 RebootV4；`SKL\RebootV4.bat`（mtime 2026-08-04 04:32）與 `RebootV4.sikuli\RebootV4.py`（mtime 2026-07-31 23:03）仍在，`restartNox` 定義仍在其中。**刻意沒有寫「已退役」**：live 只證明未見執行，不證明退役。
- 行 92：NIKKE／GF2 排程「Short-term unchanged」→ 現由 `Invoke-Tick` 經 `Invoke-Bat` 觸發，今日 finish semaphore 存在則跳過。
- 行 229：參照的 `~/.claude/plans/glittery-hopping-forest.md` 不存在 → 僅加註「file not found」，沒有可寫的新路徑。

**accept（7 行，未改）**：72、85、90、91、166、171、185（歷史／舊架構欄、仍成立的常數或規則）。
**defer（2 行，未改）**：79、95 的「Nox restart 仍依賴 RebootV4」——live 證據無法判定（`restartNox(` 的呼叫者僅在 `RebootV4.py` 自身；`Ankulua.py` 另有自己的 `restartNox_inner`）。

**與 2026-08-29 裁示字面不同之處（請使用者確認）**
- D-1（RebootV4 是否退役）：wiki 與 `agent/PROJECT.md` 寫「完全退役」；SKILL 這次**不採用**「退役」字樣，只寫四面向實測事實。與裁示字面不同。
- D-3（semaphore 忙碌時跳過／排隊）：裁示依據的 wiki 敘述早於 v1.4.0（2026-08-30），wiki 自己也過期；SKILL 改依 live（排程器不等鎖、不排隊）。與裁示字面不同。
- D-2（tick 5 分鐘）、D-4（push-log 每 10 分鐘、`R:\CloudData`）：與 wiki 及 live 一致，無衝突。

**範圍外 finding（defer，未處理）**
- wiki `game-automation-system.md` 仍寫「排隊等待／PendingGame／Test-SemFree」，與 live 不符（`game-scheduler.ps1` 已無這些識別字）；wiki 的「RebootV4 已完全退役」同樣不被 live 支持。→ 後續（2026-10-14，未 commit）見 [[todo-wiki-scheduler-queue-claims-stale]]。
- SKILL 行 109 與行 229 是同一個不存在的 plan 路徑；行 109 不在本次 R 範圍。

**邊界聲明**
- SKILL 更正已於 2026-10-14 經使用者同意 commit（`7e0545c`），**尚未 push**。修改前全檔副本與 diff 在 plan 的 `evidence/SKILL_before.md`、`evidence/SKILL.diff`。
- `agent/PROJECT.md` §7 D-1…D-5 與 wiki **未更正**（他人修改中／範圍外）。
- 本次只稽核 R 命中的 24 行；行 103–105、109、126、129、162、Key Paths 表其餘路徑、腳本清單與 Available Tools 表**未稽核**，不代表 SKILL 整份已核對。
- 執行後 QA 審核已核准（附 3 項非阻擋 nit：行 39 漏 Push 步驟、行 171 未對齊「if it is started」、行 79／95 與其他 RebootV4 敘述並存的張力）；結果見該 plan 的 Evidence 段。

## 裁示結果（2026-11-06，/game-fix 檢查可收尾 item）
- 使用者原話：「修好他」。
- 已改 SKILL.md（skills 與 workflow-backup 兩處為同一檔）5 處，皆依 live 實測：
  - 行 39：`Invoke-SyncAndArchive` 是 Pull→Archive→Push 三段（game-scheduler.ps1:370）。
  - 行 79、95：`Ankulua.py:78` 有自己的 `restartNox_inner()`（:118/:136/:143 呼叫），Ankulua 迴圈不依賴 RebootV4；`RebootV4.py:105` 仍有定義；game-scheduler 無 restartNox。原 defer 的兩行因此可判定。
  - 行 109：加註 plan 路徑 file not found。
  - 行 171：對齊「coexist with other scripts (and with RebootV4 if it is started)」。
- 補稽核（核對無誤、未改）：行 104（Ankulua.py:109/111/160 wait/lock/release）、105（Bahamut.py:43 與 game-scheduler.ps1:388）、126、129（路徑存在）。
- 未稽核仍留：行 162、Key Paths 其餘路徑、腳本清單與 Available Tools 表。待裁示：已裁示；剩餘未稽核範圍是否要補，視需要再開。

## 2026-12-04 搬移
由 `nikke/items/` 搬來（跨腳本 skill 文件，不屬 nikke，game-fix 規則 2）。
- 12-04：skill 現行內容已更正；`nikke/agent/PROJECT.md` §7 已更新。剩 wiki 端。

## 2026-12-06 wiki 端處理
- 排隊／PendingGame／Test-SemFree：wiki「Invoke-Tick queue fix」節標題已寫「已被 v1.4.0 取代」，且 10-14 補註已指向 `CHANGELOG.md` v1.4.0 與現行 `Invoke-Bat`；本次不再動（live `game-scheduler.ps1` 12-06 仍無這些識別字、`$IntervalMin = 5`）。
- RebootV4「退役」：`llm-wiki/wiki/game-automation-system.md` 兩處（SikuliX 系統段、`RebootV4 於此次完全退役` 段）改為 12-06 live 事實——行程、排程工作、啟動資料夾、Run 機碼皆無 RebootV4；`RebootV4.bat`（2026-08-04）、`RebootV4.py`（2026-07-31）仍在。不用「退役」字樣（同 10-14 SKILL 作法）。
- simply-check 第 1 輪 `no`：wiki 該段「game-scheduler SKILL.md 無任何 RebootV4 參照」與 `skills/game-scheduler-index/SKILL.md:91`（仍寫 24/7 常駐）矛盾，且「Watch-RunningProcess 不再過濾」無可查來源。已刪除該兩句、把 wiki 段改成「當時記載＋不採退役」，並把 game-scheduler-index:91 改為 12-06 實測事實。使用者授權依據：12-06「處理item」＋此 item「剩 wiki 端」。
- 不能說：live 只證明「沒在跑」，不證明永不啟動。

## 2026-12-11 結案（`/game-fix --all game-fix`，使用者：「照建議」）
- 兩行 defer 的 Nox restart 主張：SKILL 現行第 80、96 行已寫成「RebootV4.py 有 `restartNox()`、`Ankulua.py` 有自己的 `restartNox_inner()`」。live grep：`restartNox_inner` 定義在 Ankulua.py:78，呼叫在 :196、:199、:202、:225、:232。
- 第 80 行過期的呼叫行號 :118/:136/:143 已更正為 :196/:199/:202/:225/:232。
- 不再開著：本 item 剩下的 wiki 與 `agent/PROJECT.md` §7 部分另有 wiki item 承接（見上方 `todo-wiki-scheduler-queue-claims-stale`），不在 game-fix 專案。
