---
status: todo
original_date: 2026-10-22
source: /auto-project-run 2026-10-22 第 7 輪（盤點 STATE.md 時發現）
---

# STATE.md 有 15 筆待辦列落在「## 範疇」節之後的表外區塊，`-FixOrphan` 會繼續往那裡加

## 觀察到的現象

- 2026-10-22（NAS `f33e284`）本專案 `STATE.md` 檔尾、`## 範疇` 節文字之後，有 15 列 `| [標題](items/<檔>) | pending |` 兩欄格式的列，不在 `## 待辦索引表` 裡（該表是「日期／摘要／檔案」三欄）。15 列連到的 item 檔都存在。
- 最早一批是 2026-10-08 起各 session 補登的索引列；最新一列 `todo-fixorphan-flat-history-collides-with-section12-20261022` 是 `386ee9a` 由 `check-state-items-consistency.ps1 -FixOrphan` 加的。
- 原因：`-FixOrphan`（agent-framework `skills/project-run/script/check-state-items-consistency.ps1` 第 66–103 行）把新列插在「整份檔案最後一個含 `](items/` 的表格列」之後；本專案最後一個這種列就在檔尾區塊，所以新列一直加到表外，區塊自我延續。
- 結果：`## 待辦索引表（43 項）` 的計數與實際不符（表內 49 列，另有 15 列在表外）；只讀待辦表盤點的流程（/auto-project-run、人工檢視）會漏看這 15 項。`check-state-items-consistency.ps1` 只看連結是否存在，所以 exit 0，抓不到。

## 機制缺口

- STATE.md 沒有「待辦列只能在待辦索引表內」的機械檢查；consistency 腳本只比對連結。
- `-FixOrphan` 用「最後一個 item 列」決定插入位置，不認表頭，也不照目標表的欄位格式。這個 2026-10-22 剛結案的機制（[[todo-item-created-without-state-row-20261021]]，現在是 `archive/done-item-created-without-state-row-20261021/`）因此會把每筆新補的列都放到表外。

## 讓問題不再出現的方向（待 Plan 決定）

- `-FixOrphan` 改成插進「待辦索引表」（依表頭辨識，例如 `## 待辦索引表` 節內最後一列），並照該表欄位格式產生列；找不到表頭時報錯，不要猜位置。修改位置在 agent-framework 的 project-run 腳本，需走該 repo 的發布規則。
- consistency 檢查加一項：連到 `items/` 的列出現在待辦索引表之外時回報（例如 `MISPLACED:`）。
- 本專案一次性收斂：把檔尾 15 列搬進待辦索引表（補日期／摘要欄），更新表頭計數。
- 與 [[todo-archive-item-helper-header-mismatch-20261021]] 同屬「helper 不認本專案 STATE.md 表頭」，可一起訂 STATE.md 表格的標準格式。

## 追加（2026-10-22，/auto-project-run 第 8 輪）

- 立項後立即復發：`e3ff27c`（close-check-rumi Intent 2）新增 `todo-execute-division-context-helper-20261022`，它的索引列 `| [todo-execute-division-context-helper-20261022](…) | pending |` 又落在檔尾表外區塊；同一 commit 封存 `todo-local-queue-no-output-fetch-20261021` 時移除了一筆表外列，所以表外仍是 15 列。

## 搬移清單

2026-10-22 開工時（agent-space-rumi `696c20e`）本專案 `STATE.md`「## 範疇」節之後、不在任何帶表頭的表內、連到 `items/` 的列所指的 item（逐列，一列一個路徑；列數會隨同期 session 補登而變，所以只存清單、不當驗收數字）：

