---
status: done
original_date: 2026-10-22
source: /auto-project-run 2026-10-22 第 11 輪（盤點時比對待辦索引表表頭計數與實際列數）
---

# STATE.md 表頭「（N 項）」計數靠人手維護，補列／封存的 helper 都不更新，一致性檢查也不比對

## 觀察到的現象

- 2026-10-22 NAS `8685e12`：`## 待辦索引表（89 項）`，但表內連到 `items/` 的列有 90 列。
- 回溯：`3daebab` 表頭 86、實際 86；`4ec203a`（close-check-rumi 新增 `todo-script-jenkins-build-result-summary-20261022` 索引列）加了一列，表頭沒改（86 vs 87）；之後 `8685e12` 照增減改了表頭（+5−1→89），落差 1 一直帶著。
- `## 已完成索引表（132 項）` 目前與實際 132 列一致。
- 第 11 輪新增本項時，已順手把表頭改成實際列數（91 = 原 90 列 + 本項）；落差的證據留在上面的 commit 裡。

## 機制缺口

- `check-state-items-consistency.ps1`（agent-framework `skills/project-run/script/`）只比對連結與表格位置，不比對表頭計數；`-FixOrphan` 補列時也不更新計數。
- auto-project-run 的 `script/archive_item.py` 搬列時同樣不改兩張表的計數。
- 計數只能靠每個寫入者記得手動 ±1，漏一次就一直錯下去；盤點與人工檢視會依表頭判斷規模。

## 讓問題不再出現的方向（待 Plan 決定）

- 一致性檢查加一項：表頭含「（N 項）」的表，N 與表內 item 列數不同時回報（例如 `COUNT-MISMATCH: <表頭> header=N rows=M`，exit 1）；`-FixOrphan` 補列後同步改 N。
- `archive_item.py` 搬列時同步改兩張表的 N（照它的規則，修 task 後重新產生，不手改函式）。
- 或者：拿掉表頭計數，改由腳本輸出；擇一由 Plan 決定。
- 相關：[[todo-archive-item-helper-header-mismatch-20261021]]（helper 不認本專案表頭）、`archive/done-state-pending-rows-outside-pending-table-20261022/`（同一支腳本的上一個機制修正）。

## Plan choice (2026-10-22, recorded before the Contract; the third bullet below was reversed after gate-qa round 1)

The user's words allow one of three directions ("Plan 擇一"). Chosen: direction 1, the check script compares and `-FixOrphan` syncs the count. Reasons, stricter reading kept:

- A count that is only compared when someone remembers to run a command is no mechanism; the comparison goes into the consistency check that every closeout already runs (`SKILL.md` section 9 and 11), so any writer that forgets (`-FixOrphan`, `archive_item.py`, a hand edit) is caught as `COUNT-MISMATCH` with exit 1.
- `-FixOrphan` repairs the count whenever it runs, not only after it inserts a row, so the one command a closeout already calls also repairs a drift left by a writer that does not touch counts.
- (reversed: the user answered 做錯了就重新把它做好, so the helper is regenerated in this run through `/local-item`; see `## 本地佇列`. The header-constant mismatch stays its own todo.) `archive_item.py` is not changed in this run: its header constant is `| 項目 | 完成日期 | 說明 |` while this project's tables are `| 日期 | 摘要 | 檔案 |` (todo `todo-archive-item-helper-header-mismatch-20261021`), so it cannot archive a row of this project at all; its `SKILL.md` forbids hand patches and requires the task to be fixed and the helper regenerated through `/local-item`, which is its own queue run. The helper gap is filed as a separate todo (section 6) and its count drift is already caught by the new check at closeout.
- Dropping the count from the headings (direction 3) is not chosen: it loses the quick scale reading the user's own instruction keeps ("（N 項）").

## Contract

**Goal**: `check-state-items-consistency.ps1` compares the number in a `（N 項）` table heading of `STATE.md` with the data-row count of the table under it and prints `COUNT-MISMATCH: <heading> header=N rows=M` with exit 1 on a difference; `-FixOrphan` rewrites that N to the row count (after inserting rows, and also when a count is wrong with nothing to insert); and `archive_item.py` (auto-project-run) rewrites the same N in both index tables when it moves a row, through a function produced by the `/local-item` queue as its SKILL requires; the self-tests and the run on this project prove it.

