# todo — 12-16 排程器 00:00–09:35 全程 paused（2026-12-17 /game-log-review nikke 轉記）

## 事實
- game-scheduler_2026-12-16_Log.txt：00:00–09:35 每 5 分 `Tick skipped (paused)`，09:40 恢復後才觸發 Nikke/GF2/Bahamut/Ankulua → 12-16 沒有早班。
- 誰暫停、為何暫停未查（Nikke log 無資訊）。12-17 04:00 起正常。

## 待做
- 確認是人為暫停或機制自動暫停；若是人為忘了恢復，評估是否要有暫停逾時提示。

## 成因（2026-12-17 /project-run，plans/scheduler-paused-overnight-close；只讀查證）
- F1（O1）：`$script:Paused` 全部 10 處（`SKILL.md` 5 ＋ `game-scheduler.ps1` 5，行 289、454、634、665、667 兩檔相同）；同目錄其他 6 支 ps1 命中 0。唯一能改變暫停狀態的路徑是托盤選單「暫停排程／繼續排程」（665 行 `-not` 切換），沒有逾時、自動或其他腳本的暫停路徑。
- F2（O2）：暫停起點在 NAS 歸檔 `\\192.168.14.14\OldData\00 Old Game Log\Record\game-scheduler_2026-12-15_Log.txt`：12-15 20:15:03 `GameScheduler started`（部署重啟）→ 21:15、21:20 兩輪 `WARNING: orphan lock + untracked java.exe. Use Stop button.` → **21:20:28 `Scheduler paused`** → 21:20:34 `Stop-GameScripts: killed 2 process(es), semaphore cleared` → 之後每 5 分鐘 `Tick skipped (paused)`。12-16 log 09:38:27 `Scheduler resumed`（第 1687 行）。
- 成因：托盤點擊（log 不記點擊者，依先例視為使用者）在處理孤兒鎖時，先按「暫停排程」再按「停止執行中腳本」（兩者相隔 6 秒），停止後沒有按「繼續排程」，暫停持續到 12-16 09:38:27。兩個動作都是托盤點擊，沒有程式自動暫停。

## 處置
- F1 accept：不新增暫停逾時或暫停提示（沒有使用者原話或 SPEC 出處，game-fix 規則 15）。
- F2 accept：起因是使用者自己的托盤操作，與先例 `done-scheduler-paused-since-2210-1201.md` 相同，不需請使用者確認。
- 狀態：結案（done）。影響：12-16 早班延到 09:40 才開始、當夜 01:00／04:00 檢查與清理沒跑。

## 使用者指令（逐字）
- `/project-run 挑一個 item 處理 game-fix`

## 目標 SPEC 改寫
目標 SPEC：`C:\ClaudeCode\workflow-backup\project\repeatable\game-automation\game-scheduler\SPEC.md`

現有條款已涵蓋本次處理（§6 第 4 項托盤選單含暫停／繼續；本次結論為不新增機制），目標 SPEC 不需新增或修改條款，故條款表無列，不需詢問使用者。

| clause | 使用者確認原話 |
|---|---|

| # | 使用者指令句（逐字） | 對應 |
|---|---|---|
| 1 | 挑一個 item 處理 game-fix | covered: SPEC.md §6 第 4 項（托盤選單：暫停／繼續排程）；本 item 的結論是維持現狀，不新增逾時機制 |

## State Tracker
- 現況：舊版流程已完成並經 QA 核准；使用者 2026-12-17 選「補跑 v4 流程」，目前補標記與補記錄。
- 分支表：

| branch | 內容 | 狀態 |
|---|---|---|
| b1 | 成因查證與結案記錄（item、PROCESS_LOG、plans Contract；只讀查證，不改程式碼） | COMPLETE |
- 下一步：final check（spec-check）→ run-mark end。

