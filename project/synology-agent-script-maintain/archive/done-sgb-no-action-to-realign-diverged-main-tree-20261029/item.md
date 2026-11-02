---
status: todo
priority: high
original_date: 2026-10-29
source: /project-run 2026-10-29（git-sync-upload-ahead v1.4.0 收尾發布時撞到）
---

# 【高優先權】NAS 主樹與上游分岔（帶已被上游改寫取代的 commit）時，沒有現成 backend 動作能對齊，只能卡著

## 現象

2026-10-29 另一個 agent 在 `project-run` 項目上直接在 NAS 主樹 commit，上游 secret 掃描擋下後改寫了歷史（上游 `113718a`、`f986954` 取代主樹的 `75825fc`、`3c55a02`、`0e2bfdd`）。NAS 主樹 HEAD `0e2bfdd` 對上游 `nas-rev-sync` 為 ahead 3 / behind 4。`merge-ff` 只收快轉所以不能用；backend 沒有「確認這些 commit 的內容已被上游取代後把主樹對齊上游」的動作。結果 wrapper 的 `git-sync-upload-ahead` 一律以 `NOT PUSHED TO UPSTREAM` 拒絕，要等人處理。

## 根因與要補的機制

- 主樹被當成會直接 commit 的地方，但沒有機制阻止或事後收拾；SPEC §2.4 不准丟棄他人變更，所以需要一個「先證明內容已在上游、才對齊」的動作，而不是 reset。
- 發布前沒有在本機掃 secret 字樣，commit 被上游擋下才改寫歷史，是這次分岔的起因（見 `[[todo-sgb-wrapper-trusts-origin-as-upstream-20261029]]` 同批 item）。

## 建議下一步

在 `synology-git-backend.ps1` 內補一個動作（SPEC §2.1 單一引擎；SPEC §4 補一列，SPEC §8 要求同步實作、SKILL、測試）：主樹 HEAD 的每個不在上游的 commit，其 tree 內容都能在上游找到（逐檔比對）才允許把主樹對齊上游，否則停下列出差異（SPEC §2.4、§4「預設停止」）。若提供 `-DryRun`，須依 SPEC §5 證明零副作用。走 `/project-run` 前先過 simply-check。

## 處理前要先過 simply-check

使用者 2026-10-29 指示：處理本項之前，要先經 `/home/jenkins/agent-framework/commands/simply-check.md`（`/simply-check`）檢查：由 fresh 唯讀 subagent 回答「本項提的每個限制或機制是否都指向 SPEC 章節或使用者原話、且不能用刪除、合併或『不檢查』註明來取代」。`no` 的部分先刪掉或補出處，不新增機制補償（`[[simply-check]]` Fixing a no）。檢查結果記進本 item 的 Session Log，再走 `/project-run`。

## 2026-11-02 再次撞到：agent-workspace（/auto-project-run review-6）

- 狀態：agent-workspace NAS 主樹 HEAD `e1a166ec` 對上游 `64041e93` ahead 24（peer 未推 commit）／behind 85，且有 synocam-web-ui-autotest 的未提交檔。
- 經過：`push-files` 把 asset-maintenance 的 66 檔傳進主樹（push-files 只上傳不 commit）。接著 `publish -Paths` 因 peer 雜訊回 `NOISE_REFUSED`。即使加 `-IgnoreNoise`，commit 也會疊在 peer 的 24 個未推 commit 上，push 遇 diverged 會被拒，所以沒有用。
- 改走 `sync-upload-ahead -TempWorktree`：它的 overlap 檢查（`synology-git-backend.ps1` 約 2103–2110 行）會把「這次自己 push-files 傳進主樹的檔」也當成重疊而拒絕，沒有「內容與上傳檔相同就放行」的例外。
- 想先把主樹還原：`read -Ref HEAD` 取回 NAS HEAD 版本後 `write -BaseCommit e1a166ec`，被 upload guard 以 `UPLOAD_BASE_STALE` 拒絕（上游在 e1a166ec 之後改過 STATE.md）。guard 只以上游為準，backend 沒有「把主樹工作檔還原成 HEAD」的動作。改填不實的 `-BaseCommit` 屬於繞過，不做。
- 結果：asset-maintenance 的 review 寫入（STATE.md、6 個 tracked item 為 ` M`，其餘 59 檔為 `??`）留在 agent-workspace NAS 主樹，沒有 commit，review-6 以 BLOCKED 結束。完整內容的本機複本在 `C:/tmp/apr-am/e2/asset-maintain/asset-maintenance`（10202-DT-005），檔案對照表在 `C:/tmp/apr-am/gen/fm.json`。

## Contract

目標：`synology-git-backend.ps1` 新增動作 `realign-main-tree`。NAS 主樹 HEAD 帶有不在上游的 commit（分岔，或單純領先）時，它逐 commit、逐檔證明那些 commit 動到的每個檔，內容都已在上游 tip；全部證明了才把主樹對齊上游 tip，任何一檔沒證明就停下並列出差異。不丟棄任何尚未進上游的內容（SPEC §2.4）；`-DryRun` 沒有零副作用的預演可做，依 SPEC §5 以 BLOCKED 回答。

必須存在的成果：

- `skill/synology-git-backend/synology-git-backend.ps1` 的 `realign-main-tree` 動作（含登記、版本 v2.27.0）。
- 證明邏輯與其本機（臨時 git repo）行為測試、NAS 拋棄式 repo 的 Live 測試、靜態自我測試。
- `skill/synology-git-backend/SKILL.md`、`README.md` 與 `Synology-git-backend-SPEC.md` §4 同步補上本動作。

驗收標準：

1. `realign-main-tree` 已登記在 `[ValidateSet]`、`$mutatingActions`、`describe` 的 `capabilities`，且有對應的 action 區塊；evidence：`tests/self/synology-git-backend-realign-main-tree-v2270.ps1` 的結束碼 0，記在 `## Session Log`。
2. 證明通過時對齊：每個 `<上游 tip>..HEAD` 的 commit 所動到的每個路徑，在該 commit 的 blob 與上游 tip 的 blob 相同（兩邊都不存在也算相同）、主樹已追蹤檔乾淨，動作才把主樹目前分支與已追蹤工作檔移到上游 tip、印出對齊前的 HEAD sha、結束碼 0；evidence：`tests/self/realign-main-tree-behavior.ps1`（臨時 git repo、本機 bare 上游，含 ahead 3／behind 4 且 3 個 commit 被上游改寫取代的分岔案例，該檔結束碼 0 即所有案例通過）的結束碼 0，與 `tests/realign-main-tree.tests.ps1`（場景 RM1 至 RM6 全部通過時結束碼才為 0）的結束碼 0，記在 `## Session Log`。
3. 證明不通過時停下：任一 commit 動到的任一路徑，其 blob 與上游 tip 不同時，動作以非 0 結束、輸出逐條列出 commit sha、路徑與差異種類，主樹 HEAD、index、工作檔與所有分支在動作前後逐一相同；evidence：同上兩支測試檔（`tests/self/realign-main-tree-behavior.ps1` 含未取代案例、`tests/realign-main-tree.tests.ps1` 含 RM2；各檔任一案例失敗結束碼即非 0）的結束碼 0，測試內以前後 `rev-parse HEAD`、`git status --porcelain` 與 `git diff` 比對。
4. 拒絕與保留：HEAD 為 detached、或已追蹤檔有未提交修改時拒絕、不動任何東西；主樹的未追蹤檔在成功對齊後仍在原處、內容不變；evidence：`tests/realign-main-tree.tests.ps1`（內含場景 RM3 detached、RM4 已追蹤檔髒、RM5 未追蹤檔保留，任一失敗結束碼即非 0）的結束碼 0。
5. 重試先查狀態（SPEC §3、§7）：HEAD 已等於上游 tip 時回 `ALREADY_SYNCED`、不做任何寫入；evidence：`tests/realign-main-tree.tests.ps1`（內含場景 RM6，任一場景失敗結束碼即非 0）的結束碼 0。
6. `-DryRun` 依 SPEC §5：`realign-main-tree -DryRun` 以非 0 結束並回 `DRYRUN_UNSUPPORTED` BLOCKED、零副作用，且不取遠端鎖、不 fetch；evidence：`tests/dryrun-contract.tests.ps1` 的結束碼 0（該測試對 `$mutatingActions` 每個成員驗證 `-DryRun`，新動作在內），記在 `## Session Log`。
7. 文件同步（SPEC §8）：SKILL.md 與 README.md 各自記載 `realign-main-tree`、v2.27.0、`27 contract actions`／`27 個契約動作`與兩支新測試檔名；SPEC §4 表格有一列以 `realign-main-tree` 為「優先評估的既有 action」；header、`describe` 的 `version`、SKILL.md frontmatter 三處皆 v2.27.0；evidence：`tests/self/synology-git-backend-realign-main-tree-v2270.ps1` 與 `tests/self/version-above-baseline.ps1` 的結束碼 0。
8. 回歸：本次造成的紅為零；evidence：改前改後各跑一次 `run-self-tests.ps1` 對 `skill/synology-git-backend` 的 `SELF-TESTS-EXIT:` 行，與 `tests/run-offline.ps1` 的結束碼，改前就紅的另開 todo、記在 `## Session Log`。

使用者原話對照表：

| # | verbatim sentence | pointer |
|---|---|---|
| 1 | `merge-ff` 只收快轉所以不能用；backend 沒有「確認這些 commit 的內容已被上游取代後把主樹對齊上游」的動作。 | 1 to 3 |
| 2 | SPEC §2.4 不准丟棄他人變更，所以需要一個「先證明內容已在上游、才對齊」的動作，而不是 reset。 | 2 to 4 |
| 3 | 主樹被當成會直接 commit 的地方，但沒有機制阻止或事後收拾； | 1 to 5 |
| 4 | 在 `synology-git-backend.ps1` 內補一個動作（SPEC §2.1 單一引擎；SPEC §4 補一列，SPEC §8 要求同步實作、SKILL、測試） | 1, 7, 8 |
| 5 | 主樹 HEAD 的每個不在上游的 commit，其 tree 內容都能在上游找到（逐檔比對）才允許把主樹對齊上游，否則停下列出差異（SPEC §2.4、§4「預設停止」）。 | 2, 3 |
| 6 | 若提供 `-DryRun`，須依 SPEC §5 證明零副作用。 | 6 |
| 7 | 走 `/project-run` 前先過 simply-check。 | 範圍外：已在開跑前完成，答案行與處理記在本項 Session Log |
| 8 | 檢查結果記進本 item 的 Session Log，再走 `/project-run`。 | 範圍外：已在開跑前完成，答案行與處理記在本項 Session Log |
| 9 | `no` 的部分先刪掉或補出處，不新增機制補償（`[[simply-check]]` Fixing a no）。 | 範圍外：已在開跑前依此刪除三點，記在本項 Session Log；本項成果不新增該次刪除掉的機制 |
| 10 | 發布前沒有在本機掃 secret 字樣，commit 被上游擋下才改寫歷史，是這次分岔的起因（見 `[[todo-sgb-wrapper-trusts-origin-as-upstream-20261029]]` 同批 item）。 | 範圍外：根因陳述，「建議下一步」只要求對齊動作，不要求掃描機制 |
| 11 | 結果：asset-maintenance 的 review 寫入（STATE.md、6 個 tracked item 為 ` M`，其餘 59 檔為 `??`）留在 agent-workspace NAS 主樹，沒有 commit，review-6 以 BLOCKED 結束。 | 範圍外：現況陳述；其中「未追蹤檔不被動作吃掉」見 4 |

## State Tracker
- Current step: /gate-qa round 1 returned all yes (GATE qa PASS); closeout (section 9) in progress.
- Next step: consistency check, rename to done-, archive, STATE row to completed, rerun consistency, `run-mark.ps1 -Event end -Kind DONE`.
- Blockers: none.

| branch | status | commit |
|---|---|---|
| b1 | COMPLETE (execute-item exec-20261102-sgb-realign-main-tree-b1) | f2390ae |

## Session Log

- 2026-11-02 /simply-check（fresh 唯讀 subagent，依 `[[simply-check]]`）答案行原樣：
  `simply-1 | no | evidence: item lines 21 and 34 against SPEC §2 principle 4 (line 16), §3 BLOCKED/PREFLIGHT (lines 28, 31-38), §4 line 73, §5 (lines 77-88) | deviation: (a) 「補機制時一併考慮」(1) push-files 提前拒絕或改走 TempWorktree、(2) TempWorktree overlap 對內容相同路徑放行、(3) 只還原呼叫端自己上傳路徑的新動作：無 SPEC 章節或使用者原話出處；(b)「先做 -DryRun」的先後順序無出處（SPEC §5 只要求 dry-run 若提供則零副作用）；(c) 2026-10-29 simply-check 指示只在本 item 內。存續且有出處的部分：證明內容已在上游才對齊的動作（SPEC §2.4）、停下列出差異（§3 BLOCKED）、逐 commit tree 比對作為證明步驟（§2.2）`
- 處理（依 `[[simply-check]]` Fixing a no，只刪不補機制）：刪除「補機制時一併考慮」(1)(2)(3) 三點；「先做 -DryRun」改為「若提供 -DryRun 須依 SPEC §5 證明零副作用」；「在 backend 現有動作內補」改為在 `synology-git-backend.ps1` 補一個動作並補 SPEC §4 一列（該動作本身在 SPEC §4 沒有列，補列以 SPEC §8 為出處）。(c) 為使用者指示記在本 item 本文，不另補機制。

Label: contract-ready
Recorded command: powershell -NoProfile -ExecutionPolicy Bypass -File C:/Users/rumilu/.claude/skills/project-run/script/check-contract-ready.ps1 -ItemPath C:/Users/rumilu/.claude/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-no-action-to-realign-diverged-main-tree-20261029.md
```text
GREEN: Contract is ready (8 acceptance criteria, 11 correspondence rows)
```
exit=0
- PROJECT-RUN-MARK: start at=2026-11-02T18:01:26+08:00

Label: baseline-self-tests
Recorded command: powershell -NoProfile -ExecutionPolicy Bypass -File C:/Users/rumilu/.claude/agent-framework/skills/execute-item/script/run-self-tests.ps1 -AssetPath C:/Users/rumilu/.claude/agent-space-rumi/skill/synology-git-backend
```text
GREEN check-remote-sync-paths-and-eol.ps1
GREEN docs-real-upstream-tip.ps1
GREEN fetch-upstream-ref-no-identity-config.ps1
GREEN fetch-upstream-ref-real-tip.ps1
GREEN merge-ff-head-verified.ps1
GREEN publish-restore-local-copy.ps1
GREEN run-regression-pull-autostash.ps1
GREEN synology-git-backend-bullet-2.ps1
GREEN synology-git-backend-call-convention-v2171.ps1
GREEN synology-git-backend-merge-ff-v2190.ps1
GREEN synology-git-backend-new-coauthoredby-fallback-removed.ps1
GREEN synology-git-backend-new-identity-defaults-v2160.ps1
GREEN synology-git-backend-new-invoke-publishcore-staged-fix.ps1
GREEN synology-git-backend-new-local-path-normalizer-v2132.ps1
GREEN synology-git-backend-new-native-publish-verify-recommend.ps1
GREEN synology-git-backend-new-publish-staged-deletion-v2130.ps1
GREEN synology-git-backend-new-remote-root-normalizer-v2131.ps1
GREEN synology-git-backend-new-section-summary.ps1
GREEN synology-git-backend-pull-autostash-v2170.ps1
GREEN synology-git-backend-read-ref-v2200.ps1
GREEN synology-git-backend-rebase-continue-v2180.ps1
GREEN synology-git-backend-spec-gate-no-new.ps1
GREEN upload-guard-behavior.ps1
GREEN upload-guard-runner-scope.ps1
GREEN upload-guard-static.ps1
GREEN upstream-baseline-behavior.ps1
GREEN upstream-baseline-static.ps1
GREEN version-above-baseline.ps1
SELF-TESTS: run=28 green=28 red=0
SELF-TESTS-EXIT: 0
```
exit=0
- PROJECT-RUN-MARK: resume at=2026-11-02T18:20:41+08:00

Label: baseline-offline
Recorded command: powershell -NoProfile -ExecutionPolicy Bypass -File C:/Users/rumilu/.claude/agent-space-rumi/skill/synology-git-backend/tests/run-offline.ps1
```text
GREEN audit-isolation.tests.ps1
GREEN check-asset-shape.tests.ps1
SKIP-LIVE check-remote-sync.tests.ps1
GREEN check-version-and-publish-scope.tests.ps1
GREEN completed-after-verification.tests.ps1
GREEN dryrun-contract.tests.ps1
GREEN hook-version-check.tests.ps1
GREEN identity-defaults.tests.ps1
SKIP-LIVE identity-defaults-live.tests.ps1
GREEN local-path-normalizer.tests.ps1
SKIP-LIVE merge-ff.tests.ps1
GREEN nas-rev-sync.tests.ps1
SKIP-LIVE nas-sync-actions.tests.ps1
GREEN offline-fixture.tests.ps1
GREEN paths-noise-sidecar.tests.ps1
GREEN permission-hook-call-form.tests.ps1
SKIP-LIVE publish-dir-prefix-nested.tests.ps1
SKIP-LIVE publish-many-paths.tests.ps1
SKIP-LIVE publish-pull-autostash.tests.ps1
SKIP-LIVE publish-staged-deletion.tests.ps1
SKIP-LIVE publish-temp-worktree.tests.ps1
GREEN push-files-archive-plan.tests.ps1
SKIP-LIVE read-ref.tests.ps1
SKIP-LIVE rebase-continue.tests.ps1
GREEN remote-root-normalizer.tests.ps1
SKIP-LIVE remove-prune-and-write-verify.tests.ps1
GREEN result-contract.tests.ps1
GREEN retry-idempotent.tests.ps1
GREEN retry-paths-state-first.tests.ps1
SKIP-LIVE sidecar-free-upload.tests.ps1
GREEN check-sgb-spec.tests.ps1
GREEN ssh-failclosed.tests.ps1
GREEN two-hop-failure.tests.ps1
SKIP-LIVE upload-guard.tests.ps1
GREEN verify-nasrev.tests.ps1
OFFLINE-TESTS: run=21 green=21 red=0 skipped-live=14
OFFLINE-TESTS-EXIT: 0
```
exit=0

