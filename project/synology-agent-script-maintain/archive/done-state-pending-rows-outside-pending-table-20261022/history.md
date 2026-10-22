## Contract v1 (superseded after review round 1: criteria 7, 10, 11 amended)

### Contract v1

**Goal**: `check-state-items-consistency.ps1 -FixOrphan` 一律把補登列插進 `STATE.md` 內帶表頭的索引表、照該表欄位格式產生（找不到帶表頭的表就報錯、不改檔），一致性檢查會回報不在任何帶表頭的表內、連到 `items/` 的列，並把本專案 `STATE.md` 檔尾那批表外列收進待辦索引表。

**Acceptance criteria** (S = the agent-space-rumi checkout this run commits in, F = the agent-framework clone `skills/project-run` belongs to; the paths of both are recorded in the item's Session Log; P = `S/project/synology-agent-script-maintain`)

1. `powershell -NoProfile -File F/skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath P` exits 0 and its output has no `MISPLACED:` line.
2. Every item path listed under `## 搬移清單` of this item appears in `P/STATE.md` exactly once, on a row inside the table under the heading `## 待辦索引表`, with a non-empty date cell and a non-empty summary cell; `P/STATE.md` has no line starting with `|` after the `## 範疇` heading; and the number in the `## 待辦索引表（N 項）` heading equals the data-row count of that table.
3. A new self-test `F/skills/project-run/tests/self/self-test-check-state-items-consistency-misplaced.ps1` exits 0 with a `GREEN` line; against the script as it was at agent-framework commit 06b15e2 (taken from `git show 06b15e2:skills/project-run/script/check-state-items-consistency.ps1`) the same test exits non-zero, and both runs are recorded in the item.
4. The new self-test asserts, on a copied fixture, that the changed script prints `MISPLACED: items/<file>` and exits 1 for an `items/` row that sits in a line block with no header and separator row, and does not print it for rows inside a table with a header.
5. The new self-test asserts, on a copied fixture whose table is `日期／摘要／檔案` and which also has a headerless block of rows after it, that `-FixOrphan` puts the new row inside that table (directly after its last data row), with a date cell, a summary cell and the link in the 檔案 column, and a second run changes nothing.
6. The new self-test asserts, on a copied fixture with no table that has a header and separator row, that `-FixOrphan` prints a line starting with `ERROR:`, exits 1, and leaves `STATE.md` byte-for-byte unchanged.
7. `run-self-tests.ps1 -AssetPath F/skills/project-run` (the execute-item script) run after the change: every test that is `GREEN` in the baseline record of this item is `GREEN`, and the new self-test is `GREEN`.
8. `F/skills/project-run/SKILL.md` section 11 states that the consistency script prints `MISPLACED:` for such rows and that `-FixOrphan` inserts into the matching table in its column layout and errors without changing the file when no such table exists, and no pre-existing sentence of `SKILL.md` or `README.md` of `project-run` is contradicted (the final-check agent reads both and answers yes).
9. `P/STATE.md` section `## 新項目記錄方式` still tells the `-FixOrphan` step and now also says the row lands inside `## 待辦索引表`; no other sentence of that section changes meaning.
10. `git -C F diff --name-only 06b15e2 HEAD` lists only paths under `skills/project-run/script/check-state-items-consistency.ps1`, `skills/project-run/SKILL.md`, `skills/project-run/tests/self/self-test-check-state-items-consistency-misplaced.ps1` and `skills/project-run/tests/fixtures/check-state-items-consistency-misplaced/`.
11. `git -C S diff --name-only 696c20e HEAD` lists only `P/STATE.md` and this item (folder form, or after closeout under `P/archive/`), and the diff of `P/items/todo-fixorphan-flat-history-collides-with-section12-20261022.md` is empty.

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



## Contract v3 (2026-10-22) -- superseded criterion 11 (amended to allow section 6 todo files)

11. `git -C S diff --name-only 696c20e <S-final>` (`<S-final>` = the commit hash on the line starting `S-final:` in this item's Session Log, which is this run's own last commit in S's worktree, not a moving branch head) lists only `P/STATE.md` and this item (folder form, or after closeout under `P/archive/`), and the diff of `P/items/todo-fixorphan-flat-history-collides-with-section12-20261022.md` is empty.


## Contract v4 (2026-10-22) -- superseded criterion 11 (v3 text; amended to pin the allowed todo files to a stored list)

11. `git -C S diff --name-only 696c20e <S-final>` (`<S-final>` = the commit hash on the line starting `S-final:` in this item's Session Log, which is this run's own last commit in S's worktree, not a moving branch head) lists only `P/STATE.md`, this item (folder form, or after closeout under `P/archive/`) and new `P/items/todo-*.md` files this run filed under section 6, and the diff of `P/items/todo-fixorphan-flat-history-collides-with-section12-20261022.md` is empty.


## Contract v5 (2026-10-22) -- superseded criterion 1

1. `powershell -NoProfile -File F/skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath P` exits 0 and its output has no `MISPLACED:` line.


## Contract v6 (2026-10-22) -- superseded criterion 11 (v5 text; the base 696c20e is replaced by a stored S-base because peers published to the same repo before this run could publish)

11. `git -C S diff --name-only 696c20e <S-final>` (`<S-final>` = the hash on the line starting `S-final:` in this item's Session Log, this run's own last commit in S's worktree) lists only `P/STATE.md`, this item (folder form, or under `P/archive/` after closeout) and the `P/items/` files listed under `## 本次補登的待辦` of this item, and the diff of `P/items/todo-fixorphan-flat-history-collides-with-section12-20261022.md` is empty.

## Contract v7 (2026-10-22) -- superseded criterion 10 (the fixed base 06b15e2 was passed by peer commits to F before this run committed; the final check answered no on it in round 1; the base is now a stored F-base)

10. `git -C F diff --name-only 06b15e2 <F-final>` (`<F-final>` = the commit hash on the line starting `F-final:` in this item's Session Log, fixed at the end of the run) lists only paths under `skills/project-run/script/check-state-items-consistency.ps1`, `skills/project-run/SKILL.md`, `skills/project-run/tests/self/self-test-check-state-items-consistency-misplaced.ps1` and `skills/project-run/tests/fixtures/check-state-items-consistency-misplaced/`.

Amended Contract sha256: 72a1f456bd17c460c791df028afb69ffbf98bfff08c3255a2782e74efd415ce9

## Contract v8 (2026-10-22) -- superseded criterion 10. (location of the stored hashes: the lines are under State Tracker, not Session Log)

10. `git -C F diff --name-only <F-base> <F-final>` (`<F-base>`, `<F-final>` = the hashes on the lines starting `F-base:`, `F-final:` in this item's Session Log) lists only paths under `skills/project-run/script/check-state-items-consistency.ps1`, `skills/project-run/SKILL.md`, `skills/project-run/tests/self/self-test-check-state-items-consistency-misplaced.ps1` and `skills/project-run/tests/fixtures/check-state-items-consistency-misplaced/`.

## Contract v8 (2026-10-22) -- superseded criterion 11. (location of the stored hashes: the lines are under State Tracker, not Session Log)

11. `git -C S diff --name-only <S-base> <S-final>` (hashes on the lines starting `S-base:` and `S-final:` in this item's Session Log: the upstream tip this run sits on, and this run's last commit in S) lists only `P/STATE.md`, this item (folder form, or under `P/archive/` after closeout) and the `P/items/` files listed under `## 本次補登的待辦` of this item, and the diff of `P/items/todo-fixorphan-flat-history-collides-with-section12-20261022.md` is empty.

Amended Contract sha256: 212d3abdcd40b4bdf49bb6c5dd4bcf671ccd807db57428d464c0a2244307a798
