---
status: done
original_date: 2026-10-22
source: /auto-project-run 2026-10-22 第 10 輪（盤點時看到 close-check-rumi 9a2d 把本 session 的殘留判為本機 clone DIRTY）
---

# 「read 到本機 clone 實際路徑 → 編輯 → sync-upload-ahead」發布後，本機 clone 留下已發布檔的未提交副本，同儕收尾判 DIRTY、`/space-install` 拒絕

## 觀察到的現象

- 2026-10-22 `/close-check-rumi`（`e5bdff4` 新增的 `close-check-rumi-item-20261022-143800-9a2d-…`）：本機 `~/.claude/agent-space-rumi` clone 落後 29 commit、`sync-status.ps1` 回 `DIRTY`，`/space-install` 依規則拒絕。6 筆中有 4 筆是 `/auto-project-run` 第 7–9 輪留下的：`project/synology-agent-script-maintain/STATE.md`（M）、`items/todo-sgb-verify-published-shquote-closure-20261021.md`（M）、未追蹤 `items/todo-sgb-fetch-upstream-ref-requires-identity-config-20261022.md`、未追蹤 `items/todo-state-pending-rows-outside-pending-table-20261022.md`。
- 4 筆內容都已發布：三個 item 檔的 blob 分別等於 `ee0446b`、`7f5b58f`、`696c20e` 的版本；`STATE.md` 是 `e3ff27c` 版本加上第 8 輪新增的一列（`696c20e` 已發布）。第 10 輪先備份再 `git checkout --`／刪除，本機 clone 只剩他人的 3 筆。
- 同類「本機 clone dirty 擋住同步」已在 close-check-rumi 反覆記錄（9a2d 列出的 e4a7、8c3d）；收尾端看不出歸屬，只能列為「需使用者確認」，殘留一直不會消失。早上的 d3f7 也把同一批發布中的檔案當成他人 WIP。

## 機制缺口

- 發布流程把 `-Action read -LocalFile` 指到本機 clone 的實際路徑（為了在該處記 baseline），編輯後用 `sync-upload-ahead` 從 NAS 端 commit。本機 clone 不會前進到發布的 commit，所以每次發布都在本機 clone 留下未提交的已發布檔。
- 本機 clone 只能 `merge --ff-only` 追平，而工作檔是 dirty，所以追不平。殘留不會自己消失，只會一輪一輪累積。
- 沒有任何一步檢查「發布後，本機 clone 的工作檔是否乾淨」。SKILL.md 的 Upstream baseline rule 說明本機 clone 會落後，但沒有規定編輯檔放在哪裡。

## 讓問題不再出現的方向（待 Plan 決定）

- 發布用的 `-LocalFile` 與 FileMap 的 `local` 一律放在本機 clone 以外的暫存目錄（本輪已這樣做，FileMap 的 local 路徑本來就不必在 clone 內），並把這條寫進 synology-git-backend SKILL.md 的發布步驟。
- 或者：`sync-upload-ahead` 成功後，對 FileMap 中落在本機 clone 內的檔，比對 blob 與發布 commit；相同就還原（tracked 用 checkout，untracked 刪除），不同就印出路徑、不動。
- 驗收：照新步驟發布一次後，本機 clone 的 `git status --short` 沒有新增項目。
- 相關：[[todo-fresh-project-copy-fetch-and-baseline-reread-20261022]]（重讀 baseline 的固定動作）、[[todo-sgb-wrapper-base-from-lagging-origin-20261022]]（本機 clone 落後）。

## User instruction for this run (verbatim, /project-run 2026-10-22)

處理這一項：讓「read → 編輯 → sync-upload-ahead」的發布流程不再在本機 clone 留下已發布檔的未提交副本——在 synology-git-backend 的發布步驟（SKILL.md，必要時加腳本檢查）規定 -LocalFile／FileMap 的 local 放在本機 clone 以外的暫存目錄，或在 sync-upload-ahead 成功後對落在本機 clone 內、blob 與發布 commit 相同的檔自動還原、不同的只印路徑不動（二擇一，Plan 決定）。驗收：有 self-test 證明照新流程發布一次後本機 clone 的 git status --short 沒有新增項目，/sgb-spec-gate 對基準檔沒有新增 MISMATCH
核心運作文件：/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/Synology-git-backend-SPEC.md 與 /home/jenkins/agent-space-rumi/skill/synology-git-backend/SKILL.md（Upstream baseline rule 與 sync-upload-ahead 段），item 舊描述與它衝突時以它為準
選這項的原因：close-check-rumi 9a2d（e5bdff4）實測本機 agent-space-rumi clone 因此 DIRTY、/space-install 拒絕，同類 e4a7、8c3d、d3f7 反覆出現且收尾端判不出歸屬、殘留只會累積；2026-10-22 第 10 輪已驗證「編輯檔放 clone 外」發布後本機 clone 無新增項目（3daebab），方向可行、範圍是一段文件規則＋一個測試，驗收是 git status 與 self-test 結果

記得我們的處理原則
而且我們要處理機制而不是直接處理問題
------------------
project-run 預期就是 agent 可以互相協助補足各自盲點
不需要使用者介入可以產出符合要求的成果
不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩
------------------

## Plan decision (the user's "二擇一，Plan 決定")

Chosen: the second option, the backend's own post-publish restore. Reason: the first option is a sentence in SKILL.md that every caller has to remember, and the item's own evidence is that callers did not (e4a7, 8c3d, d3f7, 9a2d); the user asked to fix the mechanism, not the instance. The restore runs inside `sync-upload-ahead`, so it holds whichever way the caller placed the file. It cannot lose work because it only reverts a file whose blob is byte-identical to the blob in the published commit; a file that differs is only printed. The test cannot contact a remote, so the logic is one pure function in `upstream-baseline.ps1` that takes a scriptblock for "the published blob of <remote path>", tested against temp git repos, plus a static check that the main script calls it after the publish.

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
12. `execution/verify-skill-diff.ps1` exits 0 (yes) when, comparing `S/SKILL.md` against B by `git diff -U0`, every removed line and every added line is the frontmatter `version:` line or a line of the `sync-upload-ahead` bullet (the line starting with `- **`sync-upload-ahead` action`); its output is stored in `### Records` subsection `verify-skill-diff`.
13. The same `execution/verify-skill-diff.ps1` exits 0 (yes) only when the added lines of that bullet together contain the literal strings `Restore-PublishedLocalCopies`, `RESTORED:` and `LEFT:`.
14. `execution/verify-readme.ps1` exits 0 (yes) when, comparing `S/README.md` against B by `git diff -U0`, no line is removed or added except lines of the one bullet that starts with `- Header 版本` (the version-sentence bullet), and that bullet contains `v2.23.0`; its output is stored in `### Records` subsection `verify-readme`.
15. `git -C R diff --name-only B HEAD` lists only `S/synology-git-backend.ps1`, `H`, `S/SKILL.md`, `S/README.md`, T, and files under `project/synology-agent-script-maintain/` (this item, its history and execution files, `STATE.md`).

**Post-closeout verification**: the item's `done-` rename, `STATE.md` move and archiving; publishing to NAS; updating the deployed copy under the user's `.claude/skills` (a separate item already tracks deployed-copy lag).

| # | verbatim sentence | pointer |
|---|---|---|
| 1 | 處理這一項：讓「read → 編輯 → sync-upload-ahead」的發布流程不再在本機 clone 留下已發布檔的未提交副本 | 2 to 8 |
| 2 | 在 synology-git-backend 的發布步驟（SKILL.md，必要時加腳本檢查）規定 -LocalFile／FileMap 的 local 放在本機 clone 以外的暫存目錄，或在 sync-upload-ahead 成功後對落在本機 clone 內、blob 與發布 commit 相同的檔自動還原、不同的只印路徑不動（二擇一，Plan 決定） | 2 to 4, 8, 11 to 14 (second option chosen, reason in "Plan decision") |
| 3 | 驗收：有 self-test 證明照新流程發布一次後本機 clone 的 git status --short 沒有新增項目，/sgb-spec-gate 對基準檔沒有新增 MISMATCH | 1, 5 to 7, 9, 10 |
| 4 | 核心運作文件：/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/Synology-git-backend-SPEC.md 與 /home/jenkins/agent-space-rumi/skill/synology-git-backend/SKILL.md（Upstream baseline rule 與 sync-upload-ahead 段），item 舊描述與它衝突時以它為準 | 12 to 15 |
| 5 | 選這項的原因：close-check-rumi 9a2d（e5bdff4）實測本機 agent-space-rumi clone 因此 DIRTY、/space-install 拒絕，同類 e4a7、8c3d、d3f7 反覆出現且收尾端判不出歸屬、殘留只會累積；2026-10-22 第 10 輪已驗證「編輯檔放 clone 外」發布後本機 clone 無新增項目（3daebab），方向可行、範圍是一段文件規則＋一個測試，驗收是 git status 與 self-test 結果 | 範圍外：explains why this item was picked; its acceptance (git status and a self-test) is rows 1 to 3 |
| 6 | 記得我們的處理原則 | 範圍外：names the principles that the next sentence and the last paragraph spell out, which have no object of their own |
| 7 | 而且我們要處理機制而不是直接處理問題 | 3, 8 (the mechanism is the backend restoring after publish and the test that fails when the call is removed) |
| 8 | project-run 預期就是 agent 可以互相協助補足各自盲點 | 範圍外：describes how the flow works (Contract review and final check), enforced by project-run, not a product requirement |
| 9 | 不需要使用者介入可以產出符合要求的成果 | 範圍外：process principle enforced by project-run section 6, not a product requirement |
| 10 | 不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩 | 15 (the change set is kept to the function, its call, its test, the version and one sentence) |