Label: baseline-consistency
Recorded command: powershell -NoProfile -ExecutionPolicy Bypass -File C:/Users/rumilu/.claude/skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath C:/Users/rumilu/.claude/agent-space-rumi/project/synology-agent-script-maintain
```text
(no output)
```
exit=0

Label: branch-behavior
Recorded command: powershell -NoProfile -ExecutionPolicy Bypass -File C:/Users/rumilu/.claude/agent-space-rumi/skill/synology-git-backend/tests/self/realign-main-tree-behavior.ps1
```text
PASS: realign-main-tree proof behaves
```
exit=0

Label: branch-static-v2270
Recorded command: powershell -NoProfile -ExecutionPolicy Bypass -File C:/Users/rumilu/.claude/agent-space-rumi/skill/synology-git-backend/tests/self/synology-git-backend-realign-main-tree-v2270.ps1
```text
PASS: realign-main-tree registered and documented, v2.27.0
```
exit=0

Label: branch-version
Recorded command: powershell -NoProfile -ExecutionPolicy Bypass -File C:/Users/rumilu/.claude/agent-space-rumi/skill/synology-git-backend/tests/self/version-above-baseline.ps1
```text
PASS: backend 2.27.0, wrapper 1.4.0, all versions consistent
```
exit=0

Label: branch-dryrun-contract
Recorded command: powershell -NoProfile -ExecutionPolicy Bypass -File C:/Users/rumilu/.claude/agent-space-rumi/skill/synology-git-backend/tests/dryrun-contract.tests.ps1
```text
PASS table covers every $mutatingActions member
PASS write (blocked): state before == after (NAS tree/index/refs, upstream refs, clone, lock)
PASS write (blocked): no write-type remote command and no scp
PASS write (blocked): last output line is JSON with all 12 fields
PASS write (blocked): result action is write
PASS write: blocked exits non-zero, BLOCKED, DRYRUN_UNSUPPORTED, names a safe next action
PASS remove (rehearsal): state before == after (NAS tree/index/refs, upstream refs, clone, lock)
PASS remove (rehearsal): no write-type remote command and no scp
PASS remove (rehearsal): last output line is JSON with all 12 fields
PASS remove (rehearsal): result action is remove
PASS remove: rehearsal exits 0, COMPLETED, DRYRUN_OK, nothing published, no side effects, no commit
PASS remove: rehearsal prints the plan (DRY RUN)
PASS move (rehearsal): state before == after (NAS tree/index/refs, upstream refs, clone, lock)
PASS move (rehearsal): no write-type remote command and no scp
PASS move (rehearsal): last output line is JSON with all 12 fields
PASS move (rehearsal): result action is move
PASS move: rehearsal exits 0, COMPLETED, DRYRUN_OK, nothing published, no side effects, no commit
PASS move: rehearsal prints the plan (DRY RUN)
PASS publish (rehearsal): state before == after (NAS tree/index/refs, upstream refs, clone, lock)
PASS publish (rehearsal): no write-type remote command and no scp
PASS publish (rehearsal): last output line is JSON with all 12 fields
PASS publish (rehearsal): result action is publish
PASS publish: rehearsal exits 0, COMPLETED, DRYRUN_OK, nothing published, no side effects, no commit
PASS publish: rehearsal prints the plan (DRY RUN)
PASS archive-plan (blocked): state before == after (NAS tree/index/refs, upstream refs, clone, lock)
PASS archive-plan (blocked): no write-type remote command and no scp
PASS archive-plan (blocked): last output line is JSON with all 12 fields
PASS archive-plan (blocked): result action is archive-plan
PASS archive-plan: blocked exits non-zero, BLOCKED, DRYRUN_UNSUPPORTED, names a safe next action
PASS revert-and-sync (rehearsal): state before == after (NAS tree/index/refs, upstream refs, clone, lock)
PASS revert-and-sync (rehearsal): no write-type remote command and no scp
PASS revert-and-sync (rehearsal): last output line is JSON with all 12 fields
PASS revert-and-sync (rehearsal): result action is revert-and-sync
PASS revert-and-sync: rehearsal exits 0, COMPLETED, DRYRUN_OK, nothing published, no side effects, no commit
PASS revert-and-sync: rehearsal prints the plan (DRY RUN)
PASS push-files (blocked): state before == after (NAS tree/index/refs, upstream refs, clone, lock)
PASS push-files (blocked): no write-type remote command and no scp
PASS push-files (blocked): last output line is JSON with all 12 fields
PASS push-files (blocked): result action is push-files
PASS push-files: blocked exits non-zero, BLOCKED, DRYRUN_UNSUPPORTED, names a safe next action
PASS delete-branch (blocked): state before == after (NAS tree/index/refs, upstream refs, clone, lock)
PASS delete-branch (blocked): no write-type remote command and no scp
PASS delete-branch (blocked): last output line is JSON with all 12 fields
PASS delete-branch (blocked): result action is delete-branch
PASS delete-branch: blocked exits non-zero, BLOCKED, DRYRUN_UNSUPPORTED, names a safe next action
PASS write-commit (blocked): state before == after (NAS tree/index/refs, upstream refs, clone, lock)
PASS write-commit (blocked): no write-type remote command and no scp
PASS write-commit (blocked): last output line is JSON with all 12 fields
PASS write-commit (blocked): result action is write-commit
PASS write-commit: blocked exits non-zero, BLOCKED, DRYRUN_UNSUPPORTED, names a safe next action
PASS remove-commit (rehearsal): state before == after (NAS tree/index/refs, upstream refs, clone, lock)
PASS remove-commit (rehearsal): no write-type remote command and no scp
PASS remove-commit (rehearsal): last output line is JSON with all 12 fields
PASS remove-commit (rehearsal): result action is remove-commit
PASS remove-commit: rehearsal exits 0, COMPLETED, DRYRUN_OK, nothing published, no side effects, no commit
PASS remove-commit: rehearsal prints the plan (DRY RUN)
PASS nas-commit-native (rehearsal): state before == after (NAS tree/index/refs, upstream refs, clone, lock)
PASS nas-commit-native (rehearsal): no write-type remote command and no scp
PASS nas-commit-native (rehearsal): last output line is JSON with all 12 fields
PASS nas-commit-native (rehearsal): result action is nas-commit-native
PASS nas-commit-native: rehearsal exits 0, COMPLETED, DRYRUN_OK, nothing published, no side effects, no commit
PASS nas-commit-native: rehearsal prints the plan (DRY RUN)
PASS sync-upload-ahead (blocked): state before == after (NAS tree/index/refs, upstream refs, clone, lock)
PASS sync-upload-ahead (blocked): no write-type remote command and no scp
PASS sync-upload-ahead (blocked): last output line is JSON with all 12 fields
PASS sync-upload-ahead (blocked): result action is sync-upload-ahead
PASS sync-upload-ahead: blocked exits non-zero, BLOCKED, DRYRUN_UNSUPPORTED, names a safe next action
PASS rebase-continue (blocked): state before == after (NAS tree/index/refs, upstream refs, clone, lock)
PASS rebase-continue (blocked): no write-type remote command and no scp
PASS rebase-continue (blocked): last output line is JSON with all 12 fields
PASS rebase-continue (blocked): result action is rebase-continue
PASS rebase-continue: blocked exits non-zero, BLOCKED, DRYRUN_UNSUPPORTED, names a safe next action
PASS merge-ff (blocked): state before == after (NAS tree/index/refs, upstream refs, clone, lock)
PASS merge-ff (blocked): no write-type remote command and no scp
PASS merge-ff (blocked): last output line is JSON with all 12 fields
PASS merge-ff (blocked): result action is merge-ff
PASS merge-ff: blocked exits non-zero, BLOCKED, DRYRUN_UNSUPPORTED, names a safe next action
PASS realign-main-tree (blocked): state before == after (NAS tree/index/refs, upstream refs, clone, lock)
PASS realign-main-tree (blocked): no write-type remote command and no scp
PASS realign-main-tree (blocked): last output line is JSON with all 12 fields
PASS realign-main-tree (blocked): result action is realign-main-tree
PASS realign-main-tree: blocked exits non-zero, BLOCKED, DRYRUN_UNSUPPORTED, names a safe next action
PASS fetch-upstream-ref (rehearsal): state before == after (NAS tree/index/refs, upstream refs, clone, lock)
PASS fetch-upstream-ref (rehearsal): no write-type remote command and no scp
PASS fetch-upstream-ref (rehearsal): last output line is JSON with all 12 fields
PASS fetch-upstream-ref (rehearsal): result action is fetch-upstream-ref
PASS fetch-upstream-ref: rehearsal exits 0, COMPLETED, DRYRUN_OK, nothing published, no side effects, no commit
PASS fetch-upstream-ref: rehearsal prints the plan (DRY RUN)
PASS control: a real remove changes the snapshot (the comparison can discriminate)
PASS
```
exit=0

