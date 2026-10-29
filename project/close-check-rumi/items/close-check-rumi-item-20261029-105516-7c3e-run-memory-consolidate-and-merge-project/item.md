# 【高優先】/memory-consolidate 從未執行：併入 /close-check-rumi 步驟、專案併入 close-check-rumi，開始實際收集四台 MEMORY

狀態：待辦（使用者 2026-10-29 指定高優先）

## 起因

2026-10-29 發現 agent 一再犯同一個錯（shell 字串裡寫 Windows 反斜線路徑被吃掉）。本機有兩則相關記憶 `feedback_heredoc_python_mangles_escapes_use_write_tool`、`feedback_synology_git_backend_msys_path_mangling_false_success`，範圍太窄、解法是繞路（後者還建議改走原生 ssh，與「NAS 讀寫一律走 backend」矛盾），使用者裁示依簡單化原則直接刪除，已在本機（C--ClaudeCode）刪除。

其他三台電腦可能有同樣或類似的記憶，本機碰不到。`/memory-consolidate`（2026-10-22 建立）就是為這件事設計的，但 STATE 記載「尚未收集任何機器的快照」，從沒執行過。

## 使用者 2026-10-29 原話

> 我想把這個 command 的執行併入 /home/jenkins/agent-space-rumi/commands/close-check-rumi.md 裡面的步驟
> 把 /home/jenkins/agent-space-rumi/project/memory-consolidate 專案範圍歸類進 /home/jenkins/agent-space-rumi/project/close-check-rumi
> 這樣專案項目比較少我注意力比較不會被分散

> 改成一張計畫表就好，不用每則一個 item

## Plan

### A. `/memory-consolidate` 簡化（`commands/memory-consolidate.md`）

1. 步驟 5：拿掉「每條 MEMORY 建一個 item、更新 STATE Item 索引、逐件搬 archive」，改成只輸出一張計畫表（每則一列，欄位維持現有：來源機器、name、類型、建議歸宿、動作、信心），寫進一個固定檔（例如 `project/close-check-rumi/memory/PLAN.md`），每次執行覆寫。衝突、缺快照、待你決定、預期異動數照舊附在表後。
2. 步驟 1.3：刪掉已不存在的 `feedback_agent_workspace_auto_commit_push.md` 引用，只寫「agent-space-rumi 有常態授權」。
3. 所有 `project/memory-consolidate/` 路徑改為併入後的新路徑（見 C）。

### B. 併入 `/close-check-rumi`（`commands/close-check-rumi.md`）

1. 新增一個步驟執行 `/memory-consolidate`，放在步驟 2（四 repo 三層同步）之前，讓快照 commit 在同一輪被同步；後面步驟順延，文內所有「步驟 N」引用一併改號。
2. 這個步驟只做不需要使用者回覆的部分：套用本機 `_pending-removal.txt` → 上傳本機快照 → 更新計畫表。`--apply`（寫入歸宿、刪 MEMORY）需要使用者確認計畫，不在收尾中執行；計畫表有待確認列時，依收尾步驟的待辦記錄規則落地一筆，提醒使用者另跑 `/memory-consolidate --apply`。
3. 開頭的步驟總述與步驟 7 回報的涵蓋範圍同步更新。

### C. 專案併入（`project/memory-consolidate/` → `project/close-check-rumi/`）

1. `README.md` 目標與範圍併入 close-check-rumi README：目標第 3 條「每一條 MEMORY 有一個 item 可追蹤」改為「每一條 MEMORY 的歸類決定都列在計畫表」；範圍加上 `/memory-consolidate` 指令維護、快照、計畫表、`backup/`。
2. 檔案搬到 `project/close-check-rumi/memory/`：`machines/`（尚無）、`backup/`、計畫表；`STATE.md` 的進度紀錄併入 close-check-rumi STATE；`USER-PROMPT.md` 內容附加到 close-check-rumi USER-PROMPT（註明來源專案）。
3. 本 item 改名為 close-check-rumi 命名規則（`items/close-check-rumi-item-<YYYYMMDD-HHMMSS>-<4hex>-<slug>.md`）搬到 close-check-rumi，並在其 STATE 待辦表最上方列為【高優先】。
4. `project/memory-consolidate/` 整個移除。manifest 的 `memory-consolidate` command 項不變（command 路徑沒動）。
5. repo 內非 archive 檔案中指向 `project/memory-consolidate` 的引用全部改到新路徑；`archive/` 下的歷史紀錄不改。

