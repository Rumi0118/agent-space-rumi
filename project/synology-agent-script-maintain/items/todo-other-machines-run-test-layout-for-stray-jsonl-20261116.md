# 其他電腦各自跑 permission-lifecycle 的 test-layout，確認 skill 根目錄沒有殘留 jsonl

## 背景

- 來源：`todo-permission-lifecycle-test-layout-stray-jsonl-at-skill-root-20261116` 的待處理第 3 點。2026-09-30 15:05 有測試把 `execution-log.jsonl`、`deny-log.jsonl` 寫進 skill 根目錄；該 item 已在本機處理完。
- 殘留檔被 `.gitignore` 忽略，git status 看不到，只存在於當時跑過測試的那幾台電腦，必須各機自己查。

## 待處理

1. 每台電腦在 `~/.claude/skills/permission-lifecycle/`（即 agent-space-rumi 的 `skill/permission-lifecycle/`）跑 `tests/self/test-layout.ps1`。
2. 結果紅且是 `execution-log.jsonl` 或 `deny-log.jsonl` 殘留時，用 `mv` 搬到 `~/.claude/hooks/permission-lifecycle/archive/stray-<原檔 mtime 日期>-<原檔名>`，不刪除；再跑一次確認轉綠。
3. 每台把結果（綠／搬了哪些檔）記在本 item，全部電腦記完就封存。

## 本地佇列

執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-other-machines-run-test-layout-for-stray-jsonl-20261116.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| todo-other-machines-run-test-layout-for-stray-jsonl-20261116-split | `delegate/todo-other-machines-run-test-layout-for-stray-jsonl-20261116-split/out/` | 已回收 |
| todo-other-machines-run-test-layout-for-stray-jsonl-20261116-split-c1 | `delegate/todo-other-machines-run-test-layout-for-stray-jsonl-20261116-split-c1/out/` | BLOCKED（PRL BLOCKED task=todo-other-machines-run-test-layout-for-stray-jsonl-20261116 executor=mac-mini reason=retry cap: 3 rounds ran but gave a wrong or failed result; this task has done-criteria=4 expected-output-lines=80; hint: one behavior per task; add the failure reason to task.md, rewrite or split t） |
| todo-other-machines-run-test-layout-for-stray-jsonl-20261116-split-c2 | `delegate/todo-other-machines-run-test-layout-for-stray-jsonl-20261116-split-c2/out/` | BLOCKED（PRL BLOCKED task=todo-other-machines-run-test-layout-for-stray-jsonl-20261116 executor=mac-mini reason=retry cap: 3 rounds ran but gave a wrong or failed result; this task has done-criteria=4 expected-output-lines=80; hint: one behavior per task; add the failure reason to task.md, rewrite or split t） |
| todo-other-machines-run-test-layout-for-stray-jsonl-20261116-split-c3 | `delegate/todo-other-machines-run-test-layout-for-stray-jsonl-20261116-split-c3/out/` | BLOCKED（PRL BLOCKED task=todo-other-machines-run-test-layout-for-stray-jsonl-20261116 executor=mac-mini reason=same failure: [C1] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| todo-other-machines-run-test-layout-for-stray-jsonl-20261116-split-c4 | `delegate/todo-other-machines-run-test-layout-for-stray-jsonl-20261116-split-c4/out/` | BLOCKED（PRL BLOCKED task=todo-other-machines-run-test-layout-for-stray-jsonl-20261116 executor=mac-mini reason=same failure: [C1] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| todo-other-machines-run-test-layout-for-stray-jsonl-20261116-split-c6 | `delegate/todo-other-machines-run-test-layout-for-stray-jsonl-20261116-split-c6/out/` | BLOCKED（PRL BLOCKED task=todo-other-machines-run-test-layout-for-stray-jsonl-20261116 executor=mac-mini reason=same failure: [C1] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |

## 執行指示

（2026-11-27，/auto-project-run review-5）

# 第 1 段：各台機器都跑過 test layout 檢查，確認沒有散落的 jsonl

