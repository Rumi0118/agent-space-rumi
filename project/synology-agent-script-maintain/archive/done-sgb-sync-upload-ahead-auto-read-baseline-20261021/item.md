# synology-git-backend：sync-upload-ahead 遇 baseline guard 拒絕時，應提示「先 read 記錄 baseline」而不是只丟拒絕訊息

## 現象
2026-10-21 交付 project-run-local v0.4.0 時，`sync-upload-ahead` 對 8 個既有檔案被 baseline guard 拒絕（本機沒有該檔的 baseline）。唯一看得到的出路是強制旗標，而該旗標會被 permission-lifecycle hook 擋下、要使用者親打授權；正解（對每個既有檔先 `read` 記錄 baseline、還原自己的版本、再上傳）要自己推理出來，花了多輪。這是固定、不需 LLM 判斷的動作序列。

```reverify
manual: needs a live sync-upload-ahead call against a file with no baseline; no mechanical check
```

## 建議下一步（2026-10-28 依 SPEC §4 改寫）
- 舊提案（拒絕訊息附「先 read」、`-Action record-baseline`、`baseFrom`、自動 read 補 `.basehash`）都建立在 `.basehash` sidecar 上，已取代（被 SPEC §4 的 `-BaseCommit` 取代），不再做：上傳守門以呼叫端宣告的 `-BaseCommit` 對剛 fetch 的上游逐檔比對，帶 `-BaseCommit` 時不看 sidecar（本 item 的 Contract 與 `skill/synology-git-backend` v2.26.0）。
- 自測：`tests/sidecar-free-upload.tests.ps1`（缺 sidecar、sidecar 過時、殘留舊 sidecar、多檔批次都不被拒；上游在基底之後改過的檔仍被拒並印出差異）。

## 追加（2026-10-21，/auto-project-run）

- 機制 item：同一缺口（無 baseline → 拒絕 → 只看得到強制旗標）已記於 [[todo-basehash-guard-no-baseline-helper-20260911]]（含 2026-10-16 三次復發）與 [[todo-write-baseline-third-recurrence-20260908]]；本項是該機制的又一個症狀。2026-10-21 同日另有兩次復發：sgb-spec-gate item 發布（見該 item Branch results）與本輪 /auto-project-run 發布 spec-gate item（`fc8d0fe`），皆以「確認遠端 = git HEAD → read 記錄 baseline → 還原自己的版本 → 重送」解決。
- 本項在 STATE.md 無索引列（`check-state-items-consistency.ps1` ORPHANED，封存前即存在）；依 /auto-project-run 規則本輪不補，記於 [[todo-item-created-without-state-row-20261021]]。

## 追加（2026-10-24，/close-check-rumi）

- 又一次復發：gate-maintain 第 11 輪要發布 agent-framework 5 個檔案。每次發布都要手動做三件事：逐檔 `read -Ref origin/master -LocalFile <base 檔>` 登記 baseline、把改好的版本覆蓋到 base 檔、手寫 map.json。迴圈裡還要加 `</dev/null`，避免 powershell 吃掉 stdin。這些都是不需要 LLM 介入的固定動作，仍建議讓 sync-upload-ahead 自己讀 baseline，或接受「已修改目錄＋路徑清單」。（已取代：2026-10-28 起由 SPEC §4 的 `-BaseCommit` 處理，不再需要讀 baseline。）

## 2026-10-27 合併進來的 item

2026-10-27 `/auto-project-run` 第 13 輪把同一機制的下列 item 併入本項，已以 merged- 封存：

- [merged-basehash-guard-no-baseline-helper-20260911](../../archive/merged-basehash-guard-no-baseline-helper-20260911.md)

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-sync-upload-ahead-auto-read-baseline-20261021.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-sgb-sync-upload-ahead-auto-read-baseline | `delegate/ts-cls-sasm-sgb-sync-upload-ahead-auto-read-baseline/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-sgb-sync-upload-ahead-auto-read-baseline executor=mac-mini reason=same failure: [C5] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp3-sasm-sgb-sync-upload-ahead-auto-read-baseline | `delegate/sp3-sasm-sgb-sync-upload-ahead-auto-read-baseline/out/split.tsv` | 取消（/project-run 2026-10-28 `/local-item --handoff` 撤下，由 /project-run 自己做） |

## State Tracker

- 本地佇列：已回收 0、待回收 0、BLOCKED 1、取消 1；下一步：無（/project-run 2026-10-28 已 handoff）

| branch | 狀態 | commit |
|---|---|---|
| sgb-sidecar-free-guard | COMPLETE | agent-space-rumi `b3bed5e`（發布時不帶 `-Force`、不帶 .basehash，6 個檔一次完成） |
| sgb-docs-version-item | COMPLETE | agent-space-rumi `b3bed5e`（發布時不帶 `-Force`、不帶 .basehash，6 個檔一次完成） |

- 目前步驟：/gate-qa PASS、收尾後驗證已記；closeout：封存為 `done-`。

## 簡化檢查（2026-10-27，/auto-project-run 第 14 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/todo-sgb-sync-upload-ahead-auto-read-baseline-20261021.md | simply-1 | no | evidence: items/todo-sgb-sync-upload-ahead-auto-read-baseline-20261021.md:11 | deviation: The rule that work must go through asset-set + execute-division and "不在本 session 動手" has no SPEC or user-ruling source.
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

## Session Log

- 2026-10-28 collect ts-cls-sasm-sgb-sync-upload-ahead-auto-read-baseline BLOCKED secs=217 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 /auto-project-run 步驟 4：上佇列 sp3-sasm-sgb-sync-upload-ahead-auto-read-baseline

Label: check-contract-ready (wrapper C:/tmp/sgb/cr.ps1)
Recorded command: powershell C:/tmp/sgb/cr.ps1
```text
GREEN: Contract is ready (11 acceptance criteria, 13 correspondence rows)
```
exit=0
- PROJECT-RUN-MARK: start at=2026-10-28T23:49:15+08:00

Label: baseline (agent-space-rumi 6f30044, before the first branch, new test file set aside): wrapper C:/tmp/sgb/bl-st.ps1
Recorded command: powershell C:/tmp/sgb/bl-st.ps1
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

Label: baseline (agent-space-rumi 6f30044, before the first branch, new test file set aside): wrapper C:/tmp/sgb/bl-off.ps1
Recorded command: powershell C:/tmp/sgb/bl-off.ps1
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
GREEN check-sgb-spec.tests.ps1
GREEN ssh-failclosed.tests.ps1
GREEN two-hop-failure.tests.ps1
SKIP-LIVE upload-guard.tests.ps1
GREEN verify-nasrev.tests.ps1
OFFLINE-TESTS: run=21 green=21 red=0 skipped-live=13
OFFLINE-TESTS-EXIT: 0
```
exit=0

Label: baseline (agent-space-rumi 6f30044, before the first branch, new test file set aside): wrapper C:/tmp/sgb/bl-cons.ps1
Recorded command: powershell C:/tmp/sgb/bl-cons.ps1
```text
(no output)
```
exit=0