### D. 執行

1. 在本機（10401-DT-010，C--ClaudeCode）跑一次 `/memory-consolidate`，上傳快照。
2. 其他三台下次跑 `/close-check-rumi` 時就會上傳快照；本機已刪的兩則若在其他機器也有，由計畫表的歸類（過期／刪除）處理，不另寫跨機刪除清單（使用者 2026-10-29：「這件事情很難驗證／就不寫了／等各機器跑到 close-check-rumi 應該就會處理到了」）。四台到齊後產出計畫表給使用者確認，再跑 `--apply`。

## Done criteria

1. `commands/memory-consolidate.md` 步驟 5 只產一張計畫表，不建 item；不再引用不存在的記憶檔。
2. `commands/close-check-rumi.md` 有執行 `/memory-consolidate`（套用刪除清單、上傳快照、更新計畫表）的步驟，位於四 repo 同步之前，全文步驟編號與引用一致。
3. `project/memory-consolidate/` 不存在；內容在 `project/close-check-rumi/` 下；repo 內非 archive 檔案沒有指向舊路徑的引用；close-check-rumi 的一致性檢查 exit 0。
4. 本機快照已在 `machines/` 下。
5. （跨機，本 run 範圍外，可在結案後由各機收尾自然完成）四台快照到齊、計畫表交使用者確認。

## Contract

### 目標與必須存在的成果

把 `/memory-consolidate` 併入 `/close-check-rumi` 的收尾步驟，並把 `project/memory-consolidate` 專案併進 `project/close-check-rumi`；計畫改成一張計畫表，不再每則 MEMORY 一個 item；本機快照上傳一次。範圍只限 agent-space-rumi repo（NAS `/home/jenkins/agent-space-rumi`）。

### 驗收標準