- 目標：各台機器都跑過 test layout 檢查，確認沒有散落的 jsonl。
- 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。
- 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa。
- 做法：每台跑完在 State Tracker 記機器名與結果，全部機器都跑過才結案；本機跑不到的機器留待該機 session。
- 已裁決：（無）

## Contract

### 目標與必須存在的成果

目標：在本機（機器名 `10401-DT-010`）跑 permission-lifecycle 的 `tests/self/test-layout.ps1`，確認 skill 根目錄沒有殘留的 `execution-log.jsonl`、`deny-log.jsonl`，把機器名與結果記進本 item；本機以外的機器各自要跑的部分，因為從本機碰不到，依 §17「未滿足的完成條件」另開新 item 交給那些機器的 session。

範圍：
(a) 本機：`~/.claude/skills/permission-lifecycle/` 跑 `tests/self/test-layout.ps1`；若紅且原因是上述兩個殘留檔，依本 item「待處理」第 2 點用 `mv` 搬到 `~/.claude/hooks/permission-lifecycle/archive/stray-<mtime 日期>-<原檔名>`，不刪除，再跑一次。
(b) 本 item 的 State Tracker 記機器名與結果。
(c) 本機以外的機器：新開一個 todo item 與 STATE.md 列，寫明它們各自要做的事。
(d) 不改任何 skill 程式或文件。

### 驗收標準

1. 本機測試：用 `script/record-command.ps1` 在 `~/.claude/skills/permission-lifecycle/` 跑 `tests/self/test-layout.ps1`，記錄的 exit code 是 0（label `layout-run`）。若 `layout-run` 的 exit code 不是 0，就另用 `script/record-command.ps1` 記搬檔（label `layout-move`，exit code 0，命令只有 `mv` 到 `archive/stray-<mtime 日期>-<原檔名>`）與重跑（label `layout-rerun`，exit code 0）；成立條件：`layout-run` 的 exit code 是 0，或 `layout-move` 與 `layout-rerun` 的 exit code 都是 0。
2. 沒有殘留：用 `script/record-command.ps1` 記兩個檢查，每個都是單一 PowerShell 命令、以 exit code 判定。(a) label `stray-check`：命令是 `exit` 加上 `Test-Path` 檢查 skill 根目錄 `~/.claude/skills/permission-lifecycle/` 底下 `execution-log.jsonl` 與 `deny-log.jsonl` 任一個存在就回 1，都不存在回 0；成立條件 exit code 是 0。(b) label `archive-check`：命令是 `exit` 加上 `Test-Path` 檢查 `~/.claude/hooks/permission-lifecycle/archive/` 底下 `stale-code-20261116104929`、`stray-20260930-deny-log.jsonl`、`stray-20260930-execution-log.jsonl` 三個既有名稱，三個都在回 0，少任何一個回 1；成立條件 exit code 是 0（即沒有刪除既有檔）。
3. 本機結果入帳：用 `script/record-command.ps1` 記 label `tracker-line`，命令是單一 `grep -qE` 對本 item 檔找一行；行首錨點 `^` 讓 Contract 本文與其他段落的行不會符合；成立條件 exit code 是 0。命令的比對字串由 `layout-run` 的 exit code 決定，兩種情況各只有一條命令，所以 exit code 本身就判出結果字串：`layout-run` 的 exit code 是 0 時，命令的樣式是 `^- 機器 10401-DT-010 .*結果: 綠`；`layout-run` 的 exit code 不是 0 時，命令的樣式是 `^- 機器 10401-DT-010 .*結果: 已搬`。
4. 其餘機器另開 item：(a) 用 `script/record-command.ps1` 記 label `newitem-check`，命令是單一 `grep -qF` 對 `items/` 下新 item 檔找固定字串 `10401-DT-010 以外的機器各自跑 tests/self/test-layout.ps1`，檔案不存在或沒有該字串都會非 0；成立條件 exit code 是 0。(b) label `consistency-after`：命令先把 `check_state_items_consistency.py` 的輸出導到檔，再對該檔 `grep -E` 找同一行同時含 `ORPHANED`、`DANGLING` 或 `MISPLACED` 與本 item 或新 item 的檔名；成立條件：先 `test -s` 確認該輸出檔非空（腳本確實有輸出，空檔不算成立），再 `grep -E` 沒有符合的行；兩者以 `&&` 接成單一命令（`grep` 前加 `!`），exit code 是 0。
5. 沒有改到 governed asset：用 `script/record-command.ps1` 記 label `commit-paths`，命令先把 State Tracker 分支表列的本次 commit 逐一 `git show --name-only --format=` 的輸出導到檔，再執行 `test -s` 確認該檔非空，且 `grep -Ev` 對該檔找不以 `project/synology-agent-script-maintain/` 開頭的行沒有任何符合（兩者以 `&&` 接成單一命令，`grep` 前加 `!`）；成立條件 exit code 是 0（檔案非空，且沒有動到 `skill/` 或其他路徑）。

