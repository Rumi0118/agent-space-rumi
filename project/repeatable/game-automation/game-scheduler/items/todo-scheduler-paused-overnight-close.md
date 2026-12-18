# scheduler-paused-overnight-close（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/scheduler-paused-overnight-close`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 證據檔：`runtime/plan-evidence/scheduler-paused-overnight-close/`（9 個文字檔）。
- 個資已換成佔位符。

---

# scheduler-paused-overnight-close

歸屬判斷（project-run 0.5）：屬既有 repeatable 專案 `project/repeatable/game-automation/game-scheduler/`，沿用不新建。來源 item：`items/todo-2026-12-17-scheduler-paused-overnight-1216.md`。修訂：第 2 輪（依 QA 第 1 輪缺陷 1–8 重寫）。

## Contract
objective: 查明 12-16 排程器整夜暫停的成因，依證據結案 item；不改任何程式碼、不跑腳本。
targets:
  - project/repeatable/game-automation/game-scheduler/items/todo-2026-12-17-scheduler-paused-overnight-1216.md
  - project/repeatable/game-automation/game-scheduler/runtime/PROCESS_LOG.md
  - plans/scheduler-paused-overnight-close/**
outcomes:
  - id: O1
    kind: audit
    statement: 找出所有能讓排程器進入暫停狀態的路徑。
    scope: |
      (a) `<DROPBOX-ROOT>\Game\game-scheduler\SKILL.md` 與 `game-scheduler.ps1` 內 `Paused` 字串，各 5 處，共 10 處（執行時 grep -c 對帳）。
      (b) 同目錄其他 *.ps1（archive-onetime、deploy、enable-process-audit、gs-start、gs-stop、gs-watcher，共 6 檔）內 `Paused|paused|暫停` 的命中，逐檔列出（含 0 命中）。
    verification: evidence 的 checked = 10 + 6 檔；逐行列用途；列出所有把狀態設為暫停的路徑，沒有則寫「僅托盤選單」。計數對不上即 RED。
  - id: O2
    kind: audit
    statement: 查 12-15 暫停起點與 12-16 09:38 恢復的紀錄。
    scope: |
      固定 5 個搜尋點，各列指令與命中數：
      (1) 本機 `0AutoLog\game-scheduler_2026-12-15_Log.txt`；(2) 本機 `game-scheduler_2026-12-16_Log.txt` 內 `Scheduler paused|Scheduler resumed`；(3) R: 掛載下 `game-scheduler_2026-12-1[45]*`；(4) NAS 歸檔同名檔；(5) 專案 `items/`、`runtime/` 內 `Scheduler paused`。
    verification: 每個搜尋點寫出指令與命中數（0 也要寫「查無」）；09:38:27 `Scheduler resumed` 為托盤點擊的依據＝O1 (a) 中 resumed 只有托盤路徑寫入該字串。
  - id: O3
    kind: fix
    audit_ref: O1, O2
    covers: all-fix-disposition
    statement: 依 O1、O2 的 finding 更新 item，每個 finding 有 fix/accept/defer；O2 若查不到起點則該 finding 記 accept（理由：起點 log 已不存在，無法再取得），不新增暫停逾時、暫停提示等機制（無使用者原話或 SPEC 出處，game-fix 規則 15）。
    verification: |
      (i) item 含「成因」「處置」兩段，並引用 O1/O2 的 finding id；
      (ii) 若 O1 發現托盤以外的暫停路徑，處置段必須明寫該路徑，且不得寫「視為使用者操作」；
      (iii) `暫停逾時` 在 game-scheduler 目錄命中數 = 0；
      (iv) `SKILL.md` 與 `game-scheduler.ps1` 修改時間皆 = 2026-12-15 20:14（執行前基準，執行後須相同）；
      (v) `runtime/PROCESS_LOG.md` 末段新增本次記錄（日期、結論）。
completion: all outcomes GREEN

## Evidence

- outcome: O1
  checked: 10（SKILL.md 5 ＋ ps1 5）＋ 6 檔 = 16
  enumeration: `grep -n Paused`（289、454、634、665、667，兩檔相同）；6 支其他 ps1 `grep -c -i 'paused\|暫停'` 皆 0。665 行 `-not` 是托盤切換，與設為暫停同一條路徑，不是另一條。
  findings:
    - id: F1
      location: game-scheduler.ps1:665
      issue: 暫停狀態唯一路徑是托盤選單切換，無自動或逾時路徑
      disposition: accept
- outcome: O2
  checked: 5 個搜尋點，全部查過
  enumeration: (1) 本機 0AutoLog 12-15 log：無此檔；(2) 本機 12-16 log：`Scheduler resumed` 1 筆（1687 行 09:38:27），`Scheduler paused` 0 筆；(3) <NAS-DROPBOX-ROOT>\Game\Ankulua\0AutoLog 只有 12-16、12-17 兩檔；(4) NAS 歸檔 `<NAS-SMB>\OldData\00 Old Game Log\Record\game-scheduler_2026-12-15_Log.txt` 存在（`find -name 'game-scheduler_2026-12-1[45]*'` 找到 12-14、12-15 兩檔）；(5) 專案 items/runtime 含 `Scheduler paused` 6 檔皆舊事件，無 12-15。
  nas_log_lines: line 177 `[20:15:03] GameScheduler started (interval: 5 min)`；line 64 `[21:20:28] Scheduler paused`；line 63 `[21:20:34] Stop-GameScripts: killed 2 process(es), semaphore cleared`；line 61 起 `Tick skipped (paused)`；前兩輪 21:15:04、21:20:04 `WARNING: orphan lock + untracked java.exe. Use Stop button.`
  findings:
    - id: F2
      location: NAS 12-15 log 64 行
      issue: 暫停起點 12-15 21:20:28，緊接 Stop-GameScripts，恢復 12-16 09:38:27；皆為托盤操作
      disposition: accept（使用者的托盤操作，先例 12-01）
- outcome: O3
  evidence_i: item `items/done-scheduler-paused-overnight-1216-20261217.md` 含「成因」「處置」兩段並引用 F1、F2
  evidence_ii: O1 未發現托盤以外路徑，處置段寫「使用者托盤操作」成立
  evidence_iii: `grep -rc 暫停逾時` 於 game-scheduler 目錄命中 0
  evidence_iv: `stat`：SKILL.md 2026-12-15 20:14:44.8、game-scheduler.ps1 20:14:57.4，與執行前相同
  evidence_v: `runtime/PROCESS_LOG.md` 末段已新增 12-17 /project-run 記錄（含 NAS 起點）
  revision: 第 1 次執行後審核（QA 缺陷：「重啟」只有檔案時間、NAS 未查）→ 補查 NAS 12-15 log，取得重啟（20:15:03）與暫停起點（21:20:28）的 log 證據，item 推論改為有 log 依據的成因。
