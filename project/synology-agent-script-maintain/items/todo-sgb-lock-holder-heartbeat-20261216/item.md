# synology-git-backend 持鎖者要有 heartbeat，下一個要求來時檢查持鎖者是否已死

來源：`done-sgb-outbox-lock-holder-drains-20261215` 完成後，使用者追加需求。使用者原話（2026-12-16）：

> 這邊還希望加上一個東西
> 就是持鎖要有 heartbeat，避免拿著然後死掉了
> 然後下一個要求來的時候檢查
> 加一個 item 記錄這個需求
> 然後用 /project-run 執行
> 如果持鎖者只是卡住沒有死掉，有沒有辦法避免重複持鎖
> 用 /simply-check 檢查這個改動
> ob-5 這個要有，再檢查一次內容
> 補成明文＋測試

## 現況（建 item 時讀 `skill/synology-git-backend/synology-git-backend.ps1`）

- NAS 鎖已有 heartbeat：每個 SSH／scp 步驟之間呼叫 `Update-RemoteLockHeartbeat`（約 1108 行），owner 檔超過 600 秒沒更新，下一個取鎖者以 `STOLE_STALE` 接手（約 1049-1054 行，檔頭註解約 428-439 行）。
- 排隊表每列有 heartbeat 欄，超過 600 秒的 wait／hold 列標成「逾時」（`git-queue-sheet.ps1` 約 478-482 行）。
- `Update-RemoteLockHeartbeat` 遇到 owner 檔 token 不符只是靜默略過，被接手的持有者之後仍會繼續做事（ob-5 要補的缺口）。

## 目標 SPEC 改寫

目標 SPEC：`project/synology-agent-script-maintain/Synology-git-backend-SPEC.md`

第 11 節「非同步發布」新增 ob-4、ob-5；ob-1..ob-3 不改，§3、§4 不改。

條文內容：

- ob-4（新增）：持鎖者每做完一個步驟就更新 heartbeat；持鎖者死掉（NAS 鎖的 owner 檔超過 600 秒沒更新）後，下一個來的登記或消化要求接手這把鎖並把 pending 的列消化完；持鎖者還活著（heartbeat 未過期）時不接手。證據：測試模擬死掉的持有者，登記一筆後該筆被消化完成；owner 檔剛更新時不接手、列維持 pending。
- ob-5（新增）：持鎖者卡住很久、鎖已被別人接手後才恢復，它在下一個會改動 NAS 的步驟之前先檢查鎖還是不是自己的；不是就立即停手，回報 LOCK_LOST，不再開始新的步驟。從檢查完成到該步驟結束這段不保證不與新持有者重疊（backend 檔頭已記載的單步限制）。證據：測試讓鎖在持有者的步驟之間被換成別人的 token，該持有者下一個會改動的步驟沒有執行、回 LOCK_LOST、NAS 主樹沒被它改。

| clause | 使用者確認原話 |
|---|---|
| ob-4 | 對，兩條照這樣寫 |
| ob-5 | 對，兩條照這樣寫 |

| # | 使用者原話 | 對應 |
|---|---|---|
| 1 | 這邊還希望加上一個東西 | 範圍外：引言，不是成品要求 |
| 2 | 就是持鎖要有 heartbeat，避免拿著然後死掉了 | ob-4 |
| 3 | 然後下一個要求來的時候檢查 | ob-4 |
| 4 | 加一個 item 記錄這個需求 | 範圍外：建立 item 的指示，已執行，不是成品要求 |
| 5 | 然後用 /project-run 執行 | 範圍外：執行指示，不是成品要求 |
| 6 | 如果持鎖者只是卡住沒有死掉，有沒有辦法避免重複持鎖 | ob-5 |
| 7 | 用 /simply-check 檢查這個改動 | 範圍外：對 agent 工作方式的指示，已執行（ob-5 第一版被判 no 後已改寫），不是成品要求 |
| 8 | ob-5 這個要有，再檢查一次內容 | ob-5 |
| 9 | 補成明文＋測試 | ob-4 |

## Reuse 決定

- 重用：既有 `Enter-RemoteLock`／`Update-RemoteLockHeartbeat`／`Exit-RemoteLock`、owner 檔 token、`tests/fixtures/offline-fixture.ps1` 與 `ssh-stub.ps1`（`Set-Lock`、once-only hook）、`SGB_QUEUE_FAKE_FILE`、`Invoke-SgbObQuietDrain`。
- 不新建資產、不新增動作；ob-4 不改行為，ob-5 在既有 heartbeat 函式上加驗證。

## Plan