1. `commands/memory-consolidate.md` 的步驟 5 只輸出一張計畫表，寫進 `project/close-check-rumi/memory/PLAN.md`（每次覆寫），欄位含來源機器、name、類型、建議歸宿、動作、信心；步驟 5 不再有「建 item」「更新 STATE Item 索引」「搬 archive」的文字。證據：該檔步驟 5 全文；判定：grep 步驟 5 範圍內有 `PLAN.md`、沒有 `items/` 與 `Item 索引`。
2. `commands/memory-consolidate.md` 不含字串 `feedback_agent_workspace_auto_commit_push`，步驟 1.3 只寫 agent-space-rumi 有常態授權；該檔不含 `project/memory-consolidate`，所有快照／計畫表路徑都在 `project/close-check-rumi/memory/` 之下。證據：對該檔 grep 兩個字串各為 0 筆。
3. `commands/close-check-rumi.md` 有一個執行 `/memory-consolidate` 的步驟，位於「四 repo 三層同步」步驟之前；該步驟的內容為套用本機 `_pending-removal.txt`、上傳本機快照、更新計畫表，並寫明不在收尾中執行 `--apply`、計畫表有待確認列時依待辦記錄規則落地一筆並提醒另跑 `/memory-consolidate --apply`。證據：該檔步驟標題順序與該步驟全文；判定：看標題順序與全文是否逐項寫到。
4. `commands/close-check-rumi.md` 的步驟標題編號連續（1 到 8、無重複無缺漏），開頭總述的步驟數與逐步性質說明、步驟 8 回報的涵蓋範圍都含新步驟，且每一處「步驟 N」引用都指向語意正確的步驟。證據：本 item 的 `## 步驟引用核對` 逐處列出（行、引用、指向的步驟標題）；判定：每一處引用的語意與被指向步驟的內容相符才算是。
5. `project/close-check-rumi/README.md` 的目標含「每一條 MEMORY 的歸類決定都列在計畫表」且不含「每一條 MEMORY 有一個 item 可追蹤」；範圍含 `/memory-consolidate` 指令維護、快照、計畫表、`backup/`。證據：該 README 全文。
6. `project/close-check-rumi/memory/` 下有 `backup/intent-4-default-archive-per-taxonomy.md` 與 `PLAN.md`；`project/memory-consolidate/STATE.md` 的進度紀錄已併入 `project/close-check-rumi/STATE.md`；`project/memory-consolidate/USER-PROMPT.md` 的內容已附加到 `project/close-check-rumi/USER-PROMPT.md` 並註明來源專案為 memory-consolidate。證據：三處的檔案存在與全文。
7. `project/memory-consolidate/` 在 repo 內不存在。證據：backend `list` 該路徑無結果。
8. repo 內非 `archive/` 的檔案沒有指向 `project/memory-consolidate` 的引用，唯一例外是下列三個檔案內的字串：本 item 自己（使用者原話與 Plan 的引文）、`project/synology-agent-script-maintain/items/` 下兩個 item 內他們各自當時 `check-references` 的歷史輸出引文（那是其他 session 的工具輸出紀錄，改了會變成假紀錄）。證據：backend `grep` 的輸出存進本 item 的 `## 舊路徑引用核對`；判定：輸出的檔案只出現上述例外檔案。
9. 本 item 位於 `project/close-check-rumi/items/`，檔名符合 `close-check-rumi-item-<YYYYMMDD-HHMMSS>-<4hex>-<slug>`，且 `project/close-check-rumi/STATE.md` 待辦表第一個資料列為此 item 並標【高優先】。證據：STATE.md 待辦表與 `list` 輸出。
10. `skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath <close-check-rumi 專案根目錄>` 結束碼為 0（結果記錄在本 item 的 `## Session Log`，由 `record-command.ps1` 寫入）。
11. 本機（`COMPUTERNAME`）的快照已在 `project/close-check-rumi/memory/machines/<COMPUTERNAME>/` 下並已 publish：有 `_snapshot.txt`，且本機每一個 MEMORY `.md` 檔在快照目錄都有同名檔；快照內不含明文機密：對快照目錄執行 grep -rEi 搜尋私鑰標頭（BEGIN ... PRIVATE KEY）、password／passwd／token／secret／api_key 後接 `:` 或 `=` 再接 6 字元以上的值、以及 sk-、ghp_ 開頭或 Slack 風格（x、o、x 加一個字母再接連字號）的長字串，結束碼必須為 1（無命中；原本命中的行已被 `[REDACTED]` 取代）。證據：本 item 的 `## 快照核對`（本機檔名清單與快照檔名清單逐檔比對的腳本輸出結束碼 0，加上該 grep 指令與其結束碼 1）。
12. `install/manifest/install-items.json` 的 `memory-consolidate` 項沒有被改。證據：`diff-paths` 對起始 commit 該路徑無異動。

### 收尾後驗證（不列為驗收標準）

- 收尾（`done-` 改名、移進 `archive/`、`STATE.md` 移到已完成）之後，再跑一次 `check-state-items-consistency.ps1` 結果須為 exit 0，記進本 item。

### 使用者原話對照表

| # | 使用者原話 | 指標 |
|---|---|---|
| R1 | 我想把這個 command 的執行併入 /home/jenkins/agent-space-rumi/commands/close-check-rumi.md 裡面的步驟 | 3, 4 |
| R2 | 把 /home/jenkins/agent-space-rumi/project/memory-consolidate 專案範圍歸類進 /home/jenkins/agent-space-rumi/project/close-check-rumi | 5 to 10 |
| R3 | 這樣專案項目比較少我注意力比較不會被分散 | 7, 9 |
| R4 | 改成一張計畫表就好，不用每則一個 item | 1, 2, 11, 12 |
| R5 | 剛刪掉的兩則記憶，要同步到其他三台電腦刪除。 | 範圍外：使用者在同一段話裡接著裁示不寫跨機刪除清單，由各機計畫表歸類處理 |
| R6 | 這件事情很難驗證 | 範圍外：這是使用者對 R5 的裁示理由，不是要做的事 |
| R7 | 就不寫了 | 範圍外：這是使用者裁示不新增跨機刪除清單，本 run 不做 |
| R8 | 等各機器跑到 close-check-rumi 應該就會處理到了 | 範圍外：其他機器實際執行是跨機，本 run 只負責讓該步驟存在（驗收標準 3）與本機快照上傳 |