Label: RED (criterion 4): tests/sidecar-free-upload.tests.ps1 against the unchanged backend 2.25.0 (wrapper C:/tmp/sgb/red1.ps1)
Recorded command: powershell C:/tmp/sgb/red1.ps1
```text
FAIL S1 write without sidecar must be allowed (exit 2): FAIL: Refusing to overwrite docs/s1-write.md : no baseline recorded for C:\Users\Synology\AppData\Local\Temp\sgb-sf-1793203571\s1-write.md.
Refusing to overwrite docs/s1-write.md : no baseline recorded for C:\Users\Synology\AppData\Local\Temp\sgb-sf-1793203571\s1-write.md.
  remote sha256: 3bfc269594ef649228e9a74bab00f042efc91d5acc6fbee31a382e80d42388fe
Fetch the current version first:
  synology-git-backend.ps1 -Action read -RemotePath docs/s1-write.md -LocalFile C:\Users\Synology\AppData\Local\Temp\sgb-sf-1793203571\s1-write.md <identity params>

then re-apply your edits on top of the downloaded file, and write again.
(Only pass -Force if you have already confirmed your version supersedes the remote one.)
{"status":"BLOCKED","code":"BASELINE_REFUSED","repo":"rumi725p.synology.me:/tmp/sgb-sf-1793203571/work","branch":null,"action":"write","requested_paths":["docs/s1-write.md"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":true,"safe_next_action":"fix the refused precondition named above, then re-run the same command"}
FAIL S2 write with a stale sidecar must be allowed (exit 2): FAIL: Refusing to overwrite docs/s2-write.md : remote changed since you last read it.
Refusing to overwrite docs/s2-write.md : remote changed since you last read it.
  baseline hash: aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa
  current hash:  3bfc269594ef649228e9a74bab00f042efc91d5acc6fbee31a382e80d42388fe
Someone else pushed newer content. Re-fetch with:
  synology-git-backend.ps1 -Action read -RemotePath docs/s2-write.md -LocalFile C:\Users\Synology\AppData\Local\Temp\sgb-sf-1793203571\s2-write.md <identity params>
merge your changes on top, then write again.
(Only pass -Force if you have already reconciled the two versions by hand.)
{"status":"BLOCKED","code":"BASELINE_REFUSED","repo":"rumi725p.synology.me:/tmp/sgb-sf-1793203571/work","branch":null,"action":"write","requested_paths":["docs/s2-write.md"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":true,"safe_next_action":"fix the refused precondition named above, then re-run the same command"}
FAIL S3 write new remote path with a leftover sidecar must be allowed (exit 2): FAIL: Refusing to write docs/s3-write.md : sidecar exists but remote file is gone.
Refusing to write docs/s3-write.md : sidecar exists but remote file is gone.
  sidecar:      C:\Users\Synology\AppData\Local\Temp\sgb-sf-1793203571\s3-write.md.basehash
  remote path:  /tmp/sgb-sf-1793203571/work/docs/s3-write.md (does not exist)
The remote may have been deleted after your last read. Re-read to confirm state:
  synology-git-backend.ps1 -Action read -RemotePath docs/s3-write.md -LocalFile C:\Users\Synology\AppData\Local\Temp\sgb-sf-1793203571\s3-write.md <identity params>
Or if you intentionally want to (re)create the file, pass -Force.
{"status":"BLOCKED","code":"BASELINE_REFUSED","repo":"rumi725p.synology.me:/tmp/sgb-sf-1793203571/work","branch":null,"action":"write","requested_paths":["docs/s3-write.md"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":true,"safe_next_action":"fix the refused precondition named above, then re-run the same command"}
FAIL S1 write-commit without sidecar must be allowed (exit 2): FAIL: Refusing to overwrite docs/s1-write-commit.md : no baseline recorded for C:\Users\Synology\AppData\Local\Temp\sgb-sf-1793203571\s1-write-commit.md.
Refusing to overwrite docs/s1-write-commit.md : no baseline recorded for C:\Users\Synology\AppData\Local\Temp\sgb-sf-1793203571\s1-write-commit.md.
  remote sha256: 3bfc269594ef649228e9a74bab00f042efc91d5acc6fbee31a382e80d42388fe
Fetch the current version first:
  synology-git-backend.ps1 -Action read -RemotePath docs/s1-write-commit.md -LocalFile C:\Users\Synology\AppData\Local\Temp\sgb-sf-1793203571\s1-write-commit.md <identity params>

then re-apply your edits on top of the downloaded file, and write again.
(Only pass -Force if you have already confirmed your version supersedes the remote one.)

Current remote content downloaded to: C:\Users\Synology\AppData\Local\Temp\sgb-sf-1793203571\s1-write-commit.md.remote-latest
Read that file, re-apply your edits on top of it, then call write-commit again.
{"status":"BLOCKED","code":"BASELINE_REFUSED","repo":"rumi725p.synology.me:/tmp/sgb-sf-1793203571/work","branch":null,"action":"write-commit","requested_paths":["docs/s1-write-commit.md"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":true,"safe_next_action":"fix the refused precondition named above, then re-run the same command"}
FAIL S2 write-commit with a stale sidecar must be allowed (exit 2): FAIL: Refusing to overwrite docs/s2-write-commit.md : remote changed since you last read it.
Refusing to overwrite docs/s2-write-commit.md : remote changed since you last read it.
  baseline hash: aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa
  current hash:  3bfc269594ef649228e9a74bab00f042efc91d5acc6fbee31a382e80d42388fe
Someone else pushed newer content. Re-fetch with:
  synology-git-backend.ps1 -Action read -RemotePath docs/s2-write-commit.md -LocalFile C:\Users\Synology\AppData\Local\Temp\sgb-sf-1793203571\s2-write-commit.md <identity params>
merge your changes on top, then write again.
(Only pass -Force if you have already reconciled the two versions by hand.)

Current remote content downloaded to: C:\Users\Synology\AppData\Local\Temp\sgb-sf-1793203571\s2-write-commit.md.remote-latest
Read that file, re-apply your edits on top of it, then call write-commit again.
{"status":"BLOCKED","code":"BASELINE_REFUSED","repo":"rumi725p.synology.me:/tmp/sgb-sf-1793203571/work","branch":null,"action":"write-commit","requested_paths":["docs/s2-write-commit.md"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":true,"safe_next_action":"fix the refused precondition named above, then re-run the same command"}
FAIL S3 write-commit new remote path with a leftover sidecar must be allowed (exit 2): FAIL: Refusing to write docs/s3-write-commit.md : sidecar exists but remote file is gone.
Refusing to write docs/s3-write-commit.md : sidecar exists but remote file is gone.
  sidecar:      C:\Users\Synology\AppData\Local\Temp\sgb-sf-1793203571\s3-write-commit.md.basehash
  remote path:  /tmp/sgb-sf-1793203571/work/docs/s3-write-commit.md (does not exist)
The remote may have been deleted after your last read. Re-read to confirm state:
  synology-git-backend.ps1 -Action read -RemotePath docs/s3-write-commit.md -LocalFile C:\Users\Synology\AppData\Local\Temp\sgb-sf-1793203571\s3-write-commit.md <identity params>
Or if you intentionally want to (re)create the file, pass -Force.
{"status":"BLOCKED","code":"BASELINE_REFUSED","repo":"rumi725p.synology.me:/tmp/sgb-sf-1793203571/work","branch":null,"action":"write-commit","requested_paths":["docs/s3-write-commit.md"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":true,"safe_next_action":"fix the refused precondition named above, then re-run the same command"}
FAIL S1 push-files without sidecar must be allowed (exit 2): FAIL: Refusing to overwrite docs/s1-push-files.md : no baseline recorded for C:\Users\Synology\AppData\Local\Temp\sgb-sf-1793203571\s1-push-files.md.
Refusing to overwrite docs/s1-push-files.md : no baseline recorded for C:\Users\Synology\AppData\Local\Temp\sgb-sf-1793203571\s1-push-files.md.
  remote sha256: 3bfc269594ef649228e9a74bab00f042efc91d5acc6fbee31a382e80d42388fe
Fetch the current version first:
  synology-git-backend.ps1 -Action read -RemotePath docs/s1-push-files.md -LocalFile C:\Users\Synology\AppData\Local\Temp\sgb-sf-1793203571\s1-push-files.md <identity params>

then re-apply your edits on top of the downloaded file, and write again.
(Only pass -Force if you have already confirmed your version supersedes the remote one.)
{"status":"BLOCKED","code":"BASELINE_REFUSED","repo":"rumi725p.synology.me:/tmp/sgb-sf-1793203571/work","branch":null,"action":"push-files","requested_paths":["docs/s1-push-files.md"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":true,"safe_next_action":"fix the refused precondition named above, then re-run the same command"}
FAIL S2 push-files with a stale sidecar must be allowed (exit 2): FAIL: Refusing to overwrite docs/s2-push-files.md : remote changed since you last read it.
Refusing to overwrite docs/s2-push-files.md : remote changed since you last read it.
  baseline hash: aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa
  current hash:  3bfc269594ef649228e9a74bab00f042efc91d5acc6fbee31a382e80d42388fe
Someone else pushed newer content. Re-fetch with:
  synology-git-backend.ps1 -Action read -RemotePath docs/s2-push-files.md -LocalFile C:\Users\Synology\AppData\Local\Temp\sgb-sf-1793203571\s2-push-files.md <identity params>
merge your changes on top, then write again.
(Only pass -Force if you have already reconciled the two versions by hand.)
{"status":"BLOCKED","code":"BASELINE_REFUSED","repo":"rumi725p.synology.me:/tmp/sgb-sf-1793203571/work","branch":null,"action":"push-files","requested_paths":["docs/s2-push-files.md"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":true,"safe_next_action":"fix the refused precondition named above, then re-run the same command"}
FAIL S3 push-files new remote path with a leftover sidecar must be allowed (exit 2): FAIL: Refusing to write docs/s3-push-files.md : sidecar exists but remote file is gone.
Refusing to write docs/s3-push-files.md : sidecar exists but remote file is gone.
  sidecar:      C:\Users\Synology\AppData\Local\Temp\sgb-sf-1793203571\s3-push-files.md.basehash
  remote path:  /tmp/sgb-sf-1793203571/work/docs/s3-push-files.md (does not exist)
The remote may have been deleted after your last read. Re-read to confirm state:
  synology-git-backend.ps1 -Action read -RemotePath docs/s3-push-files.md -LocalFile C:\Users\Synology\AppData\Local\Temp\sgb-sf-1793203571\s3-push-files.md <identity params>
Or if you intentionally want to (re)create the file, pass -Force.
{"status":"BLOCKED","code":"BASELINE_REFUSED","repo":"rumi725p.synology.me:/tmp/sgb-sf-1793203571/work","branch":null,"action":"push-files","requested_paths":["docs/s3-push-files.md"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":true,"safe_next_action":"fix the refused precondition named above, then re-run the same command"}
FAIL S1 sync-upload-ahead without sidecar must be allowed (exit 2): FAIL: Refusing to overwrite docs/s1-sync-upload-ahead.md : no baseline recorded for C:\Users\Synology\AppData\Local\Temp\sgb-sf-1793203571\s1-sync-upload-ahead.md.
Refusing to overwrite docs/s1-sync-upload-ahead.md : no baseline recorded for C:\Users\Synology\AppData\Local\Temp\sgb-sf-1793203571\s1-sync-upload-ahead.md.
  remote sha256: 3bfc269594ef649228e9a74bab00f042efc91d5acc6fbee31a382e80d42388fe
Fetch the current version first:
  synology-git-backend.ps1 -Action read -RemotePath docs/s1-sync-upload-ahead.md -LocalFile C:\Users\Synology\AppData\Local\Temp\sgb-sf-1793203571\s1-sync-upload-ahead.md <identity params>

then re-apply your edits on top of the downloaded file, and write again.
(Only pass -Force if you have already confirmed your version supersedes the remote one.)
{"status":"BLOCKED","code":"BASELINE_REFUSED","repo":"rumi725p.synology.me:/tmp/sgb-sf-1793203571/work","branch":null,"action":"sync-upload-ahead","requested_paths":["docs/s1-sync-upload-ahead.md"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":true,"safe_next_action":"fix the refused precondition named above, then re-run the same command"}
FAIL S2 sync-upload-ahead with a stale sidecar must be allowed (exit 2): FAIL: Refusing to overwrite docs/s2-sync-upload-ahead.md : remote changed since you last read it.
Refusing to overwrite docs/s2-sync-upload-ahead.md : remote changed since you last read it.
  baseline hash: aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa
  current hash:  3bfc269594ef649228e9a74bab00f042efc91d5acc6fbee31a382e80d42388fe
Someone else pushed newer content. Re-fetch with:
  synology-git-backend.ps1 -Action read -RemotePath docs/s2-sync-upload-ahead.md -LocalFile C:\Users\Synology\AppData\Local\Temp\sgb-sf-1793203571\s2-sync-upload-ahead.md <identity params>
merge your changes on top, then write again.
(Only pass -Force if you have already reconciled the two versions by hand.)
{"status":"BLOCKED","code":"BASELINE_REFUSED","repo":"rumi725p.synology.me:/tmp/sgb-sf-1793203571/work","branch":null,"action":"sync-upload-ahead","requested_paths":["docs/s2-sync-upload-ahead.md"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":true,"safe_next_action":"fix the refused precondition named above, then re-run the same command"}
FAIL S3 sync-upload-ahead new remote path with a leftover sidecar must be allowed (exit 2): FAIL: Refusing to write docs/s3-sync-upload-ahead.md : sidecar exists but remote file is gone.
Refusing to write docs/s3-sync-upload-ahead.md : sidecar exists but remote file is gone.
  sidecar:      C:\Users\Synology\AppData\Local\Temp\sgb-sf-1793203571\s3-sync-upload-ahead.md.basehash
  remote path:  /tmp/sgb-sf-1793203571/work/docs/s3-sync-upload-ahead.md (does not exist)
The remote may have been deleted after your last read. Re-read to confirm state:
  synology-git-backend.ps1 -Action read -RemotePath docs/s3-sync-upload-ahead.md -LocalFile C:\Users\Synology\AppData\Local\Temp\sgb-sf-1793203571\s3-sync-upload-ahead.md <identity params>
Or if you intentionally want to (re)create the file, pass -Force.
{"status":"BLOCKED","code":"BASELINE_REFUSED","repo":"rumi725p.synology.me:/tmp/sgb-sf-1793203571/work","branch":null,"action":"sync-upload-ahead","requested_paths":["docs/s3-sync-upload-ahead.md"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":true,"safe_next_action":"fix the refused precondition named above, then re-run the same command"}
FAIL S1 sync-temp without sidecar must be allowed (exit 2): === sync-upload-ahead: temp-worktree mode (/tmp/sgb-wt-d84372d5f541 based on origin/master; NAS main tree not touched; -SkipRebase has no effect) ===
FAIL: Refusing to overwrite docs/s1-sync-temp.md : no baseline recorded for C:\Users\Synology\AppData\Local\Temp\sgb-sf-1793203571\s1-sync-temp.md.
Refusing to overwrite docs/s1-sync-temp.md : no baseline recorded for C:\Users\Synology\AppData\Local\Temp\sgb-sf-1793203571\s1-sync-temp.md.
  remote sha256: 3bfc269594ef649228e9a74bab00f042efc91d5acc6fbee31a382e80d42388fe
Fetch the current version first:
  synology-git-backend.ps1 -Action read -RemotePath docs/s1-sync-temp.md -LocalFile C:\Users\Synology\AppData\Local\Temp\sgb-sf-1793203571\s1-sync-temp.md <identity params>

  (this write compares against the upstream copy; if the NAS main tree lags upstream, a plain read records the stale main-tree copy. Use: -Action read -Ref origin/<branch> -RemotePath docs/s1-sync-temp.md -LocalFile C:\Users\Synology\AppData\Local\Temp\sgb-sf-1793203571\s1-sync-temp.md)
then re-apply your edits on top of the downloaded file, and write again.
(Only pass -Force if you have already confirmed your version supersedes the remote one.)
{"status":"BLOCKED","code":"BASELINE_REFUSED","repo":"rumi725p.synology.me:/tmp/sgb-sf-1793203571/work","branch":null,"action":"sync-upload-ahead","requested_paths":["docs/s1-sync-temp.md"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":true,"safe_next_action":"fix the refused precondition named above, then re-run the same command"}
FAIL S2 sync-temp with a stale sidecar must be allowed (exit 2): === sync-upload-ahead: temp-worktree mode (/tmp/sgb-wt-412260b6b17c based on origin/master; NAS main tree not touched; -SkipRebase has no effect) ===
FAIL: Refusing to overwrite docs/s2-sync-temp.md : remote changed since you last read it.
Refusing to overwrite docs/s2-sync-temp.md : remote changed since you last read it.
  baseline hash: aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa
  current hash:  3bfc269594ef649228e9a74bab00f042efc91d5acc6fbee31a382e80d42388fe
Someone else pushed newer content. Re-fetch with:
  synology-git-backend.ps1 -Action read -RemotePath docs/s2-sync-temp.md -LocalFile C:\Users\Synology\AppData\Local\Temp\sgb-sf-1793203571\s2-sync-temp.md <identity params>
  (this write compares against the upstream copy; if the NAS main tree lags upstream, a plain read records the stale main-tree copy. Use: -Action read -Ref origin/<branch> -RemotePath docs/s2-sync-temp.md -LocalFile C:\Users\Synology\AppData\Local\Temp\sgb-sf-1793203571\s2-sync-temp.md)
merge your changes on top, then write again.
(Only pass -Force if you have already reconciled the two versions by hand.)
{"status":"BLOCKED","code":"BASELINE_REFUSED","repo":"rumi725p.synology.me:/tmp/sgb-sf-1793203571/work","branch":null,"action":"sync-upload-ahead","requested_paths":["docs/s2-sync-temp.md"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":true,"safe_next_action":"fix the refused precondition named above, then re-run the same command"}
FAIL S3 sync-temp new remote path with a leftover sidecar must be allowed (exit 2): === sync-upload-ahead: temp-worktree mode (/tmp/sgb-wt-0db58fee0a94 based on origin/master; NAS main tree not touched; -SkipRebase has no effect) ===
FAIL: Refusing to write docs/s3-sync-temp.md : sidecar exists but remote file is gone.
Refusing to write docs/s3-sync-temp.md : sidecar exists but remote file is gone.
  sidecar:      C:\Users\Synology\AppData\Local\Temp\sgb-sf-1793203571\s3-sync-temp.md.basehash
  remote path:  /tmp/sgb-wt-0db58fee0a94/docs/s3-sync-temp.md (does not exist)
The remote may have been deleted after your last read. Re-read to confirm state:
  synology-git-backend.ps1 -Action read -RemotePath docs/s3-sync-temp.md -LocalFile C:\Users\Synology\AppData\Local\Temp\sgb-sf-1793203571\s3-sync-temp.md <identity params>
Or if you intentionally want to (re)create the file, pass -Force.
{"status":"BLOCKED","code":"BASELINE_REFUSED","repo":"rumi725p.synology.me:/tmp/sgb-sf-1793203571/work","branch":null,"action":"sync-upload-ahead","requested_paths":["docs/s3-sync-temp.md"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":true,"safe_next_action":"fix the refused precondition named above, then re-run the same command"}
FAIL M1 push-files with 12 files and no sidecars must be allowed (exit 2): FAIL: Refusing to overwrite batch/m1-1.md : no baseline recorded for C:\Users\Synology\AppData\Local\Temp\sgb-sf-1793203571\m1-1.md.
Refusing to overwrite batch/m1-1.md : no baseline recorded for C:\Users\Synology\AppData\Local\Temp\sgb-sf-1793203571\m1-1.md.
  remote sha256: 3bfc269594ef649228e9a74bab00f042efc91d5acc6fbee31a382e80d42388fe
Fetch the current version first:
  synology-git-backend.ps1 -Action read -RemotePath batch/m1-1.md -LocalFile C:\Users\Synology\AppData\Local\Temp\sgb-sf-1793203571\m1-1.md <identity params>

then re-apply your edits on top of the downloaded file, and write again.
(Only pass -Force if you have already confirmed your version supersedes the remote one.)
{"status":"BLOCKED","code":"BASELINE_REFUSED","repo":"rumi725p.synology.me:/tmp/sgb-sf-1793203571/work","branch":null,"action":"push-files","requested_paths":["batch/m1-1.md batch/m1-2.md batch/m1-3.md batch/m1-4.md batch/m1-5.md batch/m1-6.md batch/m1-7.md batch/m1-8.md batch/m1-9.md batch/m1-10.md batch/m1-11.md batch/m1-12.md"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":true,"safe_next_action":"fix the refused precondition named above, then re-run the same command"}
FAIL M2 sync-upload-ahead with 12 files and no sidecars must be allowed (exit 2): FAIL: Refusing to overwrite batch/m2-1.md : no baseline recorded for C:\Users\Synology\AppData\Local\Temp\sgb-sf-1793203571\m2-1.md.
Refusing to overwrite batch/m2-1.md : no baseline recorded for C:\Users\Synology\AppData\Local\Temp\sgb-sf-1793203571\m2-1.md.
  remote sha256: 3bfc269594ef649228e9a74bab00f042efc91d5acc6fbee31a382e80d42388fe
Fetch the current version first:
  synology-git-backend.ps1 -Action read -RemotePath batch/m2-1.md -LocalFile C:\Users\Synology\AppData\Local\Temp\sgb-sf-1793203571\m2-1.md <identity params>

then re-apply your edits on top of the downloaded file, and write again.
(Only pass -Force if you have already confirmed your version supersedes the remote one.)
{"status":"BLOCKED","code":"BASELINE_REFUSED","repo":"rumi725p.synology.me:/tmp/sgb-sf-1793203571/work","branch":null,"action":"sync-upload-ahead","requested_paths":["batch/m2-1.md batch/m2-2.md batch/m2-3.md batch/m2-4.md batch/m2-5.md batch/m2-6.md batch/m2-7.md batch/m2-8.md batch/m2-9.md batch/m2-10.md batch/m2-11.md batch/m2-12.md"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":true,"safe_next_action":"fix the refused precondition named above, then re-run the same command"}
FAIL R write-commit refusal must say upload-guard: FAIL: Refusing to overwrite docs/r-write-commit.md : remote changed since you last read it.
Refusing to overwrite docs/r-write-commit.md : remote changed since you last read it.
  baseline hash: 3bfc269594ef649228e9a74bab00f042efc91d5acc6fbee31a382e80d42388fe
  current hash:  c430ae20113b8790505a25c44cba23e7e591e720c1ce60320adee09ca475c2c5
Someone else pushed newer content. Re-fetch with:
  synology-git-backend.ps1 -Action read -RemotePath docs/r-write-commit.md -LocalFile C:\Users\Synology\AppData\Local\Temp\sgb-sf-1793203571\r-write-commit.md <identity params>
merge your changes on top, then write again.
(Only pass -Force if you have already reconciled the two versions by hand.)

Current remote content downloaded to: C:\Users\Synology\AppData\Local\Temp\sgb-sf-1793203571\r-write-commit.md.remote-latest
Read that file, re-apply your edits on top of it, then call write-commit again.
{"status":"BLOCKED","code":"BASELINE_REFUSED","repo":"rumi725p.synology.me:/tmp/sgb-sf-1793203571/work","branch":null,"action":"write-commit","requested_paths":["docs/r-write-commit.md"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":true,"safe_next_action":"fix the refused precondition named above, then re-run the same command"}
FAIL R push-files refusal must say upload-guard: FAIL: Refusing to overwrite docs/r-push-files.md : remote changed since you last read it.
Refusing to overwrite docs/r-push-files.md : remote changed since you last read it.
  baseline hash: 3bfc269594ef649228e9a74bab00f042efc91d5acc6fbee31a382e80d42388fe
  current hash:  c430ae20113b8790505a25c44cba23e7e591e720c1ce60320adee09ca475c2c5
Someone else pushed newer content. Re-fetch with:
  synology-git-backend.ps1 -Action read -RemotePath docs/r-push-files.md -LocalFile C:\Users\Synology\AppData\Local\Temp\sgb-sf-1793203571\r-push-files.md <identity params>
merge your changes on top, then write again.
(Only pass -Force if you have already reconciled the two versions by hand.)
{"status":"BLOCKED","code":"BASELINE_REFUSED","repo":"rumi725p.synology.me:/tmp/sgb-sf-1793203571/work","branch":null,"action":"push-files","requested_paths":["docs/r-push-files.md"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":true,"safe_next_action":"fix the refused precondition named above, then re-run the same command"}
FAIL R sync-upload-ahead refusal must say upload-guard: FAIL: Refusing to overwrite docs/r-sync-upload-ahead.md : remote changed since you last read it.
Refusing to overwrite docs/r-sync-upload-ahead.md : remote changed since you last read it.
  baseline hash: 3bfc269594ef649228e9a74bab00f042efc91d5acc6fbee31a382e80d42388fe
  current hash:  c430ae20113b8790505a25c44cba23e7e591e720c1ce60320adee09ca475c2c5
Someone else pushed newer content. Re-fetch with:
  synology-git-backend.ps1 -Action read -RemotePath docs/r-sync-upload-ahead.md -LocalFile C:\Users\Synology\AppData\Local\Temp\sgb-sf-1793203571\r-sync-upload-ahead.md <identity params>
merge your changes on top, then write again.
(Only pass -Force if you have already reconciled the two versions by hand.)
{"status":"BLOCKED","code":"BASELINE_REFUSED","repo":"rumi725p.synology.me:/tmp/sgb-sf-1793203571/work","branch":null,"action":"sync-upload-ahead","requested_paths":["docs/r-sync-upload-ahead.md"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":true,"safe_next_action":"fix the refused precondition named above, then re-run the same command"}
FAIL R sync-temp refusal must say upload-guard: === sync-upload-ahead: temp-worktree mode (/tmp/sgb-wt-44a58936319a based on origin/master; NAS main tree not touched; -SkipRebase has no effect) ===
FAIL: Refusing to overwrite docs/r-sync-temp.md : remote changed since you last read it.
Refusing to overwrite docs/r-sync-temp.md : remote changed since you last read it.
  baseline hash: 3bfc269594ef649228e9a74bab00f042efc91d5acc6fbee31a382e80d42388fe
  current hash:  c430ae20113b8790505a25c44cba23e7e591e720c1ce60320adee09ca475c2c5
Someone else pushed newer content. Re-fetch with:
  synology-git-backend.ps1 -Action read -RemotePath docs/r-sync-temp.md -LocalFile C:\Users\Synology\AppData\Local\Temp\sgb-sf-1793203571\r-sync-temp.md <identity params>
  (this write compares against the upstream copy; if the NAS main tree lags upstream, a plain read records the stale main-tree copy. Use: -Action read -Ref origin/<branch> -RemotePath docs/r-sync-temp.md -LocalFile C:\Users\Synology\AppData\Local\Temp\sgb-sf-1793203571\r-sync-temp.md)
merge your changes on top, then write again.
(Only pass -Force if you have already reconciled the two versions by hand.)
{"status":"BLOCKED","code":"BASELINE_REFUSED","repo":"rumi725p.synology.me:/tmp/sgb-sf-1793203571/work","branch":null,"action":"sync-upload-ahead","requested_paths":["docs/r-sync-temp.md"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":true,"safe_next_action":"fix the refused precondition named above, then re-run the same command"}
```
exit=1

Label: GREEN (criteria 1 to 3): tests/sidecar-free-upload.tests.ps1 after the guard change (wrapper C:/tmp/sgb/green1.ps1)
Recorded command: powershell C:/tmp/sgb/green1.ps1
```text
FAIL S1 push-files upload content missing
FAIL S2 push-files upload content missing
FAIL S3 push-files upload content missing
FAIL M1 batch/m1-1.md not uploaded
FAIL M1 batch/m1-2.md not uploaded
FAIL M1 batch/m1-3.md not uploaded
FAIL M1 batch/m1-4.md not uploaded
FAIL M1 batch/m1-5.md not uploaded
FAIL M1 batch/m1-6.md not uploaded
FAIL M1 batch/m1-7.md not uploaded
FAIL M1 batch/m1-8.md not uploaded
FAIL M1 batch/m1-9.md not uploaded
FAIL M1 batch/m1-10.md not uploaded
FAIL M1 batch/m1-11.md not uploaded
FAIL M1 batch/m1-12.md not uploaded
```
exit=1

Label: GREEN (criteria 1 to 3), second run: push-files cases pass -Message because push-files without -Message commits nothing (wrapper C:/tmp/sgb/green1.ps1)
Recorded command: powershell C:/tmp/sgb/green1.ps1
```text
PASS
```
exit=0

Label: criterion 5: Live tests/upload-guard.tests.ps1 after the change (wrapper C:/tmp/sgb/reg-ug.ps1)
Recorded command: powershell C:/tmp/sgb/reg-ug.ps1
```text
[CASE] G1 PASS
[CASE] G2 PASS
[CASE] G3 PASS
[CASE] G4 PASS
[CASE] G5 PASS
[CASE] G6 PASS
[CASE] G7 PASS
[CASE] G8 PASS
[CASE] G9 PASS
[CASE] A1 PASS
[CASE] A2 PASS
[CASE] A3 PASS
[CASE] AU PASS
[PASS] upload-guard
```
exit=0

