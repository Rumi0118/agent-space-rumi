# Contract history (append-only)

## Superseded by amendment 1 (after Contract review round 1)

## Contract

**Goal**: after `sync-upload-ahead` publishes, every FileMap entry whose `local` file is the clone's working copy of the published path no longer leaves an uncommitted copy in that clone when its blob equals the published commit's blob, and one that differs is only reported; `tests/self` proves that a publish leaves the clone's `git status --short` with no new entry.

**Acceptance criteria** (R = the `agent-space-rumi` repo root; B = `4ec203a`, the upstream tip this run starts from; S = `skill/synology-git-backend`; H = `S/upstream-baseline.ps1`; T = `S/tests/self/publish-restore-local-copy.ps1`)

1. T exists, and `powershell -NoProfile -File T` exits 0 after the change; the item's `### Records` section holds the RED run of the same T against the unchanged S of B (non-zero exit, output names the missing `Restore-PublishedLocalCopies`) and the GREEN run after the change.
2. H defines `Restore-PublishedLocalCopies`, which for each `{local, remote}` entry acts only when `local` is inside a git work tree and its path relative to that work tree's top level equals `remote`; any other entry is left untouched.
3. For an acting entry whose local blob (`git hash-object --no-filters`) equals the blob the published commit holds for `remote`, the function restores a tracked file to HEAD (`git checkout HEAD -- <path>`) or deletes an untracked file, and prints `RESTORED: <path>`.
4. For an acting entry whose local blob differs from the published blob, the function prints `LEFT: <path>` and changes nothing.
5. T builds temp git repos (a published upstream, a local clone) and asserts, as separate PASS/FAIL lines: (a) a tracked file edited in place and published leaves the clone's `git status --short` identical to its output before the edit; (b) an untracked file that the publish added leaves no new entry.
6. T asserts, as separate PASS/FAIL lines: (c) a file whose local bytes differ from the published blob keeps its exact bytes and is printed as `LEFT:`; (d) a peer's dirty tracked file and a peer's untracked file in the same clone, not in the entries, keep their bytes and status.
7. T asserts, as separate PASS/FAIL lines: (e) an entry whose `local` is outside every git work tree is left untouched and not printed as `RESTORED:`; (f) an entry whose path inside the clone differs from `remote` is left untouched.
8. `S/synology-git-backend.ps1` calls `Restore-PublishedLocalCopies` in the `sync-upload-ahead` action after the `Invoke-PublishCore` call returns (so a publish that threw restores nothing) and takes the published blob from the published commit (`<sha>:<remote>` in the NAS repo), not from the local file; T asserts both by reading the main script text.
9. After the change `powershell -NoProfile -File execute-item/script/run-self-tests.ps1 -AssetPath S` (agent-framework `skills/execute-item/script`) reports GREEN for every test that is GREEN in the baseline record of this item, and GREEN for T.
10. `/sgb-spec-gate` with `-BaselineFile S/tests/spec-gate/baseline-subjects.txt` against the changed working tree prints no `NEW` line, and its exit code is no worse than the baseline run recorded in this item.
11. The header line 1, the `describe` output `version` and the SKILL.md frontmatter `version` of S all say 2.23.0, and the README line that names the three places names v2.23.0.
12. SKILL.md gains in its `sync-upload-ahead` bullet the sentence that, after a successful publish, a FileMap `local` that is the clone's own working copy of the published path with the same blob is restored and a different one is printed, and gains no other rule; every other README bullet of S is unchanged (checked by a script that compares each bullet to the base, the version sentence excepted).
13. `git -C R diff --name-only B HEAD` lists only `S/synology-git-backend.ps1`, `H`, `S/SKILL.md`, `S/README.md`, T, and files under `project/synology-agent-script-maintain/` (this item, its history and execution files, `STATE.md`).

**Post-closeout verification**: the item's `done-` rename, `STATE.md` move and archiving; publishing to NAS; updating the deployed copy under the user's `.claude/skills` (a separate item already tracks deployed-copy lag).