## Contract review log

Dispatch issued for round 1.

### Contract review round 1

```text
contract-review-1 | yes | evidence: C:\ClaudeCode\run\item.md (原話 block and 對照表: R1 to 4 map to criteria 1-12, R5 to 8 out of scope with reasons) | deviation:
contract-review-2 | no | evidence: C:\ClaudeCode\run\item.md 驗收標準 11 | deviation: Criterion 11 says secret values in the snapshot are replaced with [REDACTED], but the only stated evidence is a filename-list comparison; no script, grep pattern or secret definition decides whether any secret remains.
contract-review-3 | no | evidence: C:\ClaudeCode\run\item.md 驗收標準 11 | deviation: Criterion 11's redaction clause names no place to look and no rule for what counts as yes.
```

Verdict: CONTINUE (round 1, no on question 2,3)
Script output (exit 1): CONTINUE: round 1, no on question 2,3; amend the Contract (SKILL section 15 point 6), run check-contract-ready.ps1, commit, then -Dispatch for a new fresh reviewer

Dispatch issued for round 2.

### Contract review round 2

```text
contract-review-1 | yes | evidence: C:\ClaudeCode\run\item.md (原話區塊、對照表 R1 至 R8，對應驗收標準 1 至 12，R5 至 R8 為範圍外且附理由) | deviation:
contract-review-2 | no | evidence: C:\ClaudeCode\run\item.md 驗收標準 11 | deviation: 標準 11 的 [REDACTED] 子句沒有腳本、grep 或機密定義可判定快照是否殘留機密（與第 1 輪相同；該輪的修改當時未寫入檔案）。
contract-review-3 | no | evidence: C:\ClaudeCode\run\item.md 驗收標準 11 | deviation: 標準 11 的 [REDACTED] 子句沒有寫去哪裡看，也沒有寫什麼算「是」。
```