- `items/todo-nas-item-file-publish-wrapper-20261008.md`
- `items/todo-check-all-items-wrapper-20261008.md`
- `items/todo-agent-framework-sidebranch-push-ff-merge-20261011.md`
- `items/todo-four-repo-three-layer-sync-script-20261016.md`
- `items/todo-governed-asset-publish-closing-sequence-20261016.md`
- `items/todo-gate-reviewer-hide-and-task-result-actions-20261016.md`
- `items/todo-upload-ahead-squash-messages-and-lone-cr-20261016.md`
- `items/todo-uncheckable-prevention-rule-cross-machine-placement-20261016.md`
- `items/todo-publish-changed-files-wrapper-and-allow-rule-sync-20261016.md`
- `items/todo-backend-read-before-write-guard-and-rename-state-one-commit-20261016.md`
- `items/todo-solidify-synoci-log-parse-script-20261017.md`
- `items/todo-publish-local-framework-commit-via-sync-upload-ahead-20261018.md`
- `items/todo-publish-helper-filemap-message-baseline-20261019.md`
- `items/todo-sync-upload-ahead-eol-20261019.md`
- `items/todo-claude-allow-click-add-button-image-script-20261021.md`
- `items/todo-prl-lint-reject-nonascii-task-when-ascii-product-20261021.md`
- `items/todo-publish-paths-dirty-tree-fallback-20261021.md`
- `items/todo-sgb-stale-rebase-merge-autostash-recover-20261021.md`
- `items/todo-sgb-sync-upload-ahead-auto-read-baseline-20261021.md`
- `items/todo-fixorphan-flat-history-collides-with-section12-20261022.md`
- `items/todo-execute-division-context-helper-20261022.md`
- `items/todo-sgb-archive-vs-archive-plan-wording-20261022.md`
- `items/todo-sgb-live-tests-asset-dir-litter-20261022.md`
- `items/todo-sgb-read-ref-ref-commit-output-beyond-contract-20261022.md`
- `items/todo-sgb-wrapper-base-from-lagging-origin-20261022.md`
- `items/todo-sgb-wrapper-docs-old-copy-sentence-20261022.md`
- `items/todo-sgb-upload-guard-fetch-head-race-20261022.md`
- `items/todo-close-check-step5-archive-resolved-item-publish-wrapper-20261022.md`
- `items/todo-fresh-project-copy-fetch-and-baseline-reread-20261022.md`

## Contract

**Goal**: `check-state-items-consistency.ps1 -FixOrphan` 一律把補登列插進 `STATE.md` 內帶表頭的索引表、照該表欄位格式產生（找不到帶表頭的表就報錯、不改檔），一致性檢查會回報不在任何帶表頭的表內、連到 `items/` 的列，並把本專案 `STATE.md` 檔尾那批表外列收進待辦索引表。

