# History

## Superseded Contract v1 (replaced after Contract review round 1: criteria 2 and 8 reworded)

## Contract

**Goal**: `check-state-items-consistency.ps1` compares the number in a `（N 項）` table heading of `STATE.md` with the data-row count of the table under it and prints `COUNT-MISMATCH: <heading> header=N rows=M` with exit 1 on a difference; `-FixOrphan` rewrites that N to the row count (after inserting rows, and also when a count is wrong with nothing to insert); the self-test and the run on this project prove it.

**Acceptance criteria** (S = the agent-space-rumi checkout this run commits in, F = the agent-framework clone `skills/project-run` belongs to; the paths of both are recorded in the item's Session Log; P = `S/project/synology-agent-script-maintain`)

1. `powershell -NoProfile -File F/skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath P` exits 0 and prints no `COUNT-MISMATCH` line, and the command with its full output is stored under `## Consistency runs` of this item.
2. In `P/STATE.md` the number in `## 已完成索引表（N 項）` equals the data-row count of the table under it and the number in `## 待辦索引表（N 項）` equals the data-row count of the table under it, after this item's own row has moved to the completed table.
3. A new self-test `F/skills/project-run/tests/self/self-test-check-state-items-consistency-count.ps1` exits 0 with a `GREEN` line; against the script as it was at agent-framework commit e700fda (taken from `git show e700fda:skills/project-run/script/check-state-items-consistency.ps1`) the same test exits non-zero, and both runs are recorded in the item.
4. The new self-test asserts, on a copied fixture, that a table whose heading says `（3 項）` over two data rows makes the script print `COUNT-MISMATCH:` with `header=3` and `rows=2` and exit 1, and that a fixture whose headings match prints no `COUNT-MISMATCH` and exits 0.
5. The new self-test asserts, on a copied fixture with a heading that carries no `（N 項）`, that nothing is reported for that table.
6. The new self-test asserts, on a copied fixture with an orphan item and a correct heading count, that `-FixOrphan` inserts the row and raises N by one so the heading equals the data-row count, and that a second `-FixOrphan` leaves `STATE.md` byte-for-byte unchanged.
7. The new self-test asserts, on a copied fixture with a wrong count and nothing to insert, that `-FixOrphan` rewrites N to the data-row count, prints a line starting with `FIXED-COUNT:`, exits 0, and changes nothing else in `STATE.md`.
8. `run-self-tests.ps1 -AssetPath F/skills/project-run` (the execute-item script) run after the change: every test that is `GREEN` in the record under this item's `## Baseline` heading is `GREEN`, and the new self-test is `GREEN`.
9. `F/skills/project-run/SKILL.md` section 11 states the `COUNT-MISMATCH:` line and its exit 1, which tables are compared, and that `-FixOrphan` also rewrites N and prints `FIXED-COUNT:`; the `version` line of that file is raised by one patch step; and no pre-existing sentence of `SKILL.md` or `README.md` of `project-run` is contradicted (the final-check agent reads both and answers yes).
10. `P/STATE.md` section `## 新項目記錄方式` still tells the `-FixOrphan` step and now also says the heading counts are checked (`COUNT-MISMATCH:`) and rewritten by it; no other sentence of that section changes meaning.
11. `git -C S diff --name-only <S-base> <S-final>` lists no path under `skill/auto-project-run/`, and a todo item for the `archive_item.py` count gap exists under `P/items/` with its own `P/STATE.md` row.
12. `git -C F diff --name-only <F-base> <F-final>` (`<F-base>`, `<F-final>` = the hashes after the keys on the lines starting `F-base:`, `F-final:` in this item's `## State Tracker`) lists only paths from this set: `skills/project-run/script/check-state-items-consistency.ps1`, `skills/project-run/SKILL.md`, `skills/project-run/README.md`, `skills/project-run/USER-PROMPT.md`, `skills/project-run/SKILL.md.basehash`, `skills/project-run/USER-PROMPT.md.basehash`, and the test paths of criterion 13.
13. The test paths allowed in the `F-base`..`F-final` diff are `skills/project-run/tests/self/self-test-check-state-items-consistency-count.ps1` and paths under `skills/project-run/tests/fixtures/check-state-items-consistency-count/`.
14. `git -C S diff --name-only <S-base> <S-final>` (hashes on the lines starting `S-base:` and `S-final:` in this item's `## State Tracker`) lists only `P/STATE.md`, this item (folder form, or under `P/archive/` after closeout) and the `P/items/` files listed under `## 本次補登的待辦` of this item.

**Post-closeout verification**: the item's `done-` rename, `STATE.md` move and archiving; publishing S and F to NAS; the consistency script run against the published `P` exits 0 with no `COUNT-MISMATCH`.

| # | verbatim sentence | pointer |
|---|---|---|
| 1 | 讓 STATE.md 表頭「（N 項）」計數不再靠人手維護 | 1, 2, 7 |
| 2 | project-run 的 check-state-items-consistency.ps1 對表頭含「（N 項）」的表比對 N 與表內 item 列數，不符時回報（例如 COUNT-MISMATCH: <表頭> header=N rows=M，exit 1） | 3 to 5 |
| 3 | -FixOrphan 補列後同步更新 N | 6, 7 |
| 4 | auto-project-run 的 archive_item.py 搬列時同步更新兩張表的 N（依其 SKILL 規則修 task 重新產生，不手改函式） | 範圍外：Plan 擇一選了方向 1，helper 不改（見 Plan choice），缺口另開 todo；對應 11 |
| 5 | 或改為拿掉表頭計數由腳本輸出（Plan 擇一） | 範圍外：同上，擇一未選此向 |
| 6 | 驗收：新增的 self-test 案例 GREEN、對本專案跑一致性檢查 exit 0 且無 COUNT-MISMATCH | 1, 3, 8 |
| 7 | 核心運作文件：STATE.md（「待辦索引表」「已完成索引表」與「新項目記錄方式」段）與 skills/project-run/SKILL.md（consistency 腳本相關段落），item 舊描述與它衝突時以它為準 | 2, 9, 10 |
| 8 | 選這項的原因：……範圍是一支腳本＋一個 helper＋測試，驗收是腳本輸出與 self-test 結果 | 範圍外：選題理由，不是要求（helper 部分見第 4 列） |
| 9 | 記得我們的處理原則／而且我們要處理機制而不是直接處理問題 | 3 to 8 |
| 10 | project-run 預期就是 agent 可以互相協助補足各自盲點／不需要使用者介入可以產出符合要求的成果／不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩 | 11 to 14 |
Amended Contract sha256: 7d0c04590cdc93dcaab78f77cc4ddf9f2a58d7a1fa83639575795ac8a710fc20

## Superseded Contract v2 (replaced after the after-change suite run: cov-project-run-9 checks README bullet 9 against tests/self/cov-project-run-bullets.txt, so that file must change with the README)

## Contract

**Goal**: `check-state-items-consistency.ps1` compares the number in a `（N 項）` table heading of `STATE.md` with the data-row count of the table under it and prints `COUNT-MISMATCH: <heading> header=N rows=M` with exit 1 on a difference; `-FixOrphan` rewrites that N to the row count (after inserting rows, and also when a count is wrong with nothing to insert); the self-test and the run on this project prove it.

**Acceptance criteria** (S = the agent-space-rumi checkout this run commits in, F = the agent-framework clone `skills/project-run` belongs to; the paths of both are recorded in the item's Session Log; P = `S/project/synology-agent-script-maintain`)

1. `powershell -NoProfile -File F/skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath P` exits 0 and prints no `COUNT-MISMATCH` line, and the command with its full output is stored under `## Consistency runs` of this item.
2. The consistency script run of criterion 1, repeated after this item's own row has moved to the completed table (command and full output stored under `## Consistency runs` of this item, second run), exits 0 and prints no `COUNT-MISMATCH` line; this decides that both `（N 項）` headings of `P/STATE.md` equal their data-row counts.
3. A new self-test `F/skills/project-run/tests/self/self-test-check-state-items-consistency-count.ps1` exits 0 with a `GREEN` line; against the script as it was at agent-framework commit e700fda (taken from `git show e700fda:skills/project-run/script/check-state-items-consistency.ps1`) the same test exits non-zero, and both runs are recorded in the item.
4. The new self-test asserts, on a copied fixture, that a table whose heading says `（3 項）` over two data rows makes the script print `COUNT-MISMATCH:` with `header=3` and `rows=2` and exit 1, and that a fixture whose headings match prints no `COUNT-MISMATCH` and exits 0.
5. The new self-test asserts, on a copied fixture with a heading that carries no `（N 項）`, that nothing is reported for that table.
6. The new self-test asserts, on a copied fixture with an orphan item and a correct heading count, that `-FixOrphan` inserts the row and raises N by one so the heading equals the data-row count, and that a second `-FixOrphan` leaves `STATE.md` byte-for-byte unchanged.
7. The new self-test asserts, on a copied fixture with a wrong count and nothing to insert, that `-FixOrphan` rewrites N to the data-row count, prints a line starting with `FIXED-COUNT:`, exits 0, and changes nothing else in `STATE.md`.
8. `run-self-tests.ps1 -AssetPath F/skills/project-run` (the execute-item script) run after the change: every test listed `GREEN` in the full output stored under the `## Baseline` heading of this item (taken before the first branch) is `GREEN` in the same script's run after the change, and the new self-test is `GREEN` there.
9. `F/skills/project-run/SKILL.md` section 11 states the `COUNT-MISMATCH:` line and its exit 1, which tables are compared, and that `-FixOrphan` also rewrites N and prints `FIXED-COUNT:`; the `version` line of that file is raised by one patch step; and no pre-existing sentence of `SKILL.md` or `README.md` of `project-run` is contradicted (the final-check agent reads both and answers yes).
10. `P/STATE.md` section `## 新項目記錄方式` still tells the `-FixOrphan` step and now also says the heading counts are checked (`COUNT-MISMATCH:`) and rewritten by it; no other sentence of that section changes meaning.
11. `git -C S diff --name-only <S-base> <S-final>` lists no path under `skill/auto-project-run/`, and a todo item for the `archive_item.py` count gap exists under `P/items/` with its own `P/STATE.md` row.
12. `git -C F diff --name-only <F-base> <F-final>` (`<F-base>`, `<F-final>` = the hashes after the keys on the lines starting `F-base:`, `F-final:` in this item's `## State Tracker`) lists only paths from this set: `skills/project-run/script/check-state-items-consistency.ps1`, `skills/project-run/SKILL.md`, `skills/project-run/README.md`, `skills/project-run/USER-PROMPT.md`, `skills/project-run/SKILL.md.basehash`, `skills/project-run/USER-PROMPT.md.basehash`, and the test paths of criterion 13.
13. The test paths allowed in the `F-base`..`F-final` diff are `skills/project-run/tests/self/self-test-check-state-items-consistency-count.ps1` and paths under `skills/project-run/tests/fixtures/check-state-items-consistency-count/`.
14. `git -C S diff --name-only <S-base> <S-final>` (hashes on the lines starting `S-base:` and `S-final:` in this item's `## State Tracker`) lists only `P/STATE.md`, this item (folder form, or under `P/archive/` after closeout) and the `P/items/` files listed under `## 本次補登的待辦` of this item.

**Post-closeout verification**: the item's `done-` rename, `STATE.md` move and archiving; publishing S and F to NAS; the consistency script run against the published `P` exits 0 with no `COUNT-MISMATCH`.

| # | verbatim sentence | pointer |
|---|---|---|
| 1 | 讓 STATE.md 表頭「（N 項）」計數不再靠人手維護 | 1, 2, 7 |
| 2 | project-run 的 check-state-items-consistency.ps1 對表頭含「（N 項）」的表比對 N 與表內 item 列數，不符時回報（例如 COUNT-MISMATCH: <表頭> header=N rows=M，exit 1） | 3 to 5 |
| 3 | -FixOrphan 補列後同步更新 N | 6, 7 |
| 4 | auto-project-run 的 archive_item.py 搬列時同步更新兩張表的 N（依其 SKILL 規則修 task 重新產生，不手改函式） | 範圍外：Plan 擇一選了方向 1，helper 不改（見 Plan choice），缺口另開 todo；對應 11 |
| 5 | 或改為拿掉表頭計數由腳本輸出（Plan 擇一） | 範圍外：同上，擇一未選此向 |
| 6 | 驗收：新增的 self-test 案例 GREEN、對本專案跑一致性檢查 exit 0 且無 COUNT-MISMATCH | 1, 3, 8 |
| 7 | 核心運作文件：STATE.md（「待辦索引表」「已完成索引表」與「新項目記錄方式」段）與 skills/project-run/SKILL.md（consistency 腳本相關段落），item 舊描述與它衝突時以它為準 | 2, 9, 10 |
| 8 | 選這項的原因：……範圍是一支腳本＋一個 helper＋測試，驗收是腳本輸出與 self-test 結果 | 範圍外：選題理由，不是要求（helper 部分見第 4 列） |
| 9 | 記得我們的處理原則／而且我們要處理機制而不是直接處理問題 | 3 to 8 |
| 10 | project-run 預期就是 agent 可以互相協助補足各自盲點／不需要使用者介入可以產出符合要求的成果／不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩 | 11 to 14 |

Amended Contract sha256: 223cd324227bdc7b3c2e44181155acba9e25c9783bc9225f291cae51f31c4a6c

## Superseded Contract v3 (replaced before the final check: criterion 2 held only after closeout, which section 15 point 2 forbids as a criterion; the post-closeout run moves to the Post-closeout verification line)

## Contract

**Goal**: `check-state-items-consistency.ps1` compares the number in a `（N 項）` table heading of `STATE.md` with the data-row count of the table under it and prints `COUNT-MISMATCH: <heading> header=N rows=M` with exit 1 on a difference; `-FixOrphan` rewrites that N to the row count (after inserting rows, and also when a count is wrong with nothing to insert); the self-test and the run on this project prove it.

**Acceptance criteria** (S = the agent-space-rumi checkout this run commits in, F = the agent-framework clone `skills/project-run` belongs to; the paths of both are recorded in the item's Session Log; P = `S/project/synology-agent-script-maintain`)

1. `powershell -NoProfile -File F/skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath P` exits 0 and prints no `COUNT-MISMATCH` line, and the command with its full output is stored under `## Consistency runs` of this item.
2. The consistency script run of criterion 1, repeated after this item's own row has moved to the completed table (command and full output stored under `## Consistency runs` of this item, second run), exits 0 and prints no `COUNT-MISMATCH` line; this decides that both `（N 項）` headings of `P/STATE.md` equal their data-row counts.
3. A new self-test `F/skills/project-run/tests/self/self-test-check-state-items-consistency-count.ps1` exits 0 with a `GREEN` line; against the script as it was at agent-framework commit e700fda (taken from `git show e700fda:skills/project-run/script/check-state-items-consistency.ps1`) the same test exits non-zero, and both runs are recorded in the item.
4. The new self-test asserts, on a copied fixture, that a table whose heading says `（3 項）` over two data rows makes the script print `COUNT-MISMATCH:` with `header=3` and `rows=2` and exit 1, and that a fixture whose headings match prints no `COUNT-MISMATCH` and exits 0.
5. The new self-test asserts, on a copied fixture with a heading that carries no `（N 項）`, that nothing is reported for that table.
6. The new self-test asserts, on a copied fixture with an orphan item and a correct heading count, that `-FixOrphan` inserts the row and raises N by one so the heading equals the data-row count, and that a second `-FixOrphan` leaves `STATE.md` byte-for-byte unchanged.
7. The new self-test asserts, on a copied fixture with a wrong count and nothing to insert, that `-FixOrphan` rewrites N to the data-row count, prints a line starting with `FIXED-COUNT:`, exits 0, and changes nothing else in `STATE.md`.
8. `run-self-tests.ps1 -AssetPath F/skills/project-run` (the execute-item script) run after the change: every test listed `GREEN` in the full output stored under the `## Baseline` heading of this item (taken before the first branch) is `GREEN` in the same script's run after the change, and the new self-test is `GREEN` there.
9. `F/skills/project-run/SKILL.md` section 11 states the `COUNT-MISMATCH:` line and its exit 1, which tables are compared, and that `-FixOrphan` also rewrites N and prints `FIXED-COUNT:`; the `version` line of that file is raised by one patch step; and no pre-existing sentence of `SKILL.md` or `README.md` of `project-run` is contradicted (the final-check agent reads both and answers yes).
10. `P/STATE.md` section `## 新項目記錄方式` still tells the `-FixOrphan` step and now also says the heading counts are checked (`COUNT-MISMATCH:`) and rewritten by it; no other sentence of that section changes meaning.
11. `git -C S diff --name-only <S-base> <S-final>` lists no path under `skill/auto-project-run/`, and a todo item for the `archive_item.py` count gap exists under `P/items/` with its own `P/STATE.md` row.
12. `git -C F diff --name-only <F-base> <F-final>` (`<F-base>`, `<F-final>` = the hashes after the keys on the lines starting `F-base:`, `F-final:` in this item's `## State Tracker`) lists only paths from this set: `skills/project-run/script/check-state-items-consistency.ps1`, `skills/project-run/SKILL.md`, `skills/project-run/README.md`, `skills/project-run/USER-PROMPT.md`, `skills/project-run/SKILL.md.basehash`, `skills/project-run/USER-PROMPT.md.basehash`, and the test paths of criterion 13.
13. The test paths allowed in the `F-base`..`F-final` diff are `skills/project-run/tests/self/self-test-check-state-items-consistency-count.ps1`, `skills/project-run/tests/self/cov-project-run-bullets.txt` (the verbatim copy of README bullet 9 that `cov-project-run-9.ps1` compares against) and paths under `skills/project-run/tests/fixtures/check-state-items-consistency-count/`.
14. `git -C S diff --name-only <S-base> <S-final>` (hashes on the lines starting `S-base:` and `S-final:` in this item's `## State Tracker`) lists only `P/STATE.md`, this item (folder form, or under `P/archive/` after closeout) and the `P/items/` files listed under `## 本次補登的待辦` of this item.

**Post-closeout verification**: the item's `done-` rename, `STATE.md` move and archiving; publishing S and F to NAS; the consistency script run against the published `P` exits 0 with no `COUNT-MISMATCH`.

| # | verbatim sentence | pointer |
|---|---|---|
| 1 | 讓 STATE.md 表頭「（N 項）」計數不再靠人手維護 | 1, 2, 7 |
| 2 | project-run 的 check-state-items-consistency.ps1 對表頭含「（N 項）」的表比對 N 與表內 item 列數，不符時回報（例如 COUNT-MISMATCH: <表頭> header=N rows=M，exit 1） | 3 to 5 |
| 3 | -FixOrphan 補列後同步更新 N | 6, 7 |
| 4 | auto-project-run 的 archive_item.py 搬列時同步更新兩張表的 N（依其 SKILL 規則修 task 重新產生，不手改函式） | 範圍外：Plan 擇一選了方向 1，helper 不改（見 Plan choice），缺口另開 todo；對應 11 |
| 5 | 或改為拿掉表頭計數由腳本輸出（Plan 擇一） | 範圍外：同上，擇一未選此向 |
| 6 | 驗收：新增的 self-test 案例 GREEN、對本專案跑一致性檢查 exit 0 且無 COUNT-MISMATCH | 1, 3, 8 |
| 7 | 核心運作文件：STATE.md（「待辦索引表」「已完成索引表」與「新項目記錄方式」段）與 skills/project-run/SKILL.md（consistency 腳本相關段落），item 舊描述與它衝突時以它為準 | 2, 9, 10 |
| 8 | 選這項的原因：……範圍是一支腳本＋一個 helper＋測試，驗收是腳本輸出與 self-test 結果 | 範圍外：選題理由，不是要求（helper 部分見第 4 列） |
| 9 | 記得我們的處理原則／而且我們要處理機制而不是直接處理問題 | 3 to 8 |
| 10 | project-run 預期就是 agent 可以互相協助補足各自盲點／不需要使用者介入可以產出符合要求的成果／不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩 | 11 to 14 |

Amended Contract sha256: 01dfdf5f991e686b89fec8351a3db65ec7443632b055d136e4f78649ee6b9f4c

## Superseded Contract v4 (replaced after gate-qa round 1, qa-16 no: the user's sentence about archive_item.py is in scope; the helper is regenerated through /local-item, criteria 11, 14 changed and 15 to 17 added)

## Contract

**Goal**: `check-state-items-consistency.ps1` compares the number in a `（N 項）` table heading of `STATE.md` with the data-row count of the table under it and prints `COUNT-MISMATCH: <heading> header=N rows=M` with exit 1 on a difference; `-FixOrphan` rewrites that N to the row count (after inserting rows, and also when a count is wrong with nothing to insert); the self-test and the run on this project prove it.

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
11. `git -C S diff --name-only <S-base> <S-final>` lists no path under `skill/auto-project-run/`, and a todo item for the `archive_item.py` count gap exists under `P/items/` with its own `P/STATE.md` row.
12. `git -C F diff --name-only <F-base> <F-final>` (`<F-base>`, `<F-final>` = the hashes after the keys on the lines starting `F-base:`, `F-final:` in this item's `## State Tracker`) lists only paths from this set: `skills/project-run/script/check-state-items-consistency.ps1`, `skills/project-run/SKILL.md`, `skills/project-run/README.md`, `skills/project-run/USER-PROMPT.md`, `skills/project-run/SKILL.md.basehash`, `skills/project-run/USER-PROMPT.md.basehash`, and the test paths of criterion 13.
13. The test paths allowed in the `F-base`..`F-final` diff are `skills/project-run/tests/self/self-test-check-state-items-consistency-count.ps1`, `skills/project-run/tests/self/cov-project-run-bullets.txt` (the verbatim copy of README bullet 9 that `cov-project-run-9.ps1` compares against) and paths under `skills/project-run/tests/fixtures/check-state-items-consistency-count/`.
14. `git -C S diff --name-only <S-base> <S-final>` (hashes on the lines starting `S-base:` and `S-final:` in this item's `## State Tracker`) lists only `P/STATE.md`, this item (folder form, or under `P/archive/` after closeout) and the `P/items/` files listed under `## 本次補登的待辦` of this item.

**Post-closeout verification**: the item's `done-` rename, `STATE.md` move and archiving; publishing S and F to NAS; the consistency script run on `P` after the row moved to the completed table and again against the published `P` exits 0 with no `COUNT-MISMATCH`.

| # | verbatim sentence | pointer |
|---|---|---|
| 1 | 讓 STATE.md 表頭「（N 項）」計數不再靠人手維護 | 1, 2, 7 |
| 2 | project-run 的 check-state-items-consistency.ps1 對表頭含「（N 項）」的表比對 N 與表內 item 列數，不符時回報（例如 COUNT-MISMATCH: <表頭> header=N rows=M，exit 1） | 3 to 5 |
| 3 | -FixOrphan 補列後同步更新 N | 6, 7 |
| 4 | auto-project-run 的 archive_item.py 搬列時同步更新兩張表的 N（依其 SKILL 規則修 task 重新產生，不手改函式） | 範圍外：Plan 擇一選了方向 1，helper 不改（見 Plan choice），缺口另開 todo；對應 11 |
| 5 | 或改為拿掉表頭計數由腳本輸出（Plan 擇一） | 範圍外：同上，擇一未選此向 |
| 6 | 驗收：新增的 self-test 案例 GREEN、對本專案跑一致性檢查 exit 0 且無 COUNT-MISMATCH | 1, 3, 8 |
| 7 | 核心運作文件：STATE.md（「待辦索引表」「已完成索引表」與「新項目記錄方式」段）與 skills/project-run/SKILL.md（consistency 腳本相關段落），item 舊描述與它衝突時以它為準 | 2, 9, 10 |
| 8 | 選這項的原因：……範圍是一支腳本＋一個 helper＋測試，驗收是腳本輸出與 self-test 結果 | 範圍外：選題理由，不是要求（helper 部分見第 4 列） |
| 9 | 記得我們的處理原則／而且我們要處理機制而不是直接處理問題 | 3 to 8 |
| 10 | project-run 預期就是 agent 可以互相協助補足各自盲點／不需要使用者介入可以產出符合要求的成果／不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩 | 11 to 14 |

Amended Contract sha256: 4df2aedc0d1b6476877d97ac3920f169c770be0d775fa77642d51860f1af643b

## Superseded Contract v5 (replaced after review round 1 of the amended Contract: criterion 14 did not list the queue task directory that criterion 11 depends on)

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
14. `git -C S diff --name-only <S-base> <S-final>` (hashes on the lines starting `S-base:` and `S-final:` in this item's `## State Tracker`) lists only `P/STATE.md`, this item (folder form, or under `P/archive/` after closeout), the `P/items/` files listed under `## 本次補登的待辦` of this item, and under `skill/auto-project-run/` only `script/archive_item.py`, `tests/archive_item_test.py`, `SKILL.md`, `README.md` and `USER-PROMPT.md`.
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

Amended Contract sha256: 7324f48f53c2d4477bc705babb1377b3b27b51c0e2895d3105d3163e3caafcbc