- ob-4：不改 backend 行為；新測試檔 `tests/lock-holder-heartbeat.tests.ps1` 以 fixture 模擬 owner 檔超過 600 秒與剛更新兩種情況。
- ob-5：每個會改動 NAS 的步驟之前，驗證 owner 檔 token 仍是自己的；不是就回 `LOCK_LOST`（BLOCKED／FAILED 型別結果）並停手，不釋放新持有者的鎖（`Exit-RemoteLock` 既有 token 比對）。
- 文件：SPEC §11、SKILL.md／README／版本 v2.42.0／USER-PROMPT.md（逐字補入本輪使用者原話）／spec-gate baseline、版本釘住的測試。

## Branches

1. sgb-hb-spec：SPEC §11 新增 ob-4、ob-5（內容斷言先 RED）。
2. sgb-hb-lock-lost：新測試檔寫 ob-4（死掉接手、活著不接手；現況已成立）與 ob-5（步驟之間鎖被換成別人 token → 下一個改動步驟沒執行、回 LOCK_LOST）；backend 加 ob-5 的驗證。RED 為 ob-5 測試。
3. sgb-hb-docs：SKILL.md／README／版本 v2.42.0／capabilities／USER-PROMPT.md／版本釘住的測試與 spec-gate baseline 同步。

## State Tracker

- 目前步驟：目標 SPEC 改寫已逐條確認，待記錄、轉資料夾、start 標記
- Branch 表：

| # | branch | 狀態 |
|---|---|---|
| sgb-hb-spec | sgb-hb-spec | COMPLETE（exec-20261216-sgb-hb-spec）|
| sgb-hb-lock-lost | sgb-hb-lock-lost | COMPLETE（exec-20261216-sgb-hb-lock-lost）|
| sgb-hb-docs | sgb-hb-docs | COMPLETE（exec-20261216-sgb-hb-docs）|

- 下一步：final check（check-references、check-gate-ready、fresh reviewer）
- 備註：無

## Session Log

- 2026-12-16：item 建立；使用者確認 ob-4、ob-5（「對，兩條照這樣寫」）；ob-5 第一版 simply-check 判 no（說過頭），改寫後依使用者裁示納入。

Label: hb-check-spec-map
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/skills/project-run/script/check-spec-map.ps1 -ItemPath C:/Users/User/.claude/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-lock-holder-heartbeat-20261216.md
```text
GREEN: target SPEC map is complete (2 changed clauses, 9 correspondence rows)
```
exit=0
- PROJECT-RUN-MARK: start at=2026-12-16T09:45:15+08:00

Label: hb-baseline-self-tests
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/skills/execute-item/script/run-self-tests.ps1 -AssetPath C:/Users/User/.claude/skills/synology-git-backend
```text
GREEN check-remote-sync-paths-and-eol.ps1
GREEN delete-bundle-docs.ps1
GREEN docs-real-upstream-tip.ps1
GREEN fetch-upstream-ref-no-identity-config.ps1
GREEN fetch-upstream-ref-real-tip.ps1
GREEN git-queue-fail-detail-v2330.ps1
GREEN git-queue-sheet-v2320.ps1
GREEN guided-messages-docs.ps1
GREEN merge-ff-head-verified.ps1
GREEN no-stale-deployment-copy-pointer.ps1
GREEN publish-restore-local-copy.ps1
RED realign-main-tree-behavior.ps1: modified the asset directory (a self-test only reads): ~upload-guard-audit.log
GREEN reclaim-uploads-behavior.ps1
GREEN record-note-result-docs.ps1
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
GREEN synology-git-backend-reclaim-uploads-v2280.ps1
GREEN synology-git-backend-spec-gate-no-new.ps1
GREEN upload-guard-behavior.ps1
GREEN upload-guard-runner-scope.ps1
GREEN upload-guard-static.ps1
GREEN upstream-baseline-behavior.ps1
GREEN upstream-baseline-static.ps1
GREEN version-above-baseline.ps1
SELF-TESTS: run=38 green=37 red=1
SELF-TESTS-EXIT: 1
```
exit=1

Label: hb-baseline-consistency
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath C:/Users/User/.claude/agent-space-rumi/project/synology-agent-script-maintain
```text
(no output)
```
exit=0

Label: red raw output hb1
Recorded command: C:\Program Files\Git\usr\bin\cat.exe C:/ClaudeCode/run-20261216/red-hb1.log
```text
  ok   H1 section 11 exists
  FAIL H2 ob-4 holder updates heartbeat after every step
  FAIL H3 ob-4 dead holder (owner file over 600 s) is taken over by the next request
  FAIL H4 ob-4 live holder is not taken over
  FAIL H5 ob-5 checks the lock is still ours before the next mutating step
  FAIL H6 ob-5 stops and reports LOCK_LOST
  FAIL H7 ob-5 states the no-overlap guarantee does not cover check-to-step-end
FAIL: 6 check(s) failed
```
exit=0