| # | verbatim sentence | pointer |
|---|---|---|
| 1 | 處理這一項：讓「read → 編輯 → sync-upload-ahead」的發布流程不再在本機 clone 留下已發布檔的未提交副本 | 2 to 8 |
| 2 | 在 synology-git-backend 的發布步驟（SKILL.md，必要時加腳本檢查）規定 -LocalFile／FileMap 的 local 放在本機 clone 以外的暫存目錄，或在 sync-upload-ahead 成功後對落在本機 clone 內、blob 與發布 commit 相同的檔自動還原、不同的只印路徑不動（二擇一，Plan 決定） | 2 to 4, 8, 11, 12 (second option chosen, reason in "Plan decision") |
| 3 | 驗收：有 self-test 證明照新流程發布一次後本機 clone 的 git status --short 沒有新增項目，/sgb-spec-gate 對基準檔沒有新增 MISMATCH | 1, 5 to 7, 9, 10 |
| 4 | 核心運作文件：/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/Synology-git-backend-SPEC.md 與 /home/jenkins/agent-space-rumi/skill/synology-git-backend/SKILL.md（Upstream baseline rule 與 sync-upload-ahead 段），item 舊描述與它衝突時以它為準 | 12, 13 |
| 5 | 選這項的原因：close-check-rumi 9a2d（e5bdff4）實測本機 agent-space-rumi clone 因此 DIRTY、/space-install 拒絕，同類 e4a7、8c3d、d3f7 反覆出現且收尾端判不出歸屬、殘留只會累積；2026-10-22 第 10 輪已驗證「編輯檔放 clone 外」發布後本機 clone 無新增項目（3daebab），方向可行、範圍是一段文件規則＋一個測試，驗收是 git status 與 self-test 結果 | 範圍外：explains why this item was picked; its acceptance (git status and a self-test) is rows 1 to 3 |
| 6 | 記得我們的處理原則 | 範圍外：names the principles that the next sentence and the last paragraph spell out, which have no object of their own |
| 7 | 而且我們要處理機制而不是直接處理問題 | 3, 8 (the mechanism is the backend restoring after publish and the test that fails when the call is removed) |
| 8 | project-run 預期就是 agent 可以互相協助補足各自盲點 | 範圍外：describes how the flow works (Contract review and final check), enforced by project-run, not a product requirement |
| 9 | 不需要使用者介入可以產出符合要求的成果 | 範圍外：process principle enforced by project-run section 6, not a product requirement |
| 10 | 不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩 | 13 (the change set is kept to the function, its call, its test, the version and one sentence) |


Amended Contract sha256: c59fc1443ac8c06df9a147b4570174fedd0a7a7af0fe0a075057a571dc67a645

## Superseded by amendment 2 (after Contract review round 2)

## Contract

**Goal**: after `sync-upload-ahead` publishes, every FileMap entry whose `local` file is the clone's working copy of the published path no longer leaves an uncommitted copy in that clone when its blob equals the published commit's blob, and one that differs is only reported; `tests/self` proves that a publish leaves the clone's `git status --short` with no new entry.

**Acceptance criteria** (R = the `agent-space-rumi` repo root; B = `4ec203a`, the upstream tip this run starts from; S = `skill/synology-git-backend`; H = `S/upstream-baseline.ps1`; T = `S/tests/self/publish-restore-local-copy.ps1`)