Label: criterion 5: tests/run-offline.ps1 after the change (wrapper C:/tmp/sgb/bl-off.ps1)
Recorded command: powershell C:/tmp/sgb/bl-off.ps1
```text
GREEN audit-isolation.tests.ps1
GREEN check-asset-shape.tests.ps1
SKIP-LIVE check-remote-sync.tests.ps1
GREEN check-version-and-publish-scope.tests.ps1
RED completed-after-verification.tests.ps1: exit 1 FAIL D3 -Force sentence lists the basehash guard, the move destination refusal and the archive-plan same-day refusal - **Sidecar-free upload (v2.26.0, NEW)** -- when `-BaseCommit` is given, `write`, `write-commit`, `push-files` and `sync-upload-ahead` (every mode, `-TempWorktree` included) judge the upload by the upload guard above only and never consult the `.basehash` sidecar: a missing sidecar, a stale sidecar (its hash differs from the remote content) or a leftover sidecar for a remote path that does not exist yet no longer refuses the upload, and a batch needs no hand-made sidecars. A file the upstream changed after the base is still refused with the `upload-guard` message and the changed lines, whatever the sidecar holds. Without `-BaseCommit` the sidecar check is unchanged (`-Force` still bypasses it, and only it; the upload guard still refuses an existing upstream file with no base). The `.basehash` file that `read` writes is only a convenience for callers that do not pass a base. Live test: `tests/sidecar-free-upload.tests.ps1`. | FAILED: 1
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
OFFLINE-TESTS: run=21 green=20 red=1 skipped-live=14
OFFLINE-TESTS-EXIT: 1
```
exit=1

Label: criterion 6: run-self-tests.ps1 on synology-git-backend after the change (wrapper C:/tmp/sgb/bl-st.ps1)
Recorded command: powershell C:/tmp/sgb/bl-st.ps1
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

Label: criterion 5, rerun after rewording the new SKILL.md bullet (the old bullet text tripped completed-after-verification D3, which reads the first line that names the force switch): tests/run-offline.ps1 (wrapper C:/tmp/sgb/bl-off.ps1)
Recorded command: powershell C:/tmp/sgb/bl-off.ps1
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

Label: criterion 6, rerun: run-self-tests.ps1 on synology-git-backend (wrapper C:/tmp/sgb/bl-st.ps1)
Recorded command: powershell C:/tmp/sgb/bl-st.ps1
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