### 使用者原話對照

| # | verbatim sentence | pointer |
|---|---|---|
| 1 | 目標：各台機器都跑過 test layout 檢查，確認沒有散落的 jsonl。 | 1 to 4 |
| 2 | 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。 | out of scope: 只規定文件優先順序的過程規則，不是產品要求 |
| 3 | 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa。 | 5；其中「結案前 /gate-qa」由 /project-run 的最終檢查（/spec-check）執行，out of scope for the criteria: 不是產品成果 |
| 4 | 做法：每台跑完在 State Tracker 記機器名與結果，全部機器都跑過才結案；本機跑不到的機器留待該機 session。 | 3, 4 |
| 5 | 已裁決：（無） | out of scope: 沒有已裁決事項 |

## Handoff record

- 第 1 輪 Contract 審查：第 2 題 no，原因是標準 2 的「本次沒有刪除任何檔」沒有腳本或標籤能判定；已改成 `archive-check` 輸出仍含三個既有名稱（commit 84d092e3）。
- 第 2 輪 Contract 審查：第 2 題 no，原因是標準 1 的「搬檔紀錄與重跑紀錄」沒有指定 label；已補 `layout-move`、`layout-rerun` 兩個 label 與成立條件（commit 5d7a6b74）。
- 兩輪都是第 2 題、但針對不同的標準（2 與 1），修一條後審查員挑出下一條沒寫成「某個 label 的 exit code」的句子。
- Tried: 逐條針對審查員點名的那一句修改（第 1、2 輪）。
- Tried: 補 label 與成立條件（第 2 輪）。
- 建議下一步：新做法是先自己對全部 5 條標準逐條做同一個檢查（每條是否寫成某個 label 的 exit code 或某個固定位置的固定字串），一次改完所有沒寫成這樣的句子，再送審；不再只修審查員點名的那一條。

- 第 2 個循環第 1 輪：第 2 題 no，標準 3、4、5 後半沒寫成 exit code；已把標準 3 到 5 一次改成 label 加命令加 exit code（commit 05099e54）。
- 第 2 個循環第 2 輪：第 2 題 no，原因是標準 3 的 grep 會先匹配到 Contract 本文（沒有鑑別力，執行前就成立），標準 5 的 grep -Ev 在輸入為空時也回 1（假成立）；已改成行首錨點與非空條件。
- Tried: 一次把全部標準改寫成 label 的 exit code（第 2 個循環第 1 輪）。
- Tried: 只針對審查員點名的鑑別力與空輸入漏洞修改（第 2 個循環第 2 輪）。
- 建議下一步：新做法是對每條標準逐條自問「執行前（工作還沒做）這個命令的 exit code 會不會已經是成立值」，凡會的都加上行首錨點或非空前提，並用實際跑一次的方式確認執行前為不成立，再送審。