1. T exists, and `powershell -NoProfile -File T` exits 0 after the change; the item's `### Records` section holds the RED run of the same T against the unchanged S of B (non-zero exit, output names the missing `Restore-PublishedLocalCopies`) and the GREEN run after the change.
2. H defines `Restore-PublishedLocalCopies`, which for each `{local, remote}` entry acts only when `local` is inside a git work tree and its path relative to that work tree's top level equals `remote`; any other entry is left untouched.
3. For an acting entry whose local blob (`git hash-object --no-filters`) equals the blob the published commit holds for `remote`, the function restores a tracked file to HEAD (`git checkout HEAD -- <path>`) or deletes an untracked file, and prints `RESTORED: <path>`.
4. For an acting entry whose local blob differs from the published blob, the function prints `LEFT: <path>` and changes nothing.
5. T builds temp git repos (a published upstream, a local clone) and asserts, as separate PASS/FAIL lines: (a) a tracked file edited in place and published leaves the clone's `git status --short` identical to its output before the edit; (b) an untracked file that the publish added leaves no new entry.
6. T asserts, as separate PASS/FAIL lines: (c) a file whose local bytes differ from the published blob keeps its exact bytes and is printed as `LEFT:`; (d) a peer's dirty tracked file and a peer's untracked file in the same clone, not in the entries, keep their bytes and status.
7. T asserts, as separate PASS/FAIL lines: (e) an entry whose `local` is outside every git work tree is left untouched and not printed as `RESTORED:`; (f) an entry whose path inside the clone differs from `remote` is left untouched.
8. `S/synology-git-backend.ps1` calls `Restore-PublishedLocalCopies` in the `sync-upload-ahead` action after the `Invoke-PublishCore` call returns (so a publish that threw restores nothing) and takes the published blob from the published commit (`<sha>:<remote>` in the NAS repo), not from the local file; T asserts both by reading the main script text.
9. After the change `powershell -NoProfile -File execute-item/script/run-self-tests.ps1 -AssetPath S` (agent-framework `skills/execute-item/script`) reports GREEN for every test that the item's `### Records` subsection `Baseline: run-self-tests` (the stored per-test output of the run before the change) lists as GREEN, and GREEN for T; the run's full per-test output is stored in `### Records` subsection `Final: run-self-tests`.
10. `/sgb-spec-gate` with `-BaselineFile S/tests/spec-gate/baseline-subjects.txt` against the changed working tree prints no `NEW` line, and its exit code is not larger than the exit code stored in the item's `### Records` subsection `Baseline: spec-gate` (the run before the change); the run's output is stored in `### Records` subsection `Final: spec-gate`.
11. The header line 1, the `describe` output `version` and the SKILL.md frontmatter `version` of S all say 2.23.0, and the README line that names the three places names v2.23.0.
12. `S/SKILL.md` differs from B only in the frontmatter `version` line and in lines of the `sync-upload-ahead` bullet, and the added text of that bullet says that after a successful publish a FileMap `local` that is the clone's own working copy of the published path with the same blob is restored and a different one is printed; decided by the exit code of `execution/verify-skill-diff.ps1` (0 = yes), whose output is stored in `### Records` subsection `verify-skill-diff`.
13. `S/README.md` differs from B only in the version sentence: every other bullet is unchanged; decided by the exit code of `execution/verify-readme.ps1` (0 = yes), whose output is stored in `### Records` subsection `verify-readme`.
14. `git -C R diff --name-only B HEAD` lists only `S/synology-git-backend.ps1`, `H`, `S/SKILL.md`, `S/README.md`, T, and files under `project/synology-agent-script-maintain/` (this item, its history and execution files, `STATE.md`).

**Post-closeout verification**: the item's `done-` rename, `STATE.md` move and archiving; publishing to NAS; updating the deployed copy under the user's `.claude/skills` (a separate item already tracks deployed-copy lag).

| # | verbatim sentence | pointer |
|---|---|---|
| 1 | 處理這一項：讓「read → 編輯 → sync-upload-ahead」的發布流程不再在本機 clone 留下已發布檔的未提交副本 | 2 to 8 |
| 2 | 在 synology-git-backend 的發布步驟（SKILL.md，必要時加腳本檢查）規定 -LocalFile／FileMap 的 local 放在本機 clone 以外的暫存目錄，或在 sync-upload-ahead 成功後對落在本機 clone 內、blob 與發布 commit 相同的檔自動還原、不同的只印路徑不動（二擇一，Plan 決定） | 2 to 4, 8, 11 to 13 (second option chosen, reason in "Plan decision") |
| 3 | 驗收：有 self-test 證明照新流程發布一次後本機 clone 的 git status --short 沒有新增項目，/sgb-spec-gate 對基準檔沒有新增 MISMATCH | 1, 5 to 7, 9, 10 |
| 4 | 核心運作文件：/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/Synology-git-backend-SPEC.md 與 /home/jenkins/agent-space-rumi/skill/synology-git-backend/SKILL.md（Upstream baseline rule 與 sync-upload-ahead 段），item 舊描述與它衝突時以它為準 | 12 to 14 |
| 5 | 選這項的原因：close-check-rumi 9a2d（e5bdff4）實測本機 agent-space-rumi clone 因此 DIRTY、/space-install 拒絕，同類 e4a7、8c3d、d3f7 反覆出現且收尾端判不出歸屬、殘留只會累積；2026-10-22 第 10 輪已驗證「編輯檔放 clone 外」發布後本機 clone 無新增項目（3daebab），方向可行、範圍是一段文件規則＋一個測試，驗收是 git status 與 self-test 結果 | 範圍外：explains why this item was picked; its acceptance (git status and a self-test) is rows 1 to 3 |
| 6 | 記得我們的處理原則 | 範圍外：names the principles that the next sentence and the last paragraph spell out, which have no object of their own |
| 7 | 而且我們要處理機制而不是直接處理問題 | 3, 8 (the mechanism is the backend restoring after publish and the test that fails when the call is removed) |
| 8 | project-run 預期就是 agent 可以互相協助補足各自盲點 | 範圍外：describes how the flow works (Contract review and final check), enforced by project-run, not a product requirement |
| 9 | 不需要使用者介入可以產出符合要求的成果 | 範圍外：process principle enforced by project-run section 6, not a product requirement |
| 10 | 不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩 | 12 to 14 (the change set is kept to the function, its call, its test, the version and one sentence) |