Label: green raw output hb1
Recorded command: C:\Program Files\Git\usr\bin\cat.exe C:/ClaudeCode/run-20261216/green-hb1.log
```text
  ok   H1 section 11 exists
  ok   H2 ob-4 holder updates heartbeat after every step
  ok   H3 ob-4 dead holder (owner file over 600 s) is taken over by the next request
  ok   H4 ob-4 live holder is not taken over
  ok   H5 ob-5 checks the lock is still ours before the next mutating step
  ok   H6 ob-5 stops and reports LOCK_LOST
  ok   H7 ob-5 states the no-overlap guarantee does not cover check-to-step-end
SGB-HB-SPEC: all ok
```
exit=0

Label: red raw output hb2
Recorded command: C:\Program Files\Git\usr\bin\cat.exe C:/ClaudeCode/run-20261216/red-hb2.log
```text
  ok   A-1 live holder: the request ends at once, exit 0
  ok   A-2 live holder: the row stays pending
  ok   A-3 live holder: the lock still belongs to it
  ok   B-1 dead holder: the request exits 0
  ok   B-2 dead holder: both rows are done with a published sha
  ok   B-3 dead holder: upstream has both commits
  ok   B-4 dead holder: the taken-over lock is released at the end
  ok   C-1 a holder touches its owner file after a step
  ok   C-2 an undisturbed holder ends COMPLETED
  FAIL D-1 the holder answers FAILED LOCK_LOST with a non-zero exit exit=0 OK write: w.txt (from C:\Users\User\AppData\Local\Temp\sgb-offline-hbd-28063661\w.txt) [remote size verified] |  | File written to remote repo. To publish (commit + push), run: |   synology-git-backend.ps1 -Action publish -Message '<description>' -Paths 'w.txt' <identity params> | {"status":"COMPLETED","code":"OK","repo":"nas.test.invalid:/tmp/sgb-offline-hbd-28063661/nas","branch":null,"action":"write","requested_paths":["w.txt"],"commit":null,"published":false,"verified":false,"side_effects":["uploaded w.txt to the NAS working tree (not committed)"],"requires_user_authorization":false,"safe_next_action":"none required for this action; nothing was published, so do not report the change done. To publish a pending change run -Action publish -Paths \u003cthe changed paths\u003e, then -Action verify-published"}
  ok   D-2 no commit step ran after the lock was lost
  ok   D-3 the NAS main tree HEAD is unchanged
  ok   D-4 the new holder keeps the lock (the old holder does not release it)
FAIL: 1 check(s) failed
exit=1
```
exit=0

Label: green raw output hb2
Recorded command: C:\Program Files\Git\usr\bin\cat.exe C:/ClaudeCode/run-20261216/green-hb2.log
```text
  ok   A-1 live holder: the request ends at once, exit 0
  ok   A-2 live holder: the row stays pending
  ok   A-3 live holder: the lock still belongs to it
  ok   B-1 dead holder: the request exits 0
  ok   B-2 dead holder: both rows are done with a published sha
  ok   B-3 dead holder: upstream has both commits
  ok   B-4 dead holder: the taken-over lock is released at the end
  ok   C-1 a holder touches its owner file after a step
  ok   C-2 an undisturbed holder ends COMPLETED
  ok   D-1 the holder answers FAILED LOCK_LOST with a non-zero exit
  ok   D-2 no commit step ran after the lock was lost
  ok   D-3 the NAS main tree HEAD is unchanged
  ok   D-4 the new holder keeps the lock (the old holder does not release it)
LOCK-HOLDER-HEARTBEAT-TESTS: all ok
exit=0
```
exit=0

