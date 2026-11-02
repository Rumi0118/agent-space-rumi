# 【高優先權】push-files 傳進 NAS 主樹的檔變成未提交的 tracked／untracked 修改後，主樹分岔時沒有任何 action 能發布或收回

> 來源：2026-11-02 `/auto-project-run /home/jenkins/agent-workspace/asset-maintain/asset-maintenance`（review 模式）連續兩輪 review-6 BLOCKED。前身 [done-sgb-no-action-to-realign-diverged-main-tree-20261029](../archive/done-sgb-no-action-to-realign-diverged-main-tree-20261029/item.md) 已用 `realign-main-tree`（v2.27.0）補上「對齊分岔主樹」，但它的 Contract 把該項「2026-11-02 再次撞到」段落的三點建議列為範圍外，本項接手這三點。

## 現象

- agent-workspace NAS 主樹：HEAD `e1a166ec`，對上游 ahead 24（peer 未推 commit）／behind 85。
- 第一輪 review 用 `push-files` 把 asset-maintenance 的 66 檔傳進主樹（push-files 只上傳不 commit）：7 個 tracked 檔變 ` M`，59 個 `??`。
- 之後各條路都走不通：
  - `publish -Paths`：peer 雜訊 `NOISE_REFUSED`；就算放行，commit 也會疊在 24 個 peer commit 上，push 會被拒或把別人的 commit 一起推出去。
  - `sync-upload-ahead -TempWorktree`：overlap 檢查（`synology-git-backend.ps1` 約 2103-2110 行）把「主樹裡內容和本次上傳完全相同的路徑」也當成重疊而拒絕。
  - `write` 把 HEAD 版本寫回：upload guard `UPLOAD_BASE_STALE`（上游在 HEAD 之後改過該檔）；填不實的 `-BaseCommit` 屬繞過，不做。
  - `realign-main-tree`（v2.27.0，2026-11-02 第二輪實測）：`PRECONDITION_REFUSED`，主樹有 dirty tracked 檔，其中 7 個是上述 asset-maintenance 檔，另 7 個是 synocam-web-ui-autotest 別人的未提交檔。
- 結果：asset-maintenance 的 review 寫入一直無法發布，該專案 run 模式無法開跑。

## 推測的機制缺口

1. `push-files` 在主樹分岔或有別人的 dirty 檔時照樣上傳，留下無法 commit 的修改；沒有事前拒絕，也沒有自動改走 TempWorktree。
2. TempWorktree 的 overlap 檢查沒有「主樹路徑內容與本次上傳的內容相同就放行」的例外，所以呼叫端自己先前 push-files 留下的檔會擋住自己。
3. 沒有「只收回呼叫端自己上傳的路徑」的 action（tracked 檔回到 HEAD、HEAD 不存在的檔刪除，其他路徑不動），所以無法先清掉自己的殘留再走 TempWorktree 或 `realign-main-tree`。

## 讓問題不再出現的方向

依上面三點擇一或組合補機制，依 Synology-git-backend-SPEC 決定。任一點補上後，用 asset-maintenance 這 66 檔（本機複本 `C:/tmp/apr-am/e2/asset-maintain/asset-maintenance`，對照表 `C:/tmp/apr-am/gen/fm.json`）當實例驗證能發布，而且不動到 peer 的 24 個 commit 和 synocam 的未提交檔。

## 受影響

- `/home/jenkins/agent-workspace/asset-maintain/asset-maintenance`：2026-11-02 review 寫入（STATE.md、7 個 tracked item、2 個 archive 檔、15 個 delegate 資料夾等）未發布。

## Contract

目標：依 Synology-git-backend-SPEC 在三個推測缺口中選一個最小的補法。選缺口 3：`synology-git-backend.ps1` 新增動作 `reclaim-uploads`，只收回呼叫端自己用 `push-files` 傳進 NAS 主樹的路徑，收回後這些路徑不再擋 `sync-upload-ahead -TempWorktree` 的 overlap 檢查與 `realign-main-tree` 的 dirty 前置檢查。判斷依據：SPEC §2.4 Fail Closed（不覆寫他人變更）與 §2.5 Minimal Change（只補已證實的缺陷）。缺口 3 一個新動作就能同時解開兩條路，不需要放寬既有檢查（缺口 2）也不需要改 `push-files` 既有行為（缺口 1）。收回的安全條件：每個路徑的工作檔內容必須與呼叫端手上的檔案內容完全相同（證明是呼叫端自己傳的），否則拒絕且全批不動。

必須存在的成果：