## Contract review log

Dispatch issued for round 1. Contract sha256: c40892396de361557af4558d2b5da40568ecb311a88d9099814559e76e836dab

### Contract review round 1

```text
contract-review-1 | yes | evidence: item.md lines 68-79 (the coverage table maps all 10 sentences of the verbatim instruction at lines 28-39 to criteria 1-13 or to an out-of-scope mark with a reason) | deviation:
contract-review-2 | no | evidence: item.md lines 60-61, 63 (criteria 9, 10, 12) | deviation: Criterion 9 and criterion 10 are judged against "the baseline record of this item" and "the baseline run recorded in this item". item.md has no such record yet, and the criteria name no section or stored per-item full text to compare against. Criterion 12 says "gains no other rule", which a reviewer judges by reading and no script decides. The comparison script it relies on is not named and does not exist yet.
contract-review-3 | no | evidence: item.md lines 60-61, 63 (criteria 9, 10, 12) | deviation: Criteria 9 and 10 do not say where the baseline record is, such as a named `### Records` subsection, or what counts as GREEN there. Criterion 12 does not say where to check "no other rule" or what counts as yes.
```

Verdict: CONTINUE (round 1, no on question 2,3)

Dispatch issued for round 2. Contract sha256: c59fc1443ac8c06df9a147b4570174fedd0a7a7af0fe0a075057a571dc67a645

Dispatch issued for round 2. Contract sha256: dea29b844eaa3b500d4f319f9ce31a901bc7e675534013b54ea0638601e8776d

### Contract review round 2

```text
contract-review-1 | yes | evidence: item.md lines 28-39 (verbatim instruction) against the coverage table at lines 69-80; each of the 10 sentences maps to criteria 1-14, or to an out-of-scope mark with a reason (rows 5, 6, 8, 9) | deviation:
contract-review-2 | no | evidence: item.md lines 63-64 (criteria 12, 13), and line 60 (criterion 9). The SPEC file CONTRACT-PLAN-EXECUTE-QA-SPEC.md was not found under .claude, so I judged from the item text alone. | deviation: Criterion 12. It is decided by the exit code of `execution/verify-skill-diff.ps1`, but the Contract never says what that script checks. Its second half, "the added text of that bullet says that after a successful publish ... is restored and a different one is printed", is a semantic reading. No fixed string or pattern is named for the script to decide it, so the script's exit 0 does not settle it. The script does not exist yet, and neither does the `### Records` subsection it writes to. Criterion 13 has the same gap. Its "every other bullet is unchanged" can be decided by a diff, but the Contract does not fix how `verify-readme.ps1` decides it. Criterion 9 is pinned to the stored `Baseline: run-self-tests` per-test output, so I did not count it as a deviation.
contract-review-3 | yes | evidence: item.md lines 52, 60-61, 63-64 (criteria 1, 9, 10, 12, 13). Each names a `### Records` subsection (`Baseline: run-self-tests`, `Final: run-self-tests`, `Baseline: spec-gate`, `Final: spec-gate`, `verify-skill-diff`, `verify-readme`) and a pass condition (exit 0, GREEN, or no `NEW` line). | deviation:
```

Verdict: STOP (round 2, no on question 2; (b) question 2 is no two rounds in a row for the same reason)
Stop state: contract=dea29b844eaa3b500d4f319f9ce31a901bc7e675534013b54ea0638601e8776d handoff=none

Takeover cycle 1 started (Contract sha256 78502501eb42d2530e1610fc5557735e6a1acc7b4ac7c3b43b6d408b2c9c6018).

Dispatch issued for round 1. Contract sha256: 78502501eb42d2530e1610fc5557735e6a1acc7b4ac7c3b43b6d408b2c9c6018

### Contract review round 1

```text
contract-review-1 | yes | evidence: item.md lines 28-39 (verbatim instruction) against the table at lines 70-81. All 10 sentences map to criteria 1 to 15 or carry an out-of-scope mark with a reason (rows 5, 6, 8, 9). | deviation:
contract-review-2 | yes | evidence: item.md lines 50-66. Criteria 1 to 8 are decided by the exit code or per-line PASS/FAIL of T. Criteria 9 and 10 are decided by GREEN/exit-code comparison against the stored `### Records` subsections `Baseline: run-self-tests` and `Baseline: spec-gate`. Criteria 12 to 14 are decided by the exit code of `verify-skill-diff.ps1` or `verify-readme.ps1`, with the decision rule written into each criterion. No criterion makes the reviewer read an unpinned count. | deviation:
contract-review-3 | yes | evidence: item.md lines 62 and 66 (criteria 11 and 15). Criterion 11 names the three places (header line 1, `describe` output `version`, SKILL.md frontmatter `version`) and the value 2.23.0. Criterion 15 names the `git diff --name-only B HEAD` output and the allowed path list. Criteria 1, 9, 10, 12 to 14 each name a `### Records` subsection and a pass condition. | deviation:
```

Verdict: PASS (round 1, all three questions yes)

## Handoff record

- Round 1 (Contract at 4 commits in): question 2 no and question 3 no. Criteria 9 and 10 named "the baseline record of this item" without a location; criterion 12 ("gains no other rule") had no script. Cause: the first Contract named records that did not exist yet and left one criterion as a reading.
- Round 2: question 2 no (criteria 12 and 13). The Contract named `verify-skill-diff.ps1` and `verify-readme.ps1` but not what each checks. The script judged the same question 2 as a repeat and STOPped.
- Approach that did not work: naming a script and a `### Records` subsection without fixing the script's decision rule in the criterion.
- Next approach (amendment 3): every script-decided criterion now states its decision rule in the Contract itself (the lines a diff may touch, the literal strings that must appear, the one README bullet that may change), so the reviewer reads a rule, not an intention; criterion 12 split into 12 and 13 to stay under the length limit.

### Records

#### Baseline: run-self-tests

Command: `powershell -NoProfile -File run-self-tests.ps1 -AssetPath skill/synology-git-backend` on a tree at 4ec203a (before any change). 15 tests were RED before this run (literal-source rule or timeout); they are pre-existing and are not this run's to fix.

```
RED check-remote-sync-paths-and-eol.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
GREEN fetch-upstream-ref-no-identity-config.ps1
RED run-regression-pull-autostash.ps1: timeout after 120s
RED synology-git-backend-bullet-2.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
RED synology-git-backend-call-convention-v2171.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
GREEN synology-git-backend-merge-ff-v2190.ps1
RED synology-git-backend-new-coauthoredby-fallback-removed.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
RED synology-git-backend-new-companion-connection-defaults.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
RED synology-git-backend-new-companion-contract-plan-pointer.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
RED synology-git-backend-new-companion-no-modify-main.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
RED synology-git-backend-new-companion-stat-truncation-trap.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
RED synology-git-backend-new-companion-two-interfaces.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
RED synology-git-backend-new-identity-defaults-v2160.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
GREEN synology-git-backend-new-invoke-publishcore-staged-fix.ps1
GREEN synology-git-backend-new-local-path-normalizer-v2132.ps1
RED synology-git-backend-new-native-publish-verify-recommend.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
GREEN synology-git-backend-new-publish-staged-deletion-v2130.ps1
GREEN synology-git-backend-new-remote-root-normalizer-v2131.ps1
RED synology-git-backend-new-section-summary.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
RED synology-git-backend-pull-autostash-v2170.ps1: network/remote command in source ('git pull'); a self-test only reads the local working tree
GREEN synology-git-backend-read-ref-v2200.ps1
RED synology-git-backend-rebase-continue-v2180.ps1: network/remote command in source ('ssh'); a self-test only reads the local working tree
GREEN synology-git-backend-spec-gate-no-new.ps1
GREEN upload-guard-behavior.ps1
GREEN upload-guard-runner-scope.ps1
GREEN upload-guard-static.ps1
GREEN upstream-baseline-behavior.ps1
GREEN upstream-baseline-static.ps1
SELF-TESTS: run=28 green=13 red=15
exit 1
```

#### Baseline: spec-gate

