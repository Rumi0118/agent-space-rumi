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
10. `git -C F diff --name-only <F-base> <F-final>` (`<F-base>`, `<F-final>` = the hashes after the keys on the lines starting `F-base:`, `F-final:` in this item's `## State Tracker`) lists only paths under `skills/project-run/script/check-state-items-consistency.ps1`, `skills/project-run/SKILL.md`, `skills/project-run/tests/self/self-test-check-state-items-consistency-misplaced.ps1` and `skills/project-run/tests/fixtures/check-state-items-consistency-misplaced/`.
11. `git -C S diff --name-only <S-base> <S-final>` (hashes on the lines starting `S-base:` and `S-final:` in this item's `## State Tracker`: the upstream tip this run sits on, and this run's last commit in S) lists only `P/STATE.md`, this item (folder form, or under `P/archive/` after closeout) and the `P/items/` files listed under `## 本次補登的待辦` of this item, and the diff of `P/items/todo-fixorphan-flat-history-collides-with-section12-20261022.md` is empty.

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

Dispatch issued for round 1. Contract sha256: af6c6e15472d5ec27b0ef888a16fa434b3df01690be5ee63f9cda08921a6fb8f

### Contract review round 1

```text
contract-review-1 | yes | evidence: item.md:86-96 (9-row correspondence table; row 6 is marked out of scope with the reason "選題理由，不是要求"; rows 1-5 and 7-9 each point to criteria 1-11; row 3 points to the `## 搬移清單` list at item.md:34-64) | deviation:
contract-review-2 | no | evidence: item.md:81 (criterion 10), item.md:82 (criterion 11), item.md:208-214 (`## State Tracker` holds the hash lines), item.md:221-231 (`## Session Log` holds none), item.md:619 | deviation: Criteria 10 and 11. They say the hashes are "on the lines starting `F-base:`, `F-final:`" (and `S-base:`, `S-final:`) "in this item's Session Log". No line in `## Session Log` has any of those hashes. The `S-base`, `F-base`, `F-final` and `S-final` lines are under `## State Tracker` (item.md:211-214), and each starts with `- `, not with the key. A second `- F-base:` line sits after the verdict at item.md:619. A script or reviewer following the criterion text cannot find the hashes, so the diff base and tip are not fixed to one stored location.
contract-review-3 | yes | evidence: item.md:79 (criterion 8: SKILL.md section 11 and README.md of project-run, final-check agent reads both and answers yes), item.md:80 (criterion 9: `P/STATE.md` section `## 新項目記錄方式`, the row lands inside `## 待辦索引表`) | deviation:
```

Verdict: CONTINUE (round 1, no on question 2)

Dispatch issued for round 2. Contract sha256: 212d3abdcd40b4bdf49bb6c5dd4bcf671ccd807db57428d464c0a2244307a798

### Contract review round 2

```text
contract-review-1 | yes | evidence: item.md:86-96 (the 9-row correspondence table; row 6 is out of scope with the reason "選題理由，不是要求"; rows 1-5 and 7-9 point to criteria 1-11; row 3 points to the `## 搬移清單` list at item.md:34-64) | deviation:
contract-review-2 | yes | evidence: item.md:72-78 and 81-82 (criteria 1, 3-7, 10 and 11 are decided by exit code, test result or path-scoped diff against the hashes at item.md:223-226 under `## State Tracker`; criterion 1 pins its output to `## Consistency runs`, criterion 7 to `## Baseline`, criterion 11 to `## 本次補登的待辦`; criterion 2's only counts are the heading number and the data-row count in `P/STATE.md` itself, with its list pinned to `## 搬移清單`) | deviation:
contract-review-3 | yes | evidence: item.md:79 (criterion 8: SKILL.md section 11 and README.md of project-run, final-check agent answers yes), item.md:80 (criterion 9: `P/STATE.md` section `## 新項目記錄方式`, the row lands inside `## 待辦索引表`) | deviation:
```

Verdict: PASS (round 2, all three questions yes)

## State Tracker

- Current step: DONE (closed out, archived).
- S-base: 28d098278718a71346b16a8813f9a48deab7a725
- F-base: f99300b70addfa408ec03f712013909fa091a809
- F-final: e9fd0f73f0ed6dce1d166d83ff0ec47c7269747b (published)
- S-final: d00fd8c2d42178875906224338a07604a4b266c2 (last S commit before the record commit; S rebased onto upstream 28d098278718a71346b16a8813f9a48deab7a725 before publish)

| branch | status | commit |
|---|---|---|
| b1 script + test + SKILL section 11 | COMPLETE | F e9fd0f7 |
| b2 STATE.md move + bullet | COMPLETE | S, up to S-final |

## Session Log

- 2026-10-22 Paths: S = %TEMP%/wt-sapo (detached, rebased on upstream 67f10e6), F = ~/.claude/agent-framework. Plan: two branches; reuse decision: extend the existing consistency script, no new asset.
- COMPLETE audit lines:
  - 2026-10-22T04:47:28Z	exec-20261022-state-pending-rows-b1	COMPLETE	items=1	user_prompt_hash=fe8b0d5f
  - 2026-10-22T04:47:28Z	exec-20261022-state-pending-rows-b2	COMPLETE	items=1	user_prompt_hash=fe8b0d5f
- RED/GREEN: new test against the old script RED ("RED: headerless row not reported MISPLACED with exit 1. exit=0"); against the new script GREEN ("GREEN: MISPLACED reported; FixOrphan inserts into the matching table in its column layout, idempotent; no table -> ERROR, file unchanged").
- check-references: `check-references.ps1 -RepoRoot ~/.claude/agent-framework -Paths <script>,<SKILL.md>,<new test>,<fixtures dir>` exit 0, 184 lines. Re-read: project-run README and SKILL.md section 11 hold (updated); token-saving-check README/SKILL say "no ORPHANED or DANGLING row" and omit MISPLACED -> filed as todo-misplaced-wording-in-closeout-and-token-saving-20261022.
- run-self-tests on published F: `SELF-TESTS: run=154 green=154 red=0` (the 11 new tests GREEN). cov-asset-set-34 and cov-asset-set-40 were RED only through lag of F's local origin; green after `merge-ff` plus `git fetch`.
- F publish: e9fd0f7 via the S repo's backend v2.22.0 (`sync-upload-ahead -TempWorktree`, `-BaseCommit` = F base), confirmed by `verify-published`.
- Todos filed: the three in `## 本次補登的待辦`. My earlier close-check-rumi todo was removed as stale (a peer moved those rows). The -FixOrphan heading-count staleness is noted in the misplaced-wording todo. The flat-history todo was not touched.

## 總檢查前的記錄

check-contract-ready:

```
powershell -NoProfile -File skills/project-run/script/check-contract-ready.ps1 -ItemPath project/synology-agent-script-maintain/items/todo-state-pending-rows-outside-pending-table-20261022/item.md
GREEN: Contract is ready (11 acceptance criteria, 9 correspondence rows)
```

check-references (F, after the F changes; exit 0):

```
powershell -NoProfile -File skills/project-run/script/check-references.ps1 -RepoRoot . -Paths skills/project-run/script/check-state-items-consistency.ps1,skills/project-run/SKILL.md,skills/project-run/tests/self/self-test-check-state-items-consistency-misplaced.ps1,skills/project-run/tests/fixtures/check-state-items-consistency-misplaced
commands/asset-set.md: Per SKILL `03-skills/execution/asset-set`'s method (§4 No-hard-coded-paths self-check): confirm the target's `SKILL.md` (if any) does not embed concrete paths, hostnames, or hard-coded external asset names.
commands/asset-set.md: Per SKILL `03-skills/execution/asset-set`'s method (§5 Maintenance-principle fix order): when an existing asset is not producing the intended outcome, fix `README.md` first, then record any recurring caveat to the personal LLM wiki, and only then touch `SKILL.md`. Do not skip straight to adding steps into `SKILL.md`.
commands/asset-set.md: Per SKILL `03-skills/execution/asset-set`'s method (§6 Versioning bump): bump the target `SKILL.md`'s frontmatter `version` whenever the asset changes.
commands/close-session-check.md: Session wrap-up. Judgment logic for each of the four intents lives in `[[close-session-check]]` (`03-skills/execution/close-session-check/SKILL.md` § Intent judgment logic) — this file only defines the run order and output format. Every intent gets one section in the output — write "None" if nothing surfaces. Do **not** invent additional `§X` sections; new needs must fold into an existing intent (see `[[close-session-check]]` and `CONTRACT.md` §K `four-intent-invariant`).
commands/gate-maintain.md: 4. Spawn a fresh, read-only subagent that took no part in the change under review, passing only locations: `skills/gate/SKILL.md`, `skills/gate/README.md`, `skills/gate/GATES.md`, every `commands/gate-*.md`, the temp SPEC copy, `skills/project-run/SKILL.md`, `skills/project-run/README.md`, `commands/project-run.md`, the temp slide build source copy, and the script output from step 3. Ask it to answer `maintain-2` .. `maintain-5`. Pass no narrative or summary of the change.
commands/gate-qa.md: 1. Load `[[gate]]` and take its `qa` checklist. Run it only after every branch is COMPLETE and the outputs `[[project-run]]` makes the run record (the `check-references.ps1` output and every changed skill's `tests/self` run) are in the item; the reviewers read those recorded outputs and do not rerun them as a whole. Before dispatching anything, run `skills/project-run/script/check-gate-ready.ps1` on the item (`[[project-run]]` section 18): if it exits non-zero, fill in every record it lists as missing and rerun it, and do not spend a round until it exits 0.
commands/gate-qa.md: 3. Split the checklist into groups without dropping any question (for example `qa-15.<k>` by Contract criterion, `qa-16` to `qa-20` as one group) and spawn, per group, a fresh, read-only subagent that took no part in the work, passing only those locations (including `skills/gate/SKILL.md`, which holds the question text) and that group's question numbers. Pass no narrative or summary of the work. Tell each subagent the answer rules of `[[gate]]` "Answer format": a `no` quotes the unmet part of the criterion or question and the location showing it; the product is judged against the Contract, never the wording of a criterion or question; a finding tied to no requirement is answered `yes` plus a separate `note` line. If a group returns no complete answer lines (stopped, timed out, rate-limited), the round has no result: note it in the item, do not count it as FAIL, and re-dispatch only the unanswered questions in smaller groups; two such rounds in a row stop the run per `[[project-run]]` section 16.
commands/gate-qa.md: 4. Merge the subagents' answer lines in checklist order. As soon as the round returns, record the answer lines, any `note` lines and the `GATE qa PASS/FAIL` verdict verbatim in the item and update its State Tracker (`[[project-run]]` section 10); do not wait for a stop or the closeout. File each `note` as a separate todo item in the current project (`[[project-run]]` section 6); notes never change the verdict. A `no` that names no unmet requirement is not an answer: file its text as a note and re-dispatch that question alone to a new fresh subagent, passing the evidence locations the first answer named (locations only), once per question; a second `no` that names no unmet requirement counts as an ordinary `no` (`[[gate]]` "Verdict").
commands/gate-qa.md: 5. On FAIL, the item is not DONE and no `no` is waived; continue per `[[project-run]]` section 16. Write every `no` question into the checked item as a to-do line (question number, reason, owning branch) before ending the step; a report alone is not a record. If a tool gap or rule limit stops the step, do not propose a bypass and do not ask the user to allow a violation: file the gap as an item (append to the existing one) linked to its mechanism item, fix the tool and resume when it can be fixed in this session, otherwise end BLOCKED naming the item waited for (`[[project-run]]` sections 6 and 16). No `AskUserQuestion` option may do what an existing rule forbids.
commands/gate-qa.md: 1. Load `[[gate]]` and take its `qa` checklist. Run it only after every branch is COMPLETE and the outputs `[[project-run]]` makes the run record (the `check-references.ps1` output and every changed skill's `tests/self` run) are in the item; the reviewers read those recorded outputs and do not rerun them as a whole. Before dispatching anything, run `skills/project-run/script/check-gate-ready.ps1` on the item (`[[project-run]]` section 18): if it exits non-zero, fill in every record it lists as missing and rerun it, and do not spend a round until it exits 0.
commands/gate-qa.md: 3. Split the checklist into groups without dropping any question (for example `qa-15.<k>` by Contract criterion, `qa-16` to `qa-20` as one group) and spawn, per group, a fresh, read-only subagent that took no part in the work, passing only those locations (including `skills/gate/SKILL.md`, which holds the question text) and that group's question numbers. Pass no narrative or summary of the work. Tell each subagent the answer rules of `[[gate]]` "Answer format": a `no` quotes the unmet part of the criterion or question and the location showing it; the product is judged against the Contract, never the wording of a criterion or question; a finding tied to no requirement is answered `yes` plus a separate `note` line. If a group returns no complete answer lines (stopped, timed out, rate-limited), the round has no result: note it in the item, do not count it as FAIL, and re-dispatch only the unanswered questions in smaller groups; two such rounds in a row stop the run per `[[project-run]]` section 16.
commands/gate-qa.md: 4. Merge the subagents' answer lines in checklist order. As soon as the round returns, record the answer lines, any `note` lines and the `GATE qa PASS/FAIL` verdict verbatim in the item and update its State Tracker (`[[project-run]]` section 10); do not wait for a stop or the closeout. File each `note` as a separate todo item in the current project (`[[project-run]]` section 6); notes never change the verdict. A `no` that names no unmet requirement is not an answer: file its text as a note and re-dispatch that question alone to a new fresh subagent, passing the evidence locations the first answer named (locations only), once per question; a second `no` that names no unmet requirement counts as an ordinary `no` (`[[gate]]` "Verdict").
commands/gate-qa.md: 5. On FAIL, the item is not DONE and no `no` is waived; continue per `[[project-run]]` section 16. Write every `no` question into the checked item as a to-do line (question number, reason, owning branch) before ending the step; a report alone is not a record. If a tool gap or rule limit stops the step, do not propose a bypass and do not ask the user to allow a violation: file the gap as an item (append to the existing one) linked to its mechanism item, fix the tool and resume when it can be fixed in this session, otherwise end BLOCKED naming the item waited for (`[[project-run]]` sections 6 and 16). No `AskUserQuestion` option may do what an existing rule forbids.
commands/gate-qa.md: 1. Load `[[gate]]` and take its `qa` checklist. Run it only after every branch is COMPLETE and the outputs `[[project-run]]` makes the run record (the `check-references.ps1` output and every changed skill's `tests/self` run) are in the item; the reviewers read those recorded outputs and do not rerun them as a whole. Before dispatching anything, run `skills/project-run/script/check-gate-ready.ps1` on the item (`[[project-run]]` section 18): if it exits non-zero, fill in every record it lists as missing and rerun it, and do not spend a round until it exits 0.
commands/gate-qa.md: 3. Split the checklist into groups without dropping any question (for example `qa-15.<k>` by Contract criterion, `qa-16` to `qa-20` as one group) and spawn, per group, a fresh, read-only subagent that took no part in the work, passing only those locations (including `skills/gate/SKILL.md`, which holds the question text) and that group's question numbers. Pass no narrative or summary of the work. Tell each subagent the answer rules of `[[gate]]` "Answer format": a `no` quotes the unmet part of the criterion or question and the location showing it; the product is judged against the Contract, never the wording of a criterion or question; a finding tied to no requirement is answered `yes` plus a separate `note` line. If a group returns no complete answer lines (stopped, timed out, rate-limited), the round has no result: note it in the item, do not count it as FAIL, and re-dispatch only the unanswered questions in smaller groups; two such rounds in a row stop the run per `[[project-run]]` section 16.
commands/gate-qa.md: 4. Merge the subagents' answer lines in checklist order. As soon as the round returns, record the answer lines, any `note` lines and the `GATE qa PASS/FAIL` verdict verbatim in the item and update its State Tracker (`[[project-run]]` section 10); do not wait for a stop or the closeout. File each `note` as a separate todo item in the current project (`[[project-run]]` section 6); notes never change the verdict. A `no` that names no unmet requirement is not an answer: file its text as a note and re-dispatch that question alone to a new fresh subagent, passing the evidence locations the first answer named (locations only), once per question; a second `no` that names no unmet requirement counts as an ordinary `no` (`[[gate]]` "Verdict").
commands/gate-qa.md: 5. On FAIL, the item is not DONE and no `no` is waived; continue per `[[project-run]]` section 16. Write every `no` question into the checked item as a to-do line (question number, reason, owning branch) before ending the step; a report alone is not a record. If a tool gap or rule limit stops the step, do not propose a bypass and do not ask the user to allow a violation: file the gap as an item (append to the existing one) linked to its mechanism item, fix the tool and resume when it can be fixed in this session, otherwise end BLOCKED naming the item waited for (`[[project-run]]` sections 6 and 16). No `AskUserQuestion` option may do what an existing rule forbids.
commands/gate-qa.md: 1. Load `[[gate]]` and take its `qa` checklist. Run it only after every branch is COMPLETE and the outputs `[[project-run]]` makes the run record (the `check-references.ps1` output and every changed skill's `tests/self` run) are in the item; the reviewers read those recorded outputs and do not rerun them as a whole. Before dispatching anything, run `skills/project-run/script/check-gate-ready.ps1` on the item (`[[project-run]]` section 18): if it exits non-zero, fill in every record it lists as missing and rerun it, and do not spend a round until it exits 0.
commands/gate-qa.md: 3. Split the checklist into groups without dropping any question (for example `qa-15.<k>` by Contract criterion, `qa-16` to `qa-20` as one group) and spawn, per group, a fresh, read-only subagent that took no part in the work, passing only those locations (including `skills/gate/SKILL.md`, which holds the question text) and that group's question numbers. Pass no narrative or summary of the work. Tell each subagent the answer rules of `[[gate]]` "Answer format": a `no` quotes the unmet part of the criterion or question and the location showing it; the product is judged against the Contract, never the wording of a criterion or question; a finding tied to no requirement is answered `yes` plus a separate `note` line. If a group returns no complete answer lines (stopped, timed out, rate-limited), the round has no result: note it in the item, do not count it as FAIL, and re-dispatch only the unanswered questions in smaller groups; two such rounds in a row stop the run per `[[project-run]]` section 16.
commands/gate-qa.md: 4. Merge the subagents' answer lines in checklist order. As soon as the round returns, record the answer lines, any `note` lines and the `GATE qa PASS/FAIL` verdict verbatim in the item and update its State Tracker (`[[project-run]]` section 10); do not wait for a stop or the closeout. File each `note` as a separate todo item in the current project (`[[project-run]]` section 6); notes never change the verdict. A `no` that names no unmet requirement is not an answer: file its text as a note and re-dispatch that question alone to a new fresh subagent, passing the evidence locations the first answer named (locations only), once per question; a second `no` that names no unmet requirement counts as an ordinary `no` (`[[gate]]` "Verdict").
commands/gate-qa.md: 5. On FAIL, the item is not DONE and no `no` is waived; continue per `[[project-run]]` section 16. Write every `no` question into the checked item as a to-do line (question number, reason, owning branch) before ending the step; a report alone is not a record. If a tool gap or rule limit stops the step, do not propose a bypass and do not ask the user to allow a violation: file the gap as an item (append to the existing one) linked to its mechanism item, fix the tool and resume when it can be fixed in this session, otherwise end BLOCKED naming the item waited for (`[[project-run]]` sections 6 and 16). No `AskUserQuestion` option may do what an existing rule forbids.
commands/README.md: - 每個 command 檔案本身不夾帶方法細節，只負責排序步驟與委派；方法一律在對應 skill 的 `SKILL.md`／`README.md` 定義，修改方法時改 skill，不改 command。
commands/token-saving-check.md: 4. Spawn a fresh, read-only subagent that took no part in the change under review, passing only locations: the temp copy's `SPEC.md`, `STATE.md` and `items/`, the deployed `skills/project-run/SKILL.md`, `skills/local-queue/SKILL.md`, `skills/local-project-run/SKILL.md` and `skills/local-ai-delegate/SKILL.md`, `commands/local-item.md`, `skills/token-saving-check/SKILL.md` the two snapshots `deck.md` and `sheet-page.txt`, and the script output from step 3. Ask it to answer `ts-2` .. `ts-9` (`ts-8` deck, `ts-9` sheet page). Pass no narrative or summary of the change.
hooks/README.md: - `qa-execution-mode-sessionstart` 不重新定義 QA persona 規則——只負責讀取已部署的 `qa-execution-mode` SKILL.md 內容並輸出；規則本體定義在 [[qa-execution-mode]] skill。單一 session 內暫停 QA persona，對話中說「normal mode」/「stop qa mode」即可，不需要停用這個 hook 本身。
hooks/qa-execution-mode-sessionstart/README.md: - 讀取已部署的 `[[qa-execution-mode]]` SKILL.md 內容並輸出，讓 Claude Code 將其注入 session context
hooks/qa-execution-mode-sessionstart/SKILL.md: - Resolves the deployed `[[qa-execution-mode]]` skill's `SKILL.md` path via `$env:USERPROFILE` (absolute, not `$PSScriptRoot`-relative — this hook and the skill deploy to sibling-but-not-adjacent locations under `~/.claude/`).
hooks/qa-execution-mode-sessionstart/SKILL.md: 1. The hook runs on every `SessionStart`, printing the current deployed `[[qa-execution-mode]]` SKILL.md content with no flag-file gating.
skills/agent-folder-index-systematize/SKILL.md: For every subdirectory the detection step reports as missing (or needing an updated) `README.md`, draft one that follows the style template -- default the target repo's own `checklist/README.md` if present, or a caller-supplied template path. A draft should read that subdirectory's actual contents first (its sub-asset list from step 1's `SubAssets` field, plus a read of each sub-asset's own `README.md`/`SKILL.md` where present) before writing the index, so the index reflects real structure rather than guessed structure.
skills/asset-set/README.md: - SKILL.md 為英文，frontmatter 帶 `version` 欄位，版本號隨每次更新升版
skills/asset-set/README.md: - SKILL.md 開頭具備 `## Loading` 段，要求動手前先讀 README.md 做自我檢查
skills/asset-set/README.md: - SKILL.md 未夾帶具體路徑或硬編外部 asset 名稱；引用外部標的以抽象方式表示（`[[slug]]` 或 `<placeholder>`）
skills/asset-set/README.md: - SKILL.md 以 `## Completion` 段落結尾
skills/asset-set/README.md: - 功能型 skill 的 SKILL.md 未夾帶對外的流程步驟或路線指引；流程屬於 slash command / hook / 專屬流程型 asset
skills/asset-set/README.md: - 任一 asset 的 SKILL.md／README.md，除了描述自身特有的能力與流程外，不逐字複製帶入其他 SKILL（不論是 asset-set 本身，或任何其他具體功能性 SKILL）已定義、屬於該其他 SKILL 自身職責範圍的規則或內容；需要引用時一律採抽象引用（`[[slug]]`）而非原文複製重述——本條為一般化規則，涵蓋任意一對 SKILL 之間的重複帶入情況，不限定 asset-set 為唯一被複製來源；與既有「agent-facing runnable 不原文抄錄本 asset-set 規則」一條（狹義、僅限 runnable 對 asset-set 的情境）並存，不互相取代
skills/asset-set/README.md: - 判斷一段內容的責任歸屬時依序自問：是在描述一次工作怎麼運作（執行順序／操作路線／步驟／呼叫哪些能力／產出）？→ 屬於 command 類別；是在描述 AI 需具備的能力／使用方法／判斷方式／行為規則？→ 屬於 skill 類別（或 functional kind asset 自身 SKILL.md）；是在描述某個實際專案目前的狀態／環境／進度／歷程／特有決策，而非所有同類 asset 都適用的規則？→ 屬於 project kind 的 STATE.md；是需要在特定事件發生時自動被檢查、不依賴 agent 自己記得？→ 屬於 hook 類別；四者皆非時不擅自新增責任類別，先確認是否其實屬於 CONTRACT、asset 結構本身，或 README／USER-PROMPT／CONTENT／STATE 既有角色之一
skills/asset-set/SKILL.md: 1. Scan the retirement path with the existing reverse-reference scan of `[[project-run]]` (`check-references.ps1`, run with the repository root and the retirement path). Run it before the removal: the script fails closed on a path that no longer exists on disk. This check adds no new script and no new tool.
skills/asset-set/SKILL.md: description: The file shape of a reusable asset — README.md (goal), USER-PROMPT.md (user-quote log), SKILL.md (capabilities). Outcome-driven; route guidance and verification live elsewhere; accumulated caveats live in the personal LLM wiki, not an asset-local file. Load when authoring a new asset, auditing an existing one, or deciding which file a rule belongs in.
skills/asset-set/SKILL.md: | `SKILL.md` | What capabilities / resources can the AI use? | AI |
skills/asset-set/SKILL.md: The user manages `README.md` / `USER-PROMPT.md` / `CONTENT.md` / `STATE.md`. The AI manages `SKILL.md` — the user does not micromanage its shape. Accumulated caveats are recorded to the personal LLM wiki via `/wiki-save`, not to an asset-local file — see "5. Maintenance-principle fix order" below.
skills/asset-set/SKILL.md: | skill | A Claude Code skill: a `SKILL.md`-fronted capability loaded by name. |
skills/asset-set/SKILL.md: Do NOT put methods or steps here. If it starts with "first do X then do Y", it belongs in SKILL.md or nowhere.
skills/asset-set/SKILL.md: ### SKILL.md — the capability
skills/asset-set/SKILL.md: The user does not prescribe SKILL.md's internal structure beyond the `## Completion` block at the end.
skills/asset-set/SKILL.md: **Route guidance is out of scope.** How the AI should sequence its work comes from other sources (the agent's broader context, dispatch instructions, orchestrator prompts) — SKILL.md does not enforce a sequence.
skills/asset-set/SKILL.md: └── SKILL.md        ← English (AI is the primary reader), version in frontmatter
skills/asset-set/SKILL.md: └── SKILL.md        ← optional; add only if the project exposes AI-callable capabilities
skills/asset-set/SKILL.md: ├── SKILL.md / USER-PROMPT.md / ...
skills/asset-set/SKILL.md: - `SKILL.md` is written entirely in English. CJK appears only when quoting a literal artifact name or label verbatim (e.g. a project's `INDEX.md` section labels), and even then only inside inline code spans, fenced code blocks, or blockquotes, never as bare prose. The AI is the primary reader; English gives cleaner semantics and avoids Windows CP950 encoding pitfalls in attached scripts.
skills/asset-set/SKILL.md: Every asset's `SKILL.md` ends with a `## Completion` section identical to the one at the end of this file.
skills/asset-set/SKILL.md: `SKILL.md` must not embed concrete paths, hostnames, or hard-coded external asset names. When referencing an external target, use an abstract form:
skills/asset-set/SKILL.md: 3. **Only if README is correct and knowledge is captured and the AI still can't reach it** → fix `SKILL.md` (add capability, add a method, remove a trap).
skills/asset-set/SKILL.md: Anti-pattern: seeing a failure and immediately adding "you must first do X then Y" to `SKILL.md`. That smuggles SOP back into SKILL and re-creates the workflow-driven mess this framework replaces.
skills/asset-set/SKILL.md: 2. Does it describe a capability the AI must have — the capability itself, how to use it, how to judge, a working principle, a mandatory behavioral rule, internal operating logic needed to perform it correctly? → belongs to a `skill`-class asset's `SKILL.md` (or a `functional`-kind asset's body). Do not let this turn `SKILL.md` into an external workflow.
skills/asset-set/SKILL.md: A rule has exactly one owning location. When one asset needs another asset's rule, it references it (delegation, e.g. "runs `[[skill-x]]`'s capability to do X") rather than copying the rule's full text in — this is the same anti-duplication rule already stated for SKILL.md/README.md copying (see "3. File layout and language rule" bullet on `[[slug]]` abstract reference), applied specifically to cross-class content responsibility rather than only to copying between two `skill`-class assets.
skills/asset-set/SKILL.md: - Is workflow (execution order/route/steps) misplaced inside a `skill`-class asset's `SKILL.md`?
skills/asset-set/SKILL.md: - Is a mandatory automatic check only described in prose (SKILL.md or a command file) with no actual `hook`-class asset wired to enforce it?
skills/asset-set/SKILL.md: | `skill` | This asset's own `README.md` and `USER-PROMPT.md` (per "3. File layout" above); plus any agent-facing runnable that delegates to this `SKILL.md` (see "3. File layout and language rule" — agent-facing runnables do not copy rules out of the SKILL they delegate to) — most commonly a `04-commands/<name>.md` command file. A structural change to `SKILL.md` (a new/removed/renumbered section) usually needs a matching change in that delegating command's step list. | `03-skills/execution/asset-set/SKILL.md` ↔ `04-commands/asset-set.md` — the exact incident this section exists to prevent from recurring: two `SKILL.md` updates (v0.21.0, v0.21.1) each updated `README.md` but missed the corresponding step in `04-commands/asset-set.md`, caught only when the user asked about it directly. |
skills/asset-set/SKILL.md: | `command` | The `SKILL.md`(s) this command delegates method detail to (the reverse of the `skill` row above) — a step this command adds, removes, or reorders should mirror the section structure of the `SKILL.md` it delegates to. | Same asset-set pair read in reverse: `04-commands/asset-set.md` ↔ `03-skills/execution/asset-set/SKILL.md`. |
skills/asset-set/SKILL.md: | `hook` | This asset's own `README.md`, `SKILL.md`, and its actual hook script file(s) — the deliverable body (e.g. a `hook-*.ps1` under the asset's own directory or its `hooks/` subfolder). A behavioral change to the script needs `SKILL.md`/`README.md` to keep describing what the hook actually does now. No `04-commands/*.md` file is expected for a `hook`-class asset in this repo — none of the currently observed live hook-class assets has one; do not assume a command file exists for a hook-class asset without checking. | `03-skills/behaviors/permission-lifecycle` — `SKILL.md` + `README.md` + `hook-pretooluse-block.ps1` / `hook-session-start.ps1` / `hook-userpromptsubmit-analysis-check.ps1` (confirmed: no `04-commands/permission-lifecycle.md` exists). |
skills/asset-set/SKILL.md: 1. Scan the retirement path with the existing reverse-reference scan of `[[project-run]]` (`check-references.ps1`, run with the repository root and the retirement path). Run it before the removal: the script fails closed on a path that no longer exists on disk. This check adds no new script and no new tool.
skills/asset-set/SKILL.md: 4. State the scan coverage honestly: the script reads only `SKILL.md`, `README.md`, and `commands/*.md` files, so it does not cover references inside hooks, scripts, memory notes, or other files. Check those by other means when the retired asset could be referenced there, and never claim the scan covered them.
skills/asset-set/SKILL.md: 1. Scan the retirement path with the existing reverse-reference scan of `[[project-run]]` (`check-references.ps1`, run with the repository root and the retirement path). Run it before the removal: the script fails closed on a path that no longer exists on disk. This check adds no new script and no new tool.
skills/asset-set/SKILL.md: 1. Scan the retirement path with the existing reverse-reference scan of `[[project-run]]` (`check-references.ps1`, run with the repository root and the retirement path). Run it before the removal: the script fails closed on a path that no longer exists on disk. This check adds no new script and no new tool.
skills/close-session-check/SKILL.md: **Class**: command. The agent-facing runnable is `04-commands/close-session-check.md`, deployed via `Copy-Item` to the Claude Code slash-command location. This file (SKILL.md) is the judgment-logic + capability declaration — not the runnable itself. Accumulated caveats live in the personal LLM wiki (00-SNQ-wiki/wiki/entity/close-session-check.md), not in this file.
skills/close-session-check/SKILL.md: **Kind**: functional. The sibling files (`README.md` / `USER-PROMPT.md` / `SKILL.md`) plus the runnable body (`close-session-check.md`) constitute the asset.
skills/execute-division/SKILL.md: 1. Read README.md to confirm the goal. If the current task conflicts with any goal bullet, stop and clarify with the user before proceeding. Inside a `[[project-run]]` run, `[[project-run]]` section 6 applies instead: record the conflict in the item, take the stricter reading and continue without asking.
skills/execute-division/SKILL.md: Inside a `[[project-run]]` run (Contract -> Execute -> final check, `[[project-run]]` section 2), step 3 does not stop to ask the user: the reuse decision of step 4, the Plan and the branch split are written into the item, and Dispatch starts without waiting for a per-dispatch OK (the Delegation Branch Planning wait below does not apply). Nobody is asked to confirm them; the final check after every branch is COMPLETE is the only gate. Used on its own, outside that run, these rules stay as written. (User ruling of 2026-10-18: one flow, only the final check is gated.)
skills/execute-division/SKILL.md:    - Inside a `[[project-run]]` run, after a branch reaches COMPLETE, hand back to `[[project-run]]` for its save point (commit + publish and the item's progress, `[[project-run]]` sections 2 and 10) before dispatching the next branch.
skills/execute-division/SKILL.md: 1. Read README.md to confirm the goal. If the current task conflicts with any goal bullet, stop and clarify with the user before proceeding. Inside a `[[project-run]]` run, `[[project-run]]` section 6 applies instead: record the conflict in the item, take the stricter reading and continue without asking.
skills/execute-division/SKILL.md: Inside a `[[project-run]]` run (Contract -> Execute -> final check, `[[project-run]]` section 2), step 3 does not stop to ask the user: the reuse decision of step 4, the Plan and the branch split are written into the item, and Dispatch starts without waiting for a per-dispatch OK (the Delegation Branch Planning wait below does not apply). Nobody is asked to confirm them; the final check after every branch is COMPLETE is the only gate. Used on its own, outside that run, these rules stay as written. (User ruling of 2026-10-18: one flow, only the final check is gated.)
skills/execute-division/SKILL.md:    - Inside a `[[project-run]]` run, after a branch reaches COMPLETE, hand back to `[[project-run]]` for its save point (commit + publish and the item's progress, `[[project-run]]` sections 2 and 10) before dispatching the next branch.
skills/execute-division/SKILL.md: 1. Read README.md to confirm the goal. If the current task conflicts with any goal bullet, stop and clarify with the user before proceeding. Inside a `[[project-run]]` run, `[[project-run]]` section 6 applies instead: record the conflict in the item, take the stricter reading and continue without asking.
skills/execute-division/SKILL.md: Inside a `[[project-run]]` run (Contract -> Execute -> final check, `[[project-run]]` section 2), step 3 does not stop to ask the user: the reuse decision of step 4, the Plan and the branch split are written into the item, and Dispatch starts without waiting for a per-dispatch OK (the Delegation Branch Planning wait below does not apply). Nobody is asked to confirm them; the final check after every branch is COMPLETE is the only gate. Used on its own, outside that run, these rules stay as written. (User ruling of 2026-10-18: one flow, only the final check is gated.)
skills/execute-division/SKILL.md:    - Inside a `[[project-run]]` run, after a branch reaches COMPLETE, hand back to `[[project-run]]` for its save point (commit + publish and the item's progress, `[[project-run]]` sections 2 and 10) before dispatching the next branch.
skills/execute-division/SKILL.md: 1. Read README.md to confirm the goal. If the current task conflicts with any goal bullet, stop and clarify with the user before proceeding. Inside a `[[project-run]]` run, `[[project-run]]` section 6 applies instead: record the conflict in the item, take the stricter reading and continue without asking.
skills/execute-division/SKILL.md: Inside a `[[project-run]]` run (Contract -> Execute -> final check, `[[project-run]]` section 2), step 3 does not stop to ask the user: the reuse decision of step 4, the Plan and the branch split are written into the item, and Dispatch starts without waiting for a per-dispatch OK (the Delegation Branch Planning wait below does not apply). Nobody is asked to confirm them; the final check after every branch is COMPLETE is the only gate. Used on its own, outside that run, these rules stay as written. (User ruling of 2026-10-18: one flow, only the final check is gated.)
skills/execute-division/SKILL.md:    - Inside a `[[project-run]]` run, after a branch reaches COMPLETE, hand back to `[[project-run]]` for its save point (commit + publish and the item's progress, `[[project-run]]` sections 2 and 10) before dispatching the next branch.
skills/execute-item/README.md: - Execution Context 檔（`~/.claude/executions/<execution_id>.json`）中所有 items 都 GREEN 且滿足 red-first invariant 才算 COMPLETE（在 `[[project-run]]` 內，開工前基準線就已紅、修復在 Contract 範圍外且已另開 todo 的 item 標 `BASELINE_RED`，不擋 COMPLETE，其餘 item 仍須先 RED 才 GREEN）
skills/execute-item/README.md: - Execution Context 檔（`~/.claude/executions/<execution_id>.json`）中所有 items 都 GREEN 且滿足 red-first invariant 才算 COMPLETE（在 `[[project-run]]` 內，開工前基準線就已紅、修復在 Contract 範圍外且已另開 todo 的 item 標 `BASELINE_RED`，不擋 COMPLETE，其餘 item 仍須先 RED 才 GREEN）
skills/execute-item/README.md: - Asset-shape basename detection（防「新建 asset 或依過期 plan 執行時 asset-set 規範被略過」loophole）：凡 `items[i].allowed_paths` 之 file basename 落在 asset-set 定義的 shape 檔清單——`README.md` / `USER-PROMPT.md` / `SKILL.md` / `CONTENT.md` / `STATE.md`——即代表本次 execution 是「asset authoring / updating」，`[[asset-set]]` 自身的 `README.md` 必須也以 snapshot 出現在 `purposes[]`，即使 target asset root 尚未存在（新建 asset 情境）或引用的 plan 已過期。缺席 → design 不得 DESIGNED。此規則補足只擋「已存在 asset root」的 Target-asset inclusion，讓 asset-set 的檔案 shape 規範永遠參與 coverage
skills/execute-item/README.md: - 沒有 goal README 的目標不能空轉通過：只有 `README.md`、旁邊沒有 `USER-PROMPT.md`／`SKILL.md`／`CONTENT.md`／`STATE.md`／`INDEX.md` 的目錄（例如外部產品 repo 的樣板 README）不算 target asset root，其 README 條列不當目標；改把 Contract 的驗收標準以 `- ` 條列放進 slug 為 `plan-result` 的 purpose；`script/coverage-pass.ps1` 在 `purposes[]` 沒有任何 `- ` 條列時 exit 1
skills/execute-item/README.md: - Execution Context 檔（`~/.claude/executions/<execution_id>.json`）中所有 items 都 GREEN 且滿足 red-first invariant 才算 COMPLETE（在 `[[project-run]]` 內，開工前基準線就已紅、修復在 Contract 範圍外且已另開 todo 的 item 標 `BASELINE_RED`，不擋 COMPLETE，其餘 item 仍須先 RED 才 GREEN）
skills/execute-item/README.md: - Execution Context 檔（`~/.claude/executions/<execution_id>.json`）中所有 items 都 GREEN 且滿足 red-first invariant 才算 COMPLETE（在 `[[project-run]]` 內，開工前基準線就已紅、修復在 Contract 範圍外且已另開 todo 的 item 標 `BASELINE_RED`，不擋 COMPLETE，其餘 item 仍須先 RED 才 GREEN）
skills/execute-item/SKILL.md: 0. Read `README.md` to confirm what this skill is for and what "done" looks like this session. If the current task conflicts with README, stop and clarify with the user before proceeding. Inside a `[[project-run]]` run, `[[project-run]]` section 6 applies instead: record the conflict in the item, take the stricter reading and continue without asking.
skills/execute-item/SKILL.md:    - Edge cases: (a) authority and target may be the same asset — one snapshot satisfies both gates. (b) An asset name mentioned casually with no invocation verb ("I like asset-set") does NOT count as an authority — only the invocation patterns above trigger the gate. (c) If the prompt is ambiguous (an anaphoric pronoun with no named slug), ask the user to name the authority slug; do not silently skip the gate. Inside a `[[project-run]]` run, do not ask: treat every candidate slug as an authority (the stricter reading) and record that in the item (`[[project-run]]` section 6).
skills/execute-item/SKILL.md: - **Baseline RED.** An item whose check was already RED in the baseline (`[[project-run]]` section 13 point 5: every check the run relies on, run once before the first item is driven; a check that does not exist yet for an asset outside the Contract scope counts as RED there) and whose fix lies outside the Contract scope is not driven to GREEN: after the pre-existing defect is filed as a todo item, design marks the item `BASELINE_RED` through an amendment (verify never edits items). `BASELINE_RED` items do not block COMPLETE and do not weaken it -- every other item still needs a RED before its GREEN, and a RED this run newly causes, or one the Contract says to fix, is never baseline. Outside a `[[project-run]]` run no item is baseline.
skills/execute-item/SKILL.md: 0. Read `README.md` to confirm what this skill is for and what "done" looks like this session. If the current task conflicts with README, stop and clarify with the user before proceeding. Inside a `[[project-run]]` run, `[[project-run]]` section 6 applies instead: record the conflict in the item, take the stricter reading and continue without asking.
skills/execute-item/SKILL.md:    - A directory counts as a target asset root only when its `README.md` sits beside at least one asset-set companion file (`USER-PROMPT.md`, `SKILL.md`, `CONTENT.md`, `STATE.md` or `INDEX.md`). A `README.md` alone (for example a repository template README) is not a goal source: it need not appear in `purposes[]`, and `script/coverage-pass.ps1` skips a `purposes[]` entry whose `source_path` is such a README. The goal source for such a target is the Contract: snapshot its numbered acceptance criteria as `- <criterion>` lines into a `purposes[]` entry with `slug: plan-result`.
skills/execute-item/SKILL.md:      - Any Skill whose SKILL.md has been loaded into the current turn (execute-item is aware of the loaded set — treat every such slug as an authority for this run).
skills/execute-item/SKILL.md:    - Edge cases: (a) authority and target may be the same asset — one snapshot satisfies both gates. (b) An asset name mentioned casually with no invocation verb ("I like asset-set") does NOT count as an authority — only the invocation patterns above trigger the gate. (c) If the prompt is ambiguous (an anaphoric pronoun with no named slug), ask the user to name the authority slug; do not silently skip the gate. Inside a `[[project-run]]` run, do not ask: treat every candidate slug as an authority (the stricter reading) and record that in the item (`[[project-run]]` section 6).
skills/execute-item/SKILL.md:    - Scan every `items[i].allowed_paths` entry's file basename. If any basename matches a file in the asset-set shape list — `README.md` / `USER-PROMPT.md` / `SKILL.md` / `CONTENT.md` / `STATE.md` — this execution is authoring or updating an asset, even if the target asset root does not yet exist (a brand-new asset has no `README.md` for §3.4's parent-walk to find, so §3.4 alone passes vacuously here) or a referenced plan file describes a stale, pre-current file shape.
skills/execute-item/SKILL.md: - **Baseline RED.** An item whose check was already RED in the baseline (`[[project-run]]` section 13 point 5: every check the run relies on, run once before the first item is driven; a check that does not exist yet for an asset outside the Contract scope counts as RED there) and whose fix lies outside the Contract scope is not driven to GREEN: after the pre-existing defect is filed as a todo item, design marks the item `BASELINE_RED` through an amendment (verify never edits items). `BASELINE_RED` items do not block COMPLETE and do not weaken it -- every other item still needs a RED before its GREEN, and a RED this run newly causes, or one the Contract says to fix, is never baseline. Outside a `[[project-run]]` run no item is baseline.
skills/execute-item/SKILL.md: 0. Read `README.md` to confirm what this skill is for and what "done" looks like this session. If the current task conflicts with README, stop and clarify with the user before proceeding. Inside a `[[project-run]]` run, `[[project-run]]` section 6 applies instead: record the conflict in the item, take the stricter reading and continue without asking.
skills/execute-item/SKILL.md:    - Edge cases: (a) authority and target may be the same asset — one snapshot satisfies both gates. (b) An asset name mentioned casually with no invocation verb ("I like asset-set") does NOT count as an authority — only the invocation patterns above trigger the gate. (c) If the prompt is ambiguous (an anaphoric pronoun with no named slug), ask the user to name the authority slug; do not silently skip the gate. Inside a `[[project-run]]` run, do not ask: treat every candidate slug as an authority (the stricter reading) and record that in the item (`[[project-run]]` section 6).
skills/execute-item/SKILL.md: - **Baseline RED.** An item whose check was already RED in the baseline (`[[project-run]]` section 13 point 5: every check the run relies on, run once before the first item is driven; a check that does not exist yet for an asset outside the Contract scope counts as RED there) and whose fix lies outside the Contract scope is not driven to GREEN: after the pre-existing defect is filed as a todo item, design marks the item `BASELINE_RED` through an amendment (verify never edits items). `BASELINE_RED` items do not block COMPLETE and do not weaken it -- every other item still needs a RED before its GREEN, and a RED this run newly causes, or one the Contract says to fix, is never baseline. Outside a `[[project-run]]` run no item is baseline.
skills/execute-item/SKILL.md: 0. Read `README.md` to confirm what this skill is for and what "done" looks like this session. If the current task conflicts with README, stop and clarify with the user before proceeding. Inside a `[[project-run]]` run, `[[project-run]]` section 6 applies instead: record the conflict in the item, take the stricter reading and continue without asking.
skills/execute-item/SKILL.md:    - Edge cases: (a) authority and target may be the same asset — one snapshot satisfies both gates. (b) An asset name mentioned casually with no invocation verb ("I like asset-set") does NOT count as an authority — only the invocation patterns above trigger the gate. (c) If the prompt is ambiguous (an anaphoric pronoun with no named slug), ask the user to name the authority slug; do not silently skip the gate. Inside a `[[project-run]]` run, do not ask: treat every candidate slug as an authority (the stricter reading) and record that in the item (`[[project-run]]` section 6).
skills/execute-item/SKILL.md: - **Baseline RED.** An item whose check was already RED in the baseline (`[[project-run]]` section 13 point 5: every check the run relies on, run once before the first item is driven; a check that does not exist yet for an asset outside the Contract scope counts as RED there) and whose fix lies outside the Contract scope is not driven to GREEN: after the pre-existing defect is filed as a todo item, design marks the item `BASELINE_RED` through an amendment (verify never edits items). `BASELINE_RED` items do not block COMPLETE and do not weaken it -- every other item still needs a RED before its GREEN, and a RED this run newly causes, or one the Contract says to fix, is never baseline. Outside a `[[project-run]]` run no item is baseline.
skills/framework-lifecycle/README.md: - 這一輪交付的是機制骨架本身：manifest 記錄真實項目、junction 邏輯有測試覆蓋，但已於 2026-09-29 對本機正式部署路徑做過第一次真實 Install；首次從零安裝需要明確可連線的 clone URL，且 `-ManifestPath` 有 bootstrap 順序問題，說明見 `commands/framework-install.md` 與 SKILL 的 Install flow。claude-skills 側的舊副本這一輪維持不動。覆蓋 vs 移除的預設行為分流（MISMATCH/JUNCTION_MISMATCH 預設直接覆蓋，CONFLICT 才需使用者明確同意才能 `-Force`）已定案並落地在 `script/deploy-item.ps1`、`SKILL.md`、`commands/framework-install.md` 三處，不受此結論影響。
skills/framework-lifecycle/SKILL.md:   - `type: skill-setup` -- machine setup that a SKILL supplies for itself (key, connection, smoke test and the like). The entry carries only `source_subpath` (the SKILL directory inside the clone) and `setup_script` (path of the script inside that SKILL); it names no host, key or other machine value, those stay in the SKILL. The script contract: no arguments; it prints diagnostics and then, as its LAST line, one state word -- `OK`, `NEEDS_AUTH` or `UNREACHABLE`. The verified state is keyed on the SKILL's `version:` (SKILL.md frontmatter) and kept in a machine-local file `<HomeRoot>/skill-setup-state/<id>.version`, outside git. `-Op check` is read-only (never runs the script, never touches the network, writes nothing) and prints exactly one of `SOURCE_MISSING` (script or SKILL version absent) / `SETUP_NEEDED` (no record) / `SETUP_STALE` (record differs from the current SKILL version, i.e. the SKILL was upgraded) / `OK`. `-Op create` no-ops on `OK`; otherwise it runs the script with bash, echoes its output, and on a final `OK` records the SKILL version; a final `NEEDS_AUTH` / `UNREACHABLE` (or no valid state) prints `REFUSED: <state>: ...`, exit 1, records nothing -- a per-item refusal like a clone item's, which never stops the other items; no force flag.
skills/gate/SKILL.md: 2. If the current task conflicts with README, stop and clarify with the user before proceeding. Inside a `[[project-run]]` run, `[[project-run]]` section 6 applies instead: record the conflict in the item, take the stricter reading and continue without asking.
skills/gate/SKILL.md: - **Read the record**: evidence is what the item already records -- the verbatim command lines and outputs `[[project-run]]` makes the run record (`check-references.ps1`, `check-contract-ready.ps1`, each `tests/self` run, the baseline). A whole suite is never rerun to answer a question; a single point may be verified by running one command on a copy outside the work tree.
skills/gate/SKILL.md: - **The product is judged, not the wording**: the check asks whether the product meets the Contract; it does not judge how a criterion or question is worded. A wording gap belongs to the Contract review (`[[project-run]]` section 15 point 7), not to this check.
skills/gate/SKILL.md: - All `yes` -> `GATE qa PASS`; the item may be closed out (`[[project-run]]` section 9).
skills/gate/SKILL.md: - Any `no` -> `GATE qa FAIL`; the item is not DONE. What happens next -- redo only the owning branch(es), a new fresh reviewer reruns the whole check, the non-convergence stop and the handoff record -- is `[[project-run]]` section 16's, per SPEC section 5.
skills/gate/SKILL.md: - **A round with no result** is neither PASS nor FAIL: a group's subagent that is stopped, times out or is rate-limited without handing back every answer line for its questions leaves the round without a result. The main session records which groups returned nothing and why, does not count the round as a FAIL, and re-dispatches only the unanswered questions as smaller groups to new fresh subagents (answer lines already returned stand while the item and product are unchanged). Two no-result rounds in a row stop the run per `[[project-run]]` section 16.
skills/gate/SKILL.md: - **Notes never change the verdict.** The main session files each note as a separate todo item in the current project (`[[project-run]]` section 6) and records the note lines in the item next to the answer lines.
skills/gate/SKILL.md: - **A `no` that names no unmet requirement** (no quoted part of the criterion or question, or no location) is handled like an answer line that never came back: the main session does not rewrite it, files its text as a note, and re-dispatches that question alone to a new fresh subagent, passing along the evidence locations the first answer named (locations only, no narrative; SPEC section 4.2); answer lines already returned stand while the item and product are unchanged. The re-dispatch happens once per question: if the second answer is again a `no` that names no unmet requirement, it counts as an ordinary `no` (fail-closed) and `[[project-run]]` section 16 takes over.
skills/gate/SKILL.md: - The main session records the reviewer's answer lines, note lines and the verdict verbatim in the item as soon as the round returns, together with the State Tracker update (`[[project-run]]` section 10); it does not rewrite, summarize, or overrule them.
skills/gate/SKILL.md: `/gate-maintain` checks that the final check still matches the SPEC and `[[project-run]]`, and that the report slides match both. It runs after any change to this skill's Gates table, Checklist, `GATES.md` or `commands/gate-*.md`; after any change to `[[contract-plan-execute-qa-spec]]`; and after any change to `[[project-run]]`'s SKILL, README or command. The change is not finished until it reports `MAINTAIN PASS`.
skills/gate/SKILL.md: - `maintain-3`: `[[project-run]]` states nothing that a question would answer `no` for when followed, and every question's evidence is something `[[project-run]]` makes the run produce.
skills/gate/SKILL.md: 18. (2026-10-18) For every skill this run changed, do its own `SKILL.md` and `README.md` rules still hold, with its `tests/self` (if it has one) all run through? Open the diff, each changed skill's `SKILL.md`/`README.md`, the `check-references.ps1` output and the `tests/self` run outputs recorded in the item. A rule that no longer holds, a missing full run, or a test that did not pass is `no`; a test the item's baseline record (`[[project-run]]` section 13 point 5) lists as RED before the run, that is still RED and has its todo item filed, is not a test that failed this run.
skills/gate/SKILL.md: 19. (2026-10-18) Is every change inside the Contract's scope? Open the full diff of the run's commits in the target repo or asset (including its deployed copies; where the target repo forbids agent commits, the `Target diff` entry in the item's Session Log, `[[project-run]]` section 2) and compare it with the Contract. The item folder, `STATE.md`, records, and the separate todo items filed under `[[project-run]]` section 6 are not the product. Any change outside the Contract's scope is `no`.
skills/gate/SKILL.md: 2. If the current task conflicts with README, stop and clarify with the user before proceeding. Inside a `[[project-run]]` run, `[[project-run]]` section 6 applies instead: record the conflict in the item, take the stricter reading and continue without asking.
skills/gate/SKILL.md: - **Read the record**: evidence is what the item already records -- the verbatim command lines and outputs `[[project-run]]` makes the run record (`check-references.ps1`, `check-contract-ready.ps1`, each `tests/self` run, the baseline). A whole suite is never rerun to answer a question; a single point may be verified by running one command on a copy outside the work tree.
skills/gate/SKILL.md: - **The product is judged, not the wording**: the check asks whether the product meets the Contract; it does not judge how a criterion or question is worded. A wording gap belongs to the Contract review (`[[project-run]]` section 15 point 7), not to this check.
skills/gate/SKILL.md: - All `yes` -> `GATE qa PASS`; the item may be closed out (`[[project-run]]` section 9).
skills/gate/SKILL.md: - Any `no` -> `GATE qa FAIL`; the item is not DONE. What happens next -- redo only the owning branch(es), a new fresh reviewer reruns the whole check, the non-convergence stop and the handoff record -- is `[[project-run]]` section 16's, per SPEC section 5.
skills/gate/SKILL.md: - **A round with no result** is neither PASS nor FAIL: a group's subagent that is stopped, times out or is rate-limited without handing back every answer line for its questions leaves the round without a result. The main session records which groups returned nothing and why, does not count the round as a FAIL, and re-dispatches only the unanswered questions as smaller groups to new fresh subagents (answer lines already returned stand while the item and product are unchanged). Two no-result rounds in a row stop the run per `[[project-run]]` section 16.
skills/gate/SKILL.md: - **Notes never change the verdict.** The main session files each note as a separate todo item in the current project (`[[project-run]]` section 6) and records the note lines in the item next to the answer lines.
skills/gate/SKILL.md: - **A `no` that names no unmet requirement** (no quoted part of the criterion or question, or no location) is handled like an answer line that never came back: the main session does not rewrite it, files its text as a note, and re-dispatches that question alone to a new fresh subagent, passing along the evidence locations the first answer named (locations only, no narrative; SPEC section 4.2); answer lines already returned stand while the item and product are unchanged. The re-dispatch happens once per question: if the second answer is again a `no` that names no unmet requirement, it counts as an ordinary `no` (fail-closed) and `[[project-run]]` section 16 takes over.
skills/gate/SKILL.md: - The main session records the reviewer's answer lines, note lines and the verdict verbatim in the item as soon as the round returns, together with the State Tracker update (`[[project-run]]` section 10); it does not rewrite, summarize, or overrule them.
skills/gate/SKILL.md: `/gate-maintain` checks that the final check still matches the SPEC and `[[project-run]]`, and that the report slides match both. It runs after any change to this skill's Gates table, Checklist, `GATES.md` or `commands/gate-*.md`; after any change to `[[contract-plan-execute-qa-spec]]`; and after any change to `[[project-run]]`'s SKILL, README or command. The change is not finished until it reports `MAINTAIN PASS`.
skills/gate/SKILL.md: - `maintain-3`: `[[project-run]]` states nothing that a question would answer `no` for when followed, and every question's evidence is something `[[project-run]]` makes the run produce.
skills/gate/SKILL.md: 18. (2026-10-18) For every skill this run changed, do its own `SKILL.md` and `README.md` rules still hold, with its `tests/self` (if it has one) all run through? Open the diff, each changed skill's `SKILL.md`/`README.md`, the `check-references.ps1` output and the `tests/self` run outputs recorded in the item. A rule that no longer holds, a missing full run, or a test that did not pass is `no`; a test the item's baseline record (`[[project-run]]` section 13 point 5) lists as RED before the run, that is still RED and has its todo item filed, is not a test that failed this run.
skills/gate/SKILL.md: 19. (2026-10-18) Is every change inside the Contract's scope? Open the full diff of the run's commits in the target repo or asset (including its deployed copies; where the target repo forbids agent commits, the `Target diff` entry in the item's Session Log, `[[project-run]]` section 2) and compare it with the Contract. The item folder, `STATE.md`, records, and the separate todo items filed under `[[project-run]]` section 6 are not the product. Any change outside the Contract's scope is `no`.
skills/gate/SKILL.md: 2. If the current task conflicts with README, stop and clarify with the user before proceeding. Inside a `[[project-run]]` run, `[[project-run]]` section 6 applies instead: record the conflict in the item, take the stricter reading and continue without asking.
skills/gate/SKILL.md: - **Read the record**: evidence is what the item already records -- the verbatim command lines and outputs `[[project-run]]` makes the run record (`check-references.ps1`, `check-contract-ready.ps1`, each `tests/self` run, the baseline). A whole suite is never rerun to answer a question; a single point may be verified by running one command on a copy outside the work tree.
skills/gate/SKILL.md: - **The product is judged, not the wording**: the check asks whether the product meets the Contract; it does not judge how a criterion or question is worded. A wording gap belongs to the Contract review (`[[project-run]]` section 15 point 7), not to this check.
skills/gate/SKILL.md: - All `yes` -> `GATE qa PASS`; the item may be closed out (`[[project-run]]` section 9).
skills/gate/SKILL.md: - Any `no` -> `GATE qa FAIL`; the item is not DONE. What happens next -- redo only the owning branch(es), a new fresh reviewer reruns the whole check, the non-convergence stop and the handoff record -- is `[[project-run]]` section 16's, per SPEC section 5.
skills/gate/SKILL.md: - **A round with no result** is neither PASS nor FAIL: a group's subagent that is stopped, times out or is rate-limited without handing back every answer line for its questions leaves the round without a result. The main session records which groups returned nothing and why, does not count the round as a FAIL, and re-dispatches only the unanswered questions as smaller groups to new fresh subagents (answer lines already returned stand while the item and product are unchanged). Two no-result rounds in a row stop the run per `[[project-run]]` section 16.
skills/gate/SKILL.md: - **Notes never change the verdict.** The main session files each note as a separate todo item in the current project (`[[project-run]]` section 6) and records the note lines in the item next to the answer lines.
skills/gate/SKILL.md: - **A `no` that names no unmet requirement** (no quoted part of the criterion or question, or no location) is handled like an answer line that never came back: the main session does not rewrite it, files its text as a note, and re-dispatches that question alone to a new fresh subagent, passing along the evidence locations the first answer named (locations only, no narrative; SPEC section 4.2); answer lines already returned stand while the item and product are unchanged. The re-dispatch happens once per question: if the second answer is again a `no` that names no unmet requirement, it counts as an ordinary `no` (fail-closed) and `[[project-run]]` section 16 takes over.
skills/gate/SKILL.md: - The main session records the reviewer's answer lines, note lines and the verdict verbatim in the item as soon as the round returns, together with the State Tracker update (`[[project-run]]` section 10); it does not rewrite, summarize, or overrule them.
skills/gate/SKILL.md: `/gate-maintain` checks that the final check still matches the SPEC and `[[project-run]]`, and that the report slides match both. It runs after any change to this skill's Gates table, Checklist, `GATES.md` or `commands/gate-*.md`; after any change to `[[contract-plan-execute-qa-spec]]`; and after any change to `[[project-run]]`'s SKILL, README or command. The change is not finished until it reports `MAINTAIN PASS`.
skills/gate/SKILL.md: - `maintain-3`: `[[project-run]]` states nothing that a question would answer `no` for when followed, and every question's evidence is something `[[project-run]]` makes the run produce.
skills/gate/SKILL.md: 18. (2026-10-18) For every skill this run changed, do its own `SKILL.md` and `README.md` rules still hold, with its `tests/self` (if it has one) all run through? Open the diff, each changed skill's `SKILL.md`/`README.md`, the `check-references.ps1` output and the `tests/self` run outputs recorded in the item. A rule that no longer holds, a missing full run, or a test that did not pass is `no`; a test the item's baseline record (`[[project-run]]` section 13 point 5) lists as RED before the run, that is still RED and has its todo item filed, is not a test that failed this run.
skills/gate/SKILL.md: 19. (2026-10-18) Is every change inside the Contract's scope? Open the full diff of the run's commits in the target repo or asset (including its deployed copies; where the target repo forbids agent commits, the `Target diff` entry in the item's Session Log, `[[project-run]]` section 2) and compare it with the Contract. The item folder, `STATE.md`, records, and the separate todo items filed under `[[project-run]]` section 6 are not the product. Any change outside the Contract's scope is `no`.
skills/gate/SKILL.md: 2. If the current task conflicts with README, stop and clarify with the user before proceeding. Inside a `[[project-run]]` run, `[[project-run]]` section 6 applies instead: record the conflict in the item, take the stricter reading and continue without asking.
skills/gate/SKILL.md: - **Read the record**: evidence is what the item already records -- the verbatim command lines and outputs `[[project-run]]` makes the run record (`check-references.ps1`, `check-contract-ready.ps1`, each `tests/self` run, the baseline). A whole suite is never rerun to answer a question; a single point may be verified by running one command on a copy outside the work tree.
skills/gate/SKILL.md: - **The product is judged, not the wording**: the check asks whether the product meets the Contract; it does not judge how a criterion or question is worded. A wording gap belongs to the Contract review (`[[project-run]]` section 15 point 7), not to this check.
skills/gate/SKILL.md: - All `yes` -> `GATE qa PASS`; the item may be closed out (`[[project-run]]` section 9).
skills/gate/SKILL.md: - Any `no` -> `GATE qa FAIL`; the item is not DONE. What happens next -- redo only the owning branch(es), a new fresh reviewer reruns the whole check, the non-convergence stop and the handoff record -- is `[[project-run]]` section 16's, per SPEC section 5.
skills/gate/SKILL.md: - **A round with no result** is neither PASS nor FAIL: a group's subagent that is stopped, times out or is rate-limited without handing back every answer line for its questions leaves the round without a result. The main session records which groups returned nothing and why, does not count the round as a FAIL, and re-dispatches only the unanswered questions as smaller groups to new fresh subagents (answer lines already returned stand while the item and product are unchanged). Two no-result rounds in a row stop the run per `[[project-run]]` section 16.
skills/gate/SKILL.md: - **Notes never change the verdict.** The main session files each note as a separate todo item in the current project (`[[project-run]]` section 6) and records the note lines in the item next to the answer lines.
skills/gate/SKILL.md: - **A `no` that names no unmet requirement** (no quoted part of the criterion or question, or no location) is handled like an answer line that never came back: the main session does not rewrite it, files its text as a note, and re-dispatches that question alone to a new fresh subagent, passing along the evidence locations the first answer named (locations only, no narrative; SPEC section 4.2); answer lines already returned stand while the item and product are unchanged. The re-dispatch happens once per question: if the second answer is again a `no` that names no unmet requirement, it counts as an ordinary `no` (fail-closed) and `[[project-run]]` section 16 takes over.
skills/gate/SKILL.md: - The main session records the reviewer's answer lines, note lines and the verdict verbatim in the item as soon as the round returns, together with the State Tracker update (`[[project-run]]` section 10); it does not rewrite, summarize, or overrule them.
skills/gate/SKILL.md: `/gate-maintain` checks that the final check still matches the SPEC and `[[project-run]]`, and that the report slides match both. It runs after any change to this skill's Gates table, Checklist, `GATES.md` or `commands/gate-*.md`; after any change to `[[contract-plan-execute-qa-spec]]`; and after any change to `[[project-run]]`'s SKILL, README or command. The change is not finished until it reports `MAINTAIN PASS`.
skills/gate/SKILL.md: - `maintain-3`: `[[project-run]]` states nothing that a question would answer `no` for when followed, and every question's evidence is something `[[project-run]]` makes the run produce.
skills/gate/SKILL.md: 18. (2026-10-18) For every skill this run changed, do its own `SKILL.md` and `README.md` rules still hold, with its `tests/self` (if it has one) all run through? Open the diff, each changed skill's `SKILL.md`/`README.md`, the `check-references.ps1` output and the `tests/self` run outputs recorded in the item. A rule that no longer holds, a missing full run, or a test that did not pass is `no`; a test the item's baseline record (`[[project-run]]` section 13 point 5) lists as RED before the run, that is still RED and has its todo item filed, is not a test that failed this run.
skills/gate/SKILL.md: 19. (2026-10-18) Is every change inside the Contract's scope? Open the full diff of the run's commits in the target repo or asset (including its deployed copies; where the target repo forbids agent commits, the `Target diff` entry in the item's Session Log, `[[project-run]]` section 2) and compare it with the Contract. The item folder, `STATE.md`, records, and the separate todo items filed under `[[project-run]]` section 6 are not the product. Any change outside the Contract's scope is `no`.
skills/local-ai-delegate/README.md: - SKILL.md 全英文且無具體路徑／主機；script/ 下腳本為純 ASCII，機器路徑與連線值走環境變數。
skills/local-project-run/README.md: - SKILL.md 有 task.md 寫法守則：給可照抄的 regex 與完整輸入對輸出範例、產物禁止的字元 task.md 本身也不得出現、check.sh 每個失敗條件印 `[Cn] <reason>`、腳本改過 task.md 後必跑 `prl.sh lint`。
skills/local-project-run/README.md: - 本 SKILL 符合 asset-set 規範：README／USER-PROMPT／SKILL 三份必要檔齊備，SKILL.md 全英文、frontmatter 含 `version`、結尾有 `## Completion` 區塊，`script/`、`tests/` 全為純 ASCII。
skills/local-queue/README.md: - 本 skill 符合 asset-set 規範：README／USER-PROMPT／SKILL 齊備，SKILL.md 全英文、frontmatter 含 `version`、結尾有 `## Completion`；`script/`、`tests/` 全為純 ASCII。
skills/project-run/README.md: - 收尾：總檢查全部是之後跑 `check-state-items-consistency.ps1`，把 `STATE.md` 索引列移到已完成、item 改成 `done-`，再重跑一次；本次造成的 ORPHANED／DANGLING 修到沒有剩，收尾前就存在的發現另開 item
skills/project-run/README.md: - `project-run` 這個 SKILL 本身符合 asset-set 規範：README／USER-PROMPT／SKILL 三份必要檔齊備，SKILL.md 全英文撰寫、frontmatter 含 `version`、結尾有 `## Completion` 區塊
skills/project-run/SKILL.md: 2. If the current task conflicts with README, stop and clarify with the user before proceeding. Inside a `[[project-run]]` run, section 6 applies instead: record the conflict in the item, take the stricter reading and continue without asking.
skills/project-run/SKILL.md: **Out-of-scope needs.** A need outside the Contract scope, or a final-check finding that does not affect this run's result, is filed as a separate todo item in the current project (per `[[asset-set]]` project kind, indexed from `STATE.md`; before publishing the item, run `check-state-items-consistency.ps1 -ProjectPath <project-root> -FixOrphan` so its `STATE.md` row exists and is published in the same commit) and not done in this run; it does not block DONE. A check that was already RED before this run (the baseline, section 13 point 5) is such a need.
skills/project-run/SKILL.md: 1. Run `skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath <project-root>` and keep its output in the item, so pre-existing findings can be told apart from findings this run causes.
skills/project-run/SKILL.md: 1. Run `skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath <project-root>`. It reads `STATE.md`, extracts every `(items|archive)/*.md` markdown link, plus every backtick-quoted `(items|archive)/*.md` path that appears on a STATE.md table row (a line starting with `|`) -- a markdown link or a backtick-quoted path on a table row both register an item -- and compares that set against the actual files in `<project-root>/items/` and `<project-root>/archive/` -- covering both a flat file (`<dir>/<prefix>-<slug>.md`) and a folder-converted item (`<dir>/<prefix>-<slug>/item.md`), excluding any `_`-prefixed name. The flat file scan also skips a file named `README.md` (case-insensitive), because a README is not an item file; any other unlinked file is reported ORPHANED, whatever its prefix. With `-FixOrphan` the script also inserts one index row per ORPHANED file directly after the last row of the matching table -- a table is a header line, a separator line and the pipe lines under them, and the matching one is the last table that already has a row for the same `items/` or `archive/` directory -- generated in that table's own column layout (a date column gets today's date, a summary column the file's first heading, the link goes in the file column, a status column `pending` or `archived`, any other column stays empty); it prints `FIXED: <path>` and is idempotent. When no table with a header and separator row can take the row, it prints `ERROR:` and exits 1 without changing `STATE.md`; it never guesses a position.
skills/project-run/SKILL.md: - `skills/project-run/script/check-state-items-consistency.ps1` still accepts the older prefixes `contract`, `plan`, `execute` and `qa` so items named before v3.0.0 are still checked.
skills/project-run/SKILL.md: 2. If the current task conflicts with README, stop and clarify with the user before proceeding. Inside a `[[project-run]]` run, section 6 applies instead: record the conflict in the item, take the stricter reading and continue without asking.
skills/project-run/SKILL.md: 2. If the current task conflicts with README, stop and clarify with the user before proceeding. Inside a `[[project-run]]` run, section 6 applies instead: record the conflict in the item, take the stricter reading and continue without asking.
skills/qa-execution-mode/README.md: - 常駐載入與手動載入分別由獨立的 hook／command 資產提供，兩者的職責邊界記錄在 SKILL.md 的「Activation Modes」段落
skills/qa-execution-mode/archive/v1.0.0/README.md: - **Chat / Cowork**：把資料夾打包成 `.skill`（zip），從 Claude Desktop「Customize > Skills > Add」匯入。內容是同一份 SKILL.md。
skills/token-saving-check/README.md: - 機械比對先跑，exit code 就是第一題的答案：`check-state-items-consistency.ps1` 無 ORPHANED／DANGLING、SPEC 與 items 內的相對連結都指到存在的檔案、SPEC 的 `upstream:` 版本行與部署版本一致
skills/token-saving-check/SKILL.md: 2. If the current task conflicts with README, stop and clarify with the user before proceeding. Inside a `[[project-run]]` run, `[[project-run]]` section 6 applies instead: record the conflict in the item, take the stricter reading and continue without asking.
skills/token-saving-check/SKILL.md: The single authority is the token-saving project's `SPEC.md`. Questions come from the SPEC's hard rules and from nothing else; a gap in the check is fixed by amending the SPEC and then this table, never by an ad hoc question. This skill does not restate the SPEC's rules, it only points at the sections. For `[[project-run]]` and `[[local-ai-delegate]]` the SPEC defers to their current SKILL; where the SPEC and a SKILL disagree, the SKILL wins and the SPEC is what gets fixed.
skills/token-saving-check/SKILL.md: - the state-items consistency script of `[[project-run]]` reports no ORPHANED or DANGLING row;
skills/token-saving-check/SKILL.md: - `ts-2` .. `ts-9` are answered by a fresh, read-only subagent that took no part in the change under review. It gets locations only (the SPEC copy, `STATE.md`, the items, the deployed `[[project-run]]`, `[[local-queue]]`, `[[local-project-run]]`, `[[local-ai-delegate]]` and `[[asset-set]]` files, this skill's questions, the script output, the deck and sheet snapshots) and no narrative or summary of the change. It only reads; it changes nothing.
skills/token-saving-check/SKILL.md: 2. If the current task conflicts with README, stop and clarify with the user before proceeding. Inside a `[[project-run]]` run, `[[project-run]]` section 6 applies instead: record the conflict in the item, take the stricter reading and continue without asking.
skills/token-saving-check/SKILL.md: The single authority is the token-saving project's `SPEC.md`. Questions come from the SPEC's hard rules and from nothing else; a gap in the check is fixed by amending the SPEC and then this table, never by an ad hoc question. This skill does not restate the SPEC's rules, it only points at the sections. For `[[project-run]]` and `[[local-ai-delegate]]` the SPEC defers to their current SKILL; where the SPEC and a SKILL disagree, the SKILL wins and the SPEC is what gets fixed.
skills/token-saving-check/SKILL.md: - the state-items consistency script of `[[project-run]]` reports no ORPHANED or DANGLING row;
skills/token-saving-check/SKILL.md: - `ts-2` .. `ts-9` are answered by a fresh, read-only subagent that took no part in the change under review. It gets locations only (the SPEC copy, `STATE.md`, the items, the deployed `[[project-run]]`, `[[local-queue]]`, `[[local-project-run]]`, `[[local-ai-delegate]]` and `[[asset-set]]` files, this skill's questions, the script output, the deck and sheet snapshots) and no narrative or summary of the change. It only reads; it changes nothing.
skills/token-saving-check/SKILL.md: 2. If the current task conflicts with README, stop and clarify with the user before proceeding. Inside a `[[project-run]]` run, `[[project-run]]` section 6 applies instead: record the conflict in the item, take the stricter reading and continue without asking.
skills/token-saving-check/SKILL.md: The single authority is the token-saving project's `SPEC.md`. Questions come from the SPEC's hard rules and from nothing else; a gap in the check is fixed by amending the SPEC and then this table, never by an ad hoc question. This skill does not restate the SPEC's rules, it only points at the sections. For `[[project-run]]` and `[[local-ai-delegate]]` the SPEC defers to their current SKILL; where the SPEC and a SKILL disagree, the SKILL wins and the SPEC is what gets fixed.
skills/token-saving-check/SKILL.md: - the state-items consistency script of `[[project-run]]` reports no ORPHANED or DANGLING row;
skills/token-saving-check/SKILL.md: - `ts-2` .. `ts-9` are answered by a fresh, read-only subagent that took no part in the change under review. It gets locations only (the SPEC copy, `STATE.md`, the items, the deployed `[[project-run]]`, `[[local-queue]]`, `[[local-project-run]]`, `[[local-ai-delegate]]` and `[[asset-set]]` files, this skill's questions, the script output, the deck and sheet snapshots) and no narrative or summary of the change. It only reads; it changes nothing.
skills/token-saving-check/SKILL.md: 2. If the current task conflicts with README, stop and clarify with the user before proceeding. Inside a `[[project-run]]` run, `[[project-run]]` section 6 applies instead: record the conflict in the item, take the stricter reading and continue without asking.
skills/token-saving-check/SKILL.md: The single authority is the token-saving project's `SPEC.md`. Questions come from the SPEC's hard rules and from nothing else; a gap in the check is fixed by amending the SPEC and then this table, never by an ad hoc question. This skill does not restate the SPEC's rules, it only points at the sections. For `[[project-run]]` and `[[local-ai-delegate]]` the SPEC defers to their current SKILL; where the SPEC and a SKILL disagree, the SKILL wins and the SPEC is what gets fixed.
skills/token-saving-check/SKILL.md: - the state-items consistency script of `[[project-run]]` reports no ORPHANED or DANGLING row;
skills/token-saving-check/SKILL.md: - `ts-2` .. `ts-9` are answered by a fresh, read-only subagent that took no part in the change under review. It gets locations only (the SPEC copy, `STATE.md`, the items, the deployed `[[project-run]]`, `[[local-queue]]`, `[[local-project-run]]`, `[[local-ai-delegate]]` and `[[asset-set]]` files, this skill's questions, the script output, the deck and sheet snapshots) and no narrative or summary of the change. It only reads; it changes nothing.
```

run-self-tests (project-run, published F e9fd0f7):

```
powershell -NoProfile -File skills/execute-item/script/run-self-tests.ps1 -AssetPath skills/project-run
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
GREEN self-test-contract-review-verdict.ps1
GREEN self-test-oneshot-repeatable-routing.ps1
GREEN self-test-patch-respects-contract-no-change-list.ps1
GREEN self-test-scope-askuserquestion.ps1
GREEN self-test-single-flow-guard.ps1
GREEN self-test-skill-md-documents-backtick-registration.ps1
GREEN self-test-skill-md-documents-consistency-check.ps1
GREEN self-test-skill-md-documents-readme-exclusion.ps1
GREEN self-test-skill-section3-references-script.ps1
SELF-TESTS: run=154 green=154 red=0
```

### Final check round 1 (2026-10-22; fresh groups qa-15.1 to 15.4, qa-15.5 to 15.11, qa-16 to 20)

```text
qa-15.1 | yes | evidence: item.md `## Consistency runs` (synology-agent-script-maintain run, exit=0, no output); my rerun of F/skills/project-run/script/check-state-items-consistency.ps1 on P exited 0 with no output | deviation:
qa-15.2 | yes | evidence: P/STATE.md (I parsed it). All 29 paths under `## 搬移清單` appear exactly once, inside the `## 待辦索引表` table, each with non-empty date and summary cells. There are 0 `|` lines after `## 範疇`. The heading says 84 and the table has 84 data rows. | deviation:
qa-15.3 | yes | evidence: item.md Session Log RED/GREEN line (new script GREEN, 06b15e2 script RED); my reruns: new script gave `GREEN: ...` with exit 0, and the 06b15e2 script (via `git show`) gave `RED: headerless row not reported MISPLACED...` with exit 1 | deviation:
qa-15.4 | yes | evidence: F/skills/project-run/tests/self/self-test-check-state-items-consistency-misplaced.ps1 (the criterion 4 block). On the `headerless` fixture it requires exit 1 and `MISPLACED: items/todo-b-20260101.md`, and fails if the in-table `todo-a` row is reported. On the `clean` fixture it requires exit 0 with no `MISPLACED`. The fixture copies are made via Copy-Fixture. | deviation:
qa-15.5 | yes | evidence: F/skills/project-run/tests/self/self-test-check-state-items-consistency-misplaced.ps1 lines 29-47 (reran, exit 0, GREEN line); fixture tests/fixtures/check-state-items-consistency-misplaced/layout-orphan/STATE.md (日期/摘要/檔案 table plus a headerless row after `## 範疇`) | deviation:
qa-15.6 | yes | evidence: same self-test lines 49-56 (reran, exit 0, GREEN); fixture no-table/STATE.md (only a headerless pipe row) | deviation:
qa-15.7 | yes | evidence: item.md `## Baseline` (143 of 144 green at 06b15e2, red = cov-asset-set-34 only) and `## 總檢查前的記錄` run-self-tests output (`SELF-TESTS: run=154 green=154 red=0`, `GREEN self-test-check-state-items-consistency-misplaced.ps1`) | deviation:
qa-15.8 | yes | evidence: F/skills/project-run/SKILL.md lines 121-123 (section 11: `MISPLACED:` printed for rows outside every table, `-FixOrphan` inserts into the matching table in its column layout, `ERROR:` with exit 1 and no change to STATE.md, never guesses); lines 104 and README.md:17 mention only ORPHANED/DANGLING for this run and do not conflict | deviation:
qa-15.9 | yes | evidence: S/project/synology-agent-script-maintain/STATE.md line 262 (the `-FixOrphan` step is kept, and now says the row lands inside `## 待辦索引表` and that a `MISPLACED:` row exits 1); `git diff` of STATE.md between S-base and S-final shows no other change in `## 新項目記錄方式` | deviation:
qa-15.10 | no | evidence: `git -C F diff --name-only 06b15e2 e9fd0f73f0ed6dce1d166d83ff0ec47c7269747b` (F-final is in item.md State Tracker); `git log 06b15e2..e9fd0f7` shows 7 commits | deviation: Criterion 10 requires the diff "lists only paths under" the script, SKILL.md, the new self-test and the fixtures dir. The actual list also includes commands/token-saving-check.md, skills/asset-set/*, skills/project-run/README.md, skills/project-run/USER-PROMPT.md, skills/project-run/script/check-contract-review.ps1, skills/token-saving-check/*, cov-project-run-bullets.txt and eight self-test-contract-review-*.ps1 files. They come from peer commits 45f5e01 through f99300b that landed between 06b15e2 and the run's commit. The run's own commit e9fd0f7 touches only allowed paths (`git diff --name-only e9fd0f7^ e9fd0f7`), but the Contract's fixed 06b15e2 baseline does not match.
qa-15.11 | yes | evidence: `git -C S diff --name-only 28d0982 d00fd8c` lists STATE.md, the item folder (item.md, history.md, execution/*) with the old flat item file, and the three todos under `## 本次補登的待辦`; `git diff 28d0982 d00fd8c -- items/todo-fixorphan-flat-history-collides-with-section12-20261022.md` is empty | deviation:
qa-16 | yes | evidence: item.md:86-96 (9-row correspondence table; row 6 marked out of scope with the reason "選題理由，不是要求"; the other rows point to criteria 1-11), item.md:234-237 (`check-contract-ready.ps1` output: GREEN, 11 criteria, 9 rows) | deviation:
qa-17 | yes | evidence: item.md:213-216 (branch table: b1 and b2, both COMPLETE), C:/Users/rumilu/.claude/executions/_audit.log lines 19-20 (COMPLETE records for `exec-20261022-state-pending-rows-b1` and `-b2`) | deviation:
qa-18 | yes | evidence: `git -C F diff e9fd0f7~1 e9fd0f7` (only skill changed is project-run; SKILL.md bumped to v3.8.1 with section 11 updated and no sentence contradicted), item.md:239-243 (`check-references.ps1` exit 0), item.md:429-587 (`run-self-tests`: run=154 green=154 red=0, new misplaced test GREEN) | deviation:
qa-19 | yes | evidence: `git -C F diff --stat e9fd0f7~1 e9fd0f7` (15 files: only `check-state-items-consistency.ps1`, `SKILL.md`, the new misplaced self-test and its fixtures), `git -C S diff --name-only 28d0982 d00fd8c` (only `P/STATE.md`, this item in folder form, and the three todo items listed under `## 本次補登的待辦`; the flat-history todo is untouched) | deviation:
qa-20 | yes | evidence: P/STATE.md:208 (row inside `## 待辦索引表`, which starts at line 155, linking `items/todo-state-pending-rows-outside-pending-table-20261022/item.md`, which exists in folder form; the item's prefix is `todo-`, matching its place in the pending table), P/STATE.md:240-242 (rows for the three todo items this run filed, links to existing files) | deviation:
note: `git -C F diff --name-only 06b15e2 e9fd0f7` lists many paths beyond the four Contract criterion 10 allows, such as asset-set, token-saving-check and the contract-review tests. Those come from other sessions' commits between 06b15e2 and e9fd0f7. This run's own commit e9fd0f7 touched only allowed paths, so I answered qa-19 yes and left criterion 10 to qa-15.10.
note: qa-15.10 fails only because 06b15e2 is a fixed base while F kept moving. The item's State Tracker records no F-base for the run (criterion 11 has S-base, criterion 10 has none), so the Contract could not hold literally. The review rounds flagged the moving-base problem for criterion 10, and the Contract keeps the `06b15e2` form.
```

GATE qa FAIL

- To-do: qa-15.10 -- the fixed F base 06b15e2 in criterion 10 was passed by peer commits; owning step: the Contract wording of the base (no branch). Action: criterion 10 amended to a stored F-base (history.md, Contract v7), fresh Contract review, then the whole final check rerun with new fresh agents.

### Final check round 2 (2026-10-22; fresh groups qa-15.1 to 15.4, qa-15.5 to 15.11, qa-16 to 20; after Contract v8)

```text
qa-15.1 | yes | evidence: item.md `## Consistency runs` (project/synology-agent-script-maintain, no output, exit=0, command stored); my rerun of F/skills/project-run/script/check-state-items-consistency.ps1 on P exited 0 with no output | deviation:
qa-15.2 | yes | evidence: P/STATE.md checked by script: all 29 paths of `## 搬移清單` appear exactly once, each on a row in the `## 待辦索引表` table with non-empty date and summary cells; no `|` line after `## 範疇`; heading says 84 and the table has 84 data rows | deviation:
qa-15.3 | yes | evidence: item.md Session Log line 249 (new script GREEN; 06b15e2 script "RED: headerless row not reported MISPLACED with exit 1. exit=0"); item.md line 578 (`GREEN self-test-check-state-items-consistency-misplaced.ps1`); my rerun of F/skills/project-run/tests/self/self-test-check-state-items-consistency-misplaced.ps1 gave a GREEN line and exit 0. I did not rerun the 06b15e2 script. | deviation:
qa-15.4 | yes | evidence: F/skills/project-run/tests/self/self-test-check-state-items-consistency-misplaced.ps1 lines 20-27. The headerless fixture must give exit 1 and `MISPLACED: items/todo-b-20260101.md`. It fails if the in-table row todo-a is reported. The clean-table fixture must give exit 0 with no MISPLACED. | deviation:
qa-15.5 | yes | evidence: F/skills/project-run/tests/self/self-test-check-state-items-consistency-misplaced.ps1 (layout-orphan block; I reran it: GREEN, exit 0); fixture tests/fixtures/check-state-items-consistency-misplaced/layout-orphan/STATE.md (日期/摘要/檔案 table plus a headerless row after `## 範疇`). The test asserts the new row sits directly after the last data row, has 3 cells (date, summary, link in the 檔案 column), and that a second `-FixOrphan` run leaves the bytes unchanged. | deviation:
qa-15.6 | yes | evidence: same self-test, no-table block (requires an `ERROR:` line, exit 1 and byte-identical STATE.md); fixture no-table/STATE.md (only a headerless pipe row). | deviation:
qa-15.7 | yes | evidence: item.md `## Baseline` (143 of 144 green at 06b15e2, the one red is cov-asset-set-34) and item.md `## 總檢查前的記錄` run-self-tests record (`SELF-TESTS: run=154 green=154 red=0`, which includes the new misplaced self-test). I did not rerun the suite. | deviation:
qa-15.8 | yes | evidence: F/skills/project-run/SKILL.md lines 121-123. Section 11 says `MISPLACED:` is printed and the script exits non-zero on such rows, `-FixOrphan` inserts into the matching table in that table's column layout, and it prints `ERROR:` and exits 1 without changing STATE.md when no table fits. The `git diff f99300b e9fd0f7` of SKILL.md shows only the version bump and sections 11.1-11.3 changed. SKILL.md line 82 and README.md say nothing that contradicts this; README only names ORPHANED/DANGLING. | deviation:
qa-15.9 | yes | evidence: S/project/synology-agent-script-maintain/STATE.md `## 新項目記錄方式` (line 262): the `-FixOrphan` step is kept and now says the row lands in `## 待辦索引表` or the matching done table, in the 日期／摘要／檔案 layout. The `git diff` of STATE.md from S-base to S-final shows only that bullet changed in the section. | deviation:
note: the bullet also adds that `MISPLACED:` exits 1 and that `ERROR:` leaves the file unchanged. Both are consistent with the script and Contract, so I read them as part of the "now also says" change.
qa-15.10 | yes | evidence: `git -C F diff --name-only f99300b e9fd0f7` lists only skills/project-run/SKILL.md, skills/project-run/script/check-state-items-consistency.ps1, skills/project-run/tests/self/self-test-check-state-items-consistency-misplaced.ps1 and files under skills/project-run/tests/fixtures/check-state-items-consistency-misplaced/. | deviation:
qa-15.11 | yes | evidence: `git -C S diff --name-only 28d0982 d00fd8c` lists P/STATE.md, the three `P/items/todo-*` files named under `## 本次補登的待辦` (baseline-red, misplaced-wording, space-install-orphaned), and this item (flat file deleted, folder-form item.md, history.md and execution/*). The diff of `todo-fixorphan-flat-history-collides-with-section12-20261022.md` is empty. | deviation:
qa-16 | yes | evidence: item.md:86-96 (9-row correspondence table; row 6 marked out of scope with the reason "選題理由，不是要求"; the other rows point to criteria 1-11), item.md:258-262 (`check-contract-ready.ps1` output: GREEN, 11 criteria, 9 rows) | deviation:
qa-17 | yes | evidence: item.md State Tracker branch table (b1 and b2, both COMPLETE), C:/Users/rumilu/.claude/executions/_audit.log lines 19-20 (COMPLETE records for exec-20261022-state-pending-rows-b1 and -b2) | deviation:
qa-18 | yes | evidence: the changed skill is project-run only. `git -C F diff --name-only f99300b e9fd0f7` shows SKILL.md changed and README.md untouched. SKILL.md section 11 describes MISPLACED, the matching-table insert and the ERROR exit, and I found no contradiction with README.md:424. The item's recorded `check-references.ps1` run exited 0, and the recorded `run-self-tests` run reads `SELF-TESTS: run=154 green=154 red=0` with the new misplaced self-test GREEN. | deviation:
qa-19 | yes | evidence: `git -C F diff --name-only f99300b e9fd0f7` lists only check-state-items-consistency.ps1, SKILL.md, the new self-test and the fixtures dir. `git -C S diff --name-only 28d0982 d00fd8c` lists only P/STATE.md, this item in folder form (the old flat file is replaced by the folder), and the three todo items under `## 本次補登的待辦`. The flat-history todo is not in the diff. | deviation:
note: item.md holds no standalone block of the user's verbatim instruction; the instruction sentences appear only as quoted fragments in the correspondence table. Rows 6 and 9 are shortened (row 6 with "……") or merged. I judged qa-16 against the table text as the record of the instruction.
qa-20 | yes | evidence: P/STATE.md:208 (row inside `## 待辦索引表`, which starts at line 155; it links items/todo-state-pending-rows-outside-pending-table-20261022/item.md, which exists in folder form with a `todo-` prefix matching the pending table), P/STATE.md:240-242 (rows for the three todos this run filed, each linking an existing file) | deviation:
```

GATE qa PASS

- Notes filed as todos (do not block DONE): todo-gate-qa-verbatim-instruction-block-missing-in-item-20261022, todo-gate-qa-note-state-bullet-extra-wording-20261022.

### /gate-maintain (2026-10-22, after the project-run SKILL change)

```text
maintain-1 | yes | evidence: check-gate-maintain.ps1 -RepoRoot F -SpecPath <fresh SPEC copy> exit 0 ("OK: gate table, deployed commands, SPEC citations, item format and numbering agree") | deviation:
maintain-2 | yes | evidence: gate/SKILL.md:96-101 and GATES.md:7-12 against spec.md:78-84; 6 rows (Q15 plus Q16-Q20), none added or skipped | deviation:
maintain-3 | yes | evidence: project-run/SKILL.md:41, :113, :148, :153, :162-164, :194-202; no rule a question would answer no for when followed | deviation:
maintain-4 | yes | evidence: gate/SKILL.md:96-101 each question names its evidence; :47 bans "not applicable" | deviation:
maintain-5 | yes | evidence: build.js:8-17 map and slide text :24-246 match spec.md and gate/SKILL.md; build source fetched fresh | deviation: (not a "no") build.js:73 says the verbatim instruction is stored in items/todo-<slug>.md; project-run/SKILL.md:129-131 moves it into the item folder after the Contract commit, so the slide is accurate for the kickoff moment only.
```

MAINTAIN PASS

### /asset-set on project-run (2026-10-22, after the SKILL change)

- Structure: kind functional, version bumped to v3.8.1; the SKILL text added by e9fd0f7 has no non-ASCII bytes (English only); the changed script and self-test have 0 non-ASCII bytes (fixtures are STATE.md data files, not scripts).
- Related-asset sync: commands/project-run.md is byte-equal to its deployed copy and names no changed behaviour; README.md names only ORPHANED/DANGLING (qa-15.8 read it, no conflict). Deployed skill dir is a symlink to F, so no copy can drift.
- Content responsibility / refactor trigger: not needed (the change is a script, its test and SKILL section 11 only).
- Upload path: F is a plain copy published through the S backend (sync-upload-ahead); arrival verified earlier against upstream e9fd0f7.
- USER-PROMPT.md: not appended; Contract criterion 10 allows only the script, SKILL.md, the new self-test and fixtures, so appending would leave the Contract scope. Filed no todo: the item itself holds the user's words.

### Closeout (2026-10-22)

- Before: `check-state-items-consistency.ps1 -ProjectPath project/synology-agent-script-maintain` exit 0, no output.
- Item renamed todo- to done- and moved to `archive/done-state-pending-rows-outside-pending-table-20261022/`; its STATE.md row moved from the pending table (86 to 85) to the completed table (129 to 130).
- After: same command exit 0, no output (no ORPHANED, DANGLING or MISPLACED).

### Post-closeout consistency run on the published tree (2026-10-22)

- Published as aba3d0f (verify-published: contained in origin/master d279f6c, which peers have since advanced).
- Published STATE.md (read at origin/master): `## 已完成索引表（130 項）`, `## 待辦索引表（85 項）`, one row linking `archive/done-state-pending-rows-outside-pending-table-20261022/item.md`, no row left for the todo path, 0 `|` lines after `## 範疇`.
- `check-state-items-consistency.ps1 -ProjectPath project/synology-agent-script-maintain` on the tree that was published: exit 0, no output.
