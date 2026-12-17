# wiki「game-scheduler 排隊／PendingGame／Test-SemFree」敘述過期

**狀態**：`llm-wiki/wiki/game-automation-system.md` 由凍結 regex R_W 命中的 39 行已逐行判定（fix 2／defer 7／accept 30）；fix 的 2 行已於工作區更正（尚未 commit）；defer 7 行與 out-of-scope finding F-OOS-1 待使用者裁示
**發現日期**：2026-10-14（F7 處理時列為範圍外 finding，見 [[todo-game-sikulix-index-skill-stale-f7]]）
**Contract**：`plans/game-wiki-scheduler-queue-claims-stale/`（Contract commit `7d8b491`）

## 問題

wiki「Invoke-Tick queue fix（2026-08-26）」小節描述 game-scheduler 的排隊設計（`PendingGame`、`PendingQueuedAt`、`Test-SemFree`、`pendingTimer`、`Invoke-Bat` 的 queued／deferred 分支），並以一句指引要求讀者「修改 semaphore 行為前，先對照此表」。2026-08-30 game-scheduler v1.4.0 已移除這些（`CHANGELOG.md` v1.4.0 Removed；`game-scheduler.ps1` 以這些識別字 grep 無輸出，rc=1）。照原指引會依據過期設計。

## 2026-10-14 更正記錄（`/project-run`）

稽核範圍：wiki 頁由 R_W 命中的 39 行（逐行逐主張對 live 判定，列舉表在 plan 的 `evidence/audit_table.md`，live 原文在 `evidence/live_checks.txt`）。**基準是 live（`game-scheduler.ps1`、`CHANGELOG.md`），不是 wiki。**

**已於工作區更正（2 行，各單行 Edit，numstat 2/2，CRLF 保留，行數仍 691）**
- 行 445（小節標題）：行尾加註「已被 2026-08-30 v1.4.0 取代，見本節『（2026-10-14 實測）』說明」。
- 行 469（原指引句）：改寫為「（2026-10-14 實測）」說明，列出 v1.4.0 移除的識別字與來源，現行 `Invoke-Bat` 只擋同專案重複啟動（`skip: already running`）、等鎖由各遊戲腳本自己的 `Semaphore(..., "wait")` 負責；並改為「先對照 `CHANGELOG.md` v1.4.0 與現行 `Invoke-Bat`／`Invoke-Tick`」。

**accept（30 行，未改）**：該小節其餘各行（447–467、484）與 496、528、533、539、555 等位於帶日期小節的歷史紀錄；113、115、314、322、440、576（帶日期）；200、320、327、602、623（與排程設計無關）；647、653（指引／理由，未過期）。決策表列 461–463、465 歸歷史紀錄，**未行尾加註**（markdown 表格列尾加字會破表），由標題 445 與 469 的說明涵蓋。

**defer（7 行，未改，待使用者裁示）**
- 39、236、559、655：RebootV4 退役／重啟機制成因／「沒在跑」敘述。**依 2026-08-29 裁示以 wiki 為準；2026-10-14 使用者只接受 SKILL 不寫「退役」（D-1），沒有授權改 wiki 的退役敘述。** live（L3）：執行中程序、工作排程器、開機啟動資料夾（使用者與全使用者）、Run 機碼（HKCU／HKLM）皆未發現 RebootV4；`SKL\RebootV4.bat`（mtime 2026-08-04 04:32:33）與 `RebootV4.sikuli\RebootV4.py`（mtime 2026-07-31 23:03:17）仍在；`game-scheduler.ps1` 內 `RebootV4` 出現 0 次。這些與 wiki 方向一致，但 live 只證明「未見執行」，沒有改變 disposition。
- 31、691：「24hr 常駐／現行 24hr 運作中系統」現況式主張，無 live 證據。
- 272：遠端機器 CMD 視窗狀態，本機無法驗證。

**範圍外 finding F-OOS-1（defer，未改）**：小節標題「### 2026-08-08：Semaphore deadlock」（非命中行）內的 Phase 1（`Test-SemFree` 守衛、`$script:RunningProcess` 管理）與「scheduler 持有鎖直到 process exit」（539、555）先被 2026-08-25（腳本端補回 wait）、再被 v1.4.0 取代（`Watch-RunningProcess` 不再刪 semaphore，改由腳本 finally release；`RunningProcs`），但該小節標題未標示。是否也要加註，待使用者。

## 待使用者決定

- wiki 的 RebootV4「退役／成因」敘述（行 39、236、559、655）要不要改，以及怎麼改（同 F7 的 D-1）。
- 行 535 小節（F-OOS-1）要不要也加「已被取代」註記。
- wiki 與 item 的 commit／push。

## 邊界聲明

- 本次僅審 R_W 命中的 39 行；其餘行未稽核（例如用字不同的 semaphore／鎖敘述，以及 `Nikke.py` 行號類主張，後者已由 [[todo-wiki-line-number-stale-f8]] 另案處理）。
- `nikke/STATE.md` 的 F7／F8 索引表**沒有登錄此項**（本次 Contract 規定不碰 `STATE.md`），待使用者決定是否登錄。
- wiki、本 item、F7 item 的指標行與 `runtime/PROCESS_LOG.md` 皆只改工作區、**未 commit**。
- 修改前全檔副本與 diff 在 plan 的 `evidence/wiki_before.md`、`evidence/wiki.diff`。

## 2026-12-04 搬移
由 `nikke/items/` 搬來（內容屬 game-scheduler，game-fix 規則 2）。

## 2026-12-04 結案
- 空白 IDE 成因段：使用者 12-04 指出「已經有item處理完這件事了」（gf2 `done-f5-blank-sikulix-ide.md`、nikke `done-blank-sikulix-ide-f5.md`）。wiki 該段補上既有裁示。
- RebootV4「退役」行：依 2026-08-29「以 wiki 為準」，且本機查無執行中程序／工作排程／開機啟動，不改。
- 「2026-08-08 Semaphore deadlock」標題已加註取代（`game-scheduler.ps1` 無 `Set-Content` 鎖／`Test-SemFree`；各遊戲腳本自有 `Semaphore(`）。
- 行 31（排程器常駐）、272（重開後 CMD 不自動恢復：12-04 01:49 重開後桌面乾淨）與現況一致，不改。
- 本 item 的「待使用者決定」已無未決項。