Command: `check-sgb-spec.ps1 -SpecPath project/synology-agent-script-maintain/Synology-git-backend-SPEC.md -BaseRef 4ec203a -BaselineFile skill/synology-git-backend/tests/spec-gate/baseline-subjects.txt -DeployRoot ~/.claude`. Exit code 1 (only baselined violations, new=0).

```
INFO C02-actions 26 actions in ValidateSet
OK C02-mutating-subset 15 mutating actions all in ValidateSet
OK C02-required-action rebase-continue present in ValidateSet and mutatingActions
OK C02-classified all 26 actions classified (15 mutating, 11 read-only)
MISMATCH AC1 C03-dryrun mutating actions that never read $DryRun (silently execute): write,remove,move,publish,archive-plan,push-files,delete-branch,write-commit,remove-commit,nas-commit-native,sync-upload-ahead,rebase-continue,merge-ff
SUBJECT C03-dryrun write
SUBJECT C03-dryrun remove
SUBJECT C03-dryrun move
SUBJECT C03-dryrun publish
SUBJECT C03-dryrun archive-plan
SUBJECT C03-dryrun push-files
SUBJECT C03-dryrun delete-branch
SUBJECT C03-dryrun write-commit
SUBJECT C03-dryrun remove-commit
SUBJECT C03-dryrun nas-commit-native
SUBJECT C03-dryrun sync-upload-ahead
SUBJECT C03-dryrun rebase-continue
SUBJECT C03-dryrun merge-ff
MISMATCH AC2 C04-result-fields no single function defines all 12 SPEC section 6 fields; fields absent from the whole script: repo,branch,action,requested_paths,published,verified,side_effects,requires_user_authorization,safe_next_action
SUBJECT C04-result-fields repo
SUBJECT C04-result-fields branch
SUBJECT C04-result-fields action
SUBJECT C04-result-fields requested_paths
SUBJECT C04-result-fields published
SUBJECT C04-result-fields verified
SUBJECT C04-result-fields side_effects
SUBJECT C04-result-fields requires_user_authorization
SUBJECT C04-result-fields safe_next_action
MISMATCH AC2 C04-statuses status values never produced in code: COMPLETED,ALREADY_SYNCED,BLOCKED
SUBJECT C04-statuses COMPLETED
SUBJECT C04-statuses ALREADY_SYNCED
SUBJECT C04-statuses BLOCKED
MISMATCH AC2 C04-partial-exit -WarnOnPushFailure downgrades a push failure to a warning with exit 0; no structured result function, so PARTIAL (non-zero) is never produced
SUBJECT C04-partial-exit WarnOnPushFailure
MISMATCH AC5 C05-stash-advice git stash push/pop/apply text in code (lines 1268,1436)
SUBJECT C05-stash-advice (a) SSH stash them first: ssh ... 'cd $RemoteRoot && git stash push -u -- <noise-paths>'
SUBJECT C05-stash-advice Write-Output "WARNING: autostash could not re-apply cleanly after the rebase -- another session's uncommitted changes are kept in the newest 'git stash' entry on the NAS (and may carry conflict markers). The rebase and the commit are fine; resolve with 'git stash pop' there. The push below still runs."
MISMATCH AC5 C05-autostash command lines that run pull --rebase --autostash (lines 1428,1432,2510)
SUBJECT C05-autostash Invoke-SSH -RemoteCmd "cd $RemoteRoot && git pull --rebase --autostash origin $pq" -Desc 'pull --rebase'
SUBJECT C05-autostash Invoke-SSH -RemoteCmd "cd $RemoteRoot && git pull --rebase --autostash origin" -Desc 'pull --rebase'
SUBJECT C05-autostash if ((Invoke-RcRaw "cd '$RemoteRoot' && git pull --rebase --autostash $UpstreamRemote $BranchName") -ne 0) {
MISMATCH AC6 C05-add-all unscoped git add -A fallback command (lines 1353)
SUBJECT C05-add-all Invoke-SSH -RemoteCmd "cd $RemoteRoot && git add -A" -Desc 'git add -A' | Out-Null
MISMATCH AC8 C05-ssh-loglevel & ssh without -o LogLevel=ERROR (lines 1497)
SUBJECT C05-ssh-loglevel & ssh -p $Port -i $SshKeyPath "${SshUser}@${RemoteHost}" "rm -f $tmpRemote $tmpRemote.paths" 2>$null | Out-Null
MISMATCH AC7 C06-silent-probe Invoke-SSH-Silent returns an empty string on ssh failure (failure is indistinguishable from "absent")
SUBJECT C06-silent-probe Invoke-SSH-Silent
MISMATCH AC9 C07-verify-published verify-published does not use merge-base --is-ancestor (compares HEADs for equality)
SUBJECT C07-verify-published verify-published
MISMATCH AC10 C08-nas-rev-sync nas-rev-sync runs git fetch (updates FETCH_HEAD / remote-tracking refs) although documented read-only
SUBJECT C08-nas-rev-sync nas-rev-sync
MISMATCH AC11 C09-action-count header says 17 Actions, ValidateSet has 26
SUBJECT C09-action-count header
MISMATCH AC11 C09-dead-claude-skills code branches on the claude-skills repo path, which no longer exists (lines 709,1105)
SUBJECT C09-dead-claude-skills if ($RemoteRoot -ne '/home/jenkins/claude-skills') { return }
SUBJECT C09-dead-claude-skills if ($Action -notin @('rev-parse', 'diff-paths') -and $RemoteRoot -eq '/home/jenkins/claude-skills') {
MISMATCH AC11 C09-force-contradiction script says -Force bypasses taxonomy in one place and never bypasses it in another
SUBJECT C09-force-contradiction Force
OK C09-skill-actions every action is listed in SKILL.md
OK C09-readme-actions every action is listed in README.md
OK C09-describe-capabilities describe capabilities cover every action
OK C10-safe-next-action safe_next_action documented
OK C10-spec-reference SPEC referenced
INFO C10-force-mention SKILL.md:27 (judge under sgb-5)
INFO C10-force-mention SKILL.md:35 (judge under sgb-5)
INFO C10-force-mention SKILL.md:36 (judge under sgb-5)
INFO C10-force-mention SKILL.md:42 (judge under sgb-5)
INFO C10-force-mention SKILL.md:47 (judge under sgb-5)
INFO C10-force-mention SKILL.md:109 (judge under sgb-5)
INFO C10-force-mention SKILL.md:111 (judge under sgb-5)
INFO C10-force-mention README.md:8 (judge under sgb-5)
INFO C10-force-mention README.md:10 (judge under sgb-5)
INFO C10-force-mention README.md:15 (judge under sgb-5)
MISMATCH AC13 C11-parallel-engine native-publish-verify.ps1 still sits in the skill directory (parallel publish engine, SPEC section 2.1)
SUBJECT C11-parallel-engine native-publish-verify.ps1
MISMATCH AC13 C11-parallel-engine-doc README/SKILL still reference native-publish-verify
SUBJECT C11-parallel-engine-doc docs
OK C12-version header, describe and SKILL all 2.22.1
INFO C12-base-version backend unchanged since BaseRef (v2.22.1); version-bump rule not yet applicable
MISMATCH AC15 C13-test-markers test files without '# Mode:' marker: [check-asset-shape.tests.ps1, check-remote-sync.tests.ps1, check-version-and-publish-scope.tests.ps1, hook-version-check.tests.ps1, identity-defaults-live.tests.ps1, identity-defaults.tests.ps1, local-path-normalizer.tests.ps1, merge-ff.tests.ps1, nas-rev-sync.tests.ps1, nas-sync-actions.tests.ps1, publish-dir-prefix-nested.tests.ps1, publish-many-paths.tests.ps1, publish-pull-autostash.tests.ps1, publish-staged-deletion.tests.ps1, publish-temp-worktree.tests.ps1, rebase-continue.tests.ps1, remote-root-normalizer.tests.ps1, remove-prune-and-write-verify.tests.ps1]; without '# SPEC-8.<n>' marker: [check-asset-shape.tests.ps1, check-remote-sync.tests.ps1, check-version-and-publish-scope.tests.ps1, hook-version-check.tests.ps1, identity-defaults-live.tests.ps1, identity-defaults.tests.ps1, local-path-normalizer.tests.ps1, merge-ff.tests.ps1, nas-rev-sync.tests.ps1, nas-sync-actions.tests.ps1, publish-dir-prefix-nested.tests.ps1, publish-many-paths.tests.ps1, publish-pull-autostash.tests.ps1, publish-staged-deletion.tests.ps1, publish-temp-worktree.tests.ps1, rebase-continue.tests.ps1, remote-root-normalizer.tests.ps1, remove-prune-and-write-verify.tests.ps1]
SUBJECT C13-test-markers check-asset-shape.tests.ps1
SUBJECT C13-test-markers check-remote-sync.tests.ps1
SUBJECT C13-test-markers check-version-and-publish-scope.tests.ps1
SUBJECT C13-test-markers hook-version-check.tests.ps1
SUBJECT C13-test-markers identity-defaults-live.tests.ps1
SUBJECT C13-test-markers identity-defaults.tests.ps1
SUBJECT C13-test-markers local-path-normalizer.tests.ps1
SUBJECT C13-test-markers merge-ff.tests.ps1
SUBJECT C13-test-markers nas-rev-sync.tests.ps1
SUBJECT C13-test-markers nas-sync-actions.tests.ps1
SUBJECT C13-test-markers publish-dir-prefix-nested.tests.ps1
SUBJECT C13-test-markers publish-many-paths.tests.ps1
SUBJECT C13-test-markers publish-pull-autostash.tests.ps1
SUBJECT C13-test-markers publish-staged-deletion.tests.ps1
SUBJECT C13-test-markers publish-temp-worktree.tests.ps1
SUBJECT C13-test-markers rebase-continue.tests.ps1
SUBJECT C13-test-markers remote-root-normalizer.tests.ps1
SUBJECT C13-test-markers remove-prune-and-write-verify.tests.ps1
MISMATCH AC15 C13-categories SPEC section 8 categories with no marked test: 2,3,4,5,7
SUBJECT C13-categories 2
SUBJECT C13-categories 3
SUBJECT C13-categories 4
SUBJECT C13-categories 5
SUBJECT C13-categories 7
MISMATCH AC15 C13-hardcoded-path tests hard-code a C:\Users\<name> path: check-remote-sync.tests.ps1, local-path-normalizer.tests.ps1, nas-sync-actions.tests.ps1
SUBJECT C13-hardcoded-path check-remote-sync.tests.ps1
SUBJECT C13-hardcoded-path local-path-normalizer.tests.ps1
SUBJECT C13-hardcoded-path nas-sync-actions.tests.ps1
MISMATCH AC15 C13-offline-runner no offline-only test runner (tests\**\run-offline*.ps1)
SUBJECT C13-offline-runner run-offline
INFO C13-live-test read-ref.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test upload-guard.tests.ps1 is Live (not executed by the gate)
MISMATCH AC-NONE C14-sidecar-under-force baseline sidecar (.basehash) is written only when -not $Force (lines 1701,1776,2047,2414); SPEC section 4/8 cat.6 baseline rule; no main-item AC covers it -> amend the main Contract
SUBJECT C14-sidecar-under-force if ($newHash) { Set-Content -Path $baseHashFile -Value $newHash -Encoding ASCII -NoNewline }
SUBJECT C14-sidecar-under-force if ($newHash) { Set-Content -Path $baseHashFile -Value $newHash -Encoding ASCII -NoNewline } #2
SUBJECT C14-sidecar-under-force if ($newHash) { Set-Content -Path "$($it.local).basehash" -Value $newHash -Encoding ASCII -NoNewline }
SUBJECT C14-sidecar-under-force if ($newHash) { Set-Content -Path "$($it.local).basehash" -Value $newHash -Encoding ASCII -NoNewline } #2
OK C15-skill-questions sgb-1..9 all present
OK C15-command commands\sgb-spec-gate.md present
OK C15-manifest install-items.json has the type:command entry
OK C15-deployed-copy deployed command copy is byte-equal to source
OK C16-skill-ascii SKILL.md is ASCII
OK C16-no-checklist no CHECKLIST.md
INFO C17-dynamic AC3 (retry checks state first), AC4 (second hop PARTIAL), AC17-AC20, AC22-AC24 are not statically checkable: judged by tests, sgb-2..9 and QA
SUMMARY mismatches=21 new=0 stale=0
exit 1
```