Label: branch-live-rm
Recorded command: powershell -NoProfile -ExecutionPolicy Bypass -File C:/Users/rumilu/.claude/agent-space-rumi/skill/synology-git-backend/tests/realign-main-tree.tests.ps1
```text
--- RM1 superseded local commits
--- RM2 unsuperseded local commit
--- RM3 detached HEAD
--- RM4 dirty tracked file
--- RM5 untracked file preserved
--- RM6 already at upstream tip
GREEN: all scenarios passed
```
exit=0
- 2026-11-02 execute-division (inside /project-run, nobody asked): Reuse: no existing asset covers it; the action extends `synology-git-backend.ps1` (SPEC 2 principle 1) and its pure proof function lives in the existing `upstream-baseline.ps1`. Plan and Divide: the work is one unit, so one branch `b1` (execute-target baseline `47ffb8f`): action + proof function + three tests + SKILL/README/SPEC sync. Dispatch: b1 goes to execute-item, context `exec-20261102-sgb-realign-main-tree-b1`, 39 items = `b1` (covers plan-result#0..7, verified by `verify.ps1`) plus 38 README bullet coverage items from the Coverage pass (checked by `verify-readme.ps1`; only README bullets 2 and 10, the action count and the version sync, may change and must name `realign-main-tree`).
- 2026-11-02 baseline result (records above, labels baseline-self-tests / baseline-offline / baseline-consistency): SELF-TESTS run=28 green=28 red=0; OFFLINE-TESTS run=21 green=21 red=0; consistency script no findings, exit=0. No baseline red. After-change (labels after-self-tests-clean / after-run-offline-clean): SELF-TESTS run=30 green=30 red=0, SELF-TESTS-EXIT 0; OFFLINE-TESTS exit=0. The two reds seen earlier in after-self-tests-rerun came from two stale run-offline processes running at the same time and writing fixtures; they were stopped and the clean rerun is green.
- 2026-11-02 RED/GREEN honesty note: the implementation and its tests were written before the execute-item context, so the item-level RED is shown afterwards: `verify.ps1` on a git worktree of `47ffb8f` (no implementation) printed 9 `RED:` lines and exited 1 (missing tests, header and describe not 2.27.0, SKILL.md version, SKILL.md and README lacking `realign-main-tree`, SPEC row missing), and `verify-readme.ps1 -Index 2` and `-Index 10` exited 1 on that tree; the 36 other coverage items had their artifact absent before creation (structural RED). The behavior test itself was seen RED (CommandNotFound) before the proof function existed, see the record above. On the working tree `verify.ps1` printed GREEN (exit 0) and all 38 `cov` scripts exited 0.
- Machine COMPLETE record (~/.claude/executions/_audit.log): 2026-11-02T10:45:00Z	exec-20261102-sgb-realign-main-tree-b1	COMPLETE	items=39	user_prompt_hash=ba1cad0b

Label: references
Recorded command: powershell -NoProfile -ExecutionPolicy Bypass -File C:/Users/rumilu/.claude/skills/project-run/script/check-references.ps1 -RepoRoot C:/Users/rumilu/.claude/agent-space-rumi -Paths skill/synology-git-backend/synology-git-backend.ps1,skill/synology-git-backend/upstream-baseline.ps1,skill/synology-git-backend/SKILL.md,skill/synology-git-backend/README.md,skill/synology-git-backend/tests/dryrun-contract.tests.ps1,skill/synology-git-backend/tests/realign-main-tree.tests.ps1,skill/synology-git-backend/tests/self/realign-main-tree-behavior.ps1,skill/synology-git-backend/tests/self/synology-git-backend-realign-main-tree-v2270.ps1,project/synology-agent-script-maintain/Synology-git-backend-SPEC.md
```text
README.md: Already a pro? Just edit this README.md and make it your own. Want to make it easy? [Use the template at the bottom](#editing-this-readme)!
commands/auto-project-run.md: 3. ?????? asset ? `README.md`/`SKILL.md`(??? command ?)?
commands/auto-project-run.md: - ???????????? fresh subagent ??,????(simply-check ? `SKILL.md`?targets?sources),????;?? subagent ?????? item,?? item ?????? session ?????,??????? review-8?
commands/auto-project-run.md: ? `python3 skill/auto-project-run/script/list_runnable.py <?????> [--base <???>]`,?????item ?????????????(????? `skill/auto-project-run/SKILL.md`)????? item ??????? `- [ ]` ?????????`RUNNABLE-COUNT 0` ??? run-8,??? `RUNNABLE` ??(2026-10-30 ??????????/?? 1 ?????????,??? `skill/auto-project-run/USER-PROMPT.md`)?
commands/auto-project-run.md: 1. `STATE.md`/`README.md` ?????????(?? `AGENT-ENVIRONMENT-ARCHITECTURE.md`)?
commands/auto-project-run.md: 3. ?????? asset ? `README.md`/`SKILL.md`(??? command ?)?
commands/auto-project-run.md: ?????????,?????????(????????????)????????????????? review-0 ???????(?? `STATE.md` ???????`README.md`?`TARGET.md`)?
commands/auto-project-run.md: - **?????,?????????**(??????????????? `STATE.md` ??????/`README.md`):??????
commands/close-check-rumi.md: - NAS ???????????????? ? ? NAS ??? `git commit -m <msg> --only -- <?????>` ? commit ????,? `push` ???,??? `synology-git-backend.ps1` wrapper(???? git-bash ??????????);?????????? WIP ??? `pull --rebase`,push ?????????
commands/close-check-rumi.md: 1. ?? `skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath <?????> -FixOrphan`????????,??? ORPHANED ???????(??,?????????),??? `FIXED: <path>`;?? `README.md` ? `_` ?????
commands/memory-consolidate.md: | SKILL | ???????????/??????,??????? SKILL(? `~/.claude/skills/*/SKILL.md` ? agent-space-rumi?agent-framework ? `skill/`) | ??? SKILL ? SKILL.md;??? `asset-set` SKILL(??? SKILL.md??????? wiki) |
commands/sgb-spec-gate.md:    Baseline mode: add `-BaselineFile "<skill-root>\tests\spec-gate\baseline-subjects.txt"`. The script then prints `NEW <check-id> <subject>` for a violation the baseline does not list and `STALE <check-id> <subject>` for a baseline entry that no longer occurs; exit 3 = NEW, exit 4 = STALE only, exit 1 = only baselined violations remain, exit 0 = none remain, exit 2 = usage error. Run it with the baseline before publishing any change to `synology-git-backend.ps1`; the baseline file may only shrink.
commands/sgb-spec-gate.md: description: Check synology-git-backend against Synology-git-backend-SPEC.md - run the mechanical script, then answer sgb-2..9 yes/no with evidence.
project/space-install/README.md:   `agent-workspace-maintain` ????,???? `README.md`)
project/synology-agent-script-maintain/README.md: - `synology-git-backend` ??????????? `Synology-git-backend-SPEC.md`(Synology Git Publish Contract)??;?? backend ???????(2026-10-20 ??)
skill/auto-project-run/SKILL.md: python3 script/check_archive_prefixes.py [--asset-set <SKILL.md>] [--script <archive_item.py>]
skill/auto-project-run/SKILL.md: Compares the prefixes in [[asset-set]] SKILL.md section 1 "Archive-only prefixes" (default: the installed [[asset-set]] SKILL.md) with `ARCHIVE_PREFIXES` in `archive_item.py`. Exit 0 `OK:`; 1 `DRIFT:` (sets differ); 3 `CANNOT PARSE:`. `/auto-project-run` step 2 runs it before archiving. Upstream: [[asset-set]] v0.27.0 section 1.
skill/auto-project-run/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/auto-project-run/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/close-check-rumi-scan/README.md: - ?? item ????,??? `RESULT<TAB>??<TAB>??`,?????;`README.md`????????? `.md` ??? item?
skill/close-check-rumi-scan/SKILL.md: 1. Read `README.md` to confirm what "done" looks like.
skill/close-check-rumi-scan/SKILL.md: - Reads every `*.md` in `<items-dir>` except `README.md` and names starting with `_`.
skill/close-check-rumi-scan/SKILL.md: - An item is enforced when its name is `close-check-rumi-item-<YYYYMMDD-HHMMSS>-<4hex>-<slug>.md` with a timestamp at or after the cutoff (default `20261021-000000`, `--from` overrides it). Every other `*.md` (legacy numbering, older timestamps, `README.md`, names starting with `_`) is skipped and only counted. `--only` limits the candidates to the named files.
skill/close-check-rumi-scan/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/close-check-rumi-scan/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/permission-lifecycle/README.md: - ? asset ? asset-set ??? functional kind,??????? `README.md`/`USER-PROMPT.md`/`SKILL.md`(2026-09-30 ????);?? `CHANGELOG.md`/`PURPOSE.md` ?????(2026-09-30),??????? `SKILL.md` frontmatter + git history,???? CHANGELOG;????????? `USER-PROMPT.md`????????????/???????????????? `SKILL.md`,???????????(PS ???? CJK ???? `WriteAllText`+UTF8 no BOM,?? `Set-Content` ? CP950 ?? mojibake)????? LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`?
skill/permission-lifecycle/README.md: - ?? hook ???I/O ???CLI ????????????????? `SKILL.md`?
skill/permission-lifecycle/README.md: - ? asset ? asset-set ??? functional kind,??????? `README.md`/`USER-PROMPT.md`/`SKILL.md`(2026-09-30 ????);?? `CHANGELOG.md`/`PURPOSE.md` ?????(2026-09-30),??????? `SKILL.md` frontmatter + git history,???? CHANGELOG;????????? `USER-PROMPT.md`????????????/???????????????? `SKILL.md`,???????????(PS ???? CJK ???? `WriteAllText`+UTF8 no BOM,?? `Set-Content` ? CP950 ?? mojibake)????? LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`?
skill/permission-lifecycle/SKILL.md: **Migration background** (v1.6.0): before v1.5.4 this section had a built-in Script Gateway SOP + an "add a rule vs. wrap a script" decision table. On 2026-08-02 a diagnostic pass over the exec-log's 384 entries and 14 `[NO RULE]` entries found **zero candidates matching "dynamic -> wrap in script"** -- every dynamic pattern had already been pre-processed by asset-governance into a `.ps1`/`.exe` asset (`synology-git-backend.ps1`, `asset-governance-workflow.ps1`, `claude-allow-click.exe`, ...). What was left on the permission-lifecycle side was either "already a script but without blanket-rule coverage" or a "fixed CLI" -- both just need a rule added, so 你's provisions had no remaining use. Moving the section out lets each asset own a single responsibility.
skill/permission-lifecycle/SKILL.md: | (a) Raw ssh git write against `git.synology.inc` (`rumilu/claude-skills`) | `ssh` + `git.synology.inc` (quote-stripped scan) **and** `rumilu` + `commit\|push\|receive-pack` (raw, unstripped command) | Use `synology-git-backend.ps1 -Action write` / `push-files` instead -- raw ssh writes bypass its taxonomy check, stale-baseline guard, and mutex-lock atomicity. (The existing git-guard hook deliberately exempts `rumilu/` per Q2; this is a separate, narrower rule, not a modification of that one.) |
skill/permission-lifecycle/SKILL.md: **Rule (b) standing exemption (v1.22.0, user ruling 2026-10-16)**: a `synology-git-backend.ps1` call whose `-RemoteRoot` is `/home/jenkins/agent-workspace` or `/home/jenkins/agent-space-rumi` may carry `-Force` without the in-chat keyword (`Test-StandingForceAuth`, repo list `$StandingForceRepos` in the hook). It applies only when `-Force` occurs exactly once in the whole command, inside the backend call's own segment (the text after the script token, cut at `;`, `|`, `&&` or a newline), and that segment has exactly one `-RemoteRoot` naming an allowed repo; any other shape falls back to the keyword check. Each pass appends one `whitelist-log.jsonl` entry with `whitelistReason` `synology-git-backend-standing-auth`, so `whitelist-log-groups` shows how often it fires. The agent still checks the baseline criterion (remote head == local parent and remote file hashes == parent blobs) before using `-Force`; the exemption only removes the per-publish keyword turn. Other repos (agent-framework, agent-knowledge, ...) keep the keyword requirement.
skill/permission-lifecycle/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for this session.
skill/permission-lifecycle/SKILL.md: 1. Read `README.md` -- confirm the goal bullets are satisfied.
skill/permission-lifecycle/archive/v1.1.0/README.md: 2. ? SKILL.md ??C. ?????????
skill/permission-lifecycle/archive/v1.2.0/README.md: 1. ?? `permission-lifecycle` SKILL,? SKILL.md?低 ???????
skill/permission-lifecycle/archive/v1.2.0/README.md: ?? hook ???I/O ?????????? `SKILL.md`?
skill/permission-lifecycle/archive/v1.2.1/README.md: 1. ?? `permission-lifecycle` SKILL,? SKILL.md?低 ???????
skill/permission-lifecycle/archive/v1.2.1/README.md: ?? hook ???I/O ?????????? `SKILL.md`?
skill/permission-lifecycle/archive/v1.3.0/README.md: 1. ?? `permission-lifecycle` SKILL,? SKILL.md?低 ???????
skill/permission-lifecycle/archive/v1.3.0/README.md: ?? hook ???I/O ?????????? `SKILL.md`?
skill/permission-lifecycle/archive/v1.6.2/README.md: > v1.6.0 ???Script Gateway????(??????? script)??? [[asset-governance]] create-flow--?????????????SKILL.md 你 ??? pointer?
skill/permission-lifecycle/archive/v1.6.2/README.md: 1. ?? `permission-lifecycle` SKILL,? SKILL.md?低 ???????
skill/permission-lifecycle/archive/v1.6.2/README.md: ?? hook ???I/O ?????????? `SKILL.md`?
skill/permission-lifecycle/archive/v1.6.2/SKILL.md: **????**(v1.6.0):v1.5.4 ????? Script Gateway SOP + ?? rule vs ? script?????2026-08-02 ?? exec-log 384 ??`[NO RULE]` 14 ?,**??????? script??????**--???? pattern ??? asset-governance ????? `.ps1`/`.exe` ??(`synology-git-backend.ps1`?`asset-governance-workflow.ps1`?`claude-allow-click.exe` .),permission-lifecycle ?????????? script ?? blanket rule ??????? CLI?,? rule ??,你 ????????????????????
skill/permission-lifecycle/archive/v1.7.0/README.md: > v1.6.0 ???Script Gateway????(??????? script)??? [[asset-governance]] create-flow--?????????????SKILL.md 你 ??? pointer?
skill/permission-lifecycle/archive/v1.7.0/README.md: 1. ?? `permission-lifecycle` SKILL,? SKILL.md?低 ???????
skill/permission-lifecycle/archive/v1.7.0/README.md: ?? hook ???I/O ?????????? `SKILL.md`?
skill/permission-lifecycle/archive/v1.7.0/SKILL.md: **????**(v1.6.0):v1.5.4 ????? Script Gateway SOP + ?? rule vs ? script?????2026-08-02 ?? exec-log 384 ??`[NO RULE]` 14 ?,**??????? script??????**--???? pattern ??? asset-governance ????? `.ps1`/`.exe` ??(`synology-git-backend.ps1`?`asset-governance-workflow.ps1`?`claude-allow-click.exe` .),permission-lifecycle ?????????? script ?? blanket rule ??????? CLI?,? rule ??,你 ????????????????????
skill/synology-agent-script/README.md: - skills-delete performs the asset-set-mandated archive flow (remote tar.gz to 08-archive/skill/, original path removed, committed, pushed) through synology-git-backend.ps1's `write` (archive upload, independent call) + `remove-commit` (original path removal and commit+push, atomic within a single remote-lock hold) actions -- see SKILL.md "skills-delete implementation note" for why write stays a separate call and what the prior three-step (write/remove/publish) design's failure gap was
skill/synology-agent-script/README.md: - All actions share a single config file; synology-git-backend.ps1 handles SSH transport
skill/synology-agent-script/README.md: - skills-delete performs the asset-set-mandated archive flow (remote tar.gz to 08-archive/skill/, original path removed, committed, pushed) through synology-git-backend.ps1's `write` (archive upload, independent call) + `remove-commit` (original path removal and commit+push, atomic within a single remote-lock hold) actions -- see SKILL.md "skills-delete implementation note" for why write stays a separate call and what the prior three-step (write/remove/publish) design's failure gap was
skill/synology-agent-script/SKILL.md: description: Unified agent CLI for general local file operations on this machine (skills-* / memory-* / archive-move / guarded-replace / git-sync-* actions). Split out of synology-git-tools -- git-* and todo-* responsibilities live elsewhere (synology-git-backend.ps1 directly, or script-steward.ps1). Boundary: this script owns local file manipulation and plain (non-git) file transfer to NAS shares, plus the local-clone-vs-NAS sync orchestration (git-sync-*) that calls into the backend for its NAS-side leg; synology-git-backend.ps1 owns the git/ssh-backed mutations themselves. The two collaborate (e.g. skills-delete and git-sync-* both call into the backend) but don't duplicate each other's scope.
skill/synology-agent-script/SKILL.md: a plain UNC network-share path -- no git/ssh, no synology-git-backend.ps1
skill/synology-agent-script/SKILL.md: asset's boundary (synology-git-backend.ps1 owns anything that needs a
skill/synology-agent-script/SKILL.md: the original path, commit, push) through `synology-git-backend.ps1`'s
skill/synology-agent-script/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-agent-script.ps1` and its actions below; this SKILL.md is the entry map, not the runtime.
skill/synology-agent-script/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for the current session.
skill/synology-agent-script/SKILL.md: 2. If the current task conflicts with `README.md` bullets, stop and clarify with the user before proceeding.
skill/synology-agent-script/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/synology-agent-script/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/synology-git-backend/README.md: - ?? script ??(class: script),??? `synology-git-backend.ps1`,?? SSH ? Jenkins host ?? git working tree ??? git ??,?? `asset-storage-path` SKILL ? synology-git backend ??
skill/synology-git-backend/README.md: - `synology-git-backend.ps1` ?? 27 ?????(status / read / write / list / remove / move / publish / describe / rev-parse / diff-paths / find / grep / log / archive-plan / revert-and-sync / push-files / verify-published / delete-branch / write-commit / remove-commit / nas-rev-sync / nas-commit-native / sync-upload-ahead / rebase-continue / merge-ff / fetch-upstream-ref / realign-main-tree),???????? baseline-guard(`remove`/`remove-commit`/`nas-commit-native` ??--????????? commit ?? dirty ?????,?????????blob ?????,??? SKILL.md ??)
skill/synology-git-backend/README.md: - v2.21.0 ?? Upstream baseline rule:???????????????????????????? commit(fetch ?? `<upstream remote>/<branch>`,??? sha)???,?? NAS ????? clone ????--`sync-upload-ahead -TempWorktree` ??????????,peer ??????????????(1) `verify-published -Commit <sha>`(`-Commit` ???)? fetch ??,???? commit(????? HEAD)??????,??????????? commit ????;??????????????:`NOT PUSHED TO UPSTREAM`(????? commit??????)? `MAIN TREE LAGS UPSTREAM`(????????? commit,?? sha);?????????(fail closed)?(2) `rev-parse`/`log`/`diff-paths` ???? fetch ??? tip ???,`-Ref <ref|sha>` ???(`-Ref HEAD` ?????)?(3) ??? `fetch-upstream-ref [-LocalRepo <clone>] [-BranchName <b>] [-Commit <sha>] [-DryRun]` ?????? clone(????????????):??? tip ???? ref `refs/sgb/upstream/<remote>/<branch>`,????index?HEAD??????;`-DryRun` ?????clone ? `origin` ?? NAS ??(v2.25.0),??? NAS ??????? tip ????? tip ??:??????? 0 ???? `MAIN TREE LAGS UPSTREAM` ??? `merge-ff -BranchName origin/<branch>`(? `git fetch origin`),?? ref ????? sha;?????? `NOT PUSHED TO UPSTREAM`;???? tip ? fail closed?(4) `-TempWorktree` ??????? `PUBLISHED sha: <sha>` ??????????? `upstream-baseline.ps1`;?? `tests/self/upstream-baseline-behavior.ps1`(?? git repo??? bare ??)? `tests/self/upstream-baseline-static.ps1`
skill/synology-git-backend/README.md: - ?????? [[asset-set]] v0.9+ functional-kind ??(README.md / USER-PROMPT.md / SKILL.md),??? CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md(git history ? audit trail;caveat ????? LLM wiki,asset-set v0.8.0 ? KNOWLEDGE.md ??)
skill/synology-git-backend/README.md: - `synology-git-backend.ps1` ?? 27 ?????(status / read / write / list / remove / move / publish / describe / rev-parse / diff-paths / find / grep / log / archive-plan / revert-and-sync / push-files / verify-published / delete-branch / write-commit / remove-commit / nas-rev-sync / nas-commit-native / sync-upload-ahead / rebase-continue / merge-ff / fetch-upstream-ref / realign-main-tree),???????? baseline-guard(`remove`/`remove-commit`/`nas-commit-native` ??--????????? commit ?? dirty ?????,?????????blob ?????,??? SKILL.md ??)
skill/synology-git-backend/README.md: - Header ???`describe` ??? `version`?SKILL.md frontmatter `version` ??????;?????????? v2.27.0(v2.27.0:?? `realign-main-tree`--??? NAS ????,? commit ???????? commit ?????????? blob ?????? tip,?????????,?? `tests/self/realign-main-tree-behavior.ps1`?`tests/realign-main-tree.tests.ps1`;v2.26.0:? `-BaseCommit` ????????????? `.basehash` sidecar,? sidecar?sidecar ?????? sidecar ?????,??? `tests/sidecar-free-upload.tests.ps1`;??? v2.25.0 ? `fetch-upstream-ref` ? `merge-ff` ??????? tip:NAS ???????? `MAIN TREE LAGS UPSTREAM`,`merge-ff` ? HEAD ????;??? v2.24.1 ? SPEC gate ????:?????????????(revert-and-sync?rebase-continue?merge-ff?delete-branch ????? ALREADY_SYNCED,detached push ? temp-worktree ???????),push ???????? tip ???? PARTIAL / PUBLISHED_UNVERIFIED ?? COMPLETED,SKILL.md ? `-Force` ? COMPLETED ????,?? permission hook ??????;v2.24.0 ????????:??????? claude-skills repo ? taxonomy rule engine ? auto-skill-sync ???companion ?????? `archive/`?SKILL.md ?? action ???,? action ????;publish ? pull ??? AC5 ????? `--autostash`(?? v2.17.0/v2.18.1 ????????);v2.23.0 ? `sync-upload-ahead` ?????,? FileMap ? `local` ???? clone ????????????? blob ??? commit ?????(? `RESTORED:`),blob ???? `LEFT:` ??,??????? clone ????????????,?? `tests/self/publish-restore-local-copy.ps1`;v2.22.1 ?? `fetch-upstream-ref` ??? config.json??????????????????:local-only ????? config ??,?? action ????,?? `tests/self/fetch-upstream-ref-no-identity-config.ps1`;v2.22.0 ?? Upload guard(????);v2.21.0 ?? Upstream baseline rule(????);v2.20.0 ?? `read -Ref`:`-Action read -Ref <ref>` ??? ref ? commit ??????????? baseline,?????;v2.19.0 ?? `merge-ff`:NAS ???????,? `git merge --ff-only` ? NAS ???(???)?? fetch ???(`origin/<????>`)???????,? push;???detached HEAD???????? HEAD ??????;`delete-branch` ??????? NAS ???????????????;?? `tests/merge-ff.tests.ps1`(live NAS ??? repo);v2.18.1 ? `rebase-continue` ????:?????????? push ???,? publish ? pull ??(`pull --rebase --autostash`)??????,???????? rebase ????????,???????;?? rebase ???? commit ?????????? `-Paths`;?? `tests/rebase-continue.tests.ps1` R5/R6;v2.18.0 ?? `rebase-continue`:NAS ?????? rebase ???,?? `write` ??????,???????;`-Paths` ???????????????????????,?? `git add`+`rebase --continue`+???? push,??????????? ssh?;?? `tests/rebase-continue.tests.ps1`(live NAS ??? repo);v2.17.1 ????:SKILL.md ?? Bash ??????--??? `powershell -NoProfile -File "<??>" -Action ...` ??????,??????+`-Command "& $backend"`??? `export MSYS_NO_PATHCONV` ??,?????? `-File` allow rule,????? allow rule;?? `tests/self/synology-git-backend-call-convention-v2171.ps1`;v2.17.0 ? publish ? pull ???? `git pull --rebase --autostash origin <????>`:peer session ? unstaged/staged ?????? `cannot pull with rebase: You have unstaged changes`,?? `branch.<n>.merge` ???? `Cannot rebase onto multiple branches`;push ???????(? `-SkipRebase`/staged ????? rebase ?,??????? origin);detached HEAD ????? origin ????????? `--autostash` ?? WARNING;autostash ????????? stash ?? WARNING?commit ????;peer ??? staged ???? autostash ????? unstaged(????????,?? index ????? add);`-SkipRebase` ?? pull ?????;?? `tests/publish-pull-autostash.tests.ps1`(live NAS ??? repo);v2.16.0 ??????????:`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` ???? `identity-defaults.ps1` ? `Resolve-IdentityDefaults` ? backend ??? `%APPDATA%\synology-git-backend\config.json`(`remoteHost`/`port`/`sshUser`/`sshKey`;???? `SGB_CONFIG_PATH` ?????)??,?????????????? config;????????;`-RemoteRoot` ???? config ??????;config ????????????????????;?? `tests/identity-defaults.tests.ps1`(??)? `tests/identity-defaults-live.tests.ps1`(live,? NAS ? /tmp/sgb-* ??? repo ?????????,NAS ???? SKIP);v2.15.0(v2.15.0 ?? opt-in `sync-upload-ahead -TempWorktree`:NAS ???????????????? detached worktree ??;???????/?????????;`-SkipRebase` ???????NAS ??????? origin ???? pull(`read`/`verify-published`/`diff-paths`/`nas-rev-sync` ?????????)?dirty probe ?? worktree ??? TOCTOU ???? peer ?? `.git` ? ref/worktree ??????;???? `publish-tempworktree-audit.log` ? `-AuditLogPath`;wrapper ??? `-Force`;??????;v2.14.1 ? publish ?? `-Paths` ??;v2.14.0 ? `remove`/`remove-commit` ???????????`write`/`write-commit` ???????????;v2.12.0 ?? `nas-rev-sync`/`nas-commit-native`/`sync-upload-ahead` ????? bump;v2.13.0 ? publish ? staged ??/rename ?????;v2.13.1 ? Git Bash `-RemoteRoot` ??? MSYS ???????;v2.13.2 ? Git Bash ?????? `/c/...` ??? `C:\...`)
skill/synology-git-backend/README.md: - MEMORY `[[reference-asset-storage-path-synology-git-backend-script]]` ????????????;?????????? MEMORY slug ? 2026-10-02 ????????????? SKILL.md ? Related MEMORY slugs ???(??? SKILL.md ??????);???????????????????????
skill/synology-git-backend/README.md: - Action ???????(SPEC ? 4 ?;???????? SKILL.md?Action selection?):????? `write`?????+??+??? `write-commit`?????????? `remove-commit`???????? `push-files`????? NAS ??? commit ? `sync-upload-ahead`????????????? `publish -Paths`??????? `verify-published`??? NAS ???? `nas-rev-sync`;??? dirty files ????,`-IgnoreNoise` ? `-Force` ??????????????????,???????? `safe_next_action` ????,??? `-Force`??????? action ??? allow rule;??????? `published: true` ? `verified: true`??? `verify-published`(NAS ???? `nas-rev-sync`)???????????;????? `status: COMPLETED` ? action status(? action ???????),?????? completion claim:`COMPLETED` ? `published: false` ????????(dry-run rehearsal?`merge-ff`?`write` ?),push ???????? tip ?? `PARTIAL` / `PUBLISHED_UNVERIFIED`;`-Force` ???????(`.basehash` ?????`move` ???????`archive-plan` ????),??? upload-guard
skill/synology-git-backend/README.md: - Git Bash ???????? `export MSYS_NO_PATHCONV=1`/`MSYS2_ARG_CONV_EXCL='*'` ??(SKILL.md??????):`-RemoteRoot` ? MSYS ???? `Resolve-RemoteRoot` ????(v2.13.1+),?????? `-LocalFile`/`-MessageFile`/`-SshKey`/`-FileMapFile`/`-AuditLogPath` ??? `/c/...` ? `Resolve-LocalPath` ???? `C:\...`(v2.13.2+);?? `/tmp` ??? `-RemoteRoot` ??? `//tmp/...`
skill/synology-git-backend/README.md: - Header ???`describe` ??? `version`?SKILL.md frontmatter `version` ??????;?????????? v2.27.0(v2.27.0:?? `realign-main-tree`--??? NAS ????,? commit ???????? commit ?????????? blob ?????? tip,?????????,?? `tests/self/realign-main-tree-behavior.ps1`?`tests/realign-main-tree.tests.ps1`;v2.26.0:? `-BaseCommit` ????????????? `.basehash` sidecar,? sidecar?sidecar ?????? sidecar ?????,??? `tests/sidecar-free-upload.tests.ps1`;??? v2.25.0 ? `fetch-upstream-ref` ? `merge-ff` ??????? tip:NAS ???????? `MAIN TREE LAGS UPSTREAM`,`merge-ff` ? HEAD ????;??? v2.24.1 ? SPEC gate ????:?????????????(revert-and-sync?rebase-continue?merge-ff?delete-branch ????? ALREADY_SYNCED,detached push ? temp-worktree ???????),push ???????? tip ???? PARTIAL / PUBLISHED_UNVERIFIED ?? COMPLETED,SKILL.md ? `-Force` ? COMPLETED ????,?? permission hook ??????;v2.24.0 ????????:??????? claude-skills repo ? taxonomy rule engine ? auto-skill-sync ???companion ?????? `archive/`?SKILL.md ?? action ???,? action ????;publish ? pull ??? AC5 ????? `--autostash`(?? v2.17.0/v2.18.1 ????????);v2.23.0 ? `sync-upload-ahead` ?????,? FileMap ? `local` ???? clone ????????????? blob ??? commit ?????(? `RESTORED:`),blob ???? `LEFT:` ??,??????? clone ????????????,?? `tests/self/publish-restore-local-copy.ps1`;v2.22.1 ?? `fetch-upstream-ref` ??? config.json??????????????????:local-only ????? config ??,?? action ????,?? `tests/self/fetch-upstream-ref-no-identity-config.ps1`;v2.22.0 ?? Upload guard(????);v2.21.0 ?? Upstream baseline rule(????);v2.20.0 ?? `read -Ref`:`-Action read -Ref <ref>` ??? ref ? commit ??????????? baseline,?????;v2.19.0 ?? `merge-ff`:NAS ???????,? `git merge --ff-only` ? NAS ???(???)?? fetch ???(`origin/<????>`)???????,? push;???detached HEAD???????? HEAD ??????;`delete-branch` ??????? NAS ???????????????;?? `tests/merge-ff.tests.ps1`(live NAS ??? repo);v2.18.1 ? `rebase-continue` ????:?????????? push ???,? publish ? pull ??(`pull --rebase --autostash`)??????,???????? rebase ????????,???????;?? rebase ???? commit ?????????? `-Paths`;?? `tests/rebase-continue.tests.ps1` R5/R6;v2.18.0 ?? `rebase-continue`:NAS ?????? rebase ???,?? `write` ??????,???????;`-Paths` ???????????????????????,?? `git add`+`rebase --continue`+???? push,??????????? ssh?;?? `tests/rebase-continue.tests.ps1`(live NAS ??? repo);v2.17.1 ????:SKILL.md ?? Bash ??????--??? `powershell -NoProfile -File "<??>" -Action ...` ??????,??????+`-Command "& $backend"`??? `export MSYS_NO_PATHCONV` ??,?????? `-File` allow rule,????? allow rule;?? `tests/self/synology-git-backend-call-convention-v2171.ps1`;v2.17.0 ? publish ? pull ???? `git pull --rebase --autostash origin <????>`:peer session ? unstaged/staged ?????? `cannot pull with rebase: You have unstaged changes`,?? `branch.<n>.merge` ???? `Cannot rebase onto multiple branches`;push ???????(? `-SkipRebase`/staged ????? rebase ?,??????? origin);detached HEAD ????? origin ????????? `--autostash` ?? WARNING;autostash ????????? stash ?? WARNING?commit ????;peer ??? staged ???? autostash ????? unstaged(????????,?? index ????? add);`-SkipRebase` ?? pull ?????;?? `tests/publish-pull-autostash.tests.ps1`(live NAS ??? repo);v2.16.0 ??????????:`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` ???? `identity-defaults.ps1` ? `Resolve-IdentityDefaults` ? backend ??? `%APPDATA%\synology-git-backend\config.json`(`remoteHost`/`port`/`sshUser`/`sshKey`;???? `SGB_CONFIG_PATH` ?????)??,?????????????? config;????????;`-RemoteRoot` ???? config ??????;config ????????????????????;?? `tests/identity-defaults.tests.ps1`(??)? `tests/identity-defaults-live.tests.ps1`(live,? NAS ? /tmp/sgb-* ??? repo ?????????,NAS ???? SKIP);v2.15.0(v2.15.0 ?? opt-in `sync-upload-ahead -TempWorktree`:NAS ???????????????? detached worktree ??;???????/?????????;`-SkipRebase` ???????NAS ??????? origin ???? pull(`read`/`verify-published`/`diff-paths`/`nas-rev-sync` ?????????)?dirty probe ?? worktree ??? TOCTOU ???? peer ?? `.git` ? ref/worktree ??????;???? `publish-tempworktree-audit.log` ? `-AuditLogPath`;wrapper ??? `-Force`;??????;v2.14.1 ? publish ?? `-Paths` ??;v2.14.0 ? `remove`/`remove-commit` ???????????`write`/`write-commit` ???????????;v2.12.0 ?? `nas-rev-sync`/`nas-commit-native`/`sync-upload-ahead` ????? bump;v2.13.0 ? publish ? staged ??/rename ?????;v2.13.1 ? Git Bash `-RemoteRoot` ??? MSYS ???????;v2.13.2 ? Git Bash ?????? `/c/...` ??? `C:\...`)
skill/synology-git-backend/README.md: - Header ???`describe` ??? `version`?SKILL.md frontmatter `version` ??????;?????????? v2.27.0(v2.27.0:?? `realign-main-tree`--??? NAS ????,? commit ???????? commit ?????????? blob ?????? tip,?????????,?? `tests/self/realign-main-tree-behavior.ps1`?`tests/realign-main-tree.tests.ps1`;v2.26.0:? `-BaseCommit` ????????????? `.basehash` sidecar,? sidecar?sidecar ?????? sidecar ?????,??? `tests/sidecar-free-upload.tests.ps1`;??? v2.25.0 ? `fetch-upstream-ref` ? `merge-ff` ??????? tip:NAS ???????? `MAIN TREE LAGS UPSTREAM`,`merge-ff` ? HEAD ????;??? v2.24.1 ? SPEC gate ????:?????????????(revert-and-sync?rebase-continue?merge-ff?delete-branch ????? ALREADY_SYNCED,detached push ? temp-worktree ???????),push ???????? tip ???? PARTIAL / PUBLISHED_UNVERIFIED ?? COMPLETED,SKILL.md ? `-Force` ? COMPLETED ????,?? permission hook ??????;v2.24.0 ????????:??????? claude-skills repo ? taxonomy rule engine ? auto-skill-sync ???companion ?????? `archive/`?SKILL.md ?? action ???,? action ????;publish ? pull ??? AC5 ????? `--autostash`(?? v2.17.0/v2.18.1 ????????);v2.23.0 ? `sync-upload-ahead` ?????,? FileMap ? `local` ???? clone ????????????? blob ??? commit ?????(? `RESTORED:`),blob ???? `LEFT:` ??,??????? clone ????????????,?? `tests/self/publish-restore-local-copy.ps1`;v2.22.1 ?? `fetch-upstream-ref` ??? config.json??????????????????:local-only ????? config ??,?? action ????,?? `tests/self/fetch-upstream-ref-no-identity-config.ps1`;v2.22.0 ?? Upload guard(????);v2.21.0 ?? Upstream baseline rule(????);v2.20.0 ?? `read -Ref`:`-Action read -Ref <ref>` ??? ref ? commit ??????????? baseline,?????;v2.19.0 ?? `merge-ff`:NAS ???????,? `git merge --ff-only` ? NAS ???(???)?? fetch ???(`origin/<????>`)???????,? push;???detached HEAD???????? HEAD ??????;`delete-branch` ??????? NAS ???????????????;?? `tests/merge-ff.tests.ps1`(live NAS ??? repo);v2.18.1 ? `rebase-continue` ????:?????????? push ???,? publish ? pull ??(`pull --rebase --autostash`)??????,???????? rebase ????????,???????;?? rebase ???? commit ?????????? `-Paths`;?? `tests/rebase-continue.tests.ps1` R5/R6;v2.18.0 ?? `rebase-continue`:NAS ?????? rebase ???,?? `write` ??????,???????;`-Paths` ???????????????????????,?? `git add`+`rebase --continue`+???? push,??????????? ssh?;?? `tests/rebase-continue.tests.ps1`(live NAS ??? repo);v2.17.1 ????:SKILL.md ?? Bash ??????--??? `powershell -NoProfile -File "<??>" -Action ...` ??????,??????+`-Command "& $backend"`??? `export MSYS_NO_PATHCONV` ??,?????? `-File` allow rule,????? allow rule;?? `tests/self/synology-git-backend-call-convention-v2171.ps1`;v2.17.0 ? publish ? pull ???? `git pull --rebase --autostash origin <????>`:peer session ? unstaged/staged ?????? `cannot pull with rebase: You have unstaged changes`,?? `branch.<n>.merge` ???? `Cannot rebase onto multiple branches`;push ???????(? `-SkipRebase`/staged ????? rebase ?,??????? origin);detached HEAD ????? origin ????????? `--autostash` ?? WARNING;autostash ????????? stash ?? WARNING?commit ????;peer ??? staged ???? autostash ????? unstaged(????????,?? index ????? add);`-SkipRebase` ?? pull ?????;?? `tests/publish-pull-autostash.tests.ps1`(live NAS ??? repo);v2.16.0 ??????????:`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` ???? `identity-defaults.ps1` ? `Resolve-IdentityDefaults` ? backend ??? `%APPDATA%\synology-git-backend\config.json`(`remoteHost`/`port`/`sshUser`/`sshKey`;???? `SGB_CONFIG_PATH` ?????)??,?????????????? config;????????;`-RemoteRoot` ???? config ??????;config ????????????????????;?? `tests/identity-defaults.tests.ps1`(??)? `tests/identity-defaults-live.tests.ps1`(live,? NAS ? /tmp/sgb-* ??? repo ?????????,NAS ???? SKIP);v2.15.0(v2.15.0 ?? opt-in `sync-upload-ahead -TempWorktree`:NAS ???????????????? detached worktree ??;???????/?????????;`-SkipRebase` ???????NAS ??????? origin ???? pull(`read`/`verify-published`/`diff-paths`/`nas-rev-sync` ?????????)?dirty probe ?? worktree ??? TOCTOU ???? peer ?? `.git` ? ref/worktree ??????;???? `publish-tempworktree-audit.log` ? `-AuditLogPath`;wrapper ??? `-Force`;??????;v2.14.1 ? publish ?? `-Paths` ??;v2.14.0 ? `remove`/`remove-commit` ???????????`write`/`write-commit` ???????????;v2.12.0 ?? `nas-rev-sync`/`nas-commit-native`/`sync-upload-ahead` ????? bump;v2.13.0 ? publish ? staged ??/rename ?????;v2.13.1 ? Git Bash `-RemoteRoot` ??? MSYS ???????;v2.13.2 ? Git Bash ?????? `/c/...` ??? `C:\...`)
skill/synology-git-backend/README.md: - SPEC ????:`Synology-git-backend-SPEC.md` ?????????? `v2.17.1`;?????? v2.26.0,SPEC ???? item ?????? SPEC ??
skill/synology-git-backend/SKILL.md: description: PowerShell script asset -- synology-git backend for asset-storage-path. Main entry is `synology-git-backend.ps1`; SKILL.md documents capabilities.
skill/synology-git-backend/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-git-backend.ps1` and its 27 contract actions; this SKILL.md is the entry map, not the runtime.
skill/synology-git-backend/SKILL.md: $backend = Join-Path $env:USERPROFILE '.claude\skills\synology-git-backend\synology-git-backend.ps1'
skill/synology-git-backend/SKILL.md: powershell -NoProfile -File "<home>\.claude\skills\synology-git-backend\synology-git-backend.ps1" -Action <action> -RemoteRoot <repo-abs-path> ...
skill/synology-git-backend/SKILL.md: Why: the permission allow rules match the command prefix `powershell -NoProfile -File *synology-git-backend.ps1*` (and the same with `-ExecutionPolicy Bypass`). Only the direct `-File` shape matches; every wrapped shape misses the rule and prompts. Never answer a prompt storm by adding a broad allow rule for the wrapped shapes (`powershell -Command *`, `export *`, `cd * && git *`) -- that would allow arbitrary commands; fix the call shape instead.
skill/synology-git-backend/SKILL.md: Rule: before any change to `synology-git-backend.ps1` is published, run the script with the baseline file; the run must show neither NEW nor STALE. When a change fixes a baselined violation, remove its lines from `baseline-subjects.txt` in the same change (the baseline may only shrink; never add a line to hide a new violation, fix the backend instead). `tests/self/synology-git-backend-spec-gate-no-new.ps1` enforces this through `run-self-tests.ps1`: it fails on exit 2, 3 or 4.
skill/synology-git-backend/SKILL.md: - **Upload guard (v2.22.0, NEW)** -- a whole-file upload replaces the upstream copy, so `write`, `write-commit`, `push-files`, `sync-upload-ahead` (every mode, `-TempWorktree` included) and `archive-plan` now declare the commit the file was edited from: `-BaseCommit <sha>` (the `ref-commit=<sha>` line printed by `read -Ref`, or `git merge-base <upstream> HEAD` in your clone). Before anything is copied the backend fetches upstream and refuses the upload when the file exists upstream, the upload is not upstream's own content, and either no `-BaseCommit` was given or upstream changed that file after it; the refusal text starts with `upload-guard` and prints the lines upstream changed, so re-read with `read -Ref`, reapply your edit, and upload again. A new file (absent upstream) needs no base. The check never reads the force switch and does not use the `.basehash` sidecar (a sidecar only proves the last read, not the commit the edit started from). Every call writes one audit line (`[upload-guard]`, action, force, base, upstream sha, root, path, result) to `upload-guard-audit.log` next to the script, or `-AuditLogPath`. An older backend rejects the unknown `-BaseCommit` parameter, so a caller that passes it fails closed; a deployed copy older than v2.22.0 (for example the v1.6.0 copy under `~/.claude/scripts/synology-git-backend/`) cannot be repaired from this repo and must be replaced by a deployment (tracked in `todo-backend-v2130-other-deployment-copies-sync-20261007`). Logic: `Test-UploadBaseCurrent` in `upstream-baseline.ps1`; tests: `tests/self/upload-guard-behavior.ps1`, `tests/self/upload-guard-static.ps1`, Live `tests/upload-guard.tests.ps1`. The wrapper `git-sync-upload-ahead` passes `-BaseCommit` itself (its origin/<branch> tip, v1.3.8).
skill/synology-git-backend/SKILL.md: - **Upstream baseline rule (v2.21.0, NEW)** -- "published", "which paths changed" and "state before the change" are always judged against the upstream commit (`<upstream remote>/<branch>` after a fetch, or a given sha), never against the NAS main tree or a local clone's working files: after `sync-upload-ahead -TempWorktree` both lag upstream, and a peer's uncommitted files make them untrustworthy. (1) `verify-published -Commit <sha> [-BranchName <b>]` (`-Commit` optional) fetches upstream and checks the commit (default: the main tree's HEAD) is in it; the main tree lagging no longer turns a published commit into a failure. A failure carries exactly one fixed marker: `NOT PUSHED TO UPSTREAM` (upstream does not have the commit; the second hop is missing) or `MAIN TREE LAGS UPSTREAM` (the tree is behind upstream and does not know the commit; check the sha); an unreachable upstream also fails (fail closed). (2) `rev-parse`, `log` and `diff-paths` default to the freshly fetched upstream tip; `-Ref <ref|sha>` overrides, `-Ref HEAD` asks for the main tree on purpose. (3) `-Action fetch-upstream-ref [-LocalRepo <clone>] [-BranchName <b>] [-Commit <sha>] [-DryRun]` is local-only (no remote identity, no remote lock): it fetches the upstream tip into the private ref `refs/sgb/upstream/<remote>/<branch>` of the clone, leaving working files, index, HEAD and branches untouched; read published content with `git show refs/sgb/upstream/origin/<branch>:<path>`. A clone whose own `origin` is the NAS main tree (ssh, the configured NAS host) first reads the real upstream tip on the NAS side (the same read as `verify-published`) and compares it with the fetched tip: when the main tree lags, the call exits non-zero with `MAIN TREE LAGS UPSTREAM` and the remedy `merge-ff -BranchName origin/<branch>` (then `git fetch origin`), and the private ref is not left at the stale sha; when the main tree is ahead of upstream it prints `NOT PUSHED TO UPSTREAM`; when the real tip cannot be read it fails closed (the upstream cannot be verified). A clone whose origin is not the NAS main tree keeps the local-only behaviour. (4) After a `-TempWorktree` push the script prints `PUBLISHED sha: <sha>` plus the follow-up actions above. Logic: `upstream-baseline.ps1`; tests: `tests/self/upstream-baseline-behavior.ps1` (temp git repos, local bare upstream) and `tests/self/upstream-baseline-static.ps1`.
skill/synology-git-backend/SKILL.md: - **`realign-main-tree` action (v2.27.0, NEW)** -- aligns a diverged NAS main tree (HEAD carries commits upstream does not, for example ahead 3 / behind 4 after upstream rewrote the same work) to the freshly fetched upstream tip. For every `<tip>..HEAD` commit and every path it touched, the blob must already be identical at the tip (`Test-CommitsSupersededByUpstream` in `upstream-baseline.ps1`); only then does it run `git checkout -B <branch> <tip>` and read HEAD back. Any differing path stops it with `BLOCKED LOCAL_COMMITS_NOT_SUPERSEDED`, listing commit sha, path and kind (`content-differs` / `missing-at-tip` / `deleted-in-commit-but-present-at-tip`) and changing nothing. Refuses on a detached HEAD or a dirty tracked file; untracked files are kept; HEAD already at the tip is `ALREADY_SYNCED`; the old HEAD sha is printed and stays reachable. Holds the lock, pushes nothing. Tests: `tests/self/realign-main-tree-behavior.ps1`, `tests/realign-main-tree.tests.ps1` (Live, RM1-RM6).
skill/synology-git-backend/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for the current session.
skill/synology-git-backend/SKILL.md: 2. If the current task conflicts with `README.md` bullets, stop and clarify with the user before proceeding.
skill/synology-git-backend/SKILL.md: 1. Read `README.md` -- understand the intended outcome for this session.
skill/synology-git-backend/SKILL.md: 3. Self-review against `README.md`'s goal bullets before declaring done.
skill/synology-git-backend/SKILL.md: Tests: `tests/dryrun-contract.tests.ps1` (state before and after, per action) and `tests/result-contract.tests.ps1` (all five statuses, exit codes, one result function).
skill/synology-git-backend/SKILL.md: - **`realign-main-tree` action (v2.27.0, NEW)** -- aligns a diverged NAS main tree (HEAD carries commits upstream does not, for example ahead 3 / behind 4 after upstream rewrote the same work) to the freshly fetched upstream tip. For every `<tip>..HEAD` commit and every path it touched, the blob must already be identical at the tip (`Test-CommitsSupersededByUpstream` in `upstream-baseline.ps1`); only then does it run `git checkout -B <branch> <tip>` and read HEAD back. Any differing path stops it with `BLOCKED LOCAL_COMMITS_NOT_SUPERSEDED`, listing commit sha, path and kind (`content-differs` / `missing-at-tip` / `deleted-in-commit-but-present-at-tip`) and changing nothing. Refuses on a detached HEAD or a dirty tracked file; untracked files are kept; HEAD already at the tip is `ALREADY_SYNCED`; the old HEAD sha is printed and stays reachable. Holds the lock, pushes nothing. Tests: `tests/self/realign-main-tree-behavior.ps1`, `tests/realign-main-tree.tests.ps1` (Live, RM1-RM6).
skill/synology-git-backend/SKILL.md: - **`realign-main-tree` action (v2.27.0, NEW)** -- aligns a diverged NAS main tree (HEAD carries commits upstream does not, for example ahead 3 / behind 4 after upstream rewrote the same work) to the freshly fetched upstream tip. For every `<tip>..HEAD` commit and every path it touched, the blob must already be identical at the tip (`Test-CommitsSupersededByUpstream` in `upstream-baseline.ps1`); only then does it run `git checkout -B <branch> <tip>` and read HEAD back. Any differing path stops it with `BLOCKED LOCAL_COMMITS_NOT_SUPERSEDED`, listing commit sha, path and kind (`content-differs` / `missing-at-tip` / `deleted-in-commit-but-present-at-tip`) and changing nothing. Refuses on a detached HEAD or a dirty tracked file; untracked files are kept; HEAD already at the tip is `ALREADY_SYNCED`; the old HEAD sha is printed and stays reachable. Holds the lock, pushes nothing. Tests: `tests/self/realign-main-tree-behavior.ps1`, `tests/realign-main-tree.tests.ps1` (Live, RM1-RM6).
skill/synology-git-backend/SKILL.md: `/sgb-spec-gate` checks this skill against `Synology-git-backend-SPEC.md` (the SPEC; it wins over any older item text). The question, answer and verdict rules are owned by `[[gate]]`; this section only lists the questions. Questions sgb-2..9 are judged from the files named in each question.
REFERENCED-FILES:
commands/auto-project-run.md
commands/close-check-rumi.md
commands/memory-consolidate.md
commands/sgb-spec-gate.md
project/space-install/README.md
project/synology-agent-script-maintain/README.md
README.md
skill/auto-project-run/SKILL.md
skill/close-check-rumi-scan/README.md
skill/close-check-rumi-scan/SKILL.md
skill/permission-lifecycle/archive/v1.1.0/README.md
skill/permission-lifecycle/archive/v1.2.0/README.md
skill/permission-lifecycle/archive/v1.2.1/README.md
skill/permission-lifecycle/archive/v1.3.0/README.md
skill/permission-lifecycle/archive/v1.6.2/README.md
skill/permission-lifecycle/archive/v1.6.2/SKILL.md
skill/permission-lifecycle/archive/v1.7.0/README.md
skill/permission-lifecycle/archive/v1.7.0/SKILL.md
skill/permission-lifecycle/README.md
skill/permission-lifecycle/SKILL.md
skill/synology-agent-script/README.md
skill/synology-agent-script/SKILL.md
skill/synology-git-backend/README.md
skill/synology-git-backend/SKILL.md
CHECK-REFERENCES: exit=0 paths=9 files=24
```
exit=0

Label: after-self-tests
Recorded command: powershell -NoProfile -ExecutionPolicy Bypass -File C:/Users/rumilu/.claude/agent-framework/skills/execute-item/script/run-self-tests.ps1 -AssetPath C:/Users/rumilu/.claude/agent-space-rumi/skill/synology-git-backend
```text
GREEN check-remote-sync-paths-and-eol.ps1
GREEN docs-real-upstream-tip.ps1
GREEN fetch-upstream-ref-no-identity-config.ps1
GREEN fetch-upstream-ref-real-tip.ps1
GREEN merge-ff-head-verified.ps1
GREEN publish-restore-local-copy.ps1
GREEN realign-main-tree-behavior.ps1
RED run-regression-pull-autostash.ps1: exit code 1: PASS  check-remote-sync-paths-and-eol.ps1
GREEN synology-git-backend-bullet-2.ps1
GREEN synology-git-backend-call-convention-v2171.ps1
GREEN synology-git-backend-merge-ff-v2190.ps1
GREEN synology-git-backend-new-coauthoredby-fallback-removed.ps1
GREEN synology-git-backend-new-identity-defaults-v2160.ps1
GREEN synology-git-backend-new-invoke-publishcore-staged-fix.ps1
GREEN synology-git-backend-new-local-path-normalizer-v2132.ps1
GREEN synology-git-backend-new-native-publish-verify-recommend.ps1
GREEN synology-git-backend-new-publish-staged-deletion-v2130.ps1
GREEN synology-git-backend-new-remote-root-normalizer-v2131.ps1
GREEN synology-git-backend-new-section-summary.ps1
GREEN synology-git-backend-pull-autostash-v2170.ps1
GREEN synology-git-backend-read-ref-v2200.ps1
RED synology-git-backend-realign-main-tree-v2270.ps1: network/remote command in source ('Synology-git-backend'); a self-test only reads the local working tree
GREEN synology-git-backend-rebase-continue-v2180.ps1
RED synology-git-backend-spec-gate-no-new.ps1: exit code 1: NEW C09-action-count header
GREEN upload-guard-behavior.ps1
GREEN upload-guard-runner-scope.ps1
GREEN upload-guard-static.ps1
GREEN upstream-baseline-behavior.ps1
GREEN upstream-baseline-static.ps1
GREEN version-above-baseline.ps1
SELF-TESTS: run=30 green=27 red=3
SELF-TESTS-EXIT: 1
```
exit=1

Label: after-self-tests-rerun
Recorded command: powershell -NoProfile -ExecutionPolicy Bypass -File C:/Users/rumilu/.claude/agent-framework/skills/execute-item/script/run-self-tests.ps1 -AssetPath C:/Users/rumilu/.claude/agent-space-rumi/skill/synology-git-backend
```text
GREEN check-remote-sync-paths-and-eol.ps1
GREEN docs-real-upstream-tip.ps1
GREEN fetch-upstream-ref-no-identity-config.ps1
GREEN fetch-upstream-ref-real-tip.ps1
GREEN merge-ff-head-verified.ps1
GREEN publish-restore-local-copy.ps1
RED realign-main-tree-behavior.ps1: modified the asset directory (a self-test only reads): +tests\fixtures\_stub-cache.json, +tests\fixtures\target.md, +tests\fixtures\_stub-head.txt
RED run-regression-pull-autostash.ps1: timeout after 120s
GREEN synology-git-backend-bullet-2.ps1
GREEN synology-git-backend-call-convention-v2171.ps1
GREEN synology-git-backend-merge-ff-v2190.ps1
GREEN synology-git-backend-new-coauthoredby-fallback-removed.ps1
GREEN synology-git-backend-new-identity-defaults-v2160.ps1
GREEN synology-git-backend-new-invoke-publishcore-staged-fix.ps1
GREEN synology-git-backend-new-local-path-normalizer-v2132.ps1
GREEN synology-git-backend-new-native-publish-verify-recommend.ps1
GREEN synology-git-backend-new-publish-staged-deletion-v2130.ps1
GREEN synology-git-backend-new-remote-root-normalizer-v2131.ps1
GREEN synology-git-backend-new-section-summary.ps1
GREEN synology-git-backend-pull-autostash-v2170.ps1
GREEN synology-git-backend-read-ref-v2200.ps1
GREEN synology-git-backend-realign-main-tree-v2270.ps1
GREEN synology-git-backend-rebase-continue-v2180.ps1
GREEN synology-git-backend-spec-gate-no-new.ps1
GREEN upload-guard-behavior.ps1
GREEN upload-guard-runner-scope.ps1
GREEN upload-guard-static.ps1
GREEN upstream-baseline-behavior.ps1
GREEN upstream-baseline-static.ps1
GREEN version-above-baseline.ps1
SELF-TESTS: run=30 green=28 red=2
SELF-TESTS-EXIT: 1
```
exit=1

Label: after-self-tests-clean
Recorded command: powershell -NoProfile -ExecutionPolicy Bypass -File C:/Users/rumilu/.claude/agent-framework/skills/execute-item/script/run-self-tests.ps1 -AssetPath C:/Users/rumilu/.claude/agent-space-rumi/skill/synology-git-backend
```text
GREEN check-remote-sync-paths-and-eol.ps1
GREEN docs-real-upstream-tip.ps1
GREEN fetch-upstream-ref-no-identity-config.ps1
GREEN fetch-upstream-ref-real-tip.ps1
GREEN merge-ff-head-verified.ps1
GREEN publish-restore-local-copy.ps1
GREEN realign-main-tree-behavior.ps1
GREEN run-regression-pull-autostash.ps1
GREEN synology-git-backend-bullet-2.ps1
GREEN synology-git-backend-call-convention-v2171.ps1
GREEN synology-git-backend-merge-ff-v2190.ps1
GREEN synology-git-backend-new-coauthoredby-fallback-removed.ps1
GREEN synology-git-backend-new-identity-defaults-v2160.ps1
GREEN synology-git-backend-new-invoke-publishcore-staged-fix.ps1
GREEN synology-git-backend-new-local-path-normalizer-v2132.ps1
GREEN synology-git-backend-new-native-publish-verify-recommend.ps1
GREEN synology-git-backend-new-publish-staged-deletion-v2130.ps1
GREEN synology-git-backend-new-remote-root-normalizer-v2131.ps1
GREEN synology-git-backend-new-section-summary.ps1
GREEN synology-git-backend-pull-autostash-v2170.ps1
GREEN synology-git-backend-read-ref-v2200.ps1
GREEN synology-git-backend-realign-main-tree-v2270.ps1
GREEN synology-git-backend-rebase-continue-v2180.ps1
GREEN synology-git-backend-spec-gate-no-new.ps1
GREEN upload-guard-behavior.ps1
GREEN upload-guard-runner-scope.ps1
GREEN upload-guard-static.ps1
GREEN upstream-baseline-behavior.ps1
GREEN upstream-baseline-static.ps1
GREEN version-above-baseline.ps1
SELF-TESTS: run=30 green=30 red=0
SELF-TESTS-EXIT: 0
```
exit=0
- PROJECT-RUN-MARK: resume at=2026-11-02T22:36:47+08:00

Label: after-run-offline-clean
Recorded command: powershell -NoProfile -ExecutionPolicy Bypass -File C:/Users/rumilu/.claude/agent-space-rumi/skill/synology-git-backend/tests/run-offline.ps1
```text
GREEN audit-isolation.tests.ps1
GREEN check-asset-shape.tests.ps1
SKIP-LIVE check-remote-sync.tests.ps1
GREEN check-version-and-publish-scope.tests.ps1
GREEN completed-after-verification.tests.ps1
GREEN dryrun-contract.tests.ps1
GREEN hook-version-check.tests.ps1
GREEN identity-defaults.tests.ps1
SKIP-LIVE identity-defaults-live.tests.ps1
GREEN local-path-normalizer.tests.ps1
SKIP-LIVE merge-ff.tests.ps1
GREEN nas-rev-sync.tests.ps1
SKIP-LIVE nas-sync-actions.tests.ps1
GREEN offline-fixture.tests.ps1
GREEN paths-noise-sidecar.tests.ps1
GREEN permission-hook-call-form.tests.ps1
SKIP-LIVE publish-dir-prefix-nested.tests.ps1
SKIP-LIVE publish-many-paths.tests.ps1
SKIP-LIVE publish-pull-autostash.tests.ps1
SKIP-LIVE publish-staged-deletion.tests.ps1
SKIP-LIVE publish-temp-worktree.tests.ps1
GREEN push-files-archive-plan.tests.ps1
SKIP-LIVE read-ref.tests.ps1
SKIP-LIVE realign-main-tree.tests.ps1
SKIP-LIVE rebase-continue.tests.ps1
GREEN remote-root-normalizer.tests.ps1
SKIP-LIVE remove-prune-and-write-verify.tests.ps1
GREEN result-contract.tests.ps1
GREEN retry-idempotent.tests.ps1
GREEN retry-paths-state-first.tests.ps1
SKIP-LIVE sidecar-free-upload.tests.ps1
GREEN check-sgb-spec.tests.ps1
GREEN ssh-failclosed.tests.ps1
GREEN two-hop-failure.tests.ps1
SKIP-LIVE upload-guard.tests.ps1
GREEN verify-nasrev.tests.ps1
OFFLINE-TESTS: run=21 green=21 red=0 skipped-live=15
OFFLINE-TESTS-EXIT: 0
```
exit=0

Label: references-full
Recorded command: powershell -NoProfile -ExecutionPolicy Bypass -File C:/Users/rumilu/.claude/skills/project-run/script/check-references.ps1 -RepoRoot C:/Users/rumilu/.claude/agent-space-rumi -Paths skill/synology-git-backend/synology-git-backend.ps1,skill/synology-git-backend/upstream-baseline.ps1,skill/synology-git-backend/SKILL.md,skill/synology-git-backend/README.md,skill/synology-git-backend/tests/dryrun-contract.tests.ps1,skill/synology-git-backend/tests/realign-main-tree.tests.ps1,skill/synology-git-backend/tests/self/realign-main-tree-behavior.ps1,skill/synology-git-backend/tests/self/synology-git-backend-realign-main-tree-v2270.ps1,project/synology-agent-script-maintain/Synology-git-backend-SPEC.md,project/synology-agent-script-maintain/items/todo-sgb-no-action-to-realign-diverged-main-tree-20261029/item.md,project/synology-agent-script-maintain/items/todo-sgb-no-action-to-realign-diverged-main-tree-20261029/context-complete.record.json
```text
README.md: Already a pro? Just edit this README.md and make it your own. Want to make it easy? [Use the template at the bottom](#editing-this-readme)!
commands/auto-project-run.md: 3. ?????? asset ? `README.md`/`SKILL.md`(??? command ?)?
commands/auto-project-run.md: - ???????????? fresh subagent ??,????(simply-check ? `SKILL.md`?targets?sources),????;?? subagent ?????? item,?? item ?????? session ?????,??????? review-8?
commands/auto-project-run.md: ? `python3 skill/auto-project-run/script/list_runnable.py <?????> [--base <???>]`,?????item ?????????????(????? `skill/auto-project-run/SKILL.md`)????? item ??????? `- [ ]` ?????????`RUNNABLE-COUNT 0` ??? run-8,??? `RUNNABLE` ??(2026-10-30 ??????????/?? 1 ?????????,??? `skill/auto-project-run/USER-PROMPT.md`)?
commands/auto-project-run.md: 1. `STATE.md`/`README.md` ?????????(?? `AGENT-ENVIRONMENT-ARCHITECTURE.md`)?
commands/auto-project-run.md: 3. ?????? asset ? `README.md`/`SKILL.md`(??? command ?)?
commands/auto-project-run.md: ?????????,?????????(????????????)????????????????? review-0 ???????(?? `STATE.md` ???????`README.md`?`TARGET.md`)?
commands/auto-project-run.md: - **?????,?????????**(??????????????? `STATE.md` ??????/`README.md`):??????
commands/auto-project-run.md: ? `STATE.md` ? `items/` ?????(??????? `items/<prefix>-<slug>/item.md`)?????????? repo/???????,???????,???????????(`[[asset-set]]` ??Archive-only prefixes?):
commands/auto-project-run.md: - targets:? item ?(?????? `item.md`)?
commands/close-check-rumi.md: - NAS ???????????????? ? ? NAS ??? `git commit -m <msg> --only -- <?????>` ? commit ????,? `push` ???,??? `synology-git-backend.ps1` wrapper(???? git-bash ??????????);?????????? WIP ??? `pull --rebase`,push ?????????
commands/close-check-rumi.md: 1. ?? `skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath <?????> -FixOrphan`????????,??? ORPHANED ???????(??,?????????),??? `FIXED: <path>`;?? `README.md` ? `_` ?????
commands/memory-consolidate.md: | SKILL | ???????????/??????,??????? SKILL(? `~/.claude/skills/*/SKILL.md` ? agent-space-rumi?agent-framework ? `skill/`) | ??? SKILL ? SKILL.md;??? `asset-set` SKILL(??? SKILL.md??????? wiki) |
commands/sgb-spec-gate.md:    Baseline mode: add `-BaselineFile "<skill-root>\tests\spec-gate\baseline-subjects.txt"`. The script then prints `NEW <check-id> <subject>` for a violation the baseline does not list and `STALE <check-id> <subject>` for a baseline entry that no longer occurs; exit 3 = NEW, exit 4 = STALE only, exit 1 = only baselined violations remain, exit 0 = none remain, exit 2 = usage error. Run it with the baseline before publishing any change to `synology-git-backend.ps1`; the baseline file may only shrink.
commands/sgb-spec-gate.md: description: Check synology-git-backend against Synology-git-backend-SPEC.md - run the mechanical script, then answer sgb-2..9 yes/no with evidence.
project/space-install/README.md:   `agent-workspace-maintain` ????,???? `README.md`)
project/synology-agent-script-maintain/README.md: - `synology-git-backend` ??????????? `Synology-git-backend-SPEC.md`(Synology Git Publish Contract)??;?? backend ???????(2026-10-20 ??)
skill/auto-project-run/README.md: - ????(`items/todo-<slug>.md`)??????(`items/todo-<slug>/item.md`)?????
skill/auto-project-run/SKILL.md: python3 script/check_archive_prefixes.py [--asset-set <SKILL.md>] [--script <archive_item.py>]
skill/auto-project-run/SKILL.md: Compares the prefixes in [[asset-set]] SKILL.md section 1 "Archive-only prefixes" (default: the installed [[asset-set]] SKILL.md) with `ARCHIVE_PREFIXES` in `archive_item.py`. Exit 0 `OK:`; 1 `DRIFT:` (sets differ); 3 `CANNOT PARSE:`. `/auto-project-run` step 2 runs it before archiving. Upstream: [[asset-set]] v0.27.0 section 1.
skill/auto-project-run/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/auto-project-run/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/auto-project-run/SKILL.md: - `<slug>` is the item name without the `todo-` prefix (file form `items/todo-<slug>.md` or folder form `items/todo-<slug>/item.md`). Other phase prefixes are not handled.
skill/auto-project-run/SKILL.md: Run mode step run-1. Read-only. Walks `items/` (base inferred from `STATE.md` links the same way as `archive_item.py`, or given by `--base`), takes every file-form `<prefix>-x.md` and folder-form `<prefix>-x/item.md` whose prefix is `todo-`, `contract-`, `plan-`, `execute-` or `qa-`, and classifies it by the item handoff sections defined in `commands/auto-project-run.md`:
skill/close-check-rumi-scan/README.md: - ?? item ????,??? `RESULT<TAB>??<TAB>??`,?????;`README.md`????????? `.md` ??? item?
skill/close-check-rumi-scan/SKILL.md: 1. Read `README.md` to confirm what "done" looks like.
skill/close-check-rumi-scan/SKILL.md: - Reads every `*.md` in `<items-dir>` except `README.md` and names starting with `_`.
skill/close-check-rumi-scan/SKILL.md: - An item is enforced when its name is `close-check-rumi-item-<YYYYMMDD-HHMMSS>-<4hex>-<slug>.md` with a timestamp at or after the cutoff (default `20261021-000000`, `--from` overrides it). Every other `*.md` (legacy numbering, older timestamps, `README.md`, names starting with `_`) is skipped and only counted. `--only` limits the candidates to the named files.
skill/close-check-rumi-scan/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/close-check-rumi-scan/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/close-check-rumi-scan/SKILL.md: python3 script/convert_block.py extract  <item.md>
skill/close-check-rumi-scan/SKILL.md: python3 script/convert_block.py cases    <item.md> [<item.md> ...]
skill/close-check-rumi-scan/SKILL.md: python3 script/convert_block.py assemble <item.md> <directions.tsv>
skill/close-check-rumi-scan/SKILL.md: python3 script/convert_block.py apply    <item.md> <directions.tsv>
skill/permission-lifecycle/README.md: - ? asset ? asset-set ??? functional kind,??????? `README.md`/`USER-PROMPT.md`/`SKILL.md`(2026-09-30 ????);?? `CHANGELOG.md`/`PURPOSE.md` ?????(2026-09-30),??????? `SKILL.md` frontmatter + git history,???? CHANGELOG;????????? `USER-PROMPT.md`????????????/???????????????? `SKILL.md`,???????????(PS ???? CJK ???? `WriteAllText`+UTF8 no BOM,?? `Set-Content` ? CP950 ?? mojibake)????? LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`?
skill/permission-lifecycle/README.md: - ?? hook ???I/O ???CLI ????????????????? `SKILL.md`?
skill/permission-lifecycle/README.md: - ? asset ? asset-set ??? functional kind,??????? `README.md`/`USER-PROMPT.md`/`SKILL.md`(2026-09-30 ????);?? `CHANGELOG.md`/`PURPOSE.md` ?????(2026-09-30),??????? `SKILL.md` frontmatter + git history,???? CHANGELOG;????????? `USER-PROMPT.md`????????????/???????????????? `SKILL.md`,???????????(PS ???? CJK ???? `WriteAllText`+UTF8 no BOM,?? `Set-Content` ? CP950 ?? mojibake)????? LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`?
skill/permission-lifecycle/SKILL.md: **Migration background** (v1.6.0): before v1.5.4 this section had a built-in Script Gateway SOP + an "add a rule vs. wrap a script" decision table. On 2026-08-02 a diagnostic pass over the exec-log's 384 entries and 14 `[NO RULE]` entries found **zero candidates matching "dynamic -> wrap in script"** -- every dynamic pattern had already been pre-processed by asset-governance into a `.ps1`/`.exe` asset (`synology-git-backend.ps1`, `asset-governance-workflow.ps1`, `claude-allow-click.exe`, ...). What was left on the permission-lifecycle side was either "already a script but without blanket-rule coverage" or a "fixed CLI" -- both just need a rule added, so 你's provisions had no remaining use. Moving the section out lets each asset own a single responsibility.
skill/permission-lifecycle/SKILL.md: | (a) Raw ssh git write against `git.synology.inc` (`rumilu/claude-skills`) | `ssh` + `git.synology.inc` (quote-stripped scan) **and** `rumilu` + `commit\|push\|receive-pack` (raw, unstripped command) | Use `synology-git-backend.ps1 -Action write` / `push-files` instead -- raw ssh writes bypass its taxonomy check, stale-baseline guard, and mutex-lock atomicity. (The existing git-guard hook deliberately exempts `rumilu/` per Q2; this is a separate, narrower rule, not a modification of that one.) |
skill/permission-lifecycle/SKILL.md: **Rule (b) standing exemption (v1.22.0, user ruling 2026-10-16)**: a `synology-git-backend.ps1` call whose `-RemoteRoot` is `/home/jenkins/agent-workspace` or `/home/jenkins/agent-space-rumi` may carry `-Force` without the in-chat keyword (`Test-StandingForceAuth`, repo list `$StandingForceRepos` in the hook). It applies only when `-Force` occurs exactly once in the whole command, inside the backend call's own segment (the text after the script token, cut at `;`, `|`, `&&` or a newline), and that segment has exactly one `-RemoteRoot` naming an allowed repo; any other shape falls back to the keyword check. Each pass appends one `whitelist-log.jsonl` entry with `whitelistReason` `synology-git-backend-standing-auth`, so `whitelist-log-groups` shows how often it fires. The agent still checks the baseline criterion (remote head == local parent and remote file hashes == parent blobs) before using `-Force`; the exemption only removes the per-publish keyword turn. Other repos (agent-framework, agent-knowledge, ...) keep the keyword requirement.
skill/permission-lifecycle/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for this session.
skill/permission-lifecycle/SKILL.md: 1. Read `README.md` -- confirm the goal bullets are satisfied.
skill/permission-lifecycle/archive/v1.1.0/README.md: 2. ? SKILL.md ??C. ?????????
skill/permission-lifecycle/archive/v1.2.0/README.md: 1. ?? `permission-lifecycle` SKILL,? SKILL.md?低 ???????
skill/permission-lifecycle/archive/v1.2.0/README.md: ?? hook ???I/O ?????????? `SKILL.md`?
skill/permission-lifecycle/archive/v1.2.1/README.md: 1. ?? `permission-lifecycle` SKILL,? SKILL.md?低 ???????
skill/permission-lifecycle/archive/v1.2.1/README.md: ?? hook ???I/O ?????????? `SKILL.md`?
skill/permission-lifecycle/archive/v1.3.0/README.md: 1. ?? `permission-lifecycle` SKILL,? SKILL.md?低 ???????
skill/permission-lifecycle/archive/v1.3.0/README.md: ?? hook ???I/O ?????????? `SKILL.md`?
skill/permission-lifecycle/archive/v1.6.2/README.md: > v1.6.0 ???Script Gateway????(??????? script)??? [[asset-governance]] create-flow--?????????????SKILL.md 你 ??? pointer?
skill/permission-lifecycle/archive/v1.6.2/README.md: 1. ?? `permission-lifecycle` SKILL,? SKILL.md?低 ???????
skill/permission-lifecycle/archive/v1.6.2/README.md: ?? hook ???I/O ?????????? `SKILL.md`?
skill/permission-lifecycle/archive/v1.6.2/SKILL.md: **????**(v1.6.0):v1.5.4 ????? Script Gateway SOP + ?? rule vs ? script?????2026-08-02 ?? exec-log 384 ??`[NO RULE]` 14 ?,**??????? script??????**--???? pattern ??? asset-governance ????? `.ps1`/`.exe` ??(`synology-git-backend.ps1`?`asset-governance-workflow.ps1`?`claude-allow-click.exe` .),permission-lifecycle ?????????? script ?? blanket rule ??????? CLI?,? rule ??,你 ????????????????????
skill/permission-lifecycle/archive/v1.7.0/README.md: > v1.6.0 ???Script Gateway????(??????? script)??? [[asset-governance]] create-flow--?????????????SKILL.md 你 ??? pointer?
skill/permission-lifecycle/archive/v1.7.0/README.md: 1. ?? `permission-lifecycle` SKILL,? SKILL.md?低 ???????
skill/permission-lifecycle/archive/v1.7.0/README.md: ?? hook ???I/O ?????????? `SKILL.md`?
skill/permission-lifecycle/archive/v1.7.0/SKILL.md: **????**(v1.6.0):v1.5.4 ????? Script Gateway SOP + ?? rule vs ? script?????2026-08-02 ?? exec-log 384 ??`[NO RULE]` 14 ?,**??????? script??????**--???? pattern ??? asset-governance ????? `.ps1`/`.exe` ??(`synology-git-backend.ps1`?`asset-governance-workflow.ps1`?`claude-allow-click.exe` .),permission-lifecycle ?????????? script ?? blanket rule ??????? CLI?,? rule ??,你 ????????????????????
skill/synology-agent-script/README.md: - skills-delete performs the asset-set-mandated archive flow (remote tar.gz to 08-archive/skill/, original path removed, committed, pushed) through synology-git-backend.ps1's `write` (archive upload, independent call) + `remove-commit` (original path removal and commit+push, atomic within a single remote-lock hold) actions -- see SKILL.md "skills-delete implementation note" for why write stays a separate call and what the prior three-step (write/remove/publish) design's failure gap was
skill/synology-agent-script/README.md: - All actions share a single config file; synology-git-backend.ps1 handles SSH transport
skill/synology-agent-script/README.md: - skills-delete performs the asset-set-mandated archive flow (remote tar.gz to 08-archive/skill/, original path removed, committed, pushed) through synology-git-backend.ps1's `write` (archive upload, independent call) + `remove-commit` (original path removal and commit+push, atomic within a single remote-lock hold) actions -- see SKILL.md "skills-delete implementation note" for why write stays a separate call and what the prior three-step (write/remove/publish) design's failure gap was
skill/synology-agent-script/SKILL.md: description: Unified agent CLI for general local file operations on this machine (skills-* / memory-* / archive-move / guarded-replace / git-sync-* actions). Split out of synology-git-tools -- git-* and todo-* responsibilities live elsewhere (synology-git-backend.ps1 directly, or script-steward.ps1). Boundary: this script owns local file manipulation and plain (non-git) file transfer to NAS shares, plus the local-clone-vs-NAS sync orchestration (git-sync-*) that calls into the backend for its NAS-side leg; synology-git-backend.ps1 owns the git/ssh-backed mutations themselves. The two collaborate (e.g. skills-delete and git-sync-* both call into the backend) but don't duplicate each other's scope.
skill/synology-agent-script/SKILL.md: a plain UNC network-share path -- no git/ssh, no synology-git-backend.ps1
skill/synology-agent-script/SKILL.md: asset's boundary (synology-git-backend.ps1 owns anything that needs a
skill/synology-agent-script/SKILL.md: the original path, commit, push) through `synology-git-backend.ps1`'s
skill/synology-agent-script/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-agent-script.ps1` and its actions below; this SKILL.md is the entry map, not the runtime.
skill/synology-agent-script/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for the current session.
skill/synology-agent-script/SKILL.md: 2. If the current task conflicts with `README.md` bullets, stop and clarify with the user before proceeding.
skill/synology-agent-script/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/synology-agent-script/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/synology-git-backend/README.md: - ?? script ??(class: script),??? `synology-git-backend.ps1`,?? SSH ? Jenkins host ?? git working tree ??? git ??,?? `asset-storage-path` SKILL ? synology-git backend ??
skill/synology-git-backend/README.md: - `synology-git-backend.ps1` ?? 27 ?????(status / read / write / list / remove / move / publish / describe / rev-parse / diff-paths / find / grep / log / archive-plan / revert-and-sync / push-files / verify-published / delete-branch / write-commit / remove-commit / nas-rev-sync / nas-commit-native / sync-upload-ahead / rebase-continue / merge-ff / fetch-upstream-ref / realign-main-tree),???????? baseline-guard(`remove`/`remove-commit`/`nas-commit-native` ??--????????? commit ?? dirty ?????,?????????blob ?????,??? SKILL.md ??)
skill/synology-git-backend/README.md: - v2.21.0 ?? Upstream baseline rule:???????????????????????????? commit(fetch ?? `<upstream remote>/<branch>`,??? sha)???,?? NAS ????? clone ????--`sync-upload-ahead -TempWorktree` ??????????,peer ??????????????(1) `verify-published -Commit <sha>`(`-Commit` ???)? fetch ??,???? commit(????? HEAD)??????,??????????? commit ????;??????????????:`NOT PUSHED TO UPSTREAM`(????? commit??????)? `MAIN TREE LAGS UPSTREAM`(????????? commit,?? sha);?????????(fail closed)?(2) `rev-parse`/`log`/`diff-paths` ???? fetch ??? tip ???,`-Ref <ref|sha>` ???(`-Ref HEAD` ?????)?(3) ??? `fetch-upstream-ref [-LocalRepo <clone>] [-BranchName <b>] [-Commit <sha>] [-DryRun]` ?????? clone(????????????):??? tip ???? ref `refs/sgb/upstream/<remote>/<branch>`,????index?HEAD??????;`-DryRun` ?????clone ? `origin` ?? NAS ??(v2.25.0),??? NAS ??????? tip ????? tip ??:??????? 0 ???? `MAIN TREE LAGS UPSTREAM` ??? `merge-ff -BranchName origin/<branch>`(? `git fetch origin`),?? ref ????? sha;?????? `NOT PUSHED TO UPSTREAM`;???? tip ? fail closed?(4) `-TempWorktree` ??????? `PUBLISHED sha: <sha>` ??????????? `upstream-baseline.ps1`;?? `tests/self/upstream-baseline-behavior.ps1`(?? git repo??? bare ??)? `tests/self/upstream-baseline-static.ps1`
skill/synology-git-backend/README.md: - ?????? [[asset-set]] v0.9+ functional-kind ??(README.md / USER-PROMPT.md / SKILL.md),??? CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md(git history ? audit trail;caveat ????? LLM wiki,asset-set v0.8.0 ? KNOWLEDGE.md ??)
skill/synology-git-backend/README.md: - `synology-git-backend.ps1` ?? 27 ?????(status / read / write / list / remove / move / publish / describe / rev-parse / diff-paths / find / grep / log / archive-plan / revert-and-sync / push-files / verify-published / delete-branch / write-commit / remove-commit / nas-rev-sync / nas-commit-native / sync-upload-ahead / rebase-continue / merge-ff / fetch-upstream-ref / realign-main-tree),???????? baseline-guard(`remove`/`remove-commit`/`nas-commit-native` ??--????????? commit ?? dirty ?????,?????????blob ?????,??? SKILL.md ??)
skill/synology-git-backend/README.md: - Header ???`describe` ??? `version`?SKILL.md frontmatter `version` ??????;?????????? v2.27.0(v2.27.0:?? `realign-main-tree`--??? NAS ????,? commit ???????? commit ?????????? blob ?????? tip,?????????,?? `tests/self/realign-main-tree-behavior.ps1`?`tests/realign-main-tree.tests.ps1`;v2.26.0:? `-BaseCommit` ????????????? `.basehash` sidecar,? sidecar?sidecar ?????? sidecar ?????,??? `tests/sidecar-free-upload.tests.ps1`;??? v2.25.0 ? `fetch-upstream-ref` ? `merge-ff` ??????? tip:NAS ???????? `MAIN TREE LAGS UPSTREAM`,`merge-ff` ? HEAD ????;??? v2.24.1 ? SPEC gate ????:?????????????(revert-and-sync?rebase-continue?merge-ff?delete-branch ????? ALREADY_SYNCED,detached push ? temp-worktree ???????),push ???????? tip ???? PARTIAL / PUBLISHED_UNVERIFIED ?? COMPLETED,SKILL.md ? `-Force` ? COMPLETED ????,?? permission hook ??????;v2.24.0 ????????:??????? claude-skills repo ? taxonomy rule engine ? auto-skill-sync ???companion ?????? `archive/`?SKILL.md ?? action ???,? action ????;publish ? pull ??? AC5 ????? `--autostash`(?? v2.17.0/v2.18.1 ????????);v2.23.0 ? `sync-upload-ahead` ?????,? FileMap ? `local` ???? clone ????????????? blob ??? commit ?????(? `RESTORED:`),blob ???? `LEFT:` ??,??????? clone ????????????,?? `tests/self/publish-restore-local-copy.ps1`;v2.22.1 ?? `fetch-upstream-ref` ??? config.json??????????????????:local-only ????? config ??,?? action ????,?? `tests/self/fetch-upstream-ref-no-identity-config.ps1`;v2.22.0 ?? Upload guard(????);v2.21.0 ?? Upstream baseline rule(????);v2.20.0 ?? `read -Ref`:`-Action read -Ref <ref>` ??? ref ? commit ??????????? baseline,?????;v2.19.0 ?? `merge-ff`:NAS ???????,? `git merge --ff-only` ? NAS ???(???)?? fetch ???(`origin/<????>`)???????,? push;???detached HEAD???????? HEAD ??????;`delete-branch` ??????? NAS ???????????????;?? `tests/merge-ff.tests.ps1`(live NAS ??? repo);v2.18.1 ? `rebase-continue` ????:?????????? push ???,? publish ? pull ??(`pull --rebase --autostash`)??????,???????? rebase ????????,???????;?? rebase ???? commit ?????????? `-Paths`;?? `tests/rebase-continue.tests.ps1` R5/R6;v2.18.0 ?? `rebase-continue`:NAS ?????? rebase ???,?? `write` ??????,???????;`-Paths` ???????????????????????,?? `git add`+`rebase --continue`+???? push,??????????? ssh?;?? `tests/rebase-continue.tests.ps1`(live NAS ??? repo);v2.17.1 ????:SKILL.md ?? Bash ??????--??? `powershell -NoProfile -File "<??>" -Action ...` ??????,??????+`-Command "& $backend"`??? `export MSYS_NO_PATHCONV` ??,?????? `-File` allow rule,????? allow rule;?? `tests/self/synology-git-backend-call-convention-v2171.ps1`;v2.17.0 ? publish ? pull ???? `git pull --rebase --autostash origin <????>`:peer session ? unstaged/staged ?????? `cannot pull with rebase: You have unstaged changes`,?? `branch.<n>.merge` ???? `Cannot rebase onto multiple branches`;push ???????(? `-SkipRebase`/staged ????? rebase ?,??????? origin);detached HEAD ????? origin ????????? `--autostash` ?? WARNING;autostash ????????? stash ?? WARNING?commit ????;peer ??? staged ???? autostash ????? unstaged(????????,?? index ????? add);`-SkipRebase` ?? pull ?????;?? `tests/publish-pull-autostash.tests.ps1`(live NAS ??? repo);v2.16.0 ??????????:`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` ???? `identity-defaults.ps1` ? `Resolve-IdentityDefaults` ? backend ??? `%APPDATA%\synology-git-backend\config.json`(`remoteHost`/`port`/`sshUser`/`sshKey`;???? `SGB_CONFIG_PATH` ?????)??,?????????????? config;????????;`-RemoteRoot` ???? config ??????;config ????????????????????;?? `tests/identity-defaults.tests.ps1`(??)? `tests/identity-defaults-live.tests.ps1`(live,? NAS ? /tmp/sgb-* ??? repo ?????????,NAS ???? SKIP);v2.15.0(v2.15.0 ?? opt-in `sync-upload-ahead -TempWorktree`:NAS ???????????????? detached worktree ??;???????/?????????;`-SkipRebase` ???????NAS ??????? origin ???? pull(`read`/`verify-published`/`diff-paths`/`nas-rev-sync` ?????????)?dirty probe ?? worktree ??? TOCTOU ???? peer ?? `.git` ? ref/worktree ??????;???? `publish-tempworktree-audit.log` ? `-AuditLogPath`;wrapper ??? `-Force`;??????;v2.14.1 ? publish ?? `-Paths` ??;v2.14.0 ? `remove`/`remove-commit` ???????????`write`/`write-commit` ???????????;v2.12.0 ?? `nas-rev-sync`/`nas-commit-native`/`sync-upload-ahead` ????? bump;v2.13.0 ? publish ? staged ??/rename ?????;v2.13.1 ? Git Bash `-RemoteRoot` ??? MSYS ???????;v2.13.2 ? Git Bash ?????? `/c/...` ??? `C:\...`)
skill/synology-git-backend/README.md: - MEMORY `[[reference-asset-storage-path-synology-git-backend-script]]` ????????????;?????????? MEMORY slug ? 2026-10-02 ????????????? SKILL.md ? Related MEMORY slugs ???(??? SKILL.md ??????);???????????????????????
skill/synology-git-backend/README.md: - Action ???????(SPEC ? 4 ?;???????? SKILL.md?Action selection?):????? `write`?????+??+??? `write-commit`?????????? `remove-commit`???????? `push-files`????? NAS ??? commit ? `sync-upload-ahead`????????????? `publish -Paths`??????? `verify-published`??? NAS ???? `nas-rev-sync`;??? dirty files ????,`-IgnoreNoise` ? `-Force` ??????????????????,???????? `safe_next_action` ????,??? `-Force`??????? action ??? allow rule;??????? `published: true` ? `verified: true`??? `verify-published`(NAS ???? `nas-rev-sync`)???????????;????? `status: COMPLETED` ? action status(? action ???????),?????? completion claim:`COMPLETED` ? `published: false` ????????(dry-run rehearsal?`merge-ff`?`write` ?),push ???????? tip ?? `PARTIAL` / `PUBLISHED_UNVERIFIED`;`-Force` ???????(`.basehash` ?????`move` ???????`archive-plan` ????),??? upload-guard
skill/synology-git-backend/README.md: - Git Bash ???????? `export MSYS_NO_PATHCONV=1`/`MSYS2_ARG_CONV_EXCL='*'` ??(SKILL.md??????):`-RemoteRoot` ? MSYS ???? `Resolve-RemoteRoot` ????(v2.13.1+),?????? `-LocalFile`/`-MessageFile`/`-SshKey`/`-FileMapFile`/`-AuditLogPath` ??? `/c/...` ? `Resolve-LocalPath` ???? `C:\...`(v2.13.2+);?? `/tmp` ??? `-RemoteRoot` ??? `//tmp/...`
skill/synology-git-backend/README.md: - Header ???`describe` ??? `version`?SKILL.md frontmatter `version` ??????;?????????? v2.27.0(v2.27.0:?? `realign-main-tree`--??? NAS ????,? commit ???????? commit ?????????? blob ?????? tip,?????????,?? `tests/self/realign-main-tree-behavior.ps1`?`tests/realign-main-tree.tests.ps1`;v2.26.0:? `-BaseCommit` ????????????? `.basehash` sidecar,? sidecar?sidecar ?????? sidecar ?????,??? `tests/sidecar-free-upload.tests.ps1`;??? v2.25.0 ? `fetch-upstream-ref` ? `merge-ff` ??????? tip:NAS ???????? `MAIN TREE LAGS UPSTREAM`,`merge-ff` ? HEAD ????;??? v2.24.1 ? SPEC gate ????:?????????????(revert-and-sync?rebase-continue?merge-ff?delete-branch ????? ALREADY_SYNCED,detached push ? temp-worktree ???????),push ???????? tip ???? PARTIAL / PUBLISHED_UNVERIFIED ?? COMPLETED,SKILL.md ? `-Force` ? COMPLETED ????,?? permission hook ??????;v2.24.0 ????????:??????? claude-skills repo ? taxonomy rule engine ? auto-skill-sync ???companion ?????? `archive/`?SKILL.md ?? action ???,? action ????;publish ? pull ??? AC5 ????? `--autostash`(?? v2.17.0/v2.18.1 ????????);v2.23.0 ? `sync-upload-ahead` ?????,? FileMap ? `local` ???? clone ????????????? blob ??? commit ?????(? `RESTORED:`),blob ???? `LEFT:` ??,??????? clone ????????????,?? `tests/self/publish-restore-local-copy.ps1`;v2.22.1 ?? `fetch-upstream-ref` ??? config.json??????????????????:local-only ????? config ??,?? action ????,?? `tests/self/fetch-upstream-ref-no-identity-config.ps1`;v2.22.0 ?? Upload guard(????);v2.21.0 ?? Upstream baseline rule(????);v2.20.0 ?? `read -Ref`:`-Action read -Ref <ref>` ??? ref ? commit ??????????? baseline,?????;v2.19.0 ?? `merge-ff`:NAS ???????,? `git merge --ff-only` ? NAS ???(???)?? fetch ???(`origin/<????>`)???????,? push;???detached HEAD???????? HEAD ??????;`delete-branch` ??????? NAS ???????????????;?? `tests/merge-ff.tests.ps1`(live NAS ??? repo);v2.18.1 ? `rebase-continue` ????:?????????? push ???,? publish ? pull ??(`pull --rebase --autostash`)??????,???????? rebase ????????,???????;?? rebase ???? commit ?????????? `-Paths`;?? `tests/rebase-continue.tests.ps1` R5/R6;v2.18.0 ?? `rebase-continue`:NAS ?????? rebase ???,?? `write` ??????,???????;`-Paths` ???????????????????????,?? `git add`+`rebase --continue`+???? push,??????????? ssh?;?? `tests/rebase-continue.tests.ps1`(live NAS ??? repo);v2.17.1 ????:SKILL.md ?? Bash ??????--??? `powershell -NoProfile -File "<??>" -Action ...` ??????,??????+`-Command "& $backend"`??? `export MSYS_NO_PATHCONV` ??,?????? `-File` allow rule,????? allow rule;?? `tests/self/synology-git-backend-call-convention-v2171.ps1`;v2.17.0 ? publish ? pull ???? `git pull --rebase --autostash origin <????>`:peer session ? unstaged/staged ?????? `cannot pull with rebase: You have unstaged changes`,?? `branch.<n>.merge` ???? `Cannot rebase onto multiple branches`;push ???????(? `-SkipRebase`/staged ????? rebase ?,??????? origin);detached HEAD ????? origin ????????? `--autostash` ?? WARNING;autostash ????????? stash ?? WARNING?commit ????;peer ??? staged ???? autostash ????? unstaged(????????,?? index ????? add);`-SkipRebase` ?? pull ?????;?? `tests/publish-pull-autostash.tests.ps1`(live NAS ??? repo);v2.16.0 ??????????:`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` ???? `identity-defaults.ps1` ? `Resolve-IdentityDefaults` ? backend ??? `%APPDATA%\synology-git-backend\config.json`(`remoteHost`/`port`/`sshUser`/`sshKey`;???? `SGB_CONFIG_PATH` ?????)??,?????????????? config;????????;`-RemoteRoot` ???? config ??????;config ????????????????????;?? `tests/identity-defaults.tests.ps1`(??)? `tests/identity-defaults-live.tests.ps1`(live,? NAS ? /tmp/sgb-* ??? repo ?????????,NAS ???? SKIP);v2.15.0(v2.15.0 ?? opt-in `sync-upload-ahead -TempWorktree`:NAS ???????????????? detached worktree ??;???????/?????????;`-SkipRebase` ???????NAS ??????? origin ???? pull(`read`/`verify-published`/`diff-paths`/`nas-rev-sync` ?????????)?dirty probe ?? worktree ??? TOCTOU ???? peer ?? `.git` ? ref/worktree ??????;???? `publish-tempworktree-audit.log` ? `-AuditLogPath`;wrapper ??? `-Force`;??????;v2.14.1 ? publish ?? `-Paths` ??;v2.14.0 ? `remove`/`remove-commit` ???????????`write`/`write-commit` ???????????;v2.12.0 ?? `nas-rev-sync`/`nas-commit-native`/`sync-upload-ahead` ????? bump;v2.13.0 ? publish ? staged ??/rename ?????;v2.13.1 ? Git Bash `-RemoteRoot` ??? MSYS ???????;v2.13.2 ? Git Bash ?????? `/c/...` ??? `C:\...`)
skill/synology-git-backend/README.md: - Header ???`describe` ??? `version`?SKILL.md frontmatter `version` ??????;?????????? v2.27.0(v2.27.0:?? `realign-main-tree`--??? NAS ????,? commit ???????? commit ?????????? blob ?????? tip,?????????,?? `tests/self/realign-main-tree-behavior.ps1`?`tests/realign-main-tree.tests.ps1`;v2.26.0:? `-BaseCommit` ????????????? `.basehash` sidecar,? sidecar?sidecar ?????? sidecar ?????,??? `tests/sidecar-free-upload.tests.ps1`;??? v2.25.0 ? `fetch-upstream-ref` ? `merge-ff` ??????? tip:NAS ???????? `MAIN TREE LAGS UPSTREAM`,`merge-ff` ? HEAD ????;??? v2.24.1 ? SPEC gate ????:?????????????(revert-and-sync?rebase-continue?merge-ff?delete-branch ????? ALREADY_SYNCED,detached push ? temp-worktree ???????),push ???????? tip ???? PARTIAL / PUBLISHED_UNVERIFIED ?? COMPLETED,SKILL.md ? `-Force` ? COMPLETED ????,?? permission hook ??????;v2.24.0 ????????:??????? claude-skills repo ? taxonomy rule engine ? auto-skill-sync ???companion ?????? `archive/`?SKILL.md ?? action ???,? action ????;publish ? pull ??? AC5 ????? `--autostash`(?? v2.17.0/v2.18.1 ????????);v2.23.0 ? `sync-upload-ahead` ?????,? FileMap ? `local` ???? clone ????????????? blob ??? commit ?????(? `RESTORED:`),blob ???? `LEFT:` ??,??????? clone ????????????,?? `tests/self/publish-restore-local-copy.ps1`;v2.22.1 ?? `fetch-upstream-ref` ??? config.json??????????????????:local-only ????? config ??,?? action ????,?? `tests/self/fetch-upstream-ref-no-identity-config.ps1`;v2.22.0 ?? Upload guard(????);v2.21.0 ?? Upstream baseline rule(????);v2.20.0 ?? `read -Ref`:`-Action read -Ref <ref>` ??? ref ? commit ??????????? baseline,?????;v2.19.0 ?? `merge-ff`:NAS ???????,? `git merge --ff-only` ? NAS ???(???)?? fetch ???(`origin/<????>`)???????,? push;???detached HEAD???????? HEAD ??????;`delete-branch` ??????? NAS ???????????????;?? `tests/merge-ff.tests.ps1`(live NAS ??? repo);v2.18.1 ? `rebase-continue` ????:?????????? push ???,? publish ? pull ??(`pull --rebase --autostash`)??????,???????? rebase ????????,???????;?? rebase ???? commit ?????????? `-Paths`;?? `tests/rebase-continue.tests.ps1` R5/R6;v2.18.0 ?? `rebase-continue`:NAS ?????? rebase ???,?? `write` ??????,???????;`-Paths` ???????????????????????,?? `git add`+`rebase --continue`+???? push,??????????? ssh?;?? `tests/rebase-continue.tests.ps1`(live NAS ??? repo);v2.17.1 ????:SKILL.md ?? Bash ??????--??? `powershell -NoProfile -File "<??>" -Action ...` ??????,??????+`-Command "& $backend"`??? `export MSYS_NO_PATHCONV` ??,?????? `-File` allow rule,????? allow rule;?? `tests/self/synology-git-backend-call-convention-v2171.ps1`;v2.17.0 ? publish ? pull ???? `git pull --rebase --autostash origin <????>`:peer session ? unstaged/staged ?????? `cannot pull with rebase: You have unstaged changes`,?? `branch.<n>.merge` ???? `Cannot rebase onto multiple branches`;push ???????(? `-SkipRebase`/staged ????? rebase ?,??????? origin);detached HEAD ????? origin ????????? `--autostash` ?? WARNING;autostash ????????? stash ?? WARNING?commit ????;peer ??? staged ???? autostash ????? unstaged(????????,?? index ????? add);`-SkipRebase` ?? pull ?????;?? `tests/publish-pull-autostash.tests.ps1`(live NAS ??? repo);v2.16.0 ??????????:`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` ???? `identity-defaults.ps1` ? `Resolve-IdentityDefaults` ? backend ??? `%APPDATA%\synology-git-backend\config.json`(`remoteHost`/`port`/`sshUser`/`sshKey`;???? `SGB_CONFIG_PATH` ?????)??,?????????????? config;????????;`-RemoteRoot` ???? config ??????;config ????????????????????;?? `tests/identity-defaults.tests.ps1`(??)? `tests/identity-defaults-live.tests.ps1`(live,? NAS ? /tmp/sgb-* ??? repo ?????????,NAS ???? SKIP);v2.15.0(v2.15.0 ?? opt-in `sync-upload-ahead -TempWorktree`:NAS ???????????????? detached worktree ??;???????/?????????;`-SkipRebase` ???????NAS ??????? origin ???? pull(`read`/`verify-published`/`diff-paths`/`nas-rev-sync` ?????????)?dirty probe ?? worktree ??? TOCTOU ???? peer ?? `.git` ? ref/worktree ??????;???? `publish-tempworktree-audit.log` ? `-AuditLogPath`;wrapper ??? `-Force`;??????;v2.14.1 ? publish ?? `-Paths` ??;v2.14.0 ? `remove`/`remove-commit` ???????????`write`/`write-commit` ???????????;v2.12.0 ?? `nas-rev-sync`/`nas-commit-native`/`sync-upload-ahead` ????? bump;v2.13.0 ? publish ? staged ??/rename ?????;v2.13.1 ? Git Bash `-RemoteRoot` ??? MSYS ???????;v2.13.2 ? Git Bash ?????? `/c/...` ??? `C:\...`)
skill/synology-git-backend/README.md: - SPEC ????:`Synology-git-backend-SPEC.md` ?????????? `v2.17.1`;?????? v2.26.0,SPEC ???? item ?????? SPEC ??
skill/synology-git-backend/SKILL.md: description: PowerShell script asset -- synology-git backend for asset-storage-path. Main entry is `synology-git-backend.ps1`; SKILL.md documents capabilities.
skill/synology-git-backend/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-git-backend.ps1` and its 27 contract actions; this SKILL.md is the entry map, not the runtime.
skill/synology-git-backend/SKILL.md: $backend = Join-Path $env:USERPROFILE '.claude\skills\synology-git-backend\synology-git-backend.ps1'
skill/synology-git-backend/SKILL.md: powershell -NoProfile -File "<home>\.claude\skills\synology-git-backend\synology-git-backend.ps1" -Action <action> -RemoteRoot <repo-abs-path> ...
skill/synology-git-backend/SKILL.md: Why: the permission allow rules match the command prefix `powershell -NoProfile -File *synology-git-backend.ps1*` (and the same with `-ExecutionPolicy Bypass`). Only the direct `-File` shape matches; every wrapped shape misses the rule and prompts. Never answer a prompt storm by adding a broad allow rule for the wrapped shapes (`powershell -Command *`, `export *`, `cd * && git *`) -- that would allow arbitrary commands; fix the call shape instead.
skill/synology-git-backend/SKILL.md: Rule: before any change to `synology-git-backend.ps1` is published, run the script with the baseline file; the run must show neither NEW nor STALE. When a change fixes a baselined violation, remove its lines from `baseline-subjects.txt` in the same change (the baseline may only shrink; never add a line to hide a new violation, fix the backend instead). `tests/self/synology-git-backend-spec-gate-no-new.ps1` enforces this through `run-self-tests.ps1`: it fails on exit 2, 3 or 4.
skill/synology-git-backend/SKILL.md: - **Upload guard (v2.22.0, NEW)** -- a whole-file upload replaces the upstream copy, so `write`, `write-commit`, `push-files`, `sync-upload-ahead` (every mode, `-TempWorktree` included) and `archive-plan` now declare the commit the file was edited from: `-BaseCommit <sha>` (the `ref-commit=<sha>` line printed by `read -Ref`, or `git merge-base <upstream> HEAD` in your clone). Before anything is copied the backend fetches upstream and refuses the upload when the file exists upstream, the upload is not upstream's own content, and either no `-BaseCommit` was given or upstream changed that file after it; the refusal text starts with `upload-guard` and prints the lines upstream changed, so re-read with `read -Ref`, reapply your edit, and upload again. A new file (absent upstream) needs no base. The check never reads the force switch and does not use the `.basehash` sidecar (a sidecar only proves the last read, not the commit the edit started from). Every call writes one audit line (`[upload-guard]`, action, force, base, upstream sha, root, path, result) to `upload-guard-audit.log` next to the script, or `-AuditLogPath`. An older backend rejects the unknown `-BaseCommit` parameter, so a caller that passes it fails closed; a deployed copy older than v2.22.0 (for example the v1.6.0 copy under `~/.claude/scripts/synology-git-backend/`) cannot be repaired from this repo and must be replaced by a deployment (tracked in `todo-backend-v2130-other-deployment-copies-sync-20261007`). Logic: `Test-UploadBaseCurrent` in `upstream-baseline.ps1`; tests: `tests/self/upload-guard-behavior.ps1`, `tests/self/upload-guard-static.ps1`, Live `tests/upload-guard.tests.ps1`. The wrapper `git-sync-upload-ahead` passes `-BaseCommit` itself (its origin/<branch> tip, v1.3.8).
skill/synology-git-backend/SKILL.md: - **Upstream baseline rule (v2.21.0, NEW)** -- "published", "which paths changed" and "state before the change" are always judged against the upstream commit (`<upstream remote>/<branch>` after a fetch, or a given sha), never against the NAS main tree or a local clone's working files: after `sync-upload-ahead -TempWorktree` both lag upstream, and a peer's uncommitted files make them untrustworthy. (1) `verify-published -Commit <sha> [-BranchName <b>]` (`-Commit` optional) fetches upstream and checks the commit (default: the main tree's HEAD) is in it; the main tree lagging no longer turns a published commit into a failure. A failure carries exactly one fixed marker: `NOT PUSHED TO UPSTREAM` (upstream does not have the commit; the second hop is missing) or `MAIN TREE LAGS UPSTREAM` (the tree is behind upstream and does not know the commit; check the sha); an unreachable upstream also fails (fail closed). (2) `rev-parse`, `log` and `diff-paths` default to the freshly fetched upstream tip; `-Ref <ref|sha>` overrides, `-Ref HEAD` asks for the main tree on purpose. (3) `-Action fetch-upstream-ref [-LocalRepo <clone>] [-BranchName <b>] [-Commit <sha>] [-DryRun]` is local-only (no remote identity, no remote lock): it fetches the upstream tip into the private ref `refs/sgb/upstream/<remote>/<branch>` of the clone, leaving working files, index, HEAD and branches untouched; read published content with `git show refs/sgb/upstream/origin/<branch>:<path>`. A clone whose own `origin` is the NAS main tree (ssh, the configured NAS host) first reads the real upstream tip on the NAS side (the same read as `verify-published`) and compares it with the fetched tip: when the main tree lags, the call exits non-zero with `MAIN TREE LAGS UPSTREAM` and the remedy `merge-ff -BranchName origin/<branch>` (then `git fetch origin`), and the private ref is not left at the stale sha; when the main tree is ahead of upstream it prints `NOT PUSHED TO UPSTREAM`; when the real tip cannot be read it fails closed (the upstream cannot be verified). A clone whose origin is not the NAS main tree keeps the local-only behaviour. (4) After a `-TempWorktree` push the script prints `PUBLISHED sha: <sha>` plus the follow-up actions above. Logic: `upstream-baseline.ps1`; tests: `tests/self/upstream-baseline-behavior.ps1` (temp git repos, local bare upstream) and `tests/self/upstream-baseline-static.ps1`.
skill/synology-git-backend/SKILL.md: - **`realign-main-tree` action (v2.27.0, NEW)** -- aligns a diverged NAS main tree (HEAD carries commits upstream does not, for example ahead 3 / behind 4 after upstream rewrote the same work) to the freshly fetched upstream tip. For every `<tip>..HEAD` commit and every path it touched, the blob must already be identical at the tip (`Test-CommitsSupersededByUpstream` in `upstream-baseline.ps1`); only then does it run `git checkout -B <branch> <tip>` and read HEAD back. Any differing path stops it with `BLOCKED LOCAL_COMMITS_NOT_SUPERSEDED`, listing commit sha, path and kind (`content-differs` / `missing-at-tip` / `deleted-in-commit-but-present-at-tip`) and changing nothing. Refuses on a detached HEAD or a dirty tracked file; untracked files are kept; HEAD already at the tip is `ALREADY_SYNCED`; the old HEAD sha is printed and stays reachable. Holds the lock, pushes nothing. Tests: `tests/self/realign-main-tree-behavior.ps1`, `tests/realign-main-tree.tests.ps1` (Live, RM1-RM6).
skill/synology-git-backend/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for the current session.
skill/synology-git-backend/SKILL.md: 2. If the current task conflicts with `README.md` bullets, stop and clarify with the user before proceeding.
skill/synology-git-backend/SKILL.md: 1. Read `README.md` -- understand the intended outcome for this session.
skill/synology-git-backend/SKILL.md: 3. Self-review against `README.md`'s goal bullets before declaring done.
skill/synology-git-backend/SKILL.md: Tests: `tests/dryrun-contract.tests.ps1` (state before and after, per action) and `tests/result-contract.tests.ps1` (all five statuses, exit codes, one result function).
skill/synology-git-backend/SKILL.md: - **`realign-main-tree` action (v2.27.0, NEW)** -- aligns a diverged NAS main tree (HEAD carries commits upstream does not, for example ahead 3 / behind 4 after upstream rewrote the same work) to the freshly fetched upstream tip. For every `<tip>..HEAD` commit and every path it touched, the blob must already be identical at the tip (`Test-CommitsSupersededByUpstream` in `upstream-baseline.ps1`); only then does it run `git checkout -B <branch> <tip>` and read HEAD back. Any differing path stops it with `BLOCKED LOCAL_COMMITS_NOT_SUPERSEDED`, listing commit sha, path and kind (`content-differs` / `missing-at-tip` / `deleted-in-commit-but-present-at-tip`) and changing nothing. Refuses on a detached HEAD or a dirty tracked file; untracked files are kept; HEAD already at the tip is `ALREADY_SYNCED`; the old HEAD sha is printed and stays reachable. Holds the lock, pushes nothing. Tests: `tests/self/realign-main-tree-behavior.ps1`, `tests/realign-main-tree.tests.ps1` (Live, RM1-RM6).
skill/synology-git-backend/SKILL.md: - **`realign-main-tree` action (v2.27.0, NEW)** -- aligns a diverged NAS main tree (HEAD carries commits upstream does not, for example ahead 3 / behind 4 after upstream rewrote the same work) to the freshly fetched upstream tip. For every `<tip>..HEAD` commit and every path it touched, the blob must already be identical at the tip (`Test-CommitsSupersededByUpstream` in `upstream-baseline.ps1`); only then does it run `git checkout -B <branch> <tip>` and read HEAD back. Any differing path stops it with `BLOCKED LOCAL_COMMITS_NOT_SUPERSEDED`, listing commit sha, path and kind (`content-differs` / `missing-at-tip` / `deleted-in-commit-but-present-at-tip`) and changing nothing. Refuses on a detached HEAD or a dirty tracked file; untracked files are kept; HEAD already at the tip is `ALREADY_SYNCED`; the old HEAD sha is printed and stays reachable. Holds the lock, pushes nothing. Tests: `tests/self/realign-main-tree-behavior.ps1`, `tests/realign-main-tree.tests.ps1` (Live, RM1-RM6).
skill/synology-git-backend/SKILL.md: `/sgb-spec-gate` checks this skill against `Synology-git-backend-SPEC.md` (the SPEC; it wins over any older item text). The question, answer and verdict rules are owned by `[[gate]]`; this section only lists the questions. Questions sgb-2..9 are judged from the files named in each question.
REFERENCED-FILES:
commands/auto-project-run.md
commands/close-check-rumi.md
commands/memory-consolidate.md
commands/sgb-spec-gate.md
project/space-install/README.md
project/synology-agent-script-maintain/README.md
README.md
skill/auto-project-run/README.md
skill/auto-project-run/SKILL.md
skill/close-check-rumi-scan/README.md
skill/close-check-rumi-scan/SKILL.md
skill/permission-lifecycle/archive/v1.1.0/README.md
skill/permission-lifecycle/archive/v1.2.0/README.md
skill/permission-lifecycle/archive/v1.2.1/README.md
skill/permission-lifecycle/archive/v1.3.0/README.md
skill/permission-lifecycle/archive/v1.6.2/README.md
skill/permission-lifecycle/archive/v1.6.2/SKILL.md
skill/permission-lifecycle/archive/v1.7.0/README.md
skill/permission-lifecycle/archive/v1.7.0/SKILL.md
skill/permission-lifecycle/README.md
skill/permission-lifecycle/SKILL.md
skill/synology-agent-script/README.md
skill/synology-agent-script/SKILL.md
skill/synology-git-backend/README.md
skill/synology-git-backend/SKILL.md
CHECK-REFERENCES: exit=0 paths=11 files=25
```
exit=0
- PROJECT-RUN-MARK: end kind=DONE at=2026-11-02T22:54:28+08:00

## Contract review log

Dispatch issued for round 1.

### Contract review round 1

```text
contract-review-1 | yes | evidence: item `## Contract` correspondence table rows 1-11 (items\todo-sgb-no-action-to-realign-diverged-main-tree-20261029.md lines 56-70) against the item body lines 8-33 | deviation:
contract-review-2 | no | evidence: item `## Contract` criteria 3, 4, 5 (lines 49-51) and project-run SKILL.md section 15 point 2 (line 159) | deviation: Criteria 3, 4 and 5 are written as the exit code of a single scenario (Live "RM2", "RM3", "RM4", "RM5", "RM6"). They name no test file for the Live test, and a scenario has no exit code of its own apart from its test file's. Criterion 3 has the same problem with the "behavior 的未取代案例". The reviewer cannot tell which script's exit code decides these. Criterion 2 names `tests/realign-main-tree.tests.ps1` for RM1, but the same scenario-exit-code wording applies. Fix: name the test file and use that file's exit code, or write what the scenario's PASS line looks like and where it is stored.
contract-review-3 | yes | evidence: item `## Contract` criteria 1-8 (lines 47-54); every criterion is decided by a script or test result, so there is no separate judgment criterion | deviation:
```

Verdict: CONTINUE (round 1, no on question 2)
Script output (exit 1): CONTINUE: round 1, no on question 2; amend the Contract (SKILL section 15 point 6), run check-contract-ready.ps1, commit, then -Dispatch for a new fresh reviewer

Dispatch issued for round 2.

### Contract review round 2

```text
contract-review-1 | yes | evidence: item `## Contract` correspondence table rows 1-11 (lines 56-70) against the item body lines 8-33 and the 2026-10-29 simply-check instruction at lines 23-25; every product sentence maps to criteria 1-8, and the process and narrative sentences (rows 7-11) are marked out of scope with reasons | deviation:
contract-review-2 | yes | evidence: item `## Contract` criteria 1-8 (lines 47-54) against project-run SKILL.md section 15 point 2 (line 159) and point 7 (line 164); each criterion is decided by the exit code of a named test file (criteria 1 to 7) or by the `SELF-TESTS-EXIT:` line and `tests/run-offline.ps1` exit code recorded in `## Session Log` (criterion 8), and the counts inside criteria 2 and 7 are checked inside those tests | deviation:
contract-review-3 | yes | evidence: item `## Contract` criteria 1-8 (lines 47-54); every criterion is decided by a script or test result, so there is no separate judgment criterion | deviation:
```

Verdict: PASS (round 2, all three questions yes)
Script output (exit 0): PASS: round 2, all three questions yes; the Contract is fixed for the run
Contract hash at PASS: cb9fa65be24964e9

## Final check log

### gate-qa round 1 (2026-11-02)

```text
qa-15.1 | yes | evidence: Session Log label branch-static-v2270 (exit=0); synology-git-backend.ps1 ValidateSet line 446, describe capabilities line 500, $mutatingActions line 511, action block line 2764 |
qa-15.2 | yes | evidence: Session Log branch-behavior (exit=0), branch-live-rm (RM1-RM6 GREEN, exit=0); tests/realign-main-tree.tests.ps1:71-78 |
qa-15.3 | yes | evidence: branch-behavior and branch-live-rm exit-0 records; RM2 tests/realign-main-tree.tests.ps1:80-89; BLOCKED LOCAL_COMMITS_NOT_SUPERSEDED at synology-git-backend.ps1:2786-2788 |
qa-15.4 | yes | evidence: branch-live-rm RM3 detached HEAD, RM4 dirty tracked, RM5 untracked preserved, RM6 already at tip; synology-git-backend.ps1:2770, 2772 |
qa-15.5 | yes | evidence: tests/realign-main-tree.tests.ps1 RM6 lines 123-131 (ALREADY_SYNCED, HEAD unchanged); branch-live-rm exit=0; synology-git-backend.ps1:2779 |
qa-15.6 | yes | evidence: Session Log branch-dryrun-contract (exit=0): DRYRUN_UNSUPPORTED, state before == after, no write-type remote command; synology-git-backend.ps1:511, :1601 before lock :1606 |
qa-15.7 | yes | evidence: v2270 static test PASS and version-above-baseline.ps1 PASS (2.27.0); SKILL.md:4,20,24,54; README 27 contract actions; SPEC section 4 row line 70 |
qa-15.8 | yes | evidence: baseline-self-tests 28/28 exit 0, baseline-offline exit 0; after-self-tests-clean 30/30 exit 0, after-run-offline-clean exit 0 |
qa-16 | yes | evidence: item.md lines 56-70 correspondence table (11 rows), Session Log contract-ready record, Contract review round 2 question 1 yes; verbatim lines 1-33 have no deleted lines in git diff 47ffb8f HEAD |
qa-17 | yes | evidence: State Tracker branch b1, exec-20261102-sgb-realign-main-tree-b1; ~/.claude/executions/_audit.log line 55 COMPLETE items=39 |
qa-18 | yes | evidence: SKILL.md version v2.27.0 consistent with ps1 header and describe; references and references-full exit=0; after-self-tests-clean run=30 green=30 red=0, SELF-TESTS-EXIT: 0 |
qa-19 | yes | evidence: git diff --name-only 47ffb8f HEAD lists 11 files, all Contract outcomes |
qa-20 | yes | evidence: STATE.md line 294 links items/todo-sgb-no-action-to-realign-diverged-main-tree-20261029/item.md; folder prefix todo-, status todo |
qa-21 | yes | evidence: git diff --stat 47ffb8f HEAD: only one-for-one replacements and additions required by the Contract; no new gate question, record format or rule |
```

Notes (do not change the verdict):
- qa-15.1-15.4 reviewer: the Live RM1-RM6 and dryrun-contract records predate commit 2b7bdde, which only changed comments, two test comment lines and one static-test line; behavior and static tests were rerun GREEN afterwards (after-self-tests-clean).
- qa-15.6 reviewer: no -DryRun test line names "no fetch" explicitly; it is covered by the "no write-type remote command" assertion and the -DryRun check running before the lock.
- qa-15.8 reviewer: the after-self-tests-rerun reds were attributed to two concurrent run-offline processes by this run; the clean rerun is green.

GATE qa PASS

## Closeout (2026-11-02)

- check-state-items-consistency.ps1 before closeout: no findings, exit 0.
- Renamed to done-, moved to archive/, STATE.md row moved to completed (completed 220 -> 221, pending 58 -> 57).
- check-state-items-consistency.ps1 after closeout: no findings, exit 0.
- The three gate-qa notes describe no gap against any requirement; no separate todo item was filed for them.