Amended Contract sha256: dea29b844eaa3b500d4f319f9ce31a901bc7e675534013b54ea0638601e8776d

## Superseded by amendment 3 (after Contract review round 2 STOP)

## Contract

**Goal**: after `sync-upload-ahead` publishes, every FileMap entry whose `local` file is the clone's working copy of the published path no longer leaves an uncommitted copy in that clone when its blob equals the published commit's blob, and one that differs is only reported; `tests/self` proves that a publish leaves the clone's `git status --short` with no new entry.

**Acceptance criteria** (R = the `agent-space-rumi` repo root; B = `4ec203a`, the upstream tip this run starts from; S = `skill/synology-git-backend`; H = `S/upstream-baseline.ps1`; T = `S/tests/self/publish-restore-local-copy.ps1`)

1. T exists, and `powershell -NoProfile -File T` exits 0 after the change; the item's `### Records` section holds the RED run of the same T against the unchanged S of B (non-zero exit, output names the missing `Restore-PublishedLocalCopies`) and the GREEN run after the change.
2. H defines `Restore-PublishedLocalCopies`, which for each `{local, remote}` entry acts only when `local` is inside a git work tree and its path relative to that work tree's top level equals `remote`; any other entry is left untouched.
3. For an acting entry whose local blob (`git hash-object --no-filters`) equals the blob the published commit holds for `remote`, the function restores a tracked file to HEAD (`git checkout HEAD -- <path>`) or deletes an untracked file, and prints `RESTORED: <path>`.
4. For an acting entry whose local blob differs from the published blob, the function prints `LEFT: <path>` and changes nothing.
5. T builds temp git repos (a published upstream, a local clone) and asserts, as separate PASS/FAIL lines: (a) a tracked file edited in place and published leaves the clone's `git status --short` identical to its output before the edit; (b) an untracked file that the publish added leaves no new entry.
6. T asserts, as separate PASS/FAIL lines: (c) a file whose local bytes differ from the published blob keeps its exact bytes and is printed as `LEFT:`; (d) a peer's dirty tracked file and a peer's untracked file in the same clone, not in the entries, keep their bytes and status.
7. T asserts, as separate PASS/FAIL lines: (e) an entry whose `local` is outside every git work tree is left untouched and not printed as `RESTORED:`; (f) an entry whose path inside the clone differs from `remote` is left untouched.
8. `S/synology-git-backend.ps1` calls `Restore-PublishedLocalCopies` in the `sync-upload-ahead` action after the `Invoke-PublishCore` call returns (so a publish that threw restores nothing) and takes the published blob from the published commit (`<sha>:<remote>` in the NAS repo), not from the local file; T asserts both by reading the main script text.
9. After the change `powershell -NoProfile -File execute-item/script/run-self-tests.ps1 -AssetPath S` (agent-framework `skills/execute-item/script`) reports GREEN for every test that the item's `### Records` subsection `Baseline: run-self-tests` (the stored per-test output of the run before the change) lists as GREEN, and GREEN for T; the run's full per-test output is stored in `### Records` subsection `Final: run-self-tests`.
10. `/sgb-spec-gate` with `-BaselineFile S/tests/spec-gate/baseline-subjects.txt` against the changed working tree prints no `NEW` line, and its exit code is not larger than the exit code stored in the item's `### Records` subsection `Baseline: spec-gate` (the run before the change); the run's output is stored in `### Records` subsection `Final: spec-gate`.
11. The header line 1, the `describe` output `version` and the SKILL.md frontmatter `version` of S all say 2.23.0, and the README line that names the three places names v2.23.0.
12. `execution/verify-skill-diff.ps1` exits 0 (yes) when, comparing `S/SKILL.md` against B by `git diff -U0`, (a) every removed line and every added line is either the frontmatter `version:` line or a line of the `sync-upload-ahead` bullet (the one starting with `- **`sync-upload-ahead` action`), and (b) the added lines of that bullet together contain the three literal strings `Restore-PublishedLocalCopies`, `RESTORED:` and `LEFT:`; its output is stored in `### Records` subsection `verify-skill-diff`.
13. `execution/verify-readme.ps1` exits 0 (yes) when, comparing `S/README.md` against B by `git diff -U0`, no line is removed or added except lines of the one bullet that starts with `- Header 版本` (the version-sentence bullet), and that bullet contains `v2.23.0`; its output is stored in `### Records` subsection `verify-readme`.
14. `git -C R diff --name-only B HEAD` lists only `S/synology-git-backend.ps1`, `H`, `S/SKILL.md`, `S/README.md`, T, and files under `project/synology-agent-script-maintain/` (this item, its history and execution files, `STATE.md`).