#### Baseline: check-state-items-consistency

Exit 0, no ORPHANED/DANGLING/MISPLACED.

#### T RED (before the change)

Run of T against the tree at 4ec203a (B) plus T only, with `Restore-PublishedLocalCopies` not yet defined:

```
FAIL: Restore-PublishedLocalCopies is not defined in upstream-baseline.ps1
exit 1
```

#### T GREEN (after the change)

Command: `powershell -NoProfile -File skill/synology-git-backend/tests/self/publish-restore-local-copy.ps1`, on the tree at e089223:

```
PASS: (a) tracked edited copy restored to HEAD, no status entry
PASS: (b) untracked published copy removed, no status entry
PASS: (c) differing copy kept byte for byte and printed as LEFT
PASS: (d) a peer's dirty tracked file and untracked file untouched
PASS: (e) a copy outside every git work tree untouched
PASS: (f) entry whose clone path differs from remote untouched
PASS: git status --short after = before the restore minus the two published copies
PASS: a second run restores nothing
PASS: unreadable published blob: file left and printed
PASS: main script calls Restore-PublishedLocalCopies in sync-upload-ahead after Invoke-PublishCore
PASS: published blob is read from the published commit (rev-parse <sha>:<remote>)
PASS: the call is after the temp-worktree cleanup (finally), so a publish that threw restores nothing
GREEN: a publish leaves no uncommitted copy of a published file in the local clone; a differing copy is only printed
exit 0
```

#### verify.ps1 (branch b1 verification script)

RED run on a B tree plus T and the two verify scripts:

```
RED: T exit 1 : FAIL: Restore-PublishedLocalCopies is not defined in upstream-baseline.ps1
RED: header line 1 not 2.23.0
RED: describe version not 2.23.0
RED: SKILL.md version not v2.23.0
RED: verify-skill-diff.ps1 exit 1 : RED: no changed line in SKILL.md
RED: verify-readme.ps1 exit 1 : RED: no changed line in README.md
exit 1
```

GREEN run on the changed tree (e089223):

```
GREEN
exit 0
```

#### Final: run-self-tests

Command: `powershell -NoProfile -File run-self-tests.ps1 -AssetPath skill/synology-git-backend` on the tree at e089223 (after the change). Every test that the baseline lists as GREEN is GREEN here (13 of 13), plus T `publish-restore-local-copy.ps1`; the 15 RED are the same 15 as the baseline (literal-source rule or timeout).

```
RED check-remote-sync-paths-and-eol.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
GREEN fetch-upstream-ref-no-identity-config.ps1
GREEN publish-restore-local-copy.ps1
RED run-regression-pull-autostash.ps1: timeout after 120s
RED synology-git-backend-bullet-2.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
RED synology-git-backend-call-convention-v2171.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
GREEN synology-git-backend-merge-ff-v2190.ps1
RED synology-git-backend-new-coauthoredby-fallback-removed.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
RED synology-git-backend-new-companion-connection-defaults.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
RED synology-git-backend-new-companion-contract-plan-pointer.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
RED synology-git-backend-new-companion-no-modify-main.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
RED synology-git-backend-new-companion-stat-truncation-trap.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
RED synology-git-backend-new-companion-two-interfaces.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
RED synology-git-backend-new-identity-defaults-v2160.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
GREEN synology-git-backend-new-invoke-publishcore-staged-fix.ps1
GREEN synology-git-backend-new-local-path-normalizer-v2132.ps1
RED synology-git-backend-new-native-publish-verify-recommend.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
GREEN synology-git-backend-new-publish-staged-deletion-v2130.ps1
GREEN synology-git-backend-new-remote-root-normalizer-v2131.ps1
RED synology-git-backend-new-section-summary.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
RED synology-git-backend-pull-autostash-v2170.ps1: network/remote command in source ('git pull'); a self-test only reads the local working tree
GREEN synology-git-backend-read-ref-v2200.ps1
RED synology-git-backend-rebase-continue-v2180.ps1: network/remote command in source ('ssh'); a self-test only reads the local working tree
GREEN synology-git-backend-spec-gate-no-new.ps1
GREEN upload-guard-behavior.ps1
GREEN upload-guard-runner-scope.ps1
GREEN upload-guard-static.ps1
GREEN upstream-baseline-behavior.ps1
GREEN upstream-baseline-static.ps1
SELF-TESTS: run=29 green=14 red=15
exit 1
```

#### Final: spec-gate

Command: `check-sgb-spec.ps1 -SpecPath project/synology-agent-script-maintain/Synology-git-backend-SPEC.md -BaseRef 4ec203a -BaselineFile skill/synology-git-backend/tests/spec-gate/baseline-subjects.txt -DeployRoot ~/.claude` against the changed working tree. Exit code 1 (only baselined violations, new=0; the baseline run was also exit 1, 21 mismatches).

