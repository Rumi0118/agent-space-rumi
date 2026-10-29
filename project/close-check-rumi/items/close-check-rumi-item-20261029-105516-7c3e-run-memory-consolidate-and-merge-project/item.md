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

- 目前步驟：A、B 已發布（b810c5c）；C 專案併入發布中；D 本機快照待做
- 下一步：D 跑 /memory-consolidate 上傳快照 → check-references → gate-ready → /gate-qa → closeout

## Session Log

- 2026-10-29 Contract commit bb22430; 轉資料夾 c3e7dfb; 修正標準 11 後發布 113718a; 審查 PASS 發布 f986954 (本 item 已含上方 Contract review log)
- PROJECT-RUN-MARK: start at=2026-10-29T10:47:37+08:00
- 2026-10-29 A（memory-consolidate.md 簡化）與 B（close-check-rumi.md 新步驟 2）發布 b810c5c；C 專案併入：本 item 由 project/memory-consolidate/items/todo-run-consolidate-via-close-check-rumi-and-merge-project-20261029/ 改名搬到 project/close-check-rumi/items/close-check-rumi-item-20261029-105516-7c3e-run-memory-consolidate-and-merge-project/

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