**Acceptance criteria** (S = the agent-space-rumi checkout this run commits in, F = the agent-framework clone `skills/project-run` belongs to; the paths of both are recorded in the item's Session Log; P = `S/project/synology-agent-script-maintain`)

1. `powershell -NoProfile -File F/skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath P` exits 0 (it exits 1 whenever it prints a `MISPLACED:` line), and the command with its full output is stored under `## Consistency runs` of this item.
2. Every item path listed under `## 搬移清單` of this item appears in `P/STATE.md` exactly once, on a row inside the table under the heading `## 待辦索引表`, with a non-empty date cell and a non-empty summary cell; `P/STATE.md` has no line starting with `|` after the `## 範疇` heading; and the number in the `## 待辦索引表（N 項）` heading equals the data-row count of that table.
3. A new self-test `F/skills/project-run/tests/self/self-test-check-state-items-consistency-misplaced.ps1` exits 0 with a `GREEN` line; against the script as it was at agent-framework commit 06b15e2 (taken from `git show 06b15e2:skills/project-run/script/check-state-items-consistency.ps1`) the same test exits non-zero, and both runs are recorded in the item.
4. The new self-test asserts, on a copied fixture, that the changed script prints `MISPLACED: items/<file>` and exits 1 for an `items/` row that sits in a line block with no header and separator row, and does not print it for rows inside a table with a header.
5. The new self-test asserts, on a copied fixture whose table is `日期／摘要／檔案` and which also has a headerless block of rows after it, that `-FixOrphan` puts the new row inside that table (directly after its last data row), with a date cell, a summary cell and the link in the 檔案 column, and a second run changes nothing.
6. The new self-test asserts, on a copied fixture with no table that has a header and separator row, that `-FixOrphan` prints a line starting with `ERROR:`, exits 1, and leaves `STATE.md` byte-for-byte unchanged.
7. `run-self-tests.ps1 -AssetPath F/skills/project-run` (the execute-item script) run after the change: every test that is `GREEN` in the record under this item's `## Baseline` heading is `GREEN`, and the new self-test is `GREEN`.
8. `F/skills/project-run/SKILL.md` section 11 states that the consistency script prints `MISPLACED:` for such rows and that `-FixOrphan` inserts into the matching table in its column layout and errors without changing the file when no such table exists, and no pre-existing sentence of `SKILL.md` or `README.md` of `project-run` is contradicted (the final-check agent reads both and answers yes).
9. `P/STATE.md` section `## 新項目記錄方式` still tells the `-FixOrphan` step and now also says the row lands inside `## 待辦索引表`; no other sentence of that section changes meaning.
10. `git -C F diff --name-only 06b15e2 <F-final>` (`<F-final>` = the commit hash on the line starting `F-final:` in this item's Session Log, fixed at the end of the run) lists only paths under `skills/project-run/script/check-state-items-consistency.ps1`, `skills/project-run/SKILL.md`, `skills/project-run/tests/self/self-test-check-state-items-consistency-misplaced.ps1` and `skills/project-run/tests/fixtures/check-state-items-consistency-misplaced/`.
11. `git -C S diff --name-only <S-base> <S-final>` (hashes on the lines starting `S-base:` and `S-final:` in this item's Session Log: the upstream tip this run sits on, and this run's last commit in S) lists only `P/STATE.md`, this item (folder form, or under `P/archive/` after closeout) and the `P/items/` files listed under `## 本次補登的待辦` of this item, and the diff of `P/items/todo-fixorphan-flat-history-collides-with-section12-20261022.md` is empty.

**Post-closeout verification**: the item's `done-` rename, `STATE.md` move and archiving; publishing S and F to NAS; the consistency script run against the published `P` exits 0.

| # | verbatim sentence | pointer |
|---|---|---|
| 1 | 讓 project-run 的 check-state-items-consistency.ps1 -FixOrphan 把補登列插進 STATE.md 的待辦索引表內並照該表欄位格式產生（找不到表頭就報錯、不猜位置） | 5 to 6, 8 |
| 2 | 並讓一致性檢查回報落在待辦索引表外的 items/ 列 | 4, 8 |
| 3 | 再把本專案 STATE.md「## 範疇」節後的 15 筆兩欄列搬進待辦索引表（補日期／摘要欄）、更正表頭計數 | 2 (the rows to move are the ones listed under `## 搬移清單`; their number changed after the instruction was written, so the list is the authority) |
| 4 | 驗收：新增的 tests/self 案例 GREEN、對本專案跑一致性檢查 exit 0 且沒有表外列 | 1, 3, 7 |
| 5 | 核心運作文件：STATE.md（「待辦索引表」與「新項目記錄方式」段）與 skills/project-run/SKILL.md（consistency 腳本相關段落），item 舊描述與它衝突時以它為準 | 8 to 9 |
| 6 | 選這項的原因：上一個機制項……驗收是腳本輸出與 self-test 結果 | 範圍外：選題理由，不是要求 |
| 7 | 同一支腳本另有 todo-fixorphan-flat-history-collides-with-section12-20261022 待辦，本次不併做 | 10 to 11 |
| 8 | 記得我們的處理原則／而且我們要處理機制而不是直接處理問題 | 3 to 6 |
| 9 | project-run 預期就是 agent 可以互相協助補足各自盲點／不需要使用者介入可以產出符合要求的成果／不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩 | 7, 10 to 11 |

## Baseline

Taken after the Contract commit, before branch b1.

- `run-self-tests.ps1 -AssetPath skills/project-run` on F at 06b15e2: `SELF-TESTS: run=144 green=143 red=1`; the red is `cov-asset-set-34` (a lag artefact of F's local origin, filed as todo-baseline-red-cov-asset-set-34-execution-location-20261022).
- Consistency script on project synology-agent-script-maintain at S 696c20e: old script exit 0 with no output; new script exit 1 with 27 `MISPLACED:` lines.
- Other projects: close-check-rumi exit 0 on the upstream tip; space-install ORPHANED (pre-existing, filed).
- Comparison with the final run (run=154 green=154 red=0): no test that was green in the baseline is red; the baseline red is green once F's origin was synced.

## Consistency runs

Stored runs of `check-state-items-consistency.ps1` (full output; an empty output means the script printed nothing).

```
$ check-state-items-consistency.ps1 -ProjectPath project/synology-agent-script-maintain
(no output)
exit=0
$ check-state-items-consistency.ps1 -ProjectPath project/close-check-rumi
(no output)
exit=0
$ check-state-items-consistency.ps1 -ProjectPath project/space-install
ORPHANED: archive/20260930-space-verify-install-publish-session.md
exit=1
```

Script = F e9fd0f7, run on the S working tree before the record commit. space-install ORPHANED is pre-existing (filed as todo-space-install-orphaned-archive-session-20261022).


## 本次補登的待辦

Todo items this run files under project-run SKILL.md section 6 (out of the Contract scope; none blocks DONE):

- items/todo-misplaced-wording-in-closeout-and-token-saving-20261022.md
- items/todo-baseline-red-cov-asset-set-34-execution-location-20261022.md
- items/todo-space-install-orphaned-archive-session-20261022.md

## Contract review log

Dispatch issued for round 1.

### Contract review round 1

```text
contract-review-1 | yes | evidence: item.md:84-94 (correspondence table, 9 rows; row 6 is marked out of scope with the reason "選題理由，不是要求"; rows 1-5 and 7-9 each point to criterion numbers 1-11) | deviation:
contract-review-2 | no | evidence: item.md:80 (criterion 11), item.md:34, item.md:79 (criterion 10), SKILL.md:162 and SKILL.md:164 (moving-base rule) | deviation: Criterion 11 cannot be judged objectively. `git -C S diff --name-only 696c20e HEAD` compares against the moving `HEAD` of S, a shared checkout other sessions commit to; criterion 10 has the same moving-HEAD form for F. Criterion 7 also depends on "the baseline record of this item", but the item names no stored heading or file for that record.
contract-review-3 | yes | evidence: item.md:77 (criterion 8), item.md:78 (criterion 9) | deviation:
```

Verdict: CONTINUE (round 1, no on question 2)

Dispatch issued for round 2.

### Contract review round 2

```text
contract-review-1 | yes | evidence: item.md:84-94 (9 rows cover every sentence; row 6 out of scope with reason; others point to criteria 1-11); check-contract-ready GREEN | deviation:
contract-review-2 | yes | evidence: item.md:70-80 (criteria 1, 3-7, 10-11 decided by exit code, test result or path-scoped diff against fixed hashes; criterion 7 names ## Baseline; criterion 2 names ## 搬移清單, counts read from the same file) | deviation:
contract-review-3 | yes | evidence: item.md:77 (criterion 8), item.md:78 (criterion 9) | deviation:
```

Verdict: PASS (round 2, all three questions yes)

Dispatch issued for round 1.

(Note: the line above, "Dispatch issued for round 1.", is a stray line from a -Dispatch dry run made while checking the prompt; no review ran for it. The rounds below are numbered as the amended Contract versions v3-v5 were reviewed.)

### Contract review round 3

```text
contract-review-1 | yes | evidence: item.md:84-94 (the 9-row table covers every sentence of the instruction; row 6 is marked out of scope with the reason "選題理由，不是要求"; the other rows point to criteria 1-11); history.md:37-39 (the amended criterion 11 matches item.md:80) | deviation:
contract-review-2 | no | evidence: item.md:80 (criterion 11), item.md:34-62 (## 搬移清單), history.md:37-39 | deviation: Criterion 11. The allowed set "new `P/items/todo-*.md` files this run filed under section 6" has no stored list to check against. The item does not say which document "section 6" belongs to, and the item has no stored list of the files filed, so a script cannot decide which new `todo-*.md` files are allowed. The amendment therefore leaves the diff check open to any new todo file. The fix is to name the document that "section 6" belongs to, and to require a stored list of the filed paths in the item's Session Log. The diff would then be compared against that list.
contract-review-3 | yes | evidence: item.md:77 (criterion 8: SKILL.md section 11, with the final-check agent reading both `SKILL.md` and `README.md` and answering yes), item.md:78 (criterion 9: `P/STATE.md` section `## 新項目記錄方式`) | deviation:
```

Verdict: CONTINUE (round 3, no on question 2)

### Contract review round 4

```text
contract-review-1 | yes | evidence: item.md:84-94 (the 9-row correspondence table). Row 6 is marked out of scope with the reason "選題理由，不是要求". Rows 1-5 and 7-9 each point to criteria within 1-11. The amended criterion 11 at item.md:80 still covers row 7 (do not merge the other todo). | deviation:
contract-review-2 | no | evidence: item.md:70 (criterion 1), item.md:72 (criterion 3), item.md:76 (criterion 7); history.md:37-44 (the amended criterion 11 is now fixed to S-final and to the item.md:96-102 list). I could not find CONTRACT-PLAN-EXECUTE-QA-SPEC.md anywhere under C:\Users\rumilu, so I could not read point 2 or point 4 of it. | deviation: Criterion 1. It states a count of output ("its output has no `MISPLACED:` line", a zero count of MISPLACED lines). The run of that command is not required to be stored in the item. Criterion 3 requires storing only the self-test runs. Criterion 7 requires a stored record under `## Baseline`, but criterion 1 has no such pin to stored per-item full text. The script of point 4 recognises only some phrasings, so it cannot be the only guard. Criterion 1 needs the full output of its run stored in the item, with the MISPLACED count taken from that text.
contract-review-3 | yes | evidence: item.md:71 (criterion 2: `P/STATE.md` under `## 待辦索引表`, the row, date, summary and heading-count conditions), item.md:77 (criterion 8: SKILL.md section 11 and README.md, with the final-check agent answering yes or no), item.md:78 (criterion 9: `P/STATE.md` section `## 新項目記錄方式`), item.md:80 (criterion 11: the diff list and the `## 本次補登的待辦` list) | deviation:
```

Verdict: CONTINUE (round 4, no on question 2)

### Contract review round 5

```text
contract-review-1 | yes | evidence: item.md:84-94 (correspondence table, 9 rows; row 6 is marked out of scope with the reason "選題理由，不是要求"; rows 1-5 and 7-9 point to criteria 1-11; row 3 points to the `## 搬移清單` list at item.md:34-62) | deviation:
contract-review-2 | yes | evidence: item.md:70-80 (criteria 1, 3-7, 10 and 11 are decided by exit code, test result, or path-scoped diff against fixed hashes. Criterion 1 names `## Consistency runs` (item.md:96) for the stored output. Criterion 7 names `## Baseline`. Criterion 11 pins the allowed files to `## 本次補登的待辦` (item.md:100-106). Criterion 2 pins its list to `## 搬移清單`, and its only count is the heading number against the data-row count of the table in the `P/STATE.md` file itself. No criterion states a count of output without a stored source.); history.md:37-50 (superseded texts for criteria 1 and 11) | deviation:
contract-review-3 | yes | evidence: item.md:77 (criterion 8: SKILL.md section 11 and `README.md` of project-run, and the final-check agent reads both and answers yes), item.md:78 (criterion 9: `P/STATE.md` section `## 新項目記錄方式`, and the row lands inside `## 待辦索引表`) | deviation:
```

Verdict: PASS (round 5, all three questions yes)

Dispatch issued for round 1. Contract sha256: 9e09314aa6093a11bb28fb7e3e151436af663817af8b8f12fe670dc3810b76af

### Contract review round 6 (after Contract v6)

```text
contract-review-1 | yes | evidence: item.md:86-96 (the 9-row correspondence table; row 6 is marked out of scope with the reason "選題理由，不是要求"; rows 1-5 and 7-9 each point to criteria 1-11; row 3 points to the `## 搬移清單` list at item.md:34-64) | deviation:
contract-review-2 | yes | evidence: item.md:72 (criterion 1: exit code 0, output stored under `## Consistency runs`), item.md:73 (criterion 2: list pinned to `## 搬移清單`, counts read from the P/STATE.md file itself), item.md:74 (criterion 3: self-test exit code and GREEN line, plus the run against 06b15e2), item.md:75-77 (criteria 4-6: asserted by the self-test, decided by its result in criterion 3), item.md:78 (criterion 7: GREEN set from `## Baseline`), item.md:81-82 (criteria 10-11: path-scoped diffs against hashes fixed in the Session Log) | deviation:
contract-review-3 | yes | evidence: item.md:79 (criterion 8: SKILL.md section 11 and README.md of project-run, final-check agent answers yes), item.md:80 (criterion 9: P/STATE.md section `## 新項目記錄方式`, the row lands inside `## 待辦索引表`), item.md:73 (criterion 2: file, heading and cells named), item.md:82 (criterion 11: allowed files pinned to `## 本次補登的待辦`) | deviation:
```

Verdict: PASS (round 6, all three questions yes)

## State Tracker

- Current step: record written; next S commit, publish, `check-gate-ready.ps1`, `/gate-qa`, then closeout.
- S-base: 28d098278718a71346b16a8813f9a48deab7a725
- F-final: e9fd0f73f0ed6dce1d166d83ff0ec47c7269747b (published)
- S-final: d00fd8c2d42178875906224338a07604a4b266c2 (last S commit before the record commit; S rebased onto upstream 28d098278718a71346b16a8813f9a48deab7a725 before publish)

| branch | status | commit |
|---|---|---|
| b1 script + test + SKILL section 11 | COMPLETE | F e9fd0f7 |
| b2 STATE.md move + bullet | COMPLETE | S, up to S-final |

## Session Log

- 2026-10-22 Paths: S = %TEMP%/wt-sapo (detached, rebased on upstream 67f10e6), F = ~/.claude/agent-framework. Plan: two branches; reuse decision: extend the existing consistency script, no new asset.
- COMPLETE audit lines:
  - 2026-10-22T04:47:28Z<TAB>exec-20261022-state-pending-rows-b1<TAB>COMPLETE<TAB>items=1<TAB>user_prompt_hash=fe8b0d5f
  - 2026-10-22T04:47:28Z<TAB>exec-20261022-state-pending-rows-b2<TAB>COMPLETE<TAB>items=1<TAB>user_prompt_hash=fe8b0d5f
- RED/GREEN: new test against the old script RED ("RED: headerless row not reported MISPLACED with exit 1. exit=0"); against the new script GREEN ("GREEN: MISPLACED reported; FixOrphan inserts into the matching table in its column layout, idempotent; no table -> ERROR, file unchanged").
- check-references: `check-references.ps1 -RepoRoot ~/.claude/agent-framework -Paths <script>,<SKILL.md>,<new test>,<fixtures dir>` exit 0, 184 lines. Re-read: project-run README and SKILL.md section 11 hold (updated); token-saving-check README/SKILL say "no ORPHANED or DANGLING row" and omit MISPLACED -> filed as todo-misplaced-wording-in-closeout-and-token-saving-20261022.
- run-self-tests on published F: `SELF-TESTS: run=154 green=154 red=0` (the 11 new tests GREEN). cov-asset-set-34 and cov-asset-set-40 were RED only through lag of F's local origin; green after `merge-ff` plus `git fetch`.
- F publish: e9fd0f7 via the S repo's backend v2.22.0 (`sync-upload-ahead -TempWorktree`, `-BaseCommit` = F base), confirmed by `verify-published`.
- Todos filed: the three in `## 本次補登的待辦`. My earlier close-check-rumi todo was removed as stale (a peer moved those rows). The -FixOrphan heading-count staleness is noted in the misplaced-wording todo. The flat-history todo was not touched.