- 第 3 個循環第 1 輪：第 2 題 no，標準 3 的 tracker-line 命令判不出結果字串；已改成依 layout-run 的 exit code 各一條命令（commit 9a2ea134）。
- 第 3 個循環第 2 輪：第 2 題 no，標準 4 沒給新 item 的檔名、check_state_items_consistency.py 的路徑與輸出檔名，也沒有判定 STATE.md 列存在的 label。no 的數量 1 沒有比上一輪少，連續 3 個循環沒收斂，腳本判 BLOCKED。
- Tried: 對每條標準逐條問執行前會不會已成立，加行首錨點與非空前提（第 3 個循環第 1 輪）。
- Tried: 依審查員點名把結果字串綁到 layout-run 的 exit code（第 3 個循環第 2 輪）。
- 建議下一步：重寫標準 4，固定新 item 檔名 `items/todo-other-machines-stray-jsonl-test-layout-20261204.md`，寫死 `python -I C:/Users/User/.claude/skills/project-run/script/check_state_items_consistency.py <project-root>` 與輸出檔 `C:/tmp/apr/consistency-after.txt`，另加 label `state-row`（`grep -qF` STATE.md 對新 item 的連結）；其餘標準 1、2、3、5 已被審查員接受。

## 待裁決

- [ ] 2026-12-04 Contract 審查連續 3 個循環沒收斂（第 2 題），等 [todo-stray-jsonl-contract-review-nonconverge-20261204.md](todo-stray-jsonl-contract-review-nonconverge-20261204.md) 處理；simply-1 | yes | evidence: CONTRACT-PLAN-EXECUTE-QA-SPEC.md:125,130、project-run/SKILL.md:177,181 | deviation:

## State Tracker

- 本地佇列：已回收 1、待回收 0、BLOCKED 5、取消 0；下一步：處理 BLOCKED todo-other-machines-run-test-layout-for-stray-jsonl-20261116-split-c1,todo-other-machines-run-test-layout-for-stray-jsonl-20261116-split-c2,todo-other-machines-run-test-layout-for-stray-jsonl-20261116-split-c3,todo-other-machines-run-test-layout-for-stray-jsonl-20261116-split-c4,todo-other-machines-run-test-layout-for-stray-jsonl-20261116-split-c6

## Session Log

- 2026-12-04 collect todo-other-machines-run-test-layout-for-stray-jsonl-20261116-split 已回收 secs=520 model=ollama/gemma4:12b J=244
- 2026-12-04 collect todo-other-machines-run-test-layout-for-stray-jsonl-20261116-split-c1 BLOCKED secs=2289 model=ollama/gemma4:12b J=
- 2026-12-04 collect todo-other-machines-run-test-layout-for-stray-jsonl-20261116-split-c2 BLOCKED secs=2724 model=ollama/gemma4:12b J=
- 2026-12-04 collect todo-other-machines-run-test-layout-for-stray-jsonl-20261116-split-c3 BLOCKED secs=1219 model=ollama/gemma4:12b J=
- 2026-12-04 collect todo-other-machines-run-test-layout-for-stray-jsonl-20261116-split-c4 BLOCKED secs=1143 model=ollama/gemma4:12b J=
- 2026-12-04 collect todo-other-machines-run-test-layout-for-stray-jsonl-20261116-split-c6 BLOCKED secs=1066 model=ollama/gemma4:12b J=
- PROJECT-RUN-MARK: end kind=BLOCKED at=2026-12-04T03:00:26+08:00

## Contract review log

Dispatch issued for round 1.

Dispatch issued for round 1.

### Contract review round 1

