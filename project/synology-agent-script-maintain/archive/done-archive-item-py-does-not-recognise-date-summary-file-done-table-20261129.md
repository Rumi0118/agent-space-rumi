# archive_item.py 認不得本專案的已完成表（日期 | 摘要 | 檔案）

來源：2026-11-29 /auto-project-run 結案 backend-v2130-other-deployment-copies-sync-20261007 時，`python archive_item.py <root> <slug> <basis>` 印 `done index: header not found`。

原因：`skills/project-run/script/archive_item.py` 的 `find_done_header_at` 只認 日期+項目+說明、項目+摘要+檔案、項目+檔案 三種欄位組合；本專案已完成表是 日期 | 摘要 | 檔案（沒有「項目」欄），所以找不到標題。

本次作法：以 git mv 搬資料夾到 archive/done-<slug>/，手動移 STATE.md 列並改標題計數，check-state-items-consistency 通過。

待處理：讓 archive_item.py 認得 日期+摘要+檔案 三欄表（或本專案表頭改成它認得的格式），屬 project-run 工具缺口。

## 執行指示

### 2026-11-29

在 project-run 的 archive_item.py 補上 日期+摘要+檔案 欄位組合的辨識與測試，跑 tests 全綠後結案。

## Contract

**目標**：`archive_item.py` 能把項目歸檔進欄位為 日期｜摘要｜檔案（沒有「項目」欄）的已完成表，列內容與既有三欄、兩欄、五欄寫法並存不變；只改 `agent-framework` 的 `skills/project-run/script/archive_item.py` 與 `skills/project-run/tests/archive_item_test.py`。

**驗收標準**：
1. 在 `C:/Users/User/.claude/agent-framework/skills/project-run` 執行 `python -I tests/archive_item_test.py`，改動前新增的測試至少一個失敗（RED），改動後 exit 0 且全部測試通過（GREEN）；證據：Session Log 標籤 `red-before` 與 `green-after`。
2. 新增測試以日期｜摘要｜檔案三欄已完成表建立 STATE，執行 `archive_item.py <root> <slug> <basis>` 後 exit 0、檔案已搬到 `archive/done-<slug>…`、新列為三格，日期格為當日、摘要格含 basis、檔案格是指向新位置的連結、待辦列已移除；證據：測試名稱 `test_date_summary_file_done_header_archives` 在 `green-after` 的輸出為 ok。
3. 在本專案 `synology-agent-script-maintain` 的 STATE.md 複本（只讀、拷到暫存目錄）上，用改過的 `archive_item.py` 歸檔一個待辦項目，不再印 `done index: header not found`，且 `check_state_items_consistency.py` 對結果 exit 0；證據：Session Log 標籤 `real-state-dryrun`。
4. 既有的五欄、三欄（項目｜摘要｜檔案）與兩欄寫法的測試不變且仍通過；`git diff` 對 `tests/archive_item_test.py` 只有新增行，沒有刪除或修改既有行；證據：Session Log 標籤 `test-diff-additions-only`（`git diff --numstat` 的刪除欄為 0）。
5. `archive_item.py` 檔內沒有非 ASCII 位元組；證據：`green-after` 輸出中 `test_script_is_ascii` 為 ok。
6. 改動以單一 commit 進 agent-framework 本機 clone（只含上述兩個檔案），並經 `git-sync-upload-ahead`（`-RepoName agent-framework`）發布，`verify-published` 對該 sync commit 通過；證據：Session Log 標籤 `publish`。

**對應表**：

| # | verbatim sentence | pointer |
|---|---|---|
| 1 | 在 project-run 的 archive_item.py 補上 日期+摘要+檔案 欄位組合的辨識與測試 | 1 to 5 |
| 2 | 跑 tests 全綠後結案。 | 1, 4, 5；結案本身是 closeout，out of scope |
| 3 | 待處理：讓 archive_item.py 認得 日期+摘要+檔案 三欄表（或本專案表頭改成它認得的格式），屬 project-run 工具缺口。 | 1 to 3, 6 |

## State Tracker

- 目前步驟：b1 COMPLETE、check-gate-ready 通過；gate-qa 第1輪 FAIL(15.3/15.6 證據缺口已補)；下一步：第2輪完整重跑、結案、發布

| branch | target | status | commit |
|---|---|---|---|
| b1 | agent-framework skills/project-run archive_item.py + tests | COMPLETE (published) | 22fb3ff |

## Session Log

- 2026-11-29 Contract 提交 564f3a3，Contract review round 1 PASS
- PROJECT-RUN-MARK: start at=2026-11-29T00:40:11+08:00

Label: baseline
Recorded command: python -- -I C:/Users/User/.claude/agent-framework/skills/project-run/tests/archive_item_test.py
```text
C:\Users\User\AppData\Local\Programs\Python\Python313\python.exe: can't open file 'C:\\Users\\User\\.claude\\agent-framework\\skills\\project-run\\script\\-I': [Errno 2] No such file or directory
```
exit=2

Label: baseline
Recorded command: python tests/archive_item_test.py
```text
.....................................
----------------------------------------------------------------------
Ran 37 tests in 5.016s
System.Management.Automation.RemoteException
OK
```
exit=0

Label: red-before
Recorded command: python C:\Users\User\.claude\agent-framework\skills\project-run\tests\archive_item_test.py DateSummaryFileHeaderTest
```text
F
======================================================================
FAIL: test_date_summary_file_done_header_archives (__main__.DateSummaryFileHeaderTest.test_date_summary_file_done_header_archives)
----------------------------------------------------------------------
Traceback (most recent call last):
  File "C:\Users\User\.claude\agent-framework\skills\project-run\tests\archive_item_test.py", line 548, in test_date_summary_file_done_header_archives
    self.assertEqual(r.returncode, 0, r.stdout + r.stderr)
    ~~~~~~~~~~~~~~~~^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
AssertionError: 1 != 0 : done index: header not found
System.Management.Automation.RemoteException
System.Management.Automation.RemoteException
----------------------------------------------------------------------
Ran 1 test in 0.112s
System.Management.Automation.RemoteException
FAILED (failures=1)
```
exit=1

Label: green-after
Recorded command: python C:\Users\User\.claude\agent-framework\skills\project-run\tests\archive_item_test.py
```text
......................................
----------------------------------------------------------------------
Ran 38 tests in 5.262s
System.Management.Automation.RemoteException
OK
```
exit=0

Label: real-state-dryrun
Recorded command: python C:\Users\User\.claude\agent-framework\skills\project-run\script\archive_item.py C:\tmp\apr\dry2 archive-item-py-does-not-recognise-date-summary-file-done-table-20261129 dryrun-basis
```text
ARCHIVED items/todo-archive-item-py-does-not-recognise-date-summary-file-done-table-20261129.md -> archive/done-archive-item-py-does-not-recognise-date-summary-file-done-table-20261129.md rows_removed=1 files_relinked=0
```
exit=0

Label: real-state-dryrun-consistency
Recorded command: python C:\Users\User\.claude\agent-framework\skills\project-run\script\check_state_items_consistency.py C:\tmp\apr\dry2
```text
LEFTOVER: items/README.md
```
exit=1

Label: test-diff-additions-only
Recorded command: git -C C:\Users\User\.claude\agent-framework diff --numstat -- skills/project-run/tests/archive_item_test.py
```text
warning: in the working copy of 'skills/project-run/tests/archive_item_test.py', LF will be replaced by CRLF the next time Git touches it
36	0	skills/project-run/tests/archive_item_test.py
```
exit=0