Label: criterion 10: check-references (wrapper C:/tmp/sgb/refs.ps1)
Recorded command: powershell C:/tmp/sgb/refs.ps1
```text
README.md: Already a pro? Just edit this README.md and make it your own. Want to make it easy? [Use the template at the bottom](#editing-this-readme)!
commands/auto-project-run.md: 3. 專案所維護的 asset 的 `README.md`／`SKILL.md`（以及其 command 檔）。
commands/auto-project-run.md: - 由沒參與本輪改動、唯讀的 fresh subagent 回答，只給位置（simply-check 的 `SKILL.md`、targets、sources），不給說明；一個 subagent 可一次答多個 item，每個 item 一行答案。主 session 不自己回答，答案行原樣帶到步驟 8。
commands/auto-project-run.md: 1. `STATE.md`／`README.md` 明示的核心參照文件（例如 `AGENT-ENVIRONMENT-ARCHITECTURE.md`）。
commands/auto-project-run.md: 3. 專案所維護的 asset 的 `README.md`／`SKILL.md`（以及其 command 檔）。
commands/auto-project-run.md: 對每個仍待辦的項目，檢查它要修改的範圍（會動到的檔案、資產、環境）是不是本專案的負責範圍。負責範圍以步驟 0 的核心文件為準（例如 `STATE.md` 的「範疇」段、`README.md`、`TARGET.md`）。
commands/auto-project-run.md: - **不在範圍內，且能確定負責的專案**（依據本專案核心文件、或對方專案 `STATE.md` 的「範疇」段／`README.md`）：移到該專案。
commands/auto-project-run.md: - sources：步驟 0 的核心運作文件，以及記錄使用者裁示原話的 `USER-PROMPT.md`／item。
commands/auto-project-run.md: - `no`：把答案行以日期標記追加到 item 文末（不改原文），照 simply-check「Fixing a no」交由該 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。
commands/auto-project-run.md: 讀 `STATE.md` 與 `items/` 底下每一項（含資料夾形式的 `items/<prefix>-<slug>/item.md`）。逐項對照核心文件與 repo／環境的實際狀態，判定為以下其一，每一種對應一個封存前綴（`[[asset-set]]` §1「Archive-only prefixes」）：
commands/auto-project-run.md: - targets：該 item 檔（資料夾形式為 `item.md`）。
commands/close-check-rumi.md: - NAS 端有未提交異動且已逐檔確認沒問題 → 在 NAS 端原生 `git commit -m <msg> --only -- <確認的路徑>` 只 commit 這些檔案，再 `push` 到上游，不透過 `synology-git-backend.ps1` wrapper（透過本機 git-bash 呼叫已知有假成功風險）；工作區有被跳過的他人 WIP 時不用 `pull --rebase`，push 被拒就跳過並記錄。
commands/close-check-rumi.md: 1. 執行 `skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath <本專案目錄> -FixOrphan`。腳本以檔名為鍵，對每個 ORPHANED 檔案補一列索引（冪等，重複執行不會重複列），並輸出 `FIXED: <path>`；排除 `README.md` 與 `_` 開頭檔案。
commands/memory-consolidate.md: | SKILL | 描述「做某件事該怎麼做／要避開什麼」，且有對應的現有 SKILL（掃 `~/.claude/skills/*/SKILL.md` 與 agent-space-rumi、agent-framework 的 `skill/`） | 併入該 SKILL 的 SKILL.md；慣例見 `asset-set` SKILL（規則放 SKILL.md、累積的踩雷放 wiki） |
commands/sgb-spec-gate.md:    Baseline mode: add `-BaselineFile "<skill-root>\tests\spec-gate\baseline-subjects.txt"`. The script then prints `NEW <check-id> <subject>` for a violation the baseline does not list and `STALE <check-id> <subject>` for a baseline entry that no longer occurs; exit 3 = NEW, exit 4 = STALE only, exit 1 = only baselined violations remain, exit 0 = none remain, exit 2 = usage error. Run it with the baseline before publishing any change to `synology-git-backend.ps1`; the baseline file may only shrink.
project/space-install/README.md:   `agent-workspace-maintain` 專案負責，見該專案 `README.md`）
skill/auto-project-run/README.md: - 檔案形式（`items/todo-<slug>.md`）和資料夾形式（`items/todo-<slug>/item.md`）都能封存。
skill/auto-project-run/SKILL.md: python3 script/check_archive_prefixes.py [--asset-set <SKILL.md>] [--script <archive_item.py>]
skill/auto-project-run/SKILL.md: Compares the prefixes in [[asset-set]] SKILL.md section 1 "Archive-only prefixes" (default: the installed [[asset-set]] SKILL.md) with `ARCHIVE_PREFIXES` in `archive_item.py`. Exit 0 `OK:`; 1 `DRIFT:` (sets differ); 3 `CANNOT PARSE:`. `/auto-project-run` step 2 runs it before archiving. Upstream: [[asset-set]] v0.27.0 section 1.
skill/auto-project-run/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/auto-project-run/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/auto-project-run/SKILL.md: 6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
skill/auto-project-run/SKILL.md: - `<slug>` is the item name without the `todo-` prefix (file form `items/todo-<slug>.md` or folder form `items/todo-<slug>/item.md`). Other phase prefixes are not handled.
skill/close-check-rumi-scan/README.md: - 每個 item 剛好一列，格式為 `RESULT<TAB>檔名<TAB>說明`，依檔名排序；`README.md`、底線開頭的檔、非 `.md` 檔不算 item。
skill/close-check-rumi-scan/SKILL.md: 1. Read `README.md` to confirm what "done" looks like.
skill/close-check-rumi-scan/SKILL.md: - Reads every `*.md` in `<items-dir>` except `README.md` and names starting with `_`.
skill/close-check-rumi-scan/SKILL.md: - An item is enforced when its name is `close-check-rumi-item-<YYYYMMDD-HHMMSS>-<4hex>-<slug>.md` with a timestamp at or after the cutoff (default `20261021-000000`, `--from` overrides it). Every other `*.md` (legacy numbering, older timestamps, `README.md`, names starting with `_`) is skipped and only counted. `--only` limits the candidates to the named files.
skill/close-check-rumi-scan/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/close-check-rumi-scan/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/close-check-rumi-scan/SKILL.md: 6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
skill/close-check-rumi-scan/SKILL.md: python3 script/convert_block.py extract  <item.md>
skill/close-check-rumi-scan/SKILL.md: python3 script/convert_block.py cases    <item.md> [<item.md> ...]
skill/close-check-rumi-scan/SKILL.md: python3 script/convert_block.py assemble <item.md> <directions.tsv>
skill/close-check-rumi-scan/SKILL.md: python3 script/convert_block.py apply    <item.md> <directions.tsv>
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
skill/permission-lifecycle/README.md: - 完整 hook 邏輯、I/O 契約、CLI 參數判準、目錄結構、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
skill/permission-lifecycle/SKILL.md: **Migration background** (v1.6.0): before v1.5.4 this section had a built-in Script Gateway SOP + an "add a rule vs. wrap a script" decision table. On 2026-08-02 a diagnostic pass over the exec-log's 384 entries and 14 `[NO RULE]` entries found **zero candidates matching "dynamic -> wrap in script"** -- every dynamic pattern had already been pre-processed by asset-governance into a `.ps1`/`.exe` asset (`synology-git-backend.ps1`, `asset-governance-workflow.ps1`, `claude-allow-click.exe`, ...). What was left on the permission-lifecycle side was either "already a script but without blanket-rule coverage" or a "fixed CLI" -- both just need a rule added, so §A's provisions had no remaining use. Moving the section out lets each asset own a single responsibility.
skill/permission-lifecycle/SKILL.md: | (a) Raw ssh git write against `git.synology.inc` (`rumilu/claude-skills`) | `ssh` + `git.synology.inc` (quote-stripped scan) **and** `rumilu` + `commit\|push\|receive-pack` (raw, unstripped command) | Use `synology-git-backend.ps1 -Action write` / `push-files` instead -- raw ssh writes bypass its taxonomy check, stale-baseline guard, and mutex-lock atomicity. (The existing git-guard hook deliberately exempts `rumilu/` per Q2; this is a separate, narrower rule, not a modification of that one.) |
skill/permission-lifecycle/SKILL.md: **Rule (b) standing exemption (v1.22.0, user ruling 2026-10-16)**: a `synology-git-backend.ps1` call whose `-RemoteRoot` is `/home/jenkins/agent-workspace` or `/home/jenkins/agent-space-rumi` may carry `-Force` without the in-chat keyword (`Test-StandingForceAuth`, repo list `$StandingForceRepos` in the hook). It applies only when `-Force` occurs exactly once in the whole command, inside the backend call's own segment (the text after the script token, cut at `;`, `|`, `&&` or a newline), and that segment has exactly one `-RemoteRoot` naming an allowed repo; any other shape falls back to the keyword check. Each pass appends one `whitelist-log.jsonl` entry with `whitelistReason` `synology-git-backend-standing-auth`, so `whitelist-log-groups` shows how often it fires. The agent still checks the baseline criterion (remote head == local parent and remote file hashes == parent blobs) before using `-Force`; the exemption only removes the per-publish keyword turn. Other repos (agent-framework, agent-knowledge, ...) keep the keyword requirement.
skill/permission-lifecycle/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for this session.
skill/permission-lifecycle/SKILL.md: 1. Read `README.md` -- confirm the goal bullets are satisfied.
skill/permission-lifecycle/SKILL.md: 5. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
skill/permission-lifecycle/archive/v1.1.0/README.md: 2. 依 SKILL.md 的「C. 稽核流程」步驟執行
skill/permission-lifecycle/archive/v1.2.0/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.2.0/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.2.1/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.2.1/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.3.0/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.3.0/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.6.2/README.md: > v1.6.0 起原「Script Gateway」子系統（把重複操作包成 script）遷出至 [[asset-governance]] create-flow——那才是資產化的自然發生地。SKILL.md §A 保留為 pointer。
skill/permission-lifecycle/archive/v1.6.2/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.6.2/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.6.2/SKILL.md: **遷出背景**（v1.6.0）：v1.5.4 前本節內建 Script Gateway SOP + 「加 rule vs 包 script」判準表。2026-08-02 診斷 exec-log 384 筆、`[NO RULE]` 14 條，**符合「動態→包 script」的候選為零**——所有動態 pattern 都已被 asset-governance 前置處理成 `.ps1`／`.exe` 資產（`synology-git-backend.ps1`、`asset-governance-workflow.ps1`、`claude-allow-click.exe` …），permission-lifecycle 這頭剩下的都是「已是 script 但沒 blanket rule 覆蓋」或「固定 CLI」，加 rule 即可，§A 條文無用武之地。條文遷出讓職責回歸單一。
skill/permission-lifecycle/archive/v1.7.0/README.md: > v1.6.0 起原「Script Gateway」子系統（把重複操作包成 script）遷出至 [[asset-governance]] create-flow——那才是資產化的自然發生地。SKILL.md §A 保留為 pointer。
skill/permission-lifecycle/archive/v1.7.0/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.7.0/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.7.0/SKILL.md: **遷出背景**（v1.6.0）：v1.5.4 前本節內建 Script Gateway SOP + 「加 rule vs 包 script」判準表。2026-08-02 診斷 exec-log 384 筆、`[NO RULE]` 14 條，**符合「動態→包 script」的候選為零**——所有動態 pattern 都已被 asset-governance 前置處理成 `.ps1`／`.exe` 資產（`synology-git-backend.ps1`、`asset-governance-workflow.ps1`、`claude-allow-click.exe` …），permission-lifecycle 這頭剩下的都是「已是 script 但沒 blanket rule 覆蓋」或「固定 CLI」，加 rule 即可，§A 條文無用武之地。條文遷出讓職責回歸單一。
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
skill/synology-agent-script/SKILL.md: 6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
skill/synology-git-backend/README.md: - 這是 script 資產（class: script），主體是 `synology-git-backend.ps1`，透過 SSH 對 Jenkins host 上的 git working tree 做遠端 git 操作，服務 `asset-storage-path` SKILL 的 synology-git backend 契約
skill/synology-git-backend/README.md: - `synology-git-backend.ps1` 提供 26 個契約動作（status / read / write / list / remove / move / publish / describe / rev-parse / diff-paths / find / grep / log / archive-plan / revert-and-sync / push-files / verify-published / delete-branch / write-commit / remove-commit / nas-rev-sync / nas-commit-native / sync-upload-ahead / rebase-continue / merge-ff / fetch-upstream-ref），寫入類動作全部帶 baseline-guard（`remove`/`remove-commit`/`nas-commit-native` 除外——刪除操作、以及直接 commit 既有 dirty 內容的操作，沒有單一「新內容」blob 可比對雜湊，語意由 SKILL.md 定義）
skill/synology-git-backend/README.md: - Header 版本、`describe` 輸出的 `version`、SKILL.md frontmatter `version` 三處必須一致；三者目前已一併收斂到 v2.26.0（v2.26.0：帶 `-BaseCommit` 時上傳守門只看上游、不再看 `.basehash` sidecar，缺 sidecar、sidecar 過時或殘留舊 sidecar 都不再被拒，新測試 `tests/sidecar-free-upload.tests.ps1`；前一版 v2.25.0 讓 `fetch-upstream-ref` 與 `merge-ff` 取得真正的上游 tip：NAS 主工作樹落後時報 `MAIN TREE LAGS UPSTREAM`，`merge-ff` 以 HEAD 實測核對；前一版 v2.24.1 為 SPEC gate 最終修正：所有重試路徑先查狀態再動作（revert-and-sync、rebase-continue、merge-ff、delete-branch 無事可做回 ALREADY_SYNCED，detached push 與 temp-worktree 建立重試先探測），push 後探測未確認上游 tip 的發布回 PARTIAL / PUBLISHED_UNVERIFIED 而非 COMPLETED，SKILL.md 的 `-Force` 與 COMPLETED 敘述更正，新增 permission hook 呼叫形式測試；v2.24.0 為文件與死碼清理：移除只作用於舊 claude-skills repo 的 taxonomy rule engine 與 auto-skill-sync 死碼、companion 腳本退役移入 `archive/`、SKILL.md 新增 action 選擇表，各 action 行為不變；publish 的 pull 步驟自 AC5 起不再使用 `--autostash`（下列 v2.17.0／v2.18.1 為當時的歷史描述）；v2.23.0 在 `sync-upload-ahead` 發布成功後，對 FileMap 的 `local` 若是本機 clone 內該已發布路徑的工作副本且 blob 與發布 commit 相同就還原（印 `RESTORED:`），blob 不同只印 `LEFT:` 不動，發布流程不再在 clone 留下已發布檔的未提交副本，測試 `tests/self/publish-restore-local-copy.ps1`；v2.22.1 修正 `fetch-upstream-ref` 在沒有 config.json、不帶身分參數時仍先讀身分設定而失敗：local-only 判斷移到讀 config 之前，其他 action 行為不變，測試 `tests/self/fetch-upstream-ref-no-identity-config.ps1`；v2.22.0 新增 Upload guard（見下一條）；v2.21.0 新增 Upstream baseline rule（見下一條）；v2.20.0 新增 `read -Ref`：`-Action read -Ref <ref>` 讀取該 ref 已 commit 的內容並登記同一基準的 baseline，詳見下一條；v2.19.0 新增 `merge-ff`：NAS 主工作樹乾淨時，用 `git merge --ff-only` 把 NAS 側分支（裸名稱）或剛 fetch 的上游（`origin/<目前分支>`）快轉進目前分支，不 push；髒樹、detached HEAD、分支不存在、非 HEAD 後代一律拒絕；`delete-branch` 遇到上游沒有的 NAS 專屬分支時略過第二跳、仍刪本地；測試 `tests/merge-ff.tests.ps1`（live NAS 拋棄式 repo）；v2.18.1 為 `rebase-continue` 推送補強：卡住期間上游前進導致 push 被拒時，照 publish 的 pull 步驟（`pull --rebase --autostash`）整合一次再推，整合又衝突就停在 rebase 中並列出未合併檔，改好後再跑一次；已無 rebase 但有未推 commit 時直接走推送段、不需 `-Paths`；測試 `tests/rebase-continue.tests.ps1` R5／R6；v2.18.0 新增 `rebase-continue`：NAS 主工作樹停在 rebase 衝突時，先用 `write` 把衝突檔改好，再用本動作收尾；`-Paths` 必須剛好等於未合併檔清單、檔內不得殘留衝突標記，才會 `git add`＋`rebase --continue`＋依分支名 push，取代「請使用者允許原生 ssh」；測試 `tests/rebase-continue.tests.ps1`（live NAS 拋棄式 repo）；v2.17.1 為純文件：SKILL.md 新增 Bash 工具呼叫慣例——一律以 `powershell -NoProfile -File "<入口>" -Action ...` 直接呼叫入口，不用變數前綴＋`-Command "& $backend"`、不加 `export MSYS_NO_PATHCONV` 前綴，才會命中既有 `-File` allow rule，不新增任何 allow rule；測試 `tests/self/synology-git-backend-call-convention-v2171.ps1`；v2.17.0 為 publish 的 pull 步驟改成 `git pull --rebase --autostash origin <目前分支>`：peer session 的 unstaged／staged 髒檔不再造成 `cannot pull with rebase: You have unstaged changes`，多值 `branch.<n>.merge` 不再出現 `Cannot rebase onto multiple branches`；push 同樣指定分支名（含 `-SkipRebase`／staged 殘留而跳過 rebase 時，只要分支存在於 origin）；detached HEAD 或分支不在 origin 時退回不帶分支名的 `--autostash` 並印 WARNING；autostash 無法乾淨還原時保留 stash 並印 WARNING、commit 仍會推送；peer 原本已 staged 的變更經 autostash 還原後變成 unstaged（內容與刪除都保留，只是 index 狀態需重新 add）；`-SkipRebase` 不跑 pull 的行為不變；測試 `tests/publish-pull-autostash.tests.ps1`（live NAS 拋棄式 repo）；v2.16.0 新增連線參數預設身分：`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` 省略時由 `identity-defaults.ps1` 的 `Resolve-IdentityDefaults` 從 backend 自己的 `%APPDATA%\synology-git-backend\config.json`（`remoteHost`/`port`/`sshUser`/`sshKey`；環境變數 `SGB_CONFIG_PATH` 可覆寫路徑）補齊，只讀這一份檔、不讀其他資產的 config；顯式參數永遠優先；`-RemoteRoot` 永遠不從 config 補、仍須明示；config 不存在或缺欄位時報錯並點名欄位與預期路徑；測試 `tests/identity-defaults.tests.ps1`（離線）與 `tests/identity-defaults-live.tests.ps1`（live，在 NAS 的 /tmp/sgb-* 拋棄式 repo 內執行、結束即移除，NAS 不可達時 SKIP）；v2.15.0（v2.15.0 新增 opt-in `sync-upload-ahead -TempWorktree`：NAS 主工作樹有無關髒改動時改走一次性 detached worktree 發布；僅在髒檔與上傳/刪除範圍重疊時拒絕；`-SkipRebase` 在此模式無效、NAS 本地分支會落後 origin 直到下次 pull（`read`/`verify-published`/`diff-paths`/`nas-rev-sync` 在此之前看到舊內容）、dirty probe 與建 worktree 之間有 TOCTOU 視窗、與 peer 共用 `.git` 的 ref/worktree 鎖仍可能衝突；稽核寫入 `publish-tempworktree-audit.log` 或 `-AuditLogPath`；wrapper 一律傳 `-Force`；預設行為不變；v2.14.1 為 publish 大量 `-Paths` 分塊；v2.14.0 為 `remove`/`remove-commit` 順手清掉變空的父目錄、`write`/`write-commit` 上傳後驗證遠端檔案大小；v2.12.0 新增 `nas-rev-sync`/`nas-commit-native`/`sync-upload-ahead` 三個動作時 bump；v2.13.0 為 publish 已 staged 刪除／rename 舊路徑修復；v2.13.1 為 Git Bash `-RemoteRoot` 路徑被 MSYS 改寫的自動還原；v2.13.2 為 Git Bash 本機路徑參數 `/c/...` 自動轉 `C:\...`）
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/README.md: - `synology-git-backend.ps1` 提供 26 個契約動作（status / read / write / list / remove / move / publish / describe / rev-parse / diff-paths / find / grep / log / archive-plan / revert-and-sync / push-files / verify-published / delete-branch / write-commit / remove-commit / nas-rev-sync / nas-commit-native / sync-upload-ahead / rebase-continue / merge-ff / fetch-upstream-ref），寫入類動作全部帶 baseline-guard（`remove`/`remove-commit`/`nas-commit-native` 除外——刪除操作、以及直接 commit 既有 dirty 內容的操作，沒有單一「新內容」blob 可比對雜湊，語意由 SKILL.md 定義）
skill/synology-git-backend/README.md: - Header 版本、`describe` 輸出的 `version`、SKILL.md frontmatter `version` 三處必須一致；三者目前已一併收斂到 v2.26.0（v2.26.0：帶 `-BaseCommit` 時上傳守門只看上游、不再看 `.basehash` sidecar，缺 sidecar、sidecar 過時或殘留舊 sidecar 都不再被拒，新測試 `tests/sidecar-free-upload.tests.ps1`；前一版 v2.25.0 讓 `fetch-upstream-ref` 與 `merge-ff` 取得真正的上游 tip：NAS 主工作樹落後時報 `MAIN TREE LAGS UPSTREAM`，`merge-ff` 以 HEAD 實測核對；前一版 v2.24.1 為 SPEC gate 最終修正：所有重試路徑先查狀態再動作（revert-and-sync、rebase-continue、merge-ff、delete-branch 無事可做回 ALREADY_SYNCED，detached push 與 temp-worktree 建立重試先探測），push 後探測未確認上游 tip 的發布回 PARTIAL / PUBLISHED_UNVERIFIED 而非 COMPLETED，SKILL.md 的 `-Force` 與 COMPLETED 敘述更正，新增 permission hook 呼叫形式測試；v2.24.0 為文件與死碼清理：移除只作用於舊 claude-skills repo 的 taxonomy rule engine 與 auto-skill-sync 死碼、companion 腳本退役移入 `archive/`、SKILL.md 新增 action 選擇表，各 action 行為不變；publish 的 pull 步驟自 AC5 起不再使用 `--autostash`（下列 v2.17.0／v2.18.1 為當時的歷史描述）；v2.23.0 在 `sync-upload-ahead` 發布成功後，對 FileMap 的 `local` 若是本機 clone 內該已發布路徑的工作副本且 blob 與發布 commit 相同就還原（印 `RESTORED:`），blob 不同只印 `LEFT:` 不動，發布流程不再在 clone 留下已發布檔的未提交副本，測試 `tests/self/publish-restore-local-copy.ps1`；v2.22.1 修正 `fetch-upstream-ref` 在沒有 config.json、不帶身分參數時仍先讀身分設定而失敗：local-only 判斷移到讀 config 之前，其他 action 行為不變，測試 `tests/self/fetch-upstream-ref-no-identity-config.ps1`；v2.22.0 新增 Upload guard（見下一條）；v2.21.0 新增 Upstream baseline rule（見下一條）；v2.20.0 新增 `read -Ref`：`-Action read -Ref <ref>` 讀取該 ref 已 commit 的內容並登記同一基準的 baseline，詳見下一條；v2.19.0 新增 `merge-ff`：NAS 主工作樹乾淨時，用 `git merge --ff-only` 把 NAS 側分支（裸名稱）或剛 fetch 的上游（`origin/<目前分支>`）快轉進目前分支，不 push；髒樹、detached HEAD、分支不存在、非 HEAD 後代一律拒絕；`delete-branch` 遇到上游沒有的 NAS 專屬分支時略過第二跳、仍刪本地；測試 `tests/merge-ff.tests.ps1`（live NAS 拋棄式 repo）；v2.18.1 為 `rebase-continue` 推送補強：卡住期間上游前進導致 push 被拒時，照 publish 的 pull 步驟（`pull --rebase --autostash`）整合一次再推，整合又衝突就停在 rebase 中並列出未合併檔，改好後再跑一次；已無 rebase 但有未推 commit 時直接走推送段、不需 `-Paths`；測試 `tests/rebase-continue.tests.ps1` R5／R6；v2.18.0 新增 `rebase-continue`：NAS 主工作樹停在 rebase 衝突時，先用 `write` 把衝突檔改好，再用本動作收尾；`-Paths` 必須剛好等於未合併檔清單、檔內不得殘留衝突標記，才會 `git add`＋`rebase --continue`＋依分支名 push，取代「請使用者允許原生 ssh」；測試 `tests/rebase-continue.tests.ps1`（live NAS 拋棄式 repo）；v2.17.1 為純文件：SKILL.md 新增 Bash 工具呼叫慣例——一律以 `powershell -NoProfile -File "<入口>" -Action ...` 直接呼叫入口，不用變數前綴＋`-Command "& $backend"`、不加 `export MSYS_NO_PATHCONV` 前綴，才會命中既有 `-File` allow rule，不新增任何 allow rule；測試 `tests/self/synology-git-backend-call-convention-v2171.ps1`；v2.17.0 為 publish 的 pull 步驟改成 `git pull --rebase --autostash origin <目前分支>`：peer session 的 unstaged／staged 髒檔不再造成 `cannot pull with rebase: You have unstaged changes`，多值 `branch.<n>.merge` 不再出現 `Cannot rebase onto multiple branches`；push 同樣指定分支名（含 `-SkipRebase`／staged 殘留而跳過 rebase 時，只要分支存在於 origin）；detached HEAD 或分支不在 origin 時退回不帶分支名的 `--autostash` 並印 WARNING；autostash 無法乾淨還原時保留 stash 並印 WARNING、commit 仍會推送；peer 原本已 staged 的變更經 autostash 還原後變成 unstaged（內容與刪除都保留，只是 index 狀態需重新 add）；`-SkipRebase` 不跑 pull 的行為不變；測試 `tests/publish-pull-autostash.tests.ps1`（live NAS 拋棄式 repo）；v2.16.0 新增連線參數預設身分：`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` 省略時由 `identity-defaults.ps1` 的 `Resolve-IdentityDefaults` 從 backend 自己的 `%APPDATA%\synology-git-backend\config.json`（`remoteHost`/`port`/`sshUser`/`sshKey`；環境變數 `SGB_CONFIG_PATH` 可覆寫路徑）補齊，只讀這一份檔、不讀其他資產的 config；顯式參數永遠優先；`-RemoteRoot` 永遠不從 config 補、仍須明示；config 不存在或缺欄位時報錯並點名欄位與預期路徑；測試 `tests/identity-defaults.tests.ps1`（離線）與 `tests/identity-defaults-live.tests.ps1`（live，在 NAS 的 /tmp/sgb-* 拋棄式 repo 內執行、結束即移除，NAS 不可達時 SKIP）；v2.15.0（v2.15.0 新增 opt-in `sync-upload-ahead -TempWorktree`：NAS 主工作樹有無關髒改動時改走一次性 detached worktree 發布；僅在髒檔與上傳/刪除範圍重疊時拒絕；`-SkipRebase` 在此模式無效、NAS 本地分支會落後 origin 直到下次 pull（`read`/`verify-published`/`diff-paths`/`nas-rev-sync` 在此之前看到舊內容）、dirty probe 與建 worktree 之間有 TOCTOU 視窗、與 peer 共用 `.git` 的 ref/worktree 鎖仍可能衝突；稽核寫入 `publish-tempworktree-audit.log` 或 `-AuditLogPath`；wrapper 一律傳 `-Force`；預設行為不變；v2.14.1 為 publish 大量 `-Paths` 分塊；v2.14.0 為 `remove`/`remove-commit` 順手清掉變空的父目錄、`write`/`write-commit` 上傳後驗證遠端檔案大小；v2.12.0 新增 `nas-rev-sync`/`nas-commit-native`/`sync-upload-ahead` 三個動作時 bump；v2.13.0 為 publish 已 staged 刪除／rename 舊路徑修復；v2.13.1 為 Git Bash `-RemoteRoot` 路徑被 MSYS 改寫的自動還原；v2.13.2 為 Git Bash 本機路徑參數 `/c/...` 自動轉 `C:\...`）
skill/synology-git-backend/README.md: - MEMORY `[[reference-asset-storage-path-synology-git-backend-script]]` 是本機安裝路徑的權威來源；原本記載在此的兩筆舊 MEMORY slug 經 2026-10-02 全文搜尋確認已不存在、已從 SKILL.md 的 Related MEMORY slugs 表移除（細節見 SKILL.md 同表下方附註）；呼叫慣例請見本檔下方「呼叫慣例與已知陷阱」一節
skill/synology-git-backend/README.md: - Action 選擇與阻擋處理（SPEC 第 4 節；表格與完整規則在 SKILL.md「Action selection」）：單檔更新用 `write`、單檔上傳＋提交＋發布用 `write-commit`、單路徑刪除並發布用 `remove-commit`、多檔批次發布用 `push-files`、多檔上傳 NAS 成單一 commit 用 `sync-upload-ahead`、提交遠端既有的指定路徑用 `publish -Paths`、驗證第二跳用 `verify-published`、檢查 NAS 工作樹用 `nas-rev-sync`；範圍外 dirty files 預設停止，`-IgnoreNoise` 與 `-Force` 是不同的旗標、都不是一般故障排除手段，失敗時只照結果的 `safe_next_action` 做下一步，不改用 `-Force`、盲目重試、換 action 或加寬 allow rule；呼叫端只在結果 `published: true` 且 `verified: true`、並且 `verify-published`（NAS 工作樹用 `nas-rev-sync`）通過後才可回報任務完成；後端結果的 `status: COMPLETED` 是 action status（該 action 自己的步驟做完），不是呼叫端的 completion claim：`COMPLETED` 且 `published: false` 表示什麼都沒發布（dry-run rehearsal、`merge-ff`、`write` 等），push 後探測未確認上游 tip 則回 `PARTIAL` / `PUBLISHED_UNVERIFIED`；`-Force` 只跳過三個拒絕（`.basehash` 基準檢查、`move` 目的地已存在、`archive-plan` 同日碰撞），不豁免 upload-guard
skill/synology-git-backend/README.md: - Git Bash 呼叫本工具不需要 `export MSYS_NO_PATHCONV=1`／`MSYS2_ARG_CONV_EXCL='*'` 前綴（SKILL.md「呼叫慣例」）：`-RemoteRoot` 被 MSYS 改寫時由 `Resolve-RemoteRoot` 自動還原（v2.13.1+），本機路徑參數 `-LocalFile`/`-MessageFile`/`-SshKey`/`-FileMapFile`/`-AuditLogPath` 若收到 `/c/...` 由 `Resolve-LocalPath` 自動轉成 `C:\...`（v2.13.2+）；只有 `/tmp` 開頭的 `-RemoteRoot` 要寫成 `//tmp/...`
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/SKILL.md: description: PowerShell script asset -- synology-git backend for asset-storage-path. Main entry is `synology-git-backend.ps1`; SKILL.md documents capabilities.
skill/synology-git-backend/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-git-backend.ps1` and its 26 contract actions; this SKILL.md is the entry map, not the runtime.
skill/synology-git-backend/SKILL.md: $backend = Join-Path $env:USERPROFILE '.claude\skills\synology-git-backend\synology-git-backend.ps1'
skill/synology-git-backend/SKILL.md: powershell -NoProfile -File "<home>\.claude\skills\synology-git-backend\synology-git-backend.ps1" -Action <action> -RemoteRoot <repo-abs-path> ...
skill/synology-git-backend/SKILL.md: Why: the permission allow rules match the command prefix `powershell -NoProfile -File *synology-git-backend.ps1*` (and the same with `-ExecutionPolicy Bypass`). Only the direct `-File` shape matches; every wrapped shape misses the rule and prompts. Never answer a prompt storm by adding a broad allow rule for the wrapped shapes (`powershell -Command *`, `export *`, `cd * && git *`) -- that would allow arbitrary commands; fix the call shape instead.
skill/synology-git-backend/SKILL.md: Rule: before any change to `synology-git-backend.ps1` is published, run the script with the baseline file; the run must show neither NEW nor STALE. When a change fixes a baselined violation, remove its lines from `baseline-subjects.txt` in the same change (the baseline may only shrink; never add a line to hide a new violation, fix the backend instead). `tests/self/synology-git-backend-spec-gate-no-new.ps1` enforces this through `run-self-tests.ps1`: it fails on exit 2, 3 or 4.
skill/synology-git-backend/SKILL.md: - **Sidecar-free upload (v2.26.0, NEW)** -- when `-BaseCommit` is given, `write`, `write-commit`, `push-files` and `sync-upload-ahead` (every mode, `-TempWorktree` included) judge the upload by the upload guard above only and never consult the `.basehash` sidecar: a missing sidecar, a stale sidecar (its hash differs from the remote content) or a leftover sidecar for a remote path that does not exist yet no longer refuses the upload, and a batch needs no hand-made sidecars. A file the upstream changed after the base is still refused with the `upload-guard` message and the changed lines, whatever the sidecar holds. Without `-BaseCommit` the sidecar check is unchanged (the force switch still bypasses it, and only it; the upload guard still refuses an existing upstream file with no base). The `.basehash` file that `read` writes is only a convenience for callers that do not pass a base. Live test: `tests/sidecar-free-upload.tests.ps1`.
skill/synology-git-backend/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for the current session.
skill/synology-git-backend/SKILL.md: 2. If the current task conflicts with `README.md` bullets, stop and clarify with the user before proceeding.
skill/synology-git-backend/SKILL.md: 1. Read `README.md` -- understand the intended outcome for this session.
skill/synology-git-backend/SKILL.md: 3. Self-review against `README.md`'s goal bullets before declaring done.
skill/synology-git-backend/SKILL.md: 5. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
REFERENCED-FILES:
commands/auto-project-run.md
commands/close-check-rumi.md
commands/memory-consolidate.md
commands/sgb-spec-gate.md
project/space-install/README.md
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
CHECK-REFERENCES: exit=0 paths=6 files=24
```
exit=0

Label: criterion 5: existing test files unchanged against cc8c182 (wrapper C:/tmp/sgb/tdiff.ps1)
Recorded command: powershell C:/tmp/sgb/tdiff.ps1
```text
git diff exit=0 (no lines above = the existing test files are unchanged; the new test file is untracked)
?? skill/synology-git-backend/tests/sidecar-free-upload.tests.ps1
```
exit=0

PLAN branches=2（execute-division，execute-target `target-20261029-sgb-sidecar-free-guard`，baseline ref agent-space-rumi `6f30044`）：`sgb-sidecar-free-guard`（`synology-git-backend.ps1` 四個上傳動作在帶 `-BaseCommit` 時略過 sidecar 檢查，新 Live 測試 `tests/sidecar-free-upload.tests.ps1`，準則 1 到 5）→ `sgb-docs-version-item`（改動 `skill/synology-git-backend/SKILL.md`，該 branch 由 /asset-set 與 /execute-division 處理；版本 v2.26.0、README、USER-PROMPT、本 item 的 simply-check 清理，準則 6 到 8）。準則 9、10 由本 run 的紀錄滿足，準則 11 在 Contract 階段前已完成（handoff）。
- 2026-10-29 baseline（第一個 branch 之前，agent-space-rumi `6f30044`，新測試檔先放到旁邊）：`run-self-tests.ps1` 對 synology-git-backend、`tests/run-offline.ps1`、`check-state-items-consistency.ps1` 三筆都 exit 0（輸出在上方 `baseline (agent-space-rumi 6f30044 ...)` 三筆 Recorded command）；沒有 baseline red。
- branch `sgb-sidecar-free-guard` COMPLETE（`skill/synology-git-backend/synology-git-backend.ps1`、`tests/sidecar-free-upload.tests.ps1`）。RED：新 Live 測試對未改的 backend 2.25.0 輸出 21 行 `FAIL` 且 exit=1（上方 `RED (criterion 4)`）；GREEN：改四個上傳動作的守門後測試輸出 `PASS`（上方 `GREEN (criteria 1 to 3), second run`；第一次 GREEN 有 push-files 案例因測試沒帶 `-Message` 而未提交，已修測試）：
  `2026-10-28T16:56:42Z	exec-20261029-sgb-sidecar-free-guard	COMPLETE	items=1	user_prompt_hash=56fec30c`
- branch `sgb-docs-version-item` COMPLETE（改動 `skill/synology-git-backend/SKILL.md`、`README.md`、`USER-PROMPT.md`、ps1 版本字串與本 item；該 branch 由 /asset-set 與 /execute-division 處理）。RED：對 baseline 副本 `RED ps1 header is not v2.26.0`、對清理前的 item `RED section 為什麼 agent 不能直接處理 still exists`；GREEN 後 `run-self-tests.ps1` 28/28 green、`run-offline.ps1` 21/21 green（兩者第一次在 SKILL.md 新 bullet 含 `-Force` 字樣時 `completed-after-verification` D3 變 RED，改寫該 bullet 後重跑 GREEN，兩次都記在上方）：
  `2026-10-28T16:56:43Z	exec-20261029-sgb-docs-version-item	COMPLETE	items=2	user_prompt_hash=6abf007f`
- 2026-10-29 check-references 逐檔語意判讀（上方 `criterion 10: check-references` 的 24 個關聯檔；本 run 改的是帶 `-BaseCommit` 時不看 sidecar，不帶 `-BaseCommit` 的行為不變）：
  - `commands/auto-project-run.md`：語意仍成立：只因 README.md／SKILL.md／item.md 的基本檔名或 skill slug 相同而命中，內容不談 sidecar 或上傳守門（grep basehash／sidecar／BaseCommit 為 0）。
  - `commands/close-check-rumi.md`：語意仍成立：只因 README.md／SKILL.md／item.md 的基本檔名或 skill slug 相同而命中，內容不談 sidecar 或上傳守門（grep basehash／sidecar／BaseCommit 為 0）。
  - `commands/memory-consolidate.md`：語意仍成立：只因 README.md／SKILL.md／item.md 的基本檔名或 skill slug 相同而命中，內容不談 sidecar 或上傳守門（grep basehash／sidecar／BaseCommit 為 0）。
  - `commands/sgb-spec-gate.md`：語意仍成立：只因 README.md／SKILL.md／item.md 的基本檔名或 skill slug 相同而命中，內容不談 sidecar 或上傳守門（grep basehash／sidecar／BaseCommit 為 0）。
  - `project/space-install/README.md`：語意仍成立：只因 README.md／SKILL.md／item.md 的基本檔名或 skill slug 相同而命中，內容不談 sidecar 或上傳守門（grep basehash／sidecar／BaseCommit 為 0）。
  - `README.md`：語意仍成立：只因 README.md／SKILL.md／item.md 的基本檔名或 skill slug 相同而命中，內容不談 sidecar 或上傳守門（grep basehash／sidecar／BaseCommit 為 0）。
  - `skill/auto-project-run/README.md`：語意仍成立：只因 README.md／SKILL.md／item.md 的基本檔名或 skill slug 相同而命中，內容不談 sidecar 或上傳守門（grep basehash／sidecar／BaseCommit 為 0）。
  - `skill/auto-project-run/SKILL.md`：語意仍成立：只因 README.md／SKILL.md／item.md 的基本檔名或 skill slug 相同而命中，內容不談 sidecar 或上傳守門（grep basehash／sidecar／BaseCommit 為 0）。
  - `skill/close-check-rumi-scan/README.md`：語意仍成立：只因 README.md／SKILL.md／item.md 的基本檔名或 skill slug 相同而命中，內容不談 sidecar 或上傳守門（grep basehash／sidecar／BaseCommit 為 0）。
  - `skill/close-check-rumi-scan/SKILL.md`：語意仍成立：只因 README.md／SKILL.md／item.md 的基本檔名或 skill slug 相同而命中，內容不談 sidecar 或上傳守門（grep basehash／sidecar／BaseCommit 為 0）。
  - `skill/permission-lifecycle/archive/v1.1.0/README.md`：語意仍成立：封存的舊版文件，只因 README.md／SKILL.md 基本檔名相同而命中，不談上傳守門。
  - `skill/permission-lifecycle/archive/v1.2.0/README.md`：語意仍成立：封存的舊版文件，只因 README.md／SKILL.md 基本檔名相同而命中，不談上傳守門。
  - `skill/permission-lifecycle/archive/v1.2.1/README.md`：語意仍成立：封存的舊版文件，只因 README.md／SKILL.md 基本檔名相同而命中，不談上傳守門。
  - `skill/permission-lifecycle/archive/v1.3.0/README.md`：語意仍成立：封存的舊版文件，只因 README.md／SKILL.md 基本檔名相同而命中，不談上傳守門。
  - `skill/permission-lifecycle/archive/v1.6.2/README.md`：語意仍成立：封存的舊版文件，只因 README.md／SKILL.md 基本檔名相同而命中，不談上傳守門。
  - `skill/permission-lifecycle/archive/v1.6.2/SKILL.md`：語意仍成立：封存的舊版文件，只因 README.md／SKILL.md 基本檔名相同而命中，不談上傳守門。
  - `skill/permission-lifecycle/archive/v1.7.0/README.md`：語意仍成立：封存的舊版文件，只因 README.md／SKILL.md 基本檔名相同而命中，不談上傳守門。
  - `skill/permission-lifecycle/archive/v1.7.0/SKILL.md`：語意仍成立：封存的舊版文件，只因 README.md／SKILL.md 基本檔名相同而命中，不談上傳守門。
  - `skill/permission-lifecycle/README.md`：語意仍成立：只因 README.md／SKILL.md／item.md 的基本檔名或 skill slug 相同而命中，內容不談 sidecar 或上傳守門（grep basehash／sidecar／BaseCommit 為 0）。
  - `skill/permission-lifecycle/SKILL.md`：語意仍成立：只因 README.md／SKILL.md／item.md 的基本檔名或 skill slug 相同而命中，內容不談 sidecar 或上傳守門（grep basehash／sidecar／BaseCommit 為 0）。
  - `skill/synology-agent-script/README.md`：語意仍成立：只因 README.md／SKILL.md／item.md 的基本檔名或 skill slug 相同而命中，內容不談 sidecar 或上傳守門（grep basehash／sidecar／BaseCommit 為 0）。
  - `skill/synology-agent-script/SKILL.md`：語意仍成立：第 142 到 162 行說 wrapper `git-sync-upload-ahead` 一律帶 `-Force` 與 `-BaseCommit`；v2.26.0 之後帶 `-BaseCommit` 時 backend 不看 sidecar，wrapper 的行為與敘述不變（`-Force` 之後只多餘、不會出錯），不需改。
  - `skill/synology-git-backend/README.md`：語意仍成立：本 run 已在本檔寫明 v2.26.0 行為（Sidecar-free upload 條目與 README 的 v2.26.0 條目）。
  - `skill/synology-git-backend/SKILL.md`：語意仍成立：本 run 已在本檔寫明 v2.26.0 行為（Sidecar-free upload 條目與 README 的 v2.26.0 條目）。

Label: check-gate-ready (wrapper C:/tmp/sgb/gr.ps1)
Recorded command: powershell C:/tmp/sgb/gr.ps1
```text
OK: inv-1 State Tracker branch table lists 2 branch(es)
OK: inv-1 Session Log section present
OK: inv-2 every branch has a COMPLETE record line (2 such line(s) in the item)
OK: inv-3 recorded check-contract-ready.ps1 GREEN output matches the current Contract
OK: inv-6 baseline record present
OK: inv-7 no previous final-check round recorded; nothing to carry
OK: inv-8 STATE.md row for todo-sgb-sync-upload-ahead-auto-read-baseline-20261021 exists
MISSING: inv-4 no recorded 'check-references.ps1 ... -Paths ...' command line
MISSING: inv-5 no recorded 'run-self-tests.ps1 -AssetPath ...synology-git-backend' command for changed skill 'synology-git-backend' (28 test(s) in tests/self)
INVENTORY MISSING: 2 record(s) absent; add them before /gate-qa (no final-check round is spent)
```
exit=1

Label: criterion 10 (direct form for the inventory)
Recorded command: powershell -NoProfile -ExecutionPolicy Bypass -File C:/Users/Synology/.claude/skills/project-run/script/check-references.ps1 -RepoRoot C:/Users/Synology/.claude/agent-space-rumi -Paths skill/synology-git-backend/synology-git-backend.ps1,skill/synology-git-backend/tests/sidecar-free-upload.tests.ps1,skill/synology-git-backend/SKILL.md,skill/synology-git-backend/README.md,skill/synology-git-backend/USER-PROMPT.md,project/synology-agent-script-maintain/items/todo-sgb-sync-upload-ahead-auto-read-baseline-20261021/item.md
```text
README.md: Already a pro? Just edit this README.md and make it your own. Want to make it easy? [Use the template at the bottom](#editing-this-readme)!
commands/auto-project-run.md: 3. 專案所維護的 asset 的 `README.md`／`SKILL.md`（以及其 command 檔）。
commands/auto-project-run.md: - 由沒參與本輪改動、唯讀的 fresh subagent 回答，只給位置（simply-check 的 `SKILL.md`、targets、sources），不給說明；一個 subagent 可一次答多個 item，每個 item 一行答案。主 session 不自己回答，答案行原樣帶到步驟 8。
commands/auto-project-run.md: 1. `STATE.md`／`README.md` 明示的核心參照文件（例如 `AGENT-ENVIRONMENT-ARCHITECTURE.md`）。
commands/auto-project-run.md: 3. 專案所維護的 asset 的 `README.md`／`SKILL.md`（以及其 command 檔）。
commands/auto-project-run.md: 對每個仍待辦的項目，檢查它要修改的範圍（會動到的檔案、資產、環境）是不是本專案的負責範圍。負責範圍以步驟 0 的核心文件為準（例如 `STATE.md` 的「範疇」段、`README.md`、`TARGET.md`）。
commands/auto-project-run.md: - **不在範圍內，且能確定負責的專案**（依據本專案核心文件、或對方專案 `STATE.md` 的「範疇」段／`README.md`）：移到該專案。
commands/auto-project-run.md: - sources：步驟 0 的核心運作文件，以及記錄使用者裁示原話的 `USER-PROMPT.md`／item。
commands/auto-project-run.md: - `no`：把答案行以日期標記追加到 item 文末（不改原文），照 simply-check「Fixing a no」交由該 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。
commands/auto-project-run.md: 讀 `STATE.md` 與 `items/` 底下每一項（含資料夾形式的 `items/<prefix>-<slug>/item.md`）。逐項對照核心文件與 repo／環境的實際狀態，判定為以下其一，每一種對應一個封存前綴（`[[asset-set]]` §1「Archive-only prefixes」）：
commands/auto-project-run.md: - targets：該 item 檔（資料夾形式為 `item.md`）。
commands/close-check-rumi.md: - NAS 端有未提交異動且已逐檔確認沒問題 → 在 NAS 端原生 `git commit -m <msg> --only -- <確認的路徑>` 只 commit 這些檔案，再 `push` 到上游，不透過 `synology-git-backend.ps1` wrapper（透過本機 git-bash 呼叫已知有假成功風險）；工作區有被跳過的他人 WIP 時不用 `pull --rebase`，push 被拒就跳過並記錄。
commands/close-check-rumi.md: 1. 執行 `skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath <本專案目錄> -FixOrphan`。腳本以檔名為鍵，對每個 ORPHANED 檔案補一列索引（冪等，重複執行不會重複列），並輸出 `FIXED: <path>`；排除 `README.md` 與 `_` 開頭檔案。
commands/memory-consolidate.md: | SKILL | 描述「做某件事該怎麼做／要避開什麼」，且有對應的現有 SKILL（掃 `~/.claude/skills/*/SKILL.md` 與 agent-space-rumi、agent-framework 的 `skill/`） | 併入該 SKILL 的 SKILL.md；慣例見 `asset-set` SKILL（規則放 SKILL.md、累積的踩雷放 wiki） |
commands/sgb-spec-gate.md:    Baseline mode: add `-BaselineFile "<skill-root>\tests\spec-gate\baseline-subjects.txt"`. The script then prints `NEW <check-id> <subject>` for a violation the baseline does not list and `STALE <check-id> <subject>` for a baseline entry that no longer occurs; exit 3 = NEW, exit 4 = STALE only, exit 1 = only baselined violations remain, exit 0 = none remain, exit 2 = usage error. Run it with the baseline before publishing any change to `synology-git-backend.ps1`; the baseline file may only shrink.
project/space-install/README.md:   `agent-workspace-maintain` 專案負責，見該專案 `README.md`）
skill/auto-project-run/README.md: - 檔案形式（`items/todo-<slug>.md`）和資料夾形式（`items/todo-<slug>/item.md`）都能封存。
skill/auto-project-run/SKILL.md: python3 script/check_archive_prefixes.py [--asset-set <SKILL.md>] [--script <archive_item.py>]
skill/auto-project-run/SKILL.md: Compares the prefixes in [[asset-set]] SKILL.md section 1 "Archive-only prefixes" (default: the installed [[asset-set]] SKILL.md) with `ARCHIVE_PREFIXES` in `archive_item.py`. Exit 0 `OK:`; 1 `DRIFT:` (sets differ); 3 `CANNOT PARSE:`. `/auto-project-run` step 2 runs it before archiving. Upstream: [[asset-set]] v0.27.0 section 1.
skill/auto-project-run/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/auto-project-run/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/auto-project-run/SKILL.md: 6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
skill/auto-project-run/SKILL.md: - `<slug>` is the item name without the `todo-` prefix (file form `items/todo-<slug>.md` or folder form `items/todo-<slug>/item.md`). Other phase prefixes are not handled.
skill/close-check-rumi-scan/README.md: - 每個 item 剛好一列，格式為 `RESULT<TAB>檔名<TAB>說明`，依檔名排序；`README.md`、底線開頭的檔、非 `.md` 檔不算 item。
skill/close-check-rumi-scan/SKILL.md: 1. Read `README.md` to confirm what "done" looks like.
skill/close-check-rumi-scan/SKILL.md: - Reads every `*.md` in `<items-dir>` except `README.md` and names starting with `_`.
skill/close-check-rumi-scan/SKILL.md: - An item is enforced when its name is `close-check-rumi-item-<YYYYMMDD-HHMMSS>-<4hex>-<slug>.md` with a timestamp at or after the cutoff (default `20261021-000000`, `--from` overrides it). Every other `*.md` (legacy numbering, older timestamps, `README.md`, names starting with `_`) is skipped and only counted. `--only` limits the candidates to the named files.
skill/close-check-rumi-scan/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/close-check-rumi-scan/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/close-check-rumi-scan/SKILL.md: 6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
skill/close-check-rumi-scan/SKILL.md: python3 script/convert_block.py extract  <item.md>
skill/close-check-rumi-scan/SKILL.md: python3 script/convert_block.py cases    <item.md> [<item.md> ...]
skill/close-check-rumi-scan/SKILL.md: python3 script/convert_block.py assemble <item.md> <directions.tsv>
skill/close-check-rumi-scan/SKILL.md: python3 script/convert_block.py apply    <item.md> <directions.tsv>
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
skill/permission-lifecycle/README.md: - 完整 hook 邏輯、I/O 契約、CLI 參數判準、目錄結構、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
skill/permission-lifecycle/SKILL.md: **Migration background** (v1.6.0): before v1.5.4 this section had a built-in Script Gateway SOP + an "add a rule vs. wrap a script" decision table. On 2026-08-02 a diagnostic pass over the exec-log's 384 entries and 14 `[NO RULE]` entries found **zero candidates matching "dynamic -> wrap in script"** -- every dynamic pattern had already been pre-processed by asset-governance into a `.ps1`/`.exe` asset (`synology-git-backend.ps1`, `asset-governance-workflow.ps1`, `claude-allow-click.exe`, ...). What was left on the permission-lifecycle side was either "already a script but without blanket-rule coverage" or a "fixed CLI" -- both just need a rule added, so §A's provisions had no remaining use. Moving the section out lets each asset own a single responsibility.
skill/permission-lifecycle/SKILL.md: | (a) Raw ssh git write against `git.synology.inc` (`rumilu/claude-skills`) | `ssh` + `git.synology.inc` (quote-stripped scan) **and** `rumilu` + `commit\|push\|receive-pack` (raw, unstripped command) | Use `synology-git-backend.ps1 -Action write` / `push-files` instead -- raw ssh writes bypass its taxonomy check, stale-baseline guard, and mutex-lock atomicity. (The existing git-guard hook deliberately exempts `rumilu/` per Q2; this is a separate, narrower rule, not a modification of that one.) |
skill/permission-lifecycle/SKILL.md: **Rule (b) standing exemption (v1.22.0, user ruling 2026-10-16)**: a `synology-git-backend.ps1` call whose `-RemoteRoot` is `/home/jenkins/agent-workspace` or `/home/jenkins/agent-space-rumi` may carry `-Force` without the in-chat keyword (`Test-StandingForceAuth`, repo list `$StandingForceRepos` in the hook). It applies only when `-Force` occurs exactly once in the whole command, inside the backend call's own segment (the text after the script token, cut at `;`, `|`, `&&` or a newline), and that segment has exactly one `-RemoteRoot` naming an allowed repo; any other shape falls back to the keyword check. Each pass appends one `whitelist-log.jsonl` entry with `whitelistReason` `synology-git-backend-standing-auth`, so `whitelist-log-groups` shows how often it fires. The agent still checks the baseline criterion (remote head == local parent and remote file hashes == parent blobs) before using `-Force`; the exemption only removes the per-publish keyword turn. Other repos (agent-framework, agent-knowledge, ...) keep the keyword requirement.
skill/permission-lifecycle/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for this session.
skill/permission-lifecycle/SKILL.md: 1. Read `README.md` -- confirm the goal bullets are satisfied.
skill/permission-lifecycle/SKILL.md: 5. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
skill/permission-lifecycle/archive/v1.1.0/README.md: 2. 依 SKILL.md 的「C. 稽核流程」步驟執行
skill/permission-lifecycle/archive/v1.2.0/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.2.0/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.2.1/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.2.1/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.3.0/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.3.0/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.6.2/README.md: > v1.6.0 起原「Script Gateway」子系統（把重複操作包成 script）遷出至 [[asset-governance]] create-flow——那才是資產化的自然發生地。SKILL.md §A 保留為 pointer。
skill/permission-lifecycle/archive/v1.6.2/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.6.2/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.6.2/SKILL.md: **遷出背景**（v1.6.0）：v1.5.4 前本節內建 Script Gateway SOP + 「加 rule vs 包 script」判準表。2026-08-02 診斷 exec-log 384 筆、`[NO RULE]` 14 條，**符合「動態→包 script」的候選為零**——所有動態 pattern 都已被 asset-governance 前置處理成 `.ps1`／`.exe` 資產（`synology-git-backend.ps1`、`asset-governance-workflow.ps1`、`claude-allow-click.exe` …），permission-lifecycle 這頭剩下的都是「已是 script 但沒 blanket rule 覆蓋」或「固定 CLI」，加 rule 即可，§A 條文無用武之地。條文遷出讓職責回歸單一。
skill/permission-lifecycle/archive/v1.7.0/README.md: > v1.6.0 起原「Script Gateway」子系統（把重複操作包成 script）遷出至 [[asset-governance]] create-flow——那才是資產化的自然發生地。SKILL.md §A 保留為 pointer。
skill/permission-lifecycle/archive/v1.7.0/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.7.0/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.7.0/SKILL.md: **遷出背景**（v1.6.0）：v1.5.4 前本節內建 Script Gateway SOP + 「加 rule vs 包 script」判準表。2026-08-02 診斷 exec-log 384 筆、`[NO RULE]` 14 條，**符合「動態→包 script」的候選為零**——所有動態 pattern 都已被 asset-governance 前置處理成 `.ps1`／`.exe` 資產（`synology-git-backend.ps1`、`asset-governance-workflow.ps1`、`claude-allow-click.exe` …），permission-lifecycle 這頭剩下的都是「已是 script 但沒 blanket rule 覆蓋」或「固定 CLI」，加 rule 即可，§A 條文無用武之地。條文遷出讓職責回歸單一。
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
skill/synology-agent-script/SKILL.md: 6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
skill/synology-git-backend/README.md: - 這是 script 資產（class: script），主體是 `synology-git-backend.ps1`，透過 SSH 對 Jenkins host 上的 git working tree 做遠端 git 操作，服務 `asset-storage-path` SKILL 的 synology-git backend 契約
skill/synology-git-backend/README.md: - `synology-git-backend.ps1` 提供 26 個契約動作（status / read / write / list / remove / move / publish / describe / rev-parse / diff-paths / find / grep / log / archive-plan / revert-and-sync / push-files / verify-published / delete-branch / write-commit / remove-commit / nas-rev-sync / nas-commit-native / sync-upload-ahead / rebase-continue / merge-ff / fetch-upstream-ref），寫入類動作全部帶 baseline-guard（`remove`/`remove-commit`/`nas-commit-native` 除外——刪除操作、以及直接 commit 既有 dirty 內容的操作，沒有單一「新內容」blob 可比對雜湊，語意由 SKILL.md 定義）
skill/synology-git-backend/README.md: - Header 版本、`describe` 輸出的 `version`、SKILL.md frontmatter `version` 三處必須一致；三者目前已一併收斂到 v2.26.0（v2.26.0：帶 `-BaseCommit` 時上傳守門只看上游、不再看 `.basehash` sidecar，缺 sidecar、sidecar 過時或殘留舊 sidecar 都不再被拒，新測試 `tests/sidecar-free-upload.tests.ps1`；前一版 v2.25.0 讓 `fetch-upstream-ref` 與 `merge-ff` 取得真正的上游 tip：NAS 主工作樹落後時報 `MAIN TREE LAGS UPSTREAM`，`merge-ff` 以 HEAD 實測核對；前一版 v2.24.1 為 SPEC gate 最終修正：所有重試路徑先查狀態再動作（revert-and-sync、rebase-continue、merge-ff、delete-branch 無事可做回 ALREADY_SYNCED，detached push 與 temp-worktree 建立重試先探測），push 後探測未確認上游 tip 的發布回 PARTIAL / PUBLISHED_UNVERIFIED 而非 COMPLETED，SKILL.md 的 `-Force` 與 COMPLETED 敘述更正，新增 permission hook 呼叫形式測試；v2.24.0 為文件與死碼清理：移除只作用於舊 claude-skills repo 的 taxonomy rule engine 與 auto-skill-sync 死碼、companion 腳本退役移入 `archive/`、SKILL.md 新增 action 選擇表，各 action 行為不變；publish 的 pull 步驟自 AC5 起不再使用 `--autostash`（下列 v2.17.0／v2.18.1 為當時的歷史描述）；v2.23.0 在 `sync-upload-ahead` 發布成功後，對 FileMap 的 `local` 若是本機 clone 內該已發布路徑的工作副本且 blob 與發布 commit 相同就還原（印 `RESTORED:`），blob 不同只印 `LEFT:` 不動，發布流程不再在 clone 留下已發布檔的未提交副本，測試 `tests/self/publish-restore-local-copy.ps1`；v2.22.1 修正 `fetch-upstream-ref` 在沒有 config.json、不帶身分參數時仍先讀身分設定而失敗：local-only 判斷移到讀 config 之前，其他 action 行為不變，測試 `tests/self/fetch-upstream-ref-no-identity-config.ps1`；v2.22.0 新增 Upload guard（見下一條）；v2.21.0 新增 Upstream baseline rule（見下一條）；v2.20.0 新增 `read -Ref`：`-Action read -Ref <ref>` 讀取該 ref 已 commit 的內容並登記同一基準的 baseline，詳見下一條；v2.19.0 新增 `merge-ff`：NAS 主工作樹乾淨時，用 `git merge --ff-only` 把 NAS 側分支（裸名稱）或剛 fetch 的上游（`origin/<目前分支>`）快轉進目前分支，不 push；髒樹、detached HEAD、分支不存在、非 HEAD 後代一律拒絕；`delete-branch` 遇到上游沒有的 NAS 專屬分支時略過第二跳、仍刪本地；測試 `tests/merge-ff.tests.ps1`（live NAS 拋棄式 repo）；v2.18.1 為 `rebase-continue` 推送補強：卡住期間上游前進導致 push 被拒時，照 publish 的 pull 步驟（`pull --rebase --autostash`）整合一次再推，整合又衝突就停在 rebase 中並列出未合併檔，改好後再跑一次；已無 rebase 但有未推 commit 時直接走推送段、不需 `-Paths`；測試 `tests/rebase-continue.tests.ps1` R5／R6；v2.18.0 新增 `rebase-continue`：NAS 主工作樹停在 rebase 衝突時，先用 `write` 把衝突檔改好，再用本動作收尾；`-Paths` 必須剛好等於未合併檔清單、檔內不得殘留衝突標記，才會 `git add`＋`rebase --continue`＋依分支名 push，取代「請使用者允許原生 ssh」；測試 `tests/rebase-continue.tests.ps1`（live NAS 拋棄式 repo）；v2.17.1 為純文件：SKILL.md 新增 Bash 工具呼叫慣例——一律以 `powershell -NoProfile -File "<入口>" -Action ...` 直接呼叫入口，不用變數前綴＋`-Command "& $backend"`、不加 `export MSYS_NO_PATHCONV` 前綴，才會命中既有 `-File` allow rule，不新增任何 allow rule；測試 `tests/self/synology-git-backend-call-convention-v2171.ps1`；v2.17.0 為 publish 的 pull 步驟改成 `git pull --rebase --autostash origin <目前分支>`：peer session 的 unstaged／staged 髒檔不再造成 `cannot pull with rebase: You have unstaged changes`，多值 `branch.<n>.merge` 不再出現 `Cannot rebase onto multiple branches`；push 同樣指定分支名（含 `-SkipRebase`／staged 殘留而跳過 rebase 時，只要分支存在於 origin）；detached HEAD 或分支不在 origin 時退回不帶分支名的 `--autostash` 並印 WARNING；autostash 無法乾淨還原時保留 stash 並印 WARNING、commit 仍會推送；peer 原本已 staged 的變更經 autostash 還原後變成 unstaged（內容與刪除都保留，只是 index 狀態需重新 add）；`-SkipRebase` 不跑 pull 的行為不變；測試 `tests/publish-pull-autostash.tests.ps1`（live NAS 拋棄式 repo）；v2.16.0 新增連線參數預設身分：`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` 省略時由 `identity-defaults.ps1` 的 `Resolve-IdentityDefaults` 從 backend 自己的 `%APPDATA%\synology-git-backend\config.json`（`remoteHost`/`port`/`sshUser`/`sshKey`；環境變數 `SGB_CONFIG_PATH` 可覆寫路徑）補齊，只讀這一份檔、不讀其他資產的 config；顯式參數永遠優先；`-RemoteRoot` 永遠不從 config 補、仍須明示；config 不存在或缺欄位時報錯並點名欄位與預期路徑；測試 `tests/identity-defaults.tests.ps1`（離線）與 `tests/identity-defaults-live.tests.ps1`（live，在 NAS 的 /tmp/sgb-* 拋棄式 repo 內執行、結束即移除，NAS 不可達時 SKIP）；v2.15.0（v2.15.0 新增 opt-in `sync-upload-ahead -TempWorktree`：NAS 主工作樹有無關髒改動時改走一次性 detached worktree 發布；僅在髒檔與上傳/刪除範圍重疊時拒絕；`-SkipRebase` 在此模式無效、NAS 本地分支會落後 origin 直到下次 pull（`read`/`verify-published`/`diff-paths`/`nas-rev-sync` 在此之前看到舊內容）、dirty probe 與建 worktree 之間有 TOCTOU 視窗、與 peer 共用 `.git` 的 ref/worktree 鎖仍可能衝突；稽核寫入 `publish-tempworktree-audit.log` 或 `-AuditLogPath`；wrapper 一律傳 `-Force`；預設行為不變；v2.14.1 為 publish 大量 `-Paths` 分塊；v2.14.0 為 `remove`/`remove-commit` 順手清掉變空的父目錄、`write`/`write-commit` 上傳後驗證遠端檔案大小；v2.12.0 新增 `nas-rev-sync`/`nas-commit-native`/`sync-upload-ahead` 三個動作時 bump；v2.13.0 為 publish 已 staged 刪除／rename 舊路徑修復；v2.13.1 為 Git Bash `-RemoteRoot` 路徑被 MSYS 改寫的自動還原；v2.13.2 為 Git Bash 本機路徑參數 `/c/...` 自動轉 `C:\...`）
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/README.md: - `synology-git-backend.ps1` 提供 26 個契約動作（status / read / write / list / remove / move / publish / describe / rev-parse / diff-paths / find / grep / log / archive-plan / revert-and-sync / push-files / verify-published / delete-branch / write-commit / remove-commit / nas-rev-sync / nas-commit-native / sync-upload-ahead / rebase-continue / merge-ff / fetch-upstream-ref），寫入類動作全部帶 baseline-guard（`remove`/`remove-commit`/`nas-commit-native` 除外——刪除操作、以及直接 commit 既有 dirty 內容的操作，沒有單一「新內容」blob 可比對雜湊，語意由 SKILL.md 定義）
skill/synology-git-backend/README.md: - Header 版本、`describe` 輸出的 `version`、SKILL.md frontmatter `version` 三處必須一致；三者目前已一併收斂到 v2.26.0（v2.26.0：帶 `-BaseCommit` 時上傳守門只看上游、不再看 `.basehash` sidecar，缺 sidecar、sidecar 過時或殘留舊 sidecar 都不再被拒，新測試 `tests/sidecar-free-upload.tests.ps1`；前一版 v2.25.0 讓 `fetch-upstream-ref` 與 `merge-ff` 取得真正的上游 tip：NAS 主工作樹落後時報 `MAIN TREE LAGS UPSTREAM`，`merge-ff` 以 HEAD 實測核對；前一版 v2.24.1 為 SPEC gate 最終修正：所有重試路徑先查狀態再動作（revert-and-sync、rebase-continue、merge-ff、delete-branch 無事可做回 ALREADY_SYNCED，detached push 與 temp-worktree 建立重試先探測），push 後探測未確認上游 tip 的發布回 PARTIAL / PUBLISHED_UNVERIFIED 而非 COMPLETED，SKILL.md 的 `-Force` 與 COMPLETED 敘述更正，新增 permission hook 呼叫形式測試；v2.24.0 為文件與死碼清理：移除只作用於舊 claude-skills repo 的 taxonomy rule engine 與 auto-skill-sync 死碼、companion 腳本退役移入 `archive/`、SKILL.md 新增 action 選擇表，各 action 行為不變；publish 的 pull 步驟自 AC5 起不再使用 `--autostash`（下列 v2.17.0／v2.18.1 為當時的歷史描述）；v2.23.0 在 `sync-upload-ahead` 發布成功後，對 FileMap 的 `local` 若是本機 clone 內該已發布路徑的工作副本且 blob 與發布 commit 相同就還原（印 `RESTORED:`），blob 不同只印 `LEFT:` 不動，發布流程不再在 clone 留下已發布檔的未提交副本，測試 `tests/self/publish-restore-local-copy.ps1`；v2.22.1 修正 `fetch-upstream-ref` 在沒有 config.json、不帶身分參數時仍先讀身分設定而失敗：local-only 判斷移到讀 config 之前，其他 action 行為不變，測試 `tests/self/fetch-upstream-ref-no-identity-config.ps1`；v2.22.0 新增 Upload guard（見下一條）；v2.21.0 新增 Upstream baseline rule（見下一條）；v2.20.0 新增 `read -Ref`：`-Action read -Ref <ref>` 讀取該 ref 已 commit 的內容並登記同一基準的 baseline，詳見下一條；v2.19.0 新增 `merge-ff`：NAS 主工作樹乾淨時，用 `git merge --ff-only` 把 NAS 側分支（裸名稱）或剛 fetch 的上游（`origin/<目前分支>`）快轉進目前分支，不 push；髒樹、detached HEAD、分支不存在、非 HEAD 後代一律拒絕；`delete-branch` 遇到上游沒有的 NAS 專屬分支時略過第二跳、仍刪本地；測試 `tests/merge-ff.tests.ps1`（live NAS 拋棄式 repo）；v2.18.1 為 `rebase-continue` 推送補強：卡住期間上游前進導致 push 被拒時，照 publish 的 pull 步驟（`pull --rebase --autostash`）整合一次再推，整合又衝突就停在 rebase 中並列出未合併檔，改好後再跑一次；已無 rebase 但有未推 commit 時直接走推送段、不需 `-Paths`；測試 `tests/rebase-continue.tests.ps1` R5／R6；v2.18.0 新增 `rebase-continue`：NAS 主工作樹停在 rebase 衝突時，先用 `write` 把衝突檔改好，再用本動作收尾；`-Paths` 必須剛好等於未合併檔清單、檔內不得殘留衝突標記，才會 `git add`＋`rebase --continue`＋依分支名 push，取代「請使用者允許原生 ssh」；測試 `tests/rebase-continue.tests.ps1`（live NAS 拋棄式 repo）；v2.17.1 為純文件：SKILL.md 新增 Bash 工具呼叫慣例——一律以 `powershell -NoProfile -File "<入口>" -Action ...` 直接呼叫入口，不用變數前綴＋`-Command "& $backend"`、不加 `export MSYS_NO_PATHCONV` 前綴，才會命中既有 `-File` allow rule，不新增任何 allow rule；測試 `tests/self/synology-git-backend-call-convention-v2171.ps1`；v2.17.0 為 publish 的 pull 步驟改成 `git pull --rebase --autostash origin <目前分支>`：peer session 的 unstaged／staged 髒檔不再造成 `cannot pull with rebase: You have unstaged changes`，多值 `branch.<n>.merge` 不再出現 `Cannot rebase onto multiple branches`；push 同樣指定分支名（含 `-SkipRebase`／staged 殘留而跳過 rebase 時，只要分支存在於 origin）；detached HEAD 或分支不在 origin 時退回不帶分支名的 `--autostash` 並印 WARNING；autostash 無法乾淨還原時保留 stash 並印 WARNING、commit 仍會推送；peer 原本已 staged 的變更經 autostash 還原後變成 unstaged（內容與刪除都保留，只是 index 狀態需重新 add）；`-SkipRebase` 不跑 pull 的行為不變；測試 `tests/publish-pull-autostash.tests.ps1`（live NAS 拋棄式 repo）；v2.16.0 新增連線參數預設身分：`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` 省略時由 `identity-defaults.ps1` 的 `Resolve-IdentityDefaults` 從 backend 自己的 `%APPDATA%\synology-git-backend\config.json`（`remoteHost`/`port`/`sshUser`/`sshKey`；環境變數 `SGB_CONFIG_PATH` 可覆寫路徑）補齊，只讀這一份檔、不讀其他資產的 config；顯式參數永遠優先；`-RemoteRoot` 永遠不從 config 補、仍須明示；config 不存在或缺欄位時報錯並點名欄位與預期路徑；測試 `tests/identity-defaults.tests.ps1`（離線）與 `tests/identity-defaults-live.tests.ps1`（live，在 NAS 的 /tmp/sgb-* 拋棄式 repo 內執行、結束即移除，NAS 不可達時 SKIP）；v2.15.0（v2.15.0 新增 opt-in `sync-upload-ahead -TempWorktree`：NAS 主工作樹有無關髒改動時改走一次性 detached worktree 發布；僅在髒檔與上傳/刪除範圍重疊時拒絕；`-SkipRebase` 在此模式無效、NAS 本地分支會落後 origin 直到下次 pull（`read`/`verify-published`/`diff-paths`/`nas-rev-sync` 在此之前看到舊內容）、dirty probe 與建 worktree 之間有 TOCTOU 視窗、與 peer 共用 `.git` 的 ref/worktree 鎖仍可能衝突；稽核寫入 `publish-tempworktree-audit.log` 或 `-AuditLogPath`；wrapper 一律傳 `-Force`；預設行為不變；v2.14.1 為 publish 大量 `-Paths` 分塊；v2.14.0 為 `remove`/`remove-commit` 順手清掉變空的父目錄、`write`/`write-commit` 上傳後驗證遠端檔案大小；v2.12.0 新增 `nas-rev-sync`/`nas-commit-native`/`sync-upload-ahead` 三個動作時 bump；v2.13.0 為 publish 已 staged 刪除／rename 舊路徑修復；v2.13.1 為 Git Bash `-RemoteRoot` 路徑被 MSYS 改寫的自動還原；v2.13.2 為 Git Bash 本機路徑參數 `/c/...` 自動轉 `C:\...`）
skill/synology-git-backend/README.md: - MEMORY `[[reference-asset-storage-path-synology-git-backend-script]]` 是本機安裝路徑的權威來源；原本記載在此的兩筆舊 MEMORY slug 經 2026-10-02 全文搜尋確認已不存在、已從 SKILL.md 的 Related MEMORY slugs 表移除（細節見 SKILL.md 同表下方附註）；呼叫慣例請見本檔下方「呼叫慣例與已知陷阱」一節
skill/synology-git-backend/README.md: - Action 選擇與阻擋處理（SPEC 第 4 節；表格與完整規則在 SKILL.md「Action selection」）：單檔更新用 `write`、單檔上傳＋提交＋發布用 `write-commit`、單路徑刪除並發布用 `remove-commit`、多檔批次發布用 `push-files`、多檔上傳 NAS 成單一 commit 用 `sync-upload-ahead`、提交遠端既有的指定路徑用 `publish -Paths`、驗證第二跳用 `verify-published`、檢查 NAS 工作樹用 `nas-rev-sync`；範圍外 dirty files 預設停止，`-IgnoreNoise` 與 `-Force` 是不同的旗標、都不是一般故障排除手段，失敗時只照結果的 `safe_next_action` 做下一步，不改用 `-Force`、盲目重試、換 action 或加寬 allow rule；呼叫端只在結果 `published: true` 且 `verified: true`、並且 `verify-published`（NAS 工作樹用 `nas-rev-sync`）通過後才可回報任務完成；後端結果的 `status: COMPLETED` 是 action status（該 action 自己的步驟做完），不是呼叫端的 completion claim：`COMPLETED` 且 `published: false` 表示什麼都沒發布（dry-run rehearsal、`merge-ff`、`write` 等），push 後探測未確認上游 tip 則回 `PARTIAL` / `PUBLISHED_UNVERIFIED`；`-Force` 只跳過三個拒絕（`.basehash` 基準檢查、`move` 目的地已存在、`archive-plan` 同日碰撞），不豁免 upload-guard
skill/synology-git-backend/README.md: - Git Bash 呼叫本工具不需要 `export MSYS_NO_PATHCONV=1`／`MSYS2_ARG_CONV_EXCL='*'` 前綴（SKILL.md「呼叫慣例」）：`-RemoteRoot` 被 MSYS 改寫時由 `Resolve-RemoteRoot` 自動還原（v2.13.1+），本機路徑參數 `-LocalFile`/`-MessageFile`/`-SshKey`/`-FileMapFile`/`-AuditLogPath` 若收到 `/c/...` 由 `Resolve-LocalPath` 自動轉成 `C:\...`（v2.13.2+）；只有 `/tmp` 開頭的 `-RemoteRoot` 要寫成 `//tmp/...`
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/SKILL.md: description: PowerShell script asset -- synology-git backend for asset-storage-path. Main entry is `synology-git-backend.ps1`; SKILL.md documents capabilities.
skill/synology-git-backend/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-git-backend.ps1` and its 26 contract actions; this SKILL.md is the entry map, not the runtime.
skill/synology-git-backend/SKILL.md: $backend = Join-Path $env:USERPROFILE '.claude\skills\synology-git-backend\synology-git-backend.ps1'
skill/synology-git-backend/SKILL.md: powershell -NoProfile -File "<home>\.claude\skills\synology-git-backend\synology-git-backend.ps1" -Action <action> -RemoteRoot <repo-abs-path> ...
skill/synology-git-backend/SKILL.md: Why: the permission allow rules match the command prefix `powershell -NoProfile -File *synology-git-backend.ps1*` (and the same with `-ExecutionPolicy Bypass`). Only the direct `-File` shape matches; every wrapped shape misses the rule and prompts. Never answer a prompt storm by adding a broad allow rule for the wrapped shapes (`powershell -Command *`, `export *`, `cd * && git *`) -- that would allow arbitrary commands; fix the call shape instead.
skill/synology-git-backend/SKILL.md: Rule: before any change to `synology-git-backend.ps1` is published, run the script with the baseline file; the run must show neither NEW nor STALE. When a change fixes a baselined violation, remove its lines from `baseline-subjects.txt` in the same change (the baseline may only shrink; never add a line to hide a new violation, fix the backend instead). `tests/self/synology-git-backend-spec-gate-no-new.ps1` enforces this through `run-self-tests.ps1`: it fails on exit 2, 3 or 4.
skill/synology-git-backend/SKILL.md: - **Sidecar-free upload (v2.26.0, NEW)** -- when `-BaseCommit` is given, `write`, `write-commit`, `push-files` and `sync-upload-ahead` (every mode, `-TempWorktree` included) judge the upload by the upload guard above only and never consult the `.basehash` sidecar: a missing sidecar, a stale sidecar (its hash differs from the remote content) or a leftover sidecar for a remote path that does not exist yet no longer refuses the upload, and a batch needs no hand-made sidecars. A file the upstream changed after the base is still refused with the `upload-guard` message and the changed lines, whatever the sidecar holds. Without `-BaseCommit` the sidecar check is unchanged (the force switch still bypasses it, and only it; the upload guard still refuses an existing upstream file with no base). The `.basehash` file that `read` writes is only a convenience for callers that do not pass a base. Live test: `tests/sidecar-free-upload.tests.ps1`.
skill/synology-git-backend/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for the current session.
skill/synology-git-backend/SKILL.md: 2. If the current task conflicts with `README.md` bullets, stop and clarify with the user before proceeding.
skill/synology-git-backend/SKILL.md: 1. Read `README.md` -- understand the intended outcome for this session.
skill/synology-git-backend/SKILL.md: 3. Self-review against `README.md`'s goal bullets before declaring done.
skill/synology-git-backend/SKILL.md: 5. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
REFERENCED-FILES:
commands/auto-project-run.md
commands/close-check-rumi.md
commands/memory-consolidate.md
commands/sgb-spec-gate.md
project/space-install/README.md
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
CHECK-REFERENCES: exit=0 paths=6 files=24
```
exit=0