## b1 execute-item 記錄（2026-12-17，補跑；retroactive 技術 2 wrong-assertion-first）
- b1 的 COMPLETE 記錄（execute-item 稽核行 2026-12-17T14:41:11Z）：
exec-20261217-b1-scheduler-paused-close COMPLETE items=1 user_prompt_hash=38d21bf7
- 驗證腳本：`plans/scheduler-paused-overnight-close/evidence/chk-paused.ps1`；RED 輸出 `red-output.txt`（錯誤斷言：預期 `暫停逾時` 命中 1，實際 0）、GREEN 輸出 `green-output.txt`（預期 0，兩個原始碼檔 mtime 仍為 12-15 20:14，item 含「成因」「處置」）。
- 檢查器本身的真實失敗（technique 3）：第一次跑因腳本無 BOM、PS 5.1 把中文讀成亂碼，誤報 item 缺標題（`checker-bug-output.txt`）；加 BOM 後重跑。

## Baseline
- 2026-12-17 start 標記後、第一個分支前：本 run 變更的資產（item、PROCESS_LOG、plans Contract）無 `tests/self`；專案無 `STATE.md`，consistency script 不適用。結果：可跑的 baseline 檢查 0 項（red=0），無 baseline red。

## Session Log
- 2026-12-17 舊版流程完成（Contract→QA 2 輪→執行→QA 2 輪核准），未改任何程式碼。

Label: spec-map
Recorded command: powershell -NoProfile -ExecutionPolicy Bypass -File C:\Users\Rumi_v4\.claude\agent-framework\skills\project-run\script\check-spec-map.ps1 -ItemPath items\done-scheduler-paused-overnight-1216-20261217.md
```text
GREEN: target SPEC map is complete (0 changed clauses, 1 correspondence rows)
```
exit=0
- PROJECT-RUN-MARK: start at=2026-12-17T22:39:06+08:00