**Post-closeout verification**: the item's `done-` rename, `STATE.md` move and archiving; publishing to NAS; updating the deployed copy under the user's `.claude/skills` (a separate item already tracks deployed-copy lag).

| # | verbatim sentence | pointer |
|---|---|---|
| 1 | 處理這一項：讓「read → 編輯 → sync-upload-ahead」的發布流程不再在本機 clone 留下已發布檔的未提交副本 | 2 to 8 |
| 2 | 在 synology-git-backend 的發布步驟（SKILL.md，必要時加腳本檢查）規定 -LocalFile／FileMap 的 local 放在本機 clone 以外的暫存目錄，或在 sync-upload-ahead 成功後對落在本機 clone 內、blob 與發布 commit 相同的檔自動還原、不同的只印路徑不動（二擇一，Plan 決定） | 2 to 4, 8, 11 to 13 (second option chosen, reason in "Plan decision") |
| 3 | 驗收：有 self-test 證明照新流程發布一次後本機 clone 的 git status --short 沒有新增項目，/sgb-spec-gate 對基準檔沒有新增 MISMATCH | 1, 5 to 7, 9, 10 |
| 4 | 核心運作文件：/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/Synology-git-backend-SPEC.md 與 /home/jenkins/agent-space-rumi/skill/synology-git-backend/SKILL.md（Upstream baseline rule 與 sync-upload-ahead 段），item 舊描述與它衝突時以它為準 | 12 to 14 |
| 5 | 選這項的原因：close-check-rumi 9a2d（e5bdff4）實測本機 agent-space-rumi clone 因此 DIRTY、/space-install 拒絕，同類 e4a7、8c3d、d3f7 反覆出現且收尾端判不出歸屬、殘留只會累積；2026-10-22 第 10 輪已驗證「編輯檔放 clone 外」發布後本機 clone 無新增項目（3daebab），方向可行、範圍是一段文件規則＋一個測試，驗收是 git status 與 self-test 結果 | 範圍外：explains why this item was picked; its acceptance (git status and a self-test) is rows 1 to 3 |
| 6 | 記得我們的處理原則 | 範圍外：names the principles that the next sentence and the last paragraph spell out, which have no object of their own |
| 7 | 而且我們要處理機制而不是直接處理問題 | 3, 8 (the mechanism is the backend restoring after publish and the test that fails when the call is removed) |
| 8 | project-run 預期就是 agent 可以互相協助補足各自盲點 | 範圍外：describes how the flow works (Contract review and final check), enforced by project-run, not a product requirement |
| 9 | 不需要使用者介入可以產出符合要求的成果 | 範圍外：process principle enforced by project-run section 6, not a product requirement |
| 10 | 不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩 | 12 to 14 (the change set is kept to the function, its call, its test, the version and one sentence) |


Amended Contract sha256: 78502501eb42d2530e1610fc5557735e6a1acc7b4ac7c3b43b6d408b2c9c6018