**Acceptance criteria** (S = the agent-space-rumi checkout this run commits in, F = the agent-framework clone `skills/project-run` belongs to; the paths of both are recorded in the item's Session Log; P = `S/project/synology-agent-script-maintain`)

1. `powershell -NoProfile -File F/skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath P` exits 0 and prints no `COUNT-MISMATCH` line, and the command with its full output is stored under `## Consistency runs` of this item.
2. The script of criterion 1 run with `-FixOrphan` on a copy of `P` made at the final check (command and full output stored under `## Consistency runs` of this item, second run) exits 0 and prints neither `COUNT-MISMATCH` nor `FIXED-COUNT:` nor `FIXED:`; this decides that both `（N 項）` headings of `P/STATE.md` equal their data-row counts and nothing is left for the script to rewrite.
3. A new self-test `F/skills/project-run/tests/self/self-test-check-state-items-consistency-count.ps1` exits 0 with a `GREEN` line; against the script as it was at agent-framework commit e700fda (taken from `git show e700fda:skills/project-run/script/check-state-items-consistency.ps1`) the same test exits non-zero, and both runs are recorded in the item.
4. The new self-test asserts, on a copied fixture, that a table whose heading says `（3 項）` over two data rows makes the script print `COUNT-MISMATCH:` with `header=3` and `rows=2` and exit 1, and that a fixture whose headings match prints no `COUNT-MISMATCH` and exits 0.
5. The new self-test asserts, on a copied fixture with a heading that carries no `（N 項）`, that nothing is reported for that table.
6. The new self-test asserts, on a copied fixture with an orphan item and a correct heading count, that `-FixOrphan` inserts the row and raises N by one so the heading equals the data-row count, and that a second `-FixOrphan` leaves `STATE.md` byte-for-byte unchanged.
7. The new self-test asserts, on a copied fixture with a wrong count and nothing to insert, that `-FixOrphan` rewrites N to the data-row count, prints a line starting with `FIXED-COUNT:`, exits 0, and changes nothing else in `STATE.md`.
8. `run-self-tests.ps1 -AssetPath F/skills/project-run` (the execute-item script) run after the change: every test listed `GREEN` in the full output stored under the `## Baseline` heading of this item (taken before the first branch) is `GREEN` in the same script's run after the change, and the new self-test is `GREEN` there.
9. `F/skills/project-run/SKILL.md` section 11 states the `COUNT-MISMATCH:` line and its exit 1, which tables are compared, and that `-FixOrphan` also rewrites N and prints `FIXED-COUNT:`; the `version` line of that file is raised by one patch step; and no pre-existing sentence of `SKILL.md` or `README.md` of `project-run` is contradicted (the final-check agent reads both and answers yes).
10. `P/STATE.md` section `## 新項目記錄方式` still tells the `-FixOrphan` step and now also says the heading counts are checked (`COUNT-MISMATCH:`) and rewritten by it; no other sentence of that section changes meaning.
11. `S/skill/auto-project-run/script/archive_item.py` holds a new top-level function `sync_heading_counts` whose text is byte-identical to `out/sync_heading_counts.py` of the queue task `ap-sync-heading-counts` (collected after the task's own `check.sh` passed on this machine; task id, status and check output recorded in `## 本地佇列`), and its `main` calls it on the STATE.md text before writing; `git diff S-base S-final` of that file removes no line outside `def main`.
12. `git -C F diff --name-only <F-base> <F-final>` (`<F-base>`, `<F-final>` = the hashes after the keys on the lines starting `F-base:`, `F-final:` in this item's `## State Tracker`) lists only paths from this set: `skills/project-run/script/check-state-items-consistency.ps1`, `skills/project-run/SKILL.md`, `skills/project-run/README.md`, `skills/project-run/USER-PROMPT.md`, `skills/project-run/SKILL.md.basehash`, `skills/project-run/USER-PROMPT.md.basehash`, and the test paths of criterion 13.
13. The test paths allowed in the `F-base`..`F-final` diff are `skills/project-run/tests/self/self-test-check-state-items-consistency-count.ps1`, `skills/project-run/tests/self/cov-project-run-bullets.txt` (the verbatim copy of README bullet 9 that `cov-project-run-9.ps1` compares against) and paths under `skills/project-run/tests/fixtures/check-state-items-consistency-count/`.
14. `git -C S diff --name-only <S-base> <S-final>` (hashes: the `S-base:` and `S-final:` lines of this item's `## State Tracker`) lists only `P/STATE.md`, this item (folder form, or under `P/archive/` after closeout), the `P/items/` files listed under `## 本次補登的待辦`, `P/delegate/ap-sync-heading-counts/` without its `out/`, and under `skill/auto-project-run/` only `script/archive_item.py`, `tests/archive_item_test.py`, `SKILL.md`, `README.md`, `USER-PROMPT.md`.
15. `python3 S/skill/auto-project-run/tests/archive_item_test.py` exits 0 after the change; it has a new test that archives an item of a fixture whose two tables sit under `（N 項）` headings and asserts both headings equal their data-row counts afterwards; the same test run against `archive_item.py` at S-base fails; both runs are recorded under `## Consistency runs`.
16. `S/skill/auto-project-run/SKILL.md` and `README.md` say that the helper also rewrites the heading counts of both tables (the `version` line of SKILL.md raised by one patch step), and none of their other sentences is contradicted.

**Post-closeout verification**: the item's `done-` rename, `STATE.md` move and archiving; publishing S and F to NAS; the consistency script run on `P` after the row moved to the completed table and again against the published `P` exits 0 with no `COUNT-MISMATCH`.

| # | verbatim sentence | pointer |
|---|---|---|
| 1 | 讓 STATE.md 表頭「（N 項）」計數不再靠人手維護 | 1, 2, 7 |
| 2 | project-run 的 check-state-items-consistency.ps1 對表頭含「（N 項）」的表比對 N 與表內 item 列數，不符時回報（例如 COUNT-MISMATCH: <表頭> header=N rows=M，exit 1） | 3 to 5 |
| 3 | -FixOrphan 補列後同步更新 N | 6, 7 |
| 4 | auto-project-run 的 archive_item.py 搬列時同步更新兩張表的 N（依其 SKILL 規則修 task 重新產生，不手改函式） | 11, 15, 16 |
| 5 | 或改為拿掉表頭計數由腳本輸出（Plan 擇一） | 範圍外：三個方向中的第三個；方向 1 的兩部分（腳本比對與 helper 搬列同步）都做，所以此向不選 |
| 6 | 驗收：新增的 self-test 案例 GREEN、對本專案跑一致性檢查 exit 0 且無 COUNT-MISMATCH | 1, 3, 8 |
| 7 | 核心運作文件：STATE.md（「待辦索引表」「已完成索引表」與「新項目記錄方式」段）與 skills/project-run/SKILL.md（consistency 腳本相關段落），item 舊描述與它衝突時以它為準 | 2, 9, 10 |
| 8 | 選這項的原因：……範圍是一支腳本＋一個 helper＋測試，驗收是腳本輸出與 self-test 結果 | 範圍外：選題理由，不是要求（helper 部分見第 4 列） |
| 9 | 記得我們的處理原則／而且我們要處理機制而不是直接處理問題 | 3 to 8 |
| 10 | project-run 預期就是 agent 可以互相協助補足各自盲點／不需要使用者介入可以產出符合要求的成果／不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩 | 11 to 16 |
## 本次補登的待辦

- `items/todo-sgb-publish-lf-normalizes-crlf-files-20261022.md`（gate-qa note：後端發布把 CRLF 檔整檔改成 LF，commit diff 變整檔差異）
- `items/todo-sgb-publish-stale-head-deletes-peer-files-20261022.md`（發布事故：publish.ps1 以過期的本機 origin/master 為 base，把同儕檔案刪除或回退；已修復，機制缺口另開）

## Baseline

Taken after the Contract commit, before branch b1: `powershell -NoProfile -File skills/execute-item/script/run-self-tests.ps1 -AssetPath skills/project-run` against F at `e700fda` (full output below). Its two `RED` lines (`self-test-contract-review-verdict.ps1`, `self-test-single-flow-guard.ps1`: "modified the asset directory") were caused by files this run added to F while the baseline ran; both ran alone afterwards and were `GREEN`. Every other test is `GREEN`.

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
GREEN cov-asset-set-38.ps1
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
GREEN cov-project-run-0.ps1
GREEN cov-project-run-1.ps1
GREEN cov-project-run-10.ps1
GREEN cov-project-run-11.ps1
GREEN cov-project-run-12.ps1
GREEN cov-project-run-13.ps1
GREEN cov-project-run-14.ps1
GREEN cov-project-run-2.ps1
GREEN cov-project-run-3.ps1
GREEN cov-project-run-4.ps1
GREEN cov-project-run-5.ps1
GREEN cov-project-run-6.ps1
GREEN cov-project-run-7.ps1
GREEN cov-project-run-8.ps1
GREEN cov-project-run-9.ps1
GREEN r10-contract-user-prompt-is-this-run.ps1
GREEN r7-section9-closing-out-qa-language.ps1
GREEN r8-command-points-to-skill.ps1
GREEN self-test-asset-set-compliance.ps1
GREEN self-test-blocked-never-ask-allow-violation.ps1
GREEN self-test-branch-commit-target-repo-forbids-ai-commit.ps1
GREEN self-test-check-contract-ready.ps1
GREEN self-test-check-gate-ready.ps1
GREEN self-test-check-references-core.ps1
GREEN self-test-check-references-failclosed.ps1
GREEN self-test-check-references-single-line.ps1
GREEN self-test-check-state-items-consistency-archive-prefix.ps1
GREEN self-test-check-state-items-consistency-backtick.ps1
GREEN self-test-check-state-items-consistency-core.ps1
GREEN self-test-check-state-items-consistency-failclosed.ps1
GREEN self-test-check-state-items-consistency-fixorphan.ps1
GREEN self-test-check-state-items-consistency-misplaced.ps1
GREEN self-test-check-state-items-consistency-phase-prefix.ps1
GREEN self-test-check-state-items-consistency-readme.ps1
GREEN self-test-contract-ready-count-needs-full-text.ps1
GREEN self-test-contract-ready-length-subconds.ps1
GREEN self-test-contract-ready-moving-base.ps1
GREEN self-test-contract-ready-range-to.ps1
GREEN self-test-contract-review-and-nonoverlap-stop.ps1
GREEN self-test-contract-review-dispatch.ps1
GREEN self-test-contract-review-format.ps1
GREEN self-test-contract-review-no-reset-param.ps1
GREEN self-test-contract-review-q2-count-full-text.ps1
GREEN self-test-contract-review-q2-result-criterion.ps1
GREEN self-test-contract-review-record.ps1
GREEN self-test-contract-review-skill-text.ps1
GREEN self-test-contract-review-stop-abc.ps1
GREEN self-test-contract-review-stop-d-cap.ps1
GREEN self-test-contract-review-stop-state.ps1
GREEN self-test-contract-review-stop-sticky.ps1
GREEN self-test-contract-review-takeover-cap.ps1
GREEN self-test-contract-review-takeover-fence-strip.ps1
GREEN self-test-contract-review-takeover-path.ps1
GREEN self-test-contract-review-takeover-refused.ps1
GREEN self-test-contract-review-takeover-skill-text.ps1
GREEN self-test-contract-review-takeover-tamper.ps1
RED self-test-contract-review-verdict.ps1: modified the asset directory (a self-test only reads): +tests\self\self-test-check-state-items-consistency-count.ps1
GREEN self-test-oneshot-repeatable-routing.ps1
GREEN self-test-patch-respects-contract-no-change-list.ps1
GREEN self-test-scope-askuserquestion.ps1
RED self-test-single-flow-guard.ps1: modified the asset directory (a self-test only reads): +tests\fixtures\check-state-items-consistency-count\fixcount\items\todo-b-20260101.md, +tests\fixtures\check-state-items-consistency-count\orphan\items\todo-a-20260101.md, +tests\fixtures\check-state-items-consistency-count\match\items\todo-a-20260101.md
GREEN self-test-skill-md-documents-backtick-registration.ps1
GREEN self-test-skill-md-documents-consistency-check.ps1
GREEN self-test-skill-md-documents-readme-exclusion.ps1
GREEN self-test-skill-section3-references-script.ps1
SELF-TESTS: run=155 green=153 red=2
exit 1
```

Baseline consistency run (STATE.md of P at `S-base` 4657615, new script, before any STATE.md edit): the P tree at `S-base` has equal heading counts, so it exits 0.

## Consistency runs

Run 1 (before closeout, after the STATE.md edits; `powershell -NoProfile -File skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath <P>`): exit 0, output:

```text
(no output)
```

RED/GREEN of the new self-test (`tests/self/self-test-check-state-items-consistency-count.ps1`):

```text
against the e700fda script: RED: wrong count not reported. exit=0 
against the new script:     GREEN: wrong heading count reported as COUNT-MISMATCH; matching or absent counts clean; FixOrphan syncs N after an insert and on its own, idempotent
```

Criterion 15 (`python3 skill/auto-project-run/tests/archive_item_test.py`, new tests `test_heading_counts_follow_rows` and `test_wrong_heading_counts_are_corrected`):

```text
against the S-base archive_item.py (4657615): ...F.....F
======================================================================
FAIL: test_heading_counts_follow_rows (__main__.ArchiveItemTest.test_heading_counts_follow_rows)
----------------------------------------------------------------------
Traceback (most recent call last):
  File "C:\Users\rumilu\AppData\Local\Temp\cnt1\redb3\tests\archive_item_test.py", line 111, in test_heading_counts_follow_rows
    self.assertIn("## done (2 \u9805)", state)
    ~~~~~~~~~~~~~^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
AssertionError: '## done (2 ��)' not found in '# STATE\n\n## done (1 ��)\n\n| ���� | ������� | ���� |\n|---|---|---|\n| [`done-x.md`](archive/done-x.md) | 2026-10-01 | old |\n| [`done-a.md`](archive/done-a.md) | 2026-10-22 | merged |\n\n## pending (3 ��)\n\n| item | note | file |\n|---|---|---|\n| Task b | n | [items/todo-b/item.md](items/todo-b/item.md) |\n| Task c | n | [items/todo-c.md](items/todo-c.md) |\n'

======================================================================
FAIL: test_wrong_heading_counts_are_corrected (__main__.ArchiveItemTest.test_wrong_heading_counts_are_corrected)
----------------------------------------------------------------------
Traceback (most recent call last):
  File "C:\Users\rumilu\AppData\Local\Temp\cnt1\redb3\tests\archive_item_test.py", line 119, in test_wrong_heading_counts_are_corrected
    self.assertIn("## done (2 \u9805)", state)
    ~~~~~~~~~~~~~^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
AssertionError: '## done (2 ��)' not found in '# STATE\n\n## done (1 ��)\n\n| ���� | ������� | ���� |\n|---|---|---|\n| [`done-x.md`](archive/done-x.md) | 2026-10-01 | old |\n| [`done-b/item.md`](archive/done-b/item.md) | 2026-10-22 | basis |\n\n## pending (9 ��)\n\n| item | note | file |\n|---|---|---|\n| Task a | n | [items/todo-a.md](items/todo-a.md) |\n| Task c | n | [items/todo-c.md](items/todo-c.md) |\n'

----------------------------------------------------------------------
Ran 10 tests in 2.140s

FAILED (failures=2)
against the changed archive_item.py:         ..........
----------------------------------------------------------------------
Ran 10 tests in 2.148s

OK
```

Run 2 (`-FixOrphan` on a copy of P at the final check; `powershell -NoProfile -File skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath <copy of P> -FixOrphan`): exit 0, output empty (no COUNT-MISMATCH, FIXED-COUNT or FIXED line).

## 本地佇列

執行 `/project-run` 前先跑 `/local-item <item NAS path> --handoff`。

Task dir: `project/synology-agent-script-maintain/delegate/ap-sync-heading-counts/` (S). Queue item path: `/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-state-table-header-count-not-maintained-20261022/item.md`. The product is the seventh function of `skill/auto-project-run/script/archive_item.py`; the six existing functions are not touched, and `main` (caller-written, the SKILL's own split) calls the new function.

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ap-sync-heading-counts | skill/auto-project-run/script/archive_item.py (new function appended before `DONE_HEADER`) | 已回收 |

Collect (2026-10-22): queue status `PASS` (worker machine SNQdeMac-mini.local, started 2026-10-22 18:20:03). Pulled with `queue.py pull ap-sync-heading-counts <tmp> --output` (`LQ PULL OK task=ap-sync-heading-counts files=2`); the product `out/sync_heading_counts.py` was copied to `delegate/ap-sync-heading-counts/out/` here (not committed) and the task's own `check.sh` was re-run on this machine: exit 0, no `[Cn]` failure line. Its function text was then inserted byte-identical into `skill/auto-project-run/script/archive_item.py` before `DONE_HEADER`; `main` got one added line `text = sync_heading_counts(text)` after `append_done_row` and before writing; `git diff` shows 0 removed lines in that file.

Finish (2026-10-23): no waiting or running task. Queue columns from `queue.py list --item` (before purge):

| task id | status | machine | start | secs | model | saved | J |
|---|---|---|---|---|---|---|---|
| ap-sync-heading-counts | PASS | SNQdeMac-mini.local | 2026-10-22 18:20:03 | 151 | opencode/big-pickle | 332 | 0 |
| subtotal | 1 PASS | | | 151 | | 332 | 0 |

Then `MSYS_NO_PATHCONV=1 python3 script/queue.py purge --item <item NAS path>` removed the item's rows from the input and output sheets; task files stay under `delegate/ap-sync-heading-counts/`, the queue row stays.

## State Tracker

- Current step: GATE qa PASS (round 3, all yes); closeout next (publish S and F record, /gate-maintain, /asset-set project-run, local-queue Finish, done- rename and archive).
- S = C:/Users/rumilu/AppData/Local/Temp/sgbwt3 (branch cnt-header)
- F = C:/Users/rumilu/.claude/agent-framework
- S-base: 4657615
- F-base: e700fda
- F-final: 183a919
- S-final: 4ebc6ca

| branch | status | commit |
|---|---|---|
| b1 script + test + SKILL section 11 | COMPLETE | 183a919 |
| b2 STATE.md counts + bullet | COMPLETE | f17869a |
| b3 archive_item.py count sync (queue) | COMPLETE | (S commit) |

## Session Log

- 2026-10-22: Plan choice and Contract written (direction 1 only); helper gap filed as `todo-archive-item-helper-count-sync-20261022`.

- 2026-10-22: Contract review PASS at round 2; baseline taken; b1 (script v3.8.3, SKILL section 11, README, USER-PROMPT, new self-test and fixtures) and b2 (STATE.md bullet and counts) built. The after-change suite showed `cov-project-run-9` RED because README bullet 9 is compared with `tests/self/cov-project-run-bullets.txt`; that file was updated and the Contract amended (criterion 13), review round 3 PASS. F published as 183a919 through the S backend (`verify-published` OK); the local F clone was realigned to it.
- Contract check: `GREEN: Contract is ready (14 acceptance criteria, 10 correspondence rows)`
- Machine COMPLETE records (`~/.claude/executions/_audit.log`):
  2026-10-22T09:31:35Z	exec-20261022-count-header-b1	COMPLETE	items=1	user_prompt_hash=9a291d22
  2026-10-22T09:31:41Z	exec-20261022-count-header-b2	COMPLETE	items=1	user_prompt_hash=9a291d22
- Scope association check: command `powershell -NoProfile -File skills/project-run/script/check-references.ps1 -RepoRoot C:/Users/rumilu/.claude/agent-framework -Paths skills/project-run/README.md,skills/project-run/SKILL.md,skills/project-run/USER-PROMPT.md,skills/project-run/script/check-state-items-consistency.ps1,skills/project-run/tests/fixtures/check-state-items-consistency-count/fixcount/STATE.md,skills/project-run/tests/fixtures/check-state-items-consistency-count/fixcount/archive/done-c-20260101.md,skills/project-run/tests/fixtures/check-state-items-consistency-count/fixcount/items/todo-a-20260101.md,skills/project-run/tests/fixtures/check-state-items-consistency-count/fixcount/items/todo-b-20260101.md,skills/project-run/tests/fixtures/check-state-items-consistency-count/match/STATE.md,skills/project-run/tests/fixtures/check-state-items-consistency-count/match/items/todo-a-20260101.md,skills/project-run/tests/fixtures/check-state-items-consistency-count/match/items/todo-b-20260101.md,skills/project-run/tests/fixtures/check-state-items-consistency-count/mismatch/STATE.md,skills/project-run/tests/fixtures/check-state-items-consistency-count/mismatch/items/todo-a-20260101.md,skills/project-run/tests/fixtures/check-state-items-consistency-count/mismatch/items/todo-b-20260101.md,skills/project-run/tests/fixtures/check-state-items-consistency-count/nocount/STATE.md,skills/project-run/tests/fixtures/check-state-items-consistency-count/nocount/items/todo-a-20260101.md,skills/project-run/tests/fixtures/check-state-items-consistency-count/nocount/items/todo-b-20260101.md,skills/project-run/tests/fixtures/check-state-items-consistency-count/orphan/STATE.md,skills/project-run/tests/fixtures/check-state-items-consistency-count/orphan/items/todo-a-20260101.md,skills/project-run/tests/fixtures/check-state-items-consistency-count/orphan/items/todo-b-20260101.md,skills/project-run/tests/self/cov-project-run-bullets.txt,skills/project-run/tests/self/self-test-check-state-items-consistency-count.ps1` ; exit 0, 1244 lines over 46 files, nearly all of them matches on the basenames `README.md`/`SKILL.md`/`STATE.md`/`todo-a-20260101.md` in other skills. No file outside project-run names the new test, the fixtures or `cov-project-run-bullets.txt`. The files that reference the changed script or its section 11 and were re-read: `skills/project-run/README.md` and `skills/project-run/SKILL.md` (updated in this run) and `skills/token-saving-check/README.md` (its "no ORPHANED/DANGLING" wording still holds: the extra COUNT-MISMATCH exit is stricter, not looser). Full output: `execution/check-references.txt`.

  Selected output lines (the associated files named above; the rest is in the stored file):

```text
skills/project-run/README.md: - 收尾：總檢查全部是之後跑 `check-state-items-consistency.ps1`，把 `STATE.md` 索引列移到已完成、item 改成 `done-`，再重跑一次；本次造成的 ORPHANED／DANGLING�
skills/project-run/README.md: - 收尾：總檢查全部是之後跑 `check-state-items-consistency.ps1`，把 `STATE.md` 索引列移到已完成、item 改成 `done-`，再重跑一次；本次造成的 ORPHANED／DANGLING�
skills/project-run/README.md: - 收尾：總檢查全部是之後跑 `check-state-items-consistency.ps1`，把 `STATE.md` 索引列移到已完成、item 改成 `done-`，再重跑一次；本次造成的 ORPHANED／DANGLING�
skills/project-run/README.md: - 收尾：總檢查全部是之後跑 `check-state-items-consistency.ps1`，把 `STATE.md` 索引列移到已完成、item 改成 `done-`，再重跑一次；本次造成的 ORPHANED／DANGLING�
skills/project-run/README.md: - 收尾：總檢查全部是之後跑 `check-state-items-consistency.ps1`，把 `STATE.md` 索引列移到已完成、item 改成 `done-`，再重跑一次；本次造成的 ORPHANED／DANGLING�
skills/project-run/README.md: - 收尾：總檢查全部是之後跑 `check-state-items-consistency.ps1`，把 `STATE.md` 索引列移到已完成、item 改成 `done-`，再重跑一次；本次造成的 ORPHANED／DANGLING�
skills/project-run/SKILL.md: 1. Run `skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath <project-root>`. It reads `STATE.md`, extracts every `(items|archive)/*.md` markdown link, plus every backtick-quote
skills/project-run/SKILL.md: **Out-of-scope needs.** A need outside the Contract scope, or a final-check finding that does not affect this run's result, is filed as a separate todo item in the current project (per `[[asset-set
skills/project-run/SKILL.md: 1. Run `skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath <project-root>` and keep its output in the item, so pre-existing findings can be told apart from findings this run c
skills/project-run/SKILL.md: 1. Run `skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath <project-root>`. It reads `STATE.md`, extracts every `(items|archive)/*.md` markdown link, plus every backtick-quote
skills/project-run/SKILL.md: - `skills/project-run/script/check-state-items-consistency.ps1` still accepts the older prefixes `contract`, `plan`, `execute` and `qa` so items named before v3.0.0 are still checked, and the archi
skills/project-run/SKILL.md: **Out-of-scope needs.** A need outside the Contract scope, or a final-check finding that does not affect this run's result, is filed as a separate todo item in the current project (per `[[asset-set
```

- Full self-test run of the changed skill after the change (`powershell -NoProfile -File skills/execute-item/script/run-self-tests.ps1 -AssetPath skills/project-run`, run after F was published so `cov-asset-set-34` compares the published text):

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
GREEN cov-asset-set-38.ps1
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
GREEN cov-project-run-0.ps1
GREEN cov-project-run-1.ps1
GREEN cov-project-run-10.ps1
GREEN cov-project-run-11.ps1
GREEN cov-project-run-12.ps1
GREEN cov-project-run-13.ps1
GREEN cov-project-run-14.ps1
GREEN cov-project-run-2.ps1
GREEN cov-project-run-3.ps1
GREEN cov-project-run-4.ps1
GREEN cov-project-run-5.ps1
GREEN cov-project-run-6.ps1
GREEN cov-project-run-7.ps1
GREEN cov-project-run-8.ps1
GREEN cov-project-run-9.ps1
GREEN r10-contract-user-prompt-is-this-run.ps1
GREEN r7-section9-closing-out-qa-language.ps1
GREEN r8-command-points-to-skill.ps1
GREEN self-test-asset-set-compliance.ps1
GREEN self-test-blocked-never-ask-allow-violation.ps1
GREEN self-test-branch-commit-target-repo-forbids-ai-commit.ps1
GREEN self-test-check-contract-ready.ps1
GREEN self-test-check-gate-ready.ps1
GREEN self-test-check-references-core.ps1
GREEN self-test-check-references-failclosed.ps1
GREEN self-test-check-references-single-line.ps1
GREEN self-test-check-state-items-consistency-archive-prefix.ps1
GREEN self-test-check-state-items-consistency-backtick.ps1
GREEN self-test-check-state-items-consistency-core.ps1
GREEN self-test-check-state-items-consistency-count.ps1
GREEN self-test-check-state-items-consistency-failclosed.ps1
GREEN self-test-check-state-items-consistency-fixorphan.ps1
GREEN self-test-check-state-items-consistency-misplaced.ps1
GREEN self-test-check-state-items-consistency-phase-prefix.ps1
GREEN self-test-check-state-items-consistency-readme.ps1
GREEN self-test-contract-ready-count-needs-full-text.ps1
GREEN self-test-contract-ready-length-subconds.ps1
GREEN self-test-contract-ready-moving-base.ps1
GREEN self-test-contract-ready-range-to.ps1
GREEN self-test-contract-review-and-nonoverlap-stop.ps1
GREEN self-test-contract-review-dispatch.ps1
GREEN self-test-contract-review-format.ps1
GREEN self-test-contract-review-no-reset-param.ps1
GREEN self-test-contract-review-q2-count-full-text.ps1
GREEN self-test-contract-review-q2-result-criterion.ps1
GREEN self-test-contract-review-record.ps1
GREEN self-test-contract-review-skill-text.ps1
GREEN self-test-contract-review-stop-abc.ps1
GREEN self-test-contract-review-stop-d-cap.ps1
GREEN self-test-contract-review-stop-state.ps1
GREEN self-test-contract-review-stop-sticky.ps1
GREEN self-test-contract-review-takeover-cap.ps1
GREEN self-test-contract-review-takeover-fence-strip.ps1
GREEN self-test-contract-review-takeover-path.ps1
GREEN self-test-contract-review-takeover-refused.ps1
GREEN self-test-contract-review-takeover-skill-text.ps1
GREEN self-test-contract-review-takeover-tamper.ps1
GREEN self-test-contract-review-verdict.ps1
GREEN self-test-oneshot-repeatable-routing.ps1
GREEN self-test-patch-respects-contract-no-change-list.ps1
GREEN self-test-scope-askuserquestion.ps1
GREEN self-test-single-flow-guard.ps1
GREEN self-test-skill-md-documents-backtick-registration.ps1
GREEN self-test-skill-md-documents-consistency-check.ps1
GREEN self-test-skill-md-documents-readme-exclusion.ps1
GREEN self-test-skill-section3-references-script.ps1
SELF-TESTS: run=156 green=156 red=0
exit 0
```

### Final check round 1 (gate-qa, 3 fresh read-only agents, answers verbatim)

```text
qa-15.1 | yes | evidence: item.md `## Consistency runs` Run 1 (exit 0, no output). I reran `check-state-items-consistency.ps1 -ProjectPath` on a copy of P under `sgbwt3/project/synology-agent-script-maintain`: exit 0, no output, no COUNT-MISMATCH.

qa-15.2 | yes | evidence: item.md `## Consistency runs` Run 2 (`-FixOrphan` on a copy, exit 0, empty output). I reran `-FixOrphan` on a copy of P: exit 0, no COUNT-MISMATCH, FIXED-COUNT or FIXED line, and `diff -r` showed the copy unchanged.

qa-15.3 | yes | evidence: `tests/self/self-test-check-state-items-consistency-count.ps1` in agent-framework at 183a919. I ran it on copies. Against the e700fda script it printed "RED: wrong count not reported. exit=0" and exited 1. Against the new script it printed a GREEN line and exited 0. Both runs are recorded in item.md `## Consistency runs`.

qa-15.4 | yes | evidence: the same self-test, "criterion 4" block, and fixtures `check-state-items-consistency-count/mismatch/STATE.md` (heading `（3 項）` over 2 data rows) and `match`. The test requires exit 1 and `^COUNT-MISMATCH: .*header=3 rows=2` for the mismatch fixture. For the match fixture it requires exit 0 and no COUNT-MISMATCH. It passed in my run.

qa-15.5 | yes | evidence: the self-test "criterion 5" block and fixture `nocount/STATE.md`. That fixture's heading is `## 其他` with no `（N 項）`. The test requires exit 0 and no COUNT-MISMATCH, and it passed.

qa-15.6 | yes | evidence: the self-test "criterion 6" block and fixture `orphan/STATE.md` (heading `（1 項）` over 1 row, plus an orphan item). It asserts that `-FixOrphan` exits 0 and raises the heading to 2, that the following check is clean, and that a second `-FixOrphan` leaves the STATE.md bytes identical (SequenceEqual). It passed in my run.

qa-15.7 | yes | evidence: the self-test "criterion 7" block and fixture `fixcount`. It asserts exit 0, a `^FIXED-COUNT: ` line for each of the 2 wrong headings, and that STATE.md equals the original with only the two numbers replaced (`-cne` comparison). It passed in my run.

note | agent-framework commit 183a919 rewrote `skills/project-run/SKILL.md`, `USER-PROMPT.md` and `script/check-state-items-consistency.ps1` as whole-file diffs. The blobs changed from CRLF to LF (e700fda: CRLF; 183a919: LF; the diff stat shows 430, 843 and 424 changed lines). The real content changes are small. Contract criteria 12 and 13 limit paths, not line endings, so this does not affect any answer above. | evidence: `git -C C:/Users/rumilu/.claude/agent-framework diff --stat e700fda 183a919`

qa-15.8 | yes | evidence: item.md `## Baseline` (153 GREEN of 155; the two RED lines are `self-test-contract-review-verdict` and `self-test-single-flow-guard`) against the post-change run recorded under `## Session Log` (`SELF-TESTS: run=156 green=156 red=0`). Every baseline GREEN test is GREEN again, and `self-test-check-state-items-consistency-count.ps1` is GREEN.
qa-15.9 | yes | evidence: `git diff e700fda 183a919` in agent-framework. `skills/project-run/SKILL.md` section 11 points 1 to 3 now state `COUNT-MISMATCH: <heading> header=N rows=M`, exit non-zero, the compared tables (a table whose nearest heading above carries `(N 項)`), and that `-FixOrphan` rewrites N and prints `FIXED-COUNT:`. The `version` line goes v3.8.2 to v3.8.3. The README bullet adds COUNT-MISMATCH and `FIXED-COUNT:` without contradicting any other sentence. Point 3's "exit 0 only when..." was extended to cover the count.
qa-15.10 | yes | evidence: `git diff -U0 4657615 HEAD -- project/synology-agent-script-maintain/STATE.md`. The `## 新項目記錄方式` bullet keeps the `-FixOrphan` step and the MISPLACED sentence, and appends the `COUNT-MISMATCH: <表頭> header=N rows=M` (exit 1) and `FIXED-COUNT:` sentence. No other sentence of that section changed.
qa-15.11 | yes | evidence: `git -C sgbwt3 diff --name-only 4657615 HEAD` lists no path under `skill/auto-project-run/`. `project/synology-agent-script-maintain/items/todo-archive-item-helper-count-sync-20261022.md` exists, and `STATE.md` has its row `| 2026-10-22 | todo-archive-item-helper-count-sync-20261022 | [..](items/todo-archive-item-helper-count-sync-20261022.md) |`.
qa-15.12 | yes | evidence: `git -C agent-framework diff --name-only e700fda 183a919` (F-base and F-final from the State Tracker) lists only `skills/project-run/README.md`, `SKILL.md`, `USER-PROMPT.md`, `script/check-state-items-consistency.ps1`, and the test paths of criterion 13. The two `.basehash` files are permitted but absent from the diff.
qa-15.13 | yes | evidence: the same diff lists as test paths only `tests/self/self-test-check-state-items-consistency-count.ps1`, `tests/self/cov-project-run-bullets.txt` and files under `tests/fixtures/check-state-items-consistency-count/` (fixcount, match, mismatch, nocount, orphan).
qa-15.14 | yes | evidence: `git -C sgbwt3 diff --name-only 4657615 f17869a` (S-base and S-final from the State Tracker; HEAD 0c3a5d9 gives the same list) lists only `project/synology-agent-script-maintain/STATE.md`, the item (its old flat path, plus the folder's `item.md`, `history.md` and `execution/*`), and `items/todo-archive-item-helper-count-sync-20261022.md`, which is the one entry under `## 本次補登的待辦`. Machine COMPLETE records for b1 and b2 are in `_audit.log` lines 23 to 24.
note: e700fda stores `skills/project-run/SKILL.md` and `README.md` with CRLF, and 183a919 stores them with LF. The raw `git diff` therefore shows SKILL.md as a whole-file rewrite, but `--ignore-space-at-eol` shows only the 8 changed lines. No requirement ties to this, but the commit diff is noisy for review.

qa-16 | no | evidence: item.md `## Contract` verbatim-sentence table row 4 (`C:\Users\rumilu\AppData\Local\Temp\sgbwt3\project\synology-agent-script-maintain\items\todo-state-table-header-count-not-maintained-20261022\item.md`); the item body lists the `archive_item.py` change in the same direction as the check and `-FixOrphan` change, and row 8 quotes "範圍是一支腳本＋一個 helper＋測試" | deviation: Row 4 ("auto-project-run 的 archive_item.py 搬列時同步更新兩張表的 N") is marked 範圍外 with the reason "Plan 擇一選了方向 1，helper 不改". Direction 1, the one chosen, includes the helper. So the user's sentence is narrowed to a separate todo (`items/todo-archive-item-helper-count-sync-20261022.md`) instead of being met. Criterion 11 only checks that the helper is untouched.
qa-17 | yes | evidence: `C:\Users\rumilu\.claude\executions\_audit.log` last two lines: `2026-10-22T09:31:35Z exec-20261022-count-header-b1 COMPLETE items=1` and `2026-10-22T09:31:41Z exec-20261022-count-header-b2 COMPLETE items=1`. These match the two branches in the item's `## State Tracker`.
qa-18 | yes | evidence: item.md `## Consistency runs` and the after-change suite show `GREEN self-test-check-state-items-consistency-count.ps1` and `SELF-TESTS: run=156 green=156 red=0` (item.md lines 425 and 462). F `skills/project-run` at 183a919 has SKILL.md v3.8.3 and README bullet 9 extended with COUNT-MISMATCH; the SKILL.md section 11 sentences 1 to 3 are extended and do not contradict the rest. I ran the script from F on copies of P outside the work tree: the plain run and `-FixOrphan` both exit 0, print nothing, and leave the copy unchanged.
qa-19 | yes | evidence: `git -C C:\Users\rumilu\.claude\agent-framework diff --name-only e700fda 183a919` lists only paths allowed by criteria 12 and 13: script, SKILL.md, README.md, USER-PROMPT.md, the new self-test, `cov-project-run-bullets.txt` and the count fixtures. `git -C C:\Users\rumilu\AppData\Local\Temp\sgbwt3 diff --name-only 4657615 HEAD` lists only P/STATE.md, this item's folder and `todo-archive-item-helper-count-sync-20261022.md` (plus the old flat item path, now converted to folder form). It lists nothing under `skill/auto-project-run/`.
note: SKILL.md, USER-PROMPT.md and `check-state-items-consistency.ps1` show whole-file diffs between e700fda and 183a919 because their line endings changed from CRLF to LF. With `--ignore-space-at-eol` the diffs are 8, 0 and 70 lines. This is tied to no requirement.
qa-20 | yes | evidence: `P/STATE.md` at f17869a has the item row linking `items/todo-state-table-header-count-not-maintained-20261022/item.md`, which exists in folder form with the `todo-` prefix and `status: todo`. There is also a row for `todo-archive-item-helper-count-sync-20261022`. The headings read 待辦索引表（92 項）and 已完成索引表（132 項）, and my run of the consistency script on a copy of P exits 0 with no `COUNT-MISMATCH`.
```

GATE qa FAIL (round 1: one no, question 16).

To-do lines for the no (SKILL.md section 16):

- qa-16: user sentence 4 (`auto-project-run 的 archive_item.py 搬列時同步更新兩張表的 N`) is marked out of scope while the user's own words list the helper in this task's scope (verbatim row 8: 「一支腳本＋一個 helper＋測試」). Owning branch: none of b1 and b2 (Contract level, verbatim-sentence table row 4). Handling: see the Session Log entry after this round.
- The two `note` lines (whole-file CRLF to LF diffs of the backend publish) are filed as `items/todo-sgb-publish-lf-normalizes-crlf-files-20261022.md`; notes do not change the verdict.

- 2026-10-22 (after gate-qa round 1 qa-16 no): user answered 做錯了就重新把它做好; Contract amended (criteria 11, 14, 15, 16), review PASS (round 1 of the amended Contract, twice: criterion 14 was widened to list the queue task directory). Queue task `ap-sync-heading-counts` collected (status PASS, own check.sh exit 0 here), function inserted into `archive_item.py`, two new unit tests RED against S-base (failures=2) and GREEN after (10 tests OK), auto-project-run SKILL (v0.1.2), README and USER-PROMPT updated. Machine COMPLETE record:
  2026-10-22T10:27:54Z	exec-20261022-count-header-b3	COMPLETE	items=1	user_prompt_hash=9a291d22
- Contract check after the amendment: `GREEN: Contract is ready (16 acceptance criteria, 10 correspondence rows)`
- Scope association check for the S paths (auto-project-run): command `powershell -NoProfile -File skills/project-run/script/check-references.ps1 -RepoRoot C:/Users/rumilu/AppData/Local/Temp/sgbwt3 -Paths skill/auto-project-run/script/archive_item.py,skill/auto-project-run/SKILL.md,skill/auto-project-run/README.md,skill/auto-project-run/tests/archive_item_test.py`; 58 lines, all of them files that name a `README.md`/`SKILL.md` basename or the skill's own files (updated in this run); no other file references `archive_item.py` or the skill by path, and `commands/auto-project-run.md` only names `README.md` in general. Full output: `execution/check-references-s.txt`.

## Contract review log

Dispatch issued for round 1. Contract sha256: d1d0fd3e56693045b87f9f8968035282a7eac934661999a52f8248ef822de9d5

### Contract review round 1

```text
contract-review-1 | yes | evidence: item.md verbatim-sentence table (rows 1-10) mapped to criteria 1-14, with rows 4, 5 and 8 marked out of scope with reasons (Plan choice section; helper gap filed as a todo, covered by criterion 11) | deviation:
contract-review-2 | no | evidence: item.md "Acceptance criteria" 1-14; item.md has no `## Baseline` or `## Consistency runs` heading; CONTRACT-PLAN-EXECUTE-QA-SPEC.md was not found under C:\Users\rumilu\.claude, so it was not checked | deviation: criterion 8 compares against "the record under this item's `## Baseline` heading", but no such heading or stored full-text record exists in the item, so there is no pinned baseline to judge against. Criterion 2 makes the reviewer count table rows in `P/STATE.md` by hand, with no script exit code or stored per-item output pinned to it.
contract-review-3 | yes | evidence: item.md criteria 9, 10 and 12-14 (SKILL.md section 11 and README.md of project-run, the `P/STATE.md` section `## 新項目記錄方式`, and the git diff commands with the hashes on the State Tracker lines) | deviation:
```

Verdict: CONTINUE (round 1, no on question 2)

Dispatch issued for round 2. Contract sha256: 7d0c04590cdc93dcaab78f77cc4ddf9f2a58d7a1fa83639575795ac8a710fc20

### Contract review round 2

```text
contract-review-1 | yes | evidence: item.md verbatim-sentence table (rows 1-10) maps each sentence to criteria 1-14. Rows 4, 5 and 8 are marked out of scope with reasons (Plan choice section; the helper gap is filed as a todo and checked by criterion 11) | deviation:
contract-review-2 | yes | evidence: item.md criteria 1-14. Criteria 1-8 are decided by script exit codes or test results, and the heading `## Consistency runs` and `## Baseline` that criteria 1, 2 and 8 store output under now exist in the item. Criteria 11-14 are decided by git diff path lists with fixed hashes from the State Tracker. No criterion makes the reviewer read a count from output. SPEC is project-run SKILL.md section 15 points 2 and 7 (no separate CONTRACT-PLAN-EXECUTE-QA-SPEC.md file was found under C:\Users\rumilu\.claude) | deviation:
contract-review-3 | yes | evidence: item.md criteria 9 and 10 (project-run SKILL.md section 11 and README.md, `P/STATE.md` section `## 新項目記錄方式`) name where to look. Criterion 9 says what counts as yes: the named statements are present, the version is raised one patch step, and no existing sentence is contradicted. Criterion 10 says what counts as yes: the `-FixOrphan` step is kept and the heading-count check is added, with no other sentence changing meaning | deviation:
```

Verdict: PASS (round 2, all three questions yes)

Dispatch issued for round 1. Contract sha256: 223cd324227bdc7b3c2e44181155acba9e25c9783bc9225f291cae51f31c4a6c

Dispatch issued for the amendment of criterion 13 (adds `cov-project-run-bullets.txt`). Contract sha256: 223cd324227bdc7b3c2e44181155acba9e25c9783bc9225f291cae51f31c4a6c

### Contract review round 3 (amendment)

```text
contract-review-1 | yes | evidence: item.md verbatim-sentence table (rows 1-10) maps each sentence to criteria 1-14; rows 4, 5 and 8 out of scope with reasons | deviation:
contract-review-2 | yes | evidence: item.md criteria 1-14; criteria 1-8 decided by script exit codes or test results, 11-14 by git diff path lists with fixed hashes; no criterion makes the reviewer read a count from output | deviation:
contract-review-3 | yes | evidence: item.md criteria 9 and 10 name where to look and what counts as yes | deviation:
```

Verdict: PASS (round 3, all three questions yes)

Dispatch issued for the amendment of criterion 2 (holds at the final check; the post-closeout run moves to the Post-closeout verification line). Contract sha256: 01dfdf5f991e686b89fec8351a3db65ec7443632b055d136e4f78649ee6b9f4c

### Contract review round 4 (amendment)

```text
contract-review-1 | yes | evidence: item.md verbatim-sentence table rows 1-10 mapped to criteria 1-14 | deviation:
contract-review-2 | no | evidence: item.md `## Baseline` and `## Consistency runs` each appear twice, with a spliced second Contract tail | deviation: criteria 1, 2 and 8 point to a heading that appears twice; which stored full text is meant is ambiguous
contract-review-3 | yes | evidence: item.md criteria 9 and 10 | deviation:
```

Verdict: CONTINUE (round 4, no on question 2). Cause: the recording script matched the text `## State Tracker` quoted inside criterion 12 and spliced a duplicate Contract tail and duplicate placeholder headings into item.md; the duplicate lines were removed and `check-contract-ready.ps1` is GREEN again.

### Contract review round 5 (amendment)

```text
contract-review-1 | yes | evidence: item.md verbatim-sentence table rows 1-10 mapped to criteria 1-14; rows 4, 5 and 8 out of scope with reasons | deviation:
contract-review-2 | yes | evidence: item.md criteria 1-3 and 8 decided by script exit codes or test results, 11-14 by git diff path lists with hashes on the State Tracker lines; closeout and publish steps sit under Post-closeout verification | deviation:
contract-review-3 | yes | evidence: item.md criteria 4-7, 9 and 10 | deviation:
```

Verdict: PASS (round 5, all three questions yes)

Dispatch issued for round 1. Contract sha256: 368b930fb1c786ecbdfd6c12ccf5f457db554724fe30b905dbbe37873ce663d4

### Contract review round 1

```text
contract-review-1 | yes | evidence: item.md `## Contract` verbatim-sentence table, rows 1-10 mapped to criteria 1-16; rows 5 and 8 are marked out of scope with reasons, and row 4 maps to criteria 11, 15 and 16 | deviation:
contract-review-2 | yes | evidence: item.md criteria 1-8 and 15 are decided by script exit codes or self-test GREEN results, with the output stored under `## Consistency runs` or `## Baseline`. Criteria 11-14 are decided by byte-identity or git path-list diffs, with hashes from the `## State Tracker` lines. No criterion has the reviewer read a count from output | deviation:
contract-review-3 | yes | evidence: item.md criteria 9, 10, 11 and 16 name where to look (`SKILL.md` section 11, `P/STATE.md` `## 新項目記錄方式`, `archive_item.py` `main`, `SKILL.md`/`README.md` of auto-project-run) and what counts as yes (the named statements present, the version raised one patch step, no existing sentence contradicted, `main` calls the function) | deviation:
```

Verdict: PASS (round 1, all three questions yes)

Dispatch issued for round 1. Contract sha256: e7b5a6dec6796f47dd452683ce193d1036c7c0b7f5df382f743f565d669b59cc

Dispatch issued for round 1. Contract sha256: 7324f48f53c2d4477bc705babb1377b3b27b51c0e2895d3105d3163e3caafcbc

### Contract review round 1

```text
contract-review-1 | yes | evidence: item.md `## Contract` verbatim-sentence table, rows 1-10 map to criteria 1-16. Rows 5 and 8 are marked out of scope with reasons, and row 4 maps to criteria 11, 15 and 16. | deviation:
contract-review-2 | yes | evidence: item.md criteria 1-3, 8 and 15 are decided by script exit codes or self-test GREEN results, with output stored under `## Consistency runs` and `## Baseline`. Criteria 4-7 are decided by the new self-test's result (criterion 3). Criteria 11-14 are decided by byte-identity or git path-list diffs, using hashes from the `## State Tracker` lines. Criteria 9, 10 and 16 are judgment criteria and are answered under question 3. No criterion makes the reviewer read a count from output. | deviation:
contract-review-3 | yes | evidence: item.md criteria 9, 10, 11 and 16 each name where to look (project-run `SKILL.md` section 11 and `README.md`; `P/STATE.md` `## 新項目記錄方式`; `archive_item.py` `main`; auto-project-run `SKILL.md` and `README.md`). Each says what counts as yes: the named statements are present, the `version` line is raised one patch step, no existing sentence is contradicted, and `main` calls the function. | deviation:
```

Verdict: PASS (round 1, all three questions yes)


### Final check round 2 (gate-qa, 3 fresh read-only agents, answers verbatim)

```text
qa-15.1 | yes | evidence: item.md `## Consistency runs` Run 1 holds the command, exit 0 and "(no output)". I re-ran `check-state-items-consistency.ps1 -ProjectPath` from F (HEAD 183a919) on a temp copy of P (`/tmp/qa15uKZo/P`): exit 0, no output, no COUNT-MISMATCH. The headings in P/STATE.md read 待辦索引表（92 項）at line 158 and 已完成索引表（132 項）at line 21. | deviation:
qa-15.2 | yes | evidence: item.md `## Consistency runs` Run 2 stores the command and an empty output with exit 0. I re-ran with `-FixOrphan` on a temp copy of P: exit 0, no COUNT-MISMATCH, FIXED-COUNT or FIXED line, and `diff -r` between the copy and P showed no difference. | deviation:
qa-15.3 | yes | evidence: `F/skills/project-run/tests/self/self-test-check-state-items-consistency-count.ps1` exists at 183a919. Run against the current script it prints "GREEN: wrong heading count reported as COUNT-MISMATCH; ..." and exits 0. I extracted the 183a919 tree to a temp directory and replaced the script with `git show e700fda:skills/project-run/script/check-state-items-consistency.ps1`. The same test then printed "RED: wrong count not reported. exit=0" and exited 1. Both runs are recorded in item.md `## Consistency runs`. | deviation:
qa-15.4 | yes | evidence: the self-test criterion 4 block, `self-test-check-state-items-consistency-count.ps1` lines 24-31. It copies fixture `mismatch` and requires exit 1 with `^COUNT-MISMATCH: .*header=3 rows=2`. It copies fixture `match` and requires exit 0 and no COUNT-MISMATCH. The test passed in my run. | deviation:
qa-15.5 | yes | evidence: the same file, criterion 5 block, lines 33-36. Fixture `nocount` has no `（N 項）` heading, and the test requires exit 0 and no COUNT-MISMATCH. It passed in my run. | deviation:
qa-15.6 | yes | evidence: the same file, criterion 6 block, lines 38-49. On fixture `orphan`, `-FixOrphan` must exit 0 and the heading must become `（2 項）`. A following plain check must be clean. A second `-FixOrphan` must leave STATE.md byte-identical (`SequenceEqual` on the read bytes). It passed in my run. | deviation:
qa-15.7 | yes | evidence: the same file, criterion 7 block, lines 51-60. On fixture `fixcount`, `-FixOrphan` must exit 0 and print `^FIXED-COUNT: ` once per wrong heading (2 lines). The resulting STATE.md must equal the original with only the two heading numbers replaced (case-sensitive `-cne`). It passed in my run. | deviation:
qa-15.8 | yes | evidence: I ran `execute-item/script/run-self-tests.ps1 -AssetPath F/skills/project-run` on F at 183a919. It ended with `SELF-TESTS: run=156 green=156 red=0`. The 153 `GREEN` lines under item.md `## Baseline` (lines 84-238, stored output taken before the first branch) were compared to the new run with `comm -23`, and no baseline GREEN test is missing. `GREEN self-test-check-state-items-consistency-count.ps1` is in the new run. | deviation:

note: the temp work copies are under `/tmp/qa15uKZo` (inside `C:\Users\rumilu\AppData\Local\Temp`, the permitted temp area). The F clone was clean before and after the suite run (`git status --short` empty).
note: S HEAD is 7126586, later than S-final d22be14. The only differences are `execution/check-references-s.txt` and 4 changed lines in item.md. I took the criterion 1 and 2 copies of P from the working tree, whose P/STATE.md is unchanged from final.
qa-15.9 | yes | evidence: `git -C F diff e700fda 183a919 -- skills/project-run/SKILL.md README.md`. Section 11 point 1 says `-FixOrphan` rewrites N and prints `FIXED-COUNT: &lt;heading&gt; header=N -&gt; M`. Point 2 says `COUNT-MISMATCH: &lt;heading&gt; header=N rows=M` and names the compared tables (every table whose nearest heading carries `(N 項)`). Point 3 says it exits non-zero and exit 0 requires "no heading count is a COUNT-MISMATCH". SKILL.md:3 goes from v3.8.2 to v3.8.3. README.md:17 is extended. I grepped the other SKILL.md and README.md sentences and found none contradicted (SKILL.md:104 and the README `Contract` bullet are unaffected). | deviation:

qa-15.10 | yes | evidence: `git diff -U0 4657615 d22be14 -- project/synology-agent-script-maintain/STATE.md`. The `## 新項目記錄方式` bullet (line 273) keeps the `-FixOrphan` step and the `MISPLACED` sentence. It appends the `COUNT-MISMATCH: &lt;表頭&gt; header=N rows=M` (exit 1) sentence and the `FIXED-COUNT:` rewrite sentence. No other sentence of that section changed. | deviation:

qa-15.11 | yes | evidence: `git show d22be14:skill/auto-project-run/script/archive_item.py` has exactly one top-level `def sync_heading_counts`. I compared it byte for byte with `delegate/ap-sync-heading-counts/out/sync_heading_counts.py`: the function text from `def` onward is identical, and `import re` is already at line 4 of the file. `main` has `text = sync_heading_counts(text)` after `append_done_row` and before the write. `git diff 4657615 d22be14` of that file removes 0 lines (grep count 0). I re-ran the task's `check.sh` on this machine and it exits 0. The item `## 本地佇列` records task id, status PASS and the check output. | deviation:

qa-15.12 | yes | evidence: `git -C F diff --name-only e700fda 183a919` lists only `README.md`, `SKILL.md`, `USER-PROMPT.md` and `script/check-state-items-consistency.ps1` under `skills/project-run/`. The rest are the count self-test, `tests/self/cov-project-run-bullets.txt` and files under `tests/fixtures/check-state-items-consistency-count/`. All are in the allowed set. | deviation:

qa-15.13 | yes | evidence: the same diff has only three kinds of test paths: `tests/self/self-test-check-state-items-consistency-count.ps1`, `tests/self/cov-project-run-bullets.txt` and `tests/fixtures/check-state-items-consistency-count/{fixcount,match,mismatch,nocount,orphan}/...`. | deviation:

qa-15.14 | yes | evidence: `git diff --name-only 4657615 d22be14`. The paths are `P/STATE.md`; the item (the flat `items/todo-state-table-...md` removal and the folder's `item.md`, `history.md` and `execution/*`); `P/items/todo-sgb-publish-lf-normalizes-crlf-files-20261022.md` (listed under `## 本次補登的待辦`); and `P/delegate/ap-sync-heading-counts/{check.sh,input/example.txt,task.md}` with no `out/`. Under `skill/auto-project-run/` only `README.md`, `SKILL.md`, `USER-PROMPT.md`, `script/archive_item.py` and `tests/archive_item_test.py` appear. `out/` is untracked. | deviation:

qa-15.15 | yes | evidence: I extracted `archive_item_test.py` and `archive_item.py` at d22be14 into a temp directory. `python3 -I tests/archive_item_test.py` printed `Ran 10 tests ... OK`. Running the same test file against `archive_item.py` at 4657615 printed `FAIL: test_heading_counts_follow_rows`, `FAIL: test_wrong_heading_counts_are_corrected` and `FAILED (failures=2)`. The new test at `archive_item_test.py:106` and `:114` builds a fixture with two tables under `(N 項)` headings and asserts both headings equal their row counts. Both runs are recorded in item.md `## Consistency runs`. | deviation:

qa-15.16 | no | evidence: `skill/auto-project-run/SKILL.md:33` ("The six functions were produced by local or free models ...") and `skill/auto-project-run/README.md:8` ("一次呼叫完成四件事"). The version is raised to v0.1.2, SKILL.md:25 and README.md:9 state that the helper rewrites the heading counts, and README.md:13 was updated to "7 個函式". | deviation: "none of their other sentences is contradicted". SKILL.md:33 still says "six functions" although the file now has seven (`sync_heading_counts` added). The same SKILL.md Provenance bullet was not updated, while the README's equivalent bullet was. README.md:8 still says the single call does four things, and the new count rewrite is a fifth effect (a minor mismatch).

note: `delegate/ap-sync-heading-counts/out/` is untracked and I did not change it. I ran its `check.sh` there, and `git status` still shows only that untracked `out/`.
qa-16 | yes | evidence: item.md `## Contract` correspondence table (rows 1-10) and the superseded v1 table in history.md. Row 4 (archive_item.py sentence) now points to criteria 11, 15, 16, so the helper is no longer narrowed. Rows 5 and 8 are marked out of scope with reasons. A copy of item.md run through `check-contract-ready.ps1 -ItemPath` printed `GREEN: Contract is ready (16 acceptance criteria, 10 correspondence rows)`. This matches the line recorded in the item Session Log. | deviation:
qa-17 | yes | evidence: `C:\Users\rumilu\.claude\executions\_audit.log` tail has `2026-10-22T09:31:35Z exec-20261022-count-header-b1 COMPLETE`, `...09:31:41Z ...-b2 COMPLETE` and `...10:27:54Z ...-b3 COMPLETE`. These are the three branches in the item's State Tracker table (b1, b2, b3). | deviation:
qa-18 | yes | evidence: three changed skills (project-run, the `tests/self` suite, auto-project-run). The project-run item records `SELF-TESTS: run=156 green=156 red=0`, with the new count test GREEN. The baseline's 2 RED tests are not RED in this run (items 230 and 234 in the baseline, GREEN at lines 501 and 505 of the after-change run). item.md `## Consistency runs` records RED against e700fda and GREEN against the new script, and `check-references` output is in `execution/check-references.txt`. I ran `archive_item_test.py` from a `git archive d22be14` copy: `Ran 10 tests ... OK`. The item records 2 failures against the S-base script (`FAILED (failures=2)`). The auto-project-run SKILL.md goes v0.1.1 to v0.1.2 and its README is extended, with no sentence contradicted in the diff. I did not rerun project-run's full `tests/self` suite, as the answer rules require. | deviation:
qa-19 | yes | evidence: `git -C C:\Users\rumilu\.claude\agent-framework diff --name-only e700fda 183a919` lists 22 paths. All of them are the script, SKILL.md, README.md, USER-PROMPT.md, the new self-test, `cov-project-run-bullets.txt` and fixtures under `check-state-items-consistency-count/`, so they sit inside criteria 12 and 13. `git -C sgbwt3 diff --name-only 4657615 d22be14` lists STATE.md, this item's folder, `todo-sgb-publish-lf-normalizes-crlf-files-20261022.md`, `delegate/ap-sync-heading-counts/` (check.sh, input, task.md; `out/` is untracked), and under `skill/auto-project-run/` only README, SKILL, USER-PROMPT, `script/archive_item.py` and `tests/archive_item_test.py`. That matches criterion 14. The diff of `archive_item.py` has 34 added lines and no removed ones, and the new function text is byte-identical to `out/sync_heading_counts.py` (`f in a` True, count 1). `main` calls it at line 179. | deviation:
qa-20 | yes | evidence: `P/STATE.md` line 252 sits in `## 待辦索引表（92 項）` (starts line 158) and links `items/todo-state-table-header-count-not-maintained-20261022/item.md`. That file exists and the prefix is `todo-`, which matches the pending table. `todo-archive-item-helper-count-sync` has no row and no file, because it was removed in commit 1b68c87, so nothing is stale. `check-state-items-consistency.ps1 -ProjectPath` on a copy of P printed nothing and exited 0, with no `COUNT-MISMATCH`. | deviation:
note: agent-framework commit 183a919 rewrote `SKILL.md`, `USER-PROMPT.md` and `check-state-items-consistency.ps1` as whole-file diffs because the line endings went from CRLF to LF. This is already filed as `todo-sgb-publish-lf-normalizes-crlf-files-20261022`. It ties to no requirement.
```

GATE qa FAIL (round 2: one no, question qa-15.16).

To-do line for the no:

- qa-15.16: auto-project-run `SKILL.md` Provenance bullet still said "six functions" and `README.md` bullet 2 still said "four things" after the helper gained the count rewrite. Owning branch: b3. Fixed in the next commit (seven functions, five things); round 3 follows.
- The CRLF note is already filed as `items/todo-sgb-publish-lf-normalizes-crlf-files-20261022.md`.

### Handoff record (non-convergence stop, SKILL section 16)

STOP: non-convergence rule (a): round 2 has one "no" (qa-15.16), not lower than round 1's one "no" (qa-16); rule (d) also holds (the two questions do not overlap and neither is a missing-record "no"). No round 3 is run by this session.

- Round 1: qa-16 no (user's sentence about archive_item.py had been scoped out). Cause: the Plan choice narrowed the user's words. Fix: user answered 做錯了就重新把它做好; Contract amended, helper regenerated through the `/local-item` queue (b3).
- Round 2: qa-15.16 no. Cause: when b3 added the seventh function, `auto-project-run/SKILL.md:33` still said "six functions" and `README.md:8` "four things"; my association check of the S paths did not reread those two sentences. Fix is already committed (S 4ebc6ca: seven functions, five things); `check-gate-ready.ps1` prints INVENTORY OK on it. All other 20 questions were yes in round 2.
- Approaches that did not work: reading only the sentences about the new behavior; the doc-contradiction check must reread every sentence that counts or lists the helper's functions and effects.
- Suggested next step (takeover): a new session reruns the whole final check (`/gate-qa`, fresh agents) on S-final 4ebc6ca; if all yes, closeout (SKILL section 9), publish S and F-record, `/gate-maintain` and `/asset-set` on project-run.
- To-do line: qa-15.16 | SKILL/README count sentences contradicted | owning branch b3 | fixed in 4ebc6ca, awaiting a fresh round.
- Publish incident (2026-10-22): `publish.ps1` used the local `origin/master` (939a8b6, a stale view of the two-hop mirror) as base and pushed 0ed7dab, which deleted or reverted peers' files. Detected by `verify-published` (MAIN TREE LAGS UPSTREAM) and the upload-guard refusal. Repaired by merging the true upstream tip into the branch and publishing against it (1e349ad, then eb1b3e3); upstream tree now equals the branch tree except EOL and file mode. Mechanism gap filed as `items/todo-sgb-publish-stale-head-deletes-peer-files-20261022.md`.
- Takeover caveat: `git diff S-base S-final` now includes upstream merge content (48d7e17, 3b74650 merged origin/master), so criterion 14 must be checked against the merge-base or the first-parent chain, not the raw S-base diff.

### Round 3 pre-check records (2026-10-23, takeover; S-final 4ebc6ca, merge-base of S-base and S-final is S-base 4657615 so criterion 14's plain diff to 4ebc6ca holds)

- Scope association check for every changed S path (command `powershell -NoProfile -File skills/project-run/script/check-references.ps1 -RepoRoot C:/Users/rumilu/AppData/Local/Temp/sgbwt3 -Paths <git diff --name-only 4657615 4ebc6ca, without the removed flat item file>`; exit 0; full output `execution/check-references-r3.txt`).
- Self-tests of the changed skill auto-project-run: command `powershell -NoProfile -File skills/execute-item/script/run-self-tests.ps1 -AssetPath skill/auto-project-run`, run from S; full output `execution/self-tests-auto-project-run-r3.txt`; last line `SELF-TESTS: run=2 green=2 red=0`.

### Round 3 inventory records, literal form (2026-10-23)

Command: `powershell -NoProfile -File skills/project-run/script/check-references.ps1 -RepoRoot C:/Users/rumilu/AppData/Local/Temp/sgbwt3 -Paths project/synology-agent-script-maintain/STATE.md,project/synology-agent-script-maintain/delegate/ap-sync-heading-counts/check.sh,project/synology-agent-script-maintain/delegate/ap-sync-heading-counts/input/example.txt,project/synology-agent-script-maintain/delegate/ap-sync-heading-counts/task.md,project/synology-agent-script-maintain/items/todo-sgb-publish-lf-normalizes-crlf-files-20261022.md,project/synology-agent-script-maintain/items/todo-state-table-header-count-not-maintained-20261022/execution/.gitkeep,project/synology-agent-script-maintain/items/todo-state-table-header-count-not-maintained-20261022/execution/check-references-s.txt,project/synology-agent-script-maintain/items/todo-state-table-header-count-not-maintained-20261022/execution/check-references.txt,project/synology-agent-script-maintain/items/todo-state-table-header-count-not-maintained-20261022/execution/exec-20261022-count-header-b1.context.json,project/synology-agent-script-maintain/items/todo-state-table-header-count-not-maintained-20261022/execution/exec-20261022-count-header-b1.verify-green.txt,project/synology-agent-script-maintain/items/todo-state-table-header-count-not-maintained-20261022/execution/exec-20261022-count-header-b1.verify-red.txt,project/synology-agent-script-maintain/items/todo-state-table-header-count-not-maintained-20261022/execution/exec-20261022-count-header-b2.context.json,project/synology-agent-script-maintain/items/todo-state-table-header-count-not-maintained-20261022/execution/exec-20261022-count-header-b2.verify-green.txt,project/synology-agent-script-maintain/items/todo-state-table-header-count-not-maintained-20261022/execution/exec-20261022-count-header-b2.verify-red.txt,project/synology-agent-script-maintain/items/todo-state-table-header-count-not-maintained-20261022/execution/exec-20261022-count-header-b3.context.json,project/synology-agent-script-maintain/items/todo-state-table-header-count-not-maintained-20261022/execution/exec-20261022-count-header-b3.verify-green.txt,project/synology-agent-script-maintain/items/todo-state-table-header-count-not-maintained-20261022/execution/exec-20261022-count-header-b3.verify-red.txt,project/synology-agent-script-maintain/items/todo-state-table-header-count-not-maintained-20261022/history.md,project/synology-agent-script-maintain/items/todo-state-table-header-count-not-maintained-20261022/item.md,skill/auto-project-run/README.md,skill/auto-project-run/SKILL.md,skill/auto-project-run/USER-PROMPT.md,skill/auto-project-run/script/archive_item.py,skill/auto-project-run/tests/archive_item_test.py` (exit 0; the changed flat item file is removed by the folder conversion, so it is not a -Paths entry; full output in `execution/check-references-r3.txt`).

Command: `powershell -NoProfile -File skills/execute-item/script/run-self-tests.ps1 -AssetPath skill/auto-project-run` full output:

```
GREEN self-test-no-ask-allow-violation.ps1
GREEN self-test-spec-change-asked-one-by-one.ps1
SELF-TESTS: run=2 green=2 red=0
```

Removed path (folder conversion, section 12): `check-references.ps1 -Paths project/synology-agent-script-maintain/items/todo-state-table-header-count-not-maintained-20261022.md` cannot run (the path no longer exists and the script fails closed); its references were searched through the folder's `item.md` in the command above. searched, result: no association (the remaining hits only name `README.md`/`SKILL.md` in general).

### Gate qa round 3 (2026-10-23, takeover; four fresh read-only agents, groups 15.1-5 / 15.6-10 / 15.11-16 / 16-20; answer lines verbatim)

```
qa-15.1 | yes | evidence: Runtime. I ran `check-state-items-consistency.ps1 -ProjectPath` from F 183a919 on P taken from S-final 4ebc6ca. It exited 0 and printed nothing. P/STATE.md has `已完成索引表（132 項）` at line 21 and `待辦索引表（92 項）` at line 158. item.md `## Consistency runs` Run 1 stores the command, exit 0 and "(no output)".
qa-15.2 | yes | evidence: Runtime. I ran the same script with `-FixOrphan` on a copy of P at 4ebc6ca. It exited 0 with no output, so there was no COUNT-MISMATCH, FIXED-COUNT or FIXED line. `diff -r` showed the copy identical to P. item.md `## Consistency runs` Run 2 stores the command, exit 0 and empty output.
qa-15.3 | yes | evidence: Runtime. Test file exists at 183a919; the test printed `GREEN: wrong heading count reported as COUNT-MISMATCH; ...` and exited 0 on the new script; against the e700fda script it printed `RED: wrong count not reported. exit=0` and exited 1. Both runs are recorded in item.md `## Consistency runs`.
qa-15.4 | yes | evidence: Static and runtime. The `mismatch` fixture (`（3 項）` over 2 data rows) must give exit 1 and match `^COUNT-MISMATCH: .*header=3 rows=2`; the `match` fixture must give exit 0 and no COUNT-MISMATCH. The test ran GREEN and copies fixtures to a temp dir first.
qa-15.5 | yes | evidence: Static and runtime. The `nocount` fixture has the heading `## 其他` and 2 data rows; the test requires exit 0 and no COUNT-MISMATCH and ran GREEN.
qa-15.6 | yes | evidence: self-test "criterion 6" block at F 183a919, run on a git-archive copy: GREEN, exit 0. The `orphan` fixture has heading `（1 項）` over 1 row plus an orphan item file; -FixOrphan exits 0, heading becomes `（2 項）`, a plain check is clean, a second -FixOrphan leaves STATE.md bytes identical.
qa-15.7 | yes | evidence: self-test "criterion 7" block, `fixcount` fixture: -FixOrphan exits 0, prints exactly 2 lines starting `FIXED-COUNT: `, and the resulting STATE.md equals the original with only the two heading numbers replaced.
qa-15.8 | yes | evidence: item.md `## Baseline` lines 85-241 hold 153 GREEN lines; the after-change full output in `## Session Log` lines 355-511 ends `SELF-TESTS: run=156 green=156 red=0`; `comm -23 baseline after` printed nothing and the after set contains `GREEN self-test-check-state-items-consistency-count.ps1`. Spot-check of cov-project-run-9, self-test-check-state-items-consistency-fixorphan and self-test-skill-md-documents-consistency-check: GREEN.
qa-15.9 | yes | evidence: `git diff --ignore-space-at-eol e700fda 183a919 -- skills/project-run/SKILL.md README.md`: section 11 states COUNT-MISMATCH line and exit 1, the compared tables, and -FixOrphan rewriting N with FIXED-COUNT; SKILL.md:3 v3.8.2 to v3.8.3; script lines 203, 232, 236; README.md:17 extended; no contradiction found.
qa-15.10 | yes | evidence: `git diff -U0 4657615 4ebc6ca -- P/STATE.md` has 3 hunks; the only change inside `## 新項目記錄方式` is the -FixOrphan bullet at line 273, which keeps the step and appends the COUNT-MISMATCH / FIXED-COUNT sentence; lines 265-272 and 274-275 unchanged.
qa-15.11 | yes | evidence: `git archive 4ebc6ca`: one top-level `def sync_heading_counts` at archive_item.py:123, byte-identical to `out/sync_heading_counts.py` (found once, pure ASCII); `main` line 179 `text = sync_heading_counts(text)` after append_done_row and before the write; `git diff 4657615 4ebc6ca` for the file shows only added lines. Task id, status PASS and check.sh result are in item.md `## 本地佇列`.
qa-15.12 | yes | evidence: `git -C agent-framework diff --name-only e700fda 183a919` lists README.md, SKILL.md, USER-PROMPT.md and the script under `skills/project-run/`; the other 18 paths are the count self-test, cov-project-run-bullets.txt and the count fixtures; all in the allowed set.
qa-15.13 | yes | evidence: the same diff has the three allowed kinds of test path (the count self-test, `tests/self/cov-project-run-bullets.txt`, and fixtures fixcount, match, mismatch, nocount, orphan under `tests/fixtures/check-state-items-consistency-count/`).
qa-15.14 | yes | evidence: `git -C sgbwt3 diff --name-only 4657615 4ebc6ca`, merge-base 4657615: P/STATE.md; the item's flat file removal plus its folder; the lf-normalizes todo; `P/delegate/ap-sync-heading-counts/{check.sh,input/example.txt,task.md}` with no out/; under `skill/auto-project-run/` only README.md, SKILL.md, USER-PROMPT.md, script/archive_item.py, tests/archive_item_test.py.
qa-15.15 | yes | evidence: `python3 -I tests/archive_item_test.py` on a git-archive 4ebc6ca copy: `Ran 10 tests ... OK`; against the S-base script: `FAIL: test_heading_counts_follow_rows`, `FAIL: test_wrong_heading_counts_are_corrected`, `FAILED (failures=2)`; archive_item_test.py:106-120 asserts `## done (2 項)` and `## pending (2 項)`. Both runs are recorded in item.md `## Consistency runs`.
qa-15.16 | yes | evidence: reread every sentence of auto-project-run SKILL.md and README.md at 4ebc6ca: SKILL.md:4 v0.1.2; SKILL.md:25 lists the count rewrite; SKILL.md:33 "The seven functions"; README.md:8 "五件事" (five effects counted); README.md:9 states the count sync; README.md:13 lists 7 functions matching the 7 top-level defs; README.md:14 names the count tests; SKILL.md:27 and README.md:11 still match main. No sentence is contradicted.
qa-16 | yes | evidence: the item.md verbatim-sentence table (rows 1-10) maps every user sentence to criteria or an out-of-scope mark; row 4 maps to criteria 11, 15, 16; rows 5 and 8 out of scope with reasons; `check-contract-ready.ps1` on a copy: `GREEN: Contract is ready (16 acceptance criteria, 10 correspondence rows)`.
qa-17 | yes | evidence: `C:/Users/rumilu/.claude/executions/_audit.log` lines 23-25 hold exec-20261022-count-header-b1, -b2, -b3 COMPLETE, the three branches of the State Tracker; the b3 record is also in the Session Log.
qa-18 | yes | evidence: project-run after-change run ends `SELF-TESTS: run=156 green=156 red=0` with the new count test GREEN, baseline GREENs still GREEN; auto-project-run `execution/self-tests-auto-project-run-r3.txt` `SELF-TESTS: run=2 green=2 red=0`, archive_item_test.py `Ran 10 tests OK`; auto-project-run SKILL.md v0.1.2 says "seven functions", README "五件事" and "7 個函式"; no sentence left contradicted.
qa-19 | yes | evidence: F diff e700fda..183a919 lists 22 paths, all allowed by criteria 12 and 13; S diff 4657615..4ebc6ca (merge-base equals S-base) matches criterion 14.
qa-20 | yes | evidence: `git show 4ebc6ca:P/STATE.md` line 252 under `## 待辦索引表（92 項）` links the item folder's item.md (todo- prefix, status todo); the lf-normalizes todo row at line 253 exists with its file; `check-state-items-consistency.ps1` on S-final P and on S HEAD exits 0 with no output.
note: auto-project-run SKILL.md:3 (`description`) still lists the helper's effects as "STATE.md rows, move to archive/, link rewrite" without the count rewrite; a summary, not a count or exhaustive list, nothing contradicted; tied to no requirement.
note: auto-project-run SKILL.md:25 writes the heading as literal text instead of the character; consistent with the file's pure-ASCII rule; tied to no requirement.
note: STATE.md `## 新項目記錄方式` trailing clause "所以搬列、補列後不必手改表頭計數" holds for moving a row only through archive_item.py (criterion 11) or the check catching it; tied to no criterion.
note: `todo-sgb-publish-stale-head-deletes-peer-files-20261022` is listed under `## 本次補登的待辦` but has no file and no STATE row at S-final 4ebc6ca; added later (2460484, 90c923c), exists at S HEAD.
note: project-run's full self suite was not rerun by the reviewers, as instructed; qa-18 reads the recorded output.
```

GATE qa PASS (round 3: all 21 questions yes).

### Closeout (2026-10-23)
- Item folder moved `items/todo-...` -> `archive/done-state-table-header-count-not-maintained-20261022/`, status `done`.
- STATE.md: pending row removed, completed row added at the top of 已完成索引表; `check-state-items-consistency.ps1 -FixOrphan` indexed the 3 gate-note todos (FIXED x3) and rewrote the counts (FIXED-COUNT: completed 132 -> 133, pending 93 -> 95); plain rerun exit 0, no output.
- Next: publish S and F records, /gate-maintain, /asset-set project-run.