- `skill/synology-git-backend/synology-git-backend.ps1` 的 `reclaim-uploads` 動作（含登記、版本 v2.28.0）。
- 判定與收回邏輯（`upstream-baseline.ps1`）及其本機臨時 git repo 行為測試、NAS 拋棄式 repo 的 Live 測試、靜態自我測試。
- `skill/synology-git-backend/SKILL.md`、`README.md` 與 `Synology-git-backend-SPEC.md` §4 同步補上本動作。

驗收標準：

1. `reclaim-uploads` 已登記在 `[ValidateSet]`、`$mutatingActions`、`describe` 的 `capabilities`，且有對應的 action 區塊；evidence：`tests/self/synology-git-backend-reclaim-uploads-v2280.ps1` 的結束碼 0，記在 `## Session Log`。
2. 只收回自己的上傳：對 FileMap（與 `push-files` 相同格式）的每個路徑，工作檔內容與 `local` 檔案內容相同時才收回；已在 HEAD 的追蹤檔（含已 staged）回到 HEAD 的內容並且不再 dirty，HEAD 沒有的檔（未追蹤或已 `git add`）被刪除；FileMap 以外的路徑（別人的已追蹤修改、別人的未追蹤檔）內容與狀態逐一不變；evidence：`tests/self/reclaim-uploads-behavior.ps1`（臨時 git repo；任一案例失敗結束碼即非 0）的結束碼 0，與 `tests/reclaim-uploads.tests.ps1`（場景 RC1、RC2、RC5 全部通過時結束碼才為 0）的結束碼 0，記在 `## Session Log`。
3. 不確定就停（SPEC §2.4）：FileMap 任一路徑的工作檔內容與 `local` 檔案不同（可能是別人改的）時，動作以非 0 結束、`BLOCKED` 並列出該路徑，整批（含其他本可收回的路徑）工作檔、index、HEAD 都不動；evidence：同上兩支測試檔（行為測試含此案例、Live 場景 RC2）的結束碼 0。
4. 重試先查狀態（SPEC §3、§7）：FileMap 路徑都已乾淨時回 `ALREADY_SYNCED`、不做任何寫入、結束碼 0；一批裡部分已乾淨、部分是自己的殘留時，只收回殘留的；evidence：`tests/reclaim-uploads.tests.ps1`（場景 RC3、RC4）的結束碼 0。
5. 分岔主樹下可用且不動歷史：主樹 HEAD 對上游 ahead／behind 都不為 0 時動作照常收回；HEAD、所有分支、上游 ref 動作前後相同，不 push、不 fetch 改寫任何分支；evidence：`tests/reclaim-uploads.tests.ps1`（場景 RC6 分岔案例）的結束碼 0。
6. 實例驗證（原 item「用 asset-maintenance 這 66 檔當實例驗證」）：用 `C:/tmp/apr-am/gen/fm.json` 對 agent-workspace NAS 主樹實跑 `reclaim-uploads`；動作前後的 `git status --porcelain` 與 HEAD 各存一份在 item 的 `## Session Log`，其中 66 檔不再出現、synocam 的未提交檔與 peer 的 24 個 commit（HEAD `e1a166ec`）不變；若主樹已無這些殘留，以動作回 `ALREADY_SYNCED` 的原始輸出為證。
7. `-DryRun` 依 SPEC §5：`reclaim-uploads -DryRun` 以非 0 結束並回 `DRYRUN_UNSUPPORTED` BLOCKED、零副作用，且不取遠端鎖；evidence：`tests/dryrun-contract.tests.ps1` 的結束碼 0（該測試對 `$mutatingActions` 每個成員驗證 `-DryRun`，新動作在內）。
8. 文件同步與回歸（SPEC §8）：SKILL.md 與 README.md 各自記載 `reclaim-uploads`、v2.28.0、`28 contract actions`／`28 個契約動作`與兩支新測試檔名；SPEC §4 表格有一列以 `reclaim-uploads` 為「優先評估的既有 action」；header、`describe` 的 `version`、SKILL.md frontmatter 三處皆 v2.28.0；本次造成的紅為零；evidence：`tests/self/synology-git-backend-reclaim-uploads-v2280.ps1` 與 `tests/self/version-above-baseline.ps1` 的結束碼 0，加上改前、改後各跑一次 `run-self-tests.ps1` 對 `skill/synology-git-backend` 與 `tests/run-offline.ps1` 的逐支全文，分別存成本 item 資料夾的 `evidence/baseline-self-tests.log`、`evidence/after-self-tests.log`、`evidence/baseline-offline.log`、`evidence/after-offline.log`（`## Session Log` 記指令與 `SELF-TESTS-EXIT:`／結束碼）；判定為是的條件：after 檔內每個 `FAIL` 行都已出現在對應的 baseline 檔，且 after 的結束碼不比 baseline 差（baseline 為 0 則 after 必為 0）；baseline 內已有的紅各自另開 todo 並在 `## Session Log` 列出 todo 檔名。