```
INFO C02-actions 26 actions in ValidateSet
OK C02-mutating-subset 15 mutating actions all in ValidateSet
OK C02-required-action rebase-continue present in ValidateSet and mutatingActions
OK C02-classified all 26 actions classified (15 mutating, 11 read-only)
MISMATCH AC1 C03-dryrun mutating actions that never read $DryRun (silently execute): write,remove,move,publish,archive-plan,push-files,delete-branch,write-commit,remove-commit,nas-commit-native,sync-upload-ahead,rebase-continue,merge-ff
SUBJECT C03-dryrun write
SUBJECT C03-dryrun remove
SUBJECT C03-dryrun move
SUBJECT C03-dryrun publish
SUBJECT C03-dryrun archive-plan
SUBJECT C03-dryrun push-files
SUBJECT C03-dryrun delete-branch
SUBJECT C03-dryrun write-commit
SUBJECT C03-dryrun remove-commit
SUBJECT C03-dryrun nas-commit-native
SUBJECT C03-dryrun sync-upload-ahead
SUBJECT C03-dryrun rebase-continue
SUBJECT C03-dryrun merge-ff
MISMATCH AC2 C04-result-fields no single function defines all 12 SPEC section 6 fields; fields absent from the whole script: repo,branch,action,requested_paths,published,verified,side_effects,requires_user_authorization,safe_next_action
SUBJECT C04-result-fields repo
SUBJECT C04-result-fields branch
SUBJECT C04-result-fields action
SUBJECT C04-result-fields requested_paths
SUBJECT C04-result-fields published
SUBJECT C04-result-fields verified
SUBJECT C04-result-fields side_effects
SUBJECT C04-result-fields requires_user_authorization
SUBJECT C04-result-fields safe_next_action
MISMATCH AC2 C04-statuses status values never produced in code: COMPLETED,ALREADY_SYNCED,BLOCKED
SUBJECT C04-statuses COMPLETED
SUBJECT C04-statuses ALREADY_SYNCED
SUBJECT C04-statuses BLOCKED
MISMATCH AC2 C04-partial-exit -WarnOnPushFailure downgrades a push failure to a warning with exit 0; no structured result function, so PARTIAL (non-zero) is never produced
SUBJECT C04-partial-exit WarnOnPushFailure
MISMATCH AC5 C05-stash-advice git stash push/pop/apply text in code (lines 1272,1440)
SUBJECT C05-stash-advice (a) SSH stash them first: ssh ... 'cd $RemoteRoot && git stash push -u -- <noise-paths>'
SUBJECT C05-stash-advice Write-Output "WARNING: autostash could not re-apply cleanly after the rebase -- another session's uncommitted changes are kept in the newest 'git stash' entry on the NAS (and may carry conflict markers). The rebase and the commit are fine; resolve with 'git stash pop' there. The push below still runs."
MISMATCH AC5 C05-autostash command lines that run pull --rebase --autostash (lines 1432,1436,2522)
SUBJECT C05-autostash Invoke-SSH -RemoteCmd "cd $RemoteRoot && git pull --rebase --autostash origin $pq" -Desc 'pull --rebase'
SUBJECT C05-autostash Invoke-SSH -RemoteCmd "cd $RemoteRoot && git pull --rebase --autostash origin" -Desc 'pull --rebase'
SUBJECT C05-autostash if ((Invoke-RcRaw "cd '$RemoteRoot' && git pull --rebase --autostash $UpstreamRemote $BranchName") -ne 0) {
MISMATCH AC6 C05-add-all unscoped git add -A fallback command (lines 1357)
SUBJECT C05-add-all Invoke-SSH -RemoteCmd "cd $RemoteRoot && git add -A" -Desc 'git add -A' | Out-Null
MISMATCH AC8 C05-ssh-loglevel & ssh without -o LogLevel=ERROR (lines 1501)
SUBJECT C05-ssh-loglevel & ssh -p $Port -i $SshKeyPath "${SshUser}@${RemoteHost}" "rm -f $tmpRemote $tmpRemote.paths" 2>$null | Out-Null
MISMATCH AC7 C06-silent-probe Invoke-SSH-Silent returns an empty string on ssh failure (failure is indistinguishable from "absent")
SUBJECT C06-silent-probe Invoke-SSH-Silent
MISMATCH AC9 C07-verify-published verify-published does not use merge-base --is-ancestor (compares HEADs for equality)
SUBJECT C07-verify-published verify-published
MISMATCH AC10 C08-nas-rev-sync nas-rev-sync runs git fetch (updates FETCH_HEAD / remote-tracking refs) although documented read-only
SUBJECT C08-nas-rev-sync nas-rev-sync
MISMATCH AC11 C09-action-count header says 17 Actions, ValidateSet has 26
SUBJECT C09-action-count header
MISMATCH AC11 C09-dead-claude-skills code branches on the claude-skills repo path, which no longer exists (lines 713,1109)
SUBJECT C09-dead-claude-skills if ($RemoteRoot -ne '/home/jenkins/claude-skills') { return }
SUBJECT C09-dead-claude-skills if ($Action -notin @('rev-parse', 'diff-paths') -and $RemoteRoot -eq '/home/jenkins/claude-skills') {
MISMATCH AC11 C09-force-contradiction script says -Force bypasses taxonomy in one place and never bypasses it in another
SUBJECT C09-force-contradiction Force
OK C09-skill-actions every action is listed in SKILL.md
OK C09-readme-actions every action is listed in README.md
OK C09-describe-capabilities describe capabilities cover every action
OK C10-safe-next-action safe_next_action documented
OK C10-spec-reference SPEC referenced
INFO C10-force-mention SKILL.md:27 (judge under sgb-5)
INFO C10-force-mention SKILL.md:35 (judge under sgb-5)
INFO C10-force-mention SKILL.md:36 (judge under sgb-5)
INFO C10-force-mention SKILL.md:42 (judge under sgb-5)
INFO C10-force-mention SKILL.md:47 (judge under sgb-5)
INFO C10-force-mention SKILL.md:109 (judge under sgb-5)
INFO C10-force-mention SKILL.md:111 (judge under sgb-5)
INFO C10-force-mention README.md:8 (judge under sgb-5)
INFO C10-force-mention README.md:10 (judge under sgb-5)
INFO C10-force-mention README.md:15 (judge under sgb-5)
MISMATCH AC13 C11-parallel-engine native-publish-verify.ps1 still sits in the skill directory (parallel publish engine, SPEC section 2.1)
SUBJECT C11-parallel-engine native-publish-verify.ps1
MISMATCH AC13 C11-parallel-engine-doc README/SKILL still reference native-publish-verify
SUBJECT C11-parallel-engine-doc docs
OK C12-version header, describe and SKILL all 2.23.0
OK C12-base-version version bumped v2.22.1 -> v2.23.0 since BaseRef
MISMATCH AC15 C13-test-markers test files without '# Mode:' marker: [check-asset-shape.tests.ps1, check-remote-sync.tests.ps1, check-version-and-publish-scope.tests.ps1, hook-version-check.tests.ps1, identity-defaults-live.tests.ps1, identity-defaults.tests.ps1, local-path-normalizer.tests.ps1, merge-ff.tests.ps1, nas-rev-sync.tests.ps1, nas-sync-actions.tests.ps1, publish-dir-prefix-nested.tests.ps1, publish-many-paths.tests.ps1, publish-pull-autostash.tests.ps1, publish-staged-deletion.tests.ps1, publish-temp-worktree.tests.ps1, rebase-continue.tests.ps1, remote-root-normalizer.tests.ps1, remove-prune-and-write-verify.tests.ps1]; without '# SPEC-8.<n>' marker: [check-asset-shape.tests.ps1, check-remote-sync.tests.ps1, check-version-and-publish-scope.tests.ps1, hook-version-check.tests.ps1, identity-defaults-live.tests.ps1, identity-defaults.tests.ps1, local-path-normalizer.tests.ps1, merge-ff.tests.ps1, nas-rev-sync.tests.ps1, nas-sync-actions.tests.ps1, publish-dir-prefix-nested.tests.ps1, publish-many-paths.tests.ps1, publish-pull-autostash.tests.ps1, publish-staged-deletion.tests.ps1, publish-temp-worktree.tests.ps1, rebase-continue.tests.ps1, remote-root-normalizer.tests.ps1, remove-prune-and-write-verify.tests.ps1]
SUBJECT C13-test-markers check-asset-shape.tests.ps1
SUBJECT C13-test-markers check-remote-sync.tests.ps1
SUBJECT C13-test-markers check-version-and-publish-scope.tests.ps1
SUBJECT C13-test-markers hook-version-check.tests.ps1
SUBJECT C13-test-markers identity-defaults-live.tests.ps1
SUBJECT C13-test-markers identity-defaults.tests.ps1
SUBJECT C13-test-markers local-path-normalizer.tests.ps1
SUBJECT C13-test-markers merge-ff.tests.ps1
SUBJECT C13-test-markers nas-rev-sync.tests.ps1
SUBJECT C13-test-markers nas-sync-actions.tests.ps1
SUBJECT C13-test-markers publish-dir-prefix-nested.tests.ps1
SUBJECT C13-test-markers publish-many-paths.tests.ps1
SUBJECT C13-test-markers publish-pull-autostash.tests.ps1
SUBJECT C13-test-markers publish-staged-deletion.tests.ps1
SUBJECT C13-test-markers publish-temp-worktree.tests.ps1
SUBJECT C13-test-markers rebase-continue.tests.ps1
SUBJECT C13-test-markers remote-root-normalizer.tests.ps1
SUBJECT C13-test-markers remove-prune-and-write-verify.tests.ps1
MISMATCH AC15 C13-categories SPEC section 8 categories with no marked test: 2,3,4,5,7
SUBJECT C13-categories 2
SUBJECT C13-categories 3
SUBJECT C13-categories 4
SUBJECT C13-categories 5
SUBJECT C13-categories 7
MISMATCH AC15 C13-hardcoded-path tests hard-code a C:\Users\<name> path: check-remote-sync.tests.ps1, local-path-normalizer.tests.ps1, nas-sync-actions.tests.ps1
SUBJECT C13-hardcoded-path check-remote-sync.tests.ps1
SUBJECT C13-hardcoded-path local-path-normalizer.tests.ps1
SUBJECT C13-hardcoded-path nas-sync-actions.tests.ps1
MISMATCH AC15 C13-offline-runner no offline-only test runner (tests\**\run-offline*.ps1)
SUBJECT C13-offline-runner run-offline
INFO C13-live-test read-ref.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test upload-guard.tests.ps1 is Live (not executed by the gate)
MISMATCH AC-NONE C14-sidecar-under-force baseline sidecar (.basehash) is written only when -not $Force (lines 1705,1780,2051,2426); SPEC section 4/8 cat.6 baseline rule; no main-item AC covers it -> amend the main Contract
SUBJECT C14-sidecar-under-force if ($newHash) { Set-Content -Path $baseHashFile -Value $newHash -Encoding ASCII -NoNewline }
SUBJECT C14-sidecar-under-force if ($newHash) { Set-Content -Path $baseHashFile -Value $newHash -Encoding ASCII -NoNewline } #2
SUBJECT C14-sidecar-under-force if ($newHash) { Set-Content -Path "$($it.local).basehash" -Value $newHash -Encoding ASCII -NoNewline }
SUBJECT C14-sidecar-under-force if ($newHash) { Set-Content -Path "$($it.local).basehash" -Value $newHash -Encoding ASCII -NoNewline } #2
OK C15-skill-questions sgb-1..9 all present
OK C15-command commands\sgb-spec-gate.md present
OK C15-manifest install-items.json has the type:command entry
OK C15-deployed-copy deployed command copy is byte-equal to source
OK C16-skill-ascii SKILL.md is ASCII
OK C16-no-checklist no CHECKLIST.md
INFO C17-dynamic AC3 (retry checks state first), AC4 (second hop PARTIAL), AC17-AC20, AC22-AC24 are not statically checkable: judged by tests, sgb-2..9 and QA
SUMMARY mismatches=21 new=0 stale=0
exit 1
```