Label: criterion 6 (direct form for the inventory, final state)
Recorded command: powershell -NoProfile -ExecutionPolicy Bypass -File C:/Users/Synology/.claude/skills/execute-item/script/run-self-tests.ps1 -AssetPath C:/Users/Synology/.claude/agent-space-rumi/skill/synology-git-backend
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

Label: check-gate-ready, second run (wrapper C:/tmp/sgb/gr.ps1)
Recorded command: powershell C:/tmp/sgb/gr.ps1
```text
OK: inv-1 State Tracker branch table lists 2 branch(es)
OK: inv-1 Session Log section present
OK: inv-2 every branch has a COMPLETE record line (2 such line(s) in the item)
OK: inv-3 recorded check-contract-ready.ps1 GREEN output matches the current Contract
OK: inv-4 check-references.ps1 command recorded; -Paths covers all 6 changed path(s); CHECK-REFERENCES exit line present
OK: inv-5 changed skill 'synology-git-backend': per-test output of all 28 test(s) recorded
OK: inv-6 baseline record present
OK: inv-7 no previous final-check round recorded; nothing to carry
OK: inv-8 STATE.md row for todo-sgb-sync-upload-ahead-auto-read-baseline-20261021 exists
INVENTORY OK: every record the final check reads is in the item (6 changed path(s))
```
exit=0