使用者原話對照表：

| # | verbatim sentence | pointer |
|---|---|---|
| 1 | `push-files` 在主樹分岔或有別人的 dirty 檔時照樣上傳，留下無法 commit 的修改；沒有事前拒絕，也沒有自動改走 TempWorktree。 | 範圍外：缺口 1 是改變 `push-files` 既有行為；缺口 3 一個新動作已讓殘留可收回、發布可走（SPEC §2.5 Minimal Change），不加第二個機制 |
| 2 | TempWorktree 的 overlap 檢查沒有「主樹路徑內容與本次上傳的內容相同就放行」的例外，所以呼叫端自己先前 push-files 留下的檔會擋住自己。 | 2 to 5：以收回自己的殘留解除擋住，不放寬既有 overlap 檢查（放寬會讓檢查少一道，SPEC §2.4） |
| 3 | 沒有「只收回呼叫端自己上傳的路徑」的 action（tracked 檔回到 HEAD、HEAD 不存在的檔刪除，其他路徑不動），所以無法先清掉自己的殘留再走 TempWorktree 或 `realign-main-tree`。 | 1 to 5, 7（新動作是變更類動作，須符合 SPEC §5 的 -DryRun 契約） |
| 4 | 依上面三點擇一或組合補機制，依 Synology-git-backend-SPEC 決定。 | 1, 8（目標段落寫明依 SPEC §2.4、§2.5 選缺口 3） |
| 5 | 任一點補上後，用 asset-maintenance 這 66 檔（本機複本 `C:/tmp/apr-am/e2/asset-maintain/asset-maintenance`，對照表 `C:/tmp/apr-am/gen/fm.json`）當實例驗證能發布，而且不動到 peer 的 24 個 commit 和 synocam 的未提交檔。 | 6 |
| 6 | 填不實的 `-BaseCommit` 屬繞過，不做。 | 範圍外：禁止事項，本次成果不使用、也不新增任何繞過 `UPLOAD_BASE_STALE` 的路徑；3 要求內容不同即拒絕 |
| 7 | 結果：asset-maintenance 的 review 寫入一直無法發布，該專案 run 模式無法開跑。 | 範圍外：現況陳述；解開阻擋見 2 到 6，asset-maintenance 專案本身的 run 與發布不在本項 |

## State Tracker
- Current step: branch b1 COMPLETE (execute-item record below); commit, publish, check-references, check-gate-ready, gate-qa, closeout next.
- Branch table: b1 reclaim-uploads (v2.28.0) = COMPLETE, only branch.
- Next step: commit b1 and publish, check-references, check-gate-ready, /gate-qa, closeout.
- Blockers: none.

## Session Log
- PROJECT-RUN-MARK: start at=2026-11-02T23:51:09+08:00

Label: b1 RED reclaim-uploads-behavior
Recorded command: powershell -NoProfile -ExecutionPolicy Bypass -File C:/Users/rumilu/.claude/agent-space-rumi/skill/synology-git-backend/tests/self/reclaim-uploads-behavior.ps1
```text
FAIL: Invoke-ReclaimUploads is not defined
```
exit=1

Label: b1 RED synology-git-backend-reclaim-uploads-v2280
Recorded command: powershell -NoProfile -ExecutionPolicy Bypass -File C:/Users/rumilu/.claude/agent-space-rumi/skill/synology-git-backend/tests/self/synology-git-backend-reclaim-uploads-v2280.ps1
```text
FAIL: not in ValidateSet
FAIL: not in describe capabilities
FAIL: not in $mutatingActions
FAIL: no action block
FAIL: reclaim function is not used by the backend
FAIL: versions differ: header=2.27.0 describe=2.27.0 skill=2.27.0 (want 2.28.0)
FAIL: SKILL.md does not mention reclaim-uploads
FAIL: README.md does not mention reclaim-uploads
FAIL: SKILL.md does not say 28 contract actions
FAIL: README.md does not say 28 (contract actions, zh)
FAIL: SKILL.md does not name reclaim-uploads-behavior
FAIL: README.md does not name reclaim-uploads-behavior
FAIL: SKILL.md does not name reclaim-uploads.tests
FAIL: README.md does not name reclaim-uploads.tests
FAIL: SPEC section 4 has no reclaim-uploads row
```
exit=1
- PROJECT-RUN-MARK: resume at=2026-11-03T01:51:54+08:00