#### verify-skill-diff

```
GREEN: 4 changed lines, all version or sync-upload-ahead bullet; bullet holds Restore-PublishedLocalCopies, RESTORED:, LEFT:
exit 0
```

#### verify-readme

```
GREEN: 2 changed lines, all the version-sentence bullet, which contains v2.23.0
exit 0
```

#### check-contract-ready

```
GREEN: Contract is ready (15 acceptance criteria, 10 correspondence rows)
```

#### check-references (section 3)

Command: `check-references.ps1 -RepoRoot <repo-root> -Paths skill/synology-git-backend/synology-git-backend.ps1,skill/synology-git-backend/upstream-baseline.ps1,skill/synology-git-backend/SKILL.md,skill/synology-git-backend/README.md,skill/synology-git-backend/tests/self/publish-restore-local-copy.ps1,project/synology-agent-script-maintain/STATE.md,project/synology-agent-script-maintain/items/todo-sgb-publish-recipe-leaves-local-clone-dirty-20261022` (exit 0). The changed path `project/synology-agent-script-maintain/items/todo-sgb-publish-recipe-leaves-local-clone-dirty-20261022.md` (the flat item file) no longer exists: it is the same item moved into the folder `project/synology-agent-script-maintain/items/todo-sgb-publish-recipe-leaves-local-clone-dirty-20261022/item.md` by the folder conversion, so `-Paths` names the folder, which covers `item.md`, `history.md` and `execution/*`; the gate is run with `-ChangedPaths` listing the 11 existing changed paths (`git diff --name-only 4ec203a HEAD` minus that deleted flat path).