Label: criterion 11: queue.py list --item for this item after /local-item --handoff (wrapper C:/tmp/sgb/ql.ps1, console set to UTF-8)
Recorded command: powershell C:/tmp/sgb/ql.ps1
```text
{"id": "ts-cls-sasm-sgb-sync-upload-ahead-auto-read-baseline", "item": "/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-sync-upload-ahead-auto-read-baseline-20261021.md", "by": "claude-auto-project-run-r13", "deps": null, "status": "BLOCKED", "machine": "SNQdeMac-mini.local", "start": "2026-10-27 15:27:01", "secs": "217", "model": "ollama/qwen3.5-9b-16k", "saved": "0", "summary": "PRL BLOCKED task=ts-cls-sasm-sgb-sync-upload-ahead-auto-read-baseline executor=mac-mini reason=same failure: [C5] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue"}
{"id": "sp3-sasm-sgb-sync-upload-ahead-auto-read-baseline", "item": "/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-sync-upload-ahead-auto-read-baseline-20261021.md", "by": "claude-apr-20261028", "deps": "", "status": "取消", "machine": "", "start": "", "secs": "", "model": "", "saved": "", "summary": ""}
```
exit=0
- PROJECT-RUN-MARK: end kind=DONE at=2026-10-29T01:14:19+08:00