```text
contract-review-1 | yes | evidence: item `## Contract` 使用者原話對照 table rows 1-5 (rows 2 and 5 marked out of scope with reasons; rows 1, 3 and 4 point to criteria 1-5), project-run SKILL.md section 15 point 3 | deviation:
contract-review-2 | no | evidence: item `## Contract` 驗收標準 criterion 2, project-run SKILL.md section 15 point 2 | deviation: criterion 2 ends with "本次沒有刪除任何檔", and no named script, test or label decides it. The `stray-check` and `archive-check` labels only list the directories after the run. There is no before-listing and no record of what was moved or deleted to compare against. Criterion 3 ("內容與標準 1、2 的 label 輸出一致") also relies on reading and comparing output, but it does name where to look.
contract-review-3 | yes | evidence: item `## Contract` criteria 3 and 4 (the `## State Tracker` line format; the `items/` todo item linked in `STATE.md`; the `consistency-after` label); project-run SKILL.md section 15 point 2 | deviation:
```

Verdict: CONTINUE (round 1, no on question 2)
Script output (exit 1): CONTINUE: round 1, no on question 2; amend the Contract (SKILL section 15 point 6), run check-contract-ready.ps1, commit, then -Dispatch for a new fresh reviewer

Dispatch issued for round 2.

Dispatch issued for round 2.

### Contract review round 2

```text
contract-review-1 | yes | evidence: item `## Contract` 使用者原話對照表第 1 到 5 列（第 2、5 列標範圍外並附理由，第 1、3、4 列對到標準 1 到 5）、project-run SKILL.md §15 | deviation:
contract-review-2 | no | evidence: item `## Contract` 驗收標準 1 的第二句、CONTRACT-PLAN-EXECUTE-QA-SPEC.md §2 | deviation: 標準 1 的「若第一次是紅，另有搬檔紀錄與重跑紀錄，最後一次 exit code 是 0」沒有指定 label，也沒有指定由哪支腳本或測試的結果來判定。審查員得自己決定哪些紀錄算「搬檔紀錄」，無法客觀判定。解法是替搬檔和重跑各訂 label，例如 `layout-move`、`layout-rerun`，並寫成該 label 的 exit code。
contract-review-3 | yes | evidence: item `## Contract` 標準 3（`## State Tracker` 的固定格式行，並對照 label 輸出）、標準 4（`items/` 新 item、`STATE.md` 連結、`consistency-after` label） | deviation:
```

Verdict: CYCLE-END (round 2, no on question 2; (a) the no count (1) is not lower than the previous round's (1); (b) question 2 is no two rounds in a row for the same reason)
Script output (exit 4): CYCLE-END: round 2, no on question 2; (a) the no count (1) is not lower than the previous round's (1); (b) question 2 is no two rounds in a row for the same reason; this cycle has ended (SPEC section 5)
NEXT: write a non-empty '## Handoff record' section in the item (each round's result and reason, one 'Tried: <approach>' line per approach tried, the suggested next step); then a new agent runs -Dispatch -Approach <an approach not tried yet> to start the next cycle; do not judge this rule not applicable

Takeover cycle 1 started. Approach: rewrite all five criteria at once as label exit codes before review

Dispatch issued for round 1.

### Contract review round 1

```text
contract-review-1 | yes | evidence: item `## Contract` 使用者原話對照表第 1 到 5 列（第 2、5 列標範圍外並附理由，第 1、3、4 列對到標準 1 到 5） | deviation:
contract-review-2 | no | evidence: item `## Contract` 驗收標準 5、標準 4(a) 後半與 4(b)、標準 3 後半；project-run SKILL.md §15 point 2 | deviation: 標準 5 只寫逐一 git show --name-only 核對，label commit-paths，沒有成立條件，也沒寫成該 label 的 exit code；標準 4(a) 的該檔內文寫明沒有指定 label 或固定字串 grep 的 exit code；標準 4(b) 寫的是看輸出全文有沒有 ORPHANED/DANGLING/MISPLACED 行，應改成對該輸出 grep 的 exit code；標準 3 後半要人讀內容對照，沒有固定字串或 exit code 可判定。
contract-review-3 | yes | evidence: item `## Contract` 標準 3、標準 4(b)、標準 5 | deviation:
```

Verdict: CONTINUE (round 1, no on question 2)
Script output (exit 1): CONTINUE: round 1, no on question 2; amend the Contract (SKILL section 15 point 6), run check-contract-ready.ps1, commit, then -Dispatch for a new fresh reviewer

Dispatch issued for round 2.

### Contract review round 2

```text
contract-review-1 | yes | evidence: item `## Contract` 使用者原話對照表第 1 到 5 列 | deviation:
contract-review-2 | no | evidence: item `## Contract` 驗收標準 3（tracker-line，第 55 行）、驗收標準 5（commit-paths，第 57 行） | deviation: 標準 3 的 grep -q 會先匹配到 Contract 自己的文字，沒有鑑別力，應限定行首固定格式或只比對 State Tracker 區段；標準 5 的 grep -Ev 在輸入檔為空時也回 1，會假成立，要加輸出非空的條件。
contract-review-3 | yes | evidence: item `## Contract` 標準 1 到 5 | deviation:
```

Verdict: CYCLE-END (round 2, no on question 2; (a) the no count (1) is not lower than the previous round's (1); (b) question 2 is no two rounds in a row for the same reason)
Script output (exit 4): CYCLE-END: round 2, no on question 2; (a) the no count (1) is not lower than the previous round's (1); (b) question 2 is no two rounds in a row for the same reason; this cycle has ended (SPEC section 5)
NEXT: write a non-empty '## Handoff record' section in the item (each round's result and reason, one 'Tried: <approach>' line per approach tried, the suggested next step); then a new agent runs -Dispatch -Approach <an approach not tried yet> to start the next cycle; do not judge this rule not applicable

Takeover cycle 2 started. Approach: audit each criterion for vacuous pass before the work is done (anchor or non-empty guard), then review

Dispatch issued for round 1.

### Contract review round 1

```text
contract-review-1 | yes | evidence: item `## Contract` 使用者原話對照表第 1 到 5 列（第 2、5 列標範圍外並附理由，第 1、3、4 列對到標準 1 到 5） | deviation:
contract-review-2 | no | evidence: item `## Contract` 驗收標準 3（第 55 行 `tracker-line`）、CONTRACT-PLAN-EXECUTE-QA-SPEC.md §2 | deviation: 標準 3 要求該行須含 `結果: 綠`（`layout-run` 為 0）或 `結果: 已搬`（不為 0），但 `tracker-line` 的命令只有行首錨點 `grep -qE`，exit code 判不出這個結果字串。審查員得自己讀該行並對照 `layout-run` 的 exit code，等於這半句沒寫成 label 的 exit code。要改成命令本身依條件加上 `結果: 綠` 或 `結果: 已搬` 的比對，並讓 exit code 決定。
contract-review-3 | yes | evidence: item `## Contract` 驗收標準 1 到 5（每條都指定 label 與成立條件的 exit code，沒有需要審查員自行讀輸出的判斷型標準） | deviation:
```

Verdict: CONTINUE (round 1, no on question 2)
Script output (exit 1): CONTINUE: round 1, no on question 2; amend the Contract (SKILL section 15 point 6), run check-contract-ready.ps1, commit, then -Dispatch for a new fresh reviewer

Dispatch issued for round 2.

### Contract review round 2

```text
contract-review-1 | yes | evidence: item `## Contract` 使用者原話對照表第 1 到 5 列（第 2、5 列標範圍外並附理由；第 1、3、4 列對到標準 1 到 5；第 3 列的「結案前 /gate-qa」標範圍外並附理由）；SPEC §2 | deviation:
contract-review-2 | no | evidence: item `## Contract` 驗收標準 4(a)、4(b)；SPEC §2 | deviation: 標準 4。(a) 只寫「`items/` 下新 item 檔」，沒有給檔名，命令對哪個檔 grep 不能由 Contract 決定。(b) 的 `check_state_items_consistency.py` 沒有給路徑，也沒有指出輸出檔名，「本 item 或新 item 的檔名」同樣沒有確定的字串。兩者的命令因此得由執行者自己補，審查員不能只靠 Contract 判定成立。範圍 (c) 要求新增 STATE.md 列，但標準 4 沒有 label 以 exit code 判定該列存在。
contract-review-3 | yes | evidence: item `## Contract` 標準 1 到 5，每條都指定 label、命令與成立條件的 exit code，沒有需要審查員讀輸出判斷的標準 | deviation:
```

Verdict: BLOCKED (round 2, no on question 2; (a) the no count (1) is not lower than the previous round's (1); cycle 3 in a row that did not converge)
Script output (exit 5): BLOCKED: round 2, no on question 2; (a) the no count (1) is not lower than the previous round's (1); cycle 3 in a row that did not converge; the run ends BLOCKED (SPEC section 5)
NEXT: run run-mark.ps1 -Event end -Kind BLOCKED -ItemPath <item>; write in the item the approaches tried in the 3 cycles, and file an item for what is waited for with its STATE.md row