```
README.md: Already a pro? Just edit this README.md and make it your own. Want to make it easy? [Use the template at the bottom](#editing-this-readme)!
commands/auto-project-run.md: 3. 專案所維護的 asset 的 `README.md`／`SKILL.md`（以及其 command 檔）。
commands/auto-project-run.md: 1. `STATE.md`／`README.md` 明示的核心參照文件（例如 `AGENT-ENVIRONMENT-ARCHITECTURE.md`）。
commands/auto-project-run.md: 3. 專案所維護的 asset 的 `README.md`／`SKILL.md`（以及其 command 檔）。
commands/auto-project-run.md:   - **結果來源**（例如 `/home/jenkins/SynoCam/CIENVS/logs/latest`，或「把問題記錄到 <專案> 裡面 items」）→ 步驟 1 之前先讀該來源，把發現的問題逐條記成 `items/todo-<slug>
commands/auto-project-run.md: 1. `STATE.md`／`README.md` 明示的核心參照文件（例如 `AGENT-ENVIRONMENT-ARCHITECTURE.md`）。
commands/auto-project-run.md: 讀 `STATE.md` 與 `items/` 底下每一項（含資料夾形式的 `items/<prefix>-<slug>/item.md`）。逐項對照核心文件與 repo／環境的實際狀態，判定為以下其一：
commands/auto-project-run.md: 2. `STATE.md` 對應列移到已完成表，摘要欄補一句結案依據（日期＋證據，例如 commit、檔案路徑、實測結果）。
commands/auto-project-run.md: - 還沒有 → 新增 `items/todo-<slug>.md`，寫明：觀察到的現象（列出涵蓋的症狀 item）、推測的機制缺口、讓問題不再出現的方向。`STATE.md` 加一列。
commands/close-check-rumi.md: - NAS 端有未提交異動且已逐檔確認沒問題 → 在 NAS 端原生 `git commit -m <msg> --only -- <確認的路徑>` 只 commit 這些檔案，再 `push` 到上游，不透過 `synology-git-backend.ps
commands/close-check-rumi.md: 1. 執行 `skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath <本專案目錄> -FixOrphan`。腳本以檔名為鍵，對每個 ORPHANED 檔案補一列索引（冪等，重複執行
commands/close-check-rumi.md: 依序執行下列七步。**本 command 只描述流程順序與參數覆蓋，不展開方法細節**——各步驟的方法一律以其委派對象為準。步驟 1 全程只讀；步驟 2 主動把三層拉到完全同步，非只讀；步�
commands/close-check-rumi.md: > 1. Intent 2 中不需要 LLM 介入的固定動作 → 立刻加入待辦存到 `/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain`，不等使用者回覆、這層沒有前提條件。�
commands/close-check-rumi.md: 執行過程中若遇到 agent 沒有能力直接處理的事情（例如：被 hook/自動模式權限分類器擋下、需要人工判斷才能定案的合併衝突或治理資產版本落差、其他 session 併發中尚未完成的工作等
commands/close-check-rumi.md: 2. 現象已不成立且屬事實類（不涉及需要使用者價值裁示的取捨）→ 自行 `rename-then-archive`（`git mv` 到 `archive/`），並只修改該 item 自己在 `STATE.md` 的索引列為已解決（連
commands/close-check-rumi.md: 5. 自行封存的 item 於步驟 7 回報時，以其 `STATE.md` 已解決列逐項列出作為佐證。
commands/close-check-rumi.md: 本步驟執行完畢前，固定對本專案 `STATE.md` 與 `items/`／`archive/` 目錄做一次機械化一致性核對與補列：
commands/close-check-rumi.md: 回報不得以「待使用者裁示」「待使用者決定」等需要使用者即時回覆才能續行的語氣收尾——本 command 執行完使用者即關閉視窗、不會回覆，任何留待回覆的措辭都會造成資訊遺失。開始�
commands/sgb-spec-gate.md:    Baseline mode: add `-BaselineFile "<skill-root>\tests\spec-gate\baseline-subjects.txt"`. The script then prints `NEW <check-id> <subject>` for a violation the baseline do
project/close-check-rumi/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/close-check-rumi/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/personal-memory/README.md: - `slug` 沿用該 MEMORY 在其來源（如 `close-session-check/SKILL.md` KNOWLEDGE INDEX、本機 MEMORY 檔）裡的條目名稱。
project/space-install/README.md:   `agent-workspace-maintain` 專案負責，見該專案 `README.md`）
project/space-install/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/space-install/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
skill/auto-project-run/README.md: - 提供 `script/archive_item.py`：把 Index+items 專案裡一個已完成的 item 封存，並同步 STATE.md 的索引與連結。
skill/auto-project-run/README.md: - 一次呼叫完成四件事：STATE.md 待辦列移除、已完成索引加一列、item 搬到 `archive/`（`todo-` 改 `done-`）、全專案內指向舊路徑的連結改寫。
skill/auto-project-run/README.md: - 找不到 item、封存目標已存在、STATE.md 沒有指向該 item 的列，三種情況都以非 0 結束，且 STATE.md 與 items 不被改動。
skill/auto-project-run/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/auto-project-run/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/auto-project-run/SKILL.md: description: Scripts that take over the purely mechanical steps of /auto-project-run. Currently ships archive_item.py, which archives a finished item of an Index+items
skill/auto-project-run/SKILL.md: Deterministic helpers so the agent does not hand-edit STATE.md and move item files itself.
skill/auto-project-run/SKILL.md: - `<project-root>` holds `STATE.md`, `items/` and `archive/`.
skill/auto-project-run/SKILL.md: Effects, in order: remove the pending-table row that links to the item, append a completed-index row dated today, write STATE.md, move the item to `archive/done-<slug>
skill/auto-project-run/SKILL.md: Exit codes: 0 done; 1 no STATE.md row links to the item (nothing changed); 2 bad arguments. A missing item or an existing archive target raises `ValueError` before any
skill/close-check-rumi-scan/README.md: - 每個 item 剛好一列，格式為 `RESULT<TAB>檔名<TAB>說明`，依檔名排序；`README.md`、底線開頭的檔、非 `.md` 檔不算 item。
skill/close-check-rumi-scan/README.md: - 腳本不封存、不改 STATE.md、不寫任何檔案；封存仍由 `/close-check-rumi` 依自己的規則處理。
skill/close-check-rumi-scan/SKILL.md: 1. Read `README.md` to confirm what "done" looks like.
skill/close-check-rumi-scan/SKILL.md: - Reads every `*.md` in `<items-dir>` except `README.md` and names starting with `_`.
skill/close-check-rumi-scan/SKILL.md: - An item is enforced when its name is `close-check-rumi-item-<YYYYMMDD-HHMMSS>-<4hex>-<slug>.md` with a timestamp at or after the cutoff (default `20261021-00000
skill/close-check-rumi-scan/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/close-check-rumi-scan/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md`
skill/permission-lifecycle/README.md: - 完整 hook 邏輯、I/O 契約、CLI 參數判準、目錄結構、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md`
skill/permission-lifecycle/README.md: - 稽核提示與 wildcard 建議統一請 Claude 覆寫更新 `permission-lifecycle-audit` project 的 `STATE.md`（v1.9.0 起，不再累積 TODO 條目）。
skill/permission-lifecycle/SKILL.md: **Migration background** (v1.6.0): before v1.5.4 this section had a built-in Script Gateway SOP + an "add a rule vs. wrap a script" decision table. On 2026-08-02 a
skill/permission-lifecycle/SKILL.md: | (a) Raw ssh git write against `git.synology.inc` (`rumilu/claude-skills`) | `ssh` + `git.synology.inc` (quote-stripped scan) **and** `rumilu` + `commit\|push\|re
skill/permission-lifecycle/SKILL.md: **Rule (b) standing exemption (v1.22.0, user ruling 2026-10-16)**: a `synology-git-backend.ps1` call whose `-RemoteRoot` is `/home/jenkins/agent-workspace` or `/ho
skill/permission-lifecycle/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for this session.
skill/permission-lifecycle/SKILL.md: 1. Read `README.md` -- confirm the goal bullets are satisfied.
skill/permission-lifecycle/SKILL.md: `hook-session-start.ps1` records one entry per day of the user-wide `~/.claude/settings.json` allow list into `rule-log.jsonl` (the count comes from the shared `Ge
skill/permission-lifecycle/SKILL.md: Whichever signal fires, a reminder is injected: **please have Claude update the `permission-lifecycle-audit` project's `STATE.md`** (an overwrite-in-place record o
skill/permission-lifecycle/SKILL.md: | **Full logic** | 1) dot-source `lib-analysis.ps1` to get `$PL_RULE_GROWTH_THRESHOLD` (v1.4.1 = 30). 2) Compute `currentCount` with `Get-PLRuleCount` (user-wide `
skill/permission-lifecycle/SKILL.md: | **Purpose** | Detect two signals, and inject a reminder asking Claude to update the `permission-lifecycle-audit` project's `STATE.md` (**not** allow-once countin
skill/permission-lifecycle/SKILL.md: | **I/O contract** | Input: UserPromptSubmit's stdin (not parsed by this hook). Output to stdout (gets injected into Claude's context):<br>`[permission-lifecycle] 
skill/permission-lifecycle/archive/v1.1.0/README.md: 2. 依 SKILL.md 的「C. 稽核流程」步驟執行
skill/permission-lifecycle/archive/v1.2.0/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.2.0/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.2.1/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.2.1/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.3.0/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.3.0/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.6.2/README.md: > v1.6.0 起原「Script Gateway」子系統（把重複操作包成 script）遷出至 [[asset-governance]] create-flow——那才是資產化的自然發生地。SKILL.md §A 保�
skill/permission-lifecycle/archive/v1.6.2/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.6.2/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.6.2/SKILL.md: **遷出背景**（v1.6.0）：v1.5.4 前本節內建 Script Gateway SOP + 「加 rule vs 包 script」判準表。2026-08-02 診斷 exec-log 384 筆、`[NO RULE]` 14 條，*
skill/permission-lifecycle/archive/v1.7.0/README.md: > v1.6.0 起原「Script Gateway」子系統（把重複操作包成 script）遷出至 [[asset-governance]] create-flow——那才是資產化的自然發生地。SKILL.md §A 保�
skill/permission-lifecycle/archive/v1.7.0/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.7.0/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.7.0/SKILL.md: **遷出背景**（v1.6.0）：v1.5.4 前本節內建 Script Gateway SOP + 「加 rule vs 包 script」判準表。2026-08-02 診斷 exec-log 384 筆、`[NO RULE]` 14 條，*
skill/synology-agent-script/README.md: - skills-delete performs the asset-set-mandated archive flow (remote tar.gz to 08-archive/skill/, original path removed, committed, pushed) through synology-git-
skill/synology-agent-script/README.md: - All actions share a single config file; synology-git-backend.ps1 handles SSH transport
skill/synology-agent-script/README.md: - skills-delete performs the asset-set-mandated archive flow (remote tar.gz to 08-archive/skill/, original path removed, committed, pushed) through synology-git-
skill/synology-agent-script/SKILL.md: description: Unified agent CLI for general local file operations on this machine (skills-* / memory-* / archive-move / guarded-replace / git-sync-* actions). Spli
skill/synology-agent-script/SKILL.md: a plain UNC network-share path -- no git/ssh, no synology-git-backend.ps1
skill/synology-agent-script/SKILL.md: asset's boundary (synology-git-backend.ps1 owns anything that needs a
skill/synology-agent-script/SKILL.md: the original path, commit, push) through `synology-git-backend.ps1`'s
skill/synology-agent-script/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-agent-script.ps1` and its actions below; this SKILL.md is the entry map, not the runtime.
skill/synology-agent-script/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for the current session.
skill/synology-agent-script/SKILL.md: 2. If the current task conflicts with `README.md` bullets, stop and clarify with the user before proceeding.
skill/synology-agent-script/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/synology-agent-script/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/synology-git-backend/README.md: - 這是 script 資產（class: script），主體是 `synology-git-backend.ps1`，透過 SSH 對 Jenkins host 上的 git working tree 做遠端 git 操作，服務 `asset-storage-path` 
skill/synology-git-backend/README.md: - `synology-git-backend.ps1` 提供 26 個契約動作（status / read / write / list / remove / move / publish / describe / rev-parse / diff-paths / find / grep / log / 
skill/synology-git-backend/README.md: - 除本路徑外另有兩個實體部署點（`06-utils/claude-tools/synology-git-backend.ps1` 與本機非 git 管控的 `C:\Users\User\.claude\tools\synology-git-backend\synology-gi
skill/synology-git-backend/README.md: - 與本體 `synology-git-backend.ps1` 同資料夾下的獨立新檔案，**不修改、不依賴**本體的
skill/synology-git-backend/README.md: - v2.21.0 新增 Upstream baseline rule：判斷「已發布」「變更了哪些路徑」「改動前基準」一律以上游 commit（fetch 後的 `<upstream remote>/<branch>`，或指定 sha）為基�
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（
skill/synology-git-backend/README.md: - `synology-git-backend.ps1` 提供 26 個契約動作（status / read / write / list / remove / move / publish / describe / rev-parse / diff-paths / find / grep / log / 
skill/synology-git-backend/README.md: - Header 版本、`describe` 輸出的 `version`、SKILL.md frontmatter `version` 三處必須一致；三者目前已一併收斂到 v2.23.0（v2.23.0 在 `sync-upload-ahead` 發布成功後，
skill/synology-git-backend/README.md: - MEMORY `[[reference-asset-storage-path-synology-git-backend-script]]` 是本機安裝路徑的權威來源；原本記載在此的兩筆舊 MEMORY slug 經 2026-10-02 全文搜尋確認已不�
skill/synology-git-backend/README.md: - Header 版本、`describe` 輸出的 `version`、SKILL.md frontmatter `version` 三處必須一致；三者目前已一併收斂到 v2.23.0（v2.23.0 在 `sync-upload-ahead` 發布成功後，
skill/synology-git-backend/README.md:   match any files` 中止整個 publish（2026-10-02 close-check-rumi STATE.md 發布時實際踩到，當下
skill/synology-git-backend/SKILL.md: description: PowerShell script asset -- synology-git backend for asset-storage-path. Main entry is `synology-git-backend.ps1`; SKILL.md documents capabilities.
skill/synology-git-backend/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-git-backend.ps1` and its 26 contract actions; this SKILL.md is the entry map, not the runtime.
skill/synology-git-backend/SKILL.md: $backend = Join-Path $env:USERPROFILE '.claude\skills\synology-git-backend\synology-git-backend.ps1'
skill/synology-git-backend/SKILL.md: powershell -NoProfile -File "<home>\.claude\skills\synology-git-backend\synology-git-backend.ps1" -Action <action> -RemoteRoot <repo-abs-path> ...
skill/synology-git-backend/SKILL.md: Why: the permission allow rules match the command prefix `powershell -NoProfile -File *synology-git-backend.ps1*` (and the same with `-ExecutionPolicy Bypass`). On
skill/synology-git-backend/SKILL.md: Rule: before any change to `synology-git-backend.ps1` is published, run the script with the baseline file; the run must show neither NEW nor STALE. When a change f
skill/synology-git-backend/SKILL.md: - **Upload guard (v2.22.0, NEW)** -- a whole-file upload replaces the upstream copy, so `write`, `write-commit`, `push-files`, `sync-upload-ahead` (every mode, `-T
skill/synology-git-backend/SKILL.md: - **Upstream baseline rule (v2.21.0, NEW)** -- "published", "which paths changed" and "state before the change" are always judged against the upstream commit (`<up
skill/synology-git-backend/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for the current session.
skill/synology-git-backend/SKILL.md: 2. If the current task conflicts with `README.md` bullets, stop and clarify with the user before proceeding.
skill/synology-git-backend/SKILL.md: 1. Read `README.md` -- understand the intended outcome for this session.
skill/synology-git-backend/SKILL.md: 3. Self-review against `README.md`'s goal bullets before declaring done.
```

Re-read of the associated files whose semantics could change: `commands/sgb-spec-gate.md` (spec-gate usage, unchanged by this run), `skill/synology-agent-script/` (its `git-sync-upload-ahead` calls the backend `sync-upload-ahead` with the clone as `local`; that clone is already committed, so `git status --porcelain -- <rel>` is empty and `Restore-PublishedLocalCopies` skips every entry, nothing changes), `skill/permission-lifecycle/SKILL.md` (matches by call pattern only, no semantic dependency), `skill/synology-git-backend/SKILL.md` and `README.md` (changed in this run). The other lines are basename matches on `README.md`/`SKILL.md` or `synology-git-backend.ps1` mentions that state no behaviour of `sync-upload-ahead`. Result: every association still holds.

#### Final check round 1 (/gate-qa, three fresh read-only agents, answers verbatim)

```
qa-15.1: yes (T exists; RED item.md "T RED", GREEN "T GREEN"; spot run of T: 12 PASS plus GREEN, exit 0)
qa-15.2: yes (upstream-baseline.ps1:221 Restore-PublishedLocalCopies; lines 227-236 skip outside work tree / path differing from remote; T (e), (f) PASS)
qa-15.3: yes (upstream-baseline.ps1:240-252 blob compare, git checkout HEAD -- / Remove-Item, RESTORED:; T (a), (b) PASS)
qa-15.4: yes (upstream-baseline.ps1:244 LEFT: and continue, file unchanged; T (c) PASS)
qa-15.5: yes (T:80, T:82, T:93 status before/after)
qa-15.6: yes (T:84 (c), T:86 (d))
qa-15.7: yes (T:88 (e), T:90 (f))
qa-15.8: yes (synology-git-backend.ps1:2071 Invoke-PublishCore, 2076 $suaSha, 2079 finally, 2084 Restore-PublishedLocalCopies; T:107-112)
note: synology-git-backend.ps1:2083 skips the restore with a NOTE line when $suaSha is not a 40-hex sha; safe, but T does not test that branch.
qa-15.9: yes (Baseline 13 GREEN tests still GREEN plus T; item.md 135-170 vs 360-396)
qa-15.10: yes (spec-gate SUMMARY mismatches=21 new=0 stale=0, exit 1 = baseline; item.md 398-528)
qa-15.11: yes (header, describe and SKILL.md:4 all 2.23.0)
qa-15.12: yes (verify-skill-diff GREEN: 4 changed lines, version pair plus sync-upload-ahead bullet pair)
qa-15.13: yes (SKILL.md:52 holds Restore-PublishedLocalCopies, RESTORED:, LEFT:)
qa-15.14: yes (verify-readme GREEN: 2 changed lines, the version-sentence bullet with v2.23.0)
qa-15.15: yes (git diff --name-only 4ec203a HEAD: every path in the allowed list)
note: both verify scripts need a mandatory -Root argument; without it they exit 1 with a missing-parameter error. Criteria 12 to 14 do not name this argument.
note: the records were taken at e089223; HEAD differs only by item.md.
qa-16: yes (item.md:28-39 against the table at item.md:70-81; rows 5, 6, 8, 9 out of scope with a reason)
note: row 4 (the sentence naming SPEC.md and SKILL.md as core documents) points to criteria 12-15, which check only the SKILL/README diff and the change set; nothing makes the SPEC.md rule itself a checked condition. Judged a loose pointer, not a dropped sentence.
qa-17: yes (State Tracker b1 COMPLETE e089223; _audit.log:22 COMPLETE items=50 user_prompt_hash=764cddba; context-complete.record.json status COMPLETE, 50 GREEN)
note: the record's created_at (10:00:00Z) is later than the log's 08:23:00Z; not tied to any requirement.
qa-18: yes (only skill/synology-git-backend changed; C12-version, C09, C16, C15 OK; tests/self 29 run, same 15 RED as baseline, 13 baseline GREEN kept plus T; T rerun GREEN)
qa-19: yes (git diff --name-status 4ec203a HEAD: 12 paths, all in the criterion 15 list; main-script diff limited to header/version, v2.23.0 comment, $suaSha, the guarded call, NOTE fallback)
qa-20: yes (STATE.md:246 row in the pending table, link to items/<slug>/item.md exists, todo- prefix matches pending status)
GATE qa PASS
```

## State Tracker

- Current step: closed out (DONE); only the publish to the NAS remains
- Next step: publish to the NAS via the backend
- Blockers: none

| branch | status | commit |
|---|---|---|
| b1 sync-upload-ahead restores published local copies | COMPLETE | e089223 |

## Session Log

- 2026-10-22: Contract committed and reviewed (round 3 PASS, 5337461), baseline recorded (d82da35), branch b1 implemented (b5d6517, e089223): `Restore-PublishedLocalCopies`, call after the publish in `sync-upload-ahead`, version 2.23.0, test T, two verify scripts.
- 2026-10-22: machine COMPLETE record for branch b1 (copied from `~/.claude/executions/_audit.log`):

```
2026-10-22T08:23:00Z	exec-20261022-sgb-publish-clean-clone-b1	COMPLETE	items=50	user_prompt_hash=764cddba
```
- Next step: `check-gate-ready.ps1`, `/gate-qa`, closeout, publish.
- 2026-10-22: final check round 1 PASS recorded above; four `note` lines filed as todos (`todo-sgb-restore-nonhex-sha-branch-untested-20261022`, `todo-execute-item-verify-script-root-param-undocumented-20261022`, `todo-sgb-spec-core-doc-rule-not-checked-20261022`, `todo-execute-item-complete-record-created-at-order-20261022`) after `check-state-items-consistency.ps1 -FixOrphan` (output: four `FIXED:` lines, no other finding, exit 0).
- 2026-10-22: closeout: renamed to `done-`, STATE.md row moved from pending to completed (links to `archive/done-.../item.md`), item folder moved into `archive/`; `check-state-items-consistency.ps1` after: no ORPHANED/DANGLING/MISPLACED line, exit 0.
- Next step: publish to the NAS via the backend.