Label: check-references
Recorded command: powershell -NoProfile -ExecutionPolicy Bypass -File C:\Users\Rumi_v4\.claude\agent-framework\skills\project-run\script\check-references.ps1 -RepoRoot . -Paths project/repeatable/game-automation/game-scheduler/items/todo-2026-12-17-scheduler-paused-overnight-1216.md,project/repeatable/game-automation/game-scheduler/items/done-scheduler-paused-overnight-1216-20261217.md,project/repeatable/game-automation/game-scheduler/runtime/PROCESS_LOG.md,plans/scheduler-paused-overnight-close/scheduler-paused-overnight-close.md
```text
DELETED: project/repeatable/game-automation/game-scheduler/items/todo-2026-12-17-scheduler-paused-overnight-1216.md
commands/game-shared-change-guard.md: 3. 沒有其他 session 在跑，直接照一般流程做，事後仍建議在對應專案的 `PROCESS_LOG.md` 留一筆，方便之後接手的 session 知道共用檔案被動過。
commands/sikulix-maintain-checklist.md: **Pointer**：game-fix 專案 `runtime/PROCESS_LOG.md` 搬入段（2026-11-22 自知識庫搬出）`## 方法論 2：\`common.py\` \`detect_stage()\` 的 check-fallback 設計，會讓沒有獨立 check 的 FLOW 步驟同一週期被呼叫兩次（2026-09-14）`
commands/sikulix-maintain-checklist.md: **Pointer**：game-fix 專案 `runtime/PROCESS_LOG.md` 搬入段（2026-11-22 自知識庫搬出）`## 方法論 7：使用者給的程式碼範例，先找它在本codebase裡的真實出處，不要只看片段就憑記憶／類比自行加碼（2026-09-21）`
commands/sikulix-maintain-checklist.md: **Pointer**：game-fix 專案 `runtime/PROCESS_LOG.md` 搬入段（2026-11-22 自知識庫搬出）`## 方法論 8：「簡化程式碼寫法」跟「減少FLOW的state數量」是兩件不同的事，不能因為要簡化寫法就順便合併state（2026-09-21）`
commands/sikulix-maintain-checklist.md: **Pointer**：game-fix 專案 `runtime/PROCESS_LOG.md` 搬入段（2026-11-22 自知識庫搬出）`## Pattern 1：「成功後單次確認閘」（Post-Success Single-Confirmation Gate）`
commands/sikulix-maintain-checklist.md: **Pointer**：game-fix 專案 `runtime/PROCESS_LOG.md` 搬入段（2026-11-22 自知識庫搬出）`## 觀察（尚未列為正式 pattern，累積中）：跨帳號長呼叫佔用單執行緒主迴圈，導致另一帳號的逾時判定被排程延遲觸發`
commands/sikulix-maintain-checklist.md: **Pointer**：game-fix 專案 `runtime/PROCESS_LOG.md` 搬入段（2026-11-22 自知識庫搬出）`## Pattern 2：把「單一click後被動驗證」的FLOW範例風格，誤套進「多個不同click」的情境，\`method="find"\`悄悄吃掉真正該點的那一下（2026-09-21）`
REFERENCED-FILES:
commands/game-shared-change-guard.md
commands/sikulix-maintain-checklist.md
CHECK-REFERENCES: exit=0 paths=4 files=2
```
exit=0
- PROJECT-RUN-MARK: end kind=BLOCKED at=2026-12-17T22:53:58+08:00

## Final check log

### Final check round 1

```text
qa-1 | no | evidence: none | deviation: record-gap: no-spec: cannot find flow SPEC 4.2 (contract-plan-execute-qa-spec exists only as a reference at skills\project-run\SKILL.md:157 and README.md:12, never as a file)
qa-2 | no | evidence: none | deviation: record-gap: no-spec: cannot find flow SPEC 4.2
qa-3 | no | evidence: none | deviation: record-gap: no-spec: cannot find flow SPEC 4.2
qa-4 | no | evidence: none | deviation: record-gap: no-spec: cannot find flow SPEC 4.2
qa-5 | no | evidence: none | deviation: record-gap: no-spec: cannot find flow SPEC 4.2
qa-6 | no | evidence: none | deviation: record-gap: no-spec: cannot find flow SPEC 4.2
note | target clause check: covered claim holds | evidence: SPEC.md:48 (section 6 item 4); item:33; item:59 GREEN 0 changed clauses, 1 correspondence rows exit=0
note | b1 COMPLETE record matches the audit log | evidence: _audit.log:1 2026-12-17T14:41:11Z exec-20261217-b1-scheduler-paused-close COMPLETE items=1; plans\scheduler-paused-overnight-close\evidence
note | reviewer did not judge the cause claims (NAS log, ps1 counts) because qa-1..qa-6 cannot be judged without the flow SPEC | evidence: item:11-13
```

Verdict: CONTINUE (round 1, no on qa-1,qa-2,qa-3,qa-4,qa-5,qa-6; record gaps (fill them in yourself): qa-1,qa-2,qa-3,qa-4,qa-5,qa-6)
Script output (exit 1): CONTINUE: round 1, no on qa-1,qa-2,qa-3,qa-4,qa-5,qa-6; record gaps (fill them in yourself): qa-1,qa-2,qa-3,qa-4,qa-5,qa-6; redo only the branches owning the no questions, then a new fresh agent reruns the whole final check and its lines are recorded here

## 結尾記錄（BLOCKED）
- 總檢查 round 1：目標 SPEC 對應題 yes；qa-1..qa-6 全 no（record-gap: no-spec），原因是流程 SPEC `contract-plan-execute-qa-spec` §4.2 本機沒有檔案（記錄逐字見 `## Final check log`；reviewer 原回覆的 deviation 內 `no-spec | cannot` 因 record-gate-round 的欄位分隔限制改為 `no-spec: cannot`）。
- 這是工具／文件缺口（SKILL section 6、16）：已另開 item `items/todo-flow-spec-4-2-file-missing-for-final-check-20261217.md`，本 run 等它。
- 本 item 的產品結論不變：成因查證與結案完成、未改任何程式碼。