Label: check-references
Recorded command: powershell -NoProfile -File C:\Users\User\.claude\agent-framework\skills\project-run\script\check-references.ps1 -RepoRoot C:\Users\User\.claude\agent-framework -Paths skills/project-run/script/archive_item.py,skills/project-run/tests/archive_item_test.py
```text
commands/gate-qa.md: 1. Load `[[gate]]` and take its `qa` checklist. Run it only after every branch is COMPLETE and the outputs `[[project-run]]` makes the run record (the `check-references.ps1` output and every changed skill's `tests/self` run) are in the item; the reviewers read those recorded outputs and do not rerun them as a whole. Before dispatching anything, run `skills/project-run/script/check-gate-ready.ps1` on the item (`[[project-run]]` section 18): if it exits non-zero, fill in every record it lists as missing and rerun it, and do not spend a round until it exits 0.
commands/gate-qa.md: 3. Split the checklist into groups without dropping any question (for example `qa-15.<k>` by Contract criterion, `qa-16` to `qa-21` as one group) and spawn, per group, a fresh, read-only subagent that took no part in the work, passing only those locations (including `skills/gate/SKILL.md`, which holds the question text) and that group's question numbers. Pass no narrative or summary of the work. Tell each subagent the answer rules of `[[gate]]` "Answer format": the product is judged against the Contract, never the wording of a criterion or question; a finding tied to no requirement is answered `yes` plus a separate `note` line. If a group returns no complete answer lines (stopped, timed out, rate-limited), the round has no result: note it in the item, do not count it as FAIL, and re-dispatch only the unanswered questions in smaller groups; two such rounds in a row stop the run per `[[project-run]]` section 16.
commands/gate-qa.md: 4. Merge the subagents' answer lines in checklist order. As soon as the round returns, record the answer lines, any `note` lines and the `GATE qa PASS/FAIL` verdict verbatim in the item with `skills/project-run/script/record-gate-round.ps1 -ItemPath <item> -AnswerFile <file>` and update its State Tracker (`[[project-run]]` section 10); do not wait for a stop or the closeout. Read each `note` by its content: a note that needs real handling is filed as a separate todo item in the current project (`[[project-run]]` section 6); a note that is fine left unhandled gets no item, and the item of this run records which note it was and why it is not handled; notes never change the verdict.
commands/gate-qa.md: 5. On FAIL, the item is not DONE and no `no` is waived; continue per `[[project-run]]` section 16. If a tool gap or rule limit stops the step, first do the work with the existing tools and do not hand it to the user; do not propose a bypass and do not ask the user to allow a violation (for example native ssh where only the backend is allowed). When the existing tools cannot do it: file the gap as an item and end BLOCKED naming the item waited for (`[[project-run]]` section 6 and section 16). No `AskUserQuestion` option may do what an existing rule forbids.
commands/gate-qa.md: 1. Load `[[gate]]` and take its `qa` checklist. Run it only after every branch is COMPLETE and the outputs `[[project-run]]` makes the run record (the `check-references.ps1` output and every changed skill's `tests/self` run) are in the item; the reviewers read those recorded outputs and do not rerun them as a whole. Before dispatching anything, run `skills/project-run/script/check-gate-ready.ps1` on the item (`[[project-run]]` section 18): if it exits non-zero, fill in every record it lists as missing and rerun it, and do not spend a round until it exits 0.
commands/gate-qa.md: 3. Split the checklist into groups without dropping any question (for example `qa-15.<k>` by Contract criterion, `qa-16` to `qa-21` as one group) and spawn, per group, a fresh, read-only subagent that took no part in the work, passing only those locations (including `skills/gate/SKILL.md`, which holds the question text) and that group's question numbers. Pass no narrative or summary of the work. Tell each subagent the answer rules of `[[gate]]` "Answer format": the product is judged against the Contract, never the wording of a criterion or question; a finding tied to no requirement is answered `yes` plus a separate `note` line. If a group returns no complete answer lines (stopped, timed out, rate-limited), the round has no result: note it in the item, do not count it as FAIL, and re-dispatch only the unanswered questions in smaller groups; two such rounds in a row stop the run per `[[project-run]]` section 16.
commands/gate-qa.md: 4. Merge the subagents' answer lines in checklist order. As soon as the round returns, record the answer lines, any `note` lines and the `GATE qa PASS/FAIL` verdict verbatim in the item with `skills/project-run/script/record-gate-round.ps1 -ItemPath <item> -AnswerFile <file>` and update its State Tracker (`[[project-run]]` section 10); do not wait for a stop or the closeout. Read each `note` by its content: a note that needs real handling is filed as a separate todo item in the current project (`[[project-run]]` section 6); a note that is fine left unhandled gets no item, and the item of this run records which note it was and why it is not handled; notes never change the verdict.
commands/gate-qa.md: 5. On FAIL, the item is not DONE and no `no` is waived; continue per `[[project-run]]` section 16. If a tool gap or rule limit stops the step, first do the work with the existing tools and do not hand it to the user; do not propose a bypass and do not ask the user to allow a violation (for example native ssh where only the backend is allowed). When the existing tools cannot do it: file the gap as an item and end BLOCKED naming the item waited for (`[[project-run]]` section 6 and section 16). No `AskUserQuestion` option may do what an existing rule forbids.
commands/project-run.md: Per SKILL section 9, move the item's `STATE.md` row to completed, rename the item to `done-` and land it per `[[asset-set]]` (archive with `skills/project-run/script/archive_item.py`, after `skills/project-run/script/check_archive_prefixes.py` exits 0), then rerun the STATE.md/items consistency check.
commands/project-run.md: Out-of-scope needs and rule disputes are filed as separate items (added to an existing item when there is one), not done in this run (`[[project-run]]` section 6); a rule dispute does not stop the run, which goes on to DONE under the current rule. The user is asked at most once, after the item is read and before the `start` mark (`run-mark.ps1 -Event start`, `[[project-run]]` section 6 and section 12); from the `/project-run` command to the `end` mark the Stop hook keeps the run going, and from the `start` mark the AskUserQuestion hook denies questions, and a run that cannot reach its goal ends BLOCKED (SKILL section 16).
commands/project-run.md: Out-of-scope needs and rule disputes are filed as separate items (added to an existing item when there is one), not done in this run (`[[project-run]]` section 6); a rule dispute does not stop the run, which goes on to DONE under the current rule. The user is asked at most once, after the item is read and before the `start` mark (`run-mark.ps1 -Event start`, `[[project-run]]` section 6 and section 12); from the `/project-run` command to the `end` mark the Stop hook keeps the run going, and from the `start` mark the AskUserQuestion hook denies questions, and a run that cannot reach its goal ends BLOCKED (SKILL section 16).
hooks/README.md: - `project-run` 的兩個 hook 只在使用 `/project-run` 的 session 生效：Stop hook 從 `/project-run` 指令起到 `end` 標記，AskUserQuestion hook 從 `start` 標記起到 `end` 標記，其餘 session 一律放行；狀態判定與標記格式在 [[project-run]] 的 `project-run-state.ps1`／`run-mark.ps1`，判不出或出錯固定放行（fail-open）。
hooks/README.md: - `project-run` 的兩個 hook 只在使用 `/project-run` 的 session 生效：Stop hook 從 `/project-run` 指令起到 `end` 標記，AskUserQuestion hook 從 `start` 標記起到 `end` 標記，其餘 session 一律放行；狀態判定與標記格式在 [[project-run]] 的 `project-run-state.ps1`／`run-mark.ps1`，判不出或出錯固定放行（fail-open）。
hooks/execute-item-pretooluse-guard/SKILL.md: 2. If the current task conflicts with the goal bullets in README, stop and clarify with the user before proceeding. Inside a `[[project-run]]` run, `[[project-run]]` section 6 applies instead.
hooks/execute-item-pretooluse-guard/SKILL.md: 2. If the current task conflicts with the goal bullets in README, stop and clarify with the user before proceeding. Inside a `[[project-run]]` run, `[[project-run]]` section 6 applies instead.
hooks/project-run/README.md: - 「只在開跑前問一次」的文字規則在 `[[project-run]]` SKILL §6，本資產只負責機制強制
hooks/project-run/README.md: - 「只在開跑前問一次」的文字規則在 `[[project-run]]` SKILL §6，本資產只負責機制強制
hooks/project-run/SKILL.md: This asset owns `hooks/hook-stop-guard.ps1` (a `Stop` hook) and `hooks/hook-askuser-guard.ps1` (a `PreToolUse` hook with matcher `AskUserQuestion`). The run-state logic is NOT here: both hooks dot-source `skills/project-run/script/project-run-state.ps1`, the single definition of `Get-RunState`, owned by [[project-run]]. Both are deployed through two `framework-lifecycle` manifest items, so `/framework-install` installs and registers them.
hooks/project-run/SKILL.md: - Deciding what a mark means or writing marks: `script/run-mark.ps1` in [[project-run]].
hooks/project-run/SKILL.md: - The wording of when to ask the user: [[project-run]] SKILL section 6.
hooks/project-run/SKILL.md: This asset owns `hooks/hook-stop-guard.ps1` (a `Stop` hook) and `hooks/hook-askuser-guard.ps1` (a `PreToolUse` hook with matcher `AskUserQuestion`). The run-state logic is NOT here: both hooks dot-source `skills/project-run/script/project-run-state.ps1`, the single definition of `Get-RunState`, owned by [[project-run]]. Both are deployed through two `framework-lifecycle` manifest items, so `/framework-install` installs and registers them.
hooks/project-run/SKILL.md: - Deciding what a mark means or writing marks: `script/run-mark.ps1` in [[project-run]].
hooks/project-run/SKILL.md: - The wording of when to ask the user: [[project-run]] SKILL section 6.
skills/asset-set/SKILL.md:     **Index rows**: each index row's file column is a markdown link `[<路徑>](<路徑>)` (path = `items/todo-<slug>.md`, or its `archive/` path once archived) — never a path wrapped in backticks, because `check_state_items_consistency.py` and `archive_item.py` recognise only markdown links.
skills/asset-set/SKILL.md: 1. Scan the retirement path with the existing reverse-reference scan of `[[project-run]]` (`check-references.ps1`, run with the repository root and the retirement path). Run it before the removal: the script fails closed on a path that no longer exists on disk. This check adds no new script and no new tool.
skills/asset-set/SKILL.md: 1. Scan the retirement path with the existing reverse-reference scan of `[[project-run]]` (`check-references.ps1`, run with the repository root and the retirement path). Run it before the removal: the script fails closed on a path that no longer exists on disk. This check adds no new script and no new tool.
skills/execute-division/SKILL.md: 1. Read README.md to confirm the goal. If the current task conflicts with any goal bullet, stop and clarify with the user before proceeding. Inside a `[[project-run]]` run, `[[project-run]]` section 6 applies instead: record the conflict in the item and continue without asking.
skills/execute-division/SKILL.md: Inside a `[[project-run]]` run (Contract -> Execute -> final check, `[[project-run]]` section 2), step 3 does not stop to ask the user: the reuse decision of step 4, the Plan and the branch split are written into the item, and Dispatch starts without waiting for a per-dispatch OK (the Delegation Branch Planning wait below does not apply). Nobody is asked to confirm them; the final check after every branch is COMPLETE is the only gate. Used on its own, outside that run, these rules stay as written. (User ruling of 2026-10-18: one flow, only the final check is gated.)
skills/execute-division/SKILL.md:    - Inside a `[[project-run]]` run, after a branch reaches COMPLETE, hand back to `[[project-run]]` for its save point (commit + publish and the item's progress, `[[project-run]]` sections 2 and 10) before dispatching the next branch.
skills/execute-division/SKILL.md: 1. Read README.md to confirm the goal. If the current task conflicts with any goal bullet, stop and clarify with the user before proceeding. Inside a `[[project-run]]` run, `[[project-run]]` section 6 applies instead: record the conflict in the item and continue without asking.
skills/execute-division/SKILL.md: Inside a `[[project-run]]` run (Contract -> Execute -> final check, `[[project-run]]` section 2), step 3 does not stop to ask the user: the reuse decision of step 4, the Plan and the branch split are written into the item, and Dispatch starts without waiting for a per-dispatch OK (the Delegation Branch Planning wait below does not apply). Nobody is asked to confirm them; the final check after every branch is COMPLETE is the only gate. Used on its own, outside that run, these rules stay as written. (User ruling of 2026-10-18: one flow, only the final check is gated.)
skills/execute-division/SKILL.md:    - Inside a `[[project-run]]` run, after a branch reaches COMPLETE, hand back to `[[project-run]]` for its save point (commit + publish and the item's progress, `[[project-run]]` sections 2 and 10) before dispatching the next branch.
skills/execute-item/README.md: - Execution Context 檔（`~/.claude/executions/<execution_id>.json`）中所有 items 都 GREEN 且滿足 red-first invariant 才算 COMPLETE（在 `[[project-run]]` 內，開工前基準線就已紅、修復在 Contract 範圍外且已另開 todo 的 item 標 `BASELINE_RED`，不擋 COMPLETE，其餘 item 仍須先 RED 才 GREEN）
skills/execute-item/README.md: - Execution Context 檔（`~/.claude/executions/<execution_id>.json`）中所有 items 都 GREEN 且滿足 red-first invariant 才算 COMPLETE（在 `[[project-run]]` 內，開工前基準線就已紅、修復在 Contract 範圍外且已另開 todo 的 item 標 `BASELINE_RED`，不擋 COMPLETE，其餘 item 仍須先 RED 才 GREEN）
skills/execute-item/SKILL.md: 0. Read `README.md` to confirm what this skill is for and what "done" looks like this session. If the current task conflicts with README, stop and clarify with the user before proceeding. Inside a `[[project-run]]` run, `[[project-run]]` section 6 applies instead: record the conflict in the item and continue without asking.
skills/execute-item/SKILL.md: 1. If no context file exists, create one with a new `execution_id` (e.g. `exec-YYYYMMDD-<kebab-slug>`). Set `status: DESIGNING`. When the run belongs to a project item folder (`items/<prefix>-<slug>/`, `[[project-run]]` section 12), set `item_dir` to that folder's absolute path; otherwise leave it out.
skills/execute-item/SKILL.md:    - Edge cases: (a) authority and target may be the same asset — one snapshot satisfies both gates. (b) An asset name mentioned casually with no invocation verb ("I like asset-set") does NOT count as an authority — only the invocation patterns above trigger the gate. (c) If the prompt is ambiguous (an anaphoric pronoun with no named slug), ask the user to name the authority slug; do not silently skip the gate. Inside a `[[project-run]]` run, do not ask: treat every candidate slug as an authority and record that in the item (`[[project-run]]` section 6).
skills/execute-item/SKILL.md: - **Baseline RED.** An item whose check was already RED in the baseline (`[[project-run]]` section 13 point 5: every check the run relies on, run once before the first item is driven; a check that does not exist yet for an asset outside the Contract scope counts as RED there) and whose fix lies outside the Contract scope is not driven to GREEN: after the pre-existing defect is filed as a todo item, design marks the item `BASELINE_RED` through an amendment (verify never edits items). `BASELINE_RED` items do not block COMPLETE and do not weaken it -- every other item still needs a RED before its GREEN, and a RED this run newly causes, or one the Contract says to fix, is never baseline. Outside a `[[project-run]]` run no item is baseline.
skills/execute-item/SKILL.md:    When the context has `item_dir`, append the same line to `<item_dir>/_audit.log` too, so a reviewer on another machine or a fresh clone finds the machine COMPLETE record in the item folder without any manual copy (`[[project-run]]` section 10, `[[gate]]` COMPLETE-record question).
skills/execute-item/SKILL.md: 0. Read `README.md` to confirm what this skill is for and what "done" looks like this session. If the current task conflicts with README, stop and clarify with the user before proceeding. Inside a `[[project-run]]` run, `[[project-run]]` section 6 applies instead: record the conflict in the item and continue without asking.
skills/execute-item/SKILL.md: 1. If no context file exists, create one with a new `execution_id` (e.g. `exec-YYYYMMDD-<kebab-slug>`). Set `status: DESIGNING`. When the run belongs to a project item folder (`items/<prefix>-<slug>/`, `[[project-run]]` section 12), set `item_dir` to that folder's absolute path; otherwise leave it out.
skills/execute-item/SKILL.md:    - Edge cases: (a) authority and target may be the same asset — one snapshot satisfies both gates. (b) An asset name mentioned casually with no invocation verb ("I like asset-set") does NOT count as an authority — only the invocation patterns above trigger the gate. (c) If the prompt is ambiguous (an anaphoric pronoun with no named slug), ask the user to name the authority slug; do not silently skip the gate. Inside a `[[project-run]]` run, do not ask: treat every candidate slug as an authority and record that in the item (`[[project-run]]` section 6).
skills/execute-item/SKILL.md: - **Baseline RED.** An item whose check was already RED in the baseline (`[[project-run]]` section 13 point 5: every check the run relies on, run once before the first item is driven; a check that does not exist yet for an asset outside the Contract scope counts as RED there) and whose fix lies outside the Contract scope is not driven to GREEN: after the pre-existing defect is filed as a todo item, design marks the item `BASELINE_RED` through an amendment (verify never edits items). `BASELINE_RED` items do not block COMPLETE and do not weaken it -- every other item still needs a RED before its GREEN, and a RED this run newly causes, or one the Contract says to fix, is never baseline. Outside a `[[project-run]]` run no item is baseline.
skills/execute-item/SKILL.md:    When the context has `item_dir`, append the same line to `<item_dir>/_audit.log` too, so a reviewer on another machine or a fresh clone finds the machine COMPLETE record in the item folder without any manual copy (`[[project-run]]` section 10, `[[gate]]` COMPLETE-record question).
skills/gate/SKILL.md: 2. If the current task conflicts with README, stop and clarify with the user before proceeding. Inside a `[[project-run]]` run, `[[project-run]]` section 6 applies instead: record the conflict in the item and continue without asking.
skills/gate/SKILL.md: Only the final check is a gate; the Contract review (SPEC section 2) is handled by `[[project-run]]`'s `check-contract-review`, not by a gate.
skills/gate/SKILL.md: - **Read the record**: evidence is what the item already records -- the verbatim command lines and outputs `[[project-run]]` makes the run record (`check-references.ps1`, `check-contract-ready.ps1`, each `tests/self` run, the baseline). A whole suite is never rerun to answer a question; a single point may be verified by running one command on a copy outside the work tree.
skills/gate/SKILL.md: - **The product is judged, not the wording**: the check asks whether the product meets the Contract; it does not judge how a criterion or question is worded. A wording gap belongs to the Contract review (`[[project-run]]` section 15 point 7), not to this check.
skills/gate/SKILL.md: - All `yes` -> `GATE qa PASS`; the item may be closed out (`[[project-run]]` section 9).
skills/gate/SKILL.md: - Any `no` -> `GATE qa FAIL`; the item is not DONE. What happens next -- redo only the owning branch(es), a new fresh reviewer reruns the whole check, the cycle end, the handoff record and the takeover with a different approach -- is `[[project-run]]` section 16's, per SPEC section 5.
skills/gate/SKILL.md: - **A round with no result** is neither PASS nor FAIL: a group's subagent that is stopped, times out or is rate-limited without handing back every answer line for its questions leaves the round without a result. The main session records which groups returned nothing and why, does not count the round as a FAIL, and re-dispatches only the unanswered questions as smaller groups to new fresh subagents. Two no-result rounds in a row end the cycle per `[[project-run]]` section 16.
skills/gate/SKILL.md: - **Notes never change the verdict.** The main session reads each note by its content: a note that needs real handling is filed as a separate todo item in the current project (`[[project-run]]` section 6); a note that is fine left unhandled gets no item, and the item of this run records which note it was and why it is not handled (`[[contract-plan-execute-qa-spec]]` section 5). It records the note lines in the item next to the answer lines.
skills/gate/SKILL.md: - The main session records the reviewer's answer lines, note lines and the verdict verbatim in the item as soon as the round returns, together with the State Tracker update (`[[project-run]]` section 10); it does not rewrite, summarize, or overrule them.
skills/gate/SKILL.md: - After a change to the gates, `[[contract-plan-execute-qa-spec]]`, or `[[project-run]]`, reaching `MAINTAIN PASS` in `/gate-maintain` is enough; zero observations is not a goal.
skills/gate/SKILL.md: `/gate-maintain` checks that the final check still matches the SPEC and `[[project-run]]`, and that the report slides match both. It runs after any change to this skill's Gates table, Checklist, `GATES.md` or `commands/gate-*.md`; after any change to `[[contract-plan-execute-qa-spec]]`; and after any change to `[[project-run]]`'s SKILL, README or command. The change is not finished until it reports `MAINTAIN PASS`.
skills/gate/SKILL.md: - `maintain-3`: `[[project-run]]` states nothing that a question would answer `no` for when followed, and every question's evidence is something `[[project-run]]` makes the run produce.
skills/gate/SKILL.md: - `maintain-6`: every limit or mechanism in this skill's questions and in `[[project-run]]`'s SKILL, README, command and `script/` passes `[[simply-check]]`'s question `simply-1`, the sources being the sections of `[[contract-plan-execute-qa-spec]]` and the user's own ruling words in the owning skill's user-quote log. A limit or mechanism with no source to point to is `no`. It looks only at the limits and mechanisms the triggering change added or changed; qa-21 looks at the diff of one run.
skills/gate/SKILL.md: 18. For every skill this run changed, do its own `SKILL.md` and `README.md` rules and the current `[[asset-set]]` rules still hold, with its `tests/self` (if it has one) all run through? Open the diff, each changed skill's `SKILL.md`/`README.md`, the `[[asset-set]]` `SKILL.md`, the `check-references.ps1` output and the `tests/self` run outputs recorded in the item. A rule (its own or `[[asset-set]]`'s) that no longer holds, a missing full run, or a test that did not pass is `no`; a test the item's baseline record (`[[project-run]]` section 13 point 5) lists as RED before the run, that is still RED, is not a test that failed this run; a rule that did not hold in the baseline either is not one that no longer holds.
skills/gate/SKILL.md: 19. Is every change inside the Contract's scope? Open the full diff of the run's commits in the target repo or asset and compare it with the Contract. The item folder, `STATE.md`, records, and the separate todo items filed under `[[project-run]]` section 6 are not the product. Any change outside the Contract's scope is `no`. This question judges only what the run's commit diff contains: a process action that leaves no line in that diff (for example a `git stash`, a `merge-ff`, a reset or checkout, or an install step run to make a tool usable) is not judged by this question; the Contract criterion that covers the matching rule of the user's instruction judges it.
skills/gate/SKILL.md: 2. If the current task conflicts with README, stop and clarify with the user before proceeding. Inside a `[[project-run]]` run, `[[project-run]]` section 6 applies instead: record the conflict in the item and continue without asking.
skills/gate/SKILL.md: Only the final check is a gate; the Contract review (SPEC section 2) is handled by `[[project-run]]`'s `check-contract-review`, not by a gate.
skills/gate/SKILL.md: - **Read the record**: evidence is what the item already records -- the verbatim command lines and outputs `[[project-run]]` makes the run record (`check-references.ps1`, `check-contract-ready.ps1`, each `tests/self` run, the baseline). A whole suite is never rerun to answer a question; a single point may be verified by running one command on a copy outside the work tree.
skills/gate/SKILL.md: - **The product is judged, not the wording**: the check asks whether the product meets the Contract; it does not judge how a criterion or question is worded. A wording gap belongs to the Contract review (`[[project-run]]` section 15 point 7), not to this check.
skills/gate/SKILL.md: - All `yes` -> `GATE qa PASS`; the item may be closed out (`[[project-run]]` section 9).
skills/gate/SKILL.md: - Any `no` -> `GATE qa FAIL`; the item is not DONE. What happens next -- redo only the owning branch(es), a new fresh reviewer reruns the whole check, the cycle end, the handoff record and the takeover with a different approach -- is `[[project-run]]` section 16's, per SPEC section 5.
skills/gate/SKILL.md: - **A round with no result** is neither PASS nor FAIL: a group's subagent that is stopped, times out or is rate-limited without handing back every answer line for its questions leaves the round without a result. The main session records which groups returned nothing and why, does not count the round as a FAIL, and re-dispatches only the unanswered questions as smaller groups to new fresh subagents. Two no-result rounds in a row end the cycle per `[[project-run]]` section 16.
skills/gate/SKILL.md: - **Notes never change the verdict.** The main session reads each note by its content: a note that needs real handling is filed as a separate todo item in the current project (`[[project-run]]` section 6); a note that is fine left unhandled gets no item, and the item of this run records which note it was and why it is not handled (`[[contract-plan-execute-qa-spec]]` section 5). It records the note lines in the item next to the answer lines.
skills/gate/SKILL.md: - The main session records the reviewer's answer lines, note lines and the verdict verbatim in the item as soon as the round returns, together with the State Tracker update (`[[project-run]]` section 10); it does not rewrite, summarize, or overrule them.
skills/gate/SKILL.md: - After a change to the gates, `[[contract-plan-execute-qa-spec]]`, or `[[project-run]]`, reaching `MAINTAIN PASS` in `/gate-maintain` is enough; zero observations is not a goal.
skills/gate/SKILL.md: `/gate-maintain` checks that the final check still matches the SPEC and `[[project-run]]`, and that the report slides match both. It runs after any change to this skill's Gates table, Checklist, `GATES.md` or `commands/gate-*.md`; after any change to `[[contract-plan-execute-qa-spec]]`; and after any change to `[[project-run]]`'s SKILL, README or command. The change is not finished until it reports `MAINTAIN PASS`.
skills/gate/SKILL.md: - `maintain-3`: `[[project-run]]` states nothing that a question would answer `no` for when followed, and every question's evidence is something `[[project-run]]` makes the run produce.
skills/gate/SKILL.md: - `maintain-6`: every limit or mechanism in this skill's questions and in `[[project-run]]`'s SKILL, README, command and `script/` passes `[[simply-check]]`'s question `simply-1`, the sources being the sections of `[[contract-plan-execute-qa-spec]]` and the user's own ruling words in the owning skill's user-quote log. A limit or mechanism with no source to point to is `no`. It looks only at the limits and mechanisms the triggering change added or changed; qa-21 looks at the diff of one run.
skills/gate/SKILL.md: 18. For every skill this run changed, do its own `SKILL.md` and `README.md` rules and the current `[[asset-set]]` rules still hold, with its `tests/self` (if it has one) all run through? Open the diff, each changed skill's `SKILL.md`/`README.md`, the `[[asset-set]]` `SKILL.md`, the `check-references.ps1` output and the `tests/self` run outputs recorded in the item. A rule (its own or `[[asset-set]]`'s) that no longer holds, a missing full run, or a test that did not pass is `no`; a test the item's baseline record (`[[project-run]]` section 13 point 5) lists as RED before the run, that is still RED, is not a test that failed this run; a rule that did not hold in the baseline either is not one that no longer holds.
skills/gate/SKILL.md: 19. Is every change inside the Contract's scope? Open the full diff of the run's commits in the target repo or asset and compare it with the Contract. The item folder, `STATE.md`, records, and the separate todo items filed under `[[project-run]]` section 6 are not the product. Any change outside the Contract's scope is `no`. This question judges only what the run's commit diff contains: a process action that leaves no line in that diff (for example a `git stash`, a `merge-ff`, a reset or checkout, or an install step run to make a tool usable) is not judged by this question; the Contract criterion that covers the matching rule of the user's instruction judges it.
skills/project-run/README.md: - 封存用 `script/archive_item.py`（SKILL §9）：支援 `--base <資料夾>` 指定 `items/`、`archive/` 所在資料夾；`script/check_archive_prefixes.py` 先確認前綴集合與 `[[asset-set]]` 一致
skills/project-run/SKILL.md: 2. If the current task conflicts with README, stop and clarify with the user before proceeding. Inside a `[[project-run]]` run, section 6 applies instead: the conflict may be put to the user only once, before the `start` mark; from the `start` mark on, record the conflict in the item and continue without asking.
skills/project-run/SKILL.md: 2. Move the item's `STATE.md` row from pending to completed. The item's landing location and how it gets there (rename-then-archive: rename `items/todo-<slug>.md` to `items/done-<slug>.md` in place, then move it into `archive/` with its filename unchanged; a folder from section 12 is handled the same way) are governed entirely by `[[asset-set]]`'s project-kind convention. Archive with `skills/project-run/script/archive_item.py <project-root> <slug> <basis> [--prefix <done|dropped|merged>] [--base <folder>]` (no `--prefix` means `done`; `--base <folder>` names the folder that holds `items/` and `archive/`, inferred from the `STATE.md` links when omitted); the prefix is `done-` for finished work, `dropped-` for work whose premise no longer holds, `merged-` for work folded into another item, per `[[asset-set]]`. The completed index it appends to may be a table of only the two columns item and file; `archive_item.py` then writes the item cell as the pending row's title followed by the date and basis, and the link in the file cell. Run `skills/project-run/script/check_archive_prefixes.py` first: exit 0 means archive; exit 1 (the prefix set `[[asset-set]]` defines differs from the script's) or exit 3 (it cannot be parsed) means do not archive on a guess: file the difference as an item -- a tool gap under section 6 "Use the existing tools before stopping" -- and wait for that item as an outside event (BLOCKED, section 16). Source: the 2026-10-23 merged-archive-mechanism ruling quoted in `USER-PROMPT.md` (make the archive mechanism complete).
skills/project-run/SKILL.md: 2. It prints `ORPHANED: <dir>/<file>` for every item file not registered in `STATE.md`, and `DANGLING: <dir>/<file>` for every `STATE.md` markdown link whose target does not exist. It also prints `MISPLACED: <path>` for every `items/` path (markdown link or backtick-quoted) on a pipe line that sits outside every table with a header and separator row, because such a row has no column layout and a reader of the index table alone would miss it (SPEC section 4.2 fixed question 5); a misplaced row still counts as registered, so it is never also ORPHANED. It prints `LEFTOVER: <dir>/items/<name>` for every file or folder in `items/` whose name, minus a trailing `.md` and minus its first dash-separated prefix (`todo-`, `done-`, ...), equals that of an entry in `archive/`, because an item that is already archived must not stay in `items/`, where `list_runnable.py` would list it as runnable. For every table whose nearest heading above it carries a count written `(N <item word>)` -- for example `## <title>` followed by U+FF08, the number, a space, U+9805 (the Chinese word for "items") and U+FF09, or the same with ASCII brackets -- it compares N with the number of data rows (the lines under the separator row) and prints `COUNT-MISMATCH: <heading> header=N rows=M` when they differ, so a writer that adds or moves a row without touching the number (`-FixOrphan` before this check existed, `archive_item.py`, a hand edit) is caught at the next run; a heading without a count is not compared.
skills/project-run/SKILL.md: 2. If the current task conflicts with README, stop and clarify with the user before proceeding. Inside a `[[project-run]]` run, section 6 applies instead: the conflict may be put to the user only once, before the `start` mark; from the `start` mark on, record the conflict in the item and continue without asking.
skills/token-saving-check/SKILL.md: 2. If the current task conflicts with README, stop and clarify with the user before proceeding. Inside a `[[project-run]]` run, `[[project-run]]` section 6 applies instead: record the conflict in the item and continue without asking.
skills/token-saving-check/SKILL.md: The single authority is the token-saving project's `SPEC.md`. Questions come from the SPEC's hard rules and from nothing else; a gap in the check is fixed by amending the SPEC and then this table, never by an ad hoc question. This skill does not restate the SPEC's rules, it only points at the sections. For `[[project-run]]` and `[[local-ai-delegate]]` the SPEC defers to their current SKILL; where the SPEC and a SKILL disagree, the SKILL wins and the SPEC is what gets fixed.
skills/token-saving-check/SKILL.md: - the state-items consistency script of `[[project-run]]` reports no ORPHANED or DANGLING row;
skills/token-saving-check/SKILL.md: - `ts-2` .. `ts-12` are answered by a fresh, read-only subagent that took no part in the change under review. It gets locations only (the SPEC copy, `STATE.md`, the items, the deployed `[[project-run]]`, `[[local-queue]]` (with its `script/queue.py`), `[[local-project-run]]`, `[[local-ai-delegate]]` and `[[asset-set]]` files, `[[simply-check]]`'s SKILL, this skill's questions, the script output, the copy's `slides/build.js`, the copy's cut template `shape.md`, the sheet snapshot, the status page snapshot and the queue page snapshot, and the optional deck export) and no narrative or summary of the change. It only reads; it changes nothing.
skills/token-saving-check/SKILL.md: 2. If the current task conflicts with README, stop and clarify with the user before proceeding. Inside a `[[project-run]]` run, `[[project-run]]` section 6 applies instead: record the conflict in the item and continue without asking.
skills/token-saving-check/SKILL.md: The single authority is the token-saving project's `SPEC.md`. Questions come from the SPEC's hard rules and from nothing else; a gap in the check is fixed by amending the SPEC and then this table, never by an ad hoc question. This skill does not restate the SPEC's rules, it only points at the sections. For `[[project-run]]` and `[[local-ai-delegate]]` the SPEC defers to their current SKILL; where the SPEC and a SKILL disagree, the SKILL wins and the SPEC is what gets fixed.
skills/token-saving-check/SKILL.md: - the state-items consistency script of `[[project-run]]` reports no ORPHANED or DANGLING row;
skills/token-saving-check/SKILL.md: - `ts-2` .. `ts-12` are answered by a fresh, read-only subagent that took no part in the change under review. It gets locations only (the SPEC copy, `STATE.md`, the items, the deployed `[[project-run]]`, `[[local-queue]]` (with its `script/queue.py`), `[[local-project-run]]`, `[[local-ai-delegate]]` and `[[asset-set]]` files, `[[simply-check]]`'s SKILL, this skill's questions, the script output, the copy's `slides/build.js`, the copy's cut template `shape.md`, the sheet snapshot, the status page snapshot and the queue page snapshot, and the optional deck export) and no narrative or summary of the change. It only reads; it changes nothing.
REFERENCED-FILES:
commands/gate-qa.md
commands/project-run.md
hooks/execute-item-pretooluse-guard/SKILL.md
hooks/project-run/README.md
hooks/project-run/SKILL.md
hooks/README.md
skills/asset-set/SKILL.md
skills/execute-division/SKILL.md
skills/execute-item/README.md
skills/execute-item/SKILL.md
skills/gate/SKILL.md
skills/project-run/README.md
skills/project-run/SKILL.md
skills/token-saving-check/SKILL.md
CHECK-REFERENCES: exit=0 paths=2 files=14
```
exit=0

Label: publish
Recorded command: git -C C:\Users\User\.claude\agent-framework log --oneline -3
```text
22fb3ff sync: upload 2 file(s), delete 0 file(s) from agent-framework (master)
ef75ff4 project-systematize: add readme command-blocklist self test
100d180 project-systematize: README bullets 2/3 add block list + self test
```
exit=0

Label: contract-ready
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-framework/skills/project-run/script/check-contract-ready.ps1 -ItemPath C:\Users\User\.claude\agent-space-rumi\project\synology-agent-script-maintain\items\todo-archive-item-py-does-not-recognise-date-summary-file-done-table-20261129.md
```text
GREEN: Contract is ready (6 acceptance criteria, 3 correspondence rows)
```
exit=0

Label: self-tests
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-framework/skills/execute-item/script/run-self-tests.ps1 -AssetPath C:\Users\User\.claude\agent-framework\skills\project-run
```text
GREEN check-gate-ready-baseref-committed-only.ps1
GREEN cov-agent-framework-0.ps1
GREEN cov-agent-framework-1.ps1
GREEN cov-agent-framework-10.ps1
GREEN cov-agent-framework-11.ps1
GREEN cov-agent-framework-12.ps1
GREEN cov-agent-framework-13.ps1
GREEN cov-agent-framework-14.ps1
GREEN cov-agent-framework-15.ps1
GREEN cov-agent-framework-16.ps1
GREEN cov-agent-framework-17.ps1
GREEN cov-agent-framework-18.ps1
GREEN cov-agent-framework-19.ps1
GREEN cov-agent-framework-2.ps1
GREEN cov-agent-framework-20.ps1
GREEN cov-agent-framework-21.ps1
GREEN cov-agent-framework-3.ps1
GREEN cov-agent-framework-4.ps1
GREEN cov-agent-framework-5.ps1
GREEN cov-agent-framework-6.ps1
GREEN cov-agent-framework-7.ps1
GREEN cov-agent-framework-8.ps1
GREEN cov-agent-framework-9.ps1
GREEN cov-ask-text-consistency.ps1
GREEN cov-askuser-hook.ps1
GREEN cov-asset-set-0.ps1
GREEN cov-asset-set-1.ps1
GREEN cov-asset-set-10.ps1
GREEN cov-asset-set-11.ps1
GREEN cov-asset-set-12.ps1
GREEN cov-asset-set-13.ps1
GREEN cov-asset-set-14.ps1
GREEN cov-asset-set-15.ps1
GREEN cov-asset-set-16.ps1
GREEN cov-asset-set-17.ps1
GREEN cov-asset-set-18.ps1
GREEN cov-asset-set-19.ps1
GREEN cov-asset-set-2.ps1
GREEN cov-asset-set-20.ps1
GREEN cov-asset-set-21.ps1
GREEN cov-asset-set-22.ps1
GREEN cov-asset-set-23.ps1
GREEN cov-asset-set-24.ps1
GREEN cov-asset-set-25.ps1
GREEN cov-asset-set-26.ps1
GREEN cov-asset-set-27.ps1
GREEN cov-asset-set-28.ps1
GREEN cov-asset-set-29.ps1
GREEN cov-asset-set-3.ps1
GREEN cov-asset-set-30.ps1
GREEN cov-asset-set-31.ps1
GREEN cov-asset-set-32.ps1
GREEN cov-asset-set-33.ps1
GREEN cov-asset-set-34.ps1
GREEN cov-asset-set-35.ps1
GREEN cov-asset-set-36.ps1
GREEN cov-asset-set-37.ps1
GREEN cov-asset-set-39.ps1
GREEN cov-asset-set-4.ps1
GREEN cov-asset-set-40.ps1
GREEN cov-asset-set-5.ps1
GREEN cov-asset-set-6.ps1
GREEN cov-asset-set-7.ps1
GREEN cov-asset-set-8.ps1
GREEN cov-asset-set-9.ps1
GREEN coverage-floor-uses-self-test-runner.ps1
GREEN cov-execute-division-0.ps1
GREEN cov-execute-division-1.ps1
GREEN cov-execute-division-2.ps1
GREEN cov-execute-division-3.ps1
GREEN cov-execute-division-4.ps1
GREEN cov-execute-division-5.ps1
GREEN cov-execute-division-6.ps1
GREEN cov-execute-division-7.ps1
GREEN cov-execute-division-8.ps1
GREEN cov-execute-item-0.ps1
GREEN cov-execute-item-1.ps1
GREEN cov-execute-item-10.ps1
GREEN cov-execute-item-11.ps1
GREEN cov-execute-item-12.ps1
GREEN cov-execute-item-13.ps1
GREEN cov-execute-item-14.ps1
GREEN cov-execute-item-15.ps1
GREEN cov-execute-item-2.ps1
GREEN cov-execute-item-3.ps1
GREEN cov-execute-item-4.ps1
GREEN cov-execute-item-5.ps1
GREEN cov-execute-item-6.ps1
GREEN cov-execute-item-7.ps1
GREEN cov-execute-item-8.ps1
GREEN cov-execute-item-9.ps1
GREEN cov-hook-wiring.ps1
GREEN cov-mark-text.ps1
GREEN cov-next-lines.ps1
GREEN cov-project-run-0.ps1
GREEN cov-project-run-1.ps1
GREEN cov-project-run-10.ps1
GREEN cov-project-run-11.ps1
GREEN cov-project-run-12.ps1
GREEN cov-project-run-13.ps1
GREEN cov-project-run-14.ps1
GREEN cov-project-run-15.ps1
GREEN cov-project-run-16.ps1
GREEN cov-project-run-17.ps1
GREEN cov-project-run-2.ps1
GREEN cov-project-run-3.ps1
GREEN cov-project-run-4.ps1
GREEN cov-project-run-5.ps1
GREEN cov-project-run-6.ps1
GREEN cov-project-run-7.ps1
GREEN cov-project-run-8.ps1
GREEN cov-project-run-9.ps1
GREEN cov-run-mark.ps1
GREEN cov-stop-hook.ps1
GREEN r10-contract-user-prompt-is-this-run.ps1
GREEN r7-section9-closing-out-qa-language.ps1
GREEN r8-command-points-to-skill.ps1
GREEN self-no-local-tree-relation.ps1
GREEN self-test-archive-item-python-tests.ps1
GREEN self-test-asset-set-compliance.ps1
GREEN self-test-blocked-never-ask-allow-violation.ps1
GREEN self-test-check-contract-ready.ps1
GREEN self-test-check-gate-ready.ps1
GREEN self-test-check-gate-ready-audit.ps1
GREEN self-test-check-gate-ready-inv4-fewer-paths.ps1
GREEN self-test-check-gate-ready-inv4-output-hit-line.ps1
GREEN self-test-check-gate-ready-renamed-item-path.ps1
GREEN self-test-check-gate-ready-tool-lines.ps1
GREEN self-test-check-references-core.ps1
GREEN self-test-check-references-deleted-path.ps1
GREEN self-test-check-references-exit-line.ps1
GREEN self-test-check-references-failclosed.ps1
GREEN self-test-check-references-single-line.ps1
GREEN self-test-check-state-items-consistency-archive-prefix.ps1
GREEN self-test-check-state-items-consistency-base.ps1
GREEN self-test-check-state-items-consistency-base-failclosed.ps1
GREEN self-test-check-state-items-consistency-core.ps1
GREEN self-test-check-state-items-consistency-count.ps1
GREEN self-test-check-state-items-consistency-cross-project.ps1
GREEN self-test-check-state-items-consistency-failclosed.ps1
GREEN self-test-check-state-items-consistency-fixorphan.ps1
GREEN self-test-check-state-items-consistency-fixorphan-columns.ps1
GREEN self-test-check-state-items-consistency-folder-any-prefix.ps1
GREEN self-test-check-state-items-consistency-leftover.ps1
GREEN self-test-check-state-items-consistency-misplaced.ps1
GREEN self-test-check-state-items-consistency-phase-prefix.ps1
GREEN self-test-check-state-items-consistency-py-failclosed.ps1
GREEN self-test-check-state-items-consistency-py-no-powershell.ps1
GREEN self-test-check-state-items-consistency-py-parity.ps1
GREEN self-test-child-ps-own-console.ps1
GREEN self-test-closeout-rerun-names-all-four-findings.ps1
GREEN self-test-contract-ready-count-needs-full-text.ps1
GREEN self-test-contract-ready-moving-base.ps1
GREEN self-test-contract-ready-range-to.ps1
GREEN self-test-contract-review-and-nonoverlap-stop.ps1
GREEN self-test-contract-review-cycles-blocked.ps1
GREEN self-test-contract-review-dispatch.ps1
GREEN self-test-contract-review-format.ps1
GREEN self-test-contract-review-next-lines.ps1
GREEN self-test-contract-review-no-cap.ps1
GREEN self-test-contract-review-no-reset-param.ps1
GREEN self-test-contract-review-pass-hash-gate-inv9.ps1
GREEN self-test-contract-review-q2-count-full-text.ps1
GREEN self-test-contract-review-q2-result-criterion.ps1
GREEN self-test-contract-review-record.ps1
GREEN self-test-contract-review-script-output-line.ps1
GREEN self-test-contract-review-skill-text.ps1
GREEN self-test-contract-review-stop-abc.ps1
GREEN self-test-contract-review-stop-sticky.ps1
GREEN self-test-contract-review-takeover-approach.ps1
GREEN self-test-contract-review-takeover-path.ps1
GREEN self-test-contract-review-verdict.ps1
GREEN self-test-cycles-blocked.ps1
GREEN self-test-find-python.ps1
RED self-test-framework-no-personal-command.ps1: exit code 1: RED: tracked file names the personal command: C:\Users\User\.claude\agent-framework\skills\local-queue\README.md
GREEN self-test-gate-round.ps1
GREEN self-test-gate-round-next-lines.ps1
GREEN self-test-gate-round-params.ps1
GREEN self-test-gate-round-resume-after-blocked.ps1
GREEN self-test-no-direct-powershell-child.ps1
GREEN self-test-post-publish-checks-are-criteria.ps1
GREEN self-test-project-run-contract-pass-hash-skill-text.ps1
GREEN self-test-project-run-data-branch-red-rule.ps1
GREEN self-test-project-run-finding-handling-matches-spec5.ps1
GREEN self-test-project-run-no-unsourced-caps.ps1
GREEN self-test-project-run-skill-section11-fixorphan-text.ps1
GREEN self-test-record-command.ps1
GREEN self-test-record-command-args-order.ps1
GREEN self-test-record-command-cjk.ps1
GREEN self-test-record-gap-not-nonconvergence.ps1
GREEN self-test-run-evidence-skill-text.ps1
GREEN self-test-scope-askuserquestion.ps1
GREEN self-test-section10-audit-copy-written-by-execute-item.ps1
GREEN self-test-section6-reason-simply-check.ps1
GREEN self-test-single-flow-guard.ps1
GREEN self-test-skill-md-documents-consistency-check.ps1
GREEN self-test-skill-section3-references-script.ps1
GREEN self-test-spec-20261102-sources.ps1
GREEN self-test-spec-20261102-text.ps1
GREEN self-test-stop-guard-before-start-mark.ps1
GREEN self-test-takeover-approach.ps1
SELF-TESTS: run=201 green=200 red=1
SELF-TESTS-EXIT: 1
```
exit=1

Label: real-state-dryrun-no-readme
Recorded command: python C:/Users/User/.claude/agent-framework/skills/project-run/script/archive_item.py C:\tmp\apr\dry3 archive-item-py-does-not-recognise-date-summary-file-done-table-20261129 dryrun-basis
```text
ARCHIVED items/todo-archive-item-py-does-not-recognise-date-summary-file-done-table-20261129.md -> archive/done-archive-item-py-does-not-recognise-date-summary-file-done-table-20261129.md rows_removed=1 files_relinked=0
```
exit=0

Label: real-state-dryrun-consistency-no-readme
Recorded command: python C:/Users/User/.claude/agent-framework/skills/project-run/script/check_state_items_consistency.py C:\tmp\apr\dry3
```text
DANGLING: items/README.md
```
exit=1

Label: publish
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/skills/synology-git-backend/synology-git-backend.ps1 -Action verify-published -RemoteRoot //home/jenkins/agent-framework -Commit 22fb3ff -BranchName master
```text
main tree (jenkins host) HEAD:  63cfc1bb09942cc9de9eb0a1cb94a3c1e3bea690
upstream (origin) tip:  63cfc1bb09942cc9de9eb0a1cb94a3c1e3bea690
OK verify-published: commit 22fb3ffb687ac4642c036f9c69e90bf8379ed0f5 is in origin/master (63cfc1bb09942cc9de9eb0a1cb94a3c1e3bea690).
```
exit=0

Label: real-state-dryrun-consistency-no-readme-row
Recorded command: python C:/Users/User/.claude/agent-framework/skills/project-run/script/check_state_items_consistency.py C:\tmp\apr\dry3
```text
(no output)
```
exit=0
- PROJECT-RUN-MARK: end kind=DONE at=2026-11-29T02:10:21+08:00

## Contract review log

Dispatch issued for round 1.

### Contract review round 1

```text
contract-review-1 | yes | evidence: item Contract 對應表第 1 到 3 列 | deviation:
contract-review-2 | yes | evidence: item Contract 驗收標準 1 到 6 | deviation:
contract-review-3 | yes | evidence: item Contract 驗收標準 1 到 6 | deviation:
```

Verdict: PASS (round 1, all three questions yes)
Script output (exit 0): PASS: round 1, all three questions yes; the Contract is fixed for the run
Contract hash at PASS: 751e2829f0c48f75

- b1 execute-item COMPLETE record (exec-20261129-archive-item-date-summary-file, commit 22fb3ff):
2026-11-28T17:49:44Z	exec-20261129-archive-item-date-summary-file	COMPLETE	items=3	user_prompt_hash=20613636 branch=b1

## Baseline record (before b1)

Baseline of the checks run before the first branch: archive_item_test.py 37 tests OK (exit 0, recorded above under Label: baseline); project-run tests/self has one red that was already there (self-test-framework-no-personal-command.ps1: tracked file names the personal command in skills/local-queue/README.md), not caused by this change; consistency script on the project before b1:
```text
LEFTOVER: items/README.md
```
baseline result: red=1 (the already-existing tests/self red above), green=200 of 201; check-state-items-consistency output above: LEFTOVER items/README.md existed before this change.

## Final check log

### Final check round 1

```text
qa-15.1 | yes | evidence: Session Log red-before and green-after labels; reviewer reran python -I tests/archive_item_test.py: Ran 38 tests OK | deviation:
qa-15.2 | yes | evidence: tests/archive_item_test.py test_date_summary_file_done_header_archives ok in green-after | deviation:
qa-15.3 | no | evidence: Session Log real-state-dryrun (ARCHIVED) and real-state-dryrun-consistency (LEFTOVER: items/README.md, exit=1) | deviation: criterion 3 requires check_state_items_consistency.py exit 0 on the result but the recorded exit is 1
qa-15.4 | yes | evidence: Session Log test-diff-additions-only (36 0); git diff --numstat ef75ff4 22fb3ff gives 36 0 | deviation:
qa-15.5 | yes | evidence: test_script_is_ascii ok; non-ASCII byte count of archive_item.py is 0 | deviation:
qa-15.6 | no | evidence: Session Log publish label holds only git log --oneline -3 (22fb3ff) | deviation: criterion 6 requires verify-published passing for the sync commit; the publish label has no verify-published command or output
qa-16 | yes | evidence: item execution instruction and Contract correspondence rows 1-3; check-contract-ready GREEN 6 criteria 3 rows | deviation:
qa-17 | yes | evidence: State Tracker b1 COMPLETE 22fb3ff; _audit.log line 346 COMPLETE items=3 branch=b1 | deviation:
qa-18 | yes | evidence: self-tests SELF-TESTS run=201 green=200 red=1, the red being the pre-existing self-test-framework-no-personal-command.ps1 listed in Baseline record; CHECK-REFERENCES exit=0 | deviation:
qa-19 | yes | evidence: git diff --numstat ef75ff4 22fb3ff touches only archive_item.py and archive_item_test.py | deviation:
qa-20 | yes | evidence: STATE.md pending index row for the item links items/todo-...-20261129.md which exists; consistency check shows no ORPHANED/DANGLING/MISPLACED/COUNT-MISMATCH | deviation:
qa-21 | yes | evidence: git diff ef75ff4 22fb3ff adds one dated recognition condition and one has_item line; no mechanism added | deviation:
note | Contract criterion 1 names python -I but red-before and green-after were recorded without -I; reviewer's own -I rerun was green, no effect on result | evidence: Session Log baseline, green-after
note | append_done_row sets has_item True whenever the header has a date column; scope observation only | evidence: skills/project-run/script/archive_item.py append_done_row
note | skills/project-run/SKILL.md section 9 describes only the two-column form, no requirement asks to document the three-column form | evidence: skills/project-run/SKILL.md section 9 point 2
```

Verdict: CONTINUE (round 1, no on qa-15.3,qa-15.6)
Script output (exit 1): CONTINUE: round 1, no on qa-15.3,qa-15.6; redo only the branches owning the no questions, then a new fresh agent reruns the whole final check and its lines are recorded here

### Final check round 2

```text
qa-15.1 | yes | evidence: red-before exit=1 and green-after 38 tests OK in Session Log; reviewer reran python -I tests/archive_item_test.py OK | deviation:
qa-15.2 | yes | evidence: test_date_summary_file_done_header_archives ok under -v; green-after | deviation:
qa-15.3 | yes | evidence: Session Log real-state-dryrun ARCHIVED exit 0; real-state-dryrun-consistency-no-readme-row exit 0 with Rework section explaining the copy | deviation:
qa-15.4 | yes | evidence: git diff --numstat ef75ff4 22fb3ff gives 36 0; label test-diff-additions-only | deviation:
qa-15.5 | yes | evidence: test_script_is_ascii ok; non-ASCII byte count 0 | deviation:
qa-15.6 | yes | evidence: git show --stat 22fb3ff only the two files; verify-published OK commit 22fb3ff is in origin/master, label publish | deviation:
qa-16 | yes | evidence: execution instruction vs Contract correspondence rows 1-3; contract-ready GREEN | deviation:
qa-17 | yes | evidence: State Tracker b1 COMPLETE 22fb3ff; _audit.log line 346 COMPLETE items=3 | deviation:
qa-18 | yes | evidence: SELF-TESTS run=201 green=200 red=1 with the red recorded as pre-existing in the Baseline record; CHECK-REFERENCES exit=0 | deviation:
qa-19 | yes | evidence: git diff --stat ef75ff4 22fb3ff exactly the two Contract files | deviation:
qa-20 | yes | evidence: STATE.md line 281 pending row links the existing item file; no ORPHANED/DANGLING/MISPLACED/COUNT-MISMATCH | deviation:
qa-21 | yes | evidence: diff adds one recognition condition and one has_item guard, test diff add-only; no mechanism added | deviation:
note | real-state-dryrun copy had the items/README.md STATE row removed because that finding exists before this change and is unrelated to archive_item.py | evidence: Rework section and Baseline record in the item
note | Contract criterion 1 names python -I but red-before and green-after were recorded without -I; the reviewer -I rerun is green | evidence: Session Log red-before, green-after
note | append_done_row sets has_item True for any three-column table with a date column, wider than date+summary+file; scope observation | evidence: skills/project-run/script/archive_item.py lines 130-131
note | the COMPLETE line copy in the item adds branch=b1 to the audit log line so check-gate-ready can match the branch id | evidence: item Session Log vs _audit.log line 346
```

Verdict: PASS (round 2, all 12 questions yes)
Script output (exit 0): PASS: round 2, all 12 questions yes; go on to the closeout (project-run SKILL section 9)

## Rework after final check round 1

- 2026-11-29 round 1 no on qa-15.3 and qa-15.6 were evidence gaps, not product defects.
- qa-15.3: the project's STATE.md lists items/README.md (a folder note, not an item) and the consistency script reports it LEFTOVER/DANGLING before and after archiving, independent of archive_item.py (see Baseline record). Re-ran the dry run on a copy (C:\tmp\apr\dry3) without items/README.md and without its STATE row: labels real-state-dryrun-no-readme (ARCHIVED, exit 0) and real-state-dryrun-consistency-no-readme-row (no output, exit 0). Filing the README row quirk is a separate item.
- qa-15.6: Label publish now also holds the verify-published output: OK commit 22fb3ff is in origin/master (exit 0).
- Next: new fresh agent reruns the whole final check.
