---
status: todo
original_date: 2026-10-21
source: /project-run todo-sgb-spec-gate-regression-guard-20261021 (the new gate baseline guard's first real catch, on origin v2.20.0)
---

# v2.20.0 新增的 tests/read-ref.tests.ps1 沒有 `# Mode:` 與 `# SPEC-8.<n>` 標記，spec-gate 基準守門回報 NEW

## 觀察到的現象

2026-10-21 把 `check-sgb-spec.ps1 -BaselineFile tests/spec-gate/baseline-subjects.txt` 對 origin/master 的 v2.20.0（`read -Ref` 加入後）實跑：`NEW C13-test-markers read-ref.tests.ps1`，exit 3，`SUMMARY mismatches=21 new=1 stale=0`；其餘 21 個既有違規與基準完全一致（只有行號位移，subject 鍵不受影響）。`run-self-tests.ps1` 因此回報 `synology-git-backend-spec-gate-no-new` RED。原因：v2.20.0 新增的 `tests/read-ref.tests.ps1` 不含 SPEC AC15 要求的 `# Mode: Offline|Live` 與 `# SPEC-8.<n>` 標記，是 v2.20.0 帶進來的新違規（不是基準內的 20 個既有檔）。

## 機制缺口

無。這正是 `todo-sgb-spec-gate-regression-guard-20261021` 要補的機制：新增違規不再被併進既有計數，發布前就會被看見。本項只是把這個發現交給 v2.20.0 的作者去處理，不由守門項順手改別人的測試。

## 方向

在 `tests/read-ref.tests.ps1` 加 `# Mode: Live` 與適當的 `# SPEC-8.<n>`（它驗的是 baseline 與 NAS 主樹落後情境，最接近第 6 類），並依「基準檔只減不增」把該類別在 `baseline-subjects.txt` 變成已有標記測試而不再違規的行（`C13-categories 6`）刪掉；然後 gate 帶基準檔回 exit 1、`synology-git-backend-spec-gate-no-new` 回 GREEN。標記選哪一類由測試作者判斷。

## 追加（2026-10-21，/auto-project-run 第 5 輪）

- 對 v2.21.0（`37fcd4a`）重跑 gate 帶基準檔：仍是 `NEW C13-test-markers read-ref.tests.ps1`、exit 3，v2.21.0 沒有修也沒有新增 NEW。v2.21.0 是在 gate exit 3 狀態下發布的，見 [[todo-sgb-spec-gate-regression-guard-20261021]] 本日追加：本項不修，守門會一直處於「已紅」狀態，下一筆新違規不會改變任何結果。這是本項優先的理由。
- 本項在 STATE.md 無索引列（ORPHANED，regression-guard 原定收尾時補）；已記於 [[todo-item-created-without-state-row-20261021]]。

## Contract

來源：2026-10-21 `/project-run` 派工原文（逐字見對照表）＋本 item 前文＋核心文件 `../../Synology-git-backend-SPEC.md` 第 8 節、`skill/synology-git-backend/SKILL.md` 的「SPEC gate (/sgb-spec-gate)」段。範圍判定：既有專案 `synology-agent-script-maintain`，one-shot；Tier 1（共用治理資產 `skill/synology-git-backend`，只動一個測試檔與基準檔）。起點 commit：`37fcd4a`（本機 clone HEAD，等於 origin v2.21.0；工作樹有他 session 的 WIP，本項只動、只 commit 自己的檔案）。item 舊描述只提類別 6 與 `C13-categories 6`；以 SPEC 第 8 節與 gate 規則為準：類別依測試實際驗的行為判斷，基準檔刪除的行等於「標記加上後 gate 不再報的 SUBJECT」。

**要處理的機制**：gate 帶基準檔就是「只減不增」的棘輪，v2.20.0 帶進的 NEW 讓它恆紅、失去訊號。本項不新增任何機制或規則，只讓既有棘輪回到有訊號的狀態（criteria 4、5），並記錄 NEW 是怎麼進來的（criterion 10）。

**目標與產出**：(1) `skill/synology-git-backend/tests/read-ref.tests.ps1` 帶上 SPEC 第 8 節標記；(2) `tests/spec-gate/baseline-subjects.txt` 只少掉因此不再發生的行；(3) 本 item 內的 Baseline、RED／GREEN 證據、Session Log；(4) `STATE.md` 有本項的索引列。

**驗收標準（Acceptance Criteria）**：

1. 【標記】`tests/read-ref.tests.ps1` 含行首的 `# Mode: Live`、`# SPEC-8.1`、`# SPEC-8.6` 三行（gate 的正規式 `^#\s*Mode:\s*(Offline|Live)`、`^#\s*SPEC-8\.([1-8])` 能匹配）。判斷題：類別與模式依該檔實際行為，yes 條件＝看 `tests/read-ref.tests.ps1` 本體，(a) 它經 `ssh` 在 NAS 的 `/tmp` 建拋棄式 repo 實跑（故 Live）；(b) 步驟 RR1、RR2 驗「主工作樹落後且 peer 有 dirty 檔使 merge-ff 被拒、過期 baseline 的寫入被拒」（SPEC 第 8 節第 6 類：baseline 過期、併發）；(c) 步驟 RR3、RR4 驗「指定 ref 讀取與 scoped 寫入時，主工作樹 HEAD 與 dirty 檔狀態不變」（第 1 類：正常 scoped publish 與範圍外 dirty files）；三者各有對應步驟＝yes。證據：該檔 RR1 到 RR4 區段與 gate 輸出無 `C13-test-markers read-ref.tests.ps1`。
2. 【只加註解】`git diff <起點 commit> -- skill/synology-git-backend/tests/read-ref.tests.ps1` 無任何被刪除的行，且每個新增行都以 `#` 開頭（只加標記、測試行為不變）。證據：diff 輸出，記於本 item。
3. 【基準檔只減不增】`git diff <起點 commit> -- skill/synology-git-backend/tests/spec-gate/baseline-subjects.txt` 無任何新增行，被刪除的行恰為 `C13-categories 1` 與 `C13-categories 6` 兩行。證據：diff 輸出，記於本 item。
4. 【守門回到有訊號】`check-sgb-spec.ps1 -SpecPath <SPEC> -BaselineFile tests/spec-gate/baseline-subjects.txt` 對含本項改動的樹：exit 1，輸出不含任何 `NEW` 或 `STALE` 行，且彙總行含 `new=0 stale=0`（`mismatches` 的值不設驗收值，只以 gate 實跑輸出為準）。證據：本 item `## RED-GREEN 證據` 標題下的完整 gate 輸出與 exit code。
5. 【強制路徑 GREEN】`run-self-tests.ps1 -AssetPath skill/synology-git-backend` 的逐測試輸出中，`synology-git-backend-spec-gate-no-new` 為 `GREEN`；`## Baseline` 記錄中 GREEN 的測試全部仍 GREEN；本次的 RED 名稱集合是 `## Baseline` RED 名稱集合的子集（無本項新造成的 RED）。證據：`## Baseline` 與 `## RED-GREEN 證據` 的逐行 `GREEN|RED <test>` 輸出。
6. 【規格文件不被改動】`synology-git-backend` 的 `SKILL.md`、`README.md` 與 `Synology-git-backend-SPEC.md` 本項零變更（`git diff <起點 commit> -- skill/synology-git-backend/SKILL.md skill/synology-git-backend/README.md project/synology-agent-script-maintain/Synology-git-backend-SPEC.md` 為空）。證據：該 diff 輸出，記於本 item。
7. 【不碰的範圍】本項各 commit 的檔案清單（`git show --name-only <hash>`）只含：`skill/synology-git-backend/tests/read-ref.tests.ps1`、`skill/synology-git-backend/tests/spec-gate/baseline-subjects.txt`、本專案 `items/` 下本項（含資料夾轉換）、`STATE.md`、`archive/`，以及依 project-run 第 6 節為範圍外需求另開的 todo item 檔（本項只有 `items/todo-sgb-verify-published-shquote-closure-20261021.md`）；不含 `synology-git-backend.ps1`、`hooks/`、`tests/spec-gate/check-sgb-spec.ps1`、`SPEC.md`、其他 skill 目錄與三個他 repo；他 session 的 WIP 不入 commit。證據：各 commit 的 `git show --name-only` 輸出，hash 記於 Session Log。
8. 【索引列】`STATE.md` 有本項的索引列，`check-state-items-consistency.ps1 -ProjectPath <專案根>` 的輸出中沒有名指本項的 `ORPHANED`／`DANGLING` 行（他 session 既有的行不算，已記於 `## Baseline`）。證據：該腳本輸出，記於本 item。
9. 【處理原則】本項沒有繞過任何既有規則（沒有以強制旗標或另一條通道取代正規發布），發布只經 `synology-git-backend`，且全程不請使用者允許任何違規、不問使用者。yes 條件：Session Log 沒有任何一筆顯示上述任一點被違反，且發布紀錄各附所用指令。
10. 【機制紀錄】Session Log 有一筆標題含「機制」的條目，寫明：本 NEW 如何進來（v2.20.0 帶進 `read-ref.tests.ps1`、v2.21.0 在 gate exit 3 下發布）、既有棘輪為什麼沒擋住（只在 `run-self-tests.ps1` 強制，不阻擋發布），並指向已追蹤此缺口的 [[todo-sgb-spec-gate-regression-guard-20261021]] 的 2026-10-21 第 5 輪追加，或給出新立 item 的連結（二擇一，各有連結＝yes）；不在本項新增規則。
11. 【總檢查】`check-contract-ready.ps1`、`check-references.ps1`、`check-gate-ready.ps1`（exit 0）與 `check-state-items-consistency.ps1` 的輸出記於 item；新開、未參與的 agent 經 `[[gate]]` 逐條驗證本 Contract 全部標準並附 evidence。證據：`## 總檢查前的記錄` 與 Session Log 的總檢查條目。

**收尾後驗證（不列入總檢查）**：發布後 `verify-published` 確認本項 commit 在 NAS 並與 upstream 一致；`done-` 改名、`STATE.md` 列移到已完成、封存；發布後對 NAS 副本（先 `git fetch` 的 origin/master 樹）重跑 gate 帶基準檔（exit 1、無 NEW／STALE）並把結果附記進 item。

**使用者原文對照表**：

| # | verbatim sentence | pointer |
|---|---|---|
| R1 | /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-read-ref-test-spec-markers-20261021.md | 1 to 11 |
| R2 | 處理這一項：讓 /home/jenkins/agent-space-rumi/skill/synology-git-backend/tests/read-ref.tests.ps1 符合 SPEC §8 測試標記要求（`# Mode:` 與 `# SPEC-8.<n>`，類別依它實際驗的行為判斷） | 1, 2 |
| R3 | 依「基準檔只減不增」只刪除因此不再發生的 `tests/spec-gate/baseline-subjects.txt` 行 | 3 |
| R4 | 使 `check-sgb-spec.ps1 -BaselineFile tests/spec-gate/baseline-subjects.txt` 對最新 backend（v2.21.0 或之後）回到 new=0、stale=0（exit 1），`run-self-tests.ps1` 的 `synology-git-backend-spec-gate-no-new` 轉 GREEN | 4, 5 |
| R5 | 本項在 STATE.md 沒有索引列（ORPHANED），收尾時補列 | 8 |
| R6 | 核心運作文件：/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/Synology-git-backend-SPEC.md 與 /home/jenkins/agent-space-rumi/skill/synology-git-backend/SKILL.md 的「SPEC gate (/sgb-spec-gate)」段，item 舊描述與它衝突時以它為準 | 1, 3, 6 |
| R7 | 選這項的原因：v2.21.0 在 gate exit 3 的狀態下發布，守門目前恆紅、下一筆新違規不會改變任何狀態（見 /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-spec-gate-regression-guard-20261021/item.md 2026-10-21 第 5 輪追加）；本項修完守門才重新有訊號，也解鎖 regression-guard 項的收尾；範圍只有一個測試檔加基準檔一行，驗證方式明確（gate exit code 與 self-test 結果） | 4, 5, 7, 10; regression-guard 項的收尾本身 out of scope（另一個 item 自己的 run，不在本項） |
| R8 | 記得我們的處理原則 | 9 |
| R9 | 而且我們要處理機制而不是直接處理問題 | 4, 5, 10 |
| R10 | project-run 預期就是 agent 可以互相協助補足各自盲點 | 11 |
| R11 | 不需要使用者介入可以產出符合要求的成果 | 9 |
| R12 | 不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩 | 4, 5, 6（驗證用 gate 與強制路徑 self-test 兩個既有判定，不另加檢查） |

## Baseline

起點 commit `37fcd4a32ed97110c4c6e79d13c3cf0f132362b5`（origin/master，本項改動前）。基準於 Contract 審查通過後、第一個 branch 之前實跑一次，逐行輸出存於本資料夾 `selftest-baseline-run.txt`。

`- `run-self-tests.ps1 -AssetPath skill/synology-git-backend`（\`selftest-baseline-run.txt\`）：`SELF-TESTS: run=24 green=8 red=16`。GREEN 8 項：merge-ff-v2190、new-invoke-publishcore-staged-fix、new-local-path-normalizer-v2132、new-publish-staged-deletion-v2130、new-remote-root-normalizer-v2131、read-ref-v2200、upstream-baseline-behavior、upstream-baseline-static。
- 基準 RED 16 項：`synology-git-backend-spec-gate-no-new`（`exit code 1: NEW C13-test-markers read-ref.tests.ps1`，**本項 Contract 要修的紅**）加另外 15 項（`check-remote-sync-paths-and-eol`、`run-regression-pull-autostash`（timeout 120s）、`synology-git-backend-bullet-2`、`-call-convention-v2171`、`-new-coauthoredby-fallback-removed`、`-new-companion-connection-defaults`、`-new-companion-contract-plan-pointer`、`-new-companion-no-modify-main`、`-new-companion-stat-truncation-trap`、`-new-companion-two-interfaces`、`-new-identity-defaults-v2160`、`-new-native-publish-verify-recommend`、`-new-section-summary`、`-pull-autostash-v2170`、`-rebase-continue-v2180`），原因都是 `run-self-tests.ps1` 判定 source 含網路字串（asset 名稱 `synology-git-backend`、`git pull`、`ssh`）。這 15 項早已立項追蹤：[todo-sgb-selftest-baseline-red-20261021](../todo-sgb-selftest-baseline-red-20261021.md)，本項不修、不重複立項（project-run 第 6 節範圍外需求）。
- `check-state-items-consistency.ps1 -ProjectPath <專案根>`（本項索引列補上之前）：本項為 `ORPHANED`（Contract 已載明，收尾補列），另有他 session 既有的 5 個 `ORPHANED`：`todo-local-queue-no-output-fetch-20261021`、`todo-prl-lint-reject-nonascii-task-when-ascii-product-20261021`、`todo-publish-paths-dirty-tree-fallback-20261021`、`todo-sgb-stale-rebase-merge-autostash-recover-20261021`、`todo-sgb-sync-upload-ahead-auto-read-baseline-20261021`；它們是他 session 進行中的工作，本項不處理、不 commit（與本項無關，沿用 project-run 第 9 節「既有 finding 另立項」：它們各自已有 item 檔，補索引列屬各自擁有者）。
- gate 基準（第一次，未加標記的樹）：`NEW C13-test-markers read-ref.tests.ps1`，exit 3（即 Contract 觀察到的紅）。

## RED-GREEN 證據

本項的 RED 是基準的 `synology-git-backend-spec-gate-no-new` RED 與 gate exit 3（同一個條件，改動前）。逐步結果：

1. 只加標記後、基準檔未動：gate 報 `STALE C13-categories 1`、`STALE C13-categories 6`，exit 4（預測並實證：標記讓這兩個類別不再缺漏）。
2. 再從基準檔刪除這兩行（沒有新增任何行）：gate exit 1，`SUMMARY mismatches=21 new=0 stale=0`（完整輸出見 `gate-after-run.txt`，逐行附於下）。
3. `run-self-tests.ps1` 改動後（`selftest-after-run.txt`）：`SELF-TESTS: run=24 green=9 red=15`，`GREEN synology-git-backend-spec-gate-no-new.ps1`；基準 GREEN 的 8 項仍 GREEN；RED 15 項全在基準 RED 集合內（無本項新造成的 RED）。

### gate 完整輸出（含基準檔，改動後）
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
MISMATCH AC5 C05-stash-advice git stash push/pop/apply text in code (lines 1232,1400)
SUBJECT C05-stash-advice (a) SSH stash them first: ssh ... 'cd $RemoteRoot && git stash push -u -- <noise-paths>'
SUBJECT C05-stash-advice Write-Output "WARNING: autostash could not re-apply cleanly after the rebase -- another session's uncommitted changes are kept in the newest 'git stash' entry on the NAS (and may carry conflict markers). The rebase and the commit are fine; resolve with 'git stash pop' there. The push below still runs."
MISMATCH AC5 C05-autostash command lines that run pull --rebase --autostash (lines 1392,1396,2454)
SUBJECT C05-autostash Invoke-SSH -RemoteCmd "cd $RemoteRoot && git pull --rebase --autostash origin $pq" -Desc 'pull --rebase'
SUBJECT C05-autostash Invoke-SSH -RemoteCmd "cd $RemoteRoot && git pull --rebase --autostash origin" -Desc 'pull --rebase'
SUBJECT C05-autostash if ((Invoke-RcRaw "cd '$RemoteRoot' && git pull --rebase --autostash $UpstreamRemote $BranchName") -ne 0) {
MISMATCH AC6 C05-add-all unscoped git add -A fallback command (lines 1317)
SUBJECT C05-add-all Invoke-SSH -RemoteCmd "cd $RemoteRoot && git add -A" -Desc 'git add -A' | Out-Null
MISMATCH AC8 C05-ssh-loglevel & ssh without -o LogLevel=ERROR (lines 1461)
SUBJECT C05-ssh-loglevel & ssh -p $Port -i $SshKeyPath "${SshUser}@${RemoteHost}" "rm -f $tmpRemote $tmpRemote.paths" 2>$null | Out-Null
MISMATCH AC7 C06-silent-probe Invoke-SSH-Silent returns an empty string on ssh failure (failure is indistinguishable from "absent")
SUBJECT C06-silent-probe Invoke-SSH-Silent
MISMATCH AC9 C07-verify-published verify-published does not use merge-base --is-ancestor (compares HEADs for equality)
SUBJECT C07-verify-published verify-published
MISMATCH AC10 C08-nas-rev-sync nas-rev-sync runs git fetch (updates FETCH_HEAD / remote-tracking refs) although documented read-only
SUBJECT C08-nas-rev-sync nas-rev-sync
MISMATCH AC11 C09-action-count header says 17 Actions, ValidateSet has 26
SUBJECT C09-action-count header
MISMATCH AC11 C09-dead-claude-skills code branches on the claude-skills repo path, which no longer exists (lines 673,1069)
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
INFO C10-force-mention SKILL.md:98 (judge under sgb-5)
INFO C10-force-mention SKILL.md:100 (judge under sgb-5)
INFO C10-force-mention README.md:8 (judge under sgb-5)
INFO C10-force-mention README.md:10 (judge under sgb-5)
INFO C10-force-mention README.md:15 (judge under sgb-5)
MISMATCH AC13 C11-parallel-engine native-publish-verify.ps1 still sits in the skill directory (parallel publish engine, SPEC section 2.1)
SUBJECT C11-parallel-engine native-publish-verify.ps1
MISMATCH AC13 C11-parallel-engine-doc README/SKILL still reference native-publish-verify
SUBJECT C11-parallel-engine-doc docs
OK C12-version header, describe and SKILL all 2.21.0
INFO C12-base-version no -BaseRef given; version-bump rule skipped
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
MISMATCH AC15 C13-categories SPEC section 8 categories with no marked test: 2,3,4,5,7,8
SUBJECT C13-categories 2
SUBJECT C13-categories 3
SUBJECT C13-categories 4
SUBJECT C13-categories 5
SUBJECT C13-categories 7
SUBJECT C13-categories 8
MISMATCH AC15 C13-hardcoded-path tests hard-code a C:\Users\<name> path: check-remote-sync.tests.ps1, local-path-normalizer.tests.ps1, nas-sync-actions.tests.ps1
SUBJECT C13-hardcoded-path check-remote-sync.tests.ps1
SUBJECT C13-hardcoded-path local-path-normalizer.tests.ps1
SUBJECT C13-hardcoded-path nas-sync-actions.tests.ps1
MISMATCH AC15 C13-offline-runner no offline-only test runner (tests\**\run-offline*.ps1)
SUBJECT C13-offline-runner run-offline
INFO C13-live-test read-ref.tests.ps1 is Live (not executed by the gate)
MISMATCH AC-NONE C14-sidecar-under-force baseline sidecar (.basehash) is written only when -not $Force (lines 1660,1732,1998,2358); SPEC section 4/8 cat.6 baseline rule; no main-item AC covers it -> amend the main Contract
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
gate exit 1
GREEN w2
```

### run-self-tests 逐行輸出（改動後）
```
RED check-remote-sync-paths-and-eol.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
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
GREEN upstream-baseline-behavior.ps1
GREEN upstream-baseline-static.ps1
SELF-TESTS: run=24 green=9 red=15
```

### 目標 diff（Target diff：本項改動的全部檔案）
```diff
diff --git a/skill/synology-git-backend/tests/read-ref.tests.ps1 b/skill/synology-git-backend/tests/read-ref.tests.ps1
index 455f4b3..7438c90 100644
--- a/skill/synology-git-backend/tests/read-ref.tests.ps1
+++ b/skill/synology-git-backend/tests/read-ref.tests.ps1
@@ -8,6 +8,9 @@
 #   RR3  read -Ref origin/master gives origin bytes + sha256 baseline; main tree HEAD and status unchanged
 #   RR4  modified file from RR3 is written by sync-upload-ahead -TempWorktree; origin holds it; main tree unchanged
 #   RR5  fail closed: unknown ref, illegal characters, path missing in ref, no -LocalFile -> non-zero, no .basehash
+# Mode: Live
+# SPEC-8.6  RR1, RR2: stale baseline / concurrent peer change (merge-ff refused, baseline against a lagging main tree refused)
+# SPEC-8.1  RR3, RR4: scoped read and scoped write with the main tree HEAD and dirty files left untouched
 # ASCII only. Exit: 0 pass, 1 fail
 $ErrorActionPreference = 'Stop'
 $scriptPath = Join-Path (Split-Path -Parent $PSScriptRoot) 'synology-git-backend.ps1'
diff --git a/skill/synology-git-backend/tests/spec-gate/baseline-subjects.txt b/skill/synology-git-backend/tests/spec-gate/baseline-subjects.txt
index 0fa4641..c2c2cf2 100644
--- a/skill/synology-git-backend/tests/spec-gate/baseline-subjects.txt
+++ b/skill/synology-git-backend/tests/spec-gate/baseline-subjects.txt
@@ -60,12 +60,10 @@ C13-test-markers publish-temp-worktree.tests.ps1
 C13-test-markers rebase-continue.tests.ps1
 C13-test-markers remote-root-normalizer.tests.ps1
 C13-test-markers remove-prune-and-write-verify.tests.ps1
-C13-categories 1
 C13-categories 2
 C13-categories 3
 C13-categories 4
 C13-categories 5
-C13-categories 6
 C13-categories 7
 C13-categories 8
 C13-hardcoded-path check-remote-sync.tests.ps1
```

規格文件零變更：`git diff 37fcd4a -- skill/synology-git-backend/SKILL.md skill/synology-git-backend/README.md project/synology-agent-script-maintain/Synology-git-backend-SPEC.md` 輸出為空（`check-b1.ps1 -Item w3` 實跑 GREEN）。

## 總檢查前的記錄

### check-contract-ready.ps1
```
GREEN: Contract is ready (11 acceptance criteria, 12 correspondence rows)
EXIT=0
```

### check-references.ps1（範圍關聯檢查）

指令：`powershell -NoProfile -File skills/project-run/script/check-references.ps1 -RepoRoot C:\Users\rumilu\.claude\agent-space-rumi -Paths skill/synology-git-backend/tests/read-ref.tests.ps1,skill/synology-git-backend/tests/spec-gate/baseline-subjects.txt`

輸出（每行截前 240 字元）：
```
commands/sgb-spec-gate.md:    Baseline mode: add `-BaselineFile "<skill-root>\tests\spec-gate\baseline-subjects.txt"`. The script then prints `NEW <check-id> <subject>` for a violation the baseline does not list and `STALE <check-id> <subje
skill/synology-git-backend/README.md: - v2.20.0 新增 `read -Ref`：NAS 主工作樹落後上游、又因 peer 未提交的追蹤檔讓 `merge-ff` 被拒時，`-Action read -Ref <ref> -RemotePath <p> -LocalFile <f>`（例如 `-Ref origin/m
skill/synology-git-backend/README.md: - SPEC gate 的回歸防線：`tests/spec-gate/check-sgb-spec.ps1 -BaselineFile tests/spec-gate/baseline-subjects.txt` 把違規逐項（SUBJECT 內容鍵）與已提交的基準比對，新增違規為
skill/synology-git-backend/SKILL.md: - **`read -Ref` (v2.20.0, NEW)** -- `-Action read -Ref <ref> -RemotePath <p> -LocalFile <f>` returns `<p>` as committed at `<ref>` (for example `origin/master`; the upstream is fetched first when `<ref>`
skill/synology-git-backend/SKILL.md: Baseline mode. The backend still carries known violations, so the script has `-BaselineFile <subjects.txt>` (committed as `tests/spec-gate/baseline-subjects.txt`). Every MISMATCH line is followed by `SUB
skill/synology-git-backend/SKILL.md: Rule: before any change to `synology-git-backend.ps1` is published, run the script with the baseline file; the run must show neither NEW nor STALE. When a change fixes a baselined violation, remove its l
EXIT=0
```

逐一重讀每個被報的檔案現文，語意是否仍成立：
- `commands/sgb-spec-gate.md` 的 Baseline mode 說明：講 `-BaselineFile` 的用法與 NEW／STALE 意義，本項沒有改動它們，仍成立。
- `skill/synology-git-backend/SKILL.md` 的 `read -Ref (v2.20.0)` 條目與 Baseline mode／Rule 段：前者描述功能，本項只給它的測試加註解，行為不變；後者的規則（發布前跑帶基準的 gate、不得有 NEW 或 STALE、修掉基準違規就刪對應行）正是本項照做的內容，改動後 gate 無 NEW／STALE，仍成立。
- `skill/synology-git-backend/README.md` 的 v2.20.0 `read -Ref` 條目與「SPEC gate 回歸防線」條目：同上，仍成立。
- 結論：不需修改任何關聯檔。

### check-state-items-consistency.ps1（補索引列之後）
```
ORPHANED: items/todo-local-queue-no-output-fetch-20261021.md
ORPHANED: items/todo-prl-lint-reject-nonascii-task-when-ascii-product-20261021.md
ORPHANED: items/todo-publish-paths-dirty-tree-fallback-20261021.md
ORPHANED: items/todo-sgb-stale-rebase-merge-autostash-recover-20261021.md
ORPHANED: items/todo-sgb-sync-upload-ahead-auto-read-baseline-20261021.md
EXIT=1
```

本項已不在 `ORPHANED` 之列；其餘 5 個是他 session 既有的 finding（已記於 `## Baseline`），本項不處理。

## 最終變更集的記錄（總檢查用，BaseRef `3d1083e`）

BaseRef 取資料夾轉換 commit `3d1083e`，不用最初的 `37fcd4a`：`37fcd4a..HEAD` 的變更集含被轉換刪掉的平面檔 `items/todo-sgb-read-ref-test-spec-markers-20261021.md`，而 `check-references.ps1` 對磁碟上不存在的 `-Paths` 項會 fail closed（已實測），inv-4 又要求記錄的 `-Paths` 涵蓋每個變更路徑，兩者無法同時滿足。該平面檔是轉換的產物，不是被改的目標；另以 `grep -rn "todo-sgb-read-ref-test-spec-markers-20261021.md" --include=*.md` 查全 repo，引用它的只有他 session 的 item 文字（`todo-item-created-without-state-row-20261021.md`、`todo-sgb-spec-gate-regression-guard-20261021/item.md`），沒有 SKILL／README／commands 引用。

### check-references.ps1（最終變更集）

指令：`powershell -NoProfile -File skills/project-run/script/check-references.ps1 -RepoRoot C:\Users\rumilu\.claude\agent-space-rumi -Paths project/synology-agent-script-maintain/STATE.md,project/synology-agent-script-maintain/items/todo-sgb-read-ref-test-spec-markers-20261021,project/synology-agent-script-maintain/items/todo-sgb-verify-published-shquote-closure-20261021.md,skill/synology-git-backend/tests/read-ref.tests.ps1,skill/synology-git-backend/tests/spec-gate/baseline-subjects.txt`

輸出（每行截前 240 字元）：
```
commands/auto-project-run.md:   - **結果來源**（例如 `/home/jenkins/SynoCam/CIENVS/logs/latest`，或「把問題記錄到 <專案> 裡面 items」）→ 步驟 1 之前先讀該來源，把發現的問題逐條記成 `items/todo-<slug>.md`（已有對應 item 的就補進該 item，不重複開），`STATE.md` 加列。
commands/auto-project-run.md: 1. `STATE.md`／`README.md` 明示的核心參照文件（例如 `AGENT-ENVIRONMENT-ARCHITECTURE.md`）。
commands/auto-project-run.md: 讀 `STATE.md` 與 `items/` 底下每一項（含資料夾形式的 `items/<prefix>-<slug>/item.md`）。逐項對照核心文件與 repo／環境的實際狀態，判定為以下其一：
commands/auto-project-run.md: 2. `STATE.md` 對應列移到已完成表，摘要欄補一句結案依據（日期＋證據，例如 commit、檔案路徑、實測結果）。
commands/auto-project-run.md: - 還沒有 → 新增 `items/todo-<slug>.md`，寫明：觀察到的現象（列出涵蓋的症狀 item）、推測的機制缺口、讓問題不再出現的方向。`STATE.md` 加一列。
commands/close-check-rumi.md: 依序執行下列七步。**本 command 只描述流程順序與參數覆蓋，不展開方法細節**——各步驟的方法一律以其委派對象為準。步驟 1 全程只讀；步驟 2 主動把三層拉到完全同步，非只讀；步驟 3、4 在 verify 判定非 `OK`（含 `DIRTY`）時，會接著執行對應的 install 動作把狀態拉齊，並非只讀；步驟 5 無條件執行,將本次執行中遇到的能力外事項記錄成待辦；步驟 5 另會先重驗既有待辦、自行封存
commands/close-check-rumi.md: 執行過程中若遇到 agent 沒有能力直接處理的事情（例如：被 hook/自動模式權限分類器擋下、需要人工判斷才能定案的合併衝突或治理資產版本落差、其他 session 併發中尚未完成的工作等），依現象分類，逐項寫成三段式（現象／為什麼 agent 不能直接處理／建議下一步）記錄到 `agent-space-rumi/project/close-check-rumi` 的待辦事項（新 item 檔名為 `items/
commands/close-check-rumi.md: 2. 現象已不成立且屬事實類（不涉及需要使用者價值裁示的取捨）→ 自行 `rename-then-archive`（`git mv` 到 `archive/`），並只修改該 item 自己在 `STATE.md` 的索引列為已解決（連結改指向 `archive/` 下的新路徑）、註明驗證依據與日期（`-FixOrphan` 只補列、不改既有列，故此列由本規則手動改）。封存與其 `STATE.md` 變更在同一個 `-
commands/close-check-rumi.md: 5. 自行封存的 item 於步驟 7 回報時，以其 `STATE.md` 已解決列逐項列出作為佐證。
commands/close-check-rumi.md: 本步驟執行完畢前，固定對本專案 `STATE.md` 與 `items/`／`archive/` 目錄做一次機械化一致性核對與補列：
commands/close-check-rumi.md: 回報不得以「待使用者裁示」「待使用者決定」等需要使用者即時回覆才能續行的語氣收尾——本 command 執行完使用者即關閉視窗、不會回覆，任何留待回覆的措辭都會造成資訊遺失。開始彙整本步驟的報告前，先確認本次執行所有需要日後人工判斷的事實都已依步驟 5 落地到檔案（三段式待辦，或對應專案的 `STATE.md`／`items`）；報告只能引用這些已落地檔案的路徑作為佐證，不能把尚未落地的事實直接當作回報內容本身。
commands/offload-plan.md: 2. 對每個要讀的東西量大小，用 bytes 或檔案數。這是排優先順序的依據，數字寫進 item 的「現象」。例如 items 目錄 108 KB、STATE.md 204 KB，合計約 8 萬 token。
commands/offload-plan.md: 4. 讀 token-saving 的 `STATE.md` 與 `items/`。已有同一目標的 item 時，補進該 item（文末追加並標日期），不重複開。
commands/offload-plan.md: `STATE.md` 待辦表每個 item 加一列，`USER-PROMPT.md` 加使用者這次的原話。
commands/sgb-spec-gate.md:    Baseline mode: add `-BaselineFile "<skill-root>\tests\spec-gate\baseline-subjects.txt"`. The script then prints `NEW <check-id> <subject>` for a violation the baseline does not list and `STALE <check-id> <subje
project/close-check-rumi/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/close-check-rumi/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/space-install/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/space-install/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
skill/auto-project-run/README.md: - 提供 `script/archive_item.py`：把 Index+items 專案裡一個已完成的 item 封存，並同步 STATE.md 的索引與連結。
skill/auto-project-run/README.md: - 一次呼叫完成四件事：STATE.md 待辦列移除、已完成索引加一列、item 搬到 `archive/`（`todo-` 改 `done-`）、全專案內指向舊路徑的連結改寫。
skill/auto-project-run/README.md: - 找不到 item、封存目標已存在、STATE.md 沒有指向該 item 的列，三種情況都以非 0 結束，且 STATE.md 與 items 不被改動。
skill/auto-project-run/SKILL.md: description: Scripts that take over the purely mechanical steps of /auto-project-run. Currently ships archive_item.py, which archives a finished item of an Index+items project (STATE.md rows, move to archive
skill/auto-project-run/SKILL.md: Deterministic helpers so the agent does not hand-edit STATE.md and move item files itself.
skill/auto-project-run/SKILL.md: - `<project-root>` holds `STATE.md`, `items/` and `archive/`.
skill/auto-project-run/SKILL.md: Effects, in order: remove the pending-table row that links to the item, append a completed-index row dated today, write STATE.md, move the item to `archive/done-<slug>` (renaming `todo-` to `done-`), then re
skill/auto-project-run/SKILL.md: Exit codes: 0 done; 1 no STATE.md row links to the item (nothing changed); 2 bad arguments. A missing item or an existing archive target raises `ValueError` before anything is written.
skill/close-check-rumi-scan/README.md: - 腳本不封存、不改 STATE.md、不寫任何檔案；封存仍由 `/close-check-rumi` 依自己的規則處理。
skill/permission-lifecycle/README.md: - 稽核提示與 wildcard 建議統一請 Claude 覆寫更新 `permission-lifecycle-audit` project 的 `STATE.md`（v1.9.0 起，不再累積 TODO 條目）。
skill/permission-lifecycle/SKILL.md: `hook-session-start.ps1` records one entry per day of the user-wide `~/.claude/settings.json` allow list into `rule-log.jsonl` (the count comes from the shared `Get-PLRuleCount` in `lib-analysis.ps1`, th
skill/permission-lifecycle/SKILL.md: Whichever signal fires, a reminder is injected: **please have Claude update the `permission-lifecycle-audit` project's `STATE.md`** (an overwrite-in-place record of the current audit state, not accumulat
skill/permission-lifecycle/SKILL.md: | **Full logic** | 1) dot-source `lib-analysis.ps1` to get `$PL_RULE_GROWTH_THRESHOLD` (v1.4.1 = 30). 2) Compute `currentCount` with `Get-PLRuleCount` (user-wide `~/.claude/settings.json` `permissions.al
skill/permission-lifecycle/SKILL.md: | **Purpose** | Detect two signals, and inject a reminder asking Claude to update the `permission-lifecycle-audit` project's `STATE.md` (**not** allow-once counting, see below) |
skill/permission-lifecycle/SKILL.md: | **I/O contract** | Input: UserPromptSubmit's stdin (not parsed by this hook). Output to stdout (gets injected into Claude's context):<br>`[permission-lifecycle] Detected rule-hygiene issues. Please upd
skill/synology-git-backend/README.md:   match any files` 中止整個 publish（2026-10-02 close-check-rumi STATE.md 發布時實際踩到，當下
skill/synology-git-backend/README.md: - v2.20.0 新增 `read -Ref`：NAS 主工作樹落後上游、又因 peer 未提交的追蹤檔讓 `merge-ff` 被拒時，`-Action read -Ref <ref> -RemotePath <p> -LocalFile <f>`（例如 `-Ref origin/master`；ref 以上游名開頭時先 fetch）取回該 ref 已 commit 的內容並登記該內容的 sha2
skill/synology-git-backend/README.md: - SPEC gate 的回歸防線：`tests/spec-gate/check-sgb-spec.ps1 -BaselineFile tests/spec-gate/baseline-subjects.txt` 把違規逐項（SUBJECT 內容鍵）與已提交的基準比對，新增違規為 `NEW`（exit 3）、基準已不再出現的為 `STALE`（exit 4）；基準檔只減不增，由 `tests/self
skill/synology-git-backend/SKILL.md: - **`read -Ref` (v2.20.0, NEW)** -- `-Action read -Ref <ref> -RemotePath <p> -LocalFile <f>` returns `<p>` as committed at `<ref>` (for example `origin/master`; the upstream is fetched first when `<ref>`
skill/synology-git-backend/SKILL.md: Baseline mode. The backend still carries known violations, so the script has `-BaselineFile <subjects.txt>` (committed as `tests/spec-gate/baseline-subjects.txt`). Every MISMATCH line is followed by `SUB
skill/synology-git-backend/SKILL.md: Rule: before any change to `synology-git-backend.ps1` is published, run the script with the baseline file; the run must show neither NEW nor STALE. When a change fixes a baselined violation, remove its l
EXIT=0
```

逐一重讀被報檔案的現文：
- `STATE.md` 命中的檔案（`commands/auto-project-run.md`、`commands/close-check-rumi.md`、`commands/offload-plan.md`、各 `items/README.md`、`project/synology-agent-script-maintain/README.md`、`skill/auto-project-run/README.md`、`skill/close-check-rumi-scan/README.md`、`skill/permission-lifecycle/README.md`、`skill/synology-git-backend/README.md` 的 2026-10-02 條目）都只是泛指「STATE.md 是索引、新增 item 加一列、封存時搬列」的流程描述；本次只在待辦表加兩列（本項與 verify-published 缺口項）、沒有改任何欄位定義或流程，語意仍成立。
- `skill/synology-git-backend/SKILL.md` 與 `README.md` 的 `read -Ref (v2.20.0)`、Baseline mode、Rule、SPEC gate 回歸防線條目：描述功能與規則，本項只給測試加註解、基準檔刪兩行，規則（發布前跑帶基準的 gate、不得有 NEW 或 STALE、修掉基準違規時刪對應行）正是本項所履行的，仍成立。
- `commands/sgb-spec-gate.md` 的 Baseline mode：用法與 NEW／STALE 意義未動，仍成立。
- 結論：不需修改任何關聯檔。

### run-self-tests.ps1（最終，發布後）

指令：`powershell -NoProfile -File skills/execute-item/script/run-self-tests.ps1 -AssetPath skill/synology-git-backend`

輸出（每行截前 220 字元）：
```
RED check-remote-sync-paths-and-eol.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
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
GREEN upstream-baseline-behavior.ps1
GREEN upstream-baseline-static.ps1
SELF-TESTS: run=24 green=9 red=15
```

與 `## Baseline` 比對：GREEN 集合是 baseline 的 GREEN 加 `synology-git-backend-spec-gate-no-new.ps1`；RED 集合是 baseline RED 的子集，沒有新增 RED。

## State Tracker

- 目前步驟：DONE（待最後發布與發布後 gate 重跑）
- branch 表：

| branch | 狀態 | commit | COMPLETE 記錄 |
|---|---|---|---|
| b1-read-ref-markers（read-ref.tests.ps1 標記＋基準檔刪兩行＋索引列＋紀錄） | COMPLETE | `c92393c`（本機）／`d24d34c`（上游） | `2026-10-21T10:48:02Z exec-20261021-sgb-read-ref-markers COMPLETE items=7 user_prompt_hash=a536b646`（`_audit.log` 原行以 tab 分隔） |

- 下一步：發布收尾 commit、帶基準重跑 gate 並附記
- 阻擋：無

## Session Log

- 2026-10-21 Contract commit `1daa494`（check-contract-ready GREEN：11 條標準、12 列對照）。
- 2026-10-21 Contract 審查第 1 輪（fresh qa-coverage-verifier，唯讀）：Q1 是；Q2 是（類別 1、6 與 SPEC 第 8 節及 read-ref 實際行為相符，`C13-categories 1`、`6` 確為加標記後不再報的 SUBJECT）；Q3 否 — 標準 9 寫了做法（逐旗標與 Edit／Write）、標準 6 加了使用者沒要求的檢查（兩支 tests 與 check-references 逐檔記錄）。處理：標準 6 改為規格文件零變更、標準 9 改為只寫成果（沒有繞過、只經 backend 發布、不問使用者）；check-references 仍依流程第 3 節執行並記錄，但不列為 Contract 標準。舊版逐字移到 `todo-sgb-read-ref-test-spec-markers-20261021.history.md`。
- 2026-10-21 Contract 審查第 2 輪（commit `46079fe` 版，fresh qa-coverage-verifier，唯讀）：Q1 是；Q2 是；Q3 否 — 指標準 2 的 ParseFile、標準 3 的純 ASCII 檢查是使用者沒要求的額外檢查；標準 7 的範圍限制若依 project-run 範圍規則可留，標準 6 殘留。處理：刪除標準 2 的 ParseFile 與標準 3 的 ASCII 檢查（只加註解的 diff 已保證解析不變）；標準 7 依 project-run README 第 14 行（範圍外另開 item、不在這次做）保留；標準 6 保留，因為 SPEC 與 SKILL 是使用者列為核心運作文件、「item 舊描述與它衝突時以它為準」，零變更是確認沒有改到它們的最小判定。舊版逐字附加到 history.md。
- 2026-10-21 Contract 審查第 3 輪（commit `2449754` 版，fresh qa-coverage-verifier，唯讀）：Q1 是；Q2 是；Q3 是（標準 2、3、5、6、7、8、10、11 各對到使用者原話、SKILL 的「baseline may only shrink」或 project-run README 規則，無新規則）。審查通過，進入基準與執行。
- 2026-10-21 機制紀錄（本 NEW 如何進來、棘輪為什麼沒擋住）：v2.20.0 新增 `read -Ref` 與 `tests/read-ref.tests.ps1`，測試檔沒有 SPEC 第 8 節標記，gate 因此多報 `C13-test-markers read-ref.tests.ps1`；v2.21.0 在 gate exit 3（有 NEW）的狀態下發布。基準檔的「只減不增」棘輪只由 `run-self-tests.ps1` 的 `synology-git-backend-spec-gate-no-new` 強制，它不阻擋發布，發布後那條測試恆 RED、下一筆新違規也不會改變任何狀態。這個缺口已由 [[todo-sgb-spec-gate-regression-guard-20261021]]（`../todo-sgb-spec-gate-regression-guard-20261021/item.md` 的 2026-10-21 第 5 輪追加）追蹤，本項不新增機制或規則、不另立 item：只把棘輪修回有訊號的狀態（標準 4、5），並讓該 item 的收尾解鎖。
- 2026-10-21 發布（commit `c92393c` 本機，上游 `d24d34c4478b67e27d8e9a0085e34e30f92c5e61`，`d96cda6..d24d34c`）：用 repo 內 v2.21.0 的 `skill/synology-git-backend/synology-git-backend.ps1`（安裝版 v1.6.0 沒有 `sync-upload-ahead`），命令 `synology-git-backend.ps1 -Action sync-upload-ahead -TempWorktree -FileMapFile <map.json> -MessageFile <msg.txt> -DeletePaths <舊平面 item>`（外加 RemoteHost/Port/SshUser/SshKey/RemoteRoot；每個修改檔附 `.basehash` = 上游 blob 的 sha256，由 `refs/sgb/upstream/origin/master` 讀出），輸出 `PUBLISHED sha: d24d34c...`、`OK push origin (HEAD:master)`、EXIT=0。驗證：`-Action verify-published -Commit d24d34c...` 在 v2.21.0 失敗（`Get-ShQuote` 無法辨識：`New-RemoteGitRunner` 的 `GetNewClosure` scriptblock 看不到腳本函式），改用 `-Action fetch-upstream-ref -LocalRepo` 加 `git fetch origin +refs/remotes/origin/master:...` 讀上游：上游 `refs/remotes/origin/master` = `d24d34c`，`read-ref.tests.ps1` 第 11 至 13 行含三行標記；NAS 主工作樹 `master` 仍落後在 `cd0e528`（設計如此，`-TempWorktree` 不動主樹）。`verify-published` 的缺陷不在本項範圍，另開 item 追蹤（範圍外缺口，已另開 `todo-sgb-verify-published-shquote-closure-20261021.md` 並加 STATE.md 索引列，不在本 run 處理）。
- 2026-10-21 branch b1-read-ref-markers COMPLETE（execute-item 的 COMPLETE 記錄，`_audit.log` 原行，欄位以 tab 分隔）：`2026-10-21T10:48:02Z	exec-20261021-sgb-read-ref-markers	COMPLETE	items=7	user_prompt_hash=a536b646`。
- 2026-10-21 總檢查：`check-gate-ready.ps1 -RepoRoot C:\Users\rumilu\.claude\agent-space-rumi -ItemPath project/synology-agent-script-maintain/items/todo-sgb-read-ref-test-spec-markers-20261021/item.md -BaseRef 3d1083e`，EXIT=0，輸出：
  ```
  OK: inv-1 State Tracker branch table lists 1 branch(es)
  OK: inv-1 Session Log section present
  OK: inv-2 every branch has a COMPLETE record line (2 such line(s) in the item)
  OK: inv-3 recorded check-contract-ready.ps1 GREEN output matches the current Contract
  OK: inv-4 check-references.ps1 command and output recorded; -Paths covers all 9 changed path(s)
  OK: inv-5 changed skill 'synology-git-backend': per-test output of all 24 test(s) recorded
  OK: inv-6 baseline record present
  OK: inv-7 no previous final-check round recorded; nothing to carry
  OK: inv-8 STATE.md row for todo-sgb-read-ref-test-spec-markers-20261021 exists
  INVENTORY OK: every record the final check reads is in the item (9 changed path(s))
  ```
- 2026-10-21 /gate-qa 第 1 輪（兩位 fresh qa-coverage-verifier，唯讀，只給位置），逐字：
  `qa-15.1: yes` `qa-15.2: yes` `qa-15.3: yes` `qa-15.4: yes` `qa-15.5: yes` `qa-15.6: yes` `qa-15.7: yes` `qa-15.8: yes` `qa-15.9: yes` `qa-15.10: yes`；
  `qa-15.11: no -- the criterion requires "check-gate-ready.ps1（exit 0）...的輸出記於 item" and "Session Log 的總檢查條目". grep check-gate-ready on the item matches only the criterion text and the State Tracker's next step. No check-gate-ready output or exit code is recorded. The Session Log has no 總檢查 entry.`；
  `qa-16: yes` `qa-17: yes` `qa-18: yes` `qa-19: yes` `qa-20: yes`；
  note 1：commit b123939 另立 `todo-sgb-verify-published-shquote-closure-20261021.md`，非本項，依 project-run 第 6 節範圍外另開 item，無規定禁止。note 2：發布後驗證沒用 backend 的 verify-published（v2.21.0 對 Get-ShQuote 失敗），改用 fetch-upstream-ref 加 git fetch，缺陷已另立 item（STATE.md 第 205 列）。note 3：工作樹有他 session 未提交修改，不在本項 diff 內。
  verdict：`GATE qa FAIL`（qa-15.11 為 no）。處理：qa-15.11 的 no 是紀錄缺漏，已補上上列 check-gate-ready 輸出與本總檢查條目；note 1 至 3 已各有對應 item 或與本項無關，不另開。重做後整批重跑。
- 2026-10-21 /gate-qa 第 2 輪（兩位全新的 fresh qa-coverage-verifier，唯讀，只給位置）。回傳格式為 `qa-NN: yes|no -- 證據`，以下改寫成 gate 的 `qa-<n> | yes/no | evidence:` 行形（內容不增減）：
  `qa-15.1 | yes | evidence: tests/read-ref.tests.ps1:11-13 三行標記；gate 重跑只剩 INFO C13-live-test`
  `qa-15.2 | yes | evidence: git diff 37fcd4a HEAD 該檔 3 行新增、皆以 # 開頭、無刪除`
  `qa-15.3 | yes | evidence: baseline-subjects.txt 只刪 C13-categories 1 與 6`
  `qa-15.4 | yes | evidence: gate 重跑 exit=1、SUMMARY mismatches=21 new=0 stale=0`
  `qa-15.5 | yes | evidence: item.md 的 GREEN synology-git-backend-spec-gate-no-new、SELF-TESTS run=24 green=9 red=15`
  `qa-15.6 | yes | evidence: SKILL.md、README.md、SPEC 的 git diff 為空`
  `qa-15.7 | no | evidence: commit b123939 | deviation: 標準 7 舊版只列兩個產品檔、本項、STATE.md、archive/，b123939 另含 items/todo-sgb-verify-published-shquote-closure-20261021.md（他項）；禁止清單內的檔案一個都沒出現`
  `qa-15.8 | yes | evidence: STATE.md:204；一致性腳本重跑只有 5 條他 session 的 ORPHANED、無 DANGLING`
  `qa-15.9 | yes | evidence: item.md Session Log 發布條目，sync-upload-ahead -TempWorktree，無強制旗標`
  `qa-15.10 | yes | evidence: Session Log 機制紀錄條目，連到 regression-guard 第 5 輪追加`
  `qa-15.11 | yes | evidence: item.md 的 check-contract-ready、check-references、check-gate-ready EXIT=0 與一致性腳本輸出`
  `qa-16 | yes | evidence: 對照表 R1 到 R12 指向標準 1 到 11 或範圍外；check-contract-ready GREEN`
  `qa-17 | yes | evidence: 分支表一個分支；_audit.log:14 COMPLETE 與 item 一致`
  `qa-18 | yes | evidence: SKILL.md、README.md 無變更；run-self-tests 24 項、15 RED 全在 Baseline RED 內；check-references 已記錄`
  `qa-19 | yes | evidence: git diff --name-only 3d1083e HEAD 只有兩個產品檔、STATE.md、本項資料夾、另立的 shquote 缺口 item`
  `qa-20 | yes | evidence: STATE.md:204 與 205 兩列、連結檔存在、前綴 todo-`
  note：另一審查員指出 check-gate-ready 重跑 inv-7 因第 1 輪紀錄不是管線行形而 MISSING，本條起改記管線行形。note：工作樹有他 session 未提交的修改，不在本項 commit 內。
  verdict：`GATE qa FAIL`（qa-15.7 為 no）。處理：兩輪審查員對同一標準判斷不同（第 1 輪視另立 item 為範圍內，第 2 輪視為範圍外）；project-run 第 6 節規定範圍外需求另立 todo item，所以正確的是修訂標準 7，不是刪掉該 item。已修訂標準 7，加入「依 project-run 第 6 節為範圍外需求另開的 todo item 檔（本項只有 shquote 缺口 item）」，舊版逐字附加到 history.md；check-contract-ready 重跑仍 GREEN（11 條標準、12 列對照，EXIT=0）。依第 4 節，整批以全新 agent 重跑第 3 輪。
- 2026-10-21 /gate-qa 第 3 輪（兩位全新的 fresh qa-coverage-verifier，唯讀，只給位置），逐字（證據欄略去重複長句，每題均為 yes）：
  `qa-15.1 | yes | evidence: skill/synology-git-backend/tests/read-ref.tests.ps1:11-13；gate 重跑只剩 INFO C13-live-test，無 C13-test-markers`
  `qa-15.2 | yes | evidence: git diff 37fcd4a HEAD 該檔三行新增皆 #、無刪除`
  `qa-15.3 | yes | evidence: baseline-subjects.txt 只刪 C13-categories 1 與 6`
  `qa-15.4 | yes | evidence: 重跑 gate exit 1、SUMMARY mismatches=21 new=0 stale=0`
  `qa-15.5 | yes | evidence: 本 item RED-GREEN 證據與總檢查前記錄的 GREEN spec-gate-no-new、SELF-TESTS run=24 green=9 red=15`
  `qa-15.6 | yes | evidence: SKILL.md、README.md、SPEC 的 git diff 為空`
  `qa-15.7 | yes | evidence: 37fcd4a..HEAD 各 commit 的檔案清單只含兩個產品檔、本項 items 檔、STATE.md、標準 7 載明的 shquote 缺口 item`
  `qa-15.8 | yes | evidence: STATE.md:204；一致性腳本只有 5 條他 session 的 ORPHANED、無 DANGLING`
  `qa-15.9 | yes | evidence: Session Log 發布條目 sync-upload-ahead -TempWorktree，無強制旗標、無詢問`
  `qa-15.10 | yes | evidence: Session Log 機制紀錄條目，連到 regression-guard 第 5 輪追加`
  `qa-15.11 | yes | evidence: 總檢查前的記錄（check-contract-ready、check-references、一致性腳本）與 Session Log 的 check-gate-ready EXIT=0`
  `qa-16 | yes | evidence: 對照表 R1 到 R12 指向標準 1 到 11 或範圍外；check-contract-ready GREEN（11 條、12 列）`
  `qa-17 | yes | evidence: 一個分支 b1-read-ref-markers；_audit.log:14 COMPLETE 與 item 一致`
  `qa-18 | yes | evidence: git diff --stat 只有兩個測試檔；SKILL.md、README.md 無變更；15 個 RED 全在 Baseline、spec-gate-no-new 為 GREEN；check-references 已記錄並重讀`
  `qa-19 | yes | evidence: git diff --name-only 3d1083e HEAD 只有兩個產品檔、STATE.md、本項資料夾、標準 7 載明的 shquote 缺口 item`
  `qa-20 | yes | evidence: STATE.md:204 與 205，連結檔存在、前綴 todo-、在待辦索引表`
  note：他 session 的未提交修改不在本項 commit 內，與標準 7 一致。note：兩位審查員未重跑 gate 以外的 self-test 全套，題 15.5 依 item 記錄。兩條 note 都沒有對應要處理的需求，不另開 item。
  verdict：`GATE qa PASS`
- 2026-10-21 收尾：一致性腳本收尾前後輸出相同，皆為他 session 既有的 5 條 `ORPHANED`（`todo-local-queue-no-output-fetch`、`todo-prl-lint-reject-nonascii-task-when-ascii-product`、`todo-publish-paths-dirty-tree-fallback`、`todo-sgb-stale-rebase-merge-autostash-recover`、`todo-sgb-sync-upload-ahead-auto-read-baseline`，皆 20261021），無本項造成的行、無 `DANGLING`，EXIT=1 僅因這 5 條既有行；它們不是本 run 造成，由各自 session 補列。本項資料夾 `todo-` 改名為 `done-` 後搬到 `archive/`，STATE 列移到已完成表（126 項／待辦 43 項）。
- 2026-10-21 發布與發布後驗證：收尾發布 `-Action sync-upload-ahead -TempWorktree`（基準為 `d24d34c`，每個修改檔附 `.basehash`，刪除舊 `items/todo-...` 七個檔）→ `PUBLISHED sha: fd649cac6909e4f70595df5a219f1d8877897a15`，`OK push origin`，EXIT=0。`verify-published` 與 `fetch-upstream-ref` 仍受已另立的 `todo-sgb-verify-published-shquote-closure-20261021` 與 NAS 主樹落後影響，改以 `git fetch origin +refs/remotes/origin/master:refs/sgb/upstream/real` 取得上游 `fd649ca`（`d24d34c..fd649ca`）。對該上游樹（`git archive` 全樹）重跑 `check-sgb-spec.ps1 -SpecPath <SPEC> -BaselineFile <基準檔>`：`SUMMARY mismatches=21 new=0 stale=0`，EXIT=1，無 NEW／STALE（第一次只解出 skill 子樹時 C15 三條 NEW 是缺 `commands/` 與 manifest 的假象，全樹解出後消失）。