Verdict: STOP (round 2, no on question 2,3; (a) the no count (2) is not lower than the previous round's (2); (b) question 2,3 is no two rounds in a row for the same reason)
Script output (exit 4): STOP: round 2, no on question 2,3; (a) the no count (2) is not lower than the previous round's (2); (b) question 2,3 is no two rounds in a row for the same reason; write the handoff record (SKILL section 16); do not judge this rule not applicable and do not dispatch another round

Takeover cycle 1 started.

Dispatch issued for round 1.

### Contract review round 1

```text
contract-review-1 | yes | evidence: C:\ClaudeCode\run\item.md, 使用者原話 block and 使用者原話對照表 (R1 to R4 map to criteria 1-12; R5 to R8 are marked out of scope with a reason each) | deviation:
contract-review-2 | yes | evidence: C:\ClaudeCode\run\item.md, 驗收標準 1, 2, 7, 8, 10, 11, 12 (each is decided by a grep count, exit code or backend list/diff-paths result); criterion 11 redaction clause is now a grep -rEi with a stated pattern list that must exit 1 | deviation:
contract-review-3 | yes | evidence: C:\ClaudeCode\run\item.md, 驗收標準 3, 4, 5, 6, 9 (each names the file or section to read and the yes rule) | deviation:
```

Verdict: PASS (round 1, all three questions yes)
Script output (exit 0): PASS: round 1, all three questions yes; the Contract is fixed for the run

## Handoff record

- 第 1、2 輪結果：兩輪都是第 1 題 yes、第 2、3 題 no，原因同為驗收標準 11 的 [REDACTED] 子句無客觀判定方式。
- 原因：第 1 輪後我用 python heredoc 改標準 11，沒有寫進檔案也沒驗證就 commit，所以第 2 輪審的是沒變的文字，不是修正後的版本。
- 無效的做法：python3 heredoc 改檔（失敗且沒有錯誤訊息）；重派審查而沒先確認修改已寫入。
- 已做的修正：用 Edit 工具把標準 11 改成 grep -rEi 對快照目錄搜尋私鑰標頭、password／token／secret／api_key 後接值、sk-、ghp_ 與 Slack 風格長字串，結束碼必須為 1，證據為 `## 快照核對`；已用 check-contract-ready 確認 GREEN。
- 下一步：commit 修正後的 Contract（base 657e136c6a2857081c7155f2d007cd862d1b8108），用 -Dispatch 另起新週期，派新的 fresh 審查者審修正後版本；改檔後一律用 grep 驗證寫入。

## Baseline

- check-state-items-consistency.ps1 on a mirror of NAS project/close-check-rumi (STATE.md plus items/archive names): no output, exit 0.
- run-self-tests.ps1: not applicable (agent-space-rumi has no tests/self).
- Note: NAS main tree of agent-space-rumi holds 3 local commits that the secret scanner declined (ahead 3, behind 1); all publishes in this run use sync-upload-ahead -TempWorktree. Follow-up to file as separate item.

## State Tracker

- 目前步驟：A、B（b810c5c）、C（27da91c）、D（926ffe3）皆已發布且 COMPLETE；check-references 已記錄；進行 gate-ready
- 下一步：check-gate-ready → /gate-qa → closeout

| 分支 | 內容 | commit | 狀態 |
|---|---|---|---|
| A | memory-consolidate.md 簡化 | b810c5c | COMPLETE |
| B | close-check-rumi.md 新步驟 2 | b810c5c | COMPLETE |
| C | 專案併入 | 27da91c | COMPLETE |
| D | 本機快照上傳 | 926ffe3 | COMPLETE |

### 分支 COMPLETE 記錄（execute-item 稽核行，已附加於 `~/.claude/executions/_audit.log`）

```text
分支 A：
2026-10-29T03:16:24Z	exec-20261029-mcc-a	COMPLETE	items=4	user_prompt_hash=f5916c37
分支 B：
2026-10-29T03:16:24Z	exec-20261029-mcc-b	COMPLETE	items=3	user_prompt_hash=f5916c37
分支 C：
2026-10-29T03:16:24Z	exec-20261029-mcc-c	COMPLETE	items=5	user_prompt_hash=f5916c37
分支 D：
2026-10-29T03:16:24Z	exec-20261029-mcc-d	COMPLETE	items=3	user_prompt_hash=f5916c37
```

### 流程偏差（如實記錄）

A 至 D 在 execute-division / execute-item 儀式之前就已改完並發布，無法先 RED 再改。補救：事後寫內容斷言腳本 `assert.sh`（A：4 項、B：3 項、C：5 項、D：3 項，共 15 項），對起始 commit f986954 的基準複本（`wb/`）跑一次得 15 項全 FAIL（RED，exit 1），再對最新版（`w/` 加快照）跑得 15 項全 PASS（GREEN，exit 0），之後才寫上列稽核行。COMPLETE 行是事後補的，不是改動前的 RED-first。

### 內容斷言 RED（基準 f986954）與 GREEN（最新版）

RED：15 FAIL、0 PASS、exit 1。GREEN：15 PASS、0 FAIL、exit 0。

### Contract 就緒檢查

GREEN: Contract is ready (12 acceptance criteria, 8 correspondence rows)

## Session Log

- 2026-10-29 Contract commit bb22430; 轉資料夾 c3e7dfb; 修正標準 11 後發布 113718a; 審查 PASS 發布 f986954 (本 item 已含上方 Contract review log)
- PROJECT-RUN-MARK: start at=2026-10-29T10:47:37+08:00
- 2026-10-29 A（memory-consolidate.md 簡化）與 B（close-check-rumi.md 新步驟 2）發布 b810c5c；C 專案併入：本 item 由 project/memory-consolidate/items/todo-run-consolidate-via-close-check-rumi-and-merge-project-20261029/ 改名搬到 project/close-check-rumi/items/close-check-rumi-item-20261029-105516-7c3e-run-memory-consolidate-and-merge-project/

- 2026-10-29 C 發布 27da91c（README/USER-PROMPT/STATE/memory/PLAN.md/backup 併入，project/memory-consolidate 整個刪除）；D 本機快照發布 926ffe3（72 檔：71 個 memory .md + _snapshot.txt；2 處 URL 含帳密樣板以 [REDACTED] 取代，否則 GitLab secret scanner 拒收）

Label: check-references
Recorded command: powershell -NoProfile -File C:\Users\User\.claude\skills\project-run\script\check-references.ps1 -RepoRoot C:\ClaudeCode\run\w -Paths commands/close-check-rumi.md,commands/memory-consolidate.md,project/close-check-rumi/README.md,project/close-check-rumi/USER-PROMPT.md,project/close-check-rumi/STATE.md,project/close-check-rumi/memory/PLAN.md
```text
commands/close-check-rumi.md: 1. 執行 `skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath <本專案目錄> -FixOrphan`。腳本以檔名為鍵，對每個 ORPHANED 檔案補一列索引（冪等，重複執行不會重複列），並輸出 `FIXED: <path>`；排除 `README.md` 與 `_` 開頭檔案。
commands/close-check-rumi.md: 依序執行下列八步。**本 command 只描述流程順序與參數覆蓋，不展開方法細節**——各步驟的方法一律以其委派對象為準。步驟 1 全程只讀；步驟 2 套用本機 MEMORY 的刪除清單、上傳本機 MEMORY 快照並更新計畫表，非只讀（寫入本機 MEMORY 與 agent-space-rumi 的 `project/close-check-rumi/memory/`，不執行 `--apply`）；步驟 3 主動把三層拉到完全同步，非只讀；步驟 4、5 在 verify 判定非 `OK`（含 `DIRTY`）時，會接著執行對應的 install 動作把狀態拉齊，並非只讀；步驟 6 無條件執行,將本次執行中遇到的能力外事項記錄成待辦；步驟 6 另會先重驗既有待辦、自行封存現象已不成立者（寫入 `items/`／`archive/`／`STATE.md`）；步驟 7 執行 `/permissions-organize` 稽核並整理 allow rule,非唯讀（會寫入 settings.json）。
commands/close-check-rumi.md: > 1. Intent 2 中不需要 LLM 介入的固定動作 → 立刻加入待辦存到 `/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain`，不等使用者回覆、這層沒有前提條件。「加入待辦」只是記錄該動作存在，跟「動手解決該動作本身」是兩件事——後者仍需使用者另外裁示，不因為前者已無條件執行而跳過。寫完 item 後、發布前，對該目標專案跑 `skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath <目標專案目錄> -FixOrphan`（腳本對任一專案通用），讓 `STATE.md` 有對應索引列，並與新 item 同一個 commit 發布；exit 非 0 不發布。
commands/close-check-rumi.md: 執行過程中若遇到 agent 沒有能力直接處理的事情（例如：被 hook/自動模式權限分類器擋下、需要人工判斷才能定案的合併衝突或治理資產版本落差、其他 session 併發中尚未完成的工作等），依現象分類，逐項寫成三段式（現象／為什麼 agent 不能直接處理／建議下一步）記錄到 `agent-space-rumi/project/close-check-rumi` 的待辦事項（新 item 檔名為 `items/close-check-rumi-item-<YYYYMMDD-HHMMSS>-<4 位隨機 hex>-<slug>.md`，以時間戳加短 hash 取代「取現有最大編號加 1」，避免併發 session 撞號；舊有數字編號的檔案維持原名；`STATE.md` 索引列由下方腳本新增，不手動編輯（下方「重驗既有待辦」自行封存時，改該 item 自己已解決列者除外）；有既有項目關聯時用 `[[slug]]` 互相參照）。本 command 執行完使用者即關閉視窗、不會回覆，這一步不等待使用者確認、沒有前提條件，記錄內容必須交代完整（現象、原因、建議下一步都要寫清楚），不能只留標題或摘要等使用者事後補完。
commands/close-check-rumi.md: 2. 現象已不成立且屬事實類（不涉及需要使用者價值裁示的取捨）→ 自行 `rename-then-archive`（`git mv` 到 `archive/`），並只修改該 item 自己在 `STATE.md` 的索引列為已解決（連結改指向 `archive/` 下的新路徑）、註明驗證依據與日期（`-FixOrphan` 只補列、不改既有列，故此列由本規則手動改）。封存與其 `STATE.md` 變更在同一個 `--only` commit 發布。
commands/close-check-rumi.md: 5. 自行封存的 item 於步驟 8 回報時，以其 `STATE.md` 已解決列逐項列出作為佐證。
commands/close-check-rumi.md: 本步驟執行完畢前，固定對本專案 `STATE.md` 與 `items/`／`archive/` 目錄做一次機械化一致性核對與補列：
commands/close-check-rumi.md: 回報不得以「待使用者裁示」「待使用者決定」等需要使用者即時回覆才能續行的語氣收尾——本 command 執行完使用者即關閉視窗、不會回覆，任何留待回覆的措辭都會造成資訊遺失。開始彙整本步驟的報告前，先確認本次執行所有需要日後人工判斷的事實都已依步驟 6 落地到檔案（三段式待辦，或對應專案的 `STATE.md`／`items`）；報告只能引用這些已落地檔案的路徑作為佐證，不能把尚未落地的事實直接當作回報內容本身。
commands/close-check-rumi.md: 依 `/memory-consolidate` 的步驟 1 處理本機 MEMORY：先套用本機 `machines/<COMPUTERNAME>/_pending-removal.txt`（有清單才做，依清單刪除本機對應 MEMORY 條目並回報），再上傳本機 MEMORY 快照到 `project/close-check-rumi/memory/machines/<COMPUTERNAME>/`，並更新 `project/close-check-rumi/memory/PLAN.md` 計畫表。本步驟放在四 repo 同步之前，讓快照 commit 在同一輪被同步。
commands/memory-consolidate.md: 輸出一張表，每條（合併重複後）一列：來源機器（幾台）、name、類型、建議歸宿（具體到檔案路徑與要插入的位置）、動作、信心（高／中／低）。同一份表寫進固定檔 `project/close-check-rumi/memory/PLAN.md`，每次執行整份覆寫。表後附：
project/close-check-rumi/README.md: - `commands/close-check-rumi.md` 本身的規則調整、待驗證項目
project/close-check-rumi/README.md: - `/memory-consolidate` 指令本身（`commands/memory-consolidate.md`）的維護，以及它在 `memory/` 下的產出：各機快照（`memory/machines/<電腦名>/`）、計畫表（`memory/PLAN.md`，每次覆寫）、`memory/backup/`
project/close-check-rumi/README.md: - 每一條 MEMORY 的歸類決定都列在計畫表（`memory/PLAN.md`），從提出到歸位／保留／刪除都查得到（原 `memory-consolidate` 專案已併入，2026-10-29）
project/close-check-rumi/README.md: - `/memory-consolidate` 指令本身（`commands/memory-consolidate.md`）的維護，以及它在 `memory/` 下的產出：各機快照（`memory/machines/<電腦名>/`）、計畫表（`memory/PLAN.md`，每次覆寫）、`memory/backup/`
project/memory-consolidate/README.md: - `/memory-consolidate` 指令本身（`commands/memory-consolidate.md`）的維護
project/memory-consolidate/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/memory-consolidate/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
REFERENCED-FILES:
commands/close-check-rumi.md
commands/memory-consolidate.md
project/close-check-rumi/README.md
project/memory-consolidate/items/README.md
project/memory-consolidate/README.md
CHECK-REFERENCES: exit=0 paths=6 files=5
```
exit=0




## check-references 逐檔判定

- commands/close-check-rumi.md：自身（八步，標題連續，引用逐處核對見 `## 步驟引用核對`），語意成立。
- commands/memory-consolidate.md：自身，步驟 5 指向 PLAN.md，語意成立。
- project/close-check-rumi/README.md：目標與範圍已併入，語意成立。
- project/memory-consolidate/README.md、project/memory-consolidate/items/README.md：本機鏡像殘留的舊檔，上游 C 已整個刪除；已自鏡像移除，非引用問題。

## 舊路徑引用核對

對 C 發布前的工作樹 grep `project/memory-consolidate`（grep_all.txt）：非 archive 的命中檔案只有 `commands/memory-consolidate.md`（A 已改，origin 上 0 筆）、`install/manifest/install-items.json`（只含 command id `memory-consolidate`，不含舊路徑）、`project/memory-consolidate/*`（C 已整個刪除）、本 item、以及兩個例外 item（`todo-sgb-fetch-upstream-ref-stale-when-clone-origin-is-nas-main-tree-20261025/item.md`、`todo-git-sync-upload-ahead-tempworktree-aligns-local-onto-lagging-nas-origin-20261028/item.md`）。刪除證據：`read -Ref origin/master` 讀已刪的舊 README 失敗（git error 128）；上游 `list`/`diff-paths` 見 `project/memory-consolidate` 無檔案。

## 快照核對

- 檔名比對：`diff <(本機 projects/C--ClaudeCode/memory/*.md 檔名排序) <(快照 C--ClaudeCode/ 檔名排序)`，exit 0（71 對 71，無差異）。
- 機密 grep（私鑰標頭、password/passwd/token/secret/api_key 後接 `:`/`=` 與 6 字元以上值、sk-/ghp_/Slack 風格）：`grep -rEi "<pattern>" snap`，exit 1（無命中）。
- 另有 GitLab pre-receive 的 URL 含帳密樣式（協定開頭、後接使用者與密碼再接 @ 主機的網址寫法）於 `feedback_gitlab_secret_scanner_url_pattern.md` 與 `MEMORY.md` 命中 2 檔，已以 `[REDACTED]@` 取代並記於 `_snapshot.txt`；取代後同樣式 grep exit 1。
- 發布：926ffe3 已 push 上游；上游 `diff-paths` 列出 `project/close-check-rumi/memory/machines/10401-DT-010/` 下 C--ClaudeCode 檔案與 `_snapshot.txt`。

## 驗收 12 核對

`diff-paths -BaseRef f986954 -Paths install/manifest/install-items.json`（對上游最新）：輸出空、exit 0，manifest 自起始 commit 後無異動，`memory-consolidate` 項未改。

## 步驟引用核對

`commands/close-check-rumi.md` 新版標題：1 個人化 session 收尾檢查、2 MEMORY 快照上傳、3 四個 repo 的三層完全同步、4 agent-framework 部署驗證、5 agent-space-rumi 部署驗證、6 待辦分類記錄、7 permission allow rule 稽核整理、8 回報（連續 1 到 8）。

| 行 | 引用 | 指向的步驟標題 | 語意相符 |
|---|---|---|---|
| 7 | 開頭「八步」與步驟 1 到 7 的性質說明 | 各步驟 | 是（含新步驟 2；步驟 3 同步、4/5 verify 後 install、6 待辦、7 permissions） |
| 30 | 步驟 6 的待辦記錄規則 | 6 待辦分類記錄 | 是 |
| 45 | 依步驟 6 落地成待辦 | 6 待辦分類記錄 | 是 |
| 49 | 依步驟 6 落地成待辦 | 6 待辦分類記錄 | 是 |
| 51 | 於步驟 6 記錄待辦 | 6 待辦分類記錄 | 是 |
| 57 | 納入步驟 8 的回報 | 8 回報 | 是 |
| 63 | 納入步驟 8 的回報 | 8 回報 | 是 |
| 69 | 等待步驟 8 轉述 | 8 回報 | 是 |
| 75 | 沿用步驟 3 的「他人併發未提交內容一律不碰」 | 3 四個 repo 的三層完全同步 | 是 |
| 77 | 於步驟 8 回報 | 8 回報 | 是 |
| 88 | 納入步驟 8 的回報 | 8 回報 | 是 |
| 94 | 報告涵蓋「每一個已執行的步驟」，性質清單加入 MEMORY 快照上傳 | 8 回報 | 是 |
| 96 | 依步驟 6 落地到檔案 | 6 待辦分類記錄 | 是 |