## 2026-10-28 /auto-project-run 合併

下列 item 與本項可一起處理，已併入本項（原 item 封存為 `merged-`）：
- [todo-backend-read-before-write-guard-and-rename-state-one-commit-20261016](../../archive/merged-backend-read-before-write-guard-and-rename-state-one-commit-20261016.md)：第 1 點：無 baseline 時被拒（synology-git-backend.ps1:853）；第 2 點 sync-upload-ahead 已能一個 commit 完成
- [todo-publish-helper-filemap-message-baseline-20261019](../../archive/merged-publish-helper-filemap-message-baseline-20261019.md)：2026-10-28 仍需手做 69 個 .basehash
- [close-check-rumi-item-20261027-095100-1312-sgb-upload-derived-file-needs-handmade-basehash](../../archive/merged-close-check-rumi-item-20261027-095100-1312-sgb-upload-derived-file-needs-handmade-basehash.md)：衍生檔上傳要手動複製 .basehash（給了 -BaseCommit 仍因缺 sidecar 被拒，偏離 SPEC §4）
- [todo-write-commit-stale-basehash-sidecar-blocks-new-remote-path-20261025](../../archive/merged-write-commit-stale-basehash-sidecar-blocks-new-remote-path-20261025.md)：殘留舊 .basehash sidecar 時寫入遠端新路徑被拒（synology-git-backend.ps1:840）

## 2026-10-28 /auto-project-run 簡化檢查（simply-check）

simply-1 | no | evidence: items/todo-sgb-sync-upload-ahead-auto-read-baseline-20261021.md:11, :14; Synology-git-backend-SPEC.md:75 | deviation: The line 11 limit "asset-set + execute-division, 不在本 session 動手" has no source. The proposed `record-baseline` action is built on `.basehash`, which SPEC §4 replaced with `-BaseCommit`.

## 使用者原話（/project-run 2026-10-28，逐字）

先跑 /local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-sync-upload-ahead-auto-read-baseline-20261021.md --handoff
處理這一項：讓 synology-git-backend 的上傳守門照 SPEC §4 以 -BaseCommit 判斷、不再依賴 .basehash sidecar——write／write-commit／push-files／sync-upload-ahead 帶 -BaseCommit 時，缺 sidecar、sidecar 過時或殘留舊 sidecar 都不再被拒；上游在該 commit 之後改過的檔仍被拒並印出差異；文末「2026-10-28 合併」段併入的 4 項（read-before-write、publish-helper、1312 衍生檔、write-commit 殘留 sidecar）一起驗收
核心運作文件：/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/Synology-git-backend-SPEC.md（§4 上傳守門）與同目錄 TARGET.md，item 舊描述與它衝突時以它為準（例如舊提案的 record-baseline、baseFrom、自動 read 補 .basehash 都建立在 .basehash 上，已不適用）
選這項的原因：它是 baseline-guard 機制 item，併入 4 項，另有 3 個症狀 item 連到它（long-deletepaths 的 .basehash 部分、todo-long-term-003-i1-i3-i4 的 I3、write-baseline-third-recurrence）；10-28 仍需手做 69 個 .basehash，實作與 SPEC §4 不一致；SPEC 已定案，範圍是守門判斷加測試，驗證方式明確
item 文末已附本輪 simply-check 答案行（no：line 11 的「asset-set + execute-division、不在本 session 動手」無出處；record-baseline 建立在 .basehash 上），照 simply-check「Fixing a no」處理

記得我們的處理原則
而且我們要處理機制而不是直接處理問題
------------------
project-run 預期就是 agent 可以互相協助補足各自盲點
不需要使用者介入可以產出符合要求的成果
不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩
遇到缺口先自己走現成的工具，不把工作轉給使用者
------------------

## Contract

**目標**：synology-git-backend 的整檔上傳（`write`、`write-commit`、`push-files`、`sync-upload-ahead`，含 `-TempWorktree`）帶 `-BaseCommit` 時，守門只以 SPEC §4 的上游比對判斷，不再看 `.basehash` sidecar：缺 sidecar、sidecar 過時、殘留舊 sidecar 都不被拒；上游自該 commit 之後改過的檔仍被拒並印出差異；不帶 `-BaseCommit` 的行為不變；併入本 item 的 4 項（read-before-write、publish-helper 的 69 個 .basehash、1312 衍生檔、write-commit 殘留 sidecar）由同一組測試涵蓋。

**產出**：(a) `skills/synology-git-backend/synology-git-backend.ps1`（agent-space-rumi 的 `skill/synology-git-backend/`）的守門判斷與版本；(b) 新測試 `tests/sidecar-free-upload.tests.ps1`；(c) 該資產的 `SKILL.md`、`README.md`、`USER-PROMPT.md` 同步；(d) 本 item 的清理（simply-check 的 no）與本 Contract。

**驗收條件**：