- Plan: one branch b1 (reclaim-uploads action, tests, SKILL/README/SPEC sync); no existing asset offers it (the 27 actions were checked, none restores only the caller's own uploads). Baseline ref 271b0d3.
- b1 execute-item record (design with coverage-pass, 98 coverage items over the synology-git-backend, asset-set and project-run README bullets; verify RED then GREEN: verify.ps1 on a 271b0d3 worktree gave 9 RED lines, on the working tree GREEN). Machine COMPLETE line from `executions/_audit.log`:
  `2026-11-02T18:12:22Z	exec-20261103-sgb-reclaim-uploads-b1	COMPLETE	items=99	user_prompt_hash=9c15b99b`
  Context record copy: `evidence/b1-context-complete.record.json`.

## Contract review log

Dispatch issued for round 1.

### Contract review round 1

```text
contract-review-1 | yes | evidence: item.md 使用者原話對照表 rows 1-7; SPEC §2 | deviation:
contract-review-2 | no | evidence: item.md criterion 8; SPEC §2 | deviation: Criterion 8. It requires the reviewer to compare the before and after SELF-TESTS-EXIT lines and decide no new reds, but stores only that one line and the run-offline exit code, not the full per-item output; pre-existing reds have no place to check. Fix: store full before and after outputs or define purely as exit code or identical red-set comparison.
contract-review-3 | yes | evidence: item.md criteria 6 and 8; SPEC §2 | deviation:
```

Verdict: CONTINUE (round 1, no on question 2)
Script output (exit 1): CONTINUE: round 1, no on question 2; amend the Contract (SKILL section 15 point 6), run check-contract-ready.ps1, commit, then -Dispatch for a new fresh reviewer

Dispatch issued for round 2.

### Contract review round 2

```text
contract-review-1 | yes | evidence: item.md Contract correspondence table rows 1-7; project-run SKILL.md section 15 points 2-3 | deviation:
contract-review-2 | yes | evidence: item.md criteria 1-8; criterion 8 uses red-set comparison against stored full text plus exit codes; criterion 6 pins counts to Session Log | deviation:
contract-review-3 | yes | evidence: item.md criteria 6 and 8; project-run SKILL.md section 15 point 2 | deviation:
```

Verdict: PASS (round 2, all three questions yes)
Script output (exit 0): PASS: round 2, all three questions yes; the Contract is fixed for the run
Contract hash at PASS: 6978728fe67cf9e1

Label: baseline (before change)
Recorded command: run-self-tests.ps1 -AssetPath skill/synology-git-backend; tests/run-offline.ps1 (sequential; full text in evidence/baseline-self-tests.log, evidence/baseline-offline.log)
SELF-TESTS: run=30 green=30 red=0
SELF-TESTS-EXIT: 0
OFFLINE-TESTS: run=21 green=21 red=0 skipped-live=15
exit=0

Label: after change (b1)
Recorded command: run-self-tests.ps1 -AssetPath skill/synology-git-backend; tests/run-offline.ps1 (sequential; full text in evidence/after-self-tests.log, evidence/after-offline.log). run-regression-pull-autostash.ps1 now runs its checks 4 at a time (90s, was over the runner's 120s limit once two tests were added); every file is still checked.
SELF-TESTS: run=32 green=32 red=0
SELF-TESTS-EXIT: 0
OFFLINE-TESTS: run=21 green=21 red=0 skipped-live=16
exit=0

Label: criterion 6 (real run, fm.json, agent-workspace NAS main tree, 2026-11-03; full text in evidence/criterion6-reclaim-fm.log)
Recorded command: synology-git-backend.ps1 -Action reclaim-uploads -FileMapFile C:/tmp/apr-am/gen/fm.json -RemoteRoot /home/jenkins/agent-workspace (before/after = -Action status and -Action rev-parse). The main tree already held no residue (empty git status, HEAD 598ea14aef53; the peer has moved past e1a166ec), so the criterion's ALREADY_SYNCED branch applies; synocam files and peer commits were not touched.
```text
## before
=== git status (root@rumi725p.synology.me:/home/jenkins/agent-workspace) ===

=== unpushed commits ===
598ea14aef53d63aecc1de497f1ebf1228a1a404
## reclaim-uploads
OK reclaim-uploads: all 66 path(s) are already clean in the NAS main tree; nothing to reclaim.
{"status":"ALREADY_SYNCED","code":"NOTHING_TO_DO","repo":"rumi725p.synology.me:/home/jenkins/agent-workspace","branch":"master","action":"reclaim-uploads","requested_paths":["<66 paths joined; omitted here, list = C:/tmp/apr-am/gen/fm.json>"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"none; the requested state already holds"}
exit=0
## after
=== git status (root@rumi725p.synology.me:/home/jenkins/agent-workspace) ===

=== unpushed commits ===
598ea14aef53d63aecc1de497f1ebf1228a1a404
```
exit=0