Label: branch2 self-tests
Recorded command: C:\Program Files\Git\usr\bin\cat.exe C:/ClaudeCode/run-20261216/st2.log
```text
GREEN check-remote-sync-paths-and-eol.ps1
GREEN delete-bundle-docs.ps1
GREEN docs-real-upstream-tip.ps1
GREEN fetch-upstream-ref-no-identity-config.ps1
GREEN fetch-upstream-ref-real-tip.ps1
GREEN git-queue-fail-detail-v2330.ps1
GREEN git-queue-sheet-v2320.ps1
GREEN guided-messages-docs.ps1
GREEN merge-ff-head-verified.ps1
GREEN no-stale-deployment-copy-pointer.ps1
GREEN publish-restore-local-copy.ps1
GREEN realign-main-tree-behavior.ps1
GREEN reclaim-uploads-behavior.ps1
GREEN record-note-result-docs.ps1
RED run-regression-pull-autostash.ps1: modified the asset directory (a self-test only reads): ~upload-guard-audit.log
GREEN synology-git-backend-bullet-2.ps1
GREEN synology-git-backend-call-convention-v2171.ps1
GREEN synology-git-backend-merge-ff-v2190.ps1
GREEN synology-git-backend-new-coauthoredby-fallback-removed.ps1
GREEN synology-git-backend-new-identity-defaults-v2160.ps1
GREEN synology-git-backend-new-invoke-publishcore-staged-fix.ps1
GREEN synology-git-backend-new-local-path-normalizer-v2132.ps1
RED synology-git-backend-new-native-publish-verify-recommend.ps1: modified the asset directory (a self-test only reads): ~publish-ignorenoise-audit.log
GREEN synology-git-backend-new-publish-staged-deletion-v2130.ps1
GREEN synology-git-backend-new-remote-root-normalizer-v2131.ps1
GREEN synology-git-backend-new-section-summary.ps1
GREEN synology-git-backend-pull-autostash-v2170.ps1
GREEN synology-git-backend-read-ref-v2200.ps1
GREEN synology-git-backend-realign-main-tree-v2270.ps1
GREEN synology-git-backend-rebase-continue-v2180.ps1
GREEN synology-git-backend-reclaim-uploads-v2280.ps1
GREEN synology-git-backend-spec-gate-no-new.ps1
GREEN upload-guard-behavior.ps1
GREEN upload-guard-runner-scope.ps1
GREEN upload-guard-static.ps1
GREEN upstream-baseline-behavior.ps1
GREEN upstream-baseline-static.ps1
GREEN version-above-baseline.ps1
SELF-TESTS: run=38 green=36 red=2
SELF-TESTS-EXIT: 1
exit=1
```
exit=0

Branch 2 note: full self-tests showed run=38 green=36 red=2; both reds ("modified the asset directory": upload-guard-audit.log / publish-ignorenoise-audit.log) are the concurrent-session runtime-log flake already filed in todo-sgb-outbox-test-residue-20261215 point 6; each passed alone (exit=0).

Label: red raw output hb3
Recorded command: C:\Program Files\Git\usr\bin\cat.exe C:/ClaudeCode/run-20261216/red-hb3.log
```text
  ok   D1 SKILL.md describes both outbox actions
  ok   D2 README.md lists both outbox actions
  ok   D3 describe capabilities list both outbox actions
  FAIL D4 SKILL.md and README.md describe the lock-holder-drains rule and v2.42.0
  FAIL D5 backend header and describe carry 2.42.0 and the rule
  FAIL D6 SKILL.md and README.md describe the lock-holder heartbeat and LOCK_LOST (ob-4, ob-5)
FAIL: 3 check(s) failed
exit=1
```
exit=0

Label: green raw output hb3
Recorded command: C:\Program Files\Git\usr\bin\cat.exe C:/ClaudeCode/run-20261216/green-hb3.log
```text
  ok   D1 SKILL.md describes both outbox actions
  ok   D2 README.md lists both outbox actions
  ok   D3 describe capabilities list both outbox actions
  ok   D4 SKILL.md and README.md describe the lock-holder-drains rule and v2.42.0
  ok   D5 backend header and describe carry 2.42.0 and the rule
  ok   D6 SKILL.md and README.md describe the lock-holder heartbeat and LOCK_LOST (ob-4, ob-5)
OUTBOX-DOCS-TESTS: all ok
exit=0
```
exit=0

Label: branch3 self-tests
Recorded command: C:\Program Files\Git\usr\bin\cat.exe C:/ClaudeCode/run-20261216/st3.log
```text
GREEN check-remote-sync-paths-and-eol.ps1
GREEN delete-bundle-docs.ps1
GREEN docs-real-upstream-tip.ps1
GREEN fetch-upstream-ref-no-identity-config.ps1
GREEN fetch-upstream-ref-real-tip.ps1
GREEN git-queue-fail-detail-v2330.ps1
GREEN git-queue-sheet-v2320.ps1
GREEN guided-messages-docs.ps1
GREEN merge-ff-head-verified.ps1
GREEN no-stale-deployment-copy-pointer.ps1
GREEN publish-restore-local-copy.ps1
GREEN realign-main-tree-behavior.ps1
GREEN reclaim-uploads-behavior.ps1
GREEN record-note-result-docs.ps1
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
GREEN synology-git-backend-reclaim-uploads-v2280.ps1
GREEN synology-git-backend-spec-gate-no-new.ps1
GREEN upload-guard-behavior.ps1
GREEN upload-guard-runner-scope.ps1
GREEN upload-guard-static.ps1
GREEN upstream-baseline-behavior.ps1
GREEN upstream-baseline-static.ps1
GREEN version-above-baseline.ps1
SELF-TESTS: run=38 green=38 red=0
SELF-TESTS-EXIT: 0
exit=0
```
exit=0