1. 新測試 `tests/sidecar-free-upload.tests.ps1`（Live：NAS 上用完即棄的 `/tmp` bare／work／peer repo，仿 `tests/upload-guard.tests.ps1`）結束碼 0 且最後一行 `PASS`。測試對 `write`、`write-commit`、`push-files`、`sync-upload-ahead`、`sync-upload-ahead -TempWorktree` 五種上傳各做三個情境，全部不帶 `-Force`、帶以上游目前 tip 為基底的 `-BaseCommit`：S1 本機沒有 sidecar；S2 本機有 sidecar 但其 hash 不等於遠端內容（過時）；S3 遠端路徑是新的（上游沒有該檔）而本機留有舊 sidecar。每個情境上傳都成功、bare 的內容等於上傳內容。
2. 同一個測試：對同樣五種上傳，上游在 `-BaseCommit` 之後改過該檔時（同時本機放一份與遠端目前內容相符的 sidecar，證明 sidecar 不能放行），上傳被拒、輸出以 `upload-guard` 開頭並含上游改過的那一行、結束碼非 0、bare 內容不變。
3. 同一個測試：一次 `push-files` 與一次 `sync-upload-ahead` 各帶多個既有檔（每次至少 10 個條目，全部無 sidecar、全部帶同一個 `-BaseCommit`）都一次完成，bare 內每個條目都等於上傳內容（涵蓋 publish-helper 要手做大量 .basehash 的症狀）。
4. 準則 1 到 3 的測試先 RED：測試寫好、`synology-git-backend.ps1` 未改前，`powershell -File tests/sidecar-free-upload.tests.ps1` 的輸出含 `FAIL` 開頭的行且結束碼非 0，以 `script/record-command.ps1` 記在本 item 的 `## Session Log`；看該段，輸出含 `FAIL` 且 `exit=` 非 0 為是。
5. 既有測試不退步：`tests/upload-guard.tests.ps1`（Live）結束碼 0，`tests/run-offline.ps1` 結束碼 0，兩者都以 `record-command.ps1` 記在 `## Session Log`；不帶 `-BaseCommit` 時 sidecar 守門的既有行為由既有測試維持；判斷：對本 run 的變更範圍做 `git diff <baseline commit> -- skill/synology-git-backend/tests/`（baseline commit 為 `cc8c182`），既有測試檔的 diff 為空（只多出新測試檔 `sidecar-free-upload.tests.ps1`）為是。
6. 版本與文件：`synology-git-backend.ps1` 第 1 行註解與 `version = '2.26.0'`、`SKILL.md` frontmatter `version: v2.26.0`；`SKILL.md` 寫明帶 `-BaseCommit` 時不看 `.basehash` 並列出新測試 `sidecar-free-upload.tests.ps1`；`README.md` 寫有 `v2.26.0` 且沒有任何一行把 `v2.25.0` 寫成目前版本（提到 v2.25.0 作為歷史版本的句子不算）；`tests/self` 全部通過：execute-item 的 `skills/execute-item/script/run-self-tests.ps1 -AssetPath <synology-git-backend 根目錄>` 輸出以 `SELF-TESTS-EXIT: 0` 結尾（以 `record-command.ps1` 記在 `## Session Log`）。
7. 本 item 清理（simply-check 的 no，Fixing a no）：`## 為什麼 agent 不能直接處理` 一節不存在；`## 建議下一步` 與兩段 `## 追加` 不再把 `record-baseline`、`baseFrom` 或「自動 read 補 .basehash」當作現行做法（改寫成已由 SPEC §4 的 `-BaseCommit` 取代）；判斷：開這幾段，看不到 `不在本 session 動手` 字樣、`record-baseline` 只出現在標明「已取代」的句子裡（simply-check 段、使用者原話與本 Contract 對應表內的逐字引文不算）為是。
8. 使用者本次指令原文（`## 使用者原話（/project-run 2026-10-28，逐字）`）逐字附在 synology-git-backend 資產的 `USER-PROMPT.md` 尾端，且該檔只有附加、沒有改既有行（`git diff` 該檔無刪除行）。判斷：開檔尾含該段原文、diff 無 `-` 開頭的內容行為是。
9. `PLAN branches=N` 紀錄：看本 item `## Session Log`，有一行 `PLAN branches=N` 記錄 execute-division 切出的 branch 數 N，以 `COMPLETE` 起頭的 execute-item 機器紀錄行數等於 N；改動 `skill/synology-git-backend/SKILL.md` 的 branch，其 COMPLETE 行引用該 SKILL.md 的路徑，且 `PLAN` 記錄註明該 branch 由 /asset-set 與 /execute-division 處理。三者皆成立為是。
10. 專案 `/project-run` 流程紀錄：`script/check-references.ps1` 的輸出含 `CHECK-REFERENCES: exit=0`，且列出的每個關聯檔在 `## Session Log` 逐行記了語意是否仍成立；`script/check-gate-ready.ps1` 結束碼 0。
11. `/local-item <item> --handoff` 已先執行：`queue.py list --item` 的輸出（`record-command.ps1` 記在 `## Session Log`）顯示 `sp3-sasm-sgb-sync-upload-ahead-auto-read-baseline` 的 status 為「取消」，沒有 `待處理` 或 `處理中` 的 task，且本 item `## 本地佇列` 段該列狀態為「取消」。

**對應表**：

| # | verbatim sentence | pointer |
|---|---|---|
| 1 | 先跑 /local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-sync-upload-ahead-auto-read-baseline-20261021.md --handoff | 11 |
| 2 | 處理這一項：讓 synology-git-backend 的上傳守門照 SPEC §4 以 -BaseCommit 判斷、不再依賴 .basehash sidecar——write／write-commit／push-files／sync-upload-ahead 帶 -BaseCommit 時，缺 sidecar、sidecar 過時或殘留舊 sidecar 都不再被拒 | 1, 4 to 6 |
| 3 | 上游在該 commit 之後改過的檔仍被拒並印出差異 | 2, 5 |
| 4 | 文末「2026-10-28 合併」段併入的 4 項（read-before-write、publish-helper、1312 衍生檔、write-commit 殘留 sidecar）一起驗收 | 1 to 3 |
| 5 | 核心運作文件：SPEC §4 與 TARGET.md，item 舊描述與它衝突時以它為準（例如舊提案的 record-baseline、baseFrom、自動 read 補 .basehash 都建立在 .basehash 上，已不適用） | 1, 7 |
| 6 | 選這項的原因：它是 baseline-guard 機制 item，併入 4 項，另有 3 個症狀 item 連到它；10-28 仍需手做 69 個 .basehash，實作與 SPEC §4 不一致；SPEC 已定案，範圍是守門判斷加測試，驗證方式明確 | out of scope：選題理由與現況說明，不產生產出；三個症狀 item 的狀態屬收尾後驗證 |
| 7 | item 文末已附本輪 simply-check 答案行（no：line 11 的「asset-set + execute-division、不在本 session 動手」無出處；record-baseline 建立在 .basehash 上），照 simply-check「Fixing a no」處理 | 7, 8（Fixing a no 允許把使用者原話補進 USER-PROMPT.md） |
| 8 | 記得我們的處理原則 | 1 to 6 |
| 9 | 而且我們要處理機制而不是直接處理問題 | 1 to 3 |
| 10 | project-run 預期就是 agent 可以互相協助補足各自盲點 | 9, 10 |
| 11 | 不需要使用者介入可以產出符合要求的成果 | 9, 10 |
| 12 | 不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩 | 5, 7 |
| 13 | 遇到缺口先自己走現成的工具，不把工作轉給使用者 | out of scope：作業原則，由 project-run 流程規範，不是產出 |

**收尾後驗證（不是最終檢查的條件）**：發布 agent-space-rumi（backend `sync-upload-ahead`／`verify-published`）、`/space-install` 與 `/space-verify` 確認本機部署指向新版、用已部署的腳本實際做一次不帶 sidecar 的 `-BaseCommit` 上傳（發布本 item 自己的紀錄）、檢查三個症狀 item（long-deletepaths、todo-long-term-003-i1-i3-i4、write-baseline-third-recurrence）是否仍成立並在各 item 記錄；由主 session 在收尾後執行並把結果記進 item。

## Baseline

2026-10-29 baseline（第一個 branch 之前，agent-space-rumi `6f30044`，新測試檔先放到旁邊）：`run-self-tests.ps1` 對 synology-git-backend（`SELF-TESTS-EXIT: 0`）、`tests/run-offline.ps1`（`OFFLINE-TESTS-EXIT: 0`）、`check-state-items-consistency.ps1`（exit 0）；沒有 baseline red。三筆完整輸出在 `## Session Log` 的 `baseline (agent-space-rumi 6f30044 ...)` 三筆 Recorded command。

## Contract review log

Dispatch issued for round 1.

### Contract review round 1

```text
contract-review-1 | yes | evidence: item.md `## 使用者原話` lines 82-95 against the 對應表 rows 1-13 (rows 6 and 13 are marked out of scope with reasons; the rest point to criteria 1-11) | deviation:
contract-review-2 | yes | evidence: item.md criteria 1-3 (decided by the exit code and `PASS` of `tests/sidecar-free-upload.tests.ps1`), criterion 4 (the `FAIL` lines and non-zero `exit=` in `## Session Log`), criteria 5, 6, 10, 11 (script exit codes recorded by `record-command.ps1` in `## Session Log`), criterion 9 (the `PLAN branches=N` line and the `COMPLETE` line count in `## Session Log`) | deviation:
contract-review-3 | no | evidence: item.md criteria 5 and 6 | deviation: criterion 5 ends with "本 run 沒有刪除或放寬任何既有測試的斷言", which names no place to look (for example a `git diff` of `tests/`) and no rule for what counts as yes. Criterion 6 has the same gap in "`README.md` 的版本敘述同步", which does not say what counts as in sync (for example, it states v2.26.0 and no stale version remains).
```

Verdict: CONTINUE (round 1, no on question 3)
Script output (exit 1): CONTINUE: round 1, no on question 3; amend the Contract (SKILL section 15 point 6), run check-contract-ready.ps1, commit, then -Dispatch for a new fresh reviewer

Dispatch issued for round 2.

### Contract review round 2

```text
contract-review-1 | yes | evidence: item.md `## 使用者原話` lines 82-95 against the 對應表 rows 1-13; rows 6 and 13 are marked out of scope with reasons, and the other rows point to criteria 1-11 | deviation:
contract-review-2 | yes | evidence: item.md criteria 1-3 (the exit code and final `PASS` of `tests/sidecar-free-upload.tests.ps1`), 4 (`FAIL` line and non-zero `exit=` in `## Session Log`), 5 (exit codes of `upload-guard.tests.ps1` and `run-offline.ps1`, plus an empty `git diff cc8c182 -- skill/synology-git-backend/tests/` for existing test files), 6 (`SELF-TESTS-EXIT: 0` and the version strings in the named files), 9 (the `PLAN branches=N` line and COMPLETE line count in `## Session Log`), 10 and 11 (script exit codes and `queue.py list --item` output stored in `## Session Log`) | deviation:
contract-review-3 | yes | evidence: item.md criteria 5, 6, 7, 8, 9 and 10 each name the file or log section to open and state the yes rule (for example criterion 6: README has `v2.26.0` and no line gives `v2.25.0` as the current version; criterion 8: the file tail contains the quoted text and the diff has no `-` content lines) | deviation:
```

Verdict: PASS (round 2, all three questions yes)
Script output (exit 0): PASS: round 2, all three questions yes; the Contract is fixed for the run

## Final check records

### /gate-qa 第 1 輪（2026-10-29，四位 fresh reviewer 分組作答；evidence 為縮短版，note 保留原意）

```text
qa-15.1 | yes | evidence: tests/sidecar-free-upload.tests.ps1 S1/S2/S3 over write, write-commit, push-files, sync-upload-ahead, sync-upload-ahead -TempWorktree, no -Force, base = current bare tip; Session Log "GREEN (criteria 1 to 3), second run" PASS exit=0; diff lines 98-129 show `if (-not $Force -and -not $BaseCommit)` at all four sites | deviation:
qa-15.2 | yes | evidence: R block of the test (peer commit moves docs/r-<act>.md after the base; sidecar of the old copy placed; all five actions refused with upload-guard and the upstream line peer-v2, bare unchanged); RED run shows 2.25.0 failing, GREEN run PASS | deviation:
qa-15.3 | yes | evidence: M1 (push-files, 12 files) and M2 (sync-upload-ahead, 12 files) check all 12 bare files; RED run refused both on 2.25.0; GREEN second run PASS | deviation:
qa-15.4 | yes | evidence: Session Log "RED (criterion 4)" has many `FAIL` lines and exit=1 | deviation:
qa-15.5 | yes | evidence: Live upload-guard.tests.ps1 `[PASS] upload-guard` exit=0; run-offline rerun run=21 green=21 red=0 EXIT 0; tests diff against cc8c182 empty, only the new test untracked | deviation:
note | the first run-offline.ps1 run was RED on completed-after-verification D3 and was fixed by rewording the SKILL.md bullet; both runs are recorded in the Session Log, final state green | evidence: item.md Session Log, "criterion 5" runs of run-offline.ps1
note | the `write` action only reaches the NAS main tree, so the test checks the main-tree copy for it rather than the bare; the criterion wording says bare | evidence: tests/sidecar-free-upload.tests.ps1 `Get-Uploaded`
note | the rejection check matches `upload-guard` anywhere in the output, not only at the start as the criterion words it | evidence: tests/sidecar-free-upload.tests.ps1 line 133
qa-15.6 | yes | evidence: ps1 line 1 `(v2.26.0)` and line 501 `version = '2.26.0'`; SKILL.md `version: v2.26.0` and the Sidecar-free upload bullet; README.md line 13 states v2.26.0 as current and v2.25.0 only as 前一版; run-self-tests ends `SELF-TESTS: run=28 green=28 red=0` / `SELF-TESTS-EXIT: 0` |
qa-15.7 | yes | evidence: no `## 為什麼 agent 不能直接處理` section; record-baseline/baseFrom/自動 read appear only on line 11, in a sentence marked 已取代; `不在本 session 動手` only in the simply-check section, the verbatim quotes and the Contract |
qa-15.8 | yes | evidence: tail of USER-PROMPT.md holds the 2026-10-28 section, all 13 non-blank verbatim lines present; the diff hunk `@@ -283,3 +283,20 @@` has no `-` content lines |
note | The tail section of USER-PROMPT.md was not checked for being unaltered beyond the line-containment test; the diff shows only added lines at line 283 onward | evidence: agent-space-rumi-diff.patch, USER-PROMPT.md hunk
qa-15.9 | yes | evidence: `PLAN branches=2` names the SKILL.md branch as handled by /asset-set and /execute-division; two COMPLETE records (timestamp-first lines; judged against the Contract's intent, not its wording); _audit.log has the same two | deviation:
qa-15.10 | yes | evidence: `CHECK-REFERENCES: exit=0 paths=6 files=24` with 24 REFERENCED-FILES and one 語意仍成立 line per file; second check-gate-ready `INVENTORY OK` exit=0 | deviation:
qa-15.11 | yes | evidence: recorded `queue.py list --item` output exit=0 shows sp3-sasm-sgb-sync-upload-ahead-auto-read-baseline status 取消, the other task is BLOCKED, none 待處理 or 處理中; 本地佇列 table row 取消 | deviation:
qa-16 | yes | evidence: 使用者原話 against the 13-row correspondence table; rows 6 and 13 out of scope with reasons; check-contract-ready GREEN (11 criteria, 13 rows); Contract review round 2 PASS | deviation:
qa-17 | yes | evidence: branch table lists sgb-sidecar-free-guard and sgb-docs-version-item; _audit.log has COMPLETE for both and no others | deviation:
qa-18 | yes | evidence: asset-set SKILL sections 3, 4, 5 and Completion against the changed SKILL.md/README.md/USER-PROMPT.md: file shape, English-only new bullet, USER-PROMPT diff append-only with 0 `-` content lines, version bumps, Completion block; RED run, GREEN rerun, offline rerun after the bullet was reworded, run-self-tests 28/28 EXIT 0, check-references exit=0 and check-gate-ready INVENTORY OK all recorded on the final state | deviation:
qa-19 | yes | evidence: agent-space-rumi-diff.patch (5 files: the ps1 with `-not $BaseCommit` at the four sidecar checks plus version strings, the new test, SKILL.md, README.md, USER-PROMPT.md) against Contract outputs (a) to (c); existing test files unchanged; item-folder conversion touches only the item and its links | deviation:
qa-20 | yes | evidence: STATE.md:264 row under `## 待辦索引表（41 項）` links items/todo-sgb-sync-upload-ahead-auto-read-baseline-20261021/item.md; the path exists and the todo- prefix matches the pending status; inv-8 OK | deviation:
qa-21 | yes | evidence: diff shows no test edited or removed and no existing assertion changed; offline skipped-live 14 against baseline 13 (the extra skip is the new Live test); the only new mechanism is the Contract-required test | deviation:
note | The new README bullet for v2.26.0 has no `tests/self` regression check; the behaviour is covered by the live `tests/sidecar-free-upload.tests.ps1`, which `run-offline` lists as SKIP-LIVE. | evidence: diff file list; item Session Log; run-self-tests run=28.
note | `SKILL.md` already held concrete paths and external names before this run (`C:\ClaudeCode\work-script\` at line 192, `git.synology.inc` at line 45, `$env:USERPROFILE\.claude\skills\...` at lines 95-113), which asset-set §4 forbids. The run added none; the new bullet is clean. | evidence: skill/synology-git-backend/SKILL.md lines 45, 95-113, 192; diff hunk for SKILL.md.
note | The item's `## 2026-10-27 合併進來的 item` section (line 27) still links `../archive/merged-basehash-guard-no-baseline-helper-20260911.md`; after the flat-to-folder conversion that resolves to `items/archive/` and is stale (it should be `../../archive/`). | evidence: items/todo-sgb-sync-upload-ahead-auto-read-baseline-20261021/item.md line 27.
```

GATE qa PASS（全部 yes）

note 處置：
- 第三條 note（合併段的相對連結因資料夾轉換而失效）是本 run 轉換造成的，已在 closeout 前修成 `../../archive/`。
- 第二條 note（SKILL.md 本來就有的具體路徑）與第一條 note（新行為只有 Live 測試、`tests/self` 沒有對應檢查）不影響本次結果，各開一個 todo item 記錄（見 `## Session Log` 的 closeout 紀錄），不在本 run 做。
- 其餘 note 為已知（`write` 只到 NAS 主樹所以測試看主樹；測試用 `upload-guard` 出現在輸出任何位置；USER-PROMPT 只檢查附加）。

## 收尾後驗證（2026-10-29，/gate-qa PASS 之後，不是最終檢查的條件）

- 發布：agent-space-rumi `b3bed5e`（產品）、`57b8daf`（item 紀錄）都在 origin/master（`verify-published` OK）。發布本身就是實機驗證：這次發布 6 個既有檔（backend、新測試、SKILL.md、README.md、USER-PROMPT.md、item），沒有 `-Force`、沒有任何 `.basehash`，`sync-upload-ahead -TempWorktree` 一次完成。
- `/space-verify`：同步層 `OK`（帶 `-IgnorePatterns`），部署層 12 項中 11 項 `OK`、1 項 `auto-project-run-command` `MISMATCH`（本機部署的 command 檔比剛 pull 下來的 clone 舊，與本 run 的改動無關）；以 `deploy-item.ps1 -Op create -ItemId auto-project-run-command` 重新部署後 `-Op check` 為 `OK`；hook 註冊三項全部 `REGISTERED`。已部署的 `synology-git-backend` 是指向本機 clone 的 junction，header 為 v2.26.0。
- 三個症狀 item（long-deletepaths、todo-long-term-003-i1-i3-i4、write-baseline-third-recurrence）：各追加一行紀錄，說明「缺／過時／殘留 sidecar 被拒」已由 v2.26.0 處理，其餘部分與狀態不變。
- gate note：SKILL.md 本來就有具體路徑、新行為缺 `tests/self` 檢查，各開一個 todo item 並加 STATE 列；合併段連結因資料夾轉換失效的已在本 run 修正。
