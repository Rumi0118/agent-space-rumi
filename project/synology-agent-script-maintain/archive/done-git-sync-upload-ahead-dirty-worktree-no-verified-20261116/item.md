# git-sync-upload-ahead 在 dirty-worktree 時上傳後不輸出 verified，且之後無法補驗

## 現象

2026-11-16 execute-item-tdd-maintain 的 synocam item：`git-sync-upload-ahead -RepoName agent-framework` 在本機工作樹有未提交（僅換行字元差異）檔案時，先上傳成功（e9616ca..650d023），再回 `{"ok":false,"reason":"dirty-worktree","published_sha":...}`，不含 `"verified":true`；清掉 tree 重跑只印 `nothing to upload`，同一次發布已上傳的 commit 沒有任何方式再得到 `"verified":true`。依賴該字串的驗收（如該 item 準則 8）因此補不出來。

## 細節

- 腳本：`C:/Users/User/.claude/skills/synology-agent-script/script/synology-agent-script.ps1`，`"verified"` 只在實際上傳且本機對齊後的成功路徑輸出。
- 需要的結果：已上傳的 commit 能再輸出可記錄的 verified 結果（或在上傳前就因 dirty tree 拒絕，不先上傳）。

## 移出（2026-11-16，/auto-project-run review-1 負責範圍檢查）

- 原專案：`agent-workspace/asset-maintain/execute-item-tdd-maintain`
- 判定不在範圍的依據：本專案 `README.md` 目標與 `TARGET.md`（Division → Design → Verify 的 Authority 邊界）只涵蓋 execute-item／execute-division；本 item 要改的是 `synology-agent-script` 的 `git-sync-upload-ahead`，屬 `synology-agent-script-maintain`（其 `STATE.md` 範疇段，且已有同腳本的 dirty-worktree 相關 item）。
- 移往：`agent-space-rumi/project/synology-agent-script-maintain`
- 相關但不重複的 item：[todo-upload-ahead-dirty-worktree-from-stale-index-stat-20261113](todo-upload-ahead-dirty-worktree-from-stale-index-stat-20261113.md)（假 dirty 判定）、[todo-upload-ahead-refuses-on-others-dirty-files-needs-manual-stash-20261111](todo-upload-ahead-refuses-on-others-dirty-files-needs-manual-stash-20261111.md)（他人 dirty 時拒絕）；本 item 是「已上傳後無法再得到 verified 輸出」。

## 合併（2026-11-27，/auto-project-run review-3）

理由：同一個機制缺口：upload-ahead 遇 dirty worktree（含 stale index stat）不回 verified。以下 item 併入本項，各自要處理的內容：

- [todo-upload-ahead-dirty-worktree-from-stale-index-stat-20261113](../archive/merged-upload-ahead-dirty-worktree-from-stale-index-stat-20261113.md)：git-sync-upload-ahead 本機對齊被「只是 index stat 過期」的假 dirty 擋下，需手打 git add -u 刷新

## 本地佇列

執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116-split | `delegate/todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116-split/out/` | 已回收 |
| todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116-split-c1 | `delegate/todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116-split-c1/out/` | 取消 |
| todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116-split-c2 | `delegate/todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116-split-c2/out/` | 取消 |
| todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116-split-c3 | `delegate/todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116-split-c3/out/` | 取消 |
| todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116-split-c5 | `delegate/todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116-split-c5/out/` | 取消 |
| todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116-split-c6 | `delegate/todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116-split-c6/out/` | 取消 |
| todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116-split-c7 | `delegate/todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116-split-c7/out/` | 取消 |
| todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116-split-c8 | `delegate/todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116-split-c8/out/` | 取消 |
| todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116-split-c9 | `delegate/todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116-split-c9/out/` | 取消 |

## 執行指示

（2026-11-27，/auto-project-run review-5）

# 第 1 段：upload-ahead 遇 dirty worktree（含 stale index stat）時能正確回報 verified 或明確原因

- 目標：upload-ahead 遇 dirty worktree（含 stale index stat）時能正確回報 verified 或明確原因。
- 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。
- 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa。
- 做法：含已併入項的內容，一起修。
- 已裁決：（無）

## Contract

目標：upload-ahead 遇 dirty worktree（含 stale index stat）時能正確回報 verified 或明確原因。

做法選擇：用引導、不用封堵。現況：`Complete-UploadAlignment` 先跑 `verify-published`（已確認發布的 commit），再檢查本機 dirty，dirty 時回的結果沒有 `verified`；`Invoke-DivergedRebase` 另有一處 dirty 檢查。做法三點：（1）dirty-worktree 結果在 `verify-published` 已成功之後回傳，所以結果帶 `verified = $true` 與 `published_sha`，並以 `local_aligned = $false` 與 dirty 檔案清單說明本機沒對齊的原因，仍 exit 0，不改變「不強制覆蓋本機未提交內容」；（2）兩處 `git status --porcelain` 之前先跑 `git update-index -q --refresh`，stat 過期造成的假 dirty 不再擋下，不需手打 `git add -u`；（3）升版並同步 SKILL.md、README.md。不改 synology-git-backend，不新增拒絕條件。

產出：`script/synology-agent-script.ps1` 的修改與升版（v1.10.0 之後）；`SKILL.md` 與 `README.md` 的同步；因升版而必須跟著改的三支舊自測版本釘選（`tests/self/executions-audit.ps1`、`tests/self/upload-ahead-binary-safe.ps1`、`tests/self/wrapper-failure-record-docs.ps1`，只放寬版本比對，不減檢查）；新自測 `tests/self/upload-ahead-dirty-verified.ps1`；`tests/git-sync-upload-ahead.tests.ps1` 的 dirty 情境補斷言與一個 stale stat 情境；本 item 的 record 區塊。

驗收標準：

1. 新自測 `tests/self/upload-ahead-dirty-verified.ps1`（純 ASCII）exit 0（記為 `green-dirty-self`）。它斷言：（a）`Complete-UploadAlignment` 內 dirty-worktree 的失敗結果含 `verified = $true`；（b）`Complete-UploadAlignment` 與 `Invoke-DivergedRebase` 內，`update-index` 與 `--refresh` 出現在各自的 `status --porcelain` 之前；（c）wrapper 檔頭、describe、SKILL.md frontmatter 三處版本相同且大於 v1.10.0；（d）SKILL.md 與 README.md 都寫到 dirty-worktree 結果帶 verified 與 `update-index` 刷新。
2. 改動前先以 `record-command` 記該自測的 RED（label `red-dirty-self`，exit 非 0），改動後記 GREEN（`green-dirty-self`），RED 紀錄時間早於 GREEN。
3. live 測試 `tests/git-sync-upload-ahead.tests.ps1 -Only dirty-worktree-aborts` 補斷言：輸出含 `"verified":true`、`published_sha`，且 HEAD 與未提交編輯維持原樣。改動前記 RED（`red-dirty-live`，exit 非 0），改動後記 GREEN（`green-dirty-live`，exit 0）。
4. live 測試新增 stale stat 情境（`-Only stale-stat-not-dirty`）：clone 領先一個 commit，另有一個已追蹤檔案內容不變但 mtime 被改；執行後輸出不含 dirty-worktree、含 `"verified":true`，本機對齊完成。這是回歸防護，不要求先 RED；以 `record-command` 記為 `green-stale-live`，exit 0。
5. 既有 live 測試 `tests/git-sync-upload-ahead.tests.ps1`（`-Only all`）exit 0（記為 `green-upload-ahead-all`）。
6. 該 skill 的 `tests/self` 全跑（`run-self-tests`）並以 `record-command` 記為 `skill-tests-self`；判定看 item 內 label `skill-tests-self` 的 record 區塊：區塊中每個 FAIL 的測試名稱，都必須也出現在 item 內 label `baseline-self` 的 record 區塊（改動前以同一指令記下的全跑輸出）；有任何 FAIL 名稱不在 `baseline-self` 區塊內即為 no，全部都在（或沒有 FAIL）即為 yes。
7. 改動範圍：本次 commit 只含上列產出的路徑、本 item 資料夾、STATE.md 該列、已併入的 archive 檔 `archive/merged-upload-ahead-dirty-worktree-from-stale-index-stat-20261113.md`，另允許：project-run 步驟 0 產生的本 item `delegate/` 交接產物，以及為範圍外缺口新開的 gap item 檔與其 STATE.md 列；逐路徑比對。
8. 純 ASCII：本次新增或修改的 `script/`、`tests/` 的 `.ps1` 以 `LC_ALL=C grep -nP '[^\x00-\x7F]' <檔>` 逐檔檢查，無輸出且 exit 1（記為 `ascii`）。
9. 關聯檢查：`check-references.ps1` 對本次改動路徑 exit 0（以 `record-command` 記入，輸出含 `CHECK-REFERENCES: exit=0`）。
10. 發布：只由 wrapper 發布；`publish-out` 區塊貼上 wrapper 最後一行 JSON，含 `"verified":true`。
11. 先寫 Contract 再做：Contract 單獨 commit 在任何 RED／GREEN 紀錄與產出修改之前（該次 commit 不含 `script/`、`tests/`、SKILL.md、README.md 的修改）。
12. 結案前 /gate-qa：每輪以 `record-gate-round` 記進本 item，最後一輪所有題目答 yes。
13. 核心運作文件：結果與本專案 `TARGET.md`、`STATE.md`「## 範疇」、`USER-PROMPT.md`、`Synology-git-backend-SPEC.md` 不衝突，由 /gate-qa 的 qa-16、qa-19 逐題答 yes；本 item 舊描述（含「回收前不要自行製作」舊字句與「已上傳的 commit 能再輸出 verified 或上傳前就拒絕」的舊寫法）與這些文件衝突處以這些文件為準。synology-git-backend 沒有改動，故不跑 /sgb-spec-gate；若改到它就依規則同步 SPEC 並跑。
14. 本地佇列段：佇列表沒有任何一列寫「待回收」，State Tracker 反映 8 個 task 已取消。

使用者原話對應表：

| # | 原句（逐字） | 對應 |
|---|---|---|
| 1 | 目標：upload-ahead 遇 dirty worktree（含 stale index stat）時能正確回報 verified 或明確原因。 | 標準 1 至 5 |
| 2 | 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。 | 標準 1(d)、13 |
| 3 | 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa。 | 標準 2、3、6、7、8、9、10、11、12、13 |
| 4 | 做法：含已併入項的內容，一起修。 | 標準 1(b)、4（併入項：stale index stat 假 dirty）、7、14 |

## State Tracker

- 目前步驟：gate-qa 第 1 輪 FAIL（15.6 label 取捨、15.10 尚未 publish、15.12/15.13 本身要看回合紀錄）；已以 label `skill-tests-self` 重跑自測（最新一個 `skill-tests-self` 區塊取代先前含舊失敗者，red=6 全在 baseline-self），下一步 publish、記 `publish-out`、跑第 2 輪。
- 下一步：check-gate-ready exit 0 → /gate-qa → archive_item → publish。
- 本地佇列：已回收 1、取消 8（撤下，由 /project-run 自己做）、BLOCKED 0。
- baseline：自測 baseline-self run=19，red=6 為本次之前就存在的紅燈（不在本 Contract 範圍），記錄於 baseline-self 區塊；本 run 的 SELF-TESTS 結果以 skill-tests-self2 區塊為準（red 0 新增）。`ascii` 區塊第一個（exit=0 lines=3100）是 `\x` 正則被 powershell 轉壞的錯誤紀錄，已由後一個正確區塊（`[^[:ascii:]]`，exit=1 lines=1）取代。

| branch | 狀態 | 備註 |
|---|---|---|
| exec-20261129-upload-ahead-dirty-verified | COMPLETE | items=8：b1（wrapper v1.11.0＋自測＋SKILL/README＋三支舊自測版本釘選放寬）與 7 個文件稽核項（sas、asset-set、execute-division、execute-item、simply-check、gate、project-run） |

## Session Log

- 2026-11-29 collect todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116-split 已回收 secs=2144 model=ollama/gemma4:12b J=693

Label: contract-ready

Label: contract-ready

Label: contract-ready
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-framework/skills/project-run/script/check-contract-ready.ps1 -ItemPath C:/Users/User/.claude/agent-space-rumi/project/synology-agent-script-maintain/items/todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116/item.md
```text
GREEN: Contract is ready (14 acceptance criteria, 4 correspondence rows)
```
exit=0
- PROJECT-RUN-MARK: start at=2026-11-29T08:26:13+08:00

Label: baseline-self
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-framework/skills/execute-item/script/run-self-tests.ps1 -AssetPath C:/Users/User/.claude/agent-space-rumi/skill/synology-agent-script
```text
GREEN archive-move-cwd-guard.ps1
GREEN archive-move-dest-config.ps1
GREEN executions-audit.ps1
GREEN get-config-backfills-missing-fields.ps1
RED local-readme-matches-remote-noop-confirmed.ps1: reads outside the repo ('C:\ClaudeCode\tmp\item51-merge-draft\remote-check'); a self-test only reads files committed inside the repo
RED nas-leg-msys-warning.ps1: reads outside the repo ('C:/Program'); a self-test only reads files committed inside the repo
GREEN nas-unreachable-classification.ps1
RED ps1-ascii-and-portability.ps1: reads outside the repo ('C:\\\\Users\\\\[A-Za-z0-9_'); a self-test only reads files committed inside the repo
GREEN readme-describe-manifest-actions.ps1
GREEN readme-shared-config-backend-transport.ps1
GREEN readme-skills-actions-and-delete-archive.ps1
GREEN script-version-v1-3-8.ps1
RED skill-md-seven-classifications.ps1: reads outside the repo ('C:\\\\Users\\\\[A-Za-z0-9_'); a self-test only reads files committed inside the repo
RED synology-git-backend-invariants-reverified.ps1: reads outside the repo ('C:\Users\Synology\.claude\skills\synology-git-backend'); a self-test only reads files committed inside the repo
GREEN upload-ahead-binary-safe.ps1
RED upload-ahead-publish-chain.ps1: exit code 1: FAIL: describe actions differ from the v1.3.9 list: [describe,skills-drift,skills-sync-folder,skills-add,skills-delete,skills-init,skills-show-config,memory-rea
GREEN upload-base-real-tip.ps1
GREEN upload-guard-wrapper-base-commit.ps1
GREEN wrapper-failure-record-docs.ps1
SELF-TESTS: run=19 green=13 red=6
SELF-TESTS-EXIT: 1
```
exit=1

Label: red-dirty-self
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-space-rumi/skill/synology-agent-script/tests/self/upload-ahead-dirty-verified.ps1
```text
FAIL: dirty-worktree result does not carry verified = $true
FAIL: dirty-worktree result does not carry local_aligned = $false
FAIL: Complete-UploadAlignment does not run git update-index --refresh
FAIL: Invoke-DivergedRebase does not run git update-index --refresh
FAIL: wrapper header version is not newer than v1.10.0: # synology-agent-script.ps1  v1.10.0
FAIL: describe version is not newer than v1.10.0: 'v1.10.0'
FAIL: SKILL.md frontmatter version is not newer than v1.10.0: 'v1.10.0'
FAIL: SKILL.md has no line tying dirty-worktree to verified
FAIL: README.md has no line tying dirty-worktree to verified
```
exit=1

Label: red-dirty-live
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-space-rumi/skill/synology-agent-script/tests/git-sync-upload-ahead.tests.ps1 -Only dirty-worktree-aborts
```text
--- dirty-worktree-aborts ---
{"ok":false,"repo_name":"fixture-repo","branch":"master","reason":"dirty-worktree","published_sha":"d557500fd88838e73345f96d2670fa92f3a7a6a6","message":"git-sync-upload-ahead: upload to NAS succeeded, but local working tree is dirty -- stopping before local alignment, no checkout -B performed. Dirty files:  M keep.txt","dirty_files":[" M keep.txt"],"upstream_tip":"d557500fd88838e73345f96d2670fa92f3a7a6a6"}
[FAIL] 2 issue(s) ($Only=dirty-worktree-aborts):
  - dirty-worktree result must carry verified:true (the upload was verified before the local check) -- actual: {"ok":false,"repo_name":"fixture-repo","branch":"master","reason":"dirty-worktree","published_sha":"d557500fd88838e73345f96d2670fa92f3a7a6a6","message":"git-sync-upload-ahead: upload to NAS succeeded, but local working tree is dirty -- stopping before local alignment, no checkout -B performed. Dirty files:  M keep.txt","dirty_files":[" M keep.txt"],"upstream_tip":"d557500fd88838e73345f96d2670fa92f3a7a6a6"}
  - dirty-worktree result must say local_aligned:false -- actual: {"ok":false,"repo_name":"fixture-repo","branch":"master","reason":"dirty-worktree","published_sha":"d557500fd88838e73345f96d2670fa92f3a7a6a6","message":"git-sync-upload-ahead: upload to NAS succeeded, but local working tree is dirty -- stopping before local alignment, no checkout -B performed. Dirty files:  M keep.txt","dirty_files":[" M keep.txt"],"upstream_tip":"d557500fd88838e73345f96d2670fa92f3a7a6a6"}
```
exit=1

Label: green-dirty-self
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-space-rumi/skill/synology-agent-script/tests/self/upload-ahead-dirty-verified.ps1
```text
PASS: upload-ahead dirty-worktree result is verified, index refreshed before status, docs and versions in step
```
exit=0

Label: green-dirty-live
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-space-rumi/skill/synology-agent-script/tests/git-sync-upload-ahead.tests.ps1 -Only dirty-worktree-aborts
```text
--- dirty-worktree-aborts ---
{"ok":false,"repo_name":"fixture-repo","branch":"master","reason":"dirty-worktree","published_sha":"56e44b600c2074da64569b297cd4da3fcd1ce0fc","message":"git-sync-upload-ahead: upload to NAS succeeded and is verified on upstream (56e44b600c2074da64569b297cd4da3fcd1ce0fc); local working tree is dirty -- stopping before local alignment, no checkout -B performed. Dirty files:  M keep.txt","verified":true,"local_aligned":false,"upstream_tip":"56e44b600c2074da64569b297cd4da3fcd1ce0fc","dirty_files":[" M keep.txt"]}
[PASS] git-sync-upload-ahead ($Only=dirty-worktree-aborts)
```
exit=0

Label: green-stale-live
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-space-rumi/skill/synology-agent-script/tests/git-sync-upload-ahead.tests.ps1 -Only stale-stat-not-dirty
```text
--- stale-stat-not-dirty ---
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["keep.txt"],"deleted":[],"head_sha":"7d1b37fc3f1f9e9bfab62de6ddb9230a528d22d2","published_sha":"7d1b37fc3f1f9e9bfab62de6ddb9230a528d22d2","upstream_tip":"7d1b37fc3f1f9e9bfab62de6ddb9230a528d22d2","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published 7d1b37fc3f1f9e9bfab62de6ddb9230a528d22d2 verified on upstream; local aligned onto origin/master (7d1b37fc3f1f9e9bfab62de6ddb9230a528d22d2)"}
[PASS] git-sync-upload-ahead ($Only=stale-stat-not-dirty)
```
exit=0

Label: green-upload-ahead-all
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-space-rumi/skill/synology-agent-script/tests/git-sync-upload-ahead.tests.ps1 -Only all
```text
--- git-show-lf-normalization ---
warning: in the working copy of 'gone.txt', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of 'keep.txt', LF will be replaced by CRLF the next time Git touches it
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["caf.txt"],"deleted":[],"head_sha":"2abe9d5a68a3954d5cfb59dd7bfbe29bf5c3ae43","published_sha":"2abe9d5a68a3954d5cfb59dd7bfbe29bf5c3ae43","upstream_tip":"2abe9d5a68a3954d5cfb59dd7bfbe29bf5c3ae43","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published 2abe9d5a68a3954d5cfb59dd7bfbe29bf5c3ae43 verified on upstream; local aligned onto origin/master (2abe9d5a68a3954d5cfb59dd7bfbe29bf5c3ae43)"}
--- trailing-blank-lines-preserved ---
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["blank.txt","crlf-blank.txt"],"deleted":[],"head_sha":"2c9d43fdb1126699a713f227d12b45efcd446762","published_sha":"2c9d43fdb1126699a713f227d12b45efcd446762","upstream_tip":"2c9d43fdb1126699a713f227d12b45efcd446762","verified":true,"message":"git-sync-upload-ahead: uploaded 2 file(s), deleted 0 file(s) for fixture-repo (master); published 2c9d43fdb1126699a713f227d12b45efcd446762 verified on upstream; local aligned onto origin/master (2c9d43fdb1126699a713f227d12b45efcd446762)"}
--- binary-png-roundtrip-exact ---
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["sample.png"],"deleted":[],"head_sha":"4711935b22961b9fb0f33a99a9ebf53f18ca5c2c","published_sha":"4711935b22961b9fb0f33a99a9ebf53f18ca5c2c","upstream_tip":"4711935b22961b9fb0f33a99a9ebf53f18ca5c2c","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published 4711935b22961b9fb0f33a99a9ebf53f18ca5c2c verified on upstream; local aligned onto origin/master (4711935b22961b9fb0f33a99a9ebf53f18ca5c2c)"}
--- binary-exe-roundtrip-exact ---
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["sample.exe"],"deleted":[],"head_sha":"c9a66522012a5b903987b13cd93391420fa49a21","published_sha":"c9a66522012a5b903987b13cd93391420fa49a21","upstream_tip":"c9a66522012a5b903987b13cd93391420fa49a21","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published c9a66522012a5b903987b13cd93391420fa49a21 verified on upstream; local aligned onto origin/master (c9a66522012a5b903987b13cd93391420fa49a21)"}
--- filemap-and-delete-dispatch ---
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["keep.txt","new.txt"],"deleted":["gone.txt"],"head_sha":"0d587663824da92678efad33a45fc3129e17a4f5","published_sha":"0d587663824da92678efad33a45fc3129e17a4f5","upstream_tip":"0d587663824da92678efad33a45fc3129e17a4f5","verified":true,"message":"git-sync-upload-ahead: uploaded 2 file(s), deleted 1 file(s) for fixture-repo (master); published 0d587663824da92678efad33a45fc3129e17a4f5 verified on upstream; local aligned onto origin/master (0d587663824da92678efad33a45fc3129e17a4f5)"}
--- force-forwarded ---
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["keep.txt"],"deleted":[],"head_sha":"616a85917855116c8f8e31cf181caaf128b4b2d0","published_sha":"616a85917855116c8f8e31cf181caaf128b4b2d0","upstream_tip":"616a85917855116c8f8e31cf181caaf128b4b2d0","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published 616a85917855116c8f8e31cf181caaf128b4b2d0 verified on upstream; local aligned onto origin/master (616a85917855116c8f8e31cf181caaf128b4b2d0)"}
--- tempworktree-forwarded ---
--- base-commit-forwarded ---
--- diverged-refused ---
git-sync-upload-ahead: fixture-repo (master) has diverged and rebasing the local commits onto origin/master conflicted;
 the rebase was aborted and the local branch is unchanged. Nothing was uploaded. Merge origin/master into the local bra
nch yourself (git merge origin/master), resolve it, then retry.
At C:\Users\User\.claude\agent-space-rumi\skill\synology-agent-script\script\synology-agent-script.ps1:279 char:5
+     throw $Message
+     ~~~~~~~~~~~~~~
    + CategoryInfo          : OperationStopped: (git-sync-upload...it, then retry.:String) [], RuntimeException
    + FullyQualifiedErrorId : git-sync-upload-ahead: fixture-repo (master) has diverged and rebasing the local commits
    onto origin/master conflicted; the rebase was aborted and the local branch is unchanged. Nothing was uploaded. Me
  rge origin/master into the local branch yourself (git merge origin/master), resolve it, then retry.

git-sync-upload-ahead: fixture-repo (master) has diverged -- origin/master is not an ancestor of HEAD, and the local wo
rking tree is dirty ( M gone.txt), so the local commits cannot be rebased onto origin/master. Nothing was uploaded. Cle
an the working tree, or merge origin/master into the local branch first (git merge), then retry.
At C:\Users\User\.claude\agent-space-rumi\skill\synology-agent-script\script\synology-agent-script.ps1:279 char:5
+     throw $Message
+     ~~~~~~~~~~~~~~
    + CategoryInfo          : OperationStopped: (git-sync-upload...e), then retry.:String) [], RuntimeException
    + FullyQualifiedErrorId : git-sync-upload-ahead: fixture-repo (master) has diverged -- origin/master is not an anc
   estor of HEAD, and the local working tree is dirty ( M gone.txt), so the local commits cannot be rebased onto orig
  in/master. Nothing was uploaded. Clean the working tree, or merge origin/master into the local branch first (git m
 erge), then retry.

--- main-tree-lags-upstream-refused ---
git-sync-upload-ahead: MAIN TREE LAGS UPSTREAM -- origin/master (bac7b5541e354962299af09120d85571e307a689) is not the r
eal upstream tip cccccccccccccccccccccccccccccccccccccccc. Run merge-ff -BranchName origin/master, then git fetch origi
n and retry; nothing was uploaded.
At C:\Users\User\.claude\agent-space-rumi\skill\synology-agent-script\script\synology-agent-script.ps1:279 char:5
+     throw $Message
+     ~~~~~~~~~~~~~~
    + CategoryInfo          : OperationStopped: (git-sync-upload...g was uploaded.:String) [], RuntimeException
    + FullyQualifiedErrorId : git-sync-upload-ahead: MAIN TREE LAGS UPSTREAM -- origin/master (bac7b5541e354962299af09
   120d85571e307a689) is not the real upstream tip cccccccccccccccccccccccccccccccccccccccc. Run merge-ff -BranchName
   origin/master, then git fetch origin and retry; nothing was uploaded.

--- fetch-failed-refused ---
git-sync-upload-ahead: git fetch origin master failed (exit 128) -- cannot trust the local origin/master ref, so nothin
g was uploaded. Fix connectivity and retry.
At C:\Users\User\.claude\agent-space-rumi\skill\synology-agent-script\script\synology-agent-script.ps1:1018 char:13
+             throw "git-sync-upload-ahead: git fetch origin $Branch fa ...
+             ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : OperationStopped: (git-sync-upload...vity and retry.:String) [], RuntimeException
    + FullyQualifiedErrorId : git-sync-upload-ahead: git fetch origin master failed (exit 128) -- cannot trust the loc
   al origin/master ref, so nothing was uploaded. Fix connectivity and retry.

--- local-align-after-success ---
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["keep.txt"],"deleted":[],"head_sha":"37a2354ff37f58dae1ed96df8eeebbca9ec6d861","published_sha":"37a2354ff37f58dae1ed96df8eeebbca9ec6d861","upstream_tip":"37a2354ff37f58dae1ed96df8eeebbca9ec6d861","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published 37a2354ff37f58dae1ed96df8eeebbca9ec6d861 verified on upstream; local aligned onto origin/master (37a2354ff37f58dae1ed96df8eeebbca9ec6d861)"}
--- dirty-worktree-aborts ---
{"ok":false,"repo_name":"fixture-repo","branch":"master","reason":"dirty-worktree","published_sha":"9c1d8b6511633f665a84c813db666ca43ce8815a","message":"git-sync-upload-ahead: upload to NAS succeeded and is verified on upstream (9c1d8b6511633f665a84c813db666ca43ce8815a); local working tree is dirty -- stopping before local alignment, no checkout -B performed. Dirty files:  M keep.txt","verified":true,"local_aligned":false,"upstream_tip":"9c1d8b6511633f665a84c813db666ca43ce8815a","dirty_files":[" M keep.txt"]}
--- stale-stat-not-dirty ---
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["keep.txt"],"deleted":[],"head_sha":"11ce79110a5af8d4087222c0150a829892c070d6","published_sha":"11ce79110a5af8d4087222c0150a829892c070d6","upstream_tip":"11ce79110a5af8d4087222c0150a829892c070d6","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published 11ce79110a5af8d4087222c0150a829892c070d6 verified on upstream; local aligned onto origin/master (11ce79110a5af8d4087222c0150a829892c070d6)"}
--- lagging-main-tree-merge-ff ---
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["keep.txt"],"deleted":[],"head_sha":"3816cdb39d29f293d144ca9018f281843ec5e74c","published_sha":"3816cdb39d29f293d144ca9018f281843ec5e74c","upstream_tip":"3816cdb39d29f293d144ca9018f281843ec5e74c","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published 3816cdb39d29f293d144ca9018f281843ec5e74c verified on upstream; local aligned onto origin/master (3816cdb39d29f293d144ca9018f281843ec5e74c)"}
--- diverged-rebase-publish ---
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["keep.txt"],"deleted":[],"head_sha":"4ab306e9c87ee9d6ccb354a670648e93c5dc10f7","published_sha":"4ab306e9c87ee9d6ccb354a670648e93c5dc10f7","upstream_tip":"4ab306e9c87ee9d6ccb354a670648e93c5dc10f7","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published 4ab306e9c87ee9d6ccb354a670648e93c5dc10f7 verified on upstream; local aligned onto origin/master (4ab306e9c87ee9d6ccb354a670648e93c5dc10f7)"}
--- align-to-published-tip ---
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["keep.txt"],"deleted":[],"head_sha":"a0bd345ec1b06eee28c51899787af5fe50f7d782","published_sha":"a0bd345ec1b06eee28c51899787af5fe50f7d782","upstream_tip":"a0bd345ec1b06eee28c51899787af5fe50f7d782","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published a0bd345ec1b06eee28c51899787af5fe50f7d782 verified on upstream; local aligned onto origin/master (a0bd345ec1b06eee28c51899787af5fe50f7d782)"}
--- unpublished-local-commit-kept ---
{"ok":false,"repo_name":"fixture-repo","branch":"master","reason":"unpublished-local-commits","published_sha":"7650dd91a263abceddad8d4f8041c3ee0ee75c03","message":"git-sync-upload-ahead: upload to NAS succeeded, but the local clone holds 1 commit(s) that were not part of this upload and are not on origin/master: 0ef3dfc49a93153a7995ed507f9a41768f10b059. Aligning would drop them -- local clone left untouched, no checkout -B performed.","unpublished_commits":["0ef3dfc49a93153a7995ed507f9a41768f10b059"],"upstream_tip":"7650dd91a263abceddad8d4f8041c3ee0ee75c03"}
--- merge-ff-refused-stops ---
git-sync-upload-ahead: main-tree-not-fast-forwarded -- MAIN TREE LAGS UPSTREAM (d03628d5862aeda2f45123531ef6abfe1bdbbbe
6 is behind the real upstream tip 2debaaaa05ade88090cce917d1dfe44350e63439) and the backend refused merge-ff -BranchNam
e origin/master, so the NAS main tree could not be caught up. Resolve what the refusal names (for example another sessi
on's uncommitted tracked files on the NAS main tree), then retry. Refusal: synology-git-backend failed (exit 1): stub m
erge-ff: refused, the main tree has uncommitted tracked changes (peer files) Nothing was uploaded; the local clone is u
nchanged.
At C:\Users\User\.claude\agent-space-rumi\skill\synology-agent-script\script\synology-agent-script.ps1:279 char:5
+     throw $Message
+     ~~~~~~~~~~~~~~
    + CategoryInfo          : OperationStopped: (git-sync-upload...e is unchanged.:String) [], RuntimeException
    + FullyQualifiedErrorId : git-sync-upload-ahead: main-tree-not-fast-forwarded -- MAIN TREE LAGS UPSTREAM (d03628d5
   862aeda2f45123531ef6abfe1bdbbbe6 is behind the real upstream tip 2debaaaa05ade88090cce917d1dfe44350e63439) and the
   backend refused merge-ff -BranchName origin/master, so the NAS main tree could not be caught up. Resolve what the
  refusal names (for example another session's uncommitted tracked files on the NAS main tree), then retry. Refusal
: synology-git-backend failed (exit 1): stub merge-ff: refused, the main tree has uncommitted tracked changes (pee    r
 files) Nothing was uploaded; the local clone is unchanged.

{"ok":false,"repo_name":"fixture-repo","branch":"master","reason":"main-tree-not-fast-forwarded","published_sha":"73284a823d24d8b0884e6a66afb6eabad14e0d27","message":"git-sync-upload-ahead: upload to NAS succeeded, but main-tree-not-fast-forwarded -- MAIN TREE LAGS UPSTREAM (5f6305089a8b4419e09e9c4ebb328395528cae91 is behind the real upstream tip 73284a823d24d8b0884e6a66afb6eabad14e0d27) and the backend refused merge-ff -BranchName origin/master, so the NAS main tree could not be caught up. Resolve what the refusal names (for example another session\u0027s uncommitted tracked files on the NAS main tree), then retry. Refusal: synology-git-backend failed (exit 1): stub merge-ff: refused, the main tree has uncommitted tracked changes (peer files) -- local clone left untouched, no checkout -B performed."}
--- failure-records-in-queue-sheet ---
--- end-to-end-disposable-repo-lf-roundtrip (live SSH, disposable NAS repo) ---
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
warning: You appear to have cloned an empty repository.
warning: in the working copy of 'ahead.txt', LF will be replaced by CRLF the next time Git touches it
From /tmp/gsua-e2e-1795912383/origin
 * branch            master     -> FETCH_HEAD
To /tmp/gsua-e2e-1795912383/origin.git
   a99469a..39db5a9  master -> master
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["ahead.txt"],"deleted":[],"head_sha":"39db5a92b1c4473141a9164f1df4366ef220bf11","published_sha":"39db5a92b1c4473141a9164f1df4366ef220bf11","upstream_tip":"39db5a92b1c4473141a9164f1df4366ef220bf11","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published 39db5a92b1c4473141a9164f1df4366ef220bf11 verified on upstream; local aligned onto origin/master (39db5a92b1c4473141a9164f1df4366ef220bf11)"}
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
  hex dump of committed ahead.txt on NAS:  6c 69 6e 65 20 6f 6e 65 0a 6c 69 6e 65 20 74 77  6f 20 43 4a 4b 20 e6 b8 ac e8 a9 a6 0a
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
--- e2e-modify-tracked-file (live SSH, disposable NAS repo) ---
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
warning: You appear to have cloned an empty repository.
From /tmp/gsua-e2e-mod-1795912406/origin
 * branch            master     -> FETCH_HEAD
To /tmp/gsua-e2e-mod-1795912406/origin.git
   fa65d53..e66088e  master -> master
WARN: git queue sheet unavailable (synoagentcli exit 1: {"success":false,"error":{"code":"COMMAND_FAILED","message":"[OfficeSpreadsheet] data request failed: PUT https://sheetapi.synology.inc/spreadsheets/16hxfbz5j4kWqgimnzrCbcQAGCzTOn); publishing with the NAS lock only. SHEET_DOWN
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["seed.txt"],"deleted":[],"head_sha":"e66088ea3489c8c75e26ae8128df97ca29736bf1","published_sha":"e66088ea3489c8c75e26ae8128df97ca29736bf1","upstream_tip":"e66088ea3489c8c75e26ae8128df97ca29736bf1","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published e66088ea3489c8c75e26ae8128df97ca29736bf1 verified on upstream; local aligned onto origin/master (e66088ea3489c8c75e26ae8128df97ca29736bf1)"}
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
--- e2e-tempworktree-lag-heal (live SSH, disposable NAS repo) ---
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
warning: You appear to have cloned an empty repository.
WARN: git queue sheet unavailable (synoagentcli exit 1: {"success":false,"error":{"code":"COMMAND_FAILED","message":"[OfficeSpreadsheet] data request failed: GET https://sheetapi.synology.inc/spreadsheets/16hxfbz5j4kWqgimnzrCbcQAGCzTOn); publishing with the NAS lock only. SHEET_DOWN
To /tmp/gsua-e2e-lag-1795912438/origin.git
   16be206..62fcf2b  HEAD -> master
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["seed.txt"],"deleted":[],"head_sha":"62fcf2b5f6562952a7f32a650a4a980ea58e97e4","published_sha":"62fcf2b5f6562952a7f32a650a4a980ea58e97e4","upstream_tip":"62fcf2b5f6562952a7f32a650a4a980ea58e97e4","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published 62fcf2b5f6562952a7f32a650a4a980ea58e97e4 verified on upstream; local aligned onto origin/master (62fcf2b5f6562952a7f32a650a4a980ea58e97e4)"}
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
[PASS] git-sync-upload-ahead ($Only=all)
```
exit=0

Label: skill-tests-self
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-framework/skills/execute-item/script/run-self-tests.ps1 -AssetPath C:/Users/User/.claude/agent-space-rumi/skill/synology-agent-script
```text
GREEN archive-move-cwd-guard.ps1
GREEN archive-move-dest-config.ps1
RED executions-audit.ps1: exit code 1: [FAIL] 2 issue(s):
GREEN get-config-backfills-missing-fields.ps1
RED local-readme-matches-remote-noop-confirmed.ps1: reads outside the repo ('C:\ClaudeCode\tmp\item51-merge-draft\remote-check'); a self-test only reads files committed inside the repo
RED nas-leg-msys-warning.ps1: reads outside the repo ('C:/Program'); a self-test only reads files committed inside the repo
GREEN nas-unreachable-classification.ps1
RED ps1-ascii-and-portability.ps1: reads outside the repo ('C:\\\\Users\\\\[A-Za-z0-9_'); a self-test only reads files committed inside the repo
GREEN readme-describe-manifest-actions.ps1
GREEN readme-shared-config-backend-transport.ps1
GREEN readme-skills-actions-and-delete-archive.ps1
GREEN script-version-v1-3-8.ps1
RED skill-md-seven-classifications.ps1: reads outside the repo ('C:\\\\Users\\\\[A-Za-z0-9_'); a self-test only reads files committed inside the repo
RED synology-git-backend-invariants-reverified.ps1: reads outside the repo ('C:\Users\Synology\.claude\skills\synology-git-backend'); a self-test only reads files committed inside the repo
RED upload-ahead-binary-safe.ps1: exit code 1: FAIL: wrapper header is not v1.7.1 or later
GREEN upload-ahead-dirty-verified.ps1
RED upload-ahead-publish-chain.ps1: exit code 1: FAIL: describe actions differ from the v1.3.9 list: [describe,skills-drift,skills-sync-folder,skills-add,skills-delete,skills-init,skills-show-config,memory-rea
GREEN upload-base-real-tip.ps1
GREEN upload-guard-wrapper-base-commit.ps1
RED wrapper-failure-record-docs.ps1: exit code 1: FAIL: SKILL.md frontmatter version is not v1.10.0
SELF-TESTS: run=20 green=11 red=9
SELF-TESTS-EXIT: 1
```
exit=1

Label: skill-tests-self2
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-framework/skills/execute-item/script/run-self-tests.ps1 -AssetPath C:/Users/User/.claude/agent-space-rumi/skill/synology-agent-script
```text
GREEN archive-move-cwd-guard.ps1
GREEN archive-move-dest-config.ps1
GREEN executions-audit.ps1
GREEN get-config-backfills-missing-fields.ps1
RED local-readme-matches-remote-noop-confirmed.ps1: reads outside the repo ('C:\ClaudeCode\tmp\item51-merge-draft\remote-check'); a self-test only reads files committed inside the repo
RED nas-leg-msys-warning.ps1: reads outside the repo ('C:/Program'); a self-test only reads files committed inside the repo
GREEN nas-unreachable-classification.ps1
RED ps1-ascii-and-portability.ps1: reads outside the repo ('C:\\\\Users\\\\[A-Za-z0-9_'); a self-test only reads files committed inside the repo
GREEN readme-describe-manifest-actions.ps1
GREEN readme-shared-config-backend-transport.ps1
GREEN readme-skills-actions-and-delete-archive.ps1
GREEN script-version-v1-3-8.ps1
RED skill-md-seven-classifications.ps1: reads outside the repo ('C:\\\\Users\\\\[A-Za-z0-9_'); a self-test only reads files committed inside the repo
RED synology-git-backend-invariants-reverified.ps1: reads outside the repo ('C:\Users\Synology\.claude\skills\synology-git-backend'); a self-test only reads files committed inside the repo
GREEN upload-ahead-binary-safe.ps1
GREEN upload-ahead-dirty-verified.ps1
RED upload-ahead-publish-chain.ps1: exit code 1: FAIL: describe actions differ from the v1.3.9 list: [describe,skills-drift,skills-sync-folder,skills-add,skills-delete,skills-init,skills-show-config,memory-rea
GREEN upload-base-real-tip.ps1
GREEN upload-guard-wrapper-base-commit.ps1
GREEN wrapper-failure-record-docs.ps1
SELF-TESTS: run=20 green=14 red=6
SELF-TESTS-EXIT: 1
```
exit=1

Label: ascii
Recorded command: C:/Program Files/Git/usr/bin/grep.exe -nP [^\x00-\x7F] script/synology-agent-script.ps1 tests/self/upload-ahead-dirty-verified.ps1 tests/git-sync-upload-ahead.tests.ps1 tests/self/executions-audit.ps1 tests/self/upload-ahead-binary-safe.ps1 tests/self/wrapper-failure-record-docs.ps1
```text
script/synology-agent-script.ps1:1:# synology-agent-script.ps1  v1.11.0
script/synology-agent-script.ps1:2:# v1.11.0 (dirty-worktree result): the dirty-worktree result of git-sync-upload-ahead comes after verify-published, so it carries verified=true, published_sha and local_aligned=false; git update-index -q --refresh runs before both status --porcelain checks so a stale index stat is not reported as dirty.
script/synology-agent-script.ps1:3:# v1.8.0 (failures in the queue sheet): git-sync-upload-ahead records the failures the backend leaves no row for (pre-checks before the backend
script/synology-agent-script.ps1:4:# call, local alignment after the backend row is OK) with the backend's record-note -Result FAIL:<CODE>; a record failure is only a WARN.
script/synology-agent-script.ps1:5:# Unified agent CLI for general local file operations on this machine.
script/synology-agent-script.ps1:6:# Split out of synology-git-tools.ps1 (v0.2.0): git-* and todo-* actions are dropped --
script/synology-agent-script.ps1:7:# use synology-git-backend.ps1 directly for git-*, and script-steward.ps1 for todo-*.
script/synology-agent-script.ps1:8:# Boundary: synology-git-backend.ps1 owns git/ssh-backed mutations against the NAS git
script/synology-agent-script.ps1:9:# repos; this script owns local file manipulation and any plain (non-git) file transfer,
script/synology-agent-script.ps1:10:# including to NAS network shares, delegating to the backend only when a step needs a
script/synology-agent-script.ps1:11:# git-tracked remote path (see skills-delete below). The two collaborate but don't
script/synology-agent-script.ps1:12:# duplicate each other's scope.
script/synology-agent-script.ps1:13:# skills-delete no longer shells out to raw ssh git rm/commit/push (see below); the other
script/synology-agent-script.ps1:14:# five skills-* actions keep the same skillsManagerPath delegation as their predecessor.
script/synology-agent-script.ps1:15:#
script/synology-agent-script.ps1:16:# v1.2.0 (guarded-replace): new all-or-nothing batch literal-replace action. Added after a
script/synology-agent-script.ps1:17:#   bare-sed batch replace (no hit-count check, no /g flag) silently corrupted unrelated
script/synology-agent-script.ps1:18:#   historical-narrative lines in a STATE.md that happened to share literal substrings with
script/synology-agent-script.ps1:19:#   the index lines actually meant to change. guarded-replace validates every rule's actual
script/synology-agent-script.ps1:20:#   hit count against its expected count before applying ANY of them -- any mismatch rejects
script/synology-agent-script.ps1:21:#   the whole batch with nothing written, closing that class of mistake for good.
script/synology-agent-script.ps1:22:#
script/synology-agent-script.ps1:23:# v1.3.0 (git-sync-* series): four new actions mechanizing the close-check-rumi step2
script/synology-agent-script.ps1:24:#   local-clone-vs-NAS sync classification and convergence that was previously done by
script/synology-agent-script.ps1:25:#   hand each run (see project/synology-agent-script-maintain/items/
script/synology-agent-script.ps1:26:#   todo-close-check-rumi-step2-sync-script-20261001.md). git-sync-status classifies a
script/synology-agent-script.ps1:27:#   repo's local clone against its NAS/origin leg (OK / LOCAL_AHEAD / LOCAL_BEHIND /
script/synology-agent-script.ps1:28:#   DIVERGED / DIRTY / NO_LOCAL_CLONE); git-sync-ff fast-forwards a LOCAL_BEHIND clone;
script/synology-agent-script.ps1:29:#   git-sync-test-merge trial-merges a DIVERGED clone without mutating real history and
script/synology-agent-script.ps1:30:#   auto-aligns only when the merge is both conflict-free and tree-identical to NAS;
script/synology-agent-script.ps1:31:#   git-sync-upload-ahead pushes a LOCAL_AHEAD clone's unique commits to the NAS via the
script/synology-agent-script.ps1:32:#   backend's sync-upload-ahead action and then aligns the local clone onto the result.
script/synology-agent-script.ps1:33:#   All four preserve pre-existing history under a timestamped backup/pre-sync-<ts>
script/synology-agent-script.ps1:34:#   branch before any checkout -B realignment -- nothing is ever force-discarded.
script/synology-agent-script.ps1:35:#
script/synology-agent-script.ps1:36:# v1.3.2 (archive-move cwd-lock guard): archive-move now fails fast with a clear
script/synology-agent-script.ps1:37:#   diagnostic when the calling process's cwd is inside (or equal to) -LocalPath,
script/synology-agent-script.ps1:38:#   instead of letting Remove-Item surface an opaque .NET "item in use" exception
script/synology-agent-script.ps1:39:#   after the compress/copy/hash work already ran (see project/
script/synology-agent-script.ps1:40:#   synology-agent-script-maintain/items/todo-archive-move-cwd-lock-20261002.md).
script/synology-agent-script.ps1:41:#
script/synology-agent-script.ps1:42:# v1.5.0 (git-sync-branches): new action making every branch (or the -Branches list) the same SHA on the local clone,
script/synology-agent-script.ps1:43:#   the NAS tree and upstream, never forced: clone <-> NAS through the clone's origin, NAS <-> upstream through the
script/synology-agent-script.ps1:44:#   backend's push-branch (v2.29.0); branches whose tips diverged, are checked out behind, or are refused upstream are
script/synology-agent-script.ps1:45:#   reported per branch and the action exits 1. Output: one JSON line with per-branch shas, missing_count and
script/synology-agent-script.ps1:46:#   mismatch_count (git-fix Part A step 9 needs both 0) and stale_tracking (report only).
script/synology-agent-script.ps1:47:#
script/synology-agent-script.ps1:48:# v1.7.1 (binary-safe upload): git-sync-upload-ahead uploads a blob that holds a NUL byte or is not valid UTF-8 byte for byte;
script/synology-agent-script.ps1:49:#   only text blobs get the CR/CRLF->LF and trailing-LF normalization (PNG/exe used to be corrupted).
script/synology-agent-script.ps1:50:# v1.7.0 (branch convergence): git-delete-branches [-Bundle] ends a branch on all three layers, never forced (tips must agree,
script/synology-agent-script.ps1:51:#   not checked out, never master/main); -Bundle first saves a restore-verified git bundle on the NAS (backend bundle-branch
script/synology-agent-script.ps1:52:#   v2.31.0) and deletes only branches that were BUNDLED. git-sync-upload-ahead no longer opens backup/pre-sync-* or
script/synology-agent-script.ps1:53:#   backup/pre-rebase-* branches: it already refuses when the clone holds commits or dirty files that are not part of the
script/synology-agent-script.ps1:54:#   upload, so only published content is ever aligned away. git-snapshot-backup stays the only route that opens a backup branch.
script/synology-agent-script.ps1:55:#
script/synology-agent-script.ps1:56:# v1.6.0 (git-fix without native ssh): git-archive-branches moves branches that will not be merged to archive/<b> on all
script/synology-agent-script.ps1:57:#   three layers (backend archive-branch v2.30.0, then the clone); git-snapshot-backup [-Align] backs up the clone's uncommitted
script/synology-agent-script.ps1:58:#   state to backup/pre-sync-<ts>-clone on the NAS and upstream before aligning; git-sync-branches -PruneStale deletes a stale
script/synology-agent-script.ps1:59:#   origin/X only when a local branch holds its tip or git cherry shows nothing unmerged, else restores local X and syncs it.
script/synology-agent-script.ps1:60:#
script/synology-agent-script.ps1:61:# v1.3.9 (git-sync-upload-ahead real upstream tip): before the upload the wrapper reads the real upstream tip from the NAS leg
script/synology-agent-script.ps1:62:#   (nas-rev-sync upstream_sha) and compares it with the base taken from origin/<branch>; a base that differs fails with
script/synology-agent-script.ps1:63:#   MAIN TREE LAGS UPSTREAM (remedy: merge-ff -BranchName origin/<branch>, then fetch origin) and nothing is uploaded; a tip that
script/synology-agent-script.ps1:64:#   cannot be read fails closed.
script/synology-agent-script.ps1:65:#
script/synology-agent-script.ps1:66:# v1.3.8 (git-sync-upload-ahead base commit): the backend call (always the force switch) now also passes -BaseCommit, the
script/synology-agent-script.ps1:67:#   origin/<branch> tip fetched just before and proven an ancestor of HEAD, so the backend (v2.22.0+) can refuse any file that
script/synology-agent-script.ps1:68:#   upstream changed after that commit. A backend older than v2.22.0 rejects the unknown parameter (fail closed).
script/synology-agent-script.ps1:69:#
script/synology-agent-script.ps1:70:# v1.3.7 (config backfill): Get-Config fills fields missing/null in an older config.json with the defaults (in memory
script/synology-agent-script.ps1:71:#   only; file not rewritten; empty string kept). archive-move with an empty destination now throws a message naming
script/synology-agent-script.ps1:72:#   archiveShareRoot and -DestShare instead of the opaque "LiteralPath is null" binding error.
script/synology-agent-script.ps1:73:#
script/synology-agent-script.ps1:74:# v1.3.6 (git-sync-upload-ahead -TempWorktree): new opt-in switch forwarded to the backend's sync-upload-ahead
script/synology-agent-script.ps1:75:#   -TempWorktree (publish via a throw-away detached worktree when the NAS main tree is dirty). Default unchanged.
script/synology-agent-script.ps1:76:#   The wrapper always passes -Force regardless (see v1.3.3).
script/synology-agent-script.ps1:77:#
script/synology-agent-script.ps1:78:# v1.3.5 (upload-ahead trailing blank lines): Do-GitSyncUploadAhead now reads the HEAD blob as raw bytes instead of
script/synology-agent-script.ps1:79:#   joining PowerShell output lines, so trailing blank lines are preserved (CRLF still normalized to LF).
script/synology-agent-script.ps1:80:#
script/synology-agent-script.ps1:81:# v1.3.4 (git-sync-status MSYS warning): Get-NasLeg now prints a one-line stderr warning (ASCII) when RemoteRoot is a
script/synology-agent-script.ps1:82:#   known Git Bash rewrite of a POSIX path (C:/Program Files/Git/..., msys64, cygwin) instead of silently reporting
script/synology-agent-script.ps1:83:#   NAS_UNREACHABLE; classification values and JSON output are unchanged; other non-POSIX values stay quiet (see
script/synology-agent-script.ps1:84:#   project/synology-agent-script-maintain/items/todo-git-sync-status-nonposix-remoteroot-silent-unreachable-20261007).
script/synology-agent-script.ps1:85:#
script/synology-agent-script.ps1:86:# v1.3.3 (git-sync-upload-ahead Force fix): git-sync-upload-ahead now always passes
script/synology-agent-script.ps1:87:#   -Force to the backend's sync-upload-ahead action. Without it the backend's
script/synology-agent-script.ps1:88:#   baseline guard refused every already-tracked file ("no baseline recorded"),
script/synology-agent-script.ps1:89:#   because the GUID staging path has no baseline. The guard is meaningless here
script/synology-agent-script.ps1:90:#   (content is a committed blob uploaded to a fresh staging path), so an ancestor
script/synology-agent-script.ps1:91:#   check replaces it: origin/<branch> must be an ancestor of HEAD, otherwise the
script/synology-agent-script.ps1:92:#   action refuses (DIVERGED) before any backend call and asks the caller to merge
script/synology-agent-script.ps1:93:#   first (see project/synology-agent-script-maintain/items/
script/synology-agent-script.ps1:94:#   todo-git-sync-upload-ahead-force-not-forwarded-20261006.md).
script/synology-agent-script.ps1:95:#
script/synology-agent-script.ps1:96:# Actions:
script/synology-agent-script.ps1:97:#   describe
script/synology-agent-script.ps1:98:#   skills-drift      [-JsonOut]
script/synology-agent-script.ps1:99:#   skills-sync-folder -Name
script/synology-agent-script.ps1:100:#   skills-add         -Name [-Kind]
script/synology-agent-script.ps1:101:#   skills-delete      -Name [-Force]
script/synology-agent-script.ps1:102:#   skills-init        [-ConfigPath]
script/synology-agent-script.ps1:103:#   skills-show-config
script/synology-agent-script.ps1:104:#   memory-read    -FileName
script/synology-agent-script.ps1:105:#   memory-write   -FileName -LocalFile
script/synology-agent-script.ps1:106:#   memory-list
script/synology-agent-script.ps1:107:#   memory-find    -Pattern
script/synology-agent-script.ps1:108:#   memory-update-index -Slug -Line
script/synology-agent-script.ps1:109:#   archive-move   -LocalPath [-DestShare]
script/synology-agent-script.ps1:110:#   executions-audit [-ExecutionsDir] [-Archive [-DestShare]]
script/synology-agent-script.ps1:111:#   guarded-replace -LocalFile [-RulesJson | -RulesFile]
script/synology-agent-script.ps1:112:#   git-sync-status    -RepoName -ClonePath -RemoteRoot -Branch [-JsonOut]
script/synology-agent-script.ps1:113:#   git-sync-ff        -RepoName -ClonePath -Branch
script/synology-agent-script.ps1:114:#   git-sync-test-merge -RepoName -ClonePath -Branch
script/synology-agent-script.ps1:115:#   git-sync-upload-ahead -RepoName -ClonePath -RemoteRoot -Branch [-TempWorktree]
script/synology-agent-script.ps1:116:#   git-sync-branches  -RepoName -ClonePath -RemoteRoot [-Branches a,b] [-PruneStale] [-Branch <base, default master>]
script/synology-agent-script.ps1:117:#   git-archive-branches -RepoName -ClonePath -RemoteRoot -Branches a,b
script/synology-agent-script.ps1:118:#   git-snapshot-backup  -RepoName -ClonePath -RemoteRoot [-Align]
script/synology-agent-script.ps1:119:#   git-delete-branches  -RepoName -ClonePath -RemoteRoot -Branches a,b [-Bundle]
script/synology-agent-script.ps1:121:param(
script/synology-agent-script.ps1:122:    [Parameter(Mandatory)]
script/synology-agent-script.ps1:123:    [ValidateSet(
script/synology-agent-script.ps1:124:        'describe',
script/synology-agent-script.ps1:125:        'skills-drift','skills-sync-folder','skills-add','skills-delete','skills-init','skills-show-config',
script/synology-agent-script.ps1:126:        'memory-read','memory-write','memory-list','memory-find','memory-update-index',
script/synology-agent-script.ps1:127:        'archive-move','executions-audit','guarded-replace',
script/synology-agent-script.ps1:128:        'git-sync-status','git-sync-ff','git-sync-test-merge','git-sync-upload-ahead','git-sync-branches',
script/synology-agent-script.ps1:129:        'git-archive-branches','git-snapshot-backup','git-delete-branches'
script/synology-agent-script.ps1:130:    )]
script/synology-agent-script.ps1:131:    [string]$Action,
script/synology-agent-script.ps1:133:    # common remote params (used by skills-delete via Invoke-Backend)
script/synology-agent-script.ps1:134:    [string]$RemotePath,
script/synology-agent-script.ps1:135:    [string]$LocalFile,
script/synology-agent-script.ps1:136:    [string]$Message,
script/synology-agent-script.ps1:138:    # skills-* params
script/synology-agent-script.ps1:139:    [string]$Name,
script/synology-agent-script.ps1:140:    [ValidateSet('functional','knowledge','project')]
script/synology-agent-script.ps1:141:    [string]$Kind = 'functional',
script/synology-agent-script.ps1:142:    [switch]$Force,
script/synology-agent-script.ps1:143:    [switch]$TempWorktree,
script/synology-agent-script.ps1:144:    [switch]$Align,
script/synology-agent-script.ps1:145:    [switch]$Bundle,
script/synology-agent-script.ps1:146:    [switch]$PruneStale,
script/synology-agent-script.ps1:147:    [string]$JsonOut,
script/synology-agent-script.ps1:149:    # memory-* params
script/synology-agent-script.ps1:150:    [string]$FileName,
script/synology-agent-script.ps1:151:    [string]$Pattern,
script/synology-agent-script.ps1:152:    [string]$Slug,
script/synology-agent-script.ps1:153:    [string]$Line,
script/synology-agent-script.ps1:155:    # archive-move params
script/synology-agent-script.ps1:156:    [string]$LocalPath,
script/synology-agent-script.ps1:157:    [string]$DestShare,
script/synology-agent-script.ps1:159:    # executions-audit params
script/synology-agent-script.ps1:160:    [string]$ExecutionsDir,
script/synology-agent-script.ps1:161:    [switch]$Archive,
script/synology-agent-script.ps1:162:    # guarded-replace params (inline JSON or a JSON file -- both accepted so a caller
script/synology-agent-script.ps1:163:    # with a short rule set is never forced to write a scratch file just to pass it in)
script/synology-agent-script.ps1:164:    [string]$RulesJson,
script/synology-agent-script.ps1:165:    [string]$RulesFile,
script/synology-agent-script.ps1:167:    # git-sync-status params
script/synology-agent-script.ps1:168:    [string]$RepoName,
script/synology-agent-script.ps1:169:    [string]$ClonePath,
script/synology-agent-script.ps1:170:    [string]$RemoteRoot,
script/synology-agent-script.ps1:171:    [string]$Branch,
script/synology-agent-script.ps1:172:    [string]$Branches,
script/synology-agent-script.ps1:174:    # config override
script/synology-agent-script.ps1:175:    [string]$ConfigPath
script/synology-agent-script.ps1:176:)
script/synology-agent-script.ps1:178:$ErrorActionPreference = 'Stop'
script/synology-agent-script.ps1:179:[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
script/synology-agent-script.ps1:180:$OutputEncoding          = [System.Text.Encoding]::UTF8
script/synology-agent-script.ps1:182:# -- config -------------------------------------------------------------------
script/synology-agent-script.ps1:184:function Get-DefaultConfigPath {
script/synology-agent-script.ps1:185:    $base = if ($env:APPDATA -and (Test-Path $env:APPDATA)) { $env:APPDATA } else { $PSScriptRoot }
script/synology-agent-script.ps1:186:    return Join-Path $base 'synology-agent-script\config.json'
script/synology-agent-script.ps1:187:}
script/synology-agent-script.ps1:189:function New-DefaultConfig {
script/synology-agent-script.ps1:190:    return [ordered]@{
script/synology-agent-script.ps1:191:        remoteHost              = 'rumi725p.synology.me'
script/synology-agent-script.ps1:192:        port                    = 23231
script/synology-agent-script.ps1:193:        sshUser                 = 'root'
script/synology-agent-script.ps1:194:        sshKey                  = "$env:USERPROFILE\.ssh\id_ed25519"
script/synology-agent-script.ps1:195:        remoteRoot              = '/home/jenkins/claude-skills'
script/synology-agent-script.ps1:196:        remoteSkillsPrefix      = '03-skills'
script/synology-agent-script.ps1:197:        localSkillsDir          = "$env:USERPROFILE\.claude\skills"
script/synology-agent-script.ps1:198:        synologyGitBackendPath  = "$env:USERPROFILE\.claude\skills\synology-git-backend\synology-git-backend.ps1"
script/synology-agent-script.ps1:199:        skillsManagerPath       = 'C:\ClaudeCode\work-script\skills-manager\skills-manager.ps1'
script/synology-agent-script.ps1:200:        archiveShareRoot        = '\\snoopy.synology.com\homes\rumilu\tmp\ClaudeTmp'
script/synology-agent-script.ps1:201:    }
script/synology-agent-script.ps1:202:}
script/synology-agent-script.ps1:204:function Get-Config {
script/synology-agent-script.ps1:205:    param([string]$Path)
script/synology-agent-script.ps1:206:    $target = if ($Path) { $Path } else { Get-DefaultConfigPath }
script/synology-agent-script.ps1:207:    if (-not (Test-Path $target)) {
script/synology-agent-script.ps1:208:        $dir = Split-Path $target -Parent
script/synology-agent-script.ps1:209:        if ($dir -and -not (Test-Path $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
script/synology-agent-script.ps1:210:        $cfg = New-DefaultConfig
script/synology-agent-script.ps1:211:        [IO.File]::WriteAllText($target, ($cfg | ConvertTo-Json), [Text.UTF8Encoding]::new($false))
script/synology-agent-script.ps1:212:    }
script/synology-agent-script.ps1:213:    $cfg = [string]([IO.File]::ReadAllText($target, [Text.Encoding]::UTF8)) | ConvertFrom-Json
script/synology-agent-script.ps1:214:    # An older config.json may lack fields added in later versions (e.g. archiveShareRoot).
script/synology-agent-script.ps1:215:    # Backfill missing/null ones with the defaults in memory only -- the user's file is not
script/synology-agent-script.ps1:216:    # rewritten. An empty-string value is a deliberate setting and is kept as-is.
script/synology-agent-script.ps1:217:    $defaults = New-DefaultConfig
script/synology-agent-script.ps1:218:    foreach ($k in $defaults.Keys) {
script/synology-agent-script.ps1:219:        $prop = $cfg.PSObject.Properties[$k]
script/synology-agent-script.ps1:220:        if (-not $prop) {
script/synology-agent-script.ps1:221:            $cfg | Add-Member -NotePropertyName $k -NotePropertyValue $defaults[$k]
script/synology-agent-script.ps1:222:        } elseif ($null -eq $prop.Value) {
script/synology-agent-script.ps1:223:            $cfg.$k = $defaults[$k]
script/synology-agent-script.ps1:224:        }
script/synology-agent-script.ps1:225:    }
script/synology-agent-script.ps1:226:    return $cfg
script/synology-agent-script.ps1:227:}
script/synology-agent-script.ps1:229:# -- backend helper -------------------------------------------------------------
script/synology-agent-script.ps1:231:function Invoke-Backend {
script/synology-agent-script.ps1:232:    # Param name must not be $Args -- that shadows PowerShell's reserved automatic $args
script/synology-agent-script.ps1:233:    # variable, which breaks positional hashtable splatting at bind time (every call site
script/synology-agent-script.ps1:234:    # passes @{ ... } positionally). See personal wiki `args-param-name-collision`
script/synology-agent-script.ps1:235:    # (synology-git-tools KNOWLEDGE.md retired 2026-09-06, migrated to
script/synology-agent-script.ps1:236:    # 00-SNQ-wiki-Rumi/inbox/session-20260906-synology-git-tools-knowledge-retire.md).
script/synology-agent-script.ps1:237:    param([hashtable]$BackendArgs)
script/synology-agent-script.ps1:238:    $cfg = Get-Config -Path $ConfigPath
script/synology-agent-script.ps1:239:    $sgb = $cfg.synologyGitBackendPath
script/synology-agent-script.ps1:240:    if (-not (Test-Path $sgb)) { throw "synologyGitBackendPath not found: $sgb" }
script/synology-agent-script.ps1:241:    # Merge (not splat-both) so callers can override any identity default --
script/synology-agent-script.ps1:242:    # e.g. a per-repo RemoteRoot -- without PowerShell rejecting the call for
script/synology-agent-script.ps1:243:    # binding the same parameter twice via two splatted hashtables.
script/synology-agent-script.ps1:244:    $merged = @{
script/synology-agent-script.ps1:245:        RemoteHost = $cfg.remoteHost
script/synology-agent-script.ps1:246:        Port       = $cfg.port
script/synology-agent-script.ps1:247:        SshUser    = $cfg.sshUser
script/synology-agent-script.ps1:248:        SshKey     = $cfg.sshKey
script/synology-agent-script.ps1:249:        RemoteRoot = $cfg.remoteRoot
script/synology-agent-script.ps1:250:    }
script/synology-agent-script.ps1:251:    foreach ($k in $BackendArgs.Keys) { $merged[$k] = $BackendArgs[$k] }
script/synology-agent-script.ps1:252:    $backendOut = & $sgb @merged
script/synology-agent-script.ps1:253:    $backendExit = $LASTEXITCODE
script/synology-agent-script.ps1:254:    if ($backendExit -ne 0) {
script/synology-agent-script.ps1:255:        # v1.4.0: the refusal text of the backend (for example a merge-ff refused on a dirty main tree) is the reason the caller reports.
script/synology-agent-script.ps1:256:        $why = (@($backendOut) | ForEach-Object { "$_" } | Where-Object { $_.Trim() -ne '' }) -join ' | '
script/synology-agent-script.ps1:257:        if ($why.Length -gt 600) { $why = $why.Substring(0, 600) + '...' }
script/synology-agent-script.ps1:258:        $suffix = if ($why) { ": $why" } else { '' }
script/synology-agent-script.ps1:259:        throw "synology-git-backend failed (exit $backendExit)$suffix"
script/synology-agent-script.ps1:260:    }
script/synology-agent-script.ps1:261:    $backendOut
script/synology-agent-script.ps1:262:}
script/synology-agent-script.ps1:264:function Write-FailRecord {
script/synology-agent-script.ps1:265:    # v1.8.0: a failure the backend leaves no queue row for (a pre-check before the backend call, or the local alignment after the
script/synology-agent-script.ps1:266:    # backend row already says OK) is recorded in the git queue sheet as FAIL:<CODE> through the backend's record-note -Result.
script/synology-agent-script.ps1:267:    # A record failure never changes the original result: it is shown as a WARN line only.
script/synology-agent-script.ps1:268:    param([string]$Code, [string]$Summary, [string]$Detail)
script/synology-agent-script.ps1:269:    try {
script/synology-agent-script.ps1:270:        Invoke-Backend @{ Action = 'record-note'; RemoteRoot = $RemoteRoot; Summary = $Summary; Detail = $Detail; Result = "FAIL:$Code" } | Out-Null
script/synology-agent-script.ps1:271:    } catch {
script/synology-agent-script.ps1:272:        Write-Warning "git queue sheet record failed (FAIL:$Code): $($_.Exception.Message)"
script/synology-agent-script.ps1:273:    }
script/synology-agent-script.ps1:274:}
script/synology-agent-script.ps1:276:function Stop-UploadPrecheck {
script/synology-agent-script.ps1:277:    param([string]$Code, [string]$Message)
script/synology-agent-script.ps1:278:    Write-FailRecord -Code $Code -Summary "git-sync-upload-ahead $RepoName ($Branch) precheck failed" -Detail $Message
script/synology-agent-script.ps1:279:    throw $Message
script/synology-agent-script.ps1:280:}
script/synology-agent-script.ps1:282:# -- memory helpers ---------------------------------------------------------------
script/synology-agent-script.ps1:284:function Get-MemoryDir {
script/synology-agent-script.ps1:285:    param([string]$SearchFile)
script/synology-agent-script.ps1:286:    $root = Join-Path $env:USERPROFILE '.claude\projects'
script/synology-agent-script.ps1:287:    if (-not (Test-Path $root)) { throw "MEMORY root not found: $root" }
script/synology-agent-script.ps1:288:    foreach ($p in (Get-ChildItem $root -Directory -ErrorAction SilentlyContinue)) {
script/synology-agent-script.ps1:289:        $candidate = Join-Path $p.FullName "memory\$SearchFile"
script/synology-agent-script.ps1:290:        if (Test-Path $candidate) { return (Join-Path $p.FullName 'memory') }
script/synology-agent-script.ps1:291:    }
script/synology-agent-script.ps1:292:    throw "Cannot find '$SearchFile' under $root"
script/synology-agent-script.ps1:293:}
script/synology-agent-script.ps1:295:function Get-AnyMemoryDir {
script/synology-agent-script.ps1:296:    $root = Join-Path $env:USERPROFILE '.claude\projects'
script/synology-agent-script.ps1:297:    $hit = Get-ChildItem $root -Recurse -File -Filter 'MEMORY.md' -ErrorAction SilentlyContinue |
script/synology-agent-script.ps1:298:           Select-Object -First 1
script/synology-agent-script.ps1:299:    if (-not $hit) { throw "MEMORY.md not found under $root" }
script/synology-agent-script.ps1:300:    return $hit.DirectoryName
script/synology-agent-script.ps1:301:}
script/synology-agent-script.ps1:303:# -- skills-* actions (delegate to skills-manager.ps1, except skills-delete) --------
script/synology-agent-script.ps1:305:function Invoke-SkillsManager {
script/synology-agent-script.ps1:306:    param([hashtable]$ExtraArgs)
script/synology-agent-script.ps1:307:    $cfg = Get-Config -Path $ConfigPath
script/synology-agent-script.ps1:308:    $sm = $cfg.skillsManagerPath
script/synology-agent-script.ps1:309:    if (-not (Test-Path $sm)) { throw "skillsManagerPath not found: $sm" }
script/synology-agent-script.ps1:310:    $psArgs = @($sm) + ($ExtraArgs.GetEnumerator() | ForEach-Object {
script/synology-agent-script.ps1:311:        $k = '-' + $_.Key
script/synology-agent-script.ps1:312:        if ($_.Value -is [bool] -and $_.Value) { $k }
script/synology-agent-script.ps1:313:        elseif ($_.Value -is [bool]) { }
script/synology-agent-script.ps1:314:        elseif ($_.Value) { $k; $_.Value }
script/synology-agent-script.ps1:315:    })
script/synology-agent-script.ps1:316:    & powershell.exe -NoProfile -File @psArgs
script/synology-agent-script.ps1:317:    if ($LASTEXITCODE -ne 0) { throw "skills-manager.ps1 failed (exit $LASTEXITCODE)" }
script/synology-agent-script.ps1:318:}
script/synology-agent-script.ps1:320:function Do-SkillsDrift {
script/synology-agent-script.ps1:321:    $args = @{ Action='drift' }
script/synology-agent-script.ps1:322:    if ($JsonOut) { $args['JsonOut'] = $JsonOut }
script/synology-agent-script.ps1:323:    Invoke-SkillsManager $args
script/synology-agent-script.ps1:324:}
script/synology-agent-script.ps1:326:function Do-SkillsSyncFolder {
script/synology-agent-script.ps1:327:    Invoke-SkillsManager @{ Action='sync-folder'; Name=$Name }
script/synology-agent-script.ps1:328:}
script/synology-agent-script.ps1:330:function Do-SkillsAdd {
script/synology-agent-script.ps1:331:    $args = @{ Action='add'; Name=$Name }
script/synology-agent-script.ps1:332:    if ($Kind) { $args['Kind'] = $Kind }
script/synology-agent-script.ps1:333:    Invoke-SkillsManager $args
script/synology-agent-script.ps1:334:}
script/synology-agent-script.ps1:336:function Find-RemoteSkillPath {
script/synology-agent-script.ps1:337:    # Locates 03-skills/<bucket>/<Name>/ by probing each top-level bucket -- there is no
script/synology-agent-script.ps1:338:    # single canonical bucket, so this walks TAXONOMY's known buckets under remoteSkillsPrefix.
script/synology-agent-script.ps1:339:    param([string]$Name, $Cfg)
script/synology-agent-script.ps1:340:    $prefix = $Cfg.remoteSkillsPrefix
script/synology-agent-script.ps1:341:    $bucketsOut = Invoke-Backend @{ Action = 'list'; RemotePath = $prefix }
script/synology-agent-script.ps1:342:    $buckets = @($bucketsOut | Where-Object { $_ -match '/$' } | ForEach-Object { $_.TrimEnd('/') })
script/synology-agent-script.ps1:343:    foreach ($b in $buckets) {
script/synology-agent-script.ps1:344:        $candidate = "$prefix/$b/$Name"
script/synology-agent-script.ps1:345:        try {
script/synology-agent-script.ps1:346:            $listing = Invoke-Backend @{ Action = 'list'; RemotePath = $candidate }
script/synology-agent-script.ps1:347:            if ($listing) { return $candidate }
script/synology-agent-script.ps1:348:        } catch { continue }
script/synology-agent-script.ps1:349:    }
script/synology-agent-script.ps1:350:    throw "Cannot locate remote skill '$Name' under any bucket of $prefix"
script/synology-agent-script.ps1:351:}
script/synology-agent-script.ps1:353:function Do-SkillsDelete {
script/synology-agent-script.ps1:354:    # Archive flow: remote tar.gz to 08-archive/skill/, original path removed, committed,
script/synology-agent-script.ps1:355:    # pushed -- through synology-git-backend.ps1's write + remove-commit actions. The two
script/synology-agent-script.ps1:356:    # ssh/scp calls below (tar creation on remote, transient temp-file cleanup) are NOT git
script/synology-agent-script.ps1:357:    # mutations -- they only touch a scratch file under /tmp on the remote host, so they
script/synology-agent-script.ps1:358:    # stay outside the backend's mutex-locked path deliberately (nothing there needs
script/synology-agent-script.ps1:359:    # serializing against concurrent sessions).
script/synology-agent-script.ps1:360:    #
script/synology-agent-script.ps1:361:    # v2 (2026-09-07, see
script/synology-agent-script.ps1:362:    # 07-plans/skills-delete-atomic-remove-commit/skills-delete-atomic-remove-commit.md):
script/synology-agent-script.ps1:363:    # the working-tree mutation used to be three independent mutating backend calls
script/synology-agent-script.ps1:364:    # (write, then remove, then publish), each acquiring/releasing the remote-mutex on its
script/synology-agent-script.ps1:365:    # own. A process interrupted between remove and publish left the remote working tree
script/synology-agent-script.ps1:366:    # with the original path already deleted on disk but never committed -- an
script/synology-agent-script.ps1:367:    # inconsistent, unrecoverable intermediate state. remove-commit collapses the
script/synology-agent-script.ps1:368:    # remove+publish pair into a single call that holds the lock for the whole
script/synology-agent-script.ps1:369:    # "confirm/rm/add/commit/push" sequence, closing that window. write (archive upload)
script/synology-agent-script.ps1:370:    # stays a separate, independent call -- see Decision Record D2 in the Contract above:
script/synology-agent-script.ps1:371:    # if write succeeds but remove-commit is never reached, the leftover state is just an
script/synology-agent-script.ps1:372:    # uncommitted archive file with the original path still intact, which is safe and
script/synology-agent-script.ps1:373:    # retryable (a re-run of skills-delete uploads the same archive again with -Force and
script/synology-agent-script.ps1:374:    # remove-commit folds both into one commit), unlike the old remove/publish gap.
script/synology-agent-script.ps1:375:    $cfg = Get-Config -Path $ConfigPath
script/synology-agent-script.ps1:376:    $remotePath = Find-RemoteSkillPath -Name $Name -Cfg $cfg
script/synology-agent-script.ps1:377:    $dateStamp = (Get-Date).ToUniversalTime().ToString('yyyyMMdd')
script/synology-agent-script.ps1:378:    $archiveRemotePath = "08-archive/skill/$Name-archived-$dateStamp.tar.gz"
script/synology-agent-script.ps1:380:    $sshTarget = "$($cfg.sshUser)@$($cfg.remoteHost)"
script/synology-agent-script.ps1:381:    $remoteTarPath = "/tmp/$Name-archive-$([Guid]::NewGuid().ToString('N')).tar.gz"
script/synology-agent-script.ps1:382:    $parentDir = ($remotePath -split '/')[0..(($remotePath -split '/').Count - 2)] -join '/'
script/synology-agent-script.ps1:383:    $leafName = ($remotePath -split '/')[-1]
script/synology-agent-script.ps1:385:    & ssh -p $cfg.port -i $cfg.sshKey $sshTarget "cd $($cfg.remoteRoot) && tar czf '$remoteTarPath' -C '$parentDir' '$leafName'"
script/synology-agent-script.ps1:386:    if ($LASTEXITCODE -ne 0) { throw "remote tar failed for $remotePath" }
script/synology-agent-script.ps1:388:    $tmpTar = [IO.Path]::Combine([IO.Path]::GetTempPath(), "$Name-archive-$([Guid]::NewGuid().ToString('N')).tar.gz")
script/synology-agent-script.ps1:389:    & scp -P $cfg.port -i $cfg.sshKey "${sshTarget}:$remoteTarPath" $tmpTar
script/synology-agent-script.ps1:390:    if ($LASTEXITCODE -ne 0) { throw "scp download of remote tar failed" }
script/synology-agent-script.ps1:391:    & ssh -p $cfg.port -i $cfg.sshKey $sshTarget "rm -f '$remoteTarPath'"
script/synology-agent-script.ps1:393:    Invoke-Backend @{ Action = 'write'; RemotePath = $archiveRemotePath; LocalFile = $tmpTar; Force = $true }
script/synology-agent-script.ps1:394:    Remove-Item $tmpTar -ErrorAction SilentlyContinue
script/synology-agent-script.ps1:396:    $commitMsg = "archive: $Name -> $archiveRemotePath"
script/synology-agent-script.ps1:397:    Invoke-Backend @{ Action = 'remove-commit'; RemotePath = $remotePath; Paths = $archiveRemotePath; Message = $commitMsg }
script/synology-agent-script.ps1:399:    $localPath = Join-Path $cfg.localSkillsDir $Name
script/synology-agent-script.ps1:400:    $localDeleted = $false
script/synology-agent-script.ps1:401:    if (Test-Path $localPath) { Remove-Item $localPath -Recurse -Force; $localDeleted = $true }
script/synology-agent-script.ps1:403:    Write-Output "OK skills-delete: $Name archived to $archiveRemotePath; $remotePath removed from remote; local copy $(if ($localDeleted) {'deleted'} else {'was not present'})"
script/synology-agent-script.ps1:404:}
script/synology-agent-script.ps1:406:function Do-SkillsInit {
script/synology-agent-script.ps1:407:    $args = @{ Action='init' }
script/synology-agent-script.ps1:408:    if ($ConfigPath) { $args['ConfigPath'] = $ConfigPath }
script/synology-agent-script.ps1:409:    Invoke-SkillsManager $args
script/synology-agent-script.ps1:410:}
script/synology-agent-script.ps1:412:function Do-SkillsShowConfig {
script/synology-agent-script.ps1:413:    Invoke-SkillsManager @{ Action='show-config' }
script/synology-agent-script.ps1:414:}
script/synology-agent-script.ps1:416:# -- memory-* actions ----------------------------------------------------------------
script/synology-agent-script.ps1:418:function Do-MemoryRead {
script/synology-agent-script.ps1:419:    $dir = Get-MemoryDir -SearchFile $FileName
script/synology-agent-script.ps1:420:    $path = Join-Path $dir $FileName
script/synology-agent-script.ps1:421:    Write-Output ([IO.File]::ReadAllText($path, [Text.Encoding]::UTF8))
script/synology-agent-script.ps1:422:}
script/synology-agent-script.ps1:424:function Do-MemoryWrite {
script/synology-agent-script.ps1:425:    $dir = try { Get-MemoryDir -SearchFile $FileName } catch {
script/synology-agent-script.ps1:426:        # File doesn't exist yet -- use first project's memory dir
script/synology-agent-script.ps1:427:        $root = Join-Path $env:USERPROFILE '.claude\projects'
script/synology-agent-script.ps1:428:        $firstProject = Get-ChildItem $root -Directory -ErrorAction SilentlyContinue | Select-Object -First 1
script/synology-agent-script.ps1:429:        if (-not $firstProject) { throw "No project directory found under ~/.claude/projects/" }
script/synology-agent-script.ps1:430:        Join-Path $firstProject.FullName 'memory'
script/synology-agent-script.ps1:431:    }
script/synology-agent-script.ps1:432:    $dest = Join-Path $dir $FileName
script/synology-agent-script.ps1:433:    [IO.File]::Copy($LocalFile, $dest, $true)
script/synology-agent-script.ps1:434:    Write-Host "Written: $dest"
script/synology-agent-script.ps1:435:}
script/synology-agent-script.ps1:437:function Do-MemoryList {
script/synology-agent-script.ps1:438:    $dir = Get-AnyMemoryDir
script/synology-agent-script.ps1:439:    Get-ChildItem $dir -File | Select-Object -ExpandProperty Name | Sort-Object
script/synology-agent-script.ps1:440:}
script/synology-agent-script.ps1:442:function Do-MemoryFind {
script/synology-agent-script.ps1:443:    $root = Join-Path $env:USERPROFILE '.claude\projects'
script/synology-agent-script.ps1:444:    $hits = Get-ChildItem $root -Recurse -File -ErrorAction SilentlyContinue |
script/synology-agent-script.ps1:445:            Where-Object { $_.DirectoryName -match '\\memory$' } |
script/synology-agent-script.ps1:446:            Where-Object {
script/synology-agent-script.ps1:447:                try { [IO.File]::ReadAllText($_.FullName, [Text.Encoding]::UTF8) -match $Pattern }
script/synology-agent-script.ps1:448:                catch { $false }
script/synology-agent-script.ps1:449:            }
script/synology-agent-script.ps1:450:    $hits | Select-Object -ExpandProperty FullName
script/synology-agent-script.ps1:451:}
script/synology-agent-script.ps1:453:function Do-MemoryUpdateIndex {
script/synology-agent-script.ps1:454:    $dir = Get-AnyMemoryDir
script/synology-agent-script.ps1:455:    $indexPath = Join-Path $dir 'MEMORY.md'
script/synology-agent-script.ps1:456:    if (-not (Test-Path $indexPath)) { throw "MEMORY.md not found at $indexPath" }
script/synology-agent-script.ps1:457:    $lines = [IO.File]::ReadAllLines($indexPath, [Text.Encoding]::UTF8)
script/synology-agent-script.ps1:458:    $pattern = '\[' + [regex]::Escape($Slug) + '\]'
script/synology-agent-script.ps1:459:    $found = $false
script/synology-agent-script.ps1:460:    for ($i = 0; $i -lt $lines.Length; $i++) {
script/synology-agent-script.ps1:461:        if ($lines[$i] -match $pattern) {
script/synology-agent-script.ps1:462:            $lines[$i] = $Line
script/synology-agent-script.ps1:463:            $found = $true
script/synology-agent-script.ps1:464:            break
script/synology-agent-script.ps1:465:        }
script/synology-agent-script.ps1:466:    }
script/synology-agent-script.ps1:467:    if (-not $found) {
script/synology-agent-script.ps1:468:        $list = [System.Collections.Generic.List[string]]$lines
script/synology-agent-script.ps1:469:        $list.Add($Line)
script/synology-agent-script.ps1:470:        $lines = $list.ToArray()
script/synology-agent-script.ps1:471:    }
script/synology-agent-script.ps1:472:    [IO.File]::WriteAllLines($indexPath, $lines, [Text.UTF8Encoding]::new($false))
script/synology-agent-script.ps1:473:    Write-Host "MEMORY.md updated (slug: $Slug)"
script/synology-agent-script.ps1:474:}
script/synology-agent-script.ps1:476:# -- archive-move action (local folder -> NAS network share, plain file copy) --------
script/synology-agent-script.ps1:478:function Test-CwdInsideTargetPath {
script/synology-agent-script.ps1:479:    # Pure path comparison, no filesystem mutation -- independently unit-testable.
script/synology-agent-script.ps1:480:    # Any process (including the invoking shell itself) whose cwd equals or sits inside
script/synology-agent-script.ps1:481:    # TargetPath holds an implicit Windows handle on that directory tree, which later
script/synology-agent-script.ps1:482:    # makes Remove-Item -Recurse -Force fail with an opaque "item in use" .NET exception.
script/synology-agent-script.ps1:483:    param([Parameter(Mandatory)][string]$TargetPath)
script/synology-agent-script.ps1:484:    $target = (Resolve-Path -LiteralPath $TargetPath).Path.TrimEnd('\')
script/synology-agent-script.ps1:485:    $cwd = (Get-Location).Path.TrimEnd('\')
script/synology-agent-script.ps1:486:    if ($cwd.Equals($target, [StringComparison]::OrdinalIgnoreCase)) { return $true }
script/synology-agent-script.ps1:487:    return $cwd.StartsWith("$target\", [StringComparison]::OrdinalIgnoreCase)
script/synology-agent-script.ps1:488:}
script/synology-agent-script.ps1:490:function Do-ArchiveMove {
script/synology-agent-script.ps1:491:    # Single "move" action: compress -> copy to share -> verify SHA256 -> delete local
script/synology-agent-script.ps1:492:    # original + local zip. Only on a verified hash match does it delete anything; on
script/synology-agent-script.ps1:493:    # mismatch it throws and leaves both the original folder and the local zip in place.
script/synology-agent-script.ps1:494:    # Deliberately not split into "this script archives / user deletes by hand" -- a
script/synology-agent-script.ps1:495:    # user-directed single "move" should complete as one call. No synology-git-backend.ps1
script/synology-agent-script.ps1:496:    # involvement: the destination is a plain UNC network share, not a git-tracked path.
script/synology-agent-script.ps1:497:    if (-not (Test-Path -LiteralPath $LocalPath -PathType Container)) {
script/synology-agent-script.ps1:498:        throw "LocalPath not found or not a directory: $LocalPath"
script/synology-agent-script.ps1:499:    }
script/synology-agent-script.ps1:500:    if (Test-CwdInsideTargetPath -TargetPath $LocalPath) {
script/synology-agent-script.ps1:501:        throw "Current working directory is inside or equal to LocalPath ($LocalPath); Windows holds an implicit file handle on it from the calling process, which would make the later Remove-Item fail with an opaque 'item in use' error. cd out of $LocalPath (e.g. to its parent directory) and retry."
script/synology-agent-script.ps1:502:    }
script/synology-agent-script.ps1:503:    $cfg = Get-Config -Path $ConfigPath
script/synology-agent-script.ps1:504:    $destRoot = if ($DestShare) { $DestShare } else { $cfg.archiveShareRoot }
script/synology-agent-script.ps1:505:    if ([string]::IsNullOrWhiteSpace($destRoot)) {
script/synology-agent-script.ps1:506:        throw "No archive destination: config 'archiveShareRoot' is empty and -DestShare was not given. Set archiveShareRoot in the config file or pass -DestShare <path>."
script/synology-agent-script.ps1:507:    }
script/synology-agent-script.ps1:508:    if (-not (Test-Path -LiteralPath $destRoot)) {
script/synology-agent-script.ps1:509:        throw "Destination share not reachable: $destRoot"
script/synology-agent-script.ps1:510:    }
script/synology-agent-script.ps1:512:    $leaf = Split-Path $LocalPath -Leaf
script/synology-agent-script.ps1:513:    $parent = Split-Path $LocalPath -Parent
script/synology-agent-script.ps1:514:    $zipPath = Join-Path $parent "$leaf.zip"
script/synology-agent-script.ps1:515:    if (Test-Path -LiteralPath $zipPath) { Remove-Item -LiteralPath $zipPath -Force }
script/synology-agent-script.ps1:516:    Compress-Archive -Path $LocalPath -DestinationPath $zipPath -CompressionLevel Optimal
script/synology-agent-script.ps1:518:    $destZip = Join-Path $destRoot "$leaf.zip"
script/synology-agent-script.ps1:519:    Copy-Item -LiteralPath $zipPath -Destination $destZip -Force
script/synology-agent-script.ps1:521:    $srcHash = (Get-FileHash -LiteralPath $zipPath -Algorithm SHA256).Hash
script/synology-agent-script.ps1:522:    $dstHash = (Get-FileHash -LiteralPath $destZip -Algorithm SHA256).Hash
script/synology-agent-script.ps1:523:    if ($srcHash -ne $dstHash) {
script/synology-agent-script.ps1:524:        throw "Hash mismatch after copy (src=$srcHash dst=$dstHash) -- local original and local zip NOT removed; left in place at $LocalPath and $zipPath for inspection"
script/synology-agent-script.ps1:525:    }
script/synology-agent-script.ps1:527:    Remove-Item -LiteralPath $LocalPath -Recurse -Force
script/synology-agent-script.ps1:528:    Remove-Item -LiteralPath $zipPath -Force
script/synology-agent-script.ps1:530:    Write-Output "OK archive-move: $LocalPath -> $destZip (SHA256 $srcHash); local original folder and local zip removed"
script/synology-agent-script.ps1:531:}
script/synology-agent-script.ps1:533:# executions-audit begin
script/synology-agent-script.ps1:534:function Do-ExecutionsAudit {
script/synology-agent-script.ps1:535:    # List (default) the executions artifact directories whose name is the execution_id of a
script/synology-agent-script.ps1:536:    # COMPLETE record in _audit.log (depth 1 or 2 under -ExecutionsDir). With -Archive each
script/synology-agent-script.ps1:537:    # candidate goes through Do-ArchiveMove only (zip + SHA256-verified copy to the share);
script/synology-agent-script.ps1:538:    # this action never removes anything by itself. An existing destination zip is never
script/synology-agent-script.ps1:539:    # overwritten: the candidate is reported as SKIP-EXISTS and left in place.
script/synology-agent-script.ps1:540:    $dir = if ($ExecutionsDir) { $ExecutionsDir } else { Join-Path $env:USERPROFILE '.claude\executions' }
script/synology-agent-script.ps1:541:    if (-not (Test-Path -LiteralPath $dir -PathType Container)) {
script/synology-agent-script.ps1:542:        throw "executions-audit: executions dir not found: $dir"
script/synology-agent-script.ps1:543:    }
script/synology-agent-script.ps1:544:    $logPath = Join-Path $dir '_audit.log'
script/synology-agent-script.ps1:545:    if (-not (Test-Path -LiteralPath $logPath -PathType Leaf)) {
script/synology-agent-script.ps1:546:        throw "executions-audit: _audit.log not found in: $dir"
script/synology-agent-script.ps1:547:    }
script/synology-agent-script.ps1:548:    $ids = @{}
script/synology-agent-script.ps1:549:    foreach ($ln in [System.IO.File]::ReadAllLines($logPath)) {
script/synology-agent-script.ps1:550:        $cols = $ln -split "`t"
script/synology-agent-script.ps1:551:        if ($cols.Count -ge 3 -and $cols[2] -eq 'COMPLETE' -and $cols[1]) { $ids[$cols[1]] = $true }
script/synology-agent-script.ps1:552:    }
script/synology-agent-script.ps1:553:    $cands = New-Object System.Collections.Generic.List[string]
script/synology-agent-script.ps1:554:    foreach ($d1 in @(Get-ChildItem -LiteralPath $dir -Directory)) {
script/synology-agent-script.ps1:555:        if ($ids.ContainsKey($d1.Name)) { $cands.Add($d1.FullName) }
script/synology-agent-script.ps1:556:        foreach ($d2 in @(Get-ChildItem -LiteralPath $d1.FullName -Directory)) {
script/synology-agent-script.ps1:557:            if ($ids.ContainsKey($d2.Name)) { $cands.Add($d2.FullName) }
script/synology-agent-script.ps1:558:        }
script/synology-agent-script.ps1:559:    }
script/synology-agent-script.ps1:560:    foreach ($c in $cands) { Write-Output "CANDIDATE $c" }
script/synology-agent-script.ps1:561:    $archived = 0; $skipped = 0
script/synology-agent-script.ps1:562:    if ($Archive) {
script/synology-agent-script.ps1:563:        $cfg = Get-Config -Path $ConfigPath
script/synology-agent-script.ps1:564:        $root = if ($DestShare) { $DestShare } else { $cfg.archiveShareRoot }
script/synology-agent-script.ps1:565:        if ([string]::IsNullOrWhiteSpace($root)) {
script/synology-agent-script.ps1:566:            throw "executions-audit: no archive destination: pass -DestShare or set archiveShareRoot in the config"
script/synology-agent-script.ps1:567:        }
script/synology-agent-script.ps1:568:        foreach ($c in $cands) {
script/synology-agent-script.ps1:569:            $parentName = Split-Path (Split-Path $c -Parent) -Leaf
script/synology-agent-script.ps1:570:            $sub = Join-Path $root $parentName
script/synology-agent-script.ps1:571:            $zip = Join-Path $sub ((Split-Path $c -Leaf) + '.zip')
script/synology-agent-script.ps1:572:            if (Test-Path -LiteralPath $zip) {
script/synology-agent-script.ps1:573:                Write-Output "SKIP-EXISTS $c"
script/synology-agent-script.ps1:574:                $skipped++
script/synology-agent-script.ps1:575:                continue
script/synology-agent-script.ps1:576:            }
script/synology-agent-script.ps1:577:            New-Item -ItemType Directory -Path $sub -Force | Out-Null
script/synology-agent-script.ps1:578:            $script:LocalPath = $c
script/synology-agent-script.ps1:579:            $script:DestShare = $sub
script/synology-agent-script.ps1:580:            Do-ArchiveMove | Out-Null
script/synology-agent-script.ps1:581:            $archived++
script/synology-agent-script.ps1:582:        }
script/synology-agent-script.ps1:583:        Write-Output "EXECUTIONS-AUDIT complete=$($ids.Count) candidates=$($cands.Count) archived=$archived skipped=$skipped"
script/synology-agent-script.ps1:584:    } else {
script/synology-agent-script.ps1:585:        Write-Output "EXECUTIONS-AUDIT complete=$($ids.Count) candidates=$($cands.Count)"
script/synology-agent-script.ps1:586:    }
script/synology-agent-script.ps1:587:}
script/synology-agent-script.ps1:588:# executions-audit end
script/synology-agent-script.ps1:590:# -- guarded-replace action (all-or-nothing literal batch replace) ------------------
script/synology-agent-script.ps1:592:function Do-GuardedReplace {
script/synology-agent-script.ps1:593:    # Rules are literal (non-regex) find/replace with a required expected hit count.
script/synology-agent-script.ps1:594:    # Every rule's ACTUAL hit count is checked against its expected count BEFORE any
script/synology-agent-script.ps1:595:    # rule is applied; a single mismatch rejects the entire batch with nothing written.
script/synology-agent-script.ps1:596:    # This closes the class of mistake a bare global sed/regex replace invites: a
script/synology-agent-script.ps1:597:    # literal string that carries two different semantics in the same file (e.g. a
script/synology-agent-script.ps1:598:    # current index entry vs. an unrelated historical narrative reference) silently
script/synology-agent-script.ps1:599:    # gets touched in both places because nothing ever checked how many places matched.
script/synology-agent-script.ps1:600:    if (-not $LocalFile) { throw "guarded-replace requires -LocalFile" }
script/synology-agent-script.ps1:601:    if (-not (Test-Path -LiteralPath $LocalFile -PathType Leaf)) {
script/synology-agent-script.ps1:602:        throw "LocalFile not found: $LocalFile"
script/synology-agent-script.ps1:603:    }
script/synology-agent-script.ps1:604:    if (-not $RulesJson -and -not $RulesFile) {
script/synology-agent-script.ps1:605:        throw "guarded-replace requires either -RulesJson (inline) or -RulesFile (path to a JSON rules file)"
script/synology-agent-script.ps1:606:    }
script/synology-agent-script.ps1:608:    $rulesText = if ($RulesJson) {
script/synology-agent-script.ps1:609:        $RulesJson
script/synology-agent-script.ps1:610:    } else {
script/synology-agent-script.ps1:611:        if (-not (Test-Path -LiteralPath $RulesFile -PathType Leaf)) { throw "RulesFile not found: $RulesFile" }
script/synology-agent-script.ps1:612:        [IO.File]::ReadAllText($RulesFile, [Text.Encoding]::UTF8)
script/synology-agent-script.ps1:613:    }
script/synology-agent-script.ps1:615:    # NOTE: must call ConvertFrom-Json with -InputObject, NOT piped ($rulesText | ConvertFrom-Json).
script/synology-agent-script.ps1:616:    # The piped form was observed (2026-10-02, this action's own smoke test) to hand back a
script/synology-agent-script.ps1:617:    # multi-element JSON array as a single un-enumerated pipeline object, so a later @() wrap
script/synology-agent-script.ps1:618:    # produced a 1-element array whose only element was itself the real array -- $rules.Count
script/synology-agent-script.ps1:619:    # read 1 regardless of the actual rule count, and property access on that mis-wrapped
script/synology-agent-script.ps1:620:    # element silently space-joined values across rules. Calling with -InputObject avoids
script/synology-agent-script.ps1:621:    # whatever pipeline-enumeration path causes that and returns a properly countable array.
script/synology-agent-script.ps1:622:    $parsedRules = ConvertFrom-Json -InputObject $rulesText
script/synology-agent-script.ps1:623:    $rules = @($parsedRules)
script/synology-agent-script.ps1:624:    if ($rules.Count -eq 0) { throw "No rules parsed -- expected a JSON array of {Find, Replace, Count} objects" }
script/synology-agent-script.ps1:626:    $content = [IO.File]::ReadAllText($LocalFile, [Text.Encoding]::UTF8)
script/synology-agent-script.ps1:628:    $mismatches = [System.Collections.Generic.List[string]]::new()
script/synology-agent-script.ps1:629:    foreach ($rule in $rules) {
script/synology-agent-script.ps1:630:        if (-not $rule.Find) { throw "Each rule needs a non-empty 'Find' field" }
script/synology-agent-script.ps1:631:        if ($null -eq $rule.Count) { throw "Each rule needs an integer 'Count' field (the expected hit count)" }
script/synology-agent-script.ps1:632:        $actual = ([regex]::Matches($content, [regex]::Escape([string]$rule.Find))).Count
script/synology-agent-script.ps1:633:        $expected = [int]$rule.Count
script/synology-agent-script.ps1:634:        if ($actual -ne $expected) {
script/synology-agent-script.ps1:635:            $mismatches.Add("Find='$($rule.Find)' expected=$expected actual=$actual")
script/synology-agent-script.ps1:636:        }
script/synology-agent-script.ps1:637:    }
script/synology-agent-script.ps1:639:    if ($mismatches.Count -gt 0) {
script/synology-agent-script.ps1:640:        Write-Output "REJECTED guarded-replace: $($mismatches.Count) of $($rules.Count) rule(s) have a hit-count mismatch -- no changes applied (all-or-nothing):"
script/synology-agent-script.ps1:641:        foreach ($m in $mismatches) { Write-Output "  - $m" }
script/synology-agent-script.ps1:642:        exit 1
script/synology-agent-script.ps1:643:    }
script/synology-agent-script.ps1:645:    foreach ($rule in $rules) {
script/synology-agent-script.ps1:646:        $content = $content.Replace([string]$rule.Find, [string]$rule.Replace)
script/synology-agent-script.ps1:647:    }
script/synology-agent-script.ps1:649:    [IO.File]::WriteAllText($LocalFile, $content, [Text.UTF8Encoding]::new($false))
script/synology-agent-script.ps1:650:    Write-Output "OK guarded-replace: $($rules.Count) rule(s) applied to $LocalFile (all hit-counts matched expectations)"
script/synology-agent-script.ps1:651:}
script/synology-agent-script.ps1:654:# -- git-sync-status action ---------------------------------------------------------
script/synology-agent-script.ps1:656:function Get-LocalGitLeg {
script/synology-agent-script.ps1:657:    # Local-clone-vs-NAS leg: pure local git ops against ClonePath (its 'origin'
script/synology-agent-script.ps1:658:    # remote is expected to point at the NAS working tree). When ClonePath has
script/synology-agent-script.ps1:659:    # no usable clone, reports that condition instead of throwing.
script/synology-agent-script.ps1:660:    param([string]$ClonePath, [string]$Branch)
script/synology-agent-script.ps1:662:    if (-not $ClonePath -or -not (Test-Path (Join-Path $ClonePath '.git'))) {
script/synology-agent-script.ps1:663:        return [ordered]@{
script/synology-agent-script.ps1:664:            has_clone   = $false
script/synology-agent-script.ps1:665:            dirty       = $false
script/synology-agent-script.ps1:666:            dirty_files = @()
script/synology-agent-script.ps1:667:            head_sha    = ''
script/synology-agent-script.ps1:668:            ahead       = 0
script/synology-agent-script.ps1:669:            behind      = 0
script/synology-agent-script.ps1:670:        }
script/synology-agent-script.ps1:671:    }
script/synology-agent-script.ps1:673:    Push-Location $ClonePath
script/synology-agent-script.ps1:674:    try {
script/synology-agent-script.ps1:675:        $prevEAP = $ErrorActionPreference
script/synology-agent-script.ps1:676:        $ErrorActionPreference = 'Continue'
script/synology-agent-script.ps1:677:        try { & git fetch -q origin $Branch 2>&1 | Out-Null } finally { $ErrorActionPreference = $prevEAP }
script/synology-agent-script.ps1:679:        $statusLines = @(& git status --porcelain | Where-Object { $_ -ne '' })
script/synology-agent-script.ps1:680:        $headSha = (& git rev-parse HEAD | Select-Object -Last 1)
script/synology-agent-script.ps1:681:        $countLine = (& git rev-list --left-right --count 'HEAD...FETCH_HEAD' | Select-Object -Last 1)
script/synology-agent-script.ps1:682:        $ahead = 0; $behind = 0
script/synology-agent-script.ps1:683:        if ($countLine -match '^(\d+)\s+(\d+)$') {
script/synology-agent-script.ps1:684:            $ahead  = [int]$Matches[1]
script/synology-agent-script.ps1:685:            $behind = [int]$Matches[2]
script/synology-agent-script.ps1:686:        }
script/synology-agent-script.ps1:688:        return [ordered]@{
script/synology-agent-script.ps1:689:            has_clone   = $true
script/synology-agent-script.ps1:690:            dirty       = ($statusLines.Count -gt 0)
script/synology-agent-script.ps1:691:            dirty_files = $statusLines
script/synology-agent-script.ps1:692:            head_sha    = $headSha
script/synology-agent-script.ps1:693:            ahead       = $ahead
script/synology-agent-script.ps1:694:            behind      = $behind
script/synology-agent-script.ps1:695:        }
script/synology-agent-script.ps1:696:    } finally { Pop-Location }
script/synology-agent-script.ps1:697:}
script/synology-agent-script.ps1:699:function Get-NasLeg {
script/synology-agent-script.ps1:700:    # NAS leg via synology-git-backend.ps1's nas-rev-sync action (single SSH round
script/synology-agent-script.ps1:701:    # trip). RemoteRoot must be a POSIX path on the remote host (nas-rev-sync runs
script/synology-agent-script.ps1:702:    # `cd $RemoteRoot` on Linux) -- a non-POSIX RemoteRoot (e.g. a local Windows test
script/synology-agent-script.ps1:703:    # fixture path) short-circuits without attempting SSH, so local-only tests of
script/synology-agent-script.ps1:704:    # the local-clone leg never depend on network reachability. Any other failure
script/synology-agent-script.ps1:705:    # (unreachable host, path not found) degrades to reachable=false rather than
script/synology-agent-script.ps1:706:    # throwing, so an unreachable NAS doesn't abort the whole classification.
script/synology-agent-script.ps1:707:    param([string]$RemoteRoot, [string]$Branch)
script/synology-agent-script.ps1:709:    if (-not $RemoteRoot -or $RemoteRoot -notmatch '^/') {
script/synology-agent-script.ps1:710:        # Not silent for the known Git Bash (MSYS) rewrite of a POSIX path (v1.3.4): same output as an
script/synology-agent-script.ps1:711:        # unreachable NAS otherwise, which took several calls to diagnose. Other non-POSIX values
script/synology-agent-script.ps1:712:        # (local Windows test fixtures) stay quiet. stderr + ASCII so a JSON stdout is never polluted.
script/synology-agent-script.ps1:713:        if ($RemoteRoot -match '(?i)^[A-Za-z]:[\\/](Program Files( \(x86\))?[\\/]Git|Git|msys64|msys2|cygwin64|cygwin)[\\/]') {
script/synology-agent-script.ps1:714:            [Console]::Error.WriteLine("git-sync: RemoteRoot '$RemoteRoot' is not a POSIX path (Git Bash rewrote it); NAS leg skipped, reporting NAS_UNREACHABLE. Set MSYS_NO_PATHCONV=1 or pass a leading '//' (e.g. //home/jenkins/repo).")
script/synology-agent-script.ps1:715:        }
script/synology-agent-script.ps1:716:        return [ordered]@{ reachable = $false; dirty = $false; dirty_files = @(); head_sha = ''; upstream_sha = ''; ahead = 0; behind = 0 }
script/synology-agent-script.ps1:717:    }
script/synology-agent-script.ps1:719:    try {
script/synology-agent-script.ps1:720:        $raw = Invoke-Backend @{ Action = 'nas-rev-sync'; BranchName = $Branch; RemoteRoot = $RemoteRoot }
script/synology-agent-script.ps1:721:        $parsed = $raw | ConvertFrom-Json
script/synology-agent-script.ps1:722:        return [ordered]@{
script/synology-agent-script.ps1:723:            reachable   = $true
script/synology-agent-script.ps1:724:            dirty       = [bool]$parsed.dirty
script/synology-agent-script.ps1:725:            dirty_files = @($parsed.dirty_files)
script/synology-agent-script.ps1:726:            head_sha    = [string]$parsed.head_sha
script/synology-agent-script.ps1:727:            upstream_sha = [string]$parsed.upstream_sha
script/synology-agent-script.ps1:728:            ahead       = [int]$parsed.ahead
script/synology-agent-script.ps1:729:            behind      = [int]$parsed.behind
script/synology-agent-script.ps1:730:        }
script/synology-agent-script.ps1:731:    } catch {
script/synology-agent-script.ps1:732:        return [ordered]@{ reachable = $false; dirty = $false; dirty_files = @(); head_sha = ''; upstream_sha = ''; ahead = 0; behind = 0 }
script/synology-agent-script.ps1:733:    }
script/synology-agent-script.ps1:734:}
script/synology-agent-script.ps1:736:function Assert-UploadBaseIsRealTip {
script/synology-agent-script.ps1:737:    # v1.3.9: the upload base (-BaseCommit) comes from the local origin/<branch>. When the clone's origin is the NAS
script/synology-agent-script.ps1:738:    # main tree that ref is only the main tree's copy of upstream and can lag it, so the base is compared with the real
script/synology-agent-script.ps1:739:    # upstream tip the NAS leg reports (nas-rev-sync upstream_sha). A tip that cannot be obtained fails closed.
script/synology-agent-script.ps1:740:    param([string]$BaseCommit, [string]$Branch, $NasLeg)
script/synology-agent-script.ps1:742:    $unverifiable = [string]([char]0x4E0A) + [char]0x6E38 + [char]0x7121 + [char]0x6CD5 + [char]0x9A57 + [char]0x8B49
script/synology-agent-script.ps1:743:    $tip = if ($NasLeg -and $NasLeg.reachable) { [string]$NasLeg.upstream_sha } else { '' }
script/synology-agent-script.ps1:744:    if ($tip -notmatch '^[0-9a-f]{40}$') {
script/synology-agent-script.ps1:745:        Stop-UploadPrecheck 'UPSTREAM_TIP_UNVERIFIABLE' "git-sync-upload-ahead: $unverifiable -- the real upstream tip of $Branch could not be read from the NAS leg; nothing was uploaded."
script/synology-agent-script.ps1:746:    }
script/synology-agent-script.ps1:747:    if ($BaseCommit -eq $tip) { return }
script/synology-agent-script.ps1:748:    $mainHead = [string]$NasLeg.head_sha
script/synology-agent-script.ps1:749:    if ($mainHead -eq $tip) {
script/synology-agent-script.ps1:750:        Stop-UploadPrecheck 'UPLOAD_BASE_BEHIND' "git-sync-upload-ahead: origin/$Branch ($BaseCommit) is behind the real upstream tip $tip, which the NAS main tree already has; nothing was uploaded. Run git fetch origin, then retry."
script/synology-agent-script.ps1:751:    }
script/synology-agent-script.ps1:752:    $ahead = 0
script/synology-agent-script.ps1:753:    if ($NasLeg.Contains('ahead')) { $ahead = [int]$NasLeg.ahead }
script/synology-agent-script.ps1:754:    if ($ahead -gt 0) {
script/synology-agent-script.ps1:755:        Stop-UploadPrecheck 'NAS_NOT_PUSHED_TO_UPSTREAM' "git-sync-upload-ahead: NOT PUSHED TO UPSTREAM -- the NAS main tree holds commits the real upstream tip $tip does not; run verify-published on the main tree before uploading. Nothing was uploaded."
script/synology-agent-script.ps1:756:    }
script/synology-agent-script.ps1:757:    Stop-UploadPrecheck 'MAIN_TREE_LAGS_UPSTREAM' "git-sync-upload-ahead: MAIN TREE LAGS UPSTREAM -- origin/$Branch ($BaseCommit) is not the real upstream tip $tip. Run merge-ff -BranchName origin/$Branch, then git fetch origin and retry; nothing was uploaded."
script/synology-agent-script.ps1:758:}
script/synology-agent-script.ps1:760:function Get-SyncClassification {
script/synology-agent-script.ps1:761:    # Pure combinator, no I/O -- unit-testable directly (see tests/git-sync-status.tests.ps1
script/synology-agent-script.ps1:762:    # -Only six-way). Local leg's ahead/behind already measures local-vs-NAS directly
script/synology-agent-script.ps1:763:    # (Leg A fetches origin, which points at the NAS working tree), so it alone drives
script/synology-agent-script.ps1:764:    # the ahead/behind axis; the NAS leg contributes only its own dirty flag (DIRTY
script/synology-agent-script.ps1:765:    # takes precedence over ahead/behind, per item statement). NAS_UNREACHABLE is
script/synology-agent-script.ps1:766:    # checked after DIRTY (DIRTY still wins) and before the ahead/behind axis,
script/synology-agent-script.ps1:767:    # since that axis's correctness depends on NAS leg confirmation.
script/synology-agent-script.ps1:768:    param($Local, $Nas)
script/synology-agent-script.ps1:770:    if (-not $Local.has_clone) { return 'NO_LOCAL_CLONE' }
script/synology-agent-script.ps1:771:    if ($Local.dirty -or $Nas.dirty) { return 'DIRTY' }
script/synology-agent-script.ps1:772:    if (-not $Nas.reachable) { return 'NAS_UNREACHABLE' }
script/synology-agent-script.ps1:773:    if ($Local.ahead -gt 0 -and $Local.behind -gt 0) { return 'DIVERGED' }
script/synology-agent-script.ps1:774:    if ($Local.ahead -gt 0) { return 'LOCAL_AHEAD' }
script/synology-agent-script.ps1:775:    if ($Local.behind -gt 0) { return 'LOCAL_BEHIND' }
script/synology-agent-script.ps1:776:    return 'OK'
script/synology-agent-script.ps1:777:}
script/synology-agent-script.ps1:779:function Do-GitSyncStatus {
script/synology-agent-script.ps1:780:    if (-not $RepoName)   { throw "-RepoName required" }
script/synology-agent-script.ps1:781:    if (-not $ClonePath)  { throw "-ClonePath required" }
script/synology-agent-script.ps1:782:    if (-not $RemoteRoot) { throw "-RemoteRoot required" }
script/synology-agent-script.ps1:783:    if (-not $Branch)     { throw "-Branch required" }
script/synology-agent-script.ps1:785:    $localLeg = Get-LocalGitLeg -ClonePath $ClonePath -Branch $Branch
script/synology-agent-script.ps1:786:    $nasLeg = Get-NasLeg -RemoteRoot $RemoteRoot -Branch $Branch
script/synology-agent-script.ps1:787:    $classification = Get-SyncClassification -Local $localLeg -Nas $nasLeg
script/synology-agent-script.ps1:789:    $result = [ordered]@{
script/synology-agent-script.ps1:790:        repo_name      = $RepoName
script/synology-agent-script.ps1:791:        branch         = $Branch
script/synology-agent-script.ps1:792:        classification = $classification
script/synology-agent-script.ps1:793:        local          = $localLeg
script/synology-agent-script.ps1:794:        nas            = $nasLeg
script/synology-agent-script.ps1:795:    }
script/synology-agent-script.ps1:797:    if ($JsonOut) {
script/synology-agent-script.ps1:798:        Write-Output ($result | ConvertTo-Json -Compress -Depth 6)
script/synology-agent-script.ps1:799:    } else {
script/synology-agent-script.ps1:800:        Write-Output "=== git-sync-status: $RepoName ($Branch) ==="
script/synology-agent-script.ps1:801:        if (-not $localLeg.has_clone) {
script/synology-agent-script.ps1:802:            Write-Output "local clone: NOT FOUND at $ClonePath"
script/synology-agent-script.ps1:803:        } else {
script/synology-agent-script.ps1:804:            Write-Output "classification: $classification"
script/synology-agent-script.ps1:805:            Write-Output "local: dirty=$($localLeg.dirty) ahead=$($localLeg.ahead) behind=$($localLeg.behind) head=$($localLeg.head_sha)"
script/synology-agent-script.ps1:806:            Write-Output "nas:   reachable=$($nasLeg.reachable) dirty=$($nasLeg.dirty) head=$($nasLeg.head_sha)"
script/synology-agent-script.ps1:807:        }
script/synology-agent-script.ps1:808:    }
script/synology-agent-script.ps1:809:}
script/synology-agent-script.ps1:811:# -- git-sync-ff action -------------------------------------------------------------
script/synology-agent-script.ps1:813:function Do-GitSyncFf {
script/synology-agent-script.ps1:814:    # LOCAL_BEHIND convergence: fetch the NAS ref and fast-forward the local
script/synology-agent-script.ps1:815:    # branch onto it. --ff-only refuses (no-op, no repo mutation) when the
script/synology-agent-script.ps1:816:    # local side has diverged -- that refusal path is completed by item-002.
script/synology-agent-script.ps1:817:    if (-not $RepoName)  { throw "-RepoName required" }
script/synology-agent-script.ps1:818:    if (-not $ClonePath) { throw "-ClonePath required" }
script/synology-agent-script.ps1:819:    if (-not $Branch)    { throw "-Branch required" }
script/synology-agent-script.ps1:821:    Push-Location $ClonePath
script/synology-agent-script.ps1:822:    try {
script/synology-agent-script.ps1:823:        $prevEAP = $ErrorActionPreference
script/synology-agent-script.ps1:824:        $ErrorActionPreference = 'Continue'
script/synology-agent-script.ps1:825:        try { & git fetch -q origin $Branch 2>&1 | Out-Null } finally { $ErrorActionPreference = $prevEAP }
script/synology-agent-script.ps1:827:        $prevEAP = $ErrorActionPreference
script/synology-agent-script.ps1:828:        $ErrorActionPreference = 'Continue'
script/synology-agent-script.ps1:829:        try { & git merge --ff-only FETCH_HEAD 2>&1 | Out-Null } finally { $ErrorActionPreference = $prevEAP }
script/synology-agent-script.ps1:831:        if ($LASTEXITCODE -ne 0) {
script/synology-agent-script.ps1:832:            $statusLines = @(& git status --porcelain | Where-Object { $_ -ne '' })
script/synology-agent-script.ps1:833:            $localOnly   = @(& git log --oneline 'FETCH_HEAD..HEAD')
script/synology-agent-script.ps1:834:            $nasOnly     = @(& git log --oneline 'HEAD..FETCH_HEAD')
script/synology-agent-script.ps1:835:            $result = [ordered]@{
script/synology-agent-script.ps1:836:                ok                 = $false
script/synology-agent-script.ps1:837:                repo_name          = $RepoName
script/synology-agent-script.ps1:838:                branch             = $Branch
script/synology-agent-script.ps1:839:                reason             = 'not-fast-forwardable'
script/synology-agent-script.ps1:840:                status_porcelain   = $statusLines
script/synology-agent-script.ps1:841:                local_only_commits = $localOnly
script/synology-agent-script.ps1:842:                nas_only_commits   = $nasOnly
script/synology-agent-script.ps1:843:                message            = "fast-forward not possible for $RepoName ($Branch) -- local has diverged"
script/synology-agent-script.ps1:844:            }
script/synology-agent-script.ps1:845:            Write-Output ($result | ConvertTo-Json -Compress -Depth 5)
script/synology-agent-script.ps1:846:            return
script/synology-agent-script.ps1:847:        }
script/synology-agent-script.ps1:849:        $headSha = (& git rev-parse HEAD | Select-Object -Last 1)
script/synology-agent-script.ps1:850:        $result = [ordered]@{
script/synology-agent-script.ps1:851:            ok        = $true
script/synology-agent-script.ps1:852:            repo_name = $RepoName
script/synology-agent-script.ps1:853:            branch    = $Branch
script/synology-agent-script.ps1:854:            head_sha  = $headSha
script/synology-agent-script.ps1:855:            message   = "fast-forwarded $RepoName ($Branch) to $headSha"
script/synology-agent-script.ps1:856:        }
script/synology-agent-script.ps1:857:        Write-Output ($result | ConvertTo-Json -Compress)
script/synology-agent-script.ps1:858:    } finally { Pop-Location }
script/synology-agent-script.ps1:859:}
script/synology-agent-script.ps1:861:# -- shared backup-branch helper -----------------------------------------------------
script/synology-agent-script.ps1:863:function New-SyncBackupBranch {
script/synology-agent-script.ps1:864:    # Creates a timestamped backup/pre-sync-<yyyyMMdd-HHmmss> branch at -AtCommit
script/synology-agent-script.ps1:865:    # (preserving the pre-sync state under a recoverable name), then re-points
script/synology-agent-script.ps1:866:    # -Branch onto -TargetRef via checkout -B. Single reusable sequence -- callers
script/synology-agent-script.ps1:867:    # (git-sync-test-merge's align path, and future branches) must call this rather
script/synology-agent-script.ps1:868:    # than inlining the branch+checkout -B pair themselves.
script/synology-agent-script.ps1:869:    param(
script/synology-agent-script.ps1:870:        [Parameter(Mandatory)][string]$ClonePath,
script/synology-agent-script.ps1:871:        [Parameter(Mandatory)][string]$AtCommit,
script/synology-agent-script.ps1:872:        [Parameter(Mandatory)][string]$TargetRef,
script/synology-agent-script.ps1:873:        [Parameter(Mandatory)][string]$Branch
script/synology-agent-script.ps1:874:    )
script/synology-agent-script.ps1:876:    Push-Location $ClonePath
script/synology-agent-script.ps1:877:    try {
script/synology-agent-script.ps1:878:        $stamp = (Get-Date).ToUniversalTime().ToString('yyyyMMdd-HHmmss')
script/synology-agent-script.ps1:879:        $backupBranch = "backup/pre-sync-$stamp"
script/synology-agent-script.ps1:881:        $prevEAP = $ErrorActionPreference
script/synology-agent-script.ps1:882:        $ErrorActionPreference = 'Continue'
script/synology-agent-script.ps1:883:        try { & git branch $backupBranch $AtCommit 2>&1 | Out-Null } finally { $ErrorActionPreference = $prevEAP }
script/synology-agent-script.ps1:884:        if ($LASTEXITCODE -ne 0) { throw "New-SyncBackupBranch: failed to create backup branch $backupBranch at $AtCommit" }
script/synology-agent-script.ps1:886:        $prevEAP = $ErrorActionPreference
script/synology-agent-script.ps1:887:        $ErrorActionPreference = 'Continue'
script/synology-agent-script.ps1:888:        try { & git checkout -q -B $Branch $TargetRef 2>&1 | Out-Null } finally { $ErrorActionPreference = $prevEAP }
script/synology-agent-script.ps1:889:        if ($LASTEXITCODE -ne 0) { throw "New-SyncBackupBranch: failed to checkout -B $Branch $TargetRef" }
script/synology-agent-script.ps1:891:        return [ordered]@{
script/synology-agent-script.ps1:892:            backup_branch = $backupBranch
script/synology-agent-script.ps1:893:            branch        = $Branch
script/synology-agent-script.ps1:894:            target_ref    = $TargetRef
script/synology-agent-script.ps1:895:            at_commit     = $AtCommit
script/synology-agent-script.ps1:896:        }
script/synology-agent-script.ps1:897:    } finally { Pop-Location }
script/synology-agent-script.ps1:898:}
script/synology-agent-script.ps1:900:# -- git-sync-test-merge action -------------------------------------------------------
script/synology-agent-script.ps1:902:function Do-GitSyncTestMerge {
script/synology-agent-script.ps1:903:    # DIVERGED recoverability probe: fetch the NAS ref and trial-merge it (no
script/synology-agent-script.ps1:904:    # commit, no fast-forward) to see what a real merge WOULD produce, without
script/synology-agent-script.ps1:905:    # touching the real history.
script/synology-agent-script.ps1:906:    #   - real content conflict               -> abort, report conflicted files +
script/synology-agent-script.ps1:907:    #                                             both-side commit summaries (item-003)
script/synology-agent-script.ps1:908:    #   - no conflict, merged tree == NAS tree -> abort, then back up + align onto
script/synology-agent-script.ps1:909:    #                                             the NAS ref via New-SyncBackupBranch (item-004)
script/synology-agent-script.ps1:910:    #   - no conflict, merged tree != NAS tree -> treat like a conflict: abort,
script/synology-agent-script.ps1:911:    #                                             stop-and-report, no auto-alignment (item-005)
script/synology-agent-script.ps1:912:    if (-not $RepoName)  { throw "-RepoName required" }
script/synology-agent-script.ps1:913:    if (-not $ClonePath) { throw "-ClonePath required" }
script/synology-agent-script.ps1:914:    if (-not $Branch)    { throw "-Branch required" }
script/synology-agent-script.ps1:916:    Push-Location $ClonePath
script/synology-agent-script.ps1:917:    try {
script/synology-agent-script.ps1:918:        $prevEAP = $ErrorActionPreference
script/synology-agent-script.ps1:919:        $ErrorActionPreference = 'Continue'
script/synology-agent-script.ps1:920:        try { & git fetch -q origin $Branch 2>&1 | Out-Null } finally { $ErrorActionPreference = $prevEAP }
script/synology-agent-script.ps1:922:        $preMergeHead = (& git rev-parse HEAD | Select-Object -Last 1)
script/synology-agent-script.ps1:924:        $prevEAP = $ErrorActionPreference
script/synology-agent-script.ps1:925:        $ErrorActionPreference = 'Continue'
script/synology-agent-script.ps1:926:        try { & git merge --no-commit --no-ff FETCH_HEAD 2>&1 | Out-Null } finally { $ErrorActionPreference = $prevEAP }
script/synology-agent-script.ps1:928:        $conflicted = @(& git diff --name-only --diff-filter=U | Where-Object { $_ -ne '' })
script/synology-agent-script.ps1:930:        if ($conflicted.Count -gt 0) {
script/synology-agent-script.ps1:931:            $localOnly = @(& git log --oneline 'FETCH_HEAD..HEAD')
script/synology-agent-script.ps1:932:            $nasOnly   = @(& git log --oneline 'HEAD..FETCH_HEAD')
script/synology-agent-script.ps1:934:            $prevEAP = $ErrorActionPreference
script/synology-agent-script.ps1:935:            $ErrorActionPreference = 'Continue'
script/synology-agent-script.ps1:936:            try { & git merge --abort 2>&1 | Out-Null } finally { $ErrorActionPreference = $prevEAP }
script/synology-agent-script.ps1:938:            $result = [ordered]@{
script/synology-agent-script.ps1:939:                ok                 = $false
script/synology-agent-script.ps1:940:                repo_name          = $RepoName
script/synology-agent-script.ps1:941:                branch             = $Branch
script/synology-agent-script.ps1:942:                reason             = 'conflict'
script/synology-agent-script.ps1:943:                conflicted_files   = $conflicted
script/synology-agent-script.ps1:944:                local_only_commits = $localOnly
script/synology-agent-script.ps1:945:                nas_only_commits   = $nasOnly
script/synology-agent-script.ps1:946:                message            = "merge conflict for $RepoName ($Branch) -- $($conflicted.Count) file(s) conflicted, trial merge aborted"
script/synology-agent-script.ps1:947:            }
script/synology-agent-script.ps1:948:            Write-Output ($result | ConvertTo-Json -Compress -Depth 5)
script/synology-agent-script.ps1:949:            return
script/synology-agent-script.ps1:950:        }
script/synology-agent-script.ps1:952:        # No conflict. item-004/005 decide what happens next by comparing the
script/synology-agent-script.ps1:953:        # (still-staged, uncommitted) merged tree against FETCH_HEAD's tree.
script/synology-agent-script.ps1:954:        $nasSha = (& git rev-parse FETCH_HEAD | Select-Object -Last 1)
script/synology-agent-script.ps1:955:        $diffFromNas = @(& git diff --name-status FETCH_HEAD | Where-Object { $_ -ne '' })
script/synology-agent-script.ps1:957:        if ($diffFromNas.Count -gt 0) {
script/synology-agent-script.ps1:958:            # Merged tree still differs from NAS's tree (e.g. local carries its own
script/synology-agent-script.ps1:959:            # file alongside NAS's changes) -- same stop-and-report treatment as a
script/synology-agent-script.ps1:960:            # real conflict: abort, no auto-alignment, human judgment required.
script/synology-agent-script.ps1:961:            $localOnly = @(& git log --oneline 'FETCH_HEAD..HEAD')
script/synology-agent-script.ps1:962:            $nasOnly   = @(& git log --oneline 'HEAD..FETCH_HEAD')
script/synology-agent-script.ps1:964:            $prevEAP = $ErrorActionPreference
script/synology-agent-script.ps1:965:            $ErrorActionPreference = 'Continue'
script/synology-agent-script.ps1:966:            try { & git merge --abort 2>&1 | Out-Null } finally { $ErrorActionPreference = $prevEAP }
script/synology-agent-script.ps1:968:            $result = [ordered]@{
script/synology-agent-script.ps1:969:                ok                 = $false
script/synology-agent-script.ps1:970:                repo_name          = $RepoName
script/synology-agent-script.ps1:971:                branch             = $Branch
script/synology-agent-script.ps1:972:                reason             = 'clean-but-differs'
script/synology-agent-script.ps1:973:                diff_from_nas      = $diffFromNas
script/synology-agent-script.ps1:974:                local_only_commits = $localOnly
script/synology-agent-script.ps1:975:                nas_only_commits   = $nasOnly
script/synology-agent-script.ps1:976:                message            = "merge for $RepoName ($Branch) has no conflicts but the merged tree would still differ from NAS's tree -- stopping for human judgment, no auto-alignment"
script/synology-agent-script.ps1:977:            }
script/synology-agent-script.ps1:978:            Write-Output ($result | ConvertTo-Json -Compress -Depth 5)
script/synology-agent-script.ps1:979:            return
script/synology-agent-script.ps1:980:        }
script/synology-agent-script.ps1:982:        $prevEAP = $ErrorActionPreference
script/synology-agent-script.ps1:983:        $ErrorActionPreference = 'Continue'
script/synology-agent-script.ps1:984:        try { & git merge --abort 2>&1 | Out-Null } finally { $ErrorActionPreference = $prevEAP }
script/synology-agent-script.ps1:986:        $backup = New-SyncBackupBranch -ClonePath $ClonePath -AtCommit $preMergeHead -TargetRef $nasSha -Branch $Branch
script/synology-agent-script.ps1:988:        $result = [ordered]@{
script/synology-agent-script.ps1:989:            ok            = $true
script/synology-agent-script.ps1:990:            repo_name     = $RepoName
script/synology-agent-script.ps1:991:            branch        = $Branch
script/synology-agent-script.ps1:992:            reason        = 'aligned'
script/synology-agent-script.ps1:993:            backup_branch = $backup.backup_branch
script/synology-agent-script.ps1:994:            head_sha      = $nasSha
script/synology-agent-script.ps1:995:            message       = "no conflict for $RepoName ($Branch) -- backed up pre-merge HEAD to $($backup.backup_branch) and aligned onto NAS ref $nasSha"
script/synology-agent-script.ps1:996:        }
script/synology-agent-script.ps1:997:        Write-Output ($result | ConvertTo-Json -Compress)
script/synology-agent-script.ps1:998:    } finally { Pop-Location }
script/synology-agent-script.ps1:999:}
script/synology-agent-script.ps1:1001:# -- git-sync-upload-ahead action -----------------------------------------------------
script/synology-agent-script.ps1:1003:function Get-AheadFileClassification {
script/synology-agent-script.ps1:1004:    # Classifies the locally-ahead range (origin/$Branch..HEAD) into upload
script/synology-agent-script.ps1:1005:    # paths (added/modified) vs delete paths (deleted), via a single
script/synology-agent-script.ps1:1006:    # name-status diff against the fetched origin ref. Pure read, no I/O
script/synology-agent-script.ps1:1007:    # mutation beyond the fetch itself.
script/synology-agent-script.ps1:1008:    param([string]$ClonePath, [string]$Branch)
script/synology-agent-script.ps1:1010:    Push-Location $ClonePath
script/synology-agent-script.ps1:1011:    try {
script/synology-agent-script.ps1:1012:        $prevEAP = $ErrorActionPreference
script/synology-agent-script.ps1:1013:        $ErrorActionPreference = 'Continue'
script/synology-agent-script.ps1:1014:        try { & git fetch -q origin $Branch 2>&1 | Out-Null } finally { $ErrorActionPreference = $prevEAP }
script/synology-agent-script.ps1:1015:        # Fail closed: a stale origin/<branch> would make the ancestor check in
script/synology-agent-script.ps1:1016:        # Do-GitSyncUploadAhead (which guards the always-forced upload) unreliable.
script/synology-agent-script.ps1:1017:        if ($LASTEXITCODE -ne 0) {
script/synology-agent-script.ps1:1018:            throw "git-sync-upload-ahead: git fetch origin $Branch failed (exit $LASTEXITCODE) -- cannot trust the local origin/$Branch ref, so nothing was uploaded. Fix connectivity and retry."
script/synology-agent-script.ps1:1019:        }
script/synology-agent-script.ps1:1021:        $aheadCommits = @(& git rev-list "origin/$Branch..HEAD" | Where-Object { $_ -ne '' })
script/synology-agent-script.ps1:1022:        if ($aheadCommits.Count -eq 0) {
script/synology-agent-script.ps1:1023:            return [ordered]@{ has_ahead = $false; uploads = @(); deletes = @(); commits = @() }
script/synology-agent-script.ps1:1024:        }
script/synology-agent-script.ps1:1026:        $nameStatus = @(& git diff --no-renames --name-status "origin/$Branch..HEAD" | Where-Object { $_ -ne '' })
script/synology-agent-script.ps1:1027:        $uploads = @()
script/synology-agent-script.ps1:1028:        $deletes = @()
script/synology-agent-script.ps1:1029:        foreach ($line in $nameStatus) {
script/synology-agent-script.ps1:1030:            if ($line -match '^([AMD])\s+(.+)$') {
script/synology-agent-script.ps1:1031:                if ($Matches[1] -eq 'D') { $deletes += $Matches[2] } else { $uploads += $Matches[2] }
script/synology-agent-script.ps1:1032:            }
script/synology-agent-script.ps1:1033:        }
script/synology-agent-script.ps1:1034:        return [ordered]@{ has_ahead = $true; uploads = $uploads; deletes = $deletes; commits = @($aheadCommits) }
script/synology-agent-script.ps1:1035:    } finally { Pop-Location }
script/synology-agent-script.ps1:1036:}
script/synology-agent-script.ps1:1038:function Invoke-GitIn {
script/synology-agent-script.ps1:1039:    # Runs git in $Repo, never throws; returns Out (string lines, stderr included) and Code.
script/synology-agent-script.ps1:1040:    param([string]$Repo, [string[]]$GitArgs)
script/synology-agent-script.ps1:1041:    $prevEAP = $ErrorActionPreference
script/synology-agent-script.ps1:1042:    $ErrorActionPreference = 'Continue'
script/synology-agent-script.ps1:1043:    try { $out = @(& git -C $Repo @GitArgs 2>&1); $code = $LASTEXITCODE } finally { $ErrorActionPreference = $prevEAP }
script/synology-agent-script.ps1:1044:    return [pscustomobject]@{ Out = @($out | ForEach-Object { "$_" }); Code = $code }
script/synology-agent-script.ps1:1045:}
script/synology-agent-script.ps1:1047:function Resolve-LaggingMainTree {
script/synology-agent-script.ps1:1048:    # v1.4.0: the NAS main tree is the clone's origin. After a -TempWorktree publish (and after a peer's one) it lags the real upstream,
script/synology-agent-script.ps1:1049:    # so origin/<branch> is not the real tip. When the NAS leg shows the main tree strictly behind upstream, catch it up with the
script/synology-agent-script.ps1:1050:    # backend's merge-ff -BranchName origin/<branch> (fast-forward only, no push) and fetch it again. A main tree that cannot be
script/synology-agent-script.ps1:1051:    # fast-forwarded (peer files uncommitted, refused by the backend) is reported, never reset, stashed or cleaned (SPEC 2.4).
script/synology-agent-script.ps1:1052:    # Returns ok / changed / leg / message; never throws.
script/synology-agent-script.ps1:1053:    param([string]$ClonePath, [string]$Branch, [string]$RemoteRoot, $NasLeg)
script/synology-agent-script.ps1:1055:    $sha = '^[0-9a-f]{40}$'
script/synology-agent-script.ps1:1056:    $tip = if ($NasLeg -and $NasLeg.reachable) { [string]$NasLeg.upstream_sha } else { '' }
script/synology-agent-script.ps1:1057:    $mainHead = if ($NasLeg -and $NasLeg.reachable) { [string]$NasLeg.head_sha } else { '' }
script/synology-agent-script.ps1:1058:    $ahead = 0
script/synology-agent-script.ps1:1059:    if ($NasLeg -and $NasLeg.Contains('ahead')) { $ahead = [int]$NasLeg.ahead }
script/synology-agent-script.ps1:1060:    if ($tip -notmatch $sha -or $mainHead -notmatch $sha -or $mainHead -eq $tip -or $ahead -gt 0) {
script/synology-agent-script.ps1:1061:        return [ordered]@{ ok = $true; changed = $false; leg = $NasLeg; message = '' }
script/synology-agent-script.ps1:1062:    }
script/synology-agent-script.ps1:1063:    try {
script/synology-agent-script.ps1:1064:        Invoke-Backend @{ Action = 'merge-ff'; BranchName = "origin/$Branch"; RemoteRoot = $RemoteRoot } | Out-Null
script/synology-agent-script.ps1:1065:    } catch {
script/synology-agent-script.ps1:1066:        return [ordered]@{ ok = $false; changed = $false; leg = $NasLeg; message = "main-tree-not-fast-forwarded -- MAIN TREE LAGS UPSTREAM ($mainHead is behind the real upstream tip $tip) and the backend refused merge-ff -BranchName origin/$Branch, so the NAS main tree could not be caught up. Resolve what the refusal names (for example another session's uncommitted tracked files on the NAS main tree), then retry. Refusal: $($_.Exception.Message)" }
script/synology-agent-script.ps1:1067:    }
script/synology-agent-script.ps1:1068:    $fetch = Invoke-GitIn -Repo $ClonePath -GitArgs @('fetch', '-q', 'origin', $Branch)
script/synology-agent-script.ps1:1069:    if ($fetch.Code -ne 0) {
script/synology-agent-script.ps1:1070:        return [ordered]@{ ok = $false; changed = $false; leg = $NasLeg; message = "main-tree-not-fast-forwarded -- git fetch origin $Branch failed (exit $($fetch.Code)) after the NAS main tree was fast-forwarded: $($fetch.Out -join ' ')" }
script/synology-agent-script.ps1:1071:    }
script/synology-agent-script.ps1:1072:    return [ordered]@{ ok = $true; changed = $true; leg = (Get-NasLeg -RemoteRoot $RemoteRoot -Branch $Branch); message = '' }
script/synology-agent-script.ps1:1073:}
script/synology-agent-script.ps1:1075:function Invoke-DivergedRebase {
script/synology-agent-script.ps1:1076:    # v1.4.0: the clone has diverged from origin/<branch> (its own commits plus commits it lacks). With a clean working tree the
script/synology-agent-script.ps1:1077:    # local commits are rebased onto origin/<branch> so they can be uploaded; no backup branch is opened (the rebased commits are the clone's own and are uploaded next). A dirty tree
script/synology-agent-script.ps1:1078:    # or a conflicting rebase refuses (rebase aborted, the local branch is exactly as before) and nothing is uploaded.
script/synology-agent-script.ps1:1079:    param([string]$ClonePath, [string]$Branch, [string]$RepoName)
script/synology-agent-script.ps1:1081:    $null = Invoke-GitIn -Repo $ClonePath -GitArgs @('update-index', '-q', '--refresh')
script/synology-agent-script.ps1:1082:    $dirty = @((Invoke-GitIn -Repo $ClonePath -GitArgs @('status', '--porcelain')).Out | Where-Object { $_ -ne '' })
script/synology-agent-script.ps1:1083:    if ($dirty.Count -gt 0) {
script/synology-agent-script.ps1:1084:        Stop-UploadPrecheck 'DIVERGED_DIRTY_WORKTREE' "git-sync-upload-ahead: $RepoName ($Branch) has diverged -- origin/$Branch is not an ancestor of HEAD, and the local working tree is dirty ($($dirty -join ', ')), so the local commits cannot be rebased onto origin/$Branch. Nothing was uploaded. Clean the working tree, or merge origin/$Branch into the local branch first (git merge), then retry."
script/synology-agent-script.ps1:1085:    }
script/synology-agent-script.ps1:1086:    $rb = Invoke-GitIn -Repo $ClonePath -GitArgs @('rebase', "origin/$Branch")
script/synology-agent-script.ps1:1087:    if ($rb.Code -ne 0) {
script/synology-agent-script.ps1:1088:        $null = Invoke-GitIn -Repo $ClonePath -GitArgs @('rebase', '--abort')
script/synology-agent-script.ps1:1089:        Stop-UploadPrecheck 'DIVERGED_REBASE_CONFLICT' "git-sync-upload-ahead: $RepoName ($Branch) has diverged and rebasing the local commits onto origin/$Branch conflicted; the rebase was aborted and the local branch is unchanged. Nothing was uploaded. Merge origin/$Branch into the local branch yourself (git merge origin/$Branch), resolve it, then retry."
script/synology-agent-script.ps1:1090:    }
script/synology-agent-script.ps1:1091:}
script/synology-agent-script.ps1:1093:function Complete-UploadAlignment {
script/synology-agent-script.ps1:1094:    # v1.4.0: after the backend upload, bring everything to the published state and only then align the local clone:
script/synology-agent-script.ps1:1095:    #   1. NAS main tree caught up when it lags upstream (merge-ff), origin fetched again
script/synology-agent-script.ps1:1096:    #   2. the published commit (the backend's PUBLISHED sha, else the origin tip) is on origin/<branch>
script/synology-agent-script.ps1:1097:    #   3. backend verify-published confirms it on upstream
script/synology-agent-script.ps1:1098:    #   4. a dirty working tree and local commits that were not part of this upload block the alignment (nothing is discarded)
script/synology-agent-script.ps1:1099:    #   5. local branch aligned onto origin/<branch> (checkout -B, no backup branch); head_sha must equal that tip
script/synology-agent-script.ps1:1100:    # Returns an ordered result with ok; a failure names reason and leaves the local clone untouched.
script/synology-agent-script.ps1:1101:    param(
script/synology-agent-script.ps1:1102:        [string]$ClonePath, [string]$Branch, [string]$RemoteRoot, [string]$RepoName,
script/synology-agent-script.ps1:1103:        $Classification, [string]$BackendText, [string]$BaseCommit, [string]$HeadAtStart, [string[]]$UploadedShas
script/synology-agent-script.ps1:1104:    )
script/synology-agent-script.ps1:1106:    $pubSeen = ''
script/synology-agent-script.ps1:1107:    function New-Fail([string]$reason, [string]$message, [hashtable]$extra) {
script/synology-agent-script.ps1:1108:        $r = [ordered]@{ ok = $false; repo_name = $RepoName; branch = $Branch; reason = $reason; published_sha = $pubSeen; message = "git-sync-upload-ahead: upload to NAS succeeded, but $message -- local clone left untouched, no checkout -B performed." }
script/synology-agent-script.ps1:1109:        if ($extra) { foreach ($k in $extra.Keys) { $r[$k] = $extra[$k] } }
script/synology-agent-script.ps1:1110:        return $r
script/synology-agent-script.ps1:1111:    }
script/synology-agent-script.ps1:1113:    $pm = [regex]::Matches($BackendText, 'PUBLISHED sha:\s*([0-9a-f]{40})')
script/synology-agent-script.ps1:1114:    $pubFromBackend = if ($pm.Count -gt 0) { $pm[$pm.Count - 1].Groups[1].Value } else { '' }
script/synology-agent-script.ps1:1115:    $pubSeen = $pubFromBackend
script/synology-agent-script.ps1:1117:    $leg = Get-NasLeg -RemoteRoot $RemoteRoot -Branch $Branch
script/synology-agent-script.ps1:1118:    $lag = Resolve-LaggingMainTree -ClonePath $ClonePath -Branch $Branch -RemoteRoot $RemoteRoot -NasLeg $leg
script/synology-agent-script.ps1:1119:    if (-not $lag.ok) { return (New-Fail 'main-tree-not-fast-forwarded' $lag.message $null) }
script/synology-agent-script.ps1:1120:    $fetch = Invoke-GitIn -Repo $ClonePath -GitArgs @('fetch', '-q', 'origin', $Branch)
script/synology-agent-script.ps1:1121:    if ($fetch.Code -ne 0) { return (New-Fail 'fetch-failed' "git fetch origin $Branch failed (exit $($fetch.Code)): $($fetch.Out -join ' ')" $null) }
script/synology-agent-script.ps1:1123:    $tip = ((Invoke-GitIn -Repo $ClonePath -GitArgs @('rev-parse', '--verify', "origin/$Branch^{commit}")).Out | Select-Object -Last 1).Trim()
script/synology-agent-script.ps1:1124:    if ($tip -notmatch '^[0-9a-f]{40}$') { return (New-Fail 'published-not-on-origin' "origin/$Branch cannot be resolved to a commit" $null) }
script/synology-agent-script.ps1:1125:    $published = if ($pubFromBackend) { $pubFromBackend } else { $tip }
script/synology-agent-script.ps1:1126:    $pubSeen = $published
script/synology-agent-script.ps1:1128:    # the uploaded content is on origin: the published commit is in origin/<branch>; without a PUBLISHED line the tip moved past the base;
script/synology-agent-script.ps1:1129:    # or the upstream tree already is the uploaded tree
script/synology-agent-script.ps1:1130:    $landed = $false
script/synology-agent-script.ps1:1131:    if ($pubFromBackend) { $landed = ((Invoke-GitIn -Repo $ClonePath -GitArgs @('merge-base', '--is-ancestor', $published, "origin/$Branch")).Code -eq 0) }
script/synology-agent-script.ps1:1132:    else { $landed = ($tip -ne $BaseCommit) }
script/synology-agent-script.ps1:1133:    if (-not $landed) {
script/synology-agent-script.ps1:1134:        $tipTree = ((Invoke-GitIn -Repo $ClonePath -GitArgs @('rev-parse', "origin/$Branch^{tree}")).Out | Select-Object -Last 1).Trim()
script/synology-agent-script.ps1:1135:        $headTree = ((Invoke-GitIn -Repo $ClonePath -GitArgs @('rev-parse', "$HeadAtStart^{tree}")).Out | Select-Object -Last 1).Trim()
script/synology-agent-script.ps1:1136:        if ($tipTree -and $tipTree -eq $headTree) { $landed = $true }
script/synology-agent-script.ps1:1137:    }
script/synology-agent-script.ps1:1138:    if (-not $landed) { return (New-Fail 'published-not-on-origin' "origin/$Branch ($tip) does not contain the published commit $published even after the NAS main tree was caught up" @{ upstream_tip = $tip }) }
script/synology-agent-script.ps1:1140:    try { Invoke-Backend @{ Action = 'verify-published'; Commit = $published; BranchName = $Branch; RemoteRoot = $RemoteRoot } | Out-Null }
script/synology-agent-script.ps1:1141:    catch { return (New-Fail 'verify-published-failed' "verify-published did not confirm $published on upstream ($($_.Exception.Message))" @{ upstream_tip = $tip }) }
script/synology-agent-script.ps1:1143:    # v1.11.0: refresh the index stat first, so a file whose mtime changed but whose content did not is not reported as dirty
script/synology-agent-script.ps1:1144:    $null = Invoke-GitIn -Repo $ClonePath -GitArgs @('update-index', '-q', '--refresh')
script/synology-agent-script.ps1:1145:    $dirtyFiles = @((Invoke-GitIn -Repo $ClonePath -GitArgs @('status', '--porcelain')).Out | Where-Object { $_ -ne '' })
script/synology-agent-script.ps1:1146:    if ($dirtyFiles.Count -gt 0) {
script/synology-agent-script.ps1:1147:        # v1.11.0: verify-published already confirmed the commit on upstream, so this result is verified; only the local alignment is not done
script/synology-agent-script.ps1:1148:        $r = New-Fail 'dirty-worktree' 'local working tree is dirty' @{ verified = $true; local_aligned = $false; dirty_files = $dirtyFiles; upstream_tip = $tip }
script/synology-agent-script.ps1:1149:        $r['message'] = "git-sync-upload-ahead: upload to NAS succeeded and is verified on upstream ($published); local working tree is dirty -- stopping before local alignment, no checkout -B performed. Dirty files: $($dirtyFiles -join ', ')"
script/synology-agent-script.ps1:1150:        return $r
script/synology-agent-script.ps1:1151:    }
script/synology-agent-script.ps1:1153:    $localOnly = @((Invoke-GitIn -Repo $ClonePath -GitArgs @('rev-list', "origin/$Branch..HEAD")).Out | Where-Object { $_ -match '^[0-9a-f]{40}$' })
script/synology-agent-script.ps1:1154:    $extras = @($localOnly | Where-Object { $UploadedShas -notcontains $_ })
script/synology-agent-script.ps1:1155:    if ($extras.Count -gt 0) {
script/synology-agent-script.ps1:1156:        return (New-Fail 'unpublished-local-commits' "the local clone holds $($extras.Count) commit(s) that were not part of this upload and are not on origin/${Branch}: $($extras -join ', '). Aligning would drop them" @{ unpublished_commits = $extras; upstream_tip = $tip })
script/synology-agent-script.ps1:1157:    }
script/synology-agent-script.ps1:1159:    $co = Invoke-GitIn -Repo $ClonePath -GitArgs @('checkout', '-q', '-B', $Branch, "origin/$Branch")
script/synology-agent-script.ps1:1160:    if ($co.Code -ne 0) { Write-FailRecord -Code 'CHECKOUT_B_FAILED' -Summary "git-sync-upload-ahead $RepoName ($Branch) local alignment failed" -Detail "failed to checkout -B $Branch origin/${Branch}: $($co.Out -join ' ')"; throw "git-sync-upload-ahead: failed to checkout -B $Branch origin/${Branch}: $($co.Out -join ' ')" }
script/synology-agent-script.ps1:1161:    $headNow = ((Invoke-GitIn -Repo $ClonePath -GitArgs @('rev-parse', 'HEAD')).Out | Select-Object -Last 1).Trim()
script/synology-agent-script.ps1:1162:    if ($headNow -ne $tip) {
script/synology-agent-script.ps1:1163:        return [ordered]@{ ok = $false; repo_name = $RepoName; branch = $Branch; reason = 'head-not-upstream-tip'; published_sha = $published; upstream_tip = $tip; head_sha = $headNow; message = "git-sync-upload-ahead: local HEAD $headNow is not the upstream tip $tip after alignment" }
script/synology-agent-script.ps1:1164:    }
script/synology-agent-script.ps1:1165:    return [ordered]@{
script/synology-agent-script.ps1:1166:        ok            = $true
script/synology-agent-script.ps1:1167:        repo_name     = $RepoName
script/synology-agent-script.ps1:1168:        branch        = $Branch
script/synology-agent-script.ps1:1169:        uploaded      = $Classification.uploads
script/synology-agent-script.ps1:1170:        deleted       = $Classification.deletes
script/synology-agent-script.ps1:1171:        head_sha      = $headNow
script/synology-agent-script.ps1:1172:        published_sha = $published
script/synology-agent-script.ps1:1173:        upstream_tip  = $tip
script/synology-agent-script.ps1:1174:        verified      = $true
script/synology-agent-script.ps1:1175:        message       = "git-sync-upload-ahead: uploaded $($Classification.uploads.Count) file(s), deleted $($Classification.deletes.Count) file(s) for $RepoName ($Branch); published $published verified on upstream; local aligned onto origin/$Branch ($tip)"
script/synology-agent-script.ps1:1176:    }
script/synology-agent-script.ps1:1177:}
script/synology-agent-script.ps1:1179:function Do-GitSyncUploadAhead {
script/synology-agent-script.ps1:1180:    # LOCAL_AHEAD convergence: push the locally-ahead range to the NAS via
script/synology-agent-script.ps1:1181:    # synology-git-backend.ps1's sync-upload-ahead action (single dispatch
script/synology-agent-script.ps1:1182:    # covering both uploads and deletes), then align the local clone onto
script/synology-agent-script.ps1:1183:    # the now-updated origin ref -- unless the working tree is dirty, in
script/synology-agent-script.ps1:1184:    # which case we stop and report without touching anything.
script/synology-agent-script.ps1:1185:    #
script/synology-agent-script.ps1:1186:    # Upload content is always read via `git show <HEAD sha>:<path>` (the
script/synology-agent-script.ps1:1187:    # committed blob, pinned to the HEAD sha taken before the upload), never the checked-out working-tree file --
script/synology-agent-script.ps1:1188:    # core.autocrlf can silently convert the working-tree copy to CRLF on
script/synology-agent-script.ps1:1189:    # checkout even when the blob itself is pure LF, and reading the
script/synology-agent-script.ps1:1190:    # working tree here would re-introduce exactly that CRLF pollution into
script/synology-agent-script.ps1:1191:    # the NAS-side file. Content is force-normalized to LF-only defensively
script/synology-agent-script.ps1:1192:    # and always written UTF-8 no-BOM.
script/synology-agent-script.ps1:1193:    if (-not $RepoName)   { throw "-RepoName required" }
script/synology-agent-script.ps1:1194:    if (-not $ClonePath)  { throw "-ClonePath required" }
script/synology-agent-script.ps1:1195:    if (-not $RemoteRoot) { throw "-RemoteRoot required" }
script/synology-agent-script.ps1:1196:    if (-not $Branch)     { throw "-Branch required" }
script/synology-agent-script.ps1:1198:    $classification = Get-AheadFileClassification -ClonePath $ClonePath -Branch $Branch
script/synology-agent-script.ps1:1199:    if (-not $classification.has_ahead) {
script/synology-agent-script.ps1:1200:        Write-Output "git-sync-upload-ahead: $RepoName ($Branch) has no locally-ahead commits -- nothing to upload"
script/synology-agent-script.ps1:1201:        return
script/synology-agent-script.ps1:1202:    }
script/synology-agent-script.ps1:1204:    # v1.4.0: the NAS main tree (this clone's origin) can lag the real upstream (after a -TempWorktree publish, or a peer's). Catch it up
script/synology-agent-script.ps1:1205:    # with the backend's merge-ff first, so origin/<branch> is the real tip and the upload base below is right; a refusal stops here.
script/synology-agent-script.ps1:1206:    $nasLeg = Get-NasLeg -RemoteRoot $RemoteRoot -Branch $Branch
script/synology-agent-script.ps1:1207:    $lag = Resolve-LaggingMainTree -ClonePath $ClonePath -Branch $Branch -RemoteRoot $RemoteRoot -NasLeg $nasLeg
script/synology-agent-script.ps1:1208:    if (-not $lag.ok) { Stop-UploadPrecheck 'MAIN_TREE_NOT_FAST_FORWARDED' "git-sync-upload-ahead: $($lag.message) Nothing was uploaded; the local clone is unchanged." }
script/synology-agent-script.ps1:1209:    if ($lag.changed) {
script/synology-agent-script.ps1:1210:        $nasLeg = $lag.leg
script/synology-agent-script.ps1:1211:        $classification = Get-AheadFileClassification -ClonePath $ClonePath -Branch $Branch
script/synology-agent-script.ps1:1212:        if (-not $classification.has_ahead) {
script/synology-agent-script.ps1:1213:            Write-Output "git-sync-upload-ahead: $RepoName ($Branch) has no locally-ahead commits after the NAS main tree was caught up to upstream -- nothing to upload"
script/synology-agent-script.ps1:1214:            return
script/synology-agent-script.ps1:1215:        }
script/synology-agent-script.ps1:1216:    }
script/synology-agent-script.ps1:1218:    # The backend is always called with -Force (see below), so its baseline
script/synology-agent-script.ps1:1219:    # guard no longer stops an upload that would overwrite NAS-only changes.
script/synology-agent-script.ps1:1220:    # Refuse unless origin/<branch> is an ancestor of HEAD (pure fast-forward
script/synology-agent-script.ps1:1221:    # range); Get-AheadFileClassification only counts commits and diffs the two
script/synology-agent-script.ps1:1222:    # tips, which is wrong when the branches have diverged. v1.4.0: a diverged
script/synology-agent-script.ps1:1223:    # clone with a clean working tree is rebased onto origin/<branch> first
script/synology-agent-script.ps1:1224:    # (no backup branch, aborted on conflict) instead of being refused outright.
script/synology-agent-script.ps1:1225:    $isAncestor = ((Invoke-GitIn -Repo $ClonePath -GitArgs @('merge-base', '--is-ancestor', "origin/$Branch", 'HEAD')).Code -eq 0)
script/synology-agent-script.ps1:1226:    if (-not $isAncestor) {
script/synology-agent-script.ps1:1227:        $null = Invoke-DivergedRebase -ClonePath $ClonePath -Branch $Branch -RepoName $RepoName
script/synology-agent-script.ps1:1228:        $classification = Get-AheadFileClassification -ClonePath $ClonePath -Branch $Branch
script/synology-agent-script.ps1:1229:        if (-not $classification.has_ahead) {
script/synology-agent-script.ps1:1230:            Write-Output "git-sync-upload-ahead: $RepoName ($Branch) has no locally-ahead commits after rebasing onto origin/$Branch -- nothing to upload"
script/synology-agent-script.ps1:1231:            return
script/synology-agent-script.ps1:1232:        }
script/synology-agent-script.ps1:1233:        $isAncestor = ((Invoke-GitIn -Repo $ClonePath -GitArgs @('merge-base', '--is-ancestor', "origin/$Branch", 'HEAD')).Code -eq 0)
script/synology-agent-script.ps1:1234:    }
script/synology-agent-script.ps1:1235:    # v1.3.8: the commit the uploaded files were edited from. origin/<branch> was just fetched and is an ancestor of
script/synology-agent-script.ps1:1236:    # HEAD, so it is the merge-base; the backend refuses any file upstream changed after this commit.
script/synology-agent-script.ps1:1237:    Push-Location $ClonePath
script/synology-agent-script.ps1:1238:    try { $baseCommit = ("$(& git rev-parse --verify "origin/$Branch^{commit}")").Trim() } finally { Pop-Location }
script/synology-agent-script.ps1:1239:    if ($baseCommit -notmatch '^[0-9a-f]{40}$') { Stop-UploadPrecheck 'BASE_COMMIT_UNRESOLVED' "git-sync-upload-ahead: cannot resolve origin/$Branch to a commit; nothing was uploaded." }
script/synology-agent-script.ps1:1240:    Assert-UploadBaseIsRealTip -BaseCommit $baseCommit -Branch $Branch -NasLeg $nasLeg
script/synology-agent-script.ps1:1241:    if (-not $isAncestor) {
script/synology-agent-script.ps1:1242:        Stop-UploadPrecheck 'NOT_ANCESTOR_AFTER_REBASE' "git-sync-upload-ahead: $RepoName ($Branch) has diverged -- origin/$Branch is not an ancestor of HEAD, so uploading would overwrite NAS-side changes. Merge origin/$Branch into the local branch first (git-sync-test-merge / git merge), then retry."
script/synology-agent-script.ps1:1243:    }
script/synology-agent-script.ps1:1244:    # v1.4.0: what this upload covers; the alignment after the upload refuses to drop any other local commit.
script/synology-agent-script.ps1:1245:    $headAtStart = ((Invoke-GitIn -Repo $ClonePath -GitArgs @('rev-parse', 'HEAD')).Out | Select-Object -Last 1).Trim()
script/synology-agent-script.ps1:1246:    $uploadedShas = @($classification.commits)
script/synology-agent-script.ps1:1247:    $backendText = ''
script/synology-agent-script.ps1:1249:    $tempDir = Join-Path ([IO.Path]::GetTempPath()) ("gsua-upload-" + [Guid]::NewGuid().ToString('N'))
script/synology-agent-script.ps1:1250:    New-Item -ItemType Directory -Path $tempDir | Out-Null
script/synology-agent-script.ps1:1252:    try {
script/synology-agent-script.ps1:1253:        $fileMap = @()
script/synology-agent-script.ps1:1254:        Push-Location $ClonePath
script/synology-agent-script.ps1:1255:        try {
script/synology-agent-script.ps1:1256:            foreach ($path in $classification.uploads) {
script/synology-agent-script.ps1:1257:                # Read the blob as raw bytes (cmd.exe redirection), NOT through PowerShell's
script/synology-agent-script.ps1:1258:                # line-splitting pipeline: `$raw -join "`n"` used to drop trailing blank lines.
script/synology-agent-script.ps1:1259:                $blobTmp = Join-Path $tempDir ([Guid]::NewGuid().ToString('N') + '.blob')
script/synology-agent-script.ps1:1260:                $prevEAP = $ErrorActionPreference
script/synology-agent-script.ps1:1261:                $ErrorActionPreference = 'Continue'
script/synology-agent-script.ps1:1262:                try { & cmd.exe /c "git show `"${headAtStart}:$path`" > `"$blobTmp`" 2>NUL" } finally { $ErrorActionPreference = $prevEAP }
script/synology-agent-script.ps1:1263:                if ($LASTEXITCODE -ne 0) { throw "git-sync-upload-ahead: git show ${headAtStart}:$path failed" }
script/synology-agent-script.ps1:1265:                $blobBytes = [IO.File]::ReadAllBytes($blobTmp)
script/synology-agent-script.ps1:1266:                Remove-Item -LiteralPath $blobTmp -Force -ErrorAction SilentlyContinue
script/synology-agent-script.ps1:1267:                $leafName = [IO.Path]::GetFileName($path)
script/synology-agent-script.ps1:1268:                $localTempPath = Join-Path $tempDir ([Guid]::NewGuid().ToString('N') + '-' + $leafName)
script/synology-agent-script.ps1:1269:                # v1.7.1: a blob that is not valid UTF-8, or holds a NUL byte, is binary (PNG, exe, ...): upload its bytes unchanged.
script/synology-agent-script.ps1:1270:                # Decoding it as text replaced 0x89 with EF BF BD and dropped 0x0D bytes, corrupting images and executables.
script/synology-agent-script.ps1:1271:                $content = $null
script/synology-agent-script.ps1:1272:                if ([Array]::IndexOf($blobBytes, [byte]0) -lt 0) {
script/synology-agent-script.ps1:1273:                    try { $content = [Text.UTF8Encoding]::new($false, $true).GetString($blobBytes) } catch { $content = $null }
script/synology-agent-script.ps1:1274:                }
script/synology-agent-script.ps1:1275:                if ($null -eq $content) {
script/synology-agent-script.ps1:1276:                    [IO.File]::WriteAllBytes($localTempPath, $blobBytes)
script/synology-agent-script.ps1:1277:                } else {
script/synology-agent-script.ps1:1278:                    $content = ($content -replace "`r`n", "`n") -replace "`r", "`n"
script/synology-agent-script.ps1:1279:                    if ($content.Length -gt 0 -and -not $content.EndsWith("`n")) { $content += "`n" }
script/synology-agent-script.ps1:1280:                    [IO.File]::WriteAllText($localTempPath, $content, [Text.UTF8Encoding]::new($false))
script/synology-agent-script.ps1:1281:                }
script/synology-agent-script.ps1:1282:                $fileMap += [ordered]@{ local = $localTempPath.Replace('\', '/'); remote = $path }
script/synology-agent-script.ps1:1283:            }
script/synology-agent-script.ps1:1285:            $subjects = @(& git log --format=%s "origin/$Branch..$headAtStart" | Where-Object { $_ -ne '' })
script/synology-agent-script.ps1:1286:        } finally { Pop-Location }
script/synology-agent-script.ps1:1288:        $fileMapFile = Join-Path $tempDir 'filemap.json'
script/synology-agent-script.ps1:1289:        [IO.File]::WriteAllText($fileMapFile, (@($fileMap) | ConvertTo-Json -Depth 6), [Text.UTF8Encoding]::new($false))
script/synology-agent-script.ps1:1291:        $subjectLines = $subjects -join "`n"
script/synology-agent-script.ps1:1292:        $commitMessage = "sync: upload $($classification.uploads.Count) file(s), delete $($classification.deletes.Count) file(s) from $RepoName ($Branch)`n`n$subjectLines"
script/synology-agent-script.ps1:1293:        $msgFile = Join-Path $tempDir 'message.txt'
script/synology-agent-script.ps1:1294:        [IO.File]::WriteAllText($msgFile, $commitMessage, [Text.UTF8Encoding]::new($false))
script/synology-agent-script.ps1:1296:        # Always -Force: the staged content comes from the committed git blob
script/synology-agent-script.ps1:1297:        # and the staging path is a fresh GUID per call, so the backend
script/synology-agent-script.ps1:1298:        # baseline guard can never find a baseline for an already-tracked
script/synology-agent-script.ps1:1299:        # file. Divergence is guarded by the ancestor check above instead.
script/synology-agent-script.ps1:1300:        $backendArgs = @{
script/synology-agent-script.ps1:1301:            Action      = 'sync-upload-ahead'
script/synology-agent-script.ps1:1302:            RemoteRoot  = $RemoteRoot
script/synology-agent-script.ps1:1303:            FileMapFile = $fileMapFile
script/synology-agent-script.ps1:1304:            MessageFile = $msgFile
script/synology-agent-script.ps1:1305:            Force       = $true
script/synology-agent-script.ps1:1306:            BaseCommit  = $baseCommit
script/synology-agent-script.ps1:1307:        }
script/synology-agent-script.ps1:1308:        if ($TempWorktree) { $backendArgs['TempWorktree'] = $true }
script/synology-agent-script.ps1:1309:        if ($classification.deletes.Count -gt 0) { $backendArgs['DeletePaths'] = ($classification.deletes -join ',') }
script/synology-agent-script.ps1:1311:        $backendText = (@(Invoke-Backend $backendArgs) | ForEach-Object { "$_" }) -join "`n"
script/synology-agent-script.ps1:1312:    } finally {
script/synology-agent-script.ps1:1313:        if ($env:GSUA_KEEP_UPLOAD_TMP) { Write-Host "DEBUG tempDir kept: $tempDir" } else { Remove-Item $tempDir -Recurse -Force -ErrorAction SilentlyContinue }
script/synology-agent-script.ps1:1314:    }
script/synology-agent-script.ps1:1316:    # Upload succeeded on the NAS side. v1.4.0: catch the NAS main tree up if it lags, verify the published commit on upstream, and only
script/synology-agent-script.ps1:1317:    # then (clean working tree, no other local commits) back up and align the local clone onto origin/<branch>, the published tip.
script/synology-agent-script.ps1:1318:    $result = Complete-UploadAlignment -ClonePath $ClonePath -Branch $Branch -RemoteRoot $RemoteRoot -RepoName $RepoName `
script/synology-agent-script.ps1:1319:        -Classification $classification -BackendText $backendText -BaseCommit $baseCommit -HeadAtStart $headAtStart -UploadedShas $uploadedShas
script/synology-agent-script.ps1:1320:    if (-not $result.ok) {
script/synology-agent-script.ps1:1321:        Write-FailRecord -Code ((([string]$result.reason).ToUpper()) -replace '[^A-Z0-9]', '_') -Summary "git-sync-upload-ahead $RepoName ($Branch) local alignment failed" -Detail ([string]$result.message)
script/synology-agent-script.ps1:1322:    }
script/synology-agent-script.ps1:1323:    Write-Output ($result | ConvertTo-Json -Compress -Depth 5)
script/synology-agent-script.ps1:1324:    # a dirty working tree keeps its long-standing exit 0; every other failed alignment is a failed publish for the caller's exit code
script/synology-agent-script.ps1:1325:    if (-not $result.ok -and $result.reason -ne 'dirty-worktree') { exit 1 }
script/synology-agent-script.ps1:1326:}
script/synology-agent-script.ps1:1328:# -- git-sync-branches (v1.5.0) ------------------------------------------------------
script/synology-agent-script.ps1:1330:function Get-CloneHeads {
script/synology-agent-script.ps1:1331:    param([string]$Repo)
script/synology-agent-script.ps1:1332:    $h = [ordered]@{}
script/synology-agent-script.ps1:1333:    $r = Invoke-GitIn -Repo $Repo -GitArgs @('for-each-ref', '--format=%(objectname) %(refname)', 'refs/heads')
script/synology-agent-script.ps1:1334:    foreach ($l in $r.Out) {
script/synology-agent-script.ps1:1335:        if ($l -match '^([0-9a-f]{40}) refs/heads/(.+)$') { $h[$Matches[2]] = $Matches[1] }
script/synology-agent-script.ps1:1336:    }
script/synology-agent-script.ps1:1337:    return $h
script/synology-agent-script.ps1:1338:}
script/synology-agent-script.ps1:1340:function Get-RemoteHeads {
script/synology-agent-script.ps1:1341:    # backend branch-heads: one JSON line {nas_current, upstream_remote, nas:{b:sha}, upstream:{b:sha}}
script/synology-agent-script.ps1:1342:    param([string]$RemoteRoot)
script/synology-agent-script.ps1:1343:    $raw = @(Invoke-Backend @{ Action = 'branch-heads'; RemoteRoot = $RemoteRoot }) | ForEach-Object { "$_" }
script/synology-agent-script.ps1:1344:    $line = @($raw | Where-Object { $_ -like '{*' }) | Select-Object -Last 1
script/synology-agent-script.ps1:1345:    if (-not $line) { throw "branch-heads returned no JSON: $($raw -join ' | ')" }
script/synology-agent-script.ps1:1346:    $j = $line | ConvertFrom-Json
script/synology-agent-script.ps1:1347:    $nas = [ordered]@{}; $up = [ordered]@{}
script/synology-agent-script.ps1:1348:    if ($j.nas) { foreach ($pr in $j.nas.PSObject.Properties) { $nas[$pr.Name] = [string]$pr.Value } }
script/synology-agent-script.ps1:1349:    if ($j.upstream) { foreach ($pr in $j.upstream.PSObject.Properties) { $up[$pr.Name] = [string]$pr.Value } }
script/synology-agent-script.ps1:1350:    return [pscustomobject]@{ Current = [string]$j.nas_current; Nas = $nas; Up = $up }
script/synology-agent-script.ps1:1351:}
script/synology-agent-script.ps1:1353:function Test-IsAncestor {
script/synology-agent-script.ps1:1354:    param([string]$Repo, [string]$A, [string]$B)
script/synology-agent-script.ps1:1355:    return ((Invoke-GitIn -Repo $Repo -GitArgs @('merge-base', '--is-ancestor', $A, $B)).Code -eq 0)
script/synology-agent-script.ps1:1356:}
script/synology-agent-script.ps1:1358:function Sync-CloneNasBranches {
script/synology-agent-script.ps1:1359:    # clone <-> NAS for every branch in $Names, never forced. Returns notes keyed by branch for the ones that could not be synced.
script/synology-agent-script.ps1:1360:    param([string]$Clone, [string[]]$Names, $CloneHeads, $Remote, [string]$CloneCurrent, [hashtable]$Notes)
script/synology-agent-script.ps1:1361:    foreach ($n in $Names) {
script/synology-agent-script.ps1:1362:        $c = $CloneHeads[$n]; $s = $Remote.Nas[$n]
script/synology-agent-script.ps1:1363:        if (-not $c -and -not $s) { continue }
script/synology-agent-script.ps1:1364:        if ($c -and $s -and $c -eq $s) { continue }
script/synology-agent-script.ps1:1365:        if ($c -and (-not $s -or (Test-IsAncestor $Clone $s $c))) {
script/synology-agent-script.ps1:1366:            if ($n -eq $Remote.Current) { $Notes[$n] = 'nas-checked-out-behind-clone (use git-sync-upload-ahead)'; continue }
script/synology-agent-script.ps1:1367:            $r = Invoke-GitIn -Repo $Clone -GitArgs @('push', '-q', 'origin', "refs/heads/${n}:refs/heads/$n")
script/synology-agent-script.ps1:1368:            if ($r.Code -ne 0) { $Notes[$n] = "push-to-nas-failed: $(($r.Out | Select-Object -Last 2) -join ' | ')" }
script/synology-agent-script.ps1:1369:        } elseif ($s -and (-not $c -or (Test-IsAncestor $Clone $c $s))) {
script/synology-agent-script.ps1:1370:            if ($n -eq $CloneCurrent) { $Notes[$n] = 'clone-checked-out-behind-nas (use git-sync-ff)'; continue }
script/synology-agent-script.ps1:1371:            $r = Invoke-GitIn -Repo $Clone -GitArgs @('fetch', '-q', 'origin', "refs/heads/${n}:refs/heads/$n")
script/synology-agent-script.ps1:1372:            if ($r.Code -ne 0) { $Notes[$n] = "fetch-from-nas-failed: $(($r.Out | Select-Object -Last 2) -join ' | ')" }
script/synology-agent-script.ps1:1373:        } else {
script/synology-agent-script.ps1:1374:            $Notes[$n] = 'diverged-clone-nas'
script/synology-agent-script.ps1:1375:        }
script/synology-agent-script.ps1:1376:    }
script/synology-agent-script.ps1:1377:}
script/synology-agent-script.ps1:1379:function Invoke-PruneStaleTracking {
script/synology-agent-script.ps1:1380:    # v1.6.0 -PruneStale: a stale origin/X (the NAS no longer has X) is deleted only when nothing is lost -- a local branch contains
script/synology-agent-script.ps1:1381:    # its tip, or git cherry <Base> shows no commit of it missing from <Base>; otherwise local branch X is created at that tip
script/synology-agent-script.ps1:1382:    # (restored) so this run syncs it to the NAS and upstream. A local X that exists but does not contain the tip is left (kept).
script/synology-agent-script.ps1:1383:    param([string]$Clone, [string]$Base)
script/synology-agent-script.ps1:1384:    $pruned = @(); $restored = @(); $kept = @()
script/synology-agent-script.ps1:1385:    $dry = Invoke-GitIn -Repo $Clone -GitArgs @('remote', 'prune', '--dry-run', 'origin')
script/synology-agent-script.ps1:1386:    foreach ($t in @($dry.Out | ForEach-Object { if ($_ -match '\[would prune\]\s+origin/(\S+)') { $Matches[1] } })) {
script/synology-agent-script.ps1:1387:        $sha = ((Invoke-GitIn -Repo $Clone -GitArgs @('rev-parse', '-q', '--verify', "refs/remotes/origin/$t")).Out -join '').Trim()
script/synology-agent-script.ps1:1388:        if ($sha -notmatch '^[0-9a-f]{40}$') { continue }
script/synology-agent-script.ps1:1389:        $holders = @((Invoke-GitIn -Repo $Clone -GitArgs @('for-each-ref', '--contains', $sha, '--format=%(refname)', 'refs/heads')).Out | Where-Object { $_ })
script/synology-agent-script.ps1:1390:        $unmerged = $true
script/synology-agent-script.ps1:1391:        if (-not $holders -and $Base) {
script/synology-agent-script.ps1:1392:            $ch = Invoke-GitIn -Repo $Clone -GitArgs @('cherry', $Base, $sha)
script/synology-agent-script.ps1:1393:            $unmerged = ($ch.Code -ne 0) -or (@($ch.Out | Where-Object { $_ -like '+*' }).Count -gt 0)
script/synology-agent-script.ps1:1394:        }
script/synology-agent-script.ps1:1395:        if ($holders -or -not $unmerged) {
script/synology-agent-script.ps1:1396:            $r = Invoke-GitIn -Repo $Clone -GitArgs @('update-ref', '-d', "refs/remotes/origin/$t", $sha)
script/synology-agent-script.ps1:1397:            if ($r.Code -eq 0) { $pruned += $t }
script/synology-agent-script.ps1:1398:        } elseif (((Invoke-GitIn -Repo $Clone -GitArgs @('rev-parse', '-q', '--verify', "refs/heads/$t")).Code) -ne 0) {
script/synology-agent-script.ps1:1399:            $r = Invoke-GitIn -Repo $Clone -GitArgs @('branch', '-q', $t, $sha)
script/synology-agent-script.ps1:1400:            if ($r.Code -eq 0) { $restored += $t } else { $kept += $t }
script/synology-agent-script.ps1:1401:        } else { $kept += $t }
script/synology-agent-script.ps1:1402:    }
script/synology-agent-script.ps1:1403:    return [pscustomobject]@{ Pruned = $pruned; Restored = $restored; Kept = $kept }
script/synology-agent-script.ps1:1404:}
script/synology-agent-script.ps1:1406:function Do-GitSyncBranches {
script/synology-agent-script.ps1:1407:    # Every branch made equal (same SHA) on local clone, NAS tree and upstream, never forced:
script/synology-agent-script.ps1:1408:    # clone <-> NAS through the clone's origin, NAS <-> upstream through backend push-branch, then clone <-> NAS again.
script/synology-agent-script.ps1:1409:    if (-not $RepoName -or -not $ClonePath -or -not $RemoteRoot) { throw 'git-sync-branches requires -RepoName -ClonePath -RemoteRoot' }
script/synology-agent-script.ps1:1410:    if (-not (Test-Path (Join-Path $ClonePath '.git'))) { throw "git-sync-branches: not a git clone: $ClonePath" }
script/synology-agent-script.ps1:1411:    if ($RemoteRoot -notmatch '^/') { throw "git-sync-branches: RemoteRoot '$RemoteRoot' is not a POSIX path (set MSYS_NO_PATHCONV=1 under Git Bash)" }
script/synology-agent-script.ps1:1413:    Invoke-GitIn -Repo $ClonePath -GitArgs @('fetch', '-q', 'origin') | Out-Null
script/synology-agent-script.ps1:1414:    $cloneCurrent = ((Invoke-GitIn -Repo $ClonePath -GitArgs @('symbolic-ref', '-q', '--short', 'HEAD')).Out -join '').Trim()
script/synology-agent-script.ps1:1415:    $notes = @{}
script/synology-agent-script.ps1:1416:    $pr = $null
script/synology-agent-script.ps1:1417:    if ($PruneStale) { $pr = Invoke-PruneStaleTracking -Clone $ClonePath -Base $(if ($Branch) { $Branch } else { 'master' }) }
script/synology-agent-script.ps1:1419:    $cloneHeads = Get-CloneHeads $ClonePath
script/synology-agent-script.ps1:1420:    $remote = Get-RemoteHeads $RemoteRoot
script/synology-agent-script.ps1:1421:    $all = @(@($cloneHeads.Keys) + @($remote.Nas.Keys) + @($remote.Up.Keys) | Sort-Object -Unique)
script/synology-agent-script.ps1:1422:    if ($Branches) { $all = @($Branches -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ }) }
script/synology-agent-script.ps1:1424:    Sync-CloneNasBranches -Clone $ClonePath -Names $all -CloneHeads $cloneHeads -Remote $remote -CloneCurrent $cloneCurrent -Notes $notes
script/synology-agent-script.ps1:1426:    $remote = Get-RemoteHeads $RemoteRoot
script/synology-agent-script.ps1:1427:    $toPush = @($all | Where-Object { $_ -ne $remote.Current -and ($remote.Nas[$_] -or $remote.Up[$_]) -and $remote.Nas[$_] -ne $remote.Up[$_] })
script/synology-agent-script.ps1:1428:    if ($toPush.Count -gt 0) {
script/synology-agent-script.ps1:1429:        try {
script/synology-agent-script.ps1:1430:            $pbOut = @(Invoke-Backend @{ Action = 'push-branch'; BranchName = ($toPush -join ','); RemoteRoot = $RemoteRoot }) | ForEach-Object { "$_" }
script/synology-agent-script.ps1:1431:        } catch { $pbOut = @("$($_.Exception.Message)") }
script/synology-agent-script.ps1:1432:        foreach ($l in ($pbOut -join ' | ') -split ' \| ') {
script/synology-agent-script.ps1:1433:            if ($l -match '^BRANCH (\S+) (DIVERGED|MISSING|PUSH_REJECTED|SECRET_SCANNER_REJECTED|VERIFY_MISMATCH)') { $notes[$Matches[1]] = "nas-upstream-$($Matches[2])" }
script/synology-agent-script.ps1:1434:        }
script/synology-agent-script.ps1:1435:    }
script/synology-agent-script.ps1:1437:    $cloneHeads = Get-CloneHeads $ClonePath
script/synology-agent-script.ps1:1438:    $remote = Get-RemoteHeads $RemoteRoot
script/synology-agent-script.ps1:1439:    Sync-CloneNasBranches -Clone $ClonePath -Names $all -CloneHeads $cloneHeads -Remote $remote -CloneCurrent $cloneCurrent -Notes $notes
script/synology-agent-script.ps1:1441:    $cloneHeads = Get-CloneHeads $ClonePath
script/synology-agent-script.ps1:1442:    $remote = Get-RemoteHeads $RemoteRoot
script/synology-agent-script.ps1:1443:    $rows = @(); $missing = 0; $mismatch = 0
script/synology-agent-script.ps1:1444:    foreach ($n in $all) {
script/synology-agent-script.ps1:1445:        $c = [string]$cloneHeads[$n]; $s = [string]$remote.Nas[$n]; $u = [string]$remote.Up[$n]
script/synology-agent-script.ps1:1446:        $present = @(@($c, $s, $u) | Where-Object { $_ })
script/synology-agent-script.ps1:1447:        $missing += (3 - $present.Count)
script/synology-agent-script.ps1:1448:        if ((@($present | Sort-Object -Unique)).Count -gt 1) { $mismatch++ }
script/synology-agent-script.ps1:1449:        $state = if ($present.Count -eq 3 -and $c -eq $s -and $s -eq $u) { 'SYNCED' } elseif ($notes[$n]) { $notes[$n] } else { 'NOT_SYNCED' }
script/synology-agent-script.ps1:1450:        $rows += [ordered]@{ name = $n; clone = $c; nas = $s; upstream = $u; state = $state }
script/synology-agent-script.ps1:1451:    }
script/synology-agent-script.ps1:1452:    $prune = Invoke-GitIn -Repo $ClonePath -GitArgs @('remote', 'prune', '--dry-run', 'origin')
script/synology-agent-script.ps1:1453:    $stale = @($prune.Out | ForEach-Object { if ($_ -match '\[would prune\]\s+(\S+)') { $Matches[1] } })
script/synology-agent-script.ps1:1454:    $result = [ordered]@{
script/synology-agent-script.ps1:1455:        ok = ($missing -eq 0 -and $mismatch -eq 0); repo_name = $RepoName; branch_count = $all.Count
script/synology-agent-script.ps1:1456:        missing_count = $missing; mismatch_count = $mismatch; stale_tracking = $stale; branches = $rows
script/synology-agent-script.ps1:1457:    }
script/synology-agent-script.ps1:1458:    if ($pr) { $result['pruned'] = @($pr.Pruned); $result['restored'] = @($pr.Restored); $result['kept'] = @($pr.Kept) }
script/synology-agent-script.ps1:1459:    Write-Output ($result | ConvertTo-Json -Compress -Depth 5)
script/synology-agent-script.ps1:1460:    if (-not $result.ok) { exit 1 }
script/synology-agent-script.ps1:1461:}
script/synology-agent-script.ps1:1463:# -- git-archive-branches / git-snapshot-backup (v1.6.0) -------------------------------
script/synology-agent-script.ps1:1465:function Do-GitArchiveBranches {
script/synology-agent-script.ps1:1466:    # Closing route for branches that will not be merged: the backend's archive-branch (v2.30.0) moves each NAS+upstream-equal
script/synology-agent-script.ps1:1467:    # branch to archive/<b> on both hops; the clone then fetches archive/<b> and drops its own <b> (sha-guarded) and origin/<b>.
script/synology-agent-script.ps1:1468:    # A clone copy of <b> that differs from the NAS is refused before anything moves, so no clone-only commit is lost.
script/synology-agent-script.ps1:1469:    if (-not $RepoName -or -not $ClonePath -or -not $RemoteRoot -or -not $Branches) { throw 'git-archive-branches requires -RepoName -ClonePath -RemoteRoot -Branches a,b' }
script/synology-agent-script.ps1:1470:    if (-not (Test-Path (Join-Path $ClonePath '.git'))) { throw "git-archive-branches: not a git clone: $ClonePath" }
script/synology-agent-script.ps1:1471:    if ($RemoteRoot -notmatch '^/') { throw "git-archive-branches: RemoteRoot '$RemoteRoot' is not a POSIX path (set MSYS_NO_PATHCONV=1 under Git Bash)" }
script/synology-agent-script.ps1:1472:    $list = @($Branches -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ })
script/synology-agent-script.ps1:1473:    Invoke-GitIn -Repo $ClonePath -GitArgs @('fetch', '-q', 'origin') | Out-Null
script/synology-agent-script.ps1:1474:    $cloneCurrent = ((Invoke-GitIn -Repo $ClonePath -GitArgs @('symbolic-ref', '-q', '--short', 'HEAD')).Out -join '').Trim()
script/synology-agent-script.ps1:1475:    $cloneHeads = Get-CloneHeads $ClonePath
script/synology-agent-script.ps1:1476:    $remote = Get-RemoteHeads $RemoteRoot
script/synology-agent-script.ps1:1477:    $states = [ordered]@{}; $send = @()
script/synology-agent-script.ps1:1478:    foreach ($b in $list) {
script/synology-agent-script.ps1:1479:        $c = [string]$cloneHeads[$b]; $s = [string]$remote.Nas[$b]
script/synology-agent-script.ps1:1480:        if ($b -eq $cloneCurrent) { $states[$b] = 'clone-checked-out'; continue }
script/synology-agent-script.ps1:1481:        if ($c -and $s -and $c -ne $s) { $states[$b] = 'clone-differs-from-nas'; continue }
script/synology-agent-script.ps1:1482:        if ($c -and -not $s -and $c -ne [string]$remote.Nas["archive/$b"]) { $states[$b] = 'clone-only'; continue }
script/synology-agent-script.ps1:1483:        $send += $b
script/synology-agent-script.ps1:1484:    }
script/synology-agent-script.ps1:1485:    if ($send.Count -gt 0) {
script/synology-agent-script.ps1:1486:        try { $abOut = @(Invoke-Backend @{ Action = 'archive-branch'; BranchName = ($send -join ','); RemoteRoot = $RemoteRoot }) | ForEach-Object { "$_" } }
script/synology-agent-script.ps1:1487:        catch { $abOut = @("$($_.Exception.Message)") }
script/synology-agent-script.ps1:1488:        foreach ($l in ($abOut -join ' | ') -split ' \| ') {
script/synology-agent-script.ps1:1489:            if ($l -match '^BRANCH (\S+) ([A-Z_]+)') { $states[$Matches[1]] = $Matches[2] }
script/synology-agent-script.ps1:1490:        }
script/synology-agent-script.ps1:1491:    }
script/synology-agent-script.ps1:1492:    $rows = @()
script/synology-agent-script.ps1:1493:    foreach ($b in $list) {
script/synology-agent-script.ps1:1494:        $st = if ($states.Contains($b)) { $states[$b] } else { 'NO_RESULT' }
script/synology-agent-script.ps1:1495:        if ($st -in 'ARCHIVED', 'ALREADY') {
script/synology-agent-script.ps1:1496:            $f = Invoke-GitIn -Repo $ClonePath -GitArgs @('fetch', '-q', 'origin', "refs/heads/archive/${b}:refs/heads/archive/$b")
script/synology-agent-script.ps1:1497:            $c = [string]$cloneHeads[$b]
script/synology-agent-script.ps1:1498:            if ($c) { Invoke-GitIn -Repo $ClonePath -GitArgs @('update-ref', '-d', "refs/heads/$b", $c) | Out-Null }
script/synology-agent-script.ps1:1499:            Invoke-GitIn -Repo $ClonePath -GitArgs @('update-ref', '-d', "refs/remotes/origin/$b") | Out-Null
script/synology-agent-script.ps1:1500:            if ($f.Code -ne 0) { $st = 'clone-fetch-archive-failed' }
script/synology-agent-script.ps1:1501:        }
script/synology-agent-script.ps1:1502:        $a = ((Invoke-GitIn -Repo $ClonePath -GitArgs @('rev-parse', '-q', '--verify', "refs/heads/archive/$b")).Out -join '').Trim()
script/synology-agent-script.ps1:1503:        $rows += [ordered]@{ name = $b; state = $st; archive = "archive/$b"; sha = $a }
script/synology-agent-script.ps1:1504:    }
script/synology-agent-script.ps1:1505:    $bad = @($rows | Where-Object { $_.state -notin 'ARCHIVED', 'ALREADY' })
script/synology-agent-script.ps1:1506:    $result = [ordered]@{ ok = ($bad.Count -eq 0); repo_name = $RepoName; archived_count = ($rows.Count - $bad.Count); failed_count = $bad.Count; branches = $rows }
script/synology-agent-script.ps1:1507:    Write-Output ($result | ConvertTo-Json -Compress -Depth 5)
script/synology-agent-script.ps1:1508:    if (-not $result.ok) { exit 1 }
script/synology-agent-script.ps1:1509:}
script/synology-agent-script.ps1:1511:function Do-GitDeleteBranches {
script/synology-agent-script.ps1:1512:    # Closing route for a branch that has ended (v1.7.0): deletes <b> on all three layers, never forced. The branch must have the
script/synology-agent-script.ps1:1513:    # same tip on every layer that holds it (a clone copy that differs from the NAS is refused before anything moves), must not be
script/synology-agent-script.ps1:1514:    # checked out, and master/main are refused. With -Bundle the NAS tip is first saved by the backend's bundle-branch (a restore-
script/synology-agent-script.ps1:1515:    # verified git bundle under /home/jenkins/git-bundles/<repo>/); a branch that was not BUNDLED is never deleted. The delete itself
script/synology-agent-script.ps1:1516:    # is the backend's retire-branch (NAS + upstream, sha-guarded), then the clone drops its own <b> (sha-guarded) and origin/<b>.
script/synology-agent-script.ps1:1517:    if (-not $RepoName -or -not $ClonePath -or -not $RemoteRoot -or -not $Branches) { throw 'git-delete-branches requires -RepoName -ClonePath -RemoteRoot -Branches a,b' }
script/synology-agent-script.ps1:1518:    if (-not (Test-Path (Join-Path $ClonePath '.git'))) { throw "git-delete-branches: not a git clone: $ClonePath" }
script/synology-agent-script.ps1:1519:    if ($RemoteRoot -notmatch '^/') { throw "git-delete-branches: RemoteRoot '$RemoteRoot' is not a POSIX path (set MSYS_NO_PATHCONV=1 under Git Bash)" }
script/synology-agent-script.ps1:1520:    $list = @($Branches -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ })
script/synology-agent-script.ps1:1521:    Invoke-GitIn -Repo $ClonePath -GitArgs @('fetch', '-q', 'origin') | Out-Null
script/synology-agent-script.ps1:1522:    $cloneCurrent = ((Invoke-GitIn -Repo $ClonePath -GitArgs @('symbolic-ref', '-q', '--short', 'HEAD')).Out -join '').Trim()
script/synology-agent-script.ps1:1523:    $cloneHeads = Get-CloneHeads $ClonePath
script/synology-agent-script.ps1:1524:    $remote = Get-RemoteHeads $RemoteRoot
script/synology-agent-script.ps1:1525:    $states = [ordered]@{}; $shas = [ordered]@{}; $bundles = [ordered]@{}; $send = @()
script/synology-agent-script.ps1:1526:    foreach ($b in $list) {
script/synology-agent-script.ps1:1527:        $c = [string]$cloneHeads[$b]; $s = [string]$remote.Nas[$b]; $u = [string]$remote.Up[$b]
script/synology-agent-script.ps1:1528:        $held = @($c, $s, $u | Where-Object { $_ } | Select-Object -Unique)
script/synology-agent-script.ps1:1529:        if ($b -in 'master', 'main') { $states[$b] = 'refused-main'; continue }
script/synology-agent-script.ps1:1530:        if ($b -eq $cloneCurrent -or $b -eq $remote.Current) { $states[$b] = 'checked-out'; continue }
script/synology-agent-script.ps1:1531:        if ($held.Count -eq 0) { $states[$b] = 'ALREADY'; continue }
script/synology-agent-script.ps1:1532:        if ($held.Count -gt 1) { $states[$b] = 'tips-differ'; continue }
script/synology-agent-script.ps1:1533:        if ($Bundle -and -not $s) { $states[$b] = 'not-on-nas'; continue }
script/synology-agent-script.ps1:1534:        $shas[$b] = $held[0]; $send += $b
script/synology-agent-script.ps1:1535:    }
script/synology-agent-script.ps1:1536:    if ($Bundle -and $send.Count -gt 0) {
script/synology-agent-script.ps1:1537:        $entries = ($send | ForEach-Object { "$_@$($shas[$_])" }) -join ','
script/synology-agent-script.ps1:1538:        try { $bbOut = @(Invoke-Backend @{ Action = 'bundle-branch'; BranchName = $entries; RemoteRoot = $RemoteRoot }) | ForEach-Object { "$_" } }
script/synology-agent-script.ps1:1539:        catch { $bbOut = @("$($_.Exception.Message)") }
script/synology-agent-script.ps1:1540:        $bundled = @()
script/synology-agent-script.ps1:1541:        foreach ($l in ($bbOut -join ' | ') -split ' \| ') {
script/synology-agent-script.ps1:1542:            if ($l -match '^BRANCH (\S+) BUNDLED path=(\S+)') { $bundled += $Matches[1]; $bundles[$Matches[1]] = $Matches[2] }
script/synology-agent-script.ps1:1543:            elseif ($l -match '^BRANCH (\S+) ([A-Z_]+)') { $states[$Matches[1]] = "bundle-$($Matches[2])" }
script/synology-agent-script.ps1:1544:        }
script/synology-agent-script.ps1:1545:        $send = @($send | Where-Object { $bundled -contains $_ })
script/synology-agent-script.ps1:1546:    }
script/synology-agent-script.ps1:1547:    if ($send.Count -gt 0) {
script/synology-agent-script.ps1:1548:        $entries = ($send | ForEach-Object { "$_@$($shas[$_])" }) -join ','
script/synology-agent-script.ps1:1549:        try { $rbOut = @(Invoke-Backend @{ Action = 'retire-branch'; BranchName = $entries; RemoteRoot = $RemoteRoot }) | ForEach-Object { "$_" } }
script/synology-agent-script.ps1:1550:        catch { $rbOut = @("$($_.Exception.Message)") }
script/synology-agent-script.ps1:1551:        foreach ($l in ($rbOut -join ' | ') -split ' \| ') {
script/synology-agent-script.ps1:1552:            if ($l -match '^BRANCH (\S+) ([A-Z_]+)') { $states[$Matches[1]] = $Matches[2] }
script/synology-agent-script.ps1:1553:        }
script/synology-agent-script.ps1:1554:    }
script/synology-agent-script.ps1:1555:    $rows = @()
script/synology-agent-script.ps1:1556:    foreach ($b in $list) {
script/synology-agent-script.ps1:1557:        $st = if ($states.Contains($b)) { $states[$b] } else { 'NO_RESULT' }
script/synology-agent-script.ps1:1558:        if ($st -in 'RETIRED', 'ALREADY') {
script/synology-agent-script.ps1:1559:            $c = [string]$cloneHeads[$b]
script/synology-agent-script.ps1:1560:            if ($c) { Invoke-GitIn -Repo $ClonePath -GitArgs @('update-ref', '-d', "refs/heads/$b", $c) | Out-Null }
script/synology-agent-script.ps1:1561:            Invoke-GitIn -Repo $ClonePath -GitArgs @('update-ref', '-d', "refs/remotes/origin/$b") | Out-Null
script/synology-agent-script.ps1:1562:        }
script/synology-agent-script.ps1:1563:        $row = [ordered]@{ name = $b; state = $st; sha = [string]$shas[$b] }
script/synology-agent-script.ps1:1564:        if ($bundles.Contains($b)) { $row['bundle'] = $bundles[$b] }
script/synology-agent-script.ps1:1565:        $rows += $row
script/synology-agent-script.ps1:1566:    }
script/synology-agent-script.ps1:1567:    $bad = @($rows | Where-Object { $_.state -notin 'RETIRED', 'ALREADY' })
script/synology-agent-script.ps1:1568:    $result = [ordered]@{ ok = ($bad.Count -eq 0); repo_name = $RepoName; deleted_count = ($rows.Count - $bad.Count); failed_count = $bad.Count; branches = $rows }
script/synology-agent-script.ps1:1569:    Write-Output ($result | ConvertTo-Json -Compress -Depth 5)
script/synology-agent-script.ps1:1570:    if (-not $result.ok) { exit 1 }
script/synology-agent-script.ps1:1571:}
script/synology-agent-script.ps1:1573:function Do-GitSnapshotBackup {
script/synology-agent-script.ps1:1574:    # Backs up the local clone's uncommitted state (tracked changes and untracked, non-ignored files) as a commit on
script/synology-agent-script.ps1:1575:    # backup/pre-sync-<UTC ts>-clone (temporary index, parent HEAD; the real index and tree are untouched), pushes it to the NAS
script/synology-agent-script.ps1:1576:    # (origin) and upstream (backend push-branch) and verifies it on both. -Align then copies the changed files to
script/synology-agent-script.ps1:1577:    # C:\ClaudeCode\tmp\.trash\<date>\<repo>-<ts>\ and resets/cleans the tree (ignored files kept). A clean tree is a no-op.
script/synology-agent-script.ps1:1578:    if (-not $RepoName -or -not $ClonePath -or -not $RemoteRoot) { throw 'git-snapshot-backup requires -RepoName -ClonePath -RemoteRoot' }
script/synology-agent-script.ps1:1579:    if (-not (Test-Path (Join-Path $ClonePath '.git'))) { throw "git-snapshot-backup: not a git clone: $ClonePath" }
script/synology-agent-script.ps1:1580:    if ($RemoteRoot -notmatch '^/') { throw "git-snapshot-backup: RemoteRoot '$RemoteRoot' is not a POSIX path (set MSYS_NO_PATHCONV=1 under Git Bash)" }
script/synology-agent-script.ps1:1581:    $gd = ((Invoke-GitIn -Repo $ClonePath -GitArgs @('rev-parse', '--absolute-git-dir')).Out -join '').Trim()
script/synology-agent-script.ps1:1582:    foreach ($m in 'MERGE_HEAD', 'rebase-merge', 'rebase-apply') { if (Test-Path (Join-Path $gd $m)) { throw "git-snapshot-backup: a merge or rebase is in progress in $ClonePath; finish or abort it first." } }
script/synology-agent-script.ps1:1583:    $head = ((Invoke-GitIn -Repo $ClonePath -GitArgs @('rev-parse', 'HEAD')).Out -join '').Trim()
script/synology-agent-script.ps1:1584:    $dirty = @((Invoke-GitIn -Repo $ClonePath -GitArgs @('status', '--porcelain', '--untracked-files=all')).Out | Where-Object { $_ })
script/synology-agent-script.ps1:1585:    if ($dirty.Count -eq 0) {
script/synology-agent-script.ps1:1586:        Write-Output (([ordered]@{ ok = $true; repo_name = $RepoName; snapshot = $null; head = $head; aligned = $false }) | ConvertTo-Json -Compress)
script/synology-agent-script.ps1:1587:        return
script/synology-agent-script.ps1:1588:    }
script/synology-agent-script.ps1:1589:    $ts = (Get-Date).ToUniversalTime().ToString('yyyyMMdd-HHmmss')
script/synology-agent-script.ps1:1590:    $b = "backup/pre-sync-$ts-clone"
script/synology-agent-script.ps1:1591:    $idx = Join-Path ([IO.Path]::GetTempPath()) "sas-snap-$ts.idx"
script/synology-agent-script.ps1:1592:    $prevIdx = $env:GIT_INDEX_FILE
script/synology-agent-script.ps1:1593:    try {
script/synology-agent-script.ps1:1594:        $env:GIT_INDEX_FILE = $idx
script/synology-agent-script.ps1:1595:        $r1 = Invoke-GitIn -Repo $ClonePath -GitArgs @('read-tree', 'HEAD')
script/synology-agent-script.ps1:1596:        $r2 = Invoke-GitIn -Repo $ClonePath -GitArgs @('add', '-A')
script/synology-agent-script.ps1:1597:        $tree = ((Invoke-GitIn -Repo $ClonePath -GitArgs @('write-tree')).Out -join '').Trim()
script/synology-agent-script.ps1:1598:    } finally { $env:GIT_INDEX_FILE = $prevIdx; Remove-Item -LiteralPath $idx -Force -ErrorAction SilentlyContinue }
script/synology-agent-script.ps1:1599:    if ($r1.Code -ne 0 -or $r2.Code -ne 0 -or $tree -notmatch '^[0-9a-f]{40}$') { throw "git-snapshot-backup: building the snapshot tree failed: $(($r1.Out + $r2.Out) -join ' | ')" }
script/synology-agent-script.ps1:1600:    $sha = ((Invoke-GitIn -Repo $ClonePath -GitArgs @('commit-tree', $tree, '-p', 'HEAD', '-m', 'backup: snapshot of uncommitted clone tree')).Out -join '').Trim()
script/synology-agent-script.ps1:1601:    if ($sha -notmatch '^[0-9a-f]{40}$') { throw "git-snapshot-backup: commit-tree failed: $sha" }
script/synology-agent-script.ps1:1602:    $u = Invoke-GitIn -Repo $ClonePath -GitArgs @('update-ref', "refs/heads/$b", $sha, '')
script/synology-agent-script.ps1:1603:    if ($u.Code -ne 0) { throw "git-snapshot-backup: cannot create $b : $($u.Out -join ' | ')" }
script/synology-agent-script.ps1:1604:    $files = @((Invoke-GitIn -Repo $ClonePath -GitArgs @('-c', 'core.quotepath=off', 'diff', '--no-renames', '--name-status', 'HEAD', $sha)).Out | Where-Object { $_ -match '^[A-Z]\t' })
script/synology-agent-script.ps1:1605:    $p = Invoke-GitIn -Repo $ClonePath -GitArgs @('push', '-q', 'origin', "refs/heads/${b}:refs/heads/$b")
script/synology-agent-script.ps1:1606:    $pbText = ''
script/synology-agent-script.ps1:1607:    if ($p.Code -eq 0) {
script/synology-agent-script.ps1:1608:        try { $pbText = (@(Invoke-Backend @{ Action = 'push-branch'; BranchName = $b; RemoteRoot = $RemoteRoot }) | ForEach-Object { "$_" }) -join ' | ' }
script/synology-agent-script.ps1:1609:        catch { $pbText = "$($_.Exception.Message)" }
script/synology-agent-script.ps1:1610:    }
script/synology-agent-script.ps1:1611:    $remote = Get-RemoteHeads $RemoteRoot
script/synology-agent-script.ps1:1612:    $verified = ($remote.Nas[$b] -eq $sha -and $remote.Up[$b] -eq $sha)
script/synology-agent-script.ps1:1613:    $result = [ordered]@{
script/synology-agent-script.ps1:1614:        ok = $verified; repo_name = $RepoName; snapshot = $b; sha = $sha; head = $head
script/synology-agent-script.ps1:1615:        files = @($files | ForEach-Object { $_ -replace "`t", ' ' }); nas = [string]$remote.Nas[$b]; upstream = [string]$remote.Up[$b]; aligned = $false
script/synology-agent-script.ps1:1616:    }
script/synology-agent-script.ps1:1617:    if (-not $verified) {
script/synology-agent-script.ps1:1618:        $result['reason'] = if ($p.Code -ne 0) { "push-to-nas-failed: $(($p.Out | Select-Object -Last 2) -join ' | ')" } elseif ($pbText -match 'GL-HOOK-ERR|SECRET_SCANNER') { 'SECRET_SCANNER_REJECTED' } else { "upstream-not-verified: $pbText" }
script/synology-agent-script.ps1:1619:    } elseif ($Align) {
script/synology-agent-script.ps1:1620:        $copyDir = Join-Path 'C:\ClaudeCode\tmp\.trash' (Join-Path $ts.Substring(0, 8) "$RepoName-$ts")
script/synology-agent-script.ps1:1621:        $keep = @((Invoke-GitIn -Repo $ClonePath -GitArgs @('-c', 'core.quotepath=off', 'diff', '--no-renames', '--name-only', '--diff-filter=d', 'HEAD', $sha)).Out | Where-Object { $_ })
script/synology-agent-script.ps1:1622:        foreach ($f in $keep) {
script/synology-agent-script.ps1:1623:            $src = Join-Path $ClonePath $f
script/synology-agent-script.ps1:1624:            if (Test-Path -LiteralPath $src -PathType Leaf) {
script/synology-agent-script.ps1:1625:                $dst = Join-Path $copyDir $f
script/synology-agent-script.ps1:1626:                New-Item -ItemType Directory -Force -Path (Split-Path $dst -Parent) | Out-Null
script/synology-agent-script.ps1:1627:                Copy-Item -LiteralPath $src -Destination $dst -Force
script/synology-agent-script.ps1:1628:            }
script/synology-agent-script.ps1:1629:        }
script/synology-agent-script.ps1:1630:        Invoke-GitIn -Repo $ClonePath -GitArgs @('reset', '-q', '--hard', 'HEAD') | Out-Null
script/synology-agent-script.ps1:1631:        Invoke-GitIn -Repo $ClonePath -GitArgs @('clean', '-fdq') | Out-Null
script/synology-agent-script.ps1:1632:        $left = @((Invoke-GitIn -Repo $ClonePath -GitArgs @('status', '--porcelain', '--untracked-files=all')).Out | Where-Object { $_ })
script/synology-agent-script.ps1:1633:        $result['aligned'] = ($left.Count -eq 0); $result['copy'] = $copyDir
script/synology-agent-script.ps1:1634:        if ($left.Count -ne 0) { $result['ok'] = $false; $result['reason'] = "align-not-clean: $($left -join ' | ')" }
script/synology-agent-script.ps1:1635:    }
script/synology-agent-script.ps1:1636:    Write-Output ($result | ConvertTo-Json -Compress -Depth 5)
script/synology-agent-script.ps1:1637:    if (-not $result.ok) { exit 1 }
script/synology-agent-script.ps1:1638:}
script/synology-agent-script.ps1:1640:# -- describe ------------------------------------------------------------------------
script/synology-agent-script.ps1:1642:function Do-Describe {
script/synology-agent-script.ps1:1643:    $manifest = [ordered]@{
script/synology-agent-script.ps1:1644:        name    = 'synology-agent-script'
script/synology-agent-script.ps1:1645:        version = 'v1.11.0'
script/synology-agent-script.ps1:1646:        actions = @(
script/synology-agent-script.ps1:1647:            'describe',
script/synology-agent-script.ps1:1648:            'skills-drift','skills-sync-folder','skills-add','skills-delete','skills-init','skills-show-config',
script/synology-agent-script.ps1:1649:            'memory-read','memory-write','memory-list','memory-find','memory-update-index',
script/synology-agent-script.ps1:1650:            'archive-move','executions-audit','guarded-replace',
script/synology-agent-script.ps1:1651:            'git-sync-status','git-sync-ff','git-sync-test-merge','git-sync-upload-ahead','git-sync-branches',
script/synology-agent-script.ps1:1652:            'git-archive-branches','git-snapshot-backup','git-delete-branches'
script/synology-agent-script.ps1:1653:        )
script/synology-agent-script.ps1:1654:    }
script/synology-agent-script.ps1:1655:    Write-Output ($manifest | ConvertTo-Json -Compress)
script/synology-agent-script.ps1:1656:}
script/synology-agent-script.ps1:1658:# -- dispatch --------------------------------------------------------------------------
script/synology-agent-script.ps1:1660:switch ($Action) {
script/synology-agent-script.ps1:1661:    'describe'           { Do-Describe; break }
script/synology-agent-script.ps1:1662:    'skills-drift'       { Do-SkillsDrift; break }
script/synology-agent-script.ps1:1663:    'skills-sync-folder' { Do-SkillsSyncFolder; break }
script/synology-agent-script.ps1:1664:    'skills-add'         { Do-SkillsAdd; break }
script/synology-agent-script.ps1:1665:    'skills-delete'      { Do-SkillsDelete; break }
script/synology-agent-script.ps1:1666:    'skills-init'        { Do-SkillsInit; break }
script/synology-agent-script.ps1:1667:    'skills-show-config' { Do-SkillsShowConfig; break }
script/synology-agent-script.ps1:1668:    'memory-read'        { Do-MemoryRead; break }
script/synology-agent-script.ps1:1669:    'memory-write'       { Do-MemoryWrite; break }
script/synology-agent-script.ps1:1670:    'memory-list'        { Do-MemoryList; break }
script/synology-agent-script.ps1:1671:    'memory-find'        { Do-MemoryFind; break }
script/synology-agent-script.ps1:1672:    'memory-update-index'{ Do-MemoryUpdateIndex; break }
script/synology-agent-script.ps1:1673:    'archive-move'       { Do-ArchiveMove; break }
script/synology-agent-script.ps1:1674:    'executions-audit'   { Do-ExecutionsAudit; break }
script/synology-agent-script.ps1:1675:    'guarded-replace'    { Do-GuardedReplace; break }
script/synology-agent-script.ps1:1676:    'git-sync-status'    { Do-GitSyncStatus; break }
script/synology-agent-script.ps1:1677:    'git-sync-ff'         { Do-GitSyncFf; break }
script/synology-agent-script.ps1:1678:    'git-sync-test-merge' { Do-GitSyncTestMerge; break }
script/synology-agent-script.ps1:1679:    'git-sync-upload-ahead' { Do-GitSyncUploadAhead; break }
script/synology-agent-script.ps1:1680:    'git-sync-branches'     { Do-GitSyncBranches; break }
script/synology-agent-script.ps1:1681:    'git-archive-branches'  { Do-GitArchiveBranches; break }
script/synology-agent-script.ps1:1682:    'git-snapshot-backup'   { Do-GitSnapshotBackup; break }
script/synology-agent-script.ps1:1683:    'git-delete-branches'   { Do-GitDeleteBranches; break }
script/synology-agent-script.ps1:1684:}
tests/self/upload-ahead-dirty-verified.ps1:1:#requires -Version 5.1
tests/self/upload-ahead-dirty-verified.ps1:2:# git-sync-upload-ahead dirty-worktree result (v1.11.0): the upload is already verified (verify-published) before the local dirty
tests/self/upload-ahead-dirty-verified.ps1:3:# check, so the dirty-worktree result carries verified = $true and says the local clone was not aligned; a stale index stat is
tests/self/upload-ahead-dirty-verified.ps1:4:# refreshed (git update-index -q --refresh) before both status --porcelain checks so it is not reported as dirty.
tests/self/upload-ahead-dirty-verified.ps1:5:# Offline: AST / text checks of the wrapper source, SKILL.md and README.md. The behaviour itself is tested in
tests/self/upload-ahead-dirty-verified.ps1:6:# tests/git-sync-upload-ahead.tests.ps1 (-Only dirty-worktree-aborts | stale-stat-not-dirty).
tests/self/upload-ahead-dirty-verified.ps1:7:$ErrorActionPreference = 'Stop'
tests/self/upload-ahead-dirty-verified.ps1:8:$assetRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
tests/self/upload-ahead-dirty-verified.ps1:9:$src = Join-Path $assetRoot 'script\synology-agent-script.ps1'
tests/self/upload-ahead-dirty-verified.ps1:10:$skillPath = Join-Path $assetRoot 'SKILL.md'
tests/self/upload-ahead-dirty-verified.ps1:11:$readmePath = Join-Path $assetRoot 'README.md'
tests/self/upload-ahead-dirty-verified.ps1:12:foreach ($p in @($src, $skillPath, $readmePath)) { if (-not (Test-Path -LiteralPath $p)) { Write-Host "FAIL: missing $p"; exit 1 } }
tests/self/upload-ahead-dirty-verified.ps1:13:$tokens = $null; $errs = $null
tests/self/upload-ahead-dirty-verified.ps1:14:$ast = [System.Management.Automation.Language.Parser]::ParseFile($src, [ref]$tokens, [ref]$errs)
tests/self/upload-ahead-dirty-verified.ps1:15:if ($errs -and $errs.Count) { Write-Host "FAIL: parse errors: $($errs[0].Message)"; exit 1 }
tests/self/upload-ahead-dirty-verified.ps1:16:$fail = @()
tests/self/upload-ahead-dirty-verified.ps1:17:function FindFn([string]$name) { return $ast.Find({ param($n) $n -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $n.Name -eq $name }, $true) }
tests/self/upload-ahead-dirty-verified.ps1:18:function VerNewer([string]$text) {
tests/self/upload-ahead-dirty-verified.ps1:19:    # true when the first v<a>.<b>.<c> in $text is greater than v1.10.0
tests/self/upload-ahead-dirty-verified.ps1:20:    $m = [regex]::Match($text, 'v(\d+)\.(\d+)\.(\d+)')
tests/self/upload-ahead-dirty-verified.ps1:21:    if (-not $m.Success) { return $false }
tests/self/upload-ahead-dirty-verified.ps1:22:    $a = [int]$m.Groups[1].Value; $b = [int]$m.Groups[2].Value
tests/self/upload-ahead-dirty-verified.ps1:23:    return (($a -gt 1) -or ($a -eq 1 -and $b -gt 10))
tests/self/upload-ahead-dirty-verified.ps1:24:}
tests/self/upload-ahead-dirty-verified.ps1:26:# (a) the dirty-worktree failure result of Complete-UploadAlignment carries verified = $true
tests/self/upload-ahead-dirty-verified.ps1:27:$cua = FindFn 'Complete-UploadAlignment'
tests/self/upload-ahead-dirty-verified.ps1:28:if (-not $cua) { $fail += 'Complete-UploadAlignment not found' }
tests/self/upload-ahead-dirty-verified.ps1:29:else {
tests/self/upload-ahead-dirty-verified.ps1:30:    $body = $cua.Body.Extent.Text
tests/self/upload-ahead-dirty-verified.ps1:31:    $i = $body.IndexOf("'dirty-worktree'")
tests/self/upload-ahead-dirty-verified.ps1:32:    if ($i -lt 0) { $fail += "no 'dirty-worktree' result in Complete-UploadAlignment" }
tests/self/upload-ahead-dirty-verified.ps1:33:    else {
tests/self/upload-ahead-dirty-verified.ps1:34:        $tail = $body.Substring($i)
tests/self/upload-ahead-dirty-verified.ps1:35:        $j = $tail.IndexOf('return $r')
tests/self/upload-ahead-dirty-verified.ps1:36:        if ($j -lt 0) { $fail += 'dirty-worktree result is not returned through $r' }
tests/self/upload-ahead-dirty-verified.ps1:37:        else {
tests/self/upload-ahead-dirty-verified.ps1:38:            $seg = $tail.Substring(0, $j)
tests/self/upload-ahead-dirty-verified.ps1:39:            if ($seg -notmatch 'verified\s*=\s*\$true') { $fail += 'dirty-worktree result does not carry verified = $true' }
tests/self/upload-ahead-dirty-verified.ps1:40:            if ($seg -notmatch 'local_aligned\s*=\s*\$false') { $fail += 'dirty-worktree result does not carry local_aligned = $false' }
tests/self/upload-ahead-dirty-verified.ps1:41:        }
tests/self/upload-ahead-dirty-verified.ps1:42:    }
tests/self/upload-ahead-dirty-verified.ps1:43:}
tests/self/upload-ahead-dirty-verified.ps1:45:# (b) update-index and --refresh come before status --porcelain, in both functions that check for a dirty tree
tests/self/upload-ahead-dirty-verified.ps1:46:foreach ($n in @('Complete-UploadAlignment', 'Invoke-DivergedRebase')) {
tests/self/upload-ahead-dirty-verified.ps1:47:    $fn = FindFn $n
tests/self/upload-ahead-dirty-verified.ps1:48:    if (-not $fn) { $fail += "$n not found"; continue }
tests/self/upload-ahead-dirty-verified.ps1:49:    $b = $fn.Body.Extent.Text
tests/self/upload-ahead-dirty-verified.ps1:50:    $iu = $b.IndexOf("'update-index'")
tests/self/upload-ahead-dirty-verified.ps1:51:    $ir = $b.IndexOf("'--refresh'")
tests/self/upload-ahead-dirty-verified.ps1:52:    $is = $b.IndexOf("'status', '--porcelain'")
tests/self/upload-ahead-dirty-verified.ps1:53:    if ($iu -lt 0 -or $ir -lt 0) { $fail += "$n does not run git update-index --refresh"; continue }
tests/self/upload-ahead-dirty-verified.ps1:54:    if ($is -lt 0) { $fail += "$n has no status --porcelain check"; continue }
tests/self/upload-ahead-dirty-verified.ps1:55:    if (-not ($iu -lt $is -and $ir -lt $is)) { $fail += "$n runs update-index/--refresh after status --porcelain" }
tests/self/upload-ahead-dirty-verified.ps1:56:}
tests/self/upload-ahead-dirty-verified.ps1:58:# (c) version: wrapper header, describe and SKILL.md frontmatter are the same and newer than v1.10.0
tests/self/upload-ahead-dirty-verified.ps1:59:$lines = Get-Content -LiteralPath $src
tests/self/upload-ahead-dirty-verified.ps1:60:$hv = [regex]::Match($lines[0], 'synology-agent-script\.ps1\s+(v\d+\.\d+\.\d+)').Groups[1].Value
tests/self/upload-ahead-dirty-verified.ps1:61:if (-not $hv -or -not (VerNewer $hv)) { $fail += "wrapper header version is not newer than v1.10.0: $($lines[0])" }
tests/self/upload-ahead-dirty-verified.ps1:62:$desc = FindFn 'Do-Describe'
tests/self/upload-ahead-dirty-verified.ps1:63:$dv = ''
tests/self/upload-ahead-dirty-verified.ps1:64:if ($desc) { $dv = [regex]::Match($desc.Body.Extent.Text, "version\s*=\s*'(v\d+\.\d+\.\d+)'").Groups[1].Value }
tests/self/upload-ahead-dirty-verified.ps1:65:if (-not $dv -or -not (VerNewer $dv)) { $fail += "describe version is not newer than v1.10.0: '$dv'" }
tests/self/upload-ahead-dirty-verified.ps1:66:$skill = Get-Content -Raw -LiteralPath $skillPath
tests/self/upload-ahead-dirty-verified.ps1:67:$sv = [regex]::Match($skill, '(?m)^version:\s*(v\d+\.\d+\.\d+)\s*$').Groups[1].Value
tests/self/upload-ahead-dirty-verified.ps1:68:if (-not $sv -or -not (VerNewer $sv)) { $fail += "SKILL.md frontmatter version is not newer than v1.10.0: '$sv'" }
tests/self/upload-ahead-dirty-verified.ps1:69:if ($hv -and $dv -and $sv -and -not (($hv -eq $dv) -and ($dv -eq $sv))) { $fail += "versions differ: header $hv describe $dv SKILL.md $sv" }
tests/self/upload-ahead-dirty-verified.ps1:71:# (d) SKILL.md and README.md say the dirty-worktree result carries verified and that update-index refreshes the index
tests/self/upload-ahead-dirty-verified.ps1:72:$readme = Get-Content -Raw -LiteralPath $readmePath
tests/self/upload-ahead-dirty-verified.ps1:73:foreach ($doc in @(@('SKILL.md', $skill), @('README.md', $readme))) {
tests/self/upload-ahead-dirty-verified.ps1:74:    $name = $doc[0]; $text = [string]$doc[1]
tests/self/upload-ahead-dirty-verified.ps1:75:    if ($text -notmatch 'update-index') { $fail += "$name does not mention update-index" }
tests/self/upload-ahead-dirty-verified.ps1:76:    $ok = $false
tests/self/upload-ahead-dirty-verified.ps1:77:    foreach ($l in ($text -split "`n")) { if ($l -match 'dirty-worktree' -and $l -match 'verified') { $ok = $true } }
tests/self/upload-ahead-dirty-verified.ps1:78:    if (-not $ok) { $fail += "$name has no line tying dirty-worktree to verified" }
tests/self/upload-ahead-dirty-verified.ps1:79:}
tests/self/upload-ahead-dirty-verified.ps1:81:if ($fail.Count -gt 0) { $fail | ForEach-Object { Write-Host "FAIL: $_" }; exit 1 }
tests/self/upload-ahead-dirty-verified.ps1:82:Write-Host 'PASS: upload-ahead dirty-worktree result is verified, index refreshed before status, docs and versions in step'
tests/self/upload-ahead-dirty-verified.ps1:83:exit 0
tests/git-sync-upload-ahead.tests.ps1:1:# git-sync-upload-ahead.tests.ps1
tests/git-sync-upload-ahead.tests.ps1:2:# Branch 4 (local-ahead-upload-glue, 2026-10-02) -- verifies the new
tests/git-sync-upload-ahead.tests.ps1:3:# synology-agent-script.ps1 -Action git-sync-upload-ahead, which glues the
tests/git-sync-upload-ahead.tests.ps1:4:# local LOCAL_AHEAD convergence path to Branch 3's NAS-side sync-upload-ahead
tests/git-sync-upload-ahead.tests.ps1:5:# action on synology-git-backend.ps1.
tests/git-sync-upload-ahead.tests.ps1:6:#
tests/git-sync-upload-ahead.tests.ps1:7:# Items 1-4 run fully offline against local bare-repo fixtures with a STUB
tests/git-sync-upload-ahead.tests.ps1:8:# backend script substituted via -ConfigPath (same isolation technique as
tests/git-sync-upload-ahead.tests.ps1:9:# tests/git-sync-local-convergence.tests.ps1's no-SSH-dependency bare
tests/git-sync-upload-ahead.tests.ps1:10:# fixtures) -- no network, no real synology-git-backend.ps1 invocation.
tests/git-sync-upload-ahead.tests.ps1:11:# Item 5 is the sole live-SSH scenario, against a disposable NAS repo path
tests/git-sync-upload-ahead.tests.ps1:12:# (same technique as synology-git-backend's nas-sync-actions.tests.ps1
tests/git-sync-upload-ahead.tests.ps1:13:# no-crlf-pollution case).
tests/git-sync-upload-ahead.tests.ps1:14:#
tests/git-sync-upload-ahead.tests.ps1:15:# Usage: -Only git-show-lf-normalization | trailing-blank-lines-preserved |
tests/git-sync-upload-ahead.tests.ps1:16:#               binary-png-roundtrip-exact | binary-exe-roundtrip-exact |
tests/git-sync-upload-ahead.tests.ps1:17:#               filemap-and-delete-dispatch |
tests/git-sync-upload-ahead.tests.ps1:18:#               local-align-after-success | dirty-worktree-aborts |
tests/git-sync-upload-ahead.tests.ps1:19:#               force-forwarded | tempworktree-forwarded | base-commit-forwarded | diverged-refused | fetch-failed-refused |
tests/git-sync-upload-ahead.tests.ps1:20:#               main-tree-lags-upstream-refused | lagging-main-tree-merge-ff | diverged-rebase-publish | align-to-published-tip |
tests/git-sync-upload-ahead.tests.ps1:21:#               unpublished-local-commit-kept | merge-ff-refused-stops | failure-records-in-queue-sheet | e2e-tempworktree-lag-heal |
tests/git-sync-upload-ahead.tests.ps1:22:#               end-to-end-disposable-repo-lf-roundtrip |
tests/git-sync-upload-ahead.tests.ps1:23:#               e2e-modify-tracked-file | all
tests/git-sync-upload-ahead.tests.ps1:24:#        (default: all)
tests/git-sync-upload-ahead.tests.ps1:25:# Exit: 0 pass, 1 fail
tests/git-sync-upload-ahead.tests.ps1:27:param([string]$Only = 'all')
tests/git-sync-upload-ahead.tests.ps1:29:$ErrorActionPreference = 'Stop'
tests/git-sync-upload-ahead.tests.ps1:30:$script:failures = @()
tests/git-sync-upload-ahead.tests.ps1:31:$root = Join-Path $PSScriptRoot '..'
tests/git-sync-upload-ahead.tests.ps1:32:$scriptPath = Join-Path $root 'script\synology-agent-script.ps1'
tests/git-sync-upload-ahead.tests.ps1:34:function Assert-True {
tests/git-sync-upload-ahead.tests.ps1:35:    param([bool]$Condition, [string]$Note)
tests/git-sync-upload-ahead.tests.ps1:36:    if (-not $Condition) { $script:failures += $Note }
tests/git-sync-upload-ahead.tests.ps1:37:}
tests/git-sync-upload-ahead.tests.ps1:39:function Assert-Equal {
tests/git-sync-upload-ahead.tests.ps1:40:    param($Expected, $Actual, [string]$Note)
tests/git-sync-upload-ahead.tests.ps1:41:    if ($Expected -ne $Actual) { $script:failures += "$Note -- expected [$Expected] actual [$Actual]" }
tests/git-sync-upload-ahead.tests.ps1:42:}
tests/git-sync-upload-ahead.tests.ps1:44:function New-TempDir {
tests/git-sync-upload-ahead.tests.ps1:45:    $p = Join-Path ([IO.Path]::GetTempPath()) ("gsua-test-" + [Guid]::NewGuid().ToString('N'))
tests/git-sync-upload-ahead.tests.ps1:46:    New-Item -ItemType Directory -Path $p | Out-Null
tests/git-sync-upload-ahead.tests.ps1:47:    return $p
tests/git-sync-upload-ahead.tests.ps1:48:}
tests/git-sync-upload-ahead.tests.ps1:50:function Invoke-GitQuiet {
tests/git-sync-upload-ahead.tests.ps1:51:    param([string[]]$GitArgs)
tests/git-sync-upload-ahead.tests.ps1:52:    $prevEAP = $ErrorActionPreference
tests/git-sync-upload-ahead.tests.ps1:53:    $ErrorActionPreference = 'Continue'
tests/git-sync-upload-ahead.tests.ps1:54:    try { & git @GitArgs 2>&1 | Out-Null } finally { $ErrorActionPreference = $prevEAP }
tests/git-sync-upload-ahead.tests.ps1:55:}
tests/git-sync-upload-ahead.tests.ps1:57:function New-StubConfig {
tests/git-sync-upload-ahead.tests.ps1:58:    # Writes a config.json pointing synologyGitBackendPath at a STUB script
tests/git-sync-upload-ahead.tests.ps1:59:    # (not the real synology-git-backend.ps1) so items 1-4 never touch the
tests/git-sync-upload-ahead.tests.ps1:60:    # network. The stub captures every FileMapFile entry's raw bytes plus
tests/git-sync-upload-ahead.tests.ps1:61:    # -DeletePaths/-RemoteRoot into $CaptureDir/report.json, appends one line
tests/git-sync-upload-ahead.tests.ps1:62:    # per invocation to $CaptureDir/invocations.log (so tests can assert a
tests/git-sync-upload-ahead.tests.ps1:63:    # single-dispatch invariant), and -- when $PushSimSource/$PushSimTarget
tests/git-sync-upload-ahead.tests.ps1:64:    # are supplied -- pushes the calling clone's current branch into the
tests/git-sync-upload-ahead.tests.ps1:65:    # bare "nas" fixture to simulate "the NAS commit succeeded and is now
tests/git-sync-upload-ahead.tests.ps1:66:    # fetchable", so the local-align step has something real to fetch.
tests/git-sync-upload-ahead.tests.ps1:67:    param([string]$TmpDir, [string]$CaptureDir, [string]$PushSimSource, [string]$PushSimTarget, [string]$PushSimBranch)
tests/git-sync-upload-ahead.tests.ps1:69:    $stubPath = Join-Path $TmpDir 'stub-backend.ps1'
tests/git-sync-upload-ahead.tests.ps1:70:    $stubLines = @(
tests/git-sync-upload-ahead.tests.ps1:71:        'param(',
tests/git-sync-upload-ahead.tests.ps1:72:        '    [string]$Action,',
tests/git-sync-upload-ahead.tests.ps1:73:        '    [string]$RemoteHost,',
tests/git-sync-upload-ahead.tests.ps1:74:        '    [int]$Port,',
tests/git-sync-upload-ahead.tests.ps1:75:        '    [string]$SshUser,',
tests/git-sync-upload-ahead.tests.ps1:76:        '    [string]$SshKey,',
tests/git-sync-upload-ahead.tests.ps1:77:        '    [string]$RemoteRoot,',
tests/git-sync-upload-ahead.tests.ps1:78:        '    [string]$FileMapFile,',
tests/git-sync-upload-ahead.tests.ps1:79:        '    [string]$DeletePaths,',
tests/git-sync-upload-ahead.tests.ps1:80:        '    [string]$Message,',
tests/git-sync-upload-ahead.tests.ps1:81:        '    [string]$MessageFile,',
tests/git-sync-upload-ahead.tests.ps1:82:        '    [switch]$Force,',
tests/git-sync-upload-ahead.tests.ps1:83:        '    [string]$BaseCommit,',
tests/git-sync-upload-ahead.tests.ps1:84:        '    [switch]$TempWorktree,',
tests/git-sync-upload-ahead.tests.ps1:85:        '    [string]$BranchName,',
tests/git-sync-upload-ahead.tests.ps1:86:        '    [string]$Commit',
tests/git-sync-upload-ahead.tests.ps1:87:        ')',
tests/git-sync-upload-ahead.tests.ps1:88:        '$ErrorActionPreference = ''Stop''',
tests/git-sync-upload-ahead.tests.ps1:89:        '# v1.3.9: the wrapper reads the real upstream tip from the NAS leg first. Answered without touching invocations.log / report.json.',
tests/git-sync-upload-ahead.tests.ps1:90:        '# v1.4.0: the wrapper reads it again after the upload, so with GSUA_STUB_LIVE_ORIGIN (the clone''s origin, a bare repo that stands for both',
tests/git-sync-upload-ahead.tests.ps1:91:        '# the main tree and upstream) the answer follows that repo live; GSUA_STUB_UPSTREAM_OVERRIDE still pins a lagging main tree.',
tests/git-sync-upload-ahead.tests.ps1:92:        'if ($Action -eq ''nas-rev-sync'') {',
tests/git-sync-upload-ahead.tests.ps1:93:        '    $tipSha = $env:GSUA_STUB_UPSTREAM_SHA',
tests/git-sync-upload-ahead.tests.ps1:94:        '    $headSha = $(if ($env:GSUA_STUB_MAIN_HEAD) { $env:GSUA_STUB_MAIN_HEAD } else { $tipSha })',
tests/git-sync-upload-ahead.tests.ps1:95:        '    if ($env:GSUA_STUB_LIVE_ORIGIN -and -not $env:GSUA_STUB_UPSTREAM_OVERRIDE) {',
tests/git-sync-upload-ahead.tests.ps1:96:        '        $lsr = (& git ls-remote $env:GSUA_STUB_LIVE_ORIGIN refs/heads/master 2>$null | Select-Object -First 1)',
tests/git-sync-upload-ahead.tests.ps1:97:        '        if ($lsr) { $tipSha = ("$lsr" -split ''\s+'')[0]; $headSha = $tipSha }',
tests/git-sync-upload-ahead.tests.ps1:98:        '    }',
tests/git-sync-upload-ahead.tests.ps1:99:        '    Write-Output ((@{ dirty = $false; dirty_files = @(); head_sha = $headSha; upstream_sha = $tipSha; ahead = 0; behind = 0; counts_known = $true } | ConvertTo-Json -Compress))',
tests/git-sync-upload-ahead.tests.ps1:100:        '    exit 0',
tests/git-sync-upload-ahead.tests.ps1:101:        '}',
tests/git-sync-upload-ahead.tests.ps1:102:        '# v1.4.0: merge-ff (the wrapper heals a lagging main tree) and verify-published are answered without touching invocations.log; v1.8.0: so is record-note (the wrapper records its own failures).',
tests/git-sync-upload-ahead.tests.ps1:103:        'if ($Action -eq ''merge-ff'' -or $Action -eq ''verify-published'' -or $Action -eq ''record-note'') { exit 0 }',
tests/git-sync-upload-ahead.tests.ps1:104:        '$captureDir = $env:GSUA_STUB_CAPTURE_DIR',
tests/git-sync-upload-ahead.tests.ps1:105:        'if (-not $captureDir) { Write-Error "GSUA_STUB_CAPTURE_DIR not set"; exit 9 }',
tests/git-sync-upload-ahead.tests.ps1:106:        'New-Item -ItemType Directory -Path $captureDir -Force | Out-Null',
tests/git-sync-upload-ahead.tests.ps1:107:        'Add-Content -Path (Join-Path $captureDir ''invocations.log'') -Value ([DateTimeOffset]::UtcNow.ToString(''o''))',
tests/git-sync-upload-ahead.tests.ps1:108:        '',
tests/git-sync-upload-ahead.tests.ps1:109:        '$report = [ordered]@{ action = $Action; remote_root = $RemoteRoot; delete_paths = $DeletePaths; force = $Force.IsPresent; base_commit = $BaseCommit; temp_worktree = $TempWorktree.IsPresent; entries = @() }',
tests/git-sync-upload-ahead.tests.ps1:110:        'if ($FileMapFile -and (Test-Path $FileMapFile)) {',
tests/git-sync-upload-ahead.tests.ps1:111:        '    $fmJson = [IO.File]::ReadAllText($FileMapFile, [Text.Encoding]::UTF8)',
tests/git-sync-upload-ahead.tests.ps1:112:        '    $fmParsed = ConvertFrom-Json -InputObject $fmJson',
tests/git-sync-upload-ahead.tests.ps1:113:        '    $entries = @($fmParsed)',
tests/git-sync-upload-ahead.tests.ps1:114:        '    foreach ($e in $entries) {',
tests/git-sync-upload-ahead.tests.ps1:115:        '        $bytes = [IO.File]::ReadAllBytes($e.local)',
tests/git-sync-upload-ahead.tests.ps1:116:        '        $hex = ($bytes | ForEach-Object { $_.ToString(''x2'') }) -join '' ''',
tests/git-sync-upload-ahead.tests.ps1:117:        '        $hasBom = ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF)',
tests/git-sync-upload-ahead.tests.ps1:118:        '        $report.entries += [ordered]@{ remote = $e.remote; hex = $hex; has_bom = $hasBom }',
tests/git-sync-upload-ahead.tests.ps1:119:        '    }',
tests/git-sync-upload-ahead.tests.ps1:120:        '}',
tests/git-sync-upload-ahead.tests.ps1:121:        '[IO.File]::WriteAllText((Join-Path $captureDir ''report.json''), ($report | ConvertTo-Json -Depth 6), [Text.UTF8Encoding]::new($false))',
tests/git-sync-upload-ahead.tests.ps1:122:        '',
tests/git-sync-upload-ahead.tests.ps1:123:        '$pushSrc = $env:GSUA_STUB_PUSH_SOURCE',
tests/git-sync-upload-ahead.tests.ps1:124:        '$pushTgt = $env:GSUA_STUB_PUSH_TARGET',
tests/git-sync-upload-ahead.tests.ps1:125:        '$pushBr  = $env:GSUA_STUB_PUSH_BRANCH',
tests/git-sync-upload-ahead.tests.ps1:126:        'if ($pushSrc -and $pushTgt -and $pushBr) {',
tests/git-sync-upload-ahead.tests.ps1:127:        '    $prevEAP = $ErrorActionPreference; $ErrorActionPreference = ''Continue''',
tests/git-sync-upload-ahead.tests.ps1:128:        '    try { & git --git-dir (Join-Path $pushSrc ''.git'') push -q -f $pushTgt "HEAD:refs/heads/$pushBr" 2>&1 | Out-Null } finally { $ErrorActionPreference = $prevEAP }',
tests/git-sync-upload-ahead.tests.ps1:129:        '}',
tests/git-sync-upload-ahead.tests.ps1:130:        '',
tests/git-sync-upload-ahead.tests.ps1:131:        'Write-Output "OK stub sync-upload-ahead: $($report.entries.Count) file(s), deletes=[$DeletePaths]"',
tests/git-sync-upload-ahead.tests.ps1:132:        'exit 0'
tests/git-sync-upload-ahead.tests.ps1:133:    )
tests/git-sync-upload-ahead.tests.ps1:134:    [IO.File]::WriteAllText($stubPath, ($stubLines -join "`n"), [Text.UTF8Encoding]::new($false))
tests/git-sync-upload-ahead.tests.ps1:136:    $cfg = [ordered]@{
tests/git-sync-upload-ahead.tests.ps1:137:        remoteHost             = 'stub-host'
tests/git-sync-upload-ahead.tests.ps1:138:        port                   = 1
tests/git-sync-upload-ahead.tests.ps1:139:        sshUser                = 'stub'
tests/git-sync-upload-ahead.tests.ps1:140:        sshKey                 = 'stub-key'
tests/git-sync-upload-ahead.tests.ps1:141:        remoteRoot             = '/stub/root'
tests/git-sync-upload-ahead.tests.ps1:142:        remoteSkillsPrefix     = '03-skills'
tests/git-sync-upload-ahead.tests.ps1:143:        localSkillsDir         = $TmpDir
tests/git-sync-upload-ahead.tests.ps1:144:        synologyGitBackendPath = $stubPath
tests/git-sync-upload-ahead.tests.ps1:145:        skillsManagerPath      = $stubPath
tests/git-sync-upload-ahead.tests.ps1:146:    }
tests/git-sync-upload-ahead.tests.ps1:147:    $cfgPath = Join-Path $TmpDir 'config.json'
tests/git-sync-upload-ahead.tests.ps1:148:    [IO.File]::WriteAllText($cfgPath, ($cfg | ConvertTo-Json), [Text.UTF8Encoding]::new($false))
tests/git-sync-upload-ahead.tests.ps1:149:    return $cfgPath
tests/git-sync-upload-ahead.tests.ps1:150:}
tests/git-sync-upload-ahead.tests.ps1:152:function New-BareFixture {
tests/git-sync-upload-ahead.tests.ps1:153:    $tmp = New-TempDir
tests/git-sync-upload-ahead.tests.ps1:154:    $nas = Join-Path $tmp 'nas.git'
tests/git-sync-upload-ahead.tests.ps1:155:    $clone = Join-Path $tmp 'clone'
tests/git-sync-upload-ahead.tests.ps1:156:    $seed = Join-Path $tmp 'seed'
tests/git-sync-upload-ahead.tests.ps1:158:    Invoke-GitQuiet @('init', '-q', '--bare', $nas)
tests/git-sync-upload-ahead.tests.ps1:159:    Invoke-GitQuiet @('init', '-q', '-b', 'master', $seed)
tests/git-sync-upload-ahead.tests.ps1:161:    Push-Location $seed
tests/git-sync-upload-ahead.tests.ps1:162:    try {
tests/git-sync-upload-ahead.tests.ps1:163:        git config core.autocrlf false
tests/git-sync-upload-ahead.tests.ps1:164:        git config user.email test@example.com
tests/git-sync-upload-ahead.tests.ps1:165:        git config user.name test
tests/git-sync-upload-ahead.tests.ps1:166:        [IO.File]::WriteAllText((Join-Path $seed 'keep.txt'), "keep`n", [Text.UTF8Encoding]::new($false))
tests/git-sync-upload-ahead.tests.ps1:167:        [IO.File]::WriteAllText((Join-Path $seed 'gone.txt'), "gone`n", [Text.UTF8Encoding]::new($false))
tests/git-sync-upload-ahead.tests.ps1:168:        [IO.File]::WriteAllText((Join-Path $seed 'caf.txt'), "line-one`nline-two`n", [Text.UTF8Encoding]::new($false))
tests/git-sync-upload-ahead.tests.ps1:169:        git add -A
tests/git-sync-upload-ahead.tests.ps1:170:        git commit -q -m init
tests/git-sync-upload-ahead.tests.ps1:171:        git remote add origin $nas
tests/git-sync-upload-ahead.tests.ps1:172:        Invoke-GitQuiet @('push', '-q', 'origin', 'HEAD:master')
tests/git-sync-upload-ahead.tests.ps1:173:    } finally { Pop-Location }
tests/git-sync-upload-ahead.tests.ps1:175:    Invoke-GitQuiet @('clone', '-q', $nas, $clone)
tests/git-sync-upload-ahead.tests.ps1:176:    Push-Location $clone
tests/git-sync-upload-ahead.tests.ps1:177:    try {
tests/git-sync-upload-ahead.tests.ps1:178:        git config user.email test@example.com
tests/git-sync-upload-ahead.tests.ps1:179:        git config user.name test
tests/git-sync-upload-ahead.tests.ps1:180:        # The ambient (machine-global) git config may have core.autocrlf=true,
tests/git-sync-upload-ahead.tests.ps1:181:        # which would have CRLF-polluted this clone's working-tree checkout at
tests/git-sync-upload-ahead.tests.ps1:182:        # clone time -- for every file, not just whichever one a scenario means
tests/git-sync-upload-ahead.tests.ps1:183:        # to test. Force autocrlf off and re-checkout from HEAD so the working
tests/git-sync-upload-ahead.tests.ps1:184:        # tree starts byte-exact with the (LF-only) committed blobs, uniformly
tests/git-sync-upload-ahead.tests.ps1:185:        # for every scenario. Scenarios that deliberately want autocrlf-induced
tests/git-sync-upload-ahead.tests.ps1:186:        # CRLF pollution (e.g. git-show-lf-normalization) apply that on top of
tests/git-sync-upload-ahead.tests.ps1:187:        # this clean baseline themselves, scoped to only the file they target.
tests/git-sync-upload-ahead.tests.ps1:188:        git config core.autocrlf false
tests/git-sync-upload-ahead.tests.ps1:189:        Invoke-GitQuiet @('checkout', '-q', '-B', 'master')
tests/git-sync-upload-ahead.tests.ps1:190:        Invoke-GitQuiet @('checkout', '-f', 'HEAD', '--', '.')
tests/git-sync-upload-ahead.tests.ps1:191:    } finally { Pop-Location }
tests/git-sync-upload-ahead.tests.ps1:193:    return [ordered]@{ tmp = $tmp; nas = $nas; clone = $clone; seed = $seed }
tests/git-sync-upload-ahead.tests.ps1:194:}
tests/git-sync-upload-ahead.tests.ps1:196:function Invoke-GitSyncUploadAhead {
tests/git-sync-upload-ahead.tests.ps1:197:    param([string]$ClonePath, [string]$RemoteRoot = '/stub/root', [string]$Branch = 'master', [string]$ConfigPath, [switch]$TempWorktree)
tests/git-sync-upload-ahead.tests.ps1:198:    $cmdArgs = @('-NoProfile','-ExecutionPolicy','Bypass','-File',$scriptPath,
tests/git-sync-upload-ahead.tests.ps1:199:                 '-Action','git-sync-upload-ahead','-RepoName','fixture-repo',
tests/git-sync-upload-ahead.tests.ps1:200:                 '-ClonePath',$ClonePath,'-RemoteRoot',$RemoteRoot,'-Branch',$Branch)
tests/git-sync-upload-ahead.tests.ps1:201:    if ($ConfigPath) { $cmdArgs += @('-ConfigPath', $ConfigPath) }
tests/git-sync-upload-ahead.tests.ps1:202:    if ($TempWorktree) { $cmdArgs += '-TempWorktree' }
tests/git-sync-upload-ahead.tests.ps1:203:    # The stub backend answers nas-rev-sync with this sha as the real upstream tip: what the clone's origin holds for <branch> right now
tests/git-sync-upload-ahead.tests.ps1:204:    # (the wrapper fetches it itself), unless a case sets GSUA_STUB_UPSTREAM_OVERRIDE (a lagging main tree).
tests/git-sync-upload-ahead.tests.ps1:205:    $prevTip = $env:GSUA_STUB_UPSTREAM_SHA
tests/git-sync-upload-ahead.tests.ps1:206:    $mainTip = ''
tests/git-sync-upload-ahead.tests.ps1:207:    $prevEapTip = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
tests/git-sync-upload-ahead.tests.ps1:208:    try {
tests/git-sync-upload-ahead.tests.ps1:209:        $lsr = (& git -C $ClonePath ls-remote origin "refs/heads/$Branch" 2>$null | Select-Object -First 1)
tests/git-sync-upload-ahead.tests.ps1:210:        $mainTip = if ($lsr) { ("$lsr" -split '\s+')[0] } else { ("$(& git -C $ClonePath rev-parse --verify "origin/$Branch^{commit}" 2>$null)").Trim() }
tests/git-sync-upload-ahead.tests.ps1:211:    } finally { $ErrorActionPreference = $prevEapTip }
tests/git-sync-upload-ahead.tests.ps1:212:    $tipNow = if ($env:GSUA_STUB_UPSTREAM_OVERRIDE) { $env:GSUA_STUB_UPSTREAM_OVERRIDE } else { $mainTip }
tests/git-sync-upload-ahead.tests.ps1:213:    # v1.4.0: the wrapper only aligns onto an origin that holds the published commit, so the stub backend simulates the NAS side of the upload
tests/git-sync-upload-ahead.tests.ps1:214:    # (pushes the clone's HEAD into origin) unless a case sets its own GSUA_STUB_PUSH_* values.
tests/git-sync-upload-ahead.tests.ps1:215:    $savedPush = @{}
tests/git-sync-upload-ahead.tests.ps1:216:    foreach ($pn in @('GSUA_STUB_PUSH_SOURCE', 'GSUA_STUB_PUSH_TARGET', 'GSUA_STUB_PUSH_BRANCH')) { $savedPush[$pn] = [Environment]::GetEnvironmentVariable($pn) }
tests/git-sync-upload-ahead.tests.ps1:217:    if (-not $env:GSUA_STUB_PUSH_SOURCE) {
tests/git-sync-upload-ahead.tests.ps1:218:        $env:GSUA_STUB_PUSH_SOURCE = $ClonePath
tests/git-sync-upload-ahead.tests.ps1:219:        $env:GSUA_STUB_PUSH_TARGET = ("$(& git -C $ClonePath remote get-url origin 2>$null)").Trim()
tests/git-sync-upload-ahead.tests.ps1:220:        $env:GSUA_STUB_PUSH_BRANCH = $Branch
tests/git-sync-upload-ahead.tests.ps1:221:    }
tests/git-sync-upload-ahead.tests.ps1:222:    $prevLive = $env:GSUA_STUB_LIVE_ORIGIN
tests/git-sync-upload-ahead.tests.ps1:223:    $env:GSUA_STUB_LIVE_ORIGIN = ("$(& git -C $ClonePath remote get-url origin 2>$null)").Trim()
tests/git-sync-upload-ahead.tests.ps1:224:    $prevMain = $env:GSUA_STUB_MAIN_HEAD
tests/git-sync-upload-ahead.tests.ps1:225:    $env:GSUA_STUB_MAIN_HEAD = $mainTip
tests/git-sync-upload-ahead.tests.ps1:226:    $env:GSUA_STUB_UPSTREAM_SHA = $tipNow
tests/git-sync-upload-ahead.tests.ps1:227:    $prevEAP = $ErrorActionPreference
tests/git-sync-upload-ahead.tests.ps1:228:    $ErrorActionPreference = 'Continue'
tests/git-sync-upload-ahead.tests.ps1:229:    try { $out = & powershell.exe @cmdArgs 2>&1 } finally { $ErrorActionPreference = $prevEAP; $env:GSUA_STUB_UPSTREAM_SHA = $prevTip; $env:GSUA_STUB_MAIN_HEAD = $prevMain; $env:GSUA_STUB_LIVE_ORIGIN = $prevLive; foreach ($pn in $savedPush.Keys) { [Environment]::SetEnvironmentVariable($pn, $savedPush[$pn]) } }
tests/git-sync-upload-ahead.tests.ps1:230:    return [ordered]@{ out = ($out -join "`n"); exit_code = $LASTEXITCODE }
tests/git-sync-upload-ahead.tests.ps1:231:}
tests/git-sync-upload-ahead.tests.ps1:233:# =========================================================================
tests/git-sync-upload-ahead.tests.ps1:234:if ($Only -eq 'git-show-lf-normalization' -or $Only -eq 'all') {
tests/git-sync-upload-ahead.tests.ps1:235:    Write-Host "--- git-show-lf-normalization ---"
tests/git-sync-upload-ahead.tests.ps1:236:    $fx = New-BareFixture
tests/git-sync-upload-ahead.tests.ps1:237:    $capDir = Join-Path $fx.tmp 'capture'
tests/git-sync-upload-ahead.tests.ps1:238:    try {
tests/git-sync-upload-ahead.tests.ps1:239:        Push-Location $fx.clone
tests/git-sync-upload-ahead.tests.ps1:240:        try {
tests/git-sync-upload-ahead.tests.ps1:241:            # autocrlf=true + a forced re-checkout: the on-disk working-tree
tests/git-sync-upload-ahead.tests.ps1:242:            # copy of caf.txt becomes CRLF even though the blob git stores
tests/git-sync-upload-ahead.tests.ps1:243:            # (and what `git show HEAD:caf.txt` returns) stays LF -- this is
tests/git-sync-upload-ahead.tests.ps1:244:            # the exact discriminating condition the item exists to catch.
tests/git-sync-upload-ahead.tests.ps1:245:            #
tests/git-sync-upload-ahead.tests.ps1:246:            # `git checkout -f HEAD -- <path>` alone is NOT enough here: once
tests/git-sync-upload-ahead.tests.ps1:247:            # New-BareFixture's baseline normalize has already made the
tests/git-sync-upload-ahead.tests.ps1:248:            # working-tree file's stat/content match what the index records,
tests/git-sync-upload-ahead.tests.ps1:249:            # git's racy-stat-cache optimization treats a same-blob checkout
tests/git-sync-upload-ahead.tests.ps1:250:            # as a no-op and skips re-running the smudge filter -- so toggling
tests/git-sync-upload-ahead.tests.ps1:251:            # autocrlf afterward and re-running checkout silently does
tests/git-sync-upload-ahead.tests.ps1:252:            # nothing. Deleting the file first removes that shortcut: there
tests/git-sync-upload-ahead.tests.ps1:253:            # is nothing on disk for git to consider "already matching", so
tests/git-sync-upload-ahead.tests.ps1:254:            # the checkout is forced to recreate it from the blob through the
tests/git-sync-upload-ahead.tests.ps1:255:            # (now autocrlf=true) smudge filter, producing real CRLF bytes.
tests/git-sync-upload-ahead.tests.ps1:256:            git config core.autocrlf true
tests/git-sync-upload-ahead.tests.ps1:257:            Remove-Item (Join-Path $fx.clone 'caf.txt') -Force
tests/git-sync-upload-ahead.tests.ps1:258:            Invoke-GitQuiet @('checkout', '-f', 'HEAD', '--', 'caf.txt')
tests/git-sync-upload-ahead.tests.ps1:260:            $wtBytes = [IO.File]::ReadAllBytes((Join-Path $fx.clone 'caf.txt'))
tests/git-sync-upload-ahead.tests.ps1:261:            $wtHasCr = ($wtBytes -contains 0x0d)
tests/git-sync-upload-ahead.tests.ps1:262:            Assert-True $wtHasCr "fixture sanity check: working-tree caf.txt must actually contain CR bytes after autocrlf=true re-checkout, otherwise this test can't discriminate git-show vs working-tree reads"
tests/git-sync-upload-ahead.tests.ps1:264:            # Add a local-ahead commit on top (content stored by git is still
tests/git-sync-upload-ahead.tests.ps1:265:            # LF-only because autocrlf normalizes on add regardless of what
tests/git-sync-upload-ahead.tests.ps1:266:            # the edit introduced).
tests/git-sync-upload-ahead.tests.ps1:267:            Add-Content -Path (Join-Path $fx.clone 'caf.txt') -Value 'line-three' -Encoding ASCII
tests/git-sync-upload-ahead.tests.ps1:268:            git add -A
tests/git-sync-upload-ahead.tests.ps1:269:            git commit -q -m "local ahead: touch caf.txt"
tests/git-sync-upload-ahead.tests.ps1:270:        } finally { Pop-Location }
tests/git-sync-upload-ahead.tests.ps1:272:        $env:GSUA_STUB_CAPTURE_DIR = $capDir
tests/git-sync-upload-ahead.tests.ps1:273:        $cfgPath = New-StubConfig -TmpDir $fx.tmp -CaptureDir $capDir
tests/git-sync-upload-ahead.tests.ps1:274:        $res = Invoke-GitSyncUploadAhead -ClonePath $fx.clone -ConfigPath $cfgPath
tests/git-sync-upload-ahead.tests.ps1:275:        Write-Host $res.out
tests/git-sync-upload-ahead.tests.ps1:276:        Assert-Equal 0 $res.exit_code "git-sync-upload-ahead invocation must succeed"
tests/git-sync-upload-ahead.tests.ps1:278:        $reportPath = Join-Path $capDir 'report.json'
tests/git-sync-upload-ahead.tests.ps1:279:        Assert-True (Test-Path $reportPath) "stub must have been invoked and written report.json"
tests/git-sync-upload-ahead.tests.ps1:280:        if (Test-Path $reportPath) {
tests/git-sync-upload-ahead.tests.ps1:281:            $report = Get-Content $reportPath -Raw -Encoding UTF8 | ConvertFrom-Json
tests/git-sync-upload-ahead.tests.ps1:282:            $entry = $report.entries | Where-Object { $_.remote -eq 'caf.txt' } | Select-Object -First 1
tests/git-sync-upload-ahead.tests.ps1:283:            Assert-True ($null -ne $entry) "file-map must include an entry for caf.txt"
tests/git-sync-upload-ahead.tests.ps1:284:            if ($entry) {
tests/git-sync-upload-ahead.tests.ps1:285:                Assert-True ($entry.hex -notmatch '(?i)(^|\s)0d(\s|$)') "uploaded caf.txt content must contain NO 0d (CR) byte -- hex: $($entry.hex)"
tests/git-sync-upload-ahead.tests.ps1:286:                Assert-True (-not $entry.has_bom) "uploaded caf.txt content must have NO UTF-8 BOM"
tests/git-sync-upload-ahead.tests.ps1:287:            }
tests/git-sync-upload-ahead.tests.ps1:288:        }
tests/git-sync-upload-ahead.tests.ps1:289:    } finally {
tests/git-sync-upload-ahead.tests.ps1:290:        Remove-Item Env:\GSUA_STUB_CAPTURE_DIR -ErrorAction SilentlyContinue
tests/git-sync-upload-ahead.tests.ps1:291:        Remove-Item $fx.tmp -Recurse -Force -ErrorAction SilentlyContinue
tests/git-sync-upload-ahead.tests.ps1:292:    }
tests/git-sync-upload-ahead.tests.ps1:293:}
tests/git-sync-upload-ahead.tests.ps1:295:# =========================================================================
tests/git-sync-upload-ahead.tests.ps1:296:if ($Only -eq 'trailing-blank-lines-preserved' -or $Only -eq 'all') {
tests/git-sync-upload-ahead.tests.ps1:297:    Write-Host "--- trailing-blank-lines-preserved ---"
tests/git-sync-upload-ahead.tests.ps1:298:    $fx = New-BareFixture
tests/git-sync-upload-ahead.tests.ps1:299:    $capDir = Join-Path $fx.tmp 'capture'
tests/git-sync-upload-ahead.tests.ps1:300:    try {
tests/git-sync-upload-ahead.tests.ps1:301:        Push-Location $fx.clone
tests/git-sync-upload-ahead.tests.ps1:302:        try {
tests/git-sync-upload-ahead.tests.ps1:303:            git config core.autocrlf false
tests/git-sync-upload-ahead.tests.ps1:304:            # blank.txt ends with TWO newlines (LF blob); crlf-blank.txt is a CRLF blob that ends with two CRLFs.
tests/git-sync-upload-ahead.tests.ps1:305:            [IO.File]::WriteAllBytes((Join-Path $fx.clone 'blank.txt'), [byte[]](0x61,0x0a,0x0a))
tests/git-sync-upload-ahead.tests.ps1:306:            [IO.File]::WriteAllBytes((Join-Path $fx.clone 'crlf-blank.txt'), [byte[]](0x62,0x0d,0x0a,0x0d,0x0a))
tests/git-sync-upload-ahead.tests.ps1:307:            git add -A
tests/git-sync-upload-ahead.tests.ps1:308:            git commit -q -m "local ahead: files ending in blank lines"
tests/git-sync-upload-ahead.tests.ps1:309:        } finally { Pop-Location }
tests/git-sync-upload-ahead.tests.ps1:311:        $env:GSUA_STUB_CAPTURE_DIR = $capDir
tests/git-sync-upload-ahead.tests.ps1:312:        $cfgPath = New-StubConfig -TmpDir $fx.tmp -CaptureDir $capDir
tests/git-sync-upload-ahead.tests.ps1:313:        $res = Invoke-GitSyncUploadAhead -ClonePath $fx.clone -ConfigPath $cfgPath
tests/git-sync-upload-ahead.tests.ps1:314:        Write-Host $res.out
tests/git-sync-upload-ahead.tests.ps1:315:        Assert-Equal 0 $res.exit_code "git-sync-upload-ahead invocation must succeed"
tests/git-sync-upload-ahead.tests.ps1:317:        $reportPath = Join-Path $capDir 'report.json'
tests/git-sync-upload-ahead.tests.ps1:318:        Assert-True (Test-Path $reportPath) "stub must have been invoked and written report.json"
tests/git-sync-upload-ahead.tests.ps1:319:        if (Test-Path $reportPath) {
tests/git-sync-upload-ahead.tests.ps1:320:            $report = Get-Content $reportPath -Raw -Encoding UTF8 | ConvertFrom-Json
tests/git-sync-upload-ahead.tests.ps1:321:            $want = @{ 'blank.txt' = '61 0a 0a'; 'crlf-blank.txt' = '62 0a 0a' }
tests/git-sync-upload-ahead.tests.ps1:322:            foreach ($k in $want.Keys) {
tests/git-sync-upload-ahead.tests.ps1:323:                $entry = $report.entries | Where-Object { $_.remote -eq $k } | Select-Object -First 1
tests/git-sync-upload-ahead.tests.ps1:324:                Assert-True ($null -ne $entry) "file-map must include an entry for $k"
tests/git-sync-upload-ahead.tests.ps1:325:                if ($entry) {
tests/git-sync-upload-ahead.tests.ps1:326:                    $got = ((([string]$entry.hex) -split '\s+' | Where-Object { $_ }) -join ' ').ToLower()
tests/git-sync-upload-ahead.tests.ps1:327:                    Assert-Equal $want[$k] $got "uploaded $k must keep every trailing newline (blob-exact after CRLF->LF)"
tests/git-sync-upload-ahead.tests.ps1:328:                }
tests/git-sync-upload-ahead.tests.ps1:329:            }
tests/git-sync-upload-ahead.tests.ps1:330:        }
tests/git-sync-upload-ahead.tests.ps1:331:    } finally {
tests/git-sync-upload-ahead.tests.ps1:332:        Remove-Item Env:\GSUA_STUB_CAPTURE_DIR -ErrorAction SilentlyContinue
tests/git-sync-upload-ahead.tests.ps1:333:        Remove-Item $fx.tmp -Recurse -Force -ErrorAction SilentlyContinue
tests/git-sync-upload-ahead.tests.ps1:334:    }
tests/git-sync-upload-ahead.tests.ps1:335:}
tests/git-sync-upload-ahead.tests.ps1:337:# v1.7.1: a binary blob (holds a NUL byte, or is not valid UTF-8) must reach the backend byte for byte -- no UTF-8 decode, no
tests/git-sync-upload-ahead.tests.ps1:338:# CR/CRLF->LF, no trailing LF. Before the fix a PNG's 0x89 became EF BF BD and every 0x0D was dropped.
tests/git-sync-upload-ahead.tests.ps1:339:function Test-BinaryRoundtrip {
tests/git-sync-upload-ahead.tests.ps1:340:    param([string]$Name, [byte[]]$Bytes)
tests/git-sync-upload-ahead.tests.ps1:341:    $fx = New-BareFixture
tests/git-sync-upload-ahead.tests.ps1:342:    $capDir = Join-Path $fx.tmp 'capture'
tests/git-sync-upload-ahead.tests.ps1:343:    try {
tests/git-sync-upload-ahead.tests.ps1:344:        Push-Location $fx.clone
tests/git-sync-upload-ahead.tests.ps1:345:        try {
tests/git-sync-upload-ahead.tests.ps1:346:            git config core.autocrlf false
tests/git-sync-upload-ahead.tests.ps1:347:            [IO.File]::WriteAllBytes((Join-Path $fx.clone $Name), $Bytes)
tests/git-sync-upload-ahead.tests.ps1:348:            git add -A
tests/git-sync-upload-ahead.tests.ps1:349:            git commit -q -m "local ahead: binary $Name"
tests/git-sync-upload-ahead.tests.ps1:350:        } finally { Pop-Location }
tests/git-sync-upload-ahead.tests.ps1:352:        $env:GSUA_STUB_CAPTURE_DIR = $capDir
tests/git-sync-upload-ahead.tests.ps1:353:        $cfgPath = New-StubConfig -TmpDir $fx.tmp -CaptureDir $capDir
tests/git-sync-upload-ahead.tests.ps1:354:        $res = Invoke-GitSyncUploadAhead -ClonePath $fx.clone -ConfigPath $cfgPath
tests/git-sync-upload-ahead.tests.ps1:355:        Write-Host $res.out
tests/git-sync-upload-ahead.tests.ps1:356:        Assert-Equal 0 $res.exit_code "git-sync-upload-ahead invocation must succeed"
tests/git-sync-upload-ahead.tests.ps1:358:        $reportPath = Join-Path $capDir 'report.json'
tests/git-sync-upload-ahead.tests.ps1:359:        Assert-True (Test-Path $reportPath) "stub must have been invoked and written report.json"
tests/git-sync-upload-ahead.tests.ps1:360:        if (Test-Path $reportPath) {
tests/git-sync-upload-ahead.tests.ps1:361:            $report = Get-Content $reportPath -Raw -Encoding UTF8 | ConvertFrom-Json
tests/git-sync-upload-ahead.tests.ps1:362:            $entry = $report.entries | Where-Object { $_.remote -eq $Name } | Select-Object -First 1
tests/git-sync-upload-ahead.tests.ps1:363:            Assert-True ($null -ne $entry) "file-map must include an entry for $Name"
tests/git-sync-upload-ahead.tests.ps1:364:            if ($entry) {
tests/git-sync-upload-ahead.tests.ps1:365:                $want = (($Bytes | ForEach-Object { $_.ToString('x2') }) -join ' ')
tests/git-sync-upload-ahead.tests.ps1:366:                $got = ((([string]$entry.hex) -split '\s+' | Where-Object { $_ }) -join ' ').ToLower()
tests/git-sync-upload-ahead.tests.ps1:367:                Assert-Equal $want $got "uploaded $Name must be byte-identical to the committed blob"
tests/git-sync-upload-ahead.tests.ps1:368:            }
tests/git-sync-upload-ahead.tests.ps1:369:        }
tests/git-sync-upload-ahead.tests.ps1:370:    } finally {
tests/git-sync-upload-ahead.tests.ps1:371:        Remove-Item Env:\GSUA_STUB_CAPTURE_DIR -ErrorAction SilentlyContinue
tests/git-sync-upload-ahead.tests.ps1:372:        Remove-Item $fx.tmp -Recurse -Force -ErrorAction SilentlyContinue
tests/git-sync-upload-ahead.tests.ps1:373:    }
tests/git-sync-upload-ahead.tests.ps1:374:}
tests/git-sync-upload-ahead.tests.ps1:376:if ($Only -eq 'binary-png-roundtrip-exact' -or $Only -eq 'all') {
tests/git-sync-upload-ahead.tests.ps1:377:    Write-Host "--- binary-png-roundtrip-exact ---"
tests/git-sync-upload-ahead.tests.ps1:378:    # PNG signature + IHDR start, then lone CRs and invalid UTF-8 bytes
tests/git-sync-upload-ahead.tests.ps1:379:    Test-BinaryRoundtrip -Name 'sample.png' -Bytes ([byte[]](0x89,0x50,0x4e,0x47,0x0d,0x0a,0x1a,0x0a,0x00,0x00,0x00,0x0d,0x49,0x48,0x44,0x52,0xff,0xfe,0x0d,0x0d,0x80))
tests/git-sync-upload-ahead.tests.ps1:380:}
tests/git-sync-upload-ahead.tests.ps1:382:if ($Only -eq 'binary-exe-roundtrip-exact' -or $Only -eq 'all') {
tests/git-sync-upload-ahead.tests.ps1:383:    Write-Host "--- binary-exe-roundtrip-exact ---"
tests/git-sync-upload-ahead.tests.ps1:384:    # MZ header: every byte is valid ASCII, only the NUL bytes mark it as binary; CRLF and no trailing LF must survive
tests/git-sync-upload-ahead.tests.ps1:385:    Test-BinaryRoundtrip -Name 'sample.exe' -Bytes ([byte[]](0x4d,0x5a,0x00,0x00,0x0d,0x0a,0x41,0x0d,0x0a,0x00,0x42))
tests/git-sync-upload-ahead.tests.ps1:386:}
tests/git-sync-upload-ahead.tests.ps1:388:# =========================================================================
tests/git-sync-upload-ahead.tests.ps1:389:if ($Only -eq 'filemap-and-delete-dispatch' -or $Only -eq 'all') {
tests/git-sync-upload-ahead.tests.ps1:390:    Write-Host "--- filemap-and-delete-dispatch ---"
tests/git-sync-upload-ahead.tests.ps1:391:    $fx = New-BareFixture
tests/git-sync-upload-ahead.tests.ps1:392:    $capDir = Join-Path $fx.tmp 'capture'
tests/git-sync-upload-ahead.tests.ps1:393:    try {
tests/git-sync-upload-ahead.tests.ps1:394:        Push-Location $fx.clone
tests/git-sync-upload-ahead.tests.ps1:395:        try {
tests/git-sync-upload-ahead.tests.ps1:396:            git config core.autocrlf false
tests/git-sync-upload-ahead.tests.ps1:397:            [IO.File]::WriteAllText((Join-Path $fx.clone 'keep.txt'), "keep-v2`n", [Text.UTF8Encoding]::new($false))
tests/git-sync-upload-ahead.tests.ps1:398:            [IO.File]::WriteAllText((Join-Path $fx.clone 'new.txt'), "new`n", [Text.UTF8Encoding]::new($false))
tests/git-sync-upload-ahead.tests.ps1:399:            Remove-Item (Join-Path $fx.clone 'gone.txt') -Force
tests/git-sync-upload-ahead.tests.ps1:400:            git add -A
tests/git-sync-upload-ahead.tests.ps1:401:            git commit -q -m "local ahead: modify+add+delete"
tests/git-sync-upload-ahead.tests.ps1:402:        } finally { Pop-Location }
tests/git-sync-upload-ahead.tests.ps1:404:        $env:GSUA_STUB_CAPTURE_DIR = $capDir
tests/git-sync-upload-ahead.tests.ps1:405:        $cfgPath = New-StubConfig -TmpDir $fx.tmp -CaptureDir $capDir
tests/git-sync-upload-ahead.tests.ps1:406:        $res = Invoke-GitSyncUploadAhead -ClonePath $fx.clone -ConfigPath $cfgPath
tests/git-sync-upload-ahead.tests.ps1:407:        Write-Host $res.out
tests/git-sync-upload-ahead.tests.ps1:408:        Assert-Equal 0 $res.exit_code "git-sync-upload-ahead invocation must succeed"
tests/git-sync-upload-ahead.tests.ps1:410:        $invLogPath = Join-Path $capDir 'invocations.log'
tests/git-sync-upload-ahead.tests.ps1:411:        Assert-True (Test-Path $invLogPath) "stub invocation log must exist"
tests/git-sync-upload-ahead.tests.ps1:412:        if (Test-Path $invLogPath) {
tests/git-sync-upload-ahead.tests.ps1:413:            $invCount = @(Get-Content $invLogPath | Where-Object { $_ -ne '' }).Count
tests/git-sync-upload-ahead.tests.ps1:414:            Assert-Equal 1 $invCount "git-sync-upload-ahead must dispatch to the backend exactly ONCE for a range containing both upload and delete changes"
tests/git-sync-upload-ahead.tests.ps1:415:        }
tests/git-sync-upload-ahead.tests.ps1:417:        $reportPath = Join-Path $capDir 'report.json'
tests/git-sync-upload-ahead.tests.ps1:418:        Assert-True (Test-Path $reportPath) "report.json must exist"
tests/git-sync-upload-ahead.tests.ps1:419:        if (Test-Path $reportPath) {
tests/git-sync-upload-ahead.tests.ps1:420:            $report = Get-Content $reportPath -Raw -Encoding UTF8 | ConvertFrom-Json
tests/git-sync-upload-ahead.tests.ps1:421:            $remotes = @($report.entries | ForEach-Object { $_.remote })
tests/git-sync-upload-ahead.tests.ps1:422:            Assert-True ($remotes -contains 'keep.txt') "file-map must include modified keep.txt"
tests/git-sync-upload-ahead.tests.ps1:423:            Assert-True ($remotes -contains 'new.txt') "file-map must include added new.txt"
tests/git-sync-upload-ahead.tests.ps1:424:            Assert-True ($remotes -notcontains 'gone.txt') "file-map must NOT include deleted gone.txt (that goes in -DeletePaths, not the upload map)"
tests/git-sync-upload-ahead.tests.ps1:425:            Assert-True ([string]$report.delete_paths -match '(^|,)\s*gone\.txt\s*(,|$)') "-DeletePaths must contain gone.txt -- actual [$($report.delete_paths)]"
tests/git-sync-upload-ahead.tests.ps1:426:        }
tests/git-sync-upload-ahead.tests.ps1:427:    } finally {
tests/git-sync-upload-ahead.tests.ps1:428:        Remove-Item Env:\GSUA_STUB_CAPTURE_DIR -ErrorAction SilentlyContinue
tests/git-sync-upload-ahead.tests.ps1:429:        if ($env:GSUA_DEBUG_KEEP_TMP) { Write-Host "DEBUG keep tmp: $($fx.tmp)" } else { Remove-Item $fx.tmp -Recurse -Force -ErrorAction SilentlyContinue }
tests/git-sync-upload-ahead.tests.ps1:430:    }
tests/git-sync-upload-ahead.tests.ps1:431:}
tests/git-sync-upload-ahead.tests.ps1:433:# =========================================================================
tests/git-sync-upload-ahead.tests.ps1:434:if ($Only -eq 'force-forwarded' -or $Only -eq 'all') {
tests/git-sync-upload-ahead.tests.ps1:435:    Write-Host "--- force-forwarded ---"
tests/git-sync-upload-ahead.tests.ps1:436:    # The backend sync-upload-ahead runs a baseline guard unless -Force is
tests/git-sync-upload-ahead.tests.ps1:437:    # passed. The upload staging path is a fresh GUID per call, so the guard
tests/git-sync-upload-ahead.tests.ps1:438:    # can never find a baseline for an already-tracked file. The action must
tests/git-sync-upload-ahead.tests.ps1:439:    # therefore always forward -Force to the backend.
tests/git-sync-upload-ahead.tests.ps1:440:    $fx = New-BareFixture
tests/git-sync-upload-ahead.tests.ps1:441:    $capDir = Join-Path $fx.tmp 'capture'
tests/git-sync-upload-ahead.tests.ps1:442:    try {
tests/git-sync-upload-ahead.tests.ps1:443:        Push-Location $fx.clone
tests/git-sync-upload-ahead.tests.ps1:444:        try {
tests/git-sync-upload-ahead.tests.ps1:445:            git config core.autocrlf false
tests/git-sync-upload-ahead.tests.ps1:446:            [IO.File]::WriteAllText((Join-Path $fx.clone 'keep.txt'), "keep-v2`n", [Text.UTF8Encoding]::new($false))
tests/git-sync-upload-ahead.tests.ps1:447:            git add -A
tests/git-sync-upload-ahead.tests.ps1:448:            git commit -q -m "local ahead: modify tracked file"
tests/git-sync-upload-ahead.tests.ps1:449:        } finally { Pop-Location }
tests/git-sync-upload-ahead.tests.ps1:451:        $env:GSUA_STUB_CAPTURE_DIR = $capDir
tests/git-sync-upload-ahead.tests.ps1:452:        $cfgPath = New-StubConfig -TmpDir $fx.tmp -CaptureDir $capDir
tests/git-sync-upload-ahead.tests.ps1:453:        $res = Invoke-GitSyncUploadAhead -ClonePath $fx.clone -ConfigPath $cfgPath
tests/git-sync-upload-ahead.tests.ps1:454:        Write-Host $res.out
tests/git-sync-upload-ahead.tests.ps1:455:        Assert-Equal 0 $res.exit_code "git-sync-upload-ahead invocation must succeed"
tests/git-sync-upload-ahead.tests.ps1:457:        $reportPath = Join-Path $capDir 'report.json'
tests/git-sync-upload-ahead.tests.ps1:458:        Assert-True (Test-Path $reportPath) "stub must have been invoked and written report.json"
tests/git-sync-upload-ahead.tests.ps1:459:        if (Test-Path $reportPath) {
tests/git-sync-upload-ahead.tests.ps1:460:            $report = Get-Content $reportPath -Raw -Encoding UTF8 | ConvertFrom-Json
tests/git-sync-upload-ahead.tests.ps1:461:            Assert-Equal 'sync-upload-ahead' ([string]$report.action) "backend action must stay sync-upload-ahead"
tests/git-sync-upload-ahead.tests.ps1:462:            Assert-Equal 'True' ([string]$report.force) "backend must receive -Force (stub saw force=[$($report.force)])"
tests/git-sync-upload-ahead.tests.ps1:463:            $remotes = @($report.entries | ForEach-Object { $_.remote })
tests/git-sync-upload-ahead.tests.ps1:464:            Assert-True ($remotes -contains 'keep.txt') "file-map must still include modified keep.txt"
tests/git-sync-upload-ahead.tests.ps1:465:        }
tests/git-sync-upload-ahead.tests.ps1:466:    } finally {
tests/git-sync-upload-ahead.tests.ps1:467:        Remove-Item Env:\GSUA_STUB_CAPTURE_DIR -ErrorAction SilentlyContinue
tests/git-sync-upload-ahead.tests.ps1:468:        Remove-Item $fx.tmp -Recurse -Force -ErrorAction SilentlyContinue
tests/git-sync-upload-ahead.tests.ps1:469:    }
tests/git-sync-upload-ahead.tests.ps1:470:}
tests/git-sync-upload-ahead.tests.ps1:472:# =========================================================================
tests/git-sync-upload-ahead.tests.ps1:473:if ($Only -eq 'tempworktree-forwarded' -or $Only -eq 'all') {
tests/git-sync-upload-ahead.tests.ps1:474:    Write-Host "--- tempworktree-forwarded ---"
tests/git-sync-upload-ahead.tests.ps1:475:    # Opt-in: -TempWorktree is forwarded to the backend; without it the backend must NOT see it.
tests/git-sync-upload-ahead.tests.ps1:476:    # Note the wrapper still always passes -Force (so the backend baseline guard is moot in this mode too).
tests/git-sync-upload-ahead.tests.ps1:477:    foreach ($case in @($true, $false)) {
tests/git-sync-upload-ahead.tests.ps1:478:        $fx = New-BareFixture
tests/git-sync-upload-ahead.tests.ps1:479:        $capDir = Join-Path $fx.tmp 'capture'
tests/git-sync-upload-ahead.tests.ps1:480:        try {
tests/git-sync-upload-ahead.tests.ps1:481:            Push-Location $fx.clone
tests/git-sync-upload-ahead.tests.ps1:482:            try {
tests/git-sync-upload-ahead.tests.ps1:483:                git config core.autocrlf false
tests/git-sync-upload-ahead.tests.ps1:484:                [IO.File]::WriteAllText((Join-Path $fx.clone 'keep.txt'), "keep-v3`n", [Text.UTF8Encoding]::new($false))
tests/git-sync-upload-ahead.tests.ps1:485:                git add -A
tests/git-sync-upload-ahead.tests.ps1:486:                git commit -q -m "local ahead: tempworktree case"
tests/git-sync-upload-ahead.tests.ps1:487:            } finally { Pop-Location }
tests/git-sync-upload-ahead.tests.ps1:488:            $env:GSUA_STUB_CAPTURE_DIR = $capDir
tests/git-sync-upload-ahead.tests.ps1:489:            $cfgPath = New-StubConfig -TmpDir $fx.tmp -CaptureDir $capDir
tests/git-sync-upload-ahead.tests.ps1:490:            if ($case) { $res = Invoke-GitSyncUploadAhead -ClonePath $fx.clone -ConfigPath $cfgPath -TempWorktree }
tests/git-sync-upload-ahead.tests.ps1:491:            else { $res = Invoke-GitSyncUploadAhead -ClonePath $fx.clone -ConfigPath $cfgPath }
tests/git-sync-upload-ahead.tests.ps1:492:            Assert-Equal 0 $res.exit_code "tempworktree=$case invocation must succeed"
tests/git-sync-upload-ahead.tests.ps1:493:            $reportPath = Join-Path $capDir 'report.json'
tests/git-sync-upload-ahead.tests.ps1:494:            Assert-True (Test-Path $reportPath) "tempworktree=$case stub must write report.json"
tests/git-sync-upload-ahead.tests.ps1:495:            if (Test-Path $reportPath) {
tests/git-sync-upload-ahead.tests.ps1:496:                $report = Get-Content $reportPath -Raw -Encoding UTF8 | ConvertFrom-Json
tests/git-sync-upload-ahead.tests.ps1:497:                Assert-Equal ([string]$case) ([string]$report.temp_worktree) "backend temp_worktree must equal the wrapper switch ($case)"
tests/git-sync-upload-ahead.tests.ps1:498:                Assert-Equal 'True' ([string]$report.force) "backend must still receive -Force (tempworktree=$case)"
tests/git-sync-upload-ahead.tests.ps1:499:            }
tests/git-sync-upload-ahead.tests.ps1:500:        } finally {
tests/git-sync-upload-ahead.tests.ps1:501:            Remove-Item Env:\GSUA_STUB_CAPTURE_DIR -ErrorAction SilentlyContinue
tests/git-sync-upload-ahead.tests.ps1:502:            Remove-Item $fx.tmp -Recurse -Force -ErrorAction SilentlyContinue
tests/git-sync-upload-ahead.tests.ps1:503:        }
tests/git-sync-upload-ahead.tests.ps1:504:    }
tests/git-sync-upload-ahead.tests.ps1:505:}
tests/git-sync-upload-ahead.tests.ps1:507:# =========================================================================
tests/git-sync-upload-ahead.tests.ps1:508:if ($Only -eq 'base-commit-forwarded' -or $Only -eq 'all') {
tests/git-sync-upload-ahead.tests.ps1:509:    Write-Host "--- base-commit-forwarded ---"
tests/git-sync-upload-ahead.tests.ps1:510:    # The backend upload guard (v2.22.0+) needs the commit the upload was edited from.
tests/git-sync-upload-ahead.tests.ps1:511:    # The wrapper must pass the origin/<branch> tip it just fetched (and proved an
tests/git-sync-upload-ahead.tests.ps1:512:    # ancestor of HEAD) as -BaseCommit, so the backend can refuse a file that upstream
tests/git-sync-upload-ahead.tests.ps1:513:    # changed after that commit even though -Force is set.
tests/git-sync-upload-ahead.tests.ps1:514:    $fx = New-BareFixture
tests/git-sync-upload-ahead.tests.ps1:515:    $capDir = Join-Path $fx.tmp 'capture'
tests/git-sync-upload-ahead.tests.ps1:516:    try {
tests/git-sync-upload-ahead.tests.ps1:517:        Push-Location $fx.clone
tests/git-sync-upload-ahead.tests.ps1:518:        try {
tests/git-sync-upload-ahead.tests.ps1:519:            git config core.autocrlf false
tests/git-sync-upload-ahead.tests.ps1:520:            [IO.File]::WriteAllText((Join-Path $fx.clone 'keep.txt'), "keep-v4`n", [Text.UTF8Encoding]::new($false))
tests/git-sync-upload-ahead.tests.ps1:521:            git add -A
tests/git-sync-upload-ahead.tests.ps1:522:            git commit -q -m "local ahead: base-commit case"
tests/git-sync-upload-ahead.tests.ps1:523:            $expectedBase = (git rev-parse origin/master).Trim()
tests/git-sync-upload-ahead.tests.ps1:524:        } finally { Pop-Location }
tests/git-sync-upload-ahead.tests.ps1:525:        $env:GSUA_STUB_CAPTURE_DIR = $capDir
tests/git-sync-upload-ahead.tests.ps1:526:        $cfgPath = New-StubConfig -TmpDir $fx.tmp -CaptureDir $capDir
tests/git-sync-upload-ahead.tests.ps1:527:        $res = Invoke-GitSyncUploadAhead -ClonePath $fx.clone -ConfigPath $cfgPath
tests/git-sync-upload-ahead.tests.ps1:528:        Assert-Equal 0 $res.exit_code "base-commit invocation must succeed"
tests/git-sync-upload-ahead.tests.ps1:529:        $reportPath = Join-Path $capDir 'report.json'
tests/git-sync-upload-ahead.tests.ps1:530:        Assert-True (Test-Path $reportPath) "stub must write report.json"
tests/git-sync-upload-ahead.tests.ps1:531:        if (Test-Path $reportPath) {
tests/git-sync-upload-ahead.tests.ps1:532:            $report = Get-Content $reportPath -Raw -Encoding UTF8 | ConvertFrom-Json
tests/git-sync-upload-ahead.tests.ps1:533:            Assert-True ([string]$report.base_commit -match '^[0-9a-f]{40}$') "backend must receive a 40-hex -BaseCommit (stub saw [$($report.base_commit)])"
tests/git-sync-upload-ahead.tests.ps1:534:            Assert-Equal $expectedBase ([string]$report.base_commit) "-BaseCommit must be the fetched origin/master tip"
tests/git-sync-upload-ahead.tests.ps1:535:        }
tests/git-sync-upload-ahead.tests.ps1:536:    } finally {
tests/git-sync-upload-ahead.tests.ps1:537:        Remove-Item Env:\GSUA_STUB_CAPTURE_DIR -ErrorAction SilentlyContinue
tests/git-sync-upload-ahead.tests.ps1:538:        Remove-Item $fx.tmp -Recurse -Force -ErrorAction SilentlyContinue
tests/git-sync-upload-ahead.tests.ps1:539:    }
tests/git-sync-upload-ahead.tests.ps1:540:}
tests/git-sync-upload-ahead.tests.ps1:542:# =========================================================================
tests/git-sync-upload-ahead.tests.ps1:543:if ($Only -eq 'diverged-refused' -or $Only -eq 'all') {
tests/git-sync-upload-ahead.tests.ps1:544:    Write-Host "--- diverged-refused ---"
tests/git-sync-upload-ahead.tests.ps1:545:    # Because the backend is always called with -Force, the baseline guard no
tests/git-sync-upload-ahead.tests.ps1:546:    # longer protects against uploading old content over NAS-only changes.
tests/git-sync-upload-ahead.tests.ps1:547:    # v1.4.0: a diverged clone is rebased onto origin/<branch> when that is clean (see diverged-rebase-publish); what stays refused, with
tests/git-sync-upload-ahead.tests.ps1:548:    # nothing uploaded and HEAD where it was: (a) the rebase conflicts (aborted), (b) the working tree is dirty (not rebased at all).
tests/git-sync-upload-ahead.tests.ps1:549:    $fx = New-BareFixture
tests/git-sync-upload-ahead.tests.ps1:550:    $capDir = Join-Path $fx.tmp 'capture'
tests/git-sync-upload-ahead.tests.ps1:551:    try {
tests/git-sync-upload-ahead.tests.ps1:552:        # A second writer advances the NAS branch with a commit that edits keep.txt, which the clone edits too: the rebase conflicts.
tests/git-sync-upload-ahead.tests.ps1:553:        Push-Location $fx.seed
tests/git-sync-upload-ahead.tests.ps1:554:        try {
tests/git-sync-upload-ahead.tests.ps1:555:            [IO.File]::WriteAllText((Join-Path $fx.seed 'keep.txt'), "keep-nas`n", [Text.UTF8Encoding]::new($false))
tests/git-sync-upload-ahead.tests.ps1:556:            git add -A
tests/git-sync-upload-ahead.tests.ps1:557:            git commit -q -m "nas-side commit the clone does not have"
tests/git-sync-upload-ahead.tests.ps1:558:            Invoke-GitQuiet @('push', '-q', 'origin', 'HEAD:master')
tests/git-sync-upload-ahead.tests.ps1:559:        } finally { Pop-Location }
tests/git-sync-upload-ahead.tests.ps1:561:        $headBefore = ''
tests/git-sync-upload-ahead.tests.ps1:562:        Push-Location $fx.clone
tests/git-sync-upload-ahead.tests.ps1:563:        try {
tests/git-sync-upload-ahead.tests.ps1:564:            git config core.autocrlf false
tests/git-sync-upload-ahead.tests.ps1:565:            [IO.File]::WriteAllText((Join-Path $fx.clone 'keep.txt'), "keep-v2`n", [Text.UTF8Encoding]::new($false))
tests/git-sync-upload-ahead.tests.ps1:566:            git add -A
tests/git-sync-upload-ahead.tests.ps1:567:            git commit -q -m "local ahead: diverged from origin"
tests/git-sync-upload-ahead.tests.ps1:568:            $headBefore = (& git rev-parse HEAD | Select-Object -Last 1)
tests/git-sync-upload-ahead.tests.ps1:569:        } finally { Pop-Location }
tests/git-sync-upload-ahead.tests.ps1:571:        $env:GSUA_STUB_CAPTURE_DIR = $capDir
tests/git-sync-upload-ahead.tests.ps1:572:        $cfgPath = New-StubConfig -TmpDir $fx.tmp -CaptureDir $capDir
tests/git-sync-upload-ahead.tests.ps1:573:        $res = Invoke-GitSyncUploadAhead -ClonePath $fx.clone -ConfigPath $cfgPath
tests/git-sync-upload-ahead.tests.ps1:574:        Write-Host $res.out
tests/git-sync-upload-ahead.tests.ps1:575:        Assert-True ($res.exit_code -ne 0) "diverged upload with a rebase conflict must exit non-zero"
tests/git-sync-upload-ahead.tests.ps1:576:        Assert-True ($res.out -match '(?i)diverge') "output must say the branch has diverged -- actual: $($res.out)"
tests/git-sync-upload-ahead.tests.ps1:577:        Assert-True ($res.out -match '(?i)rebas') "output must say the rebase conflicted -- actual: $($res.out)"
tests/git-sync-upload-ahead.tests.ps1:578:        Assert-True ($res.out -match '(?i)merge') "output must tell the caller to merge first -- actual: $($res.out)"
tests/git-sync-upload-ahead.tests.ps1:579:        Assert-True (-not (Test-Path (Join-Path $capDir 'invocations.log'))) "backend must NOT be invoked when the rebase conflicted"
tests/git-sync-upload-ahead.tests.ps1:580:        Push-Location $fx.clone
tests/git-sync-upload-ahead.tests.ps1:581:        try {
tests/git-sync-upload-ahead.tests.ps1:582:            Assert-Equal $headBefore ((& git rev-parse HEAD | Select-Object -Last 1)) "HEAD must be unchanged after the aborted rebase"
tests/git-sync-upload-ahead.tests.ps1:583:            $st = @(& git status --porcelain | Where-Object { $_ -ne '' })
tests/git-sync-upload-ahead.tests.ps1:584:            Assert-True ($st.Count -eq 0) "working tree must be clean after the aborted rebase -- $($st -join ',')"
tests/git-sync-upload-ahead.tests.ps1:585:            Assert-True (-not (Test-Path (Join-Path $fx.clone '.git\rebase-merge')) -and -not (Test-Path (Join-Path $fx.clone '.git\rebase-apply'))) "no rebase may be left in progress"
tests/git-sync-upload-ahead.tests.ps1:586:        } finally { Pop-Location }
tests/git-sync-upload-ahead.tests.ps1:587:    } finally {
tests/git-sync-upload-ahead.tests.ps1:588:        Remove-Item Env:\GSUA_STUB_CAPTURE_DIR -ErrorAction SilentlyContinue
tests/git-sync-upload-ahead.tests.ps1:589:        Remove-Item $fx.tmp -Recurse -Force -ErrorAction SilentlyContinue
tests/git-sync-upload-ahead.tests.ps1:590:    }
tests/git-sync-upload-ahead.tests.ps1:592:    # (b) dirty working tree: a clean-looking rebase is still not attempted
tests/git-sync-upload-ahead.tests.ps1:593:    $fx = New-BareFixture
tests/git-sync-upload-ahead.tests.ps1:594:    $capDir = Join-Path $fx.tmp 'capture'
tests/git-sync-upload-ahead.tests.ps1:595:    try {
tests/git-sync-upload-ahead.tests.ps1:596:        Push-Location $fx.seed
tests/git-sync-upload-ahead.tests.ps1:597:        try {
tests/git-sync-upload-ahead.tests.ps1:598:            [IO.File]::WriteAllText((Join-Path $fx.seed 'nas-only.txt'), "nas-only`n", [Text.UTF8Encoding]::new($false))
tests/git-sync-upload-ahead.tests.ps1:599:            git add -A
tests/git-sync-upload-ahead.tests.ps1:600:            git commit -q -m "nas-side commit the clone does not have"
tests/git-sync-upload-ahead.tests.ps1:601:            Invoke-GitQuiet @('push', '-q', 'origin', 'HEAD:master')
tests/git-sync-upload-ahead.tests.ps1:602:        } finally { Pop-Location }
tests/git-sync-upload-ahead.tests.ps1:603:        $headBefore = ''
tests/git-sync-upload-ahead.tests.ps1:604:        Push-Location $fx.clone
tests/git-sync-upload-ahead.tests.ps1:605:        try {
tests/git-sync-upload-ahead.tests.ps1:606:            git config core.autocrlf false
tests/git-sync-upload-ahead.tests.ps1:607:            [IO.File]::WriteAllText((Join-Path $fx.clone 'keep.txt'), "keep-v2`n", [Text.UTF8Encoding]::new($false))
tests/git-sync-upload-ahead.tests.ps1:608:            git add -A
tests/git-sync-upload-ahead.tests.ps1:609:            git commit -q -m "local ahead: diverged from origin"
tests/git-sync-upload-ahead.tests.ps1:610:            $headBefore = (& git rev-parse HEAD | Select-Object -Last 1)
tests/git-sync-upload-ahead.tests.ps1:611:            Add-Content -Path (Join-Path $fx.clone 'gone.txt') -Value 'uncommitted-edit' -Encoding ASCII
tests/git-sync-upload-ahead.tests.ps1:612:        } finally { Pop-Location }
tests/git-sync-upload-ahead.tests.ps1:613:        $env:GSUA_STUB_CAPTURE_DIR = $capDir
tests/git-sync-upload-ahead.tests.ps1:614:        $cfgPath = New-StubConfig -TmpDir $fx.tmp -CaptureDir $capDir
tests/git-sync-upload-ahead.tests.ps1:615:        $res = Invoke-GitSyncUploadAhead -ClonePath $fx.clone -ConfigPath $cfgPath
tests/git-sync-upload-ahead.tests.ps1:616:        Write-Host $res.out
tests/git-sync-upload-ahead.tests.ps1:617:        Assert-True ($res.exit_code -ne 0) "diverged upload with a dirty working tree must exit non-zero"
tests/git-sync-upload-ahead.tests.ps1:618:        Assert-True ($res.out -match '(?i)diverge') "output must say the branch has diverged -- actual: $($res.out)"
tests/git-sync-upload-ahead.tests.ps1:619:        Assert-True ($res.out -match 'gone\.txt') "output must list the dirty file -- actual: $($res.out)"
tests/git-sync-upload-ahead.tests.ps1:620:        Assert-True (-not (Test-Path (Join-Path $capDir 'invocations.log'))) "backend must NOT be invoked when the diverged clone is dirty"
tests/git-sync-upload-ahead.tests.ps1:621:        Push-Location $fx.clone
tests/git-sync-upload-ahead.tests.ps1:622:        try {
tests/git-sync-upload-ahead.tests.ps1:623:            Assert-Equal $headBefore ((& git rev-parse HEAD | Select-Object -Last 1)) "HEAD must be unchanged"
tests/git-sync-upload-ahead.tests.ps1:624:            $bk = @(& git branch --list 'backup/*' | Where-Object { $_ -ne '' })
tests/git-sync-upload-ahead.tests.ps1:625:            Assert-True ($bk.Count -eq 0) "no backup branch may be created when nothing is rebased -- $($bk -join ',')"
tests/git-sync-upload-ahead.tests.ps1:626:            Assert-True ((Get-Content (Join-Path $fx.clone 'gone.txt') -Raw) -match 'uncommitted-edit') "the uncommitted edit must still be there"
tests/git-sync-upload-ahead.tests.ps1:627:        } finally { Pop-Location }
tests/git-sync-upload-ahead.tests.ps1:628:    } finally {
tests/git-sync-upload-ahead.tests.ps1:629:        Remove-Item Env:\GSUA_STUB_CAPTURE_DIR -ErrorAction SilentlyContinue
tests/git-sync-upload-ahead.tests.ps1:630:        Remove-Item $fx.tmp -Recurse -Force -ErrorAction SilentlyContinue
tests/git-sync-upload-ahead.tests.ps1:631:    }
tests/git-sync-upload-ahead.tests.ps1:632:}
tests/git-sync-upload-ahead.tests.ps1:634:# =========================================================================
tests/git-sync-upload-ahead.tests.ps1:635:if ($Only -eq 'main-tree-lags-upstream-refused' -or $Only -eq 'all') {
tests/git-sync-upload-ahead.tests.ps1:636:    Write-Host "--- main-tree-lags-upstream-refused ---"
tests/git-sync-upload-ahead.tests.ps1:637:    # v1.3.9: origin/<branch> is only the NAS main tree's copy of upstream. When the real upstream tip (the NAS leg's upstream_sha)
tests/git-sync-upload-ahead.tests.ps1:638:    # is a different commit, the upload base is stale: refuse with MAIN TREE LAGS UPSTREAM and the merge-ff remedy, before any upload.
tests/git-sync-upload-ahead.tests.ps1:639:    $fx = New-BareFixture
tests/git-sync-upload-ahead.tests.ps1:640:    $capDir = Join-Path $fx.tmp 'capture'
tests/git-sync-upload-ahead.tests.ps1:641:    try {
tests/git-sync-upload-ahead.tests.ps1:642:        Push-Location $fx.clone
tests/git-sync-upload-ahead.tests.ps1:643:        try {
tests/git-sync-upload-ahead.tests.ps1:644:            git config core.autocrlf false
tests/git-sync-upload-ahead.tests.ps1:645:            [IO.File]::WriteAllText((Join-Path $fx.clone 'keep.txt'), "keep-v2`n", [Text.UTF8Encoding]::new($false))
tests/git-sync-upload-ahead.tests.ps1:646:            git add -A
tests/git-sync-upload-ahead.tests.ps1:647:            git commit -q -m "local ahead: fast-forward range, main tree lags upstream"
tests/git-sync-upload-ahead.tests.ps1:648:        } finally { Pop-Location }
tests/git-sync-upload-ahead.tests.ps1:650:        $env:GSUA_STUB_CAPTURE_DIR = $capDir
tests/git-sync-upload-ahead.tests.ps1:651:        $env:GSUA_STUB_UPSTREAM_OVERRIDE = ('c' * 40)
tests/git-sync-upload-ahead.tests.ps1:652:        $cfgPath = New-StubConfig -TmpDir $fx.tmp -CaptureDir $capDir
tests/git-sync-upload-ahead.tests.ps1:653:        $res = Invoke-GitSyncUploadAhead -ClonePath $fx.clone -ConfigPath $cfgPath
tests/git-sync-upload-ahead.tests.ps1:654:        Write-Host $res.out
tests/git-sync-upload-ahead.tests.ps1:655:        Assert-True ($res.exit_code -ne 0) "an upload from a base behind the real upstream tip must exit non-zero"
tests/git-sync-upload-ahead.tests.ps1:656:        Assert-True ($res.out -match 'MAIN TREE LAGS UPSTREAM') "output must carry the marker MAIN TREE LAGS UPSTREAM -- actual: $($res.out)"
tests/git-sync-upload-ahead.tests.ps1:657:        Assert-True ($res.out -match 'merge-ff -BranchName origin/master') "output must name the merge-ff remedy -- actual: $($res.out)"
tests/git-sync-upload-ahead.tests.ps1:658:        Assert-True (-not (Test-Path (Join-Path $capDir 'invocations.log'))) "the upload must NOT be dispatched when the base is behind the real upstream tip"
tests/git-sync-upload-ahead.tests.ps1:660:        # control: the same clone with the real tip equal to the base uploads normally
tests/git-sync-upload-ahead.tests.ps1:661:        Remove-Item Env:\GSUA_STUB_UPSTREAM_OVERRIDE -ErrorAction SilentlyContinue
tests/git-sync-upload-ahead.tests.ps1:662:        $res2 = Invoke-GitSyncUploadAhead -ClonePath $fx.clone -ConfigPath $cfgPath
tests/git-sync-upload-ahead.tests.ps1:663:        Assert-True ($res2.exit_code -eq 0) "control: with the base equal to the real tip the upload must succeed -- actual: $($res2.out)"
tests/git-sync-upload-ahead.tests.ps1:664:        Assert-True (Test-Path (Join-Path $capDir 'invocations.log')) "control: the upload must be dispatched"
tests/git-sync-upload-ahead.tests.ps1:665:    } finally {
tests/git-sync-upload-ahead.tests.ps1:666:        Remove-Item Env:\GSUA_STUB_CAPTURE_DIR -ErrorAction SilentlyContinue
tests/git-sync-upload-ahead.tests.ps1:667:        Remove-Item Env:\GSUA_STUB_UPSTREAM_OVERRIDE -ErrorAction SilentlyContinue
tests/git-sync-upload-ahead.tests.ps1:668:        Remove-Item $fx.tmp -Recurse -Force -ErrorAction SilentlyContinue
tests/git-sync-upload-ahead.tests.ps1:669:    }
tests/git-sync-upload-ahead.tests.ps1:670:}
tests/git-sync-upload-ahead.tests.ps1:672:# =========================================================================
tests/git-sync-upload-ahead.tests.ps1:673:if ($Only -eq 'fetch-failed-refused' -or $Only -eq 'all') {
tests/git-sync-upload-ahead.tests.ps1:674:    Write-Host "--- fetch-failed-refused ---"
tests/git-sync-upload-ahead.tests.ps1:675:    # The ancestor check reads the local origin/<branch> ref. If the pre-upload
tests/git-sync-upload-ahead.tests.ps1:676:    # fetch fails, that ref may be stale (the NAS may hold newer commits), so a
tests/git-sync-upload-ahead.tests.ps1:677:    # forced upload could overwrite NAS-side changes. The action must refuse
tests/git-sync-upload-ahead.tests.ps1:678:    # before any backend call instead of checking against a stale ref.
tests/git-sync-upload-ahead.tests.ps1:679:    $fx = New-BareFixture
tests/git-sync-upload-ahead.tests.ps1:680:    $capDir = Join-Path $fx.tmp 'capture'
tests/git-sync-upload-ahead.tests.ps1:681:    try {
tests/git-sync-upload-ahead.tests.ps1:682:        Push-Location $fx.clone
tests/git-sync-upload-ahead.tests.ps1:683:        try {
tests/git-sync-upload-ahead.tests.ps1:684:            git config core.autocrlf false
tests/git-sync-upload-ahead.tests.ps1:685:            [IO.File]::WriteAllText((Join-Path $fx.clone 'keep.txt'), "keep-v2`n", [Text.UTF8Encoding]::new($false))
tests/git-sync-upload-ahead.tests.ps1:686:            git add -A
tests/git-sync-upload-ahead.tests.ps1:687:            git commit -q -m "local ahead: fast-forward range, origin unreachable"
tests/git-sync-upload-ahead.tests.ps1:688:            # Point origin at a path that does not exist: fetch fails, the
tests/git-sync-upload-ahead.tests.ps1:689:            # remote-tracking ref origin/master stays (stale but an ancestor).
tests/git-sync-upload-ahead.tests.ps1:690:            Invoke-GitQuiet @('remote', 'set-url', 'origin', (Join-Path $fx.tmp 'does-not-exist.git'))
tests/git-sync-upload-ahead.tests.ps1:691:        } finally { Pop-Location }
tests/git-sync-upload-ahead.tests.ps1:693:        $env:GSUA_STUB_CAPTURE_DIR = $capDir
tests/git-sync-upload-ahead.tests.ps1:694:        $cfgPath = New-StubConfig -TmpDir $fx.tmp -CaptureDir $capDir
tests/git-sync-upload-ahead.tests.ps1:695:        $res = Invoke-GitSyncUploadAhead -ClonePath $fx.clone -ConfigPath $cfgPath
tests/git-sync-upload-ahead.tests.ps1:696:        Write-Host $res.out
tests/git-sync-upload-ahead.tests.ps1:697:        Assert-True ($res.exit_code -ne 0) "upload must exit non-zero when the origin fetch fails"
tests/git-sync-upload-ahead.tests.ps1:698:        Assert-True ($res.out -match '(?i)fetch') "output must name the fetch failure -- actual: $($res.out)"
tests/git-sync-upload-ahead.tests.ps1:699:        Assert-True (-not (Test-Path (Join-Path $capDir 'invocations.log'))) "backend must NOT be invoked when the origin fetch failed"
tests/git-sync-upload-ahead.tests.ps1:700:    } finally {
tests/git-sync-upload-ahead.tests.ps1:701:        Remove-Item Env:\GSUA_STUB_CAPTURE_DIR -ErrorAction SilentlyContinue
tests/git-sync-upload-ahead.tests.ps1:702:        Remove-Item $fx.tmp -Recurse -Force -ErrorAction SilentlyContinue
tests/git-sync-upload-ahead.tests.ps1:703:    }
tests/git-sync-upload-ahead.tests.ps1:704:}
tests/git-sync-upload-ahead.tests.ps1:706:# =========================================================================
tests/git-sync-upload-ahead.tests.ps1:707:if ($Only -eq 'local-align-after-success' -or $Only -eq 'all') {
tests/git-sync-upload-ahead.tests.ps1:708:    Write-Host "--- local-align-after-success ---"
tests/git-sync-upload-ahead.tests.ps1:709:    $fx = New-BareFixture
tests/git-sync-upload-ahead.tests.ps1:710:    $capDir = Join-Path $fx.tmp 'capture'
tests/git-sync-upload-ahead.tests.ps1:711:    try {
tests/git-sync-upload-ahead.tests.ps1:712:        $preSyncHead = ''
tests/git-sync-upload-ahead.tests.ps1:713:        Push-Location $fx.clone
tests/git-sync-upload-ahead.tests.ps1:714:        try {
tests/git-sync-upload-ahead.tests.ps1:715:            git config core.autocrlf false
tests/git-sync-upload-ahead.tests.ps1:716:            [IO.File]::WriteAllText((Join-Path $fx.clone 'keep.txt'), "keep-v2`n", [Text.UTF8Encoding]::new($false))
tests/git-sync-upload-ahead.tests.ps1:717:            git add -A
tests/git-sync-upload-ahead.tests.ps1:718:            git commit -q -m "local ahead: align test"
tests/git-sync-upload-ahead.tests.ps1:719:            $preSyncHead = (& git rev-parse HEAD | Select-Object -Last 1)
tests/git-sync-upload-ahead.tests.ps1:720:        } finally { Pop-Location }
tests/git-sync-upload-ahead.tests.ps1:722:        $env:GSUA_STUB_CAPTURE_DIR = $capDir
tests/git-sync-upload-ahead.tests.ps1:723:        $env:GSUA_STUB_PUSH_SOURCE = $fx.clone
tests/git-sync-upload-ahead.tests.ps1:724:        $env:GSUA_STUB_PUSH_TARGET = $fx.nas
tests/git-sync-upload-ahead.tests.ps1:725:        $env:GSUA_STUB_PUSH_BRANCH = 'master'
tests/git-sync-upload-ahead.tests.ps1:726:        $cfgPath = New-StubConfig -TmpDir $fx.tmp -CaptureDir $capDir
tests/git-sync-upload-ahead.tests.ps1:727:        $res = Invoke-GitSyncUploadAhead -ClonePath $fx.clone -ConfigPath $cfgPath
tests/git-sync-upload-ahead.tests.ps1:728:        Write-Host $res.out
tests/git-sync-upload-ahead.tests.ps1:729:        Assert-Equal 0 $res.exit_code "git-sync-upload-ahead invocation must succeed"
tests/git-sync-upload-ahead.tests.ps1:731:        Push-Location $fx.clone
tests/git-sync-upload-ahead.tests.ps1:732:        try {
tests/git-sync-upload-ahead.tests.ps1:733:            $branches = @(& git branch --list 'backup/pre-sync-*' | ForEach-Object { $_.Trim(' *') })
tests/git-sync-upload-ahead.tests.ps1:734:            Assert-True ($branches.Count -eq 0) "no backup/pre-sync-<ts> branch may be created when only the clone's own commits are uploaded, found $($branches.Count): $($branches -join ', ')"
tests/git-sync-upload-ahead.tests.ps1:735:            $nasTip = (& git --git-dir (Join-Path $fx.nas '') rev-parse master | Select-Object -Last 1)
tests/git-sync-upload-ahead.tests.ps1:736:            $newHead = (& git rev-parse HEAD | Select-Object -Last 1)
tests/git-sync-upload-ahead.tests.ps1:737:            Assert-Equal $nasTip $newHead "local HEAD must be aligned onto origin/master (the now-updated NAS tip) after a successful upload"
tests/git-sync-upload-ahead.tests.ps1:739:            $statusLines = @(& git status --porcelain | Where-Object { $_ -ne '' })
tests/git-sync-upload-ahead.tests.ps1:740:            Assert-True ($statusLines.Count -eq 0) "working tree must be clean after local-align"
tests/git-sync-upload-ahead.tests.ps1:741:        } finally { Pop-Location }
tests/git-sync-upload-ahead.tests.ps1:742:    } finally {
tests/git-sync-upload-ahead.tests.ps1:743:        Remove-Item Env:\GSUA_STUB_CAPTURE_DIR, Env:\GSUA_STUB_PUSH_SOURCE, Env:\GSUA_STUB_PUSH_TARGET, Env:\GSUA_STUB_PUSH_BRANCH -ErrorAction SilentlyContinue
tests/git-sync-upload-ahead.tests.ps1:744:        Remove-Item $fx.tmp -Recurse -Force -ErrorAction SilentlyContinue
tests/git-sync-upload-ahead.tests.ps1:745:    }
tests/git-sync-upload-ahead.tests.ps1:746:}
tests/git-sync-upload-ahead.tests.ps1:748:# =========================================================================
tests/git-sync-upload-ahead.tests.ps1:749:if ($Only -eq 'dirty-worktree-aborts' -or $Only -eq 'all') {
tests/git-sync-upload-ahead.tests.ps1:750:    Write-Host "--- dirty-worktree-aborts ---"
tests/git-sync-upload-ahead.tests.ps1:751:    $fx = New-BareFixture
tests/git-sync-upload-ahead.tests.ps1:752:    $capDir = Join-Path $fx.tmp 'capture'
tests/git-sync-upload-ahead.tests.ps1:753:    try {
tests/git-sync-upload-ahead.tests.ps1:754:        $preSyncHead = ''
tests/git-sync-upload-ahead.tests.ps1:755:        Push-Location $fx.clone
tests/git-sync-upload-ahead.tests.ps1:756:        try {
tests/git-sync-upload-ahead.tests.ps1:757:            git config core.autocrlf false
tests/git-sync-upload-ahead.tests.ps1:758:            [IO.File]::WriteAllText((Join-Path $fx.clone 'keep.txt'), "keep-v2`n", [Text.UTF8Encoding]::new($false))
tests/git-sync-upload-ahead.tests.ps1:759:            git add -A
tests/git-sync-upload-ahead.tests.ps1:760:            git commit -q -m "local ahead: dirty test"
tests/git-sync-upload-ahead.tests.ps1:761:            $preSyncHead = (& git rev-parse HEAD | Select-Object -Last 1)
tests/git-sync-upload-ahead.tests.ps1:762:            # Simulate a concurrent uncommitted edit that is still present when
tests/git-sync-upload-ahead.tests.ps1:763:            # the action reaches its post-upload local-align step.
tests/git-sync-upload-ahead.tests.ps1:764:            Add-Content -Path (Join-Path $fx.clone 'keep.txt') -Value 'uncommitted-concurrent-edit' -Encoding ASCII
tests/git-sync-upload-ahead.tests.ps1:765:        } finally { Pop-Location }
tests/git-sync-upload-ahead.tests.ps1:767:        $env:GSUA_STUB_CAPTURE_DIR = $capDir
tests/git-sync-upload-ahead.tests.ps1:768:        $env:GSUA_STUB_PUSH_SOURCE = $fx.clone
tests/git-sync-upload-ahead.tests.ps1:769:        $env:GSUA_STUB_PUSH_TARGET = $fx.nas
tests/git-sync-upload-ahead.tests.ps1:770:        $env:GSUA_STUB_PUSH_BRANCH = 'master'
tests/git-sync-upload-ahead.tests.ps1:771:        $cfgPath = New-StubConfig -TmpDir $fx.tmp -CaptureDir $capDir
tests/git-sync-upload-ahead.tests.ps1:772:        $res = Invoke-GitSyncUploadAhead -ClonePath $fx.clone -ConfigPath $cfgPath
tests/git-sync-upload-ahead.tests.ps1:773:        Write-Host $res.out
tests/git-sync-upload-ahead.tests.ps1:775:        Assert-True ($res.out -match 'dirty') "output must report the dirty-worktree condition -- actual: $($res.out)"
tests/git-sync-upload-ahead.tests.ps1:776:        Assert-True ($res.out -match (([regex]::Escape('keep.txt')))) "output must list the dirty file keep.txt"
tests/git-sync-upload-ahead.tests.ps1:777:        Assert-True ($res.out -match '"verified"\s*:\s*true') "dirty-worktree result must carry verified:true (the upload was verified before the local check) -- actual: $($res.out)"
tests/git-sync-upload-ahead.tests.ps1:778:        Assert-True ($res.out -match '"published_sha"\s*:\s*"[0-9a-f]{7,40}"') "dirty-worktree result must carry published_sha -- actual: $($res.out)"
tests/git-sync-upload-ahead.tests.ps1:779:        Assert-True ($res.out -match '"local_aligned"\s*:\s*false') "dirty-worktree result must say local_aligned:false -- actual: $($res.out)"
tests/git-sync-upload-ahead.tests.ps1:781:        Push-Location $fx.clone
tests/git-sync-upload-ahead.tests.ps1:782:        try {
tests/git-sync-upload-ahead.tests.ps1:783:            $branches = @(& git branch --list 'backup/pre-sync-*' | ForEach-Object { $_.Trim(' *') })
tests/git-sync-upload-ahead.tests.ps1:784:            Assert-True ($branches.Count -eq 0) "no backup/pre-sync-<ts> branch may be created when the working tree is dirty, found $($branches.Count)"
tests/git-sync-upload-ahead.tests.ps1:785:            $headNow = (& git rev-parse HEAD | Select-Object -Last 1)
tests/git-sync-upload-ahead.tests.ps1:786:            Assert-Equal $preSyncHead $headNow "HEAD must be untouched (no checkout -B) when the working tree is dirty"
tests/git-sync-upload-ahead.tests.ps1:787:            $statusLines = @(& git status --porcelain | Where-Object { $_ -ne '' })
tests/git-sync-upload-ahead.tests.ps1:788:            Assert-True ($statusLines.Count -gt 0) "the uncommitted edit must still be present (never force-overwritten)"
tests/git-sync-upload-ahead.tests.ps1:789:        } finally { Pop-Location }
tests/git-sync-upload-ahead.tests.ps1:790:    } finally {
tests/git-sync-upload-ahead.tests.ps1:791:        Remove-Item Env:\GSUA_STUB_CAPTURE_DIR, Env:\GSUA_STUB_PUSH_SOURCE, Env:\GSUA_STUB_PUSH_TARGET, Env:\GSUA_STUB_PUSH_BRANCH -ErrorAction SilentlyContinue
tests/git-sync-upload-ahead.tests.ps1:792:        Remove-Item $fx.tmp -Recurse -Force -ErrorAction SilentlyContinue
tests/git-sync-upload-ahead.tests.ps1:793:    }
tests/git-sync-upload-ahead.tests.ps1:794:}
tests/git-sync-upload-ahead.tests.ps1:796:# =========================================================================
tests/git-sync-upload-ahead.tests.ps1:797:if ($Only -eq 'stale-stat-not-dirty' -or $Only -eq 'all') {
tests/git-sync-upload-ahead.tests.ps1:798:    Write-Host "--- stale-stat-not-dirty ---"
tests/git-sync-upload-ahead.tests.ps1:799:    $fx = New-BareFixture
tests/git-sync-upload-ahead.tests.ps1:800:    $capDir = Join-Path $fx.tmp 'capture'
tests/git-sync-upload-ahead.tests.ps1:801:    try {
tests/git-sync-upload-ahead.tests.ps1:802:        Push-Location $fx.clone
tests/git-sync-upload-ahead.tests.ps1:803:        try {
tests/git-sync-upload-ahead.tests.ps1:804:            git config core.autocrlf false
tests/git-sync-upload-ahead.tests.ps1:805:            [IO.File]::WriteAllText((Join-Path $fx.clone 'keep.txt'), "keep-v3`n", [Text.UTF8Encoding]::new($false))
tests/git-sync-upload-ahead.tests.ps1:806:            git add -A
tests/git-sync-upload-ahead.tests.ps1:807:            git commit -q -m "local ahead: stale stat test"
tests/git-sync-upload-ahead.tests.ps1:808:            # content unchanged, only the mtime moves: the index stat is stale until it is refreshed
tests/git-sync-upload-ahead.tests.ps1:809:            (Get-Item (Join-Path $fx.clone 'keep.txt')).LastWriteTime = (Get-Date).AddMinutes(-7)
tests/git-sync-upload-ahead.tests.ps1:810:        } finally { Pop-Location }
tests/git-sync-upload-ahead.tests.ps1:812:        $env:GSUA_STUB_CAPTURE_DIR = $capDir
tests/git-sync-upload-ahead.tests.ps1:813:        $env:GSUA_STUB_PUSH_SOURCE = $fx.clone
tests/git-sync-upload-ahead.tests.ps1:814:        $env:GSUA_STUB_PUSH_TARGET = $fx.nas
tests/git-sync-upload-ahead.tests.ps1:815:        $env:GSUA_STUB_PUSH_BRANCH = 'master'
tests/git-sync-upload-ahead.tests.ps1:816:        $cfgPath = New-StubConfig -TmpDir $fx.tmp -CaptureDir $capDir
tests/git-sync-upload-ahead.tests.ps1:817:        $res = Invoke-GitSyncUploadAhead -ClonePath $fx.clone -ConfigPath $cfgPath
tests/git-sync-upload-ahead.tests.ps1:818:        Write-Host $res.out
tests/git-sync-upload-ahead.tests.ps1:820:        Assert-True ($res.out -notmatch 'dirty-worktree') "a stale index stat must not be reported as dirty-worktree -- actual: $($res.out)"
tests/git-sync-upload-ahead.tests.ps1:821:        Assert-True ($res.out -match '"verified"\s*:\s*true') "result must carry verified:true -- actual: $($res.out)"
tests/git-sync-upload-ahead.tests.ps1:822:        Push-Location $fx.clone
tests/git-sync-upload-ahead.tests.ps1:823:        try {
tests/git-sync-upload-ahead.tests.ps1:824:            $nasTip = (& git --git-dir (Join-Path $fx.nas '') rev-parse master | Select-Object -Last 1)
tests/git-sync-upload-ahead.tests.ps1:825:            $newHead = (& git rev-parse HEAD | Select-Object -Last 1)
tests/git-sync-upload-ahead.tests.ps1:826:            Assert-Equal $nasTip $newHead "local HEAD must be aligned onto the NAS tip"
tests/git-sync-upload-ahead.tests.ps1:827:            $statusLines = @(& git status --porcelain | Where-Object { $_ -ne '' })
tests/git-sync-upload-ahead.tests.ps1:828:            Assert-True ($statusLines.Count -eq 0) "working tree must be clean after local-align"
tests/git-sync-upload-ahead.tests.ps1:829:        } finally { Pop-Location }
tests/git-sync-upload-ahead.tests.ps1:830:    } finally {
tests/git-sync-upload-ahead.tests.ps1:831:        Remove-Item Env:\GSUA_STUB_CAPTURE_DIR, Env:\GSUA_STUB_PUSH_SOURCE, Env:\GSUA_STUB_PUSH_TARGET, Env:\GSUA_STUB_PUSH_BRANCH -ErrorAction SilentlyContinue
tests/git-sync-upload-ahead.tests.ps1:832:        Remove-Item $fx.tmp -Recurse -Force -ErrorAction SilentlyContinue
tests/git-sync-upload-ahead.tests.ps1:833:    }
tests/git-sync-upload-ahead.tests.ps1:834:}
tests/git-sync-upload-ahead.tests.ps1:836:# =========================================================================
tests/git-sync-upload-ahead.tests.ps1:837:# v1.4.0 publish-chain cases. Topology: upstream.git (true upstream) <- nas.git (the NAS main tree, the clone's origin) <- clone.
tests/git-sync-upload-ahead.tests.ps1:838:# The stub backend is tests/fixtures/stub-backend-chain.ps1 (nas-rev-sync / merge-ff / sync-upload-ahead / verify-published against the two bare repos).
tests/git-sync-upload-ahead.tests.ps1:840:function New-ChainFixture {
tests/git-sync-upload-ahead.tests.ps1:841:    $tmp = New-TempDir
tests/git-sync-upload-ahead.tests.ps1:842:    $up = Join-Path $tmp 'upstream.git'
tests/git-sync-upload-ahead.tests.ps1:843:    $nas = Join-Path $tmp 'nas.git'
tests/git-sync-upload-ahead.tests.ps1:844:    $seed = Join-Path $tmp 'seed'
tests/git-sync-upload-ahead.tests.ps1:845:    $clone = Join-Path $tmp 'clone'
tests/git-sync-upload-ahead.tests.ps1:846:    Invoke-GitQuiet @('init', '-q', '--bare', $up)
tests/git-sync-upload-ahead.tests.ps1:847:    Invoke-GitQuiet @('init', '-q', '-b', 'master', $seed)
tests/git-sync-upload-ahead.tests.ps1:848:    Push-Location $seed
tests/git-sync-upload-ahead.tests.ps1:849:    try {
tests/git-sync-upload-ahead.tests.ps1:850:        git config core.autocrlf false
tests/git-sync-upload-ahead.tests.ps1:851:        git config user.email test@example.com
tests/git-sync-upload-ahead.tests.ps1:852:        git config user.name test
tests/git-sync-upload-ahead.tests.ps1:853:        [IO.File]::WriteAllText((Join-Path $seed 'keep.txt'), "keep`n", [Text.UTF8Encoding]::new($false))
tests/git-sync-upload-ahead.tests.ps1:854:        [IO.File]::WriteAllText((Join-Path $seed 'gone.txt'), "gone`n", [Text.UTF8Encoding]::new($false))
tests/git-sync-upload-ahead.tests.ps1:855:        git add -A
tests/git-sync-upload-ahead.tests.ps1:856:        git commit -q -m init
tests/git-sync-upload-ahead.tests.ps1:857:        git remote add origin $up
tests/git-sync-upload-ahead.tests.ps1:858:        Invoke-GitQuiet @('push', '-q', 'origin', 'HEAD:master')
tests/git-sync-upload-ahead.tests.ps1:859:    } finally { Pop-Location }
tests/git-sync-upload-ahead.tests.ps1:860:    Invoke-GitQuiet @('clone', '-q', '--bare', $up, $nas)
tests/git-sync-upload-ahead.tests.ps1:861:    Invoke-GitQuiet @('clone', '-q', $nas, $clone)
tests/git-sync-upload-ahead.tests.ps1:862:    Push-Location $clone
tests/git-sync-upload-ahead.tests.ps1:863:    try {
tests/git-sync-upload-ahead.tests.ps1:864:        git config user.email test@example.com
tests/git-sync-upload-ahead.tests.ps1:865:        git config user.name test
tests/git-sync-upload-ahead.tests.ps1:866:        git config core.autocrlf false
tests/git-sync-upload-ahead.tests.ps1:867:        Invoke-GitQuiet @('checkout', '-q', '-B', 'master')
tests/git-sync-upload-ahead.tests.ps1:868:        Invoke-GitQuiet @('checkout', '-f', 'HEAD', '--', '.')
tests/git-sync-upload-ahead.tests.ps1:869:    } finally { Pop-Location }
tests/git-sync-upload-ahead.tests.ps1:870:    return [ordered]@{ tmp = $tmp; up = $up; nas = $nas; seed = $seed; clone = $clone }
tests/git-sync-upload-ahead.tests.ps1:871:}
tests/git-sync-upload-ahead.tests.ps1:873:function Add-UpstreamCommit {
tests/git-sync-upload-ahead.tests.ps1:874:    # A peer publishes straight to upstream: the NAS main tree (nas.git) does not move, so it lags.
tests/git-sync-upload-ahead.tests.ps1:875:    param($Fx, [string]$File, [string]$Text)
tests/git-sync-upload-ahead.tests.ps1:876:    Push-Location $Fx.seed
tests/git-sync-upload-ahead.tests.ps1:877:    try {
tests/git-sync-upload-ahead.tests.ps1:878:        [IO.File]::WriteAllText((Join-Path $Fx.seed $File), $Text, [Text.UTF8Encoding]::new($false))
tests/git-sync-upload-ahead.tests.ps1:879:        git add -A
tests/git-sync-upload-ahead.tests.ps1:880:        git commit -q -m "peer: $File"
tests/git-sync-upload-ahead.tests.ps1:881:        Invoke-GitQuiet @('push', '-q', 'origin', 'HEAD:master')
tests/git-sync-upload-ahead.tests.ps1:882:    } finally { Pop-Location }
tests/git-sync-upload-ahead.tests.ps1:883:}
tests/git-sync-upload-ahead.tests.ps1:885:function Add-LocalCommit {
tests/git-sync-upload-ahead.tests.ps1:886:    param($Fx, [string]$File, [string]$Text, [string]$Message = 'local ahead')
tests/git-sync-upload-ahead.tests.ps1:887:    Push-Location $Fx.clone
tests/git-sync-upload-ahead.tests.ps1:888:    try {
tests/git-sync-upload-ahead.tests.ps1:889:        [IO.File]::WriteAllText((Join-Path $Fx.clone $File), $Text, [Text.UTF8Encoding]::new($false))
tests/git-sync-upload-ahead.tests.ps1:890:        git add -A
tests/git-sync-upload-ahead.tests.ps1:891:        git commit -q -m $Message
tests/git-sync-upload-ahead.tests.ps1:892:    } finally { Pop-Location }
tests/git-sync-upload-ahead.tests.ps1:893:}
tests/git-sync-upload-ahead.tests.ps1:895:function Get-GitOut {
tests/git-sync-upload-ahead.tests.ps1:896:    param([string]$Repo, [string[]]$GitArgs)
tests/git-sync-upload-ahead.tests.ps1:897:    $prevEAP = $ErrorActionPreference
tests/git-sync-upload-ahead.tests.ps1:898:    $ErrorActionPreference = 'Continue'
tests/git-sync-upload-ahead.tests.ps1:899:    try { $o = & git -C $Repo @GitArgs 2>$null } finally { $ErrorActionPreference = $prevEAP }
tests/git-sync-upload-ahead.tests.ps1:900:    return (@($o) -join "`n").Trim()
tests/git-sync-upload-ahead.tests.ps1:901:}
tests/git-sync-upload-ahead.tests.ps1:903:function New-ChainConfig {
tests/git-sync-upload-ahead.tests.ps1:904:    param($Fx)
tests/git-sync-upload-ahead.tests.ps1:905:    $stubSrc = Join-Path $PSScriptRoot 'fixtures\stub-backend-chain.ps1'
tests/git-sync-upload-ahead.tests.ps1:906:    $stubPath = Join-Path $Fx.tmp 'stub-backend-chain.ps1'
tests/git-sync-upload-ahead.tests.ps1:907:    Copy-Item -LiteralPath $stubSrc -Destination $stubPath -Force
tests/git-sync-upload-ahead.tests.ps1:908:    $cfg = [ordered]@{
tests/git-sync-upload-ahead.tests.ps1:909:        remoteHost = 'stub-host'; port = 1; sshUser = 'stub'; sshKey = 'stub-key'; remoteRoot = '/stub/root'
tests/git-sync-upload-ahead.tests.ps1:910:        remoteSkillsPrefix = '03-skills'; localSkillsDir = $Fx.tmp; synologyGitBackendPath = $stubPath; skillsManagerPath = $stubPath
tests/git-sync-upload-ahead.tests.ps1:911:    }
tests/git-sync-upload-ahead.tests.ps1:912:    $cfgPath = Join-Path $Fx.tmp 'config.json'
tests/git-sync-upload-ahead.tests.ps1:913:    [IO.File]::WriteAllText($cfgPath, ($cfg | ConvertTo-Json), [Text.UTF8Encoding]::new($false))
tests/git-sync-upload-ahead.tests.ps1:914:    return $cfgPath
tests/git-sync-upload-ahead.tests.ps1:915:}
tests/git-sync-upload-ahead.tests.ps1:917:function Invoke-ChainWrapper {
tests/git-sync-upload-ahead.tests.ps1:918:    # Runs the wrapper against the chain fixture. Returns out, exit_code, json (the last JSON line of the output, or $null) and the
tests/git-sync-upload-ahead.tests.ps1:919:    # stub's actions.log lines (one per backend call).
tests/git-sync-upload-ahead.tests.ps1:920:    param($Fx, [string]$ConfigPath, [switch]$TempWorktree, [hashtable]$StubEnv = @{})
tests/git-sync-upload-ahead.tests.ps1:921:    $capDir = Join-Path $Fx.tmp 'capture'
tests/git-sync-upload-ahead.tests.ps1:922:    $names = @('GSUA_STUB_NAS_GIT', 'GSUA_STUB_UPSTREAM_GIT', 'GSUA_STUB_CAPTURE_DIR') + @($StubEnv.Keys)
tests/git-sync-upload-ahead.tests.ps1:923:    $saved = @{}
tests/git-sync-upload-ahead.tests.ps1:924:    foreach ($n in $names) { $saved[$n] = [Environment]::GetEnvironmentVariable($n) }
tests/git-sync-upload-ahead.tests.ps1:925:    [Environment]::SetEnvironmentVariable('GSUA_STUB_NAS_GIT', $Fx.nas)
tests/git-sync-upload-ahead.tests.ps1:926:    [Environment]::SetEnvironmentVariable('GSUA_STUB_UPSTREAM_GIT', $Fx.up)
tests/git-sync-upload-ahead.tests.ps1:927:    [Environment]::SetEnvironmentVariable('GSUA_STUB_CAPTURE_DIR', $capDir)
tests/git-sync-upload-ahead.tests.ps1:928:    foreach ($k in $StubEnv.Keys) { [Environment]::SetEnvironmentVariable($k, [string]$StubEnv[$k]) }
tests/git-sync-upload-ahead.tests.ps1:929:    $cmdArgs = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $scriptPath, '-Action', 'git-sync-upload-ahead', '-RepoName', 'fixture-repo',
tests/git-sync-upload-ahead.tests.ps1:930:                 '-ClonePath', $Fx.clone, '-RemoteRoot', '/stub/root', '-Branch', 'master', '-ConfigPath', $ConfigPath)
tests/git-sync-upload-ahead.tests.ps1:931:    if ($TempWorktree) { $cmdArgs += '-TempWorktree' }
tests/git-sync-upload-ahead.tests.ps1:932:    $prevEAP = $ErrorActionPreference
tests/git-sync-upload-ahead.tests.ps1:933:    $ErrorActionPreference = 'Continue'
tests/git-sync-upload-ahead.tests.ps1:934:    try { $out = @(& powershell.exe @cmdArgs 2>&1); $code = $LASTEXITCODE } finally {
tests/git-sync-upload-ahead.tests.ps1:935:        $ErrorActionPreference = $prevEAP
tests/git-sync-upload-ahead.tests.ps1:936:        foreach ($n in $names) { [Environment]::SetEnvironmentVariable($n, $saved[$n]) }
tests/git-sync-upload-ahead.tests.ps1:937:    }
tests/git-sync-upload-ahead.tests.ps1:938:    $lines = @($out | ForEach-Object { "$_" })
tests/git-sync-upload-ahead.tests.ps1:939:    $json = $null
tests/git-sync-upload-ahead.tests.ps1:940:    foreach ($l in $lines) { if ($l.TrimStart().StartsWith('{')) { try { $json = $l | ConvertFrom-Json } catch { } } }
tests/git-sync-upload-ahead.tests.ps1:941:    $actions = @()
tests/git-sync-upload-ahead.tests.ps1:942:    $logPath = Join-Path $capDir 'actions.log'
tests/git-sync-upload-ahead.tests.ps1:943:    if (Test-Path $logPath) { $actions = @(Get-Content -LiteralPath $logPath) }
tests/git-sync-upload-ahead.tests.ps1:944:    return [ordered]@{ out = ($lines -join "`n"); exit_code = $code; json = $json; actions = $actions }
tests/git-sync-upload-ahead.tests.ps1:945:}
tests/git-sync-upload-ahead.tests.ps1:947:function Get-ActionIndex {
tests/git-sync-upload-ahead.tests.ps1:948:    param($Actions, [string]$Name)
tests/git-sync-upload-ahead.tests.ps1:949:    for ($i = 0; $i -lt $Actions.Count; $i++) { if ($Actions[$i] -like "$Name|*") { return $i } }
tests/git-sync-upload-ahead.tests.ps1:950:    return -1
tests/git-sync-upload-ahead.tests.ps1:951:}
tests/git-sync-upload-ahead.tests.ps1:953:# =========================================================================
tests/git-sync-upload-ahead.tests.ps1:954:if ($Only -eq 'lagging-main-tree-merge-ff' -or $Only -eq 'all') {
tests/git-sync-upload-ahead.tests.ps1:955:    Write-Host "--- lagging-main-tree-merge-ff ---"
tests/git-sync-upload-ahead.tests.ps1:956:    # The NAS main tree lags upstream (a peer published straight to upstream). The clone already holds the upstream tip locally, so its
tests/git-sync-upload-ahead.tests.ps1:957:    # own commit is a pure fast-forward range once the main tree is caught up. The wrapper must run merge-ff -BranchName origin/<branch>
tests/git-sync-upload-ahead.tests.ps1:958:    # itself before the upload, and upload with -BaseCommit equal to the real upstream tip.
tests/git-sync-upload-ahead.tests.ps1:959:    $fx = New-ChainFixture
tests/git-sync-upload-ahead.tests.ps1:960:    try {
tests/git-sync-upload-ahead.tests.ps1:961:        Add-UpstreamCommit -Fx $fx -File 'peer.txt' -Text "peer`n"
tests/git-sync-upload-ahead.tests.ps1:962:        Invoke-GitQuiet @('-C', $fx.clone, 'fetch', '-q', $fx.up, 'master')
tests/git-sync-upload-ahead.tests.ps1:963:        Invoke-GitQuiet @('-C', $fx.clone, 'merge', '-q', '--ff-only', 'FETCH_HEAD')
tests/git-sync-upload-ahead.tests.ps1:964:        Add-LocalCommit -Fx $fx -File 'keep.txt' -Text "keep-v2`n" -Message 'local ahead: keep v2'
tests/git-sync-upload-ahead.tests.ps1:965:        $upTipBefore = Get-GitOut $fx.up @('rev-parse', 'master')
tests/git-sync-upload-ahead.tests.ps1:966:        $cfg = New-ChainConfig -Fx $fx
tests/git-sync-upload-ahead.tests.ps1:967:        $r = Invoke-ChainWrapper -Fx $fx -ConfigPath $cfg
tests/git-sync-upload-ahead.tests.ps1:968:        Write-Host $r.out
tests/git-sync-upload-ahead.tests.ps1:969:        Assert-Equal 0 $r.exit_code "lagging main tree: the wrapper must finish by itself -- output: $($r.out)"
tests/git-sync-upload-ahead.tests.ps1:970:        Assert-True ($null -ne $r.json -and $r.json.ok -eq $true) "lagging main tree: result must be ok:true -- output: $($r.out)"
tests/git-sync-upload-ahead.tests.ps1:971:        $iFf = Get-ActionIndex $r.actions 'merge-ff'
tests/git-sync-upload-ahead.tests.ps1:972:        $iUp = Get-ActionIndex $r.actions 'sync-upload-ahead'
tests/git-sync-upload-ahead.tests.ps1:973:        Assert-True ($iFf -ge 0) "lagging main tree: the wrapper must call the backend merge-ff -- actions: $($r.actions -join ' ; ')"
tests/git-sync-upload-ahead.tests.ps1:974:        Assert-True ($iUp -ge 0 -and $iFf -ge 0 -and $iFf -lt $iUp) "lagging main tree: merge-ff must run before the upload -- actions: $($r.actions -join ' ; ')"
tests/git-sync-upload-ahead.tests.ps1:975:        if ($iFf -ge 0) { Assert-True ($r.actions[$iFf] -match '\|branch=origin/master\|') "merge-ff must be called with -BranchName origin/master -- $($r.actions[$iFf])" }
tests/git-sync-upload-ahead.tests.ps1:976:        if ($iUp -ge 0) { Assert-True ($r.actions[$iUp] -match "base=$upTipBefore\|") "the upload base must be the real upstream tip $upTipBefore -- $($r.actions[$iUp])" }
tests/git-sync-upload-ahead.tests.ps1:977:        if ($r.json) { Assert-True (@($r.json.uploaded).Count -eq 1 -and @($r.json.uploaded)[0] -eq 'keep.txt') "only the local commit's file is uploaded -- uploaded: $(@($r.json.uploaded) -join ',')" }
tests/git-sync-upload-ahead.tests.ps1:978:    } finally { Remove-Item $fx.tmp -Recurse -Force -ErrorAction SilentlyContinue }
tests/git-sync-upload-ahead.tests.ps1:979:}
tests/git-sync-upload-ahead.tests.ps1:981:# =========================================================================
tests/git-sync-upload-ahead.tests.ps1:982:if ($Only -eq 'diverged-rebase-publish' -or $Only -eq 'all') {
tests/git-sync-upload-ahead.tests.ps1:983:    Write-Host "--- diverged-rebase-publish ---"
tests/git-sync-upload-ahead.tests.ps1:984:    # origin/<branch> (the main tree, in sync with upstream) holds a commit the clone lacks while the clone holds its own: diverged.
tests/git-sync-upload-ahead.tests.ps1:985:    # Clean working tree: the wrapper backs up, rebases the local commit onto origin/<branch>, uploads only its own files and ends aligned.
tests/git-sync-upload-ahead.tests.ps1:986:    $fx = New-ChainFixture
tests/git-sync-upload-ahead.tests.ps1:987:    try {
tests/git-sync-upload-ahead.tests.ps1:988:        Add-LocalCommit -Fx $fx -File 'keep.txt' -Text "keep-v2`n" -Message 'local ahead: keep v2'
tests/git-sync-upload-ahead.tests.ps1:989:        Add-UpstreamCommit -Fx $fx -File 'peer.txt' -Text "peer`n"
tests/git-sync-upload-ahead.tests.ps1:990:        Invoke-GitQuiet @('--git-dir', $fx.nas, 'fetch', '-q', $fx.up, 'refs/heads/master:refs/heads/master')
tests/git-sync-upload-ahead.tests.ps1:991:        $cfg = New-ChainConfig -Fx $fx
tests/git-sync-upload-ahead.tests.ps1:992:        $r = Invoke-ChainWrapper -Fx $fx -ConfigPath $cfg
tests/git-sync-upload-ahead.tests.ps1:993:        Write-Host $r.out
tests/git-sync-upload-ahead.tests.ps1:994:        Assert-Equal 0 $r.exit_code "diverged clone: the wrapper must finish by itself -- output: $($r.out)"
tests/git-sync-upload-ahead.tests.ps1:995:        Assert-True ($null -ne $r.json -and $r.json.ok -eq $true) "diverged clone: result must be ok:true -- output: $($r.out)"
tests/git-sync-upload-ahead.tests.ps1:996:        $backups = @((Get-GitOut $fx.clone @('branch', '--list', 'backup/pre-rebase-*')) -split "`n" | Where-Object { $_.Trim() })
tests/git-sync-upload-ahead.tests.ps1:997:        Assert-True ($backups.Count -eq 0) "no backup/pre-rebase-* branch may be created by the rebase"
tests/git-sync-upload-ahead.tests.ps1:998:        if ($r.json) {
tests/git-sync-upload-ahead.tests.ps1:999:            Assert-True (@($r.json.uploaded).Count -eq 1 -and @($r.json.uploaded)[0] -eq 'keep.txt') "only the local commit's file is uploaded, not the peer's -- uploaded: $(@($r.json.uploaded) -join ',')"
tests/git-sync-upload-ahead.tests.ps1:1000:            $upTip = Get-GitOut $fx.up @('rev-parse', 'master')
tests/git-sync-upload-ahead.tests.ps1:1001:            Assert-Equal $upTip $r.json.head_sha "head_sha must be the new upstream tip"
tests/git-sync-upload-ahead.tests.ps1:1002:            Assert-Equal $upTip (Get-GitOut $fx.clone @('rev-parse', 'HEAD')) "local HEAD must be the new upstream tip"
tests/git-sync-upload-ahead.tests.ps1:1003:            Assert-Equal "keep-v2" (Get-GitOut $fx.up @('show', 'master:keep.txt')) "upstream must hold the local commit's keep.txt"
tests/git-sync-upload-ahead.tests.ps1:1004:            Assert-Equal "peer" (Get-GitOut $fx.up @('show', 'master:peer.txt')) "upstream must still hold the peer's peer.txt"
tests/git-sync-upload-ahead.tests.ps1:1005:        }
tests/git-sync-upload-ahead.tests.ps1:1006:    } finally { Remove-Item $fx.tmp -Recurse -Force -ErrorAction SilentlyContinue }
tests/git-sync-upload-ahead.tests.ps1:1007:}
tests/git-sync-upload-ahead.tests.ps1:1009:# =========================================================================
tests/git-sync-upload-ahead.tests.ps1:1010:if ($Only -eq 'align-to-published-tip' -or $Only -eq 'all') {
tests/git-sync-upload-ahead.tests.ps1:1011:    Write-Host "--- align-to-published-tip ---"
tests/git-sync-upload-ahead.tests.ps1:1012:    # -TempWorktree publishes to upstream only; the NAS main tree then lags and origin/<branch> is the pre-publish tip. The wrapper must
tests/git-sync-upload-ahead.tests.ps1:1013:    # catch the main tree up (merge-ff), verify the published commit on upstream (verify-published -Commit), align the local clone onto
tests/git-sync-upload-ahead.tests.ps1:1014:    # it and report head_sha = the new upstream tip -- never the lagging origin.
tests/git-sync-upload-ahead.tests.ps1:1015:    $fx = New-ChainFixture
tests/git-sync-upload-ahead.tests.ps1:1016:    try {
tests/git-sync-upload-ahead.tests.ps1:1017:        Add-LocalCommit -Fx $fx -File 'keep.txt' -Text "keep-v2`n" -Message 'local ahead: keep v2'
tests/git-sync-upload-ahead.tests.ps1:1018:        $oldTip = Get-GitOut $fx.up @('rev-parse', 'master')
tests/git-sync-upload-ahead.tests.ps1:1019:        $cfg = New-ChainConfig -Fx $fx
tests/git-sync-upload-ahead.tests.ps1:1020:        $r = Invoke-ChainWrapper -Fx $fx -ConfigPath $cfg -TempWorktree
tests/git-sync-upload-ahead.tests.ps1:1021:        Write-Host $r.out
tests/git-sync-upload-ahead.tests.ps1:1022:        Assert-Equal 0 $r.exit_code "align: the wrapper must finish by itself -- output: $($r.out)"
tests/git-sync-upload-ahead.tests.ps1:1023:        Assert-True ($null -ne $r.json -and $r.json.ok -eq $true) "align: result must be ok:true -- output: $($r.out)"
tests/git-sync-upload-ahead.tests.ps1:1024:        $upTip = Get-GitOut $fx.up @('rev-parse', 'master')
tests/git-sync-upload-ahead.tests.ps1:1025:        Assert-True ($upTip -ne $oldTip) "the upload must have moved upstream"
tests/git-sync-upload-ahead.tests.ps1:1026:        $iUp = Get-ActionIndex $r.actions 'sync-upload-ahead'
tests/git-sync-upload-ahead.tests.ps1:1027:        $iFf = Get-ActionIndex $r.actions 'merge-ff'
tests/git-sync-upload-ahead.tests.ps1:1028:        $iVp = Get-ActionIndex $r.actions 'verify-published'
tests/git-sync-upload-ahead.tests.ps1:1029:        Assert-True ($iUp -ge 0 -and $iFf -gt $iUp -and $iVp -gt $iFf) "order must be sync-upload-ahead, merge-ff, verify-published -- actions: $($r.actions -join ' ; ')"
tests/git-sync-upload-ahead.tests.ps1:1030:        if ($iVp -ge 0) { Assert-True ($r.actions[$iVp] -match "commit=$upTip\|") "verify-published must be called with -Commit <published sha> -- $($r.actions[$iVp])" }
tests/git-sync-upload-ahead.tests.ps1:1031:        Assert-Equal $upTip (Get-GitOut $fx.clone @('rev-parse', 'HEAD')) "local HEAD must be the new upstream tip"
tests/git-sync-upload-ahead.tests.ps1:1032:        Assert-Equal $upTip (Get-GitOut $fx.clone @('rev-parse', 'origin/master')) "origin/master must be the new upstream tip"
tests/git-sync-upload-ahead.tests.ps1:1033:        if ($r.json) {
tests/git-sync-upload-ahead.tests.ps1:1034:            Assert-Equal $upTip $r.json.head_sha "head_sha must be the new upstream tip, not the lagging origin ($oldTip)"
tests/git-sync-upload-ahead.tests.ps1:1035:            Assert-Equal $upTip $r.json.upstream_tip "upstream_tip must be the new upstream tip"
tests/git-sync-upload-ahead.tests.ps1:1036:            Assert-Equal $upTip $r.json.published_sha "published_sha must be the published commit"
tests/git-sync-upload-ahead.tests.ps1:1037:            Assert-True ($r.json.verified -eq $true) "verified must be true"
tests/git-sync-upload-ahead.tests.ps1:1038:        }
tests/git-sync-upload-ahead.tests.ps1:1039:    } finally { Remove-Item $fx.tmp -Recurse -Force -ErrorAction SilentlyContinue }
tests/git-sync-upload-ahead.tests.ps1:1040:}
tests/git-sync-upload-ahead.tests.ps1:1042:# =========================================================================
tests/git-sync-upload-ahead.tests.ps1:1043:if ($Only -eq 'unpublished-local-commit-kept' -or $Only -eq 'all') {
tests/git-sync-upload-ahead.tests.ps1:1044:    Write-Host "--- unpublished-local-commit-kept ---"
tests/git-sync-upload-ahead.tests.ps1:1045:    # Another session commits in the same clone while the upload runs. Aligning would drop that commit; the wrapper must refuse to align,
tests/git-sync-upload-ahead.tests.ps1:1046:    # list its sha and leave HEAD where it is.
tests/git-sync-upload-ahead.tests.ps1:1047:    $fx = New-ChainFixture
tests/git-sync-upload-ahead.tests.ps1:1048:    try {
tests/git-sync-upload-ahead.tests.ps1:1049:        Add-LocalCommit -Fx $fx -File 'keep.txt' -Text "keep-v2`n" -Message 'local ahead: keep v2'
tests/git-sync-upload-ahead.tests.ps1:1050:        $cfg = New-ChainConfig -Fx $fx
tests/git-sync-upload-ahead.tests.ps1:1051:        $r = Invoke-ChainWrapper -Fx $fx -ConfigPath $cfg -TempWorktree -StubEnv @{ GSUA_STUB_COMMIT_CLONE = $fx.clone }
tests/git-sync-upload-ahead.tests.ps1:1052:        Write-Host $r.out
tests/git-sync-upload-ahead.tests.ps1:1053:        $peerSha = Get-GitOut $fx.clone @('rev-parse', 'HEAD')
tests/git-sync-upload-ahead.tests.ps1:1054:        Assert-True ((Get-GitOut $fx.clone @('log', '-1', '--format=%s')) -match 'peer commit made while the upload ran') "fixture: the stub must have made the extra commit"
tests/git-sync-upload-ahead.tests.ps1:1055:        Assert-True ($null -ne $r.json -and $r.json.ok -eq $false) "result must be ok:false -- output: $($r.out)"
tests/git-sync-upload-ahead.tests.ps1:1056:        if ($r.json) {
tests/git-sync-upload-ahead.tests.ps1:1057:            Assert-Equal 'unpublished-local-commits' $r.json.reason "reason"
tests/git-sync-upload-ahead.tests.ps1:1058:            Assert-True (@($r.json.unpublished_commits) -contains $peerSha) "the extra commit $peerSha must be listed -- $(@($r.json.unpublished_commits) -join ',')"
tests/git-sync-upload-ahead.tests.ps1:1059:        }
tests/git-sync-upload-ahead.tests.ps1:1060:        Assert-Equal $peerSha (Get-GitOut $fx.clone @('rev-parse', 'HEAD')) "local HEAD must be unchanged (no checkout -B)"
tests/git-sync-upload-ahead.tests.ps1:1061:        $backups = @((Get-GitOut $fx.clone @('branch', '--list', 'backup/pre-sync-*')) -split "`n" | Where-Object { $_.Trim() })
tests/git-sync-upload-ahead.tests.ps1:1062:        Assert-True ($backups.Count -eq 0) "no backup/pre-sync-* branch may be created when the alignment is refused"
tests/git-sync-upload-ahead.tests.ps1:1063:    } finally { Remove-Item $fx.tmp -Recurse -Force -ErrorAction SilentlyContinue }
tests/git-sync-upload-ahead.tests.ps1:1064:}
tests/git-sync-upload-ahead.tests.ps1:1066:# =========================================================================
tests/git-sync-upload-ahead.tests.ps1:1067:if ($Only -eq 'merge-ff-refused-stops' -or $Only -eq 'all') {
tests/git-sync-upload-ahead.tests.ps1:1068:    Write-Host "--- merge-ff-refused-stops ---"
tests/git-sync-upload-ahead.tests.ps1:1069:    # The backend refuses merge-ff (another session's uncommitted tracked files on the NAS main tree). The wrapper must not reset, stash or
tests/git-sync-upload-ahead.tests.ps1:1070:    # clean anything: before the upload it stops without uploading; after the upload it reports ok:false main-tree-not-fast-forwarded.
tests/git-sync-upload-ahead.tests.ps1:1071:    $fx = New-ChainFixture
tests/git-sync-upload-ahead.tests.ps1:1072:    try {
tests/git-sync-upload-ahead.tests.ps1:1073:        Add-UpstreamCommit -Fx $fx -File 'peer.txt' -Text "peer`n"
tests/git-sync-upload-ahead.tests.ps1:1074:        Invoke-GitQuiet @('-C', $fx.clone, 'fetch', '-q', $fx.up, 'master')
tests/git-sync-upload-ahead.tests.ps1:1075:        Invoke-GitQuiet @('-C', $fx.clone, 'merge', '-q', '--ff-only', 'FETCH_HEAD')
tests/git-sync-upload-ahead.tests.ps1:1076:        Add-LocalCommit -Fx $fx -File 'keep.txt' -Text "keep-v2`n" -Message 'local ahead: keep v2'
tests/git-sync-upload-ahead.tests.ps1:1077:        $headBefore = Get-GitOut $fx.clone @('rev-parse', 'HEAD')
tests/git-sync-upload-ahead.tests.ps1:1078:        $cfg = New-ChainConfig -Fx $fx
tests/git-sync-upload-ahead.tests.ps1:1079:        $r = Invoke-ChainWrapper -Fx $fx -ConfigPath $cfg -StubEnv @{ GSUA_STUB_MERGEFF_FAIL = '1' }
tests/git-sync-upload-ahead.tests.ps1:1080:        Write-Host $r.out
tests/git-sync-upload-ahead.tests.ps1:1081:        Assert-True ($r.exit_code -ne 0) "pre-upload refusal must exit non-zero"
tests/git-sync-upload-ahead.tests.ps1:1082:        Assert-True ($r.out -match 'MAIN TREE LAGS UPSTREAM') "pre-upload refusal must name MAIN TREE LAGS UPSTREAM -- $($r.out)"
tests/git-sync-upload-ahead.tests.ps1:1083:        Assert-True ($r.out -match 'refused') "pre-upload refusal must carry the backend's refusal text -- $($r.out)"
tests/git-sync-upload-ahead.tests.ps1:1084:        Assert-True ((Get-ActionIndex $r.actions 'sync-upload-ahead') -lt 0) "nothing may be uploaded when merge-ff was refused -- actions: $($r.actions -join ' ; ')"
tests/git-sync-upload-ahead.tests.ps1:1085:        Assert-Equal $headBefore (Get-GitOut $fx.clone @('rev-parse', 'HEAD')) "pre-upload refusal: local HEAD must be unchanged"
tests/git-sync-upload-ahead.tests.ps1:1086:    } finally { Remove-Item $fx.tmp -Recurse -Force -ErrorAction SilentlyContinue }
tests/git-sync-upload-ahead.tests.ps1:1088:    $fx = New-ChainFixture
tests/git-sync-upload-ahead.tests.ps1:1089:    try {
tests/git-sync-upload-ahead.tests.ps1:1090:        Add-LocalCommit -Fx $fx -File 'keep.txt' -Text "keep-v2`n" -Message 'local ahead: keep v2'
tests/git-sync-upload-ahead.tests.ps1:1091:        $headBefore = Get-GitOut $fx.clone @('rev-parse', 'HEAD')
tests/git-sync-upload-ahead.tests.ps1:1092:        $cfg = New-ChainConfig -Fx $fx
tests/git-sync-upload-ahead.tests.ps1:1093:        $r = Invoke-ChainWrapper -Fx $fx -ConfigPath $cfg -TempWorktree -StubEnv @{ GSUA_STUB_MERGEFF_FAIL = '1' }
tests/git-sync-upload-ahead.tests.ps1:1094:        Write-Host $r.out
tests/git-sync-upload-ahead.tests.ps1:1095:        Assert-True ((Get-ActionIndex $r.actions 'sync-upload-ahead') -ge 0) "post-upload case: the upload itself must have run"
tests/git-sync-upload-ahead.tests.ps1:1096:        Assert-True ($null -ne $r.json -and $r.json.ok -eq $false) "post-upload refusal: result must be ok:false -- $($r.out)"
tests/git-sync-upload-ahead.tests.ps1:1097:        if ($r.json) { Assert-Equal 'main-tree-not-fast-forwarded' $r.json.reason "post-upload refusal reason" }
tests/git-sync-upload-ahead.tests.ps1:1098:        Assert-Equal $headBefore (Get-GitOut $fx.clone @('rev-parse', 'HEAD')) "post-upload refusal: local HEAD must be unchanged"
tests/git-sync-upload-ahead.tests.ps1:1099:        $backups = @((Get-GitOut $fx.clone @('branch', '--list', 'backup/pre-sync-*')) -split "`n" | Where-Object { $_.Trim() })
tests/git-sync-upload-ahead.tests.ps1:1100:        Assert-True ($backups.Count -eq 0) "post-upload refusal: no backup/pre-sync-* branch may be created"
tests/git-sync-upload-ahead.tests.ps1:1101:    } finally { Remove-Item $fx.tmp -Recurse -Force -ErrorAction SilentlyContinue }
tests/git-sync-upload-ahead.tests.ps1:1102:}
tests/git-sync-upload-ahead.tests.ps1:1104:# =========================================================================
tests/git-sync-upload-ahead.tests.ps1:1105:if ($Only -eq 'failure-records-in-queue-sheet' -or $Only -eq 'all') {
tests/git-sync-upload-ahead.tests.ps1:1106:    Write-Host "--- failure-records-in-queue-sheet ---"
tests/git-sync-upload-ahead.tests.ps1:1107:    # v1.8.0: a failure the backend leaves no queue row for is recorded with record-note -Result FAIL:<CODE>, exactly once; the success
tests/git-sync-upload-ahead.tests.ps1:1108:    # path records nothing; a record-note failure changes neither the result nor the exit code and shows a WARN.
tests/git-sync-upload-ahead.tests.ps1:1109:    # (a) pre-check failure: merge-ff refused before the upload
tests/git-sync-upload-ahead.tests.ps1:1110:    $fx = New-ChainFixture
tests/git-sync-upload-ahead.tests.ps1:1111:    try {
tests/git-sync-upload-ahead.tests.ps1:1112:        Add-UpstreamCommit -Fx $fx -File 'peer.txt' -Text "peer`n"
tests/git-sync-upload-ahead.tests.ps1:1113:        Invoke-GitQuiet @('-C', $fx.clone, 'fetch', '-q', $fx.up, 'master')
tests/git-sync-upload-ahead.tests.ps1:1114:        Invoke-GitQuiet @('-C', $fx.clone, 'merge', '-q', '--ff-only', 'FETCH_HEAD')
tests/git-sync-upload-ahead.tests.ps1:1115:        Add-LocalCommit -Fx $fx -File 'keep.txt' -Text "keep-v2`n" -Message 'local ahead: keep v2'
tests/git-sync-upload-ahead.tests.ps1:1116:        $cfg = New-ChainConfig -Fx $fx
tests/git-sync-upload-ahead.tests.ps1:1117:        $r = Invoke-ChainWrapper -Fx $fx -ConfigPath $cfg -StubEnv @{ GSUA_STUB_MERGEFF_FAIL = '1' }
tests/git-sync-upload-ahead.tests.ps1:1118:        $recs = @($r.actions | Where-Object { $_ -like 'record-note|*' })
tests/git-sync-upload-ahead.tests.ps1:1119:        Assert-True ($r.exit_code -ne 0) "precheck failure: exit code must stay non-zero"
tests/git-sync-upload-ahead.tests.ps1:1120:        Assert-True ($recs.Count -eq 1) "precheck failure: record-note must be called exactly once -- actions: $($r.actions -join ' ; ')"
tests/git-sync-upload-ahead.tests.ps1:1121:        if ($recs.Count -eq 1) { Assert-True ($recs[0] -match '\|result=FAIL:MAIN_TREE_NOT_FAST_FORWARDED$') "precheck failure: result must be FAIL:<CODE> -- $($recs[0])" }
tests/git-sync-upload-ahead.tests.ps1:1122:    } finally { Remove-Item $fx.tmp -Recurse -Force -ErrorAction SilentlyContinue }
tests/git-sync-upload-ahead.tests.ps1:1124:    # (b) post-upload alignment failure: merge-ff refused after the upload; JSON and exit code stay as before
tests/git-sync-upload-ahead.tests.ps1:1125:    $fx = New-ChainFixture
tests/git-sync-upload-ahead.tests.ps1:1126:    try {
tests/git-sync-upload-ahead.tests.ps1:1127:        Add-LocalCommit -Fx $fx -File 'keep.txt' -Text "keep-v2`n" -Message 'local ahead: keep v2'
tests/git-sync-upload-ahead.tests.ps1:1128:        $cfg = New-ChainConfig -Fx $fx
tests/git-sync-upload-ahead.tests.ps1:1129:        $r = Invoke-ChainWrapper -Fx $fx -ConfigPath $cfg -TempWorktree -StubEnv @{ GSUA_STUB_MERGEFF_FAIL = '1' }
tests/git-sync-upload-ahead.tests.ps1:1130:        $recs = @($r.actions | Where-Object { $_ -like 'record-note|*' })
tests/git-sync-upload-ahead.tests.ps1:1131:        Assert-True ($recs.Count -eq 1) "alignment failure: record-note must be called exactly once -- actions: $($r.actions -join ' ; ')"
tests/git-sync-upload-ahead.tests.ps1:1132:        if ($recs.Count -eq 1) { Assert-True ($recs[0] -match '\|result=FAIL:MAIN_TREE_NOT_FAST_FORWARDED$') "alignment failure: result must be FAIL:<CODE> -- $($recs[0])" }
tests/git-sync-upload-ahead.tests.ps1:1133:        Assert-True ($null -ne $r.json -and $r.json.ok -eq $false -and $r.json.reason -eq 'main-tree-not-fast-forwarded') "alignment failure: JSON unchanged -- $($r.out)"
tests/git-sync-upload-ahead.tests.ps1:1134:        Assert-Equal 1 $r.exit_code "alignment failure: exit code unchanged (1)"
tests/git-sync-upload-ahead.tests.ps1:1135:    } finally { Remove-Item $fx.tmp -Recurse -Force -ErrorAction SilentlyContinue }
tests/git-sync-upload-ahead.tests.ps1:1137:    # (c) dirty worktree after the upload: recorded once, exit code stays 0
tests/git-sync-upload-ahead.tests.ps1:1138:    $fx = New-ChainFixture
tests/git-sync-upload-ahead.tests.ps1:1139:    try {
tests/git-sync-upload-ahead.tests.ps1:1140:        Add-LocalCommit -Fx $fx -File 'keep.txt' -Text "keep-v2`n" -Message 'local ahead: keep v2'
tests/git-sync-upload-ahead.tests.ps1:1141:        [IO.File]::WriteAllText((Join-Path $fx.clone 'dirty.txt'), "x`n")
tests/git-sync-upload-ahead.tests.ps1:1142:        $cfg = New-ChainConfig -Fx $fx
tests/git-sync-upload-ahead.tests.ps1:1143:        $r = Invoke-ChainWrapper -Fx $fx -ConfigPath $cfg
tests/git-sync-upload-ahead.tests.ps1:1144:        $recs = @($r.actions | Where-Object { $_ -like 'record-note|*' })
tests/git-sync-upload-ahead.tests.ps1:1145:        Assert-True ($recs.Count -eq 1) "dirty worktree: record-note must be called exactly once -- actions: $($r.actions -join ' ; ')"
tests/git-sync-upload-ahead.tests.ps1:1146:        if ($recs.Count -eq 1) { Assert-True ($recs[0] -match '\|result=FAIL:DIRTY_WORKTREE$') "dirty worktree: result must be FAIL:DIRTY_WORKTREE -- $($recs[0])" }
tests/git-sync-upload-ahead.tests.ps1:1147:        Assert-Equal 0 $r.exit_code "dirty worktree: exit code stays 0"
tests/git-sync-upload-ahead.tests.ps1:1148:        Assert-True ($null -ne $r.json -and $r.json.reason -eq 'dirty-worktree') "dirty worktree: JSON unchanged -- $($r.out)"
tests/git-sync-upload-ahead.tests.ps1:1149:    } finally { Remove-Item $fx.tmp -Recurse -Force -ErrorAction SilentlyContinue }
tests/git-sync-upload-ahead.tests.ps1:1151:    # (d) success path: no record-note at all (the backend-failure path throws from Invoke-Backend before any record call)
tests/git-sync-upload-ahead.tests.ps1:1152:    $fx = New-ChainFixture
tests/git-sync-upload-ahead.tests.ps1:1153:    try {
tests/git-sync-upload-ahead.tests.ps1:1154:        Add-LocalCommit -Fx $fx -File 'keep.txt' -Text "keep-v2`n" -Message 'local ahead: keep v2'
tests/git-sync-upload-ahead.tests.ps1:1155:        $cfg = New-ChainConfig -Fx $fx
tests/git-sync-upload-ahead.tests.ps1:1156:        $r = Invoke-ChainWrapper -Fx $fx -ConfigPath $cfg
tests/git-sync-upload-ahead.tests.ps1:1157:        Assert-Equal 0 $r.exit_code "success path: exit 0 -- $($r.out)"
tests/git-sync-upload-ahead.tests.ps1:1158:        Assert-True (@($r.actions | Where-Object { $_ -like 'record-note|*' }).Count -eq 0) "success path: record-note must not be called -- actions: $($r.actions -join ' ; ')"
tests/git-sync-upload-ahead.tests.ps1:1159:    } finally { Remove-Item $fx.tmp -Recurse -Force -ErrorAction SilentlyContinue }
tests/git-sync-upload-ahead.tests.ps1:1161:    # (e) record-note itself fails: original result and exit code unchanged, a WARN line is printed
tests/git-sync-upload-ahead.tests.ps1:1162:    $fx = New-ChainFixture
tests/git-sync-upload-ahead.tests.ps1:1163:    try {
tests/git-sync-upload-ahead.tests.ps1:1164:        Add-LocalCommit -Fx $fx -File 'keep.txt' -Text "keep-v2`n" -Message 'local ahead: keep v2'
tests/git-sync-upload-ahead.tests.ps1:1165:        $cfg = New-ChainConfig -Fx $fx
tests/git-sync-upload-ahead.tests.ps1:1166:        $r = Invoke-ChainWrapper -Fx $fx -ConfigPath $cfg -TempWorktree -StubEnv @{ GSUA_STUB_MERGEFF_FAIL = '1'; GSUA_STUB_RECORD_FAIL = '1' }
tests/git-sync-upload-ahead.tests.ps1:1167:        Assert-True ($null -ne $r.json -and $r.json.ok -eq $false -and $r.json.reason -eq 'main-tree-not-fast-forwarded') "record failure: original JSON unchanged -- $($r.out)"
tests/git-sync-upload-ahead.tests.ps1:1168:        Assert-Equal 1 $r.exit_code "record failure: original exit code unchanged"
tests/git-sync-upload-ahead.tests.ps1:1169:        Assert-True ($r.out -match 'WARNING: git queue sheet record failed') "record failure: a WARN line must be printed -- $($r.out)"
tests/git-sync-upload-ahead.tests.ps1:1170:    } finally { Remove-Item $fx.tmp -Recurse -Force -ErrorAction SilentlyContinue }
tests/git-sync-upload-ahead.tests.ps1:1171:}
tests/git-sync-upload-ahead.tests.ps1:1173:# =========================================================================
tests/git-sync-upload-ahead.tests.ps1:1174:if ($Only -eq 'end-to-end-disposable-repo-lf-roundtrip' -or $Only -eq 'all') {
tests/git-sync-upload-ahead.tests.ps1:1175:    Write-Host "--- end-to-end-disposable-repo-lf-roundtrip (live SSH, disposable NAS repo) ---"
tests/git-sync-upload-ahead.tests.ps1:1176:    $RemoteHostName = 'rumi725p.synology.me'
tests/git-sync-upload-ahead.tests.ps1:1177:    $Port    = 23231
tests/git-sync-upload-ahead.tests.ps1:1178:    $SshUser = 'root'
tests/git-sync-upload-ahead.tests.ps1:1179:    $SshKey  = 'C:\Users\Synology\.ssh\id_ed25519'
tests/git-sync-upload-ahead.tests.ps1:1180:    $ts      = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
tests/git-sync-upload-ahead.tests.ps1:1181:    $testRoot = "/tmp/gsua-e2e-$ts"
tests/git-sync-upload-ahead.tests.ps1:1183:    function Invoke-NasSsh {
tests/git-sync-upload-ahead.tests.ps1:1184:        param([string]$Cmd)
tests/git-sync-upload-ahead.tests.ps1:1185:        $prevEAP = $ErrorActionPreference
tests/git-sync-upload-ahead.tests.ps1:1186:        $ErrorActionPreference = 'Continue'
tests/git-sync-upload-ahead.tests.ps1:1187:        try { $out = & ssh -o LogLevel=ERROR -o StrictHostKeyChecking=accept-new -p $Port -i $SshKey "$SshUser@$RemoteHostName" $Cmd } finally { $ErrorActionPreference = $prevEAP }
tests/git-sync-upload-ahead.tests.ps1:1188:        return $out
tests/git-sync-upload-ahead.tests.ps1:1189:    }
tests/git-sync-upload-ahead.tests.ps1:1191:    $tmp = New-TempDir
tests/git-sync-upload-ahead.tests.ps1:1192:    $clone = Join-Path $tmp 'clone'
tests/git-sync-upload-ahead.tests.ps1:1193:    try {
tests/git-sync-upload-ahead.tests.ps1:1194:        # synology-git-backend's mutating actions (sync-upload-ahead included)
tests/git-sync-upload-ahead.tests.ps1:1195:        # always run `git pull --rebase origin` as part of Invoke-PublishCore
tests/git-sync-upload-ahead.tests.ps1:1196:        # unless the caller explicitly passes -SkipRebase (Do-GitSyncUploadAhead
tests/git-sync-upload-ahead.tests.ps1:1197:        # does not). Production remote working trees are two-hop mirror clones
tests/git-sync-upload-ahead.tests.ps1:1198:        # that always have a real `origin` to rebase against, so a disposable
tests/git-sync-upload-ahead.tests.ps1:1199:        # test repo must mirror that shape (bare "origin.git" + a clone of it
tests/git-sync-upload-ahead.tests.ps1:1200:        # named "work") rather than a bare `git init` with no origin -- the
tests/git-sync-upload-ahead.tests.ps1:1201:        # latter makes the rebase step fail with "'origin' does not appear to
tests/git-sync-upload-ahead.tests.ps1:1202:        # be a git repository", which is an incomplete-fixture problem, not a
tests/git-sync-upload-ahead.tests.ps1:1203:        # defect in the backend.
tests/git-sync-upload-ahead.tests.ps1:1204:        Invoke-NasSsh "mkdir -p '$testRoot' && cd '$testRoot' && git init -q --bare origin.git && git clone -q '$testRoot/origin.git' work && cd work && git config user.email t@t.co && git config user.name t && printf 'seed\n' > seed.txt && git add -A && git commit -q -m seed && git push -q origin master" | Out-Null
tests/git-sync-upload-ahead.tests.ps1:1206:        Invoke-GitQuiet @('clone', '-q', '-b', 'master', "ssh://$SshUser@${RemoteHostName}:$Port$testRoot/work", $clone)
tests/git-sync-upload-ahead.tests.ps1:1207:        Assert-True (Test-Path (Join-Path $clone '.git')) "local clone of the disposable NAS repo must succeed"
tests/git-sync-upload-ahead.tests.ps1:1209:        $preSyncHead = ''
tests/git-sync-upload-ahead.tests.ps1:1210:        if (Test-Path (Join-Path $clone '.git')) {
tests/git-sync-upload-ahead.tests.ps1:1211:            Push-Location $clone
tests/git-sync-upload-ahead.tests.ps1:1212:            try {
tests/git-sync-upload-ahead.tests.ps1:1213:                git config user.email test@example.com
tests/git-sync-upload-ahead.tests.ps1:1214:                git config user.name test
tests/git-sync-upload-ahead.tests.ps1:1215:                git config core.autocrlf true
tests/git-sync-upload-ahead.tests.ps1:1217:                # Create local-ahead content with CJK built from code points
tests/git-sync-upload-ahead.tests.ps1:1218:                # (never embed raw CJK literals in a .ps1 file on this
tests/git-sync-upload-ahead.tests.ps1:1219:                # machine -- ps1-cjk-anchor-mojibake) so the LF-confirmation
tests/git-sync-upload-ahead.tests.ps1:1220:                # also exercises non-ASCII content end to end.
tests/git-sync-upload-ahead.tests.ps1:1221:                $cjk = [string]([char]0x6e2c) + ([char]0x8a66)
tests/git-sync-upload-ahead.tests.ps1:1222:                [IO.File]::WriteAllText((Join-Path $clone 'ahead.txt'), "line one`nline two CJK $cjk`n", [Text.UTF8Encoding]::new($false))
tests/git-sync-upload-ahead.tests.ps1:1223:                Invoke-GitQuiet @('checkout', '-f', 'HEAD', '--', 'seed.txt')
tests/git-sync-upload-ahead.tests.ps1:1224:                git add -A
tests/git-sync-upload-ahead.tests.ps1:1225:                git commit -q -m "local ahead: add ahead.txt"
tests/git-sync-upload-ahead.tests.ps1:1226:                $preSyncHead = (& git rev-parse HEAD | Select-Object -Last 1)
tests/git-sync-upload-ahead.tests.ps1:1227:            } finally { Pop-Location }
tests/git-sync-upload-ahead.tests.ps1:1229:            # Deliberately NOT passing -ConfigPath: this call must use the
tests/git-sync-upload-ahead.tests.ps1:1230:            # REAL machine-default config.json (which points at the REAL
tests/git-sync-upload-ahead.tests.ps1:1231:            # synology-git-backend.ps1 and real NAS credentials), unlike
tests/git-sync-upload-ahead.tests.ps1:1232:            # items 1-4's stub-config isolation.
tests/git-sync-upload-ahead.tests.ps1:1233:            $res = Invoke-GitSyncUploadAhead -ClonePath $clone -RemoteRoot "$testRoot/work" -Branch 'master'
tests/git-sync-upload-ahead.tests.ps1:1234:            Write-Host $res.out
tests/git-sync-upload-ahead.tests.ps1:1235:            Assert-Equal 0 $res.exit_code "live end-to-end git-sync-upload-ahead must succeed -- output: $($res.out)"
tests/git-sync-upload-ahead.tests.ps1:1237:            $hexDump = Invoke-NasSsh "cd '$testRoot/work' && git show HEAD:ahead.txt | od -An -tx1"
tests/git-sync-upload-ahead.tests.ps1:1238:            $hexFlat = ($hexDump -join ' ')
tests/git-sync-upload-ahead.tests.ps1:1239:            Write-Host "  hex dump of committed ahead.txt on NAS: $hexFlat"
tests/git-sync-upload-ahead.tests.ps1:1240:            Assert-True ($hexFlat -notmatch '(?i)(^|\s)0d(\s|$)') "committed ahead.txt on NAS must contain NO 0d (CR) byte -- hex dump: $hexFlat"
tests/git-sync-upload-ahead.tests.ps1:1242:            Push-Location $clone
tests/git-sync-upload-ahead.tests.ps1:1243:            try {
tests/git-sync-upload-ahead.tests.ps1:1244:                $branches = @(& git branch --list 'backup/pre-sync-*' | ForEach-Object { $_.Trim(' *') })
tests/git-sync-upload-ahead.tests.ps1:1245:                Assert-True ($branches.Count -eq 0) "local clone must have no backup/pre-sync-<ts> branch after the e2e run"
tests/git-sync-upload-ahead.tests.ps1:1246:                $remoteHeadSha = (Invoke-NasSsh "cd '$testRoot/work' && git rev-parse HEAD" | Select-Object -Last 1)
tests/git-sync-upload-ahead.tests.ps1:1247:                $localHeadSha  = (& git rev-parse HEAD | Select-Object -Last 1)
tests/git-sync-upload-ahead.tests.ps1:1248:                Assert-Equal $remoteHeadSha $localHeadSha "local clone HEAD must equal the NAS repo's HEAD after local-align"
tests/git-sync-upload-ahead.tests.ps1:1249:            } finally { Pop-Location }
tests/git-sync-upload-ahead.tests.ps1:1250:        }
tests/git-sync-upload-ahead.tests.ps1:1251:    } finally {
tests/git-sync-upload-ahead.tests.ps1:1252:        Invoke-NasSsh "rm -rf '$testRoot'" | Out-Null
tests/git-sync-upload-ahead.tests.ps1:1253:        $lsCheck = Invoke-NasSsh "test -e '$testRoot' && echo STILL_EXISTS || echo GONE"
tests/git-sync-upload-ahead.tests.ps1:1254:        Assert-True (($lsCheck -join '') -match 'GONE') "disposable NAS test root must be confirmed removed after cleanup -- actual: $lsCheck"
tests/git-sync-upload-ahead.tests.ps1:1255:        Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
tests/git-sync-upload-ahead.tests.ps1:1256:    }
tests/git-sync-upload-ahead.tests.ps1:1257:}
tests/git-sync-upload-ahead.tests.ps1:1259:# =========================================================================
tests/git-sync-upload-ahead.tests.ps1:1260:if ($Only -eq 'e2e-modify-tracked-file' -or $Only -eq 'all') {
tests/git-sync-upload-ahead.tests.ps1:1261:    Write-Host "--- e2e-modify-tracked-file (live SSH, disposable NAS repo) ---"
tests/git-sync-upload-ahead.tests.ps1:1262:    # Discriminating case for the always-Force fix: modify a file that the
tests/git-sync-upload-ahead.tests.ps1:1263:    # NAS repo already tracks. Before the fix the backend baseline guard
tests/git-sync-upload-ahead.tests.ps1:1264:    # refused this with "no baseline recorded".
tests/git-sync-upload-ahead.tests.ps1:1265:    $RemoteHostName = 'rumi725p.synology.me'
tests/git-sync-upload-ahead.tests.ps1:1266:    $Port    = 23231
tests/git-sync-upload-ahead.tests.ps1:1267:    $SshUser = 'root'
tests/git-sync-upload-ahead.tests.ps1:1268:    $SshKey  = 'C:\Users\Synology\.ssh\id_ed25519'
tests/git-sync-upload-ahead.tests.ps1:1269:    $ts      = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
tests/git-sync-upload-ahead.tests.ps1:1270:    $testRoot = "/tmp/gsua-e2e-mod-$ts"
tests/git-sync-upload-ahead.tests.ps1:1272:    function Invoke-NasSshMod {
tests/git-sync-upload-ahead.tests.ps1:1273:        param([string]$Cmd)
tests/git-sync-upload-ahead.tests.ps1:1274:        $prevEAP = $ErrorActionPreference
tests/git-sync-upload-ahead.tests.ps1:1275:        $ErrorActionPreference = 'Continue'
tests/git-sync-upload-ahead.tests.ps1:1276:        try { $out = & ssh -o LogLevel=ERROR -o StrictHostKeyChecking=accept-new -p $Port -i $SshKey "$SshUser@$RemoteHostName" $Cmd } finally { $ErrorActionPreference = $prevEAP }
tests/git-sync-upload-ahead.tests.ps1:1277:        return $out
tests/git-sync-upload-ahead.tests.ps1:1278:    }
tests/git-sync-upload-ahead.tests.ps1:1280:    $tmp = New-TempDir
tests/git-sync-upload-ahead.tests.ps1:1281:    $clone = Join-Path $tmp 'clone'
tests/git-sync-upload-ahead.tests.ps1:1282:    try {
tests/git-sync-upload-ahead.tests.ps1:1283:        Invoke-NasSshMod "mkdir -p '$testRoot' && cd '$testRoot' && git init -q --bare origin.git && git clone -q '$testRoot/origin.git' work && cd work && git config user.email t@t.co && git config user.name t && printf 'seed\n' > seed.txt && git add -A && git commit -q -m seed && git push -q origin master" | Out-Null
tests/git-sync-upload-ahead.tests.ps1:1285:        Invoke-GitQuiet @('clone', '-q', '-b', 'master', "ssh://$SshUser@${RemoteHostName}:$Port$testRoot/work", $clone)
tests/git-sync-upload-ahead.tests.ps1:1286:        Assert-True (Test-Path (Join-Path $clone '.git')) "local clone of the disposable NAS repo must succeed"
tests/git-sync-upload-ahead.tests.ps1:1288:        if (Test-Path (Join-Path $clone '.git')) {
tests/git-sync-upload-ahead.tests.ps1:1289:            Push-Location $clone
tests/git-sync-upload-ahead.tests.ps1:1290:            try {
tests/git-sync-upload-ahead.tests.ps1:1291:                git config user.email test@example.com
tests/git-sync-upload-ahead.tests.ps1:1292:                git config user.name test
tests/git-sync-upload-ahead.tests.ps1:1293:                git config core.autocrlf false
tests/git-sync-upload-ahead.tests.ps1:1294:                [IO.File]::WriteAllText((Join-Path $clone 'seed.txt'), "seed`nmodified-line`n", [Text.UTF8Encoding]::new($false))
tests/git-sync-upload-ahead.tests.ps1:1295:                git add -A
tests/git-sync-upload-ahead.tests.ps1:1296:                git commit -q -m "local ahead: modify already-tracked seed.txt"
tests/git-sync-upload-ahead.tests.ps1:1297:                $expectedBlob = (& git rev-parse 'HEAD:seed.txt' | Select-Object -Last 1)
tests/git-sync-upload-ahead.tests.ps1:1298:            } finally { Pop-Location }
tests/git-sync-upload-ahead.tests.ps1:1300:            $res = Invoke-GitSyncUploadAhead -ClonePath $clone -RemoteRoot "$testRoot/work" -Branch 'master'
tests/git-sync-upload-ahead.tests.ps1:1301:            Write-Host $res.out
tests/git-sync-upload-ahead.tests.ps1:1302:            Assert-Equal 0 $res.exit_code "modifying a tracked file must upload successfully -- output: $($res.out)"
tests/git-sync-upload-ahead.tests.ps1:1303:            Assert-True ($res.out -notmatch 'no baseline recorded') "output must not contain the baseline-guard refusal -- output: $($res.out)"
tests/git-sync-upload-ahead.tests.ps1:1305:            $remoteBlob = (Invoke-NasSshMod "cd '$testRoot/work' && git rev-parse HEAD:seed.txt" | Select-Object -Last 1)
tests/git-sync-upload-ahead.tests.ps1:1306:            Assert-Equal $expectedBlob $remoteBlob "NAS seed.txt blob must be byte-identical to the local committed blob"
tests/git-sync-upload-ahead.tests.ps1:1308:            Push-Location $clone
tests/git-sync-upload-ahead.tests.ps1:1309:            try {
tests/git-sync-upload-ahead.tests.ps1:1310:                $remoteHeadSha = (Invoke-NasSshMod "cd '$testRoot/work' && git rev-parse HEAD" | Select-Object -Last 1)
tests/git-sync-upload-ahead.tests.ps1:1311:                $localHeadSha  = (& git rev-parse HEAD | Select-Object -Last 1)
tests/git-sync-upload-ahead.tests.ps1:1312:                Assert-Equal $remoteHeadSha $localHeadSha "local clone HEAD must equal the NAS repo's HEAD after local-align"
tests/git-sync-upload-ahead.tests.ps1:1313:            } finally { Pop-Location }
tests/git-sync-upload-ahead.tests.ps1:1314:        }
tests/git-sync-upload-ahead.tests.ps1:1315:    } finally {
tests/git-sync-upload-ahead.tests.ps1:1316:        Invoke-NasSshMod "rm -rf '$testRoot'" | Out-Null
tests/git-sync-upload-ahead.tests.ps1:1317:        $lsCheck = Invoke-NasSshMod "test -e '$testRoot' && echo STILL_EXISTS || echo GONE"
tests/git-sync-upload-ahead.tests.ps1:1318:        Assert-True (($lsCheck -join '') -match 'GONE') "disposable NAS test root must be confirmed removed after cleanup -- actual: $lsCheck"
tests/git-sync-upload-ahead.tests.ps1:1319:        Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
tests/git-sync-upload-ahead.tests.ps1:1320:    }
tests/git-sync-upload-ahead.tests.ps1:1321:}
tests/git-sync-upload-ahead.tests.ps1:1323:# =========================================================================
tests/git-sync-upload-ahead.tests.ps1:1324:if ($Only -eq 'e2e-tempworktree-lag-heal' -or $Only -eq 'all') {
tests/git-sync-upload-ahead.tests.ps1:1325:    Write-Host "--- e2e-tempworktree-lag-heal (live SSH, disposable NAS repo) ---"
tests/git-sync-upload-ahead.tests.ps1:1326:    # The incident this chain exists for: -TempWorktree publishes to upstream only, so the NAS main tree lags it. An untracked file in
tests/git-sync-upload-ahead.tests.ps1:1327:    # the main tree forces the temp-worktree path (the main tree is dirty but not on an uploaded path). After the call the main tree,
tests/git-sync-upload-ahead.tests.ps1:1328:    # the local clone and the result's head_sha must all be the new upstream tip.
tests/git-sync-upload-ahead.tests.ps1:1329:    $RemoteHostName = 'rumi725p.synology.me'
tests/git-sync-upload-ahead.tests.ps1:1330:    $Port    = 23231
tests/git-sync-upload-ahead.tests.ps1:1331:    $SshUser = 'root'
tests/git-sync-upload-ahead.tests.ps1:1332:    $SshKey  = 'C:\Users\Synology\.ssh\id_ed25519'
tests/git-sync-upload-ahead.tests.ps1:1333:    $ts      = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
tests/git-sync-upload-ahead.tests.ps1:1334:    $testRoot = "/tmp/gsua-e2e-lag-$ts"
tests/git-sync-upload-ahead.tests.ps1:1336:    function Invoke-NasSshLag {
tests/git-sync-upload-ahead.tests.ps1:1337:        param([string]$Cmd)
tests/git-sync-upload-ahead.tests.ps1:1338:        $prevEAP = $ErrorActionPreference
tests/git-sync-upload-ahead.tests.ps1:1339:        $ErrorActionPreference = 'Continue'
tests/git-sync-upload-ahead.tests.ps1:1340:        try { $out = & ssh -o LogLevel=ERROR -o StrictHostKeyChecking=accept-new -p $Port -i $SshKey "$SshUser@$RemoteHostName" $Cmd } finally { $ErrorActionPreference = $prevEAP }
tests/git-sync-upload-ahead.tests.ps1:1341:        return $out
tests/git-sync-upload-ahead.tests.ps1:1342:    }
tests/git-sync-upload-ahead.tests.ps1:1344:    $tmp = New-TempDir
tests/git-sync-upload-ahead.tests.ps1:1345:    $clone = Join-Path $tmp 'clone'
tests/git-sync-upload-ahead.tests.ps1:1346:    try {
tests/git-sync-upload-ahead.tests.ps1:1347:        Invoke-NasSshLag "mkdir -p '$testRoot' && cd '$testRoot' && git init -q --bare origin.git && git clone -q '$testRoot/origin.git' work && cd work && git config user.email t@t.co && git config user.name t && printf 'seed\n' > seed.txt && git add -A && git commit -q -m seed && git push -q origin master && printf 'peer wip\n' > peer-wip.txt" | Out-Null
tests/git-sync-upload-ahead.tests.ps1:1348:        Invoke-GitQuiet @('clone', '-q', '-b', 'master', "ssh://$SshUser@${RemoteHostName}:$Port$testRoot/work", $clone)
tests/git-sync-upload-ahead.tests.ps1:1349:        Assert-True (Test-Path (Join-Path $clone '.git')) "local clone of the disposable NAS repo must succeed"
tests/git-sync-upload-ahead.tests.ps1:1350:        if (Test-Path (Join-Path $clone '.git')) {
tests/git-sync-upload-ahead.tests.ps1:1351:            Push-Location $clone
tests/git-sync-upload-ahead.tests.ps1:1352:            try {
tests/git-sync-upload-ahead.tests.ps1:1353:                git config user.email test@example.com
tests/git-sync-upload-ahead.tests.ps1:1354:                git config user.name test
tests/git-sync-upload-ahead.tests.ps1:1355:                git config core.autocrlf false
tests/git-sync-upload-ahead.tests.ps1:1356:                [IO.File]::WriteAllText((Join-Path $clone 'seed.txt'), "seed`nlag-heal`n", [Text.UTF8Encoding]::new($false))
tests/git-sync-upload-ahead.tests.ps1:1357:                git add -A
tests/git-sync-upload-ahead.tests.ps1:1358:                git commit -q -m "local ahead: modify seed.txt"
tests/git-sync-upload-ahead.tests.ps1:1359:            } finally { Pop-Location }
tests/git-sync-upload-ahead.tests.ps1:1361:            $res = Invoke-GitSyncUploadAhead -ClonePath $clone -RemoteRoot "$testRoot/work" -Branch 'master' -TempWorktree
tests/git-sync-upload-ahead.tests.ps1:1362:            Write-Host $res.out
tests/git-sync-upload-ahead.tests.ps1:1363:            Assert-Equal 0 $res.exit_code "live -TempWorktree publish with a lagging main tree must finish by itself -- output: $($res.out)"
tests/git-sync-upload-ahead.tests.ps1:1364:            $upTip = (Invoke-NasSshLag "cd '$testRoot/origin.git' && git rev-parse master" | Select-Object -Last 1)
tests/git-sync-upload-ahead.tests.ps1:1365:            $mainHead = (Invoke-NasSshLag "cd '$testRoot/work' && git rev-parse HEAD" | Select-Object -Last 1)
tests/git-sync-upload-ahead.tests.ps1:1366:            $localHead = (& git -C $clone rev-parse HEAD | Select-Object -Last 1)
tests/git-sync-upload-ahead.tests.ps1:1367:            $json = $null
tests/git-sync-upload-ahead.tests.ps1:1368:            foreach ($l in ($res.out -split "`n")) { if ($l.TrimStart().StartsWith('{')) { try { $json = $l | ConvertFrom-Json } catch { } } }
tests/git-sync-upload-ahead.tests.ps1:1369:            Assert-True ($null -ne $json -and $json.ok -eq $true) "result must be ok:true -- output: $($res.out)"
tests/git-sync-upload-ahead.tests.ps1:1370:            Assert-Equal $upTip $mainHead "the NAS main tree must have been caught up to the upstream tip"
tests/git-sync-upload-ahead.tests.ps1:1371:            Assert-Equal $upTip $localHead "local HEAD must be the upstream tip"
tests/git-sync-upload-ahead.tests.ps1:1372:            if ($json) { Assert-Equal $upTip $json.head_sha "head_sha must be the new upstream tip" }
tests/git-sync-upload-ahead.tests.ps1:1373:            $peerWip = (Invoke-NasSshLag "cd '$testRoot/work' && cat peer-wip.txt" | Select-Object -Last 1)
tests/git-sync-upload-ahead.tests.ps1:1374:            Assert-Equal 'peer wip' $peerWip "the peer's untracked file on the main tree must be left alone"
tests/git-sync-upload-ahead.tests.ps1:1375:        }
tests/git-sync-upload-ahead.tests.ps1:1376:    } finally {
tests/git-sync-upload-ahead.tests.ps1:1377:        Invoke-NasSshLag "rm -rf '$testRoot'" | Out-Null
tests/git-sync-upload-ahead.tests.ps1:1378:        $lsCheck = Invoke-NasSshLag "test -e '$testRoot' && echo STILL_EXISTS || echo GONE"
tests/git-sync-upload-ahead.tests.ps1:1379:        Assert-True (($lsCheck -join '') -match 'GONE') "disposable NAS test root must be confirmed removed after cleanup -- actual: $lsCheck"
tests/git-sync-upload-ahead.tests.ps1:1380:        Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
tests/git-sync-upload-ahead.tests.ps1:1381:    }
tests/git-sync-upload-ahead.tests.ps1:1382:}
tests/git-sync-upload-ahead.tests.ps1:1384:# =========================================================================
tests/git-sync-upload-ahead.tests.ps1:1385:if ($script:failures.Count -gt 0) {
tests/git-sync-upload-ahead.tests.ps1:1386:    Write-Host ("[FAIL] " + $script:failures.Count + " issue(s) (`$Only=$Only):")
tests/git-sync-upload-ahead.tests.ps1:1387:    foreach ($f in $script:failures) { Write-Host ("  - " + $f) }
tests/git-sync-upload-ahead.tests.ps1:1388:    exit 1
tests/git-sync-upload-ahead.tests.ps1:1389:}
tests/git-sync-upload-ahead.tests.ps1:1391:Write-Host "[PASS] git-sync-upload-ahead (`$Only=$Only)"
tests/git-sync-upload-ahead.tests.ps1:1392:exit 0
tests/self/executions-audit.ps1:1:#requires -Version 5.1
tests/self/executions-audit.ps1:2:# executions-audit action (README bullet on executions-audit): lists, from the COMPLETE records of
tests/self/executions-audit.ps1:3:# _audit.log, the executions artifact directories that are cleanup candidates; with -Archive each
tests/self/executions-audit.ps1:4:# candidate goes through the existing archive-move flow only. Cases: describe/dispatch, list,
tests/self/executions-audit.ps1:5:# fail-closed, archive, no-overwrite, no direct delete in the action source, docs.
tests/self/executions-audit.ps1:6:# Portable: resolves paths via $PSScriptRoot, builds throwaway fixtures under $env:TEMP.
tests/self/executions-audit.ps1:7:$ErrorActionPreference = 'Stop'
tests/self/executions-audit.ps1:9:$skillRoot = Join-Path $PSScriptRoot '..\..'
tests/self/executions-audit.ps1:10:$scriptPath = Join-Path $skillRoot 'script\synology-agent-script.ps1'
tests/self/executions-audit.ps1:11:$failures = @()
tests/self/executions-audit.ps1:13:function Run-Sas {
tests/self/executions-audit.ps1:14:    param([string[]]$ArgList)
tests/self/executions-audit.ps1:15:    $prev = $ErrorActionPreference
tests/self/executions-audit.ps1:16:    $ErrorActionPreference = 'Continue'
tests/self/executions-audit.ps1:17:    $o = & powershell -NoProfile -ExecutionPolicy Bypass -File $scriptPath @ArgList 2>&1 | Out-String
tests/self/executions-audit.ps1:18:    $code = $LASTEXITCODE
tests/self/executions-audit.ps1:19:    $ErrorActionPreference = $prev
tests/self/executions-audit.ps1:20:    return [pscustomobject]@{ Out = $o; Code = $code }
tests/self/executions-audit.ps1:21:}
tests/self/executions-audit.ps1:23:function New-Fixture {
tests/self/executions-audit.ps1:24:    param([string]$Root)
tests/self/executions-audit.ps1:25:    $ex = Join-Path $Root 'executions'
tests/self/executions-audit.ps1:26:    New-Item -ItemType Directory -Path $ex -Force | Out-Null
tests/self/executions-audit.ps1:27:    $log = @(
tests/self/executions-audit.ps1:28:        "2026-01-01T00:00:00Z`texec-A`tCOMPLETE`titems=1",
tests/self/executions-audit.ps1:29:        "2026-01-02T00:00:00Z`texec-B`tCOMPLETE`titems=1",
tests/self/executions-audit.ps1:30:        "2026-01-03T00:00:00Z`texec-C`tREDESIGNING`titems=1",
tests/self/executions-audit.ps1:31:        "this line is malformed"
tests/self/executions-audit.ps1:32:    )
tests/self/executions-audit.ps1:33:    [System.IO.File]::WriteAllLines((Join-Path $ex '_audit.log'), $log)
tests/self/executions-audit.ps1:34:    foreach ($d in @('exec-A', 'cov-artifacts\exec-A', 'artifacts\exec-B', 'exec-C', 'other')) {
tests/self/executions-audit.ps1:35:        $p = Join-Path $ex $d
tests/self/executions-audit.ps1:36:        New-Item -ItemType Directory -Path $p -Force | Out-Null
tests/self/executions-audit.ps1:37:        Set-Content -LiteralPath (Join-Path $p 'f.txt') -Value "data-$d"
tests/self/executions-audit.ps1:38:    }
tests/self/executions-audit.ps1:39:    Set-Content -LiteralPath (Join-Path $ex 'exec-B') -Value 'a file named like a COMPLETE id'
tests/self/executions-audit.ps1:40:    return $ex
tests/self/executions-audit.ps1:41:}
tests/self/executions-audit.ps1:43:$suffix = [guid]::NewGuid().ToString('N')
tests/self/executions-audit.ps1:44:$base = Join-Path $env:TEMP "executions-audit-test-$suffix"
tests/self/executions-audit.ps1:45:New-Item -ItemType Directory -Path $base -Force | Out-Null
tests/self/executions-audit.ps1:46:$work = Join-Path $env:TEMP "executions-audit-cwd-$suffix"
tests/self/executions-audit.ps1:47:New-Item -ItemType Directory -Path $work -Force | Out-Null
tests/self/executions-audit.ps1:49:try {
tests/self/executions-audit.ps1:50:    # --- case 1: describe + dispatch ---
tests/self/executions-audit.ps1:51:    $d = Run-Sas @('-Action', 'describe')
tests/self/executions-audit.ps1:52:    try { $m = $d.Out | ConvertFrom-Json } catch { $m = $null }
tests/self/executions-audit.ps1:53:    if (-not $m) { $failures += "describe output is not JSON: $($d.Out)" }
tests/self/executions-audit.ps1:54:    else {
tests/self/executions-audit.ps1:55:        if (@($m.actions) -notcontains 'executions-audit') { $failures += 'describe actions[] lacks executions-audit' }
tests/self/executions-audit.ps1:56:        if ($m.version -notmatch '^v1\.1[01]\.\d+$') { $failures += "describe version is not v1.10.x/v1.11.x (got $($m.version))" }
tests/self/executions-audit.ps1:57:    }
tests/self/executions-audit.ps1:58:    $src = Get-Content -Raw -LiteralPath $scriptPath
tests/self/executions-audit.ps1:59:    if ($src -notmatch "(?m)^\s*'executions-audit'\s*\{") { $failures += 'switch has no dispatch entry for executions-audit' }
tests/self/executions-audit.ps1:61:    # --- case 2: list ---
tests/self/executions-audit.ps1:62:    $ex = New-Fixture -Root (Join-Path $base 'list')
tests/self/executions-audit.ps1:63:    $r = Run-Sas @('-Action', 'executions-audit', '-ExecutionsDir', $ex)
tests/self/executions-audit.ps1:64:    $cand = @($r.Out -split "`r?`n" | Where-Object { $_ -match '^CANDIDATE ' })
tests/self/executions-audit.ps1:65:    if ($r.Code -ne 0) { $failures += "list: exit code $($r.Code): $($r.Out)" }
tests/self/executions-audit.ps1:66:    if ($cand.Count -ne 3) { $failures += "list: expected 3 CANDIDATE lines, got $($cand.Count): $($r.Out)" }
tests/self/executions-audit.ps1:67:    foreach ($want in @((Join-Path $ex 'exec-A'), (Join-Path $ex 'cov-artifacts\exec-A'), (Join-Path $ex 'artifacts\exec-B'))) {
tests/self/executions-audit.ps1:68:        if (@($cand | Where-Object { $_ -eq "CANDIDATE $want" }).Count -ne 1) { $failures += "list: missing CANDIDATE $want" }
tests/self/executions-audit.ps1:69:    }
tests/self/executions-audit.ps1:70:    if ($r.Out -match 'exec-C' -or $r.Out -match 'other') { $failures += 'list: a non-COMPLETE or unrelated entry was listed' }
tests/self/executions-audit.ps1:71:    if ($r.Out -notmatch '(?m)^EXECUTIONS-AUDIT complete=2 candidates=3\s*$') { $failures += "list: summary line wrong: $($r.Out)" }
tests/self/executions-audit.ps1:72:    foreach ($keep in @('exec-A', 'cov-artifacts\exec-A', 'artifacts\exec-B', 'exec-C', 'other', 'exec-B')) {
tests/self/executions-audit.ps1:73:        if (-not (Test-Path -LiteralPath (Join-Path $ex $keep))) { $failures += "list: fixture path removed: $keep" }
tests/self/executions-audit.ps1:74:    }
tests/self/executions-audit.ps1:76:    # --- case 3: fail-closed ---
tests/self/executions-audit.ps1:77:    $missingDir = Join-Path $base 'no-such-dir'
tests/self/executions-audit.ps1:78:    $r = Run-Sas @('-Action', 'executions-audit', '-ExecutionsDir', $missingDir)
tests/self/executions-audit.ps1:79:    if ($r.Code -eq 0) { $failures += 'fail-closed: missing dir exited 0' }
tests/self/executions-audit.ps1:80:    if (($r.Out -replace '\s','') -notlike "*$($missingDir -replace '\s','')*") { $failures += 'fail-closed: error does not name the missing dir' }
tests/self/executions-audit.ps1:81:    if ($r.Out -match 'CANDIDATE ') { $failures += 'fail-closed: CANDIDATE printed for a missing dir' }
tests/self/executions-audit.ps1:82:    $noLog = Join-Path $base 'nolog'
tests/self/executions-audit.ps1:83:    New-Item -ItemType Directory -Path (Join-Path $noLog 'exec-A') -Force | Out-Null
tests/self/executions-audit.ps1:84:    $r = Run-Sas @('-Action', 'executions-audit', '-ExecutionsDir', $noLog)
tests/self/executions-audit.ps1:85:    if ($r.Code -eq 0) { $failures += 'fail-closed: missing _audit.log exited 0' }
tests/self/executions-audit.ps1:86:    if (($r.Out -replace '\s','') -notlike "*$($noLog -replace '\s','')*") { $failures += 'fail-closed: error does not name the dir lacking _audit.log' }
tests/self/executions-audit.ps1:87:    if ($r.Out -match 'CANDIDATE ') { $failures += 'fail-closed: CANDIDATE printed without _audit.log' }
tests/self/executions-audit.ps1:89:    # --- case 4: archive ---
tests/self/executions-audit.ps1:90:    $ex = New-Fixture -Root (Join-Path $base 'arch')
tests/self/executions-audit.ps1:91:    $dest = Join-Path $base 'arch-dest'
tests/self/executions-audit.ps1:92:    New-Item -ItemType Directory -Path $dest -Force | Out-Null
tests/self/executions-audit.ps1:93:    Push-Location -LiteralPath $work
tests/self/executions-audit.ps1:94:    try { $r = Run-Sas @('-Action', 'executions-audit', '-ExecutionsDir', $ex, '-Archive', '-DestShare', $dest) } finally { Pop-Location }
tests/self/executions-audit.ps1:95:    if ($r.Code -ne 0) { $failures += "archive: exit code $($r.Code): $($r.Out)" }
tests/self/executions-audit.ps1:96:    $exName = Split-Path $ex -Leaf
tests/self/executions-audit.ps1:97:    foreach ($z in @("$exName\exec-A.zip", 'cov-artifacts\exec-A.zip', 'artifacts\exec-B.zip')) {
tests/self/executions-audit.ps1:98:        if (-not (Test-Path -LiteralPath (Join-Path $dest $z))) { $failures += "archive: missing zip $z" }
tests/self/executions-audit.ps1:99:    }
tests/self/executions-audit.ps1:100:    foreach ($gone in @('exec-A', 'cov-artifacts\exec-A', 'artifacts\exec-B')) {
tests/self/executions-audit.ps1:101:        if (Test-Path -LiteralPath (Join-Path $ex $gone)) { $failures += "archive: candidate still present: $gone" }
tests/self/executions-audit.ps1:102:    }
tests/self/executions-audit.ps1:103:    foreach ($keep in @('exec-C', 'other', 'exec-B')) {
tests/self/executions-audit.ps1:104:        if (-not (Test-Path -LiteralPath (Join-Path $ex $keep))) { $failures += "archive: non-candidate removed: $keep" }
tests/self/executions-audit.ps1:105:    }
tests/self/executions-audit.ps1:106:    if ($r.Out -notmatch 'archived=3') { $failures += "archive: summary lacks archived=3: $($r.Out)" }
tests/self/executions-audit.ps1:108:    # --- case 5: no overwrite ---
tests/self/executions-audit.ps1:109:    $ex = New-Fixture -Root (Join-Path $base 'skip')
tests/self/executions-audit.ps1:110:    $dest = Join-Path $base 'skip-dest'
tests/self/executions-audit.ps1:111:    $exName = Split-Path $ex -Leaf
tests/self/executions-audit.ps1:112:    New-Item -ItemType Directory -Path (Join-Path $dest 'cov-artifacts') -Force | Out-Null
tests/self/executions-audit.ps1:113:    $pre = Join-Path $dest 'cov-artifacts\exec-A.zip'
tests/self/executions-audit.ps1:114:    [System.IO.File]::WriteAllBytes($pre, [byte[]](1, 2, 3, 4, 5))
tests/self/executions-audit.ps1:115:    $preHash = (Get-FileHash -LiteralPath $pre -Algorithm SHA256).Hash
tests/self/executions-audit.ps1:116:    Push-Location -LiteralPath $work
tests/self/executions-audit.ps1:117:    try { $r = Run-Sas @('-Action', 'executions-audit', '-ExecutionsDir', $ex, '-Archive', '-DestShare', $dest) } finally { Pop-Location }
tests/self/executions-audit.ps1:118:    if ($r.Code -ne 0) { $failures += "skip: exit code $($r.Code): $($r.Out)" }
tests/self/executions-audit.ps1:119:    if ($r.Out -notmatch ('(?m)^SKIP-EXISTS ' + [regex]::Escape((Join-Path $ex 'cov-artifacts\exec-A')))) { $failures += "skip: no SKIP-EXISTS line: $($r.Out)" }
tests/self/executions-audit.ps1:120:    if (-not (Test-Path -LiteralPath (Join-Path $ex 'cov-artifacts\exec-A'))) { $failures += 'skip: skipped candidate directory was removed' }
tests/self/executions-audit.ps1:121:    if ((Get-FileHash -LiteralPath $pre -Algorithm SHA256).Hash -ne $preHash) { $failures += 'skip: existing zip was overwritten' }
tests/self/executions-audit.ps1:122:    if (-not (Test-Path -LiteralPath (Join-Path $dest "$exName\exec-A.zip"))) { $failures += 'skip: other candidate was not archived' }
tests/self/executions-audit.ps1:123:    if ($r.Out -notmatch 'skipped=1') { $failures += "skip: summary lacks skipped=1: $($r.Out)" }
tests/self/executions-audit.ps1:125:    # --- case 6: no direct delete in the action source ---
tests/self/executions-audit.ps1:126:    $lines = @(Get-Content -LiteralPath $scriptPath)
tests/self/executions-audit.ps1:127:    $b = -1; $e = -1
tests/self/executions-audit.ps1:128:    for ($i = 0; $i -lt $lines.Count; $i++) {
tests/self/executions-audit.ps1:129:        if ($lines[$i] -match '^\s*# executions-audit begin\s*$') { $b = $i }
tests/self/executions-audit.ps1:130:        if ($lines[$i] -match '^\s*# executions-audit end\s*$') { $e = $i }
tests/self/executions-audit.ps1:131:    }
tests/self/executions-audit.ps1:132:    if ($b -lt 0 -or $e -le $b) { $failures += 'source: executions-audit begin/end markers missing or out of order' }
tests/self/executions-audit.ps1:133:    else {
tests/self/executions-audit.ps1:134:        $blk = ($lines[($b + 1)..($e - 1)]) -join "`n"
tests/self/executions-audit.ps1:135:        foreach ($bad in @('Remove-Item', 'Remove-Variable', 'rmdir', 'Delete(')) {
tests/self/executions-audit.ps1:136:            if ($blk.Contains($bad)) { $failures += "source: block contains $bad" }
tests/self/executions-audit.ps1:137:        }
tests/self/executions-audit.ps1:138:        if (-not $blk.Contains('Do-ArchiveMove')) { $failures += 'source: block does not call Do-ArchiveMove' }
tests/self/executions-audit.ps1:139:    }
tests/self/executions-audit.ps1:141:    # --- case 7: docs ---
tests/self/executions-audit.ps1:142:    $skill = Get-Content -Raw -LiteralPath (Join-Path $skillRoot 'SKILL.md')
tests/self/executions-audit.ps1:143:    $readme = Get-Content -Raw -LiteralPath (Join-Path $skillRoot 'README.md')
tests/self/executions-audit.ps1:144:    if ($skill -notmatch '(?m)^version:\s*v1\.1[01]\.\d+\s*$') { $failures += 'docs: SKILL.md version is not v1.10.x/v1.11.x' }
tests/self/executions-audit.ps1:145:    if ($skill -notmatch '(?m)^#+\s.*executions-audit') { $failures += 'docs: SKILL.md has no executions-audit section' }
tests/self/executions-audit.ps1:146:    foreach ($kw in @('-ExecutionsDir', '-Archive', 'archive-move', 'SKIP-EXISTS', 'COMPLETE', 'execution_id')) {
tests/self/executions-audit.ps1:147:        if (-not $skill.Contains($kw)) { $failures += "docs: SKILL.md executions-audit text lacks $kw" }
tests/self/executions-audit.ps1:148:    }
tests/self/executions-audit.ps1:149:    if ($readme -notmatch 'executions-audit') { $failures += 'docs: README.md has no executions-audit bullet' }
tests/self/executions-audit.ps1:150:} finally {
tests/self/executions-audit.ps1:151:    Set-Location -LiteralPath $env:TEMP
tests/self/executions-audit.ps1:152:    Remove-Item -LiteralPath $base -Recurse -Force -ErrorAction SilentlyContinue
tests/self/executions-audit.ps1:153:    Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue
tests/self/executions-audit.ps1:154:}
tests/self/executions-audit.ps1:156:if ($failures.Count -gt 0) {
tests/self/executions-audit.ps1:157:    Write-Host ("[FAIL] " + $failures.Count + " issue(s):")
tests/self/executions-audit.ps1:158:    foreach ($f in $failures) { Write-Host ("  - " + $f) }
tests/self/executions-audit.ps1:159:    exit 1
tests/self/executions-audit.ps1:160:}
tests/self/executions-audit.ps1:161:Write-Host "[PASS] executions-audit"
tests/self/executions-audit.ps1:162:exit 0
tests/self/upload-ahead-binary-safe.ps1:1:#requires -Version 5.1
tests/self/upload-ahead-binary-safe.ps1:2:# v1.7.1: git-sync-upload-ahead used to decode every committed blob as UTF-8, turn CRLF/CR into LF and append a trailing LF, which
tests/self/upload-ahead-binary-safe.ps1:3:# corrupted PNG and exe files (0x89 became EF BF BD, 0x0D bytes vanished). A blob that holds a NUL byte or is not valid UTF-8 must
tests/self/upload-ahead-binary-safe.ps1:4:# now be uploaded byte for byte; text keeps the old LF normalization. This offline check reads the local working tree only:
tests/self/upload-ahead-binary-safe.ps1:5:# version strings in the wrapper and SKILL.md, the SKILL.md wording, and the binary branch inside Do-GitSyncUploadAhead.
tests/self/upload-ahead-binary-safe.ps1:6:# The behaviour itself is covered by tests/git-sync-upload-ahead.tests.ps1 -Only binary-png-roundtrip-exact / binary-exe-roundtrip-exact.
tests/self/upload-ahead-binary-safe.ps1:7:$ErrorActionPreference = 'Stop'
tests/self/upload-ahead-binary-safe.ps1:8:$assetRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
tests/self/upload-ahead-binary-safe.ps1:9:$src = Join-Path $assetRoot 'script\synology-agent-script.ps1'
tests/self/upload-ahead-binary-safe.ps1:10:$skill = Join-Path $assetRoot 'SKILL.md'
tests/self/upload-ahead-binary-safe.ps1:11:$fail = @()
tests/self/upload-ahead-binary-safe.ps1:12:foreach ($p in @($src, $skill)) { if (-not (Test-Path -LiteralPath $p)) { Write-Host "FAIL: missing $p"; exit 1 } }
tests/self/upload-ahead-binary-safe.ps1:13:$srcText = [IO.File]::ReadAllText($src)
tests/self/upload-ahead-binary-safe.ps1:14:$skillText = [IO.File]::ReadAllText($skill)
tests/self/upload-ahead-binary-safe.ps1:16:if ($srcText -notmatch '(?m)^# synology-agent-script\.ps1\s+v1\.(7\.1|[89]\.\d+|1[01]\.\d+)\b') { $fail += 'wrapper header is not v1.7.1 or later' }
tests/self/upload-ahead-binary-safe.ps1:17:if ($srcText -notmatch "version = 'v1\.(7\.1|[89]\.\d+|1[01]\.\d+)'") { $fail += "describe does not report version v1.7.1 or later" }
tests/self/upload-ahead-binary-safe.ps1:18:if ($skillText -notmatch '(?m)^version: v1\.(7\.1|[89]\.\d+|1[01]\.\d+)\s*$') { $fail += 'SKILL.md frontmatter version is not v1.7.1 or later' }
tests/self/upload-ahead-binary-safe.ps1:19:if ($skillText -notmatch '(?s)binary.{0,200}(byte for byte|unchanged)') { $fail += 'SKILL.md does not say binary blobs are uploaded unchanged' }
tests/self/upload-ahead-binary-safe.ps1:21:$tokens = $null; $errs = $null
tests/self/upload-ahead-binary-safe.ps1:22:$ast = [System.Management.Automation.Language.Parser]::ParseFile($src, [ref]$tokens, [ref]$errs)
tests/self/upload-ahead-binary-safe.ps1:23:if ($errs -and $errs.Count) { $fail += "parse errors: $($errs[0].Message)" }
tests/self/upload-ahead-binary-safe.ps1:24:else {
tests/self/upload-ahead-binary-safe.ps1:25:    $up = $ast.Find({ param($n) $n -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $n.Name -eq 'Do-GitSyncUploadAhead' }, $true)
tests/self/upload-ahead-binary-safe.ps1:26:    if (-not $up) { $fail += 'Do-GitSyncUploadAhead not found' }
tests/self/upload-ahead-binary-safe.ps1:27:    else {
tests/self/upload-ahead-binary-safe.ps1:28:        $body = $up.Body.Extent.Text
tests/self/upload-ahead-binary-safe.ps1:29:        if ($body -notmatch 'UTF8Encoding\]::new\(\$false,\s*\$true\)') { $fail += 'upload loop does not use a strict (throwing) UTF-8 decoder' }
tests/self/upload-ahead-binary-safe.ps1:30:        if ($body -notmatch '\[byte\]0') { $fail += 'upload loop does not look for a NUL byte' }
tests/self/upload-ahead-binary-safe.ps1:31:        if ($body -notmatch 'WriteAllBytes\(\$localTempPath') { $fail += 'upload loop never writes the blob bytes unchanged' }
tests/self/upload-ahead-binary-safe.ps1:32:    }
tests/self/upload-ahead-binary-safe.ps1:33:}
tests/self/upload-ahead-binary-safe.ps1:34:if ($fail.Count) { foreach ($f in $fail) { Write-Host "FAIL: $f" }; Write-Host "FAILED: $($fail.Count)"; exit 1 }
tests/self/upload-ahead-binary-safe.ps1:35:Write-Host 'PASS'
tests/self/upload-ahead-binary-safe.ps1:36:exit 0
tests/self/wrapper-failure-record-docs.ps1:1:#requires -Version 5.1
tests/self/wrapper-failure-record-docs.ps1:2:# synology-agent-script v1.10.0: SKILL.md and README.md say that git-sync-upload-ahead failures (and manual handling after a wrapper
tests/self/wrapper-failure-record-docs.ps1:3:# failure) are recorded with record-note -Result FAIL:<CODE>, a failed attempt never only NOTE; the describe version and the
tests/self/wrapper-failure-record-docs.ps1:4:# SKILL.md frontmatter version are v1.10.0.
tests/self/wrapper-failure-record-docs.ps1:5:$ErrorActionPreference = 'Stop'
tests/self/wrapper-failure-record-docs.ps1:6:$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
tests/self/wrapper-failure-record-docs.ps1:7:$bad = 0
tests/self/wrapper-failure-record-docs.ps1:8:$skill = [IO.File]::ReadAllText((Join-Path $root 'SKILL.md'), [Text.Encoding]::UTF8)
tests/self/wrapper-failure-record-docs.ps1:9:$readme = [IO.File]::ReadAllText((Join-Path $root 'README.md'), [Text.Encoding]::UTF8)
tests/self/wrapper-failure-record-docs.ps1:10:$script = [IO.File]::ReadAllText((Join-Path $root 'script\synology-agent-script.ps1'), [Text.Encoding]::UTF8)
tests/self/wrapper-failure-record-docs.ps1:11:foreach ($pair in @(@('SKILL.md', $skill), @('README.md', $readme))) {
tests/self/wrapper-failure-record-docs.ps1:12:    foreach ($needle in @('record-note', '-Result', 'FAIL:')) {
tests/self/wrapper-failure-record-docs.ps1:13:        if (-not $pair[1].Contains($needle)) { Write-Output "FAIL: $($pair[0]) lacks '$needle'"; $bad++ }
tests/self/wrapper-failure-record-docs.ps1:14:    }
tests/self/wrapper-failure-record-docs.ps1:15:}
tests/self/wrapper-failure-record-docs.ps1:16:if ($skill -notmatch 'Manual handling after a wrapper failure[\s\S]{0,400}record-note[\s\S]{0,300}never only\s+`NOTE`') { Write-Output 'FAIL: SKILL.md lacks the manual-handling rule (failed attempt never only NOTE)'; $bad++ }
tests/self/wrapper-failure-record-docs.ps1:17:if ($skill -notmatch '(?m)^version: v1\.1[01]\.\d+\s*$') { Write-Output 'FAIL: SKILL.md frontmatter version is not v1.10.0 or v1.11.0'; $bad++ }
tests/self/wrapper-failure-record-docs.ps1:18:if ($script -notmatch "version = 'v1\.1[01]\.\d+'") { Write-Output 'FAIL: describe version is not v1.10.0 or v1.11.0'; $bad++ }
tests/self/wrapper-failure-record-docs.ps1:19:if ($bad) { exit 1 }
tests/self/wrapper-failure-record-docs.ps1:20:Write-Output 'OK wrapper failure recording documented, versions v1.10.0 or later'
tests/self/wrapper-failure-record-docs.ps1:21:exit 0
```
exit=0

Label: check-references
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-framework/skills/project-run/script/check-references.ps1 -RepoRoot C:/Users/User/.claude/agent-space-rumi -Paths skill/synology-agent-script/script/synology-agent-script.ps1,skill/synology-agent-script/SKILL.md,skill/synology-agent-script/README.md
```text
README.md: Already a pro? Just edit this README.md and make it your own. Want to make it easy? [Use the template at the bottom](#editing-this-readme)!
commands/auto-project-run.md: 3. 專案所維護的 asset 的 `README.md`／`SKILL.md`（以及其 command 檔）。
commands/auto-project-run.md: - 由沒參與本輪改動、唯讀的 fresh subagent 回答，只給位置（simply-check 的 `SKILL.md`、targets、sources），不給說明；一個 subagent 可一次答多個 item，每個 item 一行答案。主 session 不自己回答，答案行原樣帶到 review-8。
commands/auto-project-run.md: 跑 `python3 skill/auto-project-run/script/list_runnable.py <專案根目錄> [--base <資料夾>]`，它依共用「item 內的交接段」的定義逐項判定（輸出格式見 `skill/auto-project-run/SKILL.md`）。處理過的 item 會因封存或新增 `- [ ]` 待裁決而不再列入。`RUNNABLE-COUNT 0` 就跳到 run-8。輸出最後一行 `NEXT:` 直接寫出下一步：有可跑的 item 時是排在最前面的 `RUNNABLE` 路徑，沒有時是 `run-8`；照這一行接著做就是下一步（2026-10-30 使用者裁示「先改機制／提案 1 照你說的方式修改」，原文見 `skill/auto-project-run/USER-PROMPT.md`）。
commands/auto-project-run.md: 1. `STATE.md`／`README.md` 明示的核心參照文件（例如 `AGENT-ENVIRONMENT-ARCHITECTURE.md`）。
commands/auto-project-run.md: 3. 專案所維護的 asset 的 `README.md`／`SKILL.md`（以及其 command 檔）。
commands/auto-project-run.md: 對每個仍待辦的項目，檢查它要修改的範圍（會動到的檔案、資產、環境）是不是本專案的負責範圍。負責範圍以 review-0 的核心文件為準（例如 `STATE.md` 的「範疇」段、`README.md`、`TARGET.md`）。
commands/auto-project-run.md: - **不在範圍內，且能確定負責的專案**（依據本專案核心文件、或對方專案 `STATE.md` 的「範疇」段／`README.md`；分列、切 task、本地佇列的機制 item 屬 token-saving，見 review-3）：移到該專案。
commands/close-check-rumi.md: 1. 執行 `skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath <本專案目錄> -FixOrphan`。腳本以檔名為鍵，對每個 ORPHANED 檔案補一列索引（冪等，重複執行不會重複列），並輸出 `FIXED: <path>`；排除 `README.md` 與 `_` 開頭檔案。
commands/memory-consolidate.md: | SKILL | 描述「做某件事該怎麼做／要避開什麼」，且有對應的現有 SKILL（掃 `~/.claude/skills/*/SKILL.md` 與 agent-space-rumi、agent-framework 的 `skill/`） | 併入該 SKILL 的 SKILL.md；慣例見 `asset-set` SKILL（規則放 SKILL.md、累積的踩雷放 wiki） |
project/space-install/README.md:   `agent-workspace-maintain` 專案負責，見該專案 `README.md`）
skill/auto-project-run/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/auto-project-run/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/close-check-rumi-scan/README.md: - 每個 item 剛好一列，格式為 `RESULT<TAB>檔名<TAB>說明`，依檔名排序；`README.md`、底線開頭的檔、非 `.md` 檔不算 item。
skill/close-check-rumi-scan/SKILL.md: 1. Read `README.md` to confirm what "done" looks like.
skill/close-check-rumi-scan/SKILL.md: - Reads every `*.md` in `<items-dir>` except `README.md` and names starting with `_`.
skill/close-check-rumi-scan/SKILL.md: - An item is enforced when its name is `close-check-rumi-item-<YYYYMMDD-HHMMSS>-<4hex>-<slug>.md` with a timestamp at or after the cutoff (default `20261021-000000`, `--from` overrides it). Every other `*.md` (legacy numbering, older timestamps, `README.md`, names starting with `_`) is skipped and only counted. `--only` limits the candidates to the named files.
skill/close-check-rumi-scan/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/close-check-rumi-scan/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/git-fix/SKILL.md: Read `README.md` first to confirm the goal: four repos, three layers, fully synced. Deploy-layer method details belong to agent-framework's `framework-lifecycle` skill (`## Install flow`); this file records the order and the judgment calls.
skill/git-fix/SKILL.md: 1. Read `README.md`.
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
skill/permission-lifecycle/README.md: - 完整 hook 邏輯、I/O 契約、CLI 參數判準、目錄結構、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
skill/permission-lifecycle/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for this session.
skill/permission-lifecycle/SKILL.md: 1. Read `README.md` -- confirm the goal bullets are satisfied.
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
skill/permission-lifecycle/archive/v1.7.0/README.md: > v1.6.0 起原「Script Gateway」子系統（把重複操作包成 script）遷出至 [[asset-governance]] create-flow——那才是資產化的自然發生地。SKILL.md §A 保留為 pointer。
skill/permission-lifecycle/archive/v1.7.0/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.7.0/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/synology-agent-script/README.md: - skills-delete performs the asset-set-mandated archive flow (remote tar.gz to 08-archive/skill/, original path removed, committed, pushed) through synology-git-backend.ps1's `write` (archive upload, independent call) + `remove-commit` (original path removal and commit+push, atomic within a single remote-lock hold) actions -- see SKILL.md "skills-delete implementation note" for why write stays a separate call and what the prior three-step (write/remove/publish) design's failure gap was
skill/synology-agent-script/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-agent-script.ps1` and its actions below; this SKILL.md is the entry map, not the runtime.
skill/synology-agent-script/SKILL.md: All actions are invoked via `synology-agent-script.ps1 -Action <name>`.
skill/synology-agent-script/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for the current session.
skill/synology-agent-script/SKILL.md: 2. If the current task conflicts with `README.md` bullets, stop and clarify with the user before proceeding.
skill/synology-agent-script/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/synology-agent-script/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/README.md: - `synology-git-backend.ps1` 提供 42 個契約動作（status / read / write / list / remove / move / publish / describe / rev-parse / diff-paths / find / grep / log / archive-plan / revert-and-sync / push-files / verify-published / delete-branch / write-commit / remove-commit / nas-rev-sync / nas-commit-native / sync-upload-ahead / rebase-continue / merge-ff / fetch-upstream-ref / realign-main-tree / reclaim-uploads / branch-heads / push-branch / snapshot-backup / archive-branch / bundle-branch / retire-branch / queue-hold / queue-release / sync-local-clone / record-note / stash-list / stash-show / stash-drop），寫入類動作全部帶 baseline-guard（`remove`/`remove-commit`/`nas-commit-native` 除外——刪除操作、以及直接 commit 既有 dirty 內容的操作，沒有單一「新內容」blob 可比對雜湊，語意由 SKILL.md 定義）
skill/synology-git-backend/README.md: - Header 版本、`describe` 輸出的 `version`、SKILL.md frontmatter `version` 三處必須一致；三者目前已一併收斂到 v2.37.0（v2.37.0：新增 `init-identity-config`，本機建立 backend 自己的身分設定檔，已存在不覆蓋；）v2.36.0（v2.36.0：`record-note` 新增 `-Result FAIL:<CODE>`，失敗寫成 `FAIL:<CODE>` 列、不給時仍是 NOTE，其他值一律 ARGUMENT_INVALID 不寫列，表不可用時進 backlog 結果不變；）v2.35.0（v2.35.0：新增唯讀 `stash-list`／`stash-show` 與受保護的 `stash-drop`；`stash-show` 逐檔比對 stash（含 `stash^3` 未追蹤檔）與 NAS 工作樹、上游 tip，新內容相同或刪除型已不存在就算已存在，輸出每檔 `present` 與整份 `all_present`；`stash-drop -Ref <完整 sha>` 重新比對，只有 `all_present` 為 true 才丟，其餘 BLOCKED 不動 stash；）v2.34.0（v2.34.0：新增 `sync-local-clone`（realign → 驗證發布 sha 在 origin/master → 建 backup branch → 才 reset 本機 clone，任一步失敗不動 clone 並寫「git 排隊」表）與 `record-note`（`-Summary`／`-Detail` 寫一列 NOTE，密碼類字串先遮掉），測試 `tests/sync-local-clone-record-note.tests.ps1`；v2.33.0：git 排隊分頁加 I..M 欄，見下方 v2.33.0 條；v2.32.0：新增 git 排隊試算表（`git-queue-sheet.ps1`，見下一條）與 `queue-hold`／`queue-release` 兩個動作，測試 `tests/git-queue-sheet.tests.ps1`、`tests/self/git-queue-sheet-v2320.ps1`；v2.31.0：新增 `bundle-branch`（把 NAS 分支存成可還原驗證過的 git bundle 到 `/home/jenkins/git-bundles/<repo>/`）與 `retire-branch`（不 force、tip 必須吻合，在上游與 NAS 一起刪分支）；測試 `tests/bundle-retire.tests.ps1`；v2.30.0：新增 `snapshot-backup`（把 NAS 工作樹未 commit 的內容以暫存 index 備份成 `backup/pre-sync-<ts>` 分支並推上游驗證，`-Align` 另存 tar 後把工作樹清乾淨）與 `archive-branch`（不會 merge 的分支在 NAS 與上游改名為 `archive/<b>`，驗證後才刪舊名，內容不丟）；git-fix 不再需要原生 ssh；測試 `tests/snapshot-archive.tests.ps1`；v2.29.0：新增唯讀 `branch-heads`（列出 NAS 工作樹與上游的 `refs/heads`）與 `push-branch`（不 force，把指定分支在 NAS 與上游補成同一個 SHA，分歧、缺漏、被 secret scanner 擋都失敗且不動兩邊）；測試 `tests/branch-sync.tests.ps1`；v2.28.0：新增 `reclaim-uploads`——`push-files` 留在 NAS 主樹的自己的殘留，僅在工作副本與呼叫端本機檔逐位元相同時才還原／移除，任何一條無法證明是自己的就整批 BLOCKED 不動；測試 `tests/self/reclaim-uploads-behavior.ps1`、`tests/reclaim-uploads.tests.ps1`；v2.27.0：新增 `realign-main-tree`——分歧的 NAS 主工作樹，逐 commit 逐檔證明本地獨有 commit 的內容上游已有同一份 blob 才對齊到上游 tip，否則停下並列出差異，測試 `tests/self/realign-main-tree-behavior.ps1`、`tests/realign-main-tree.tests.ps1`；v2.26.0：帶 `-BaseCommit` 時上傳守門只看上游、不再看 `.basehash` sidecar，缺 sidecar、sidecar 過時或殘留舊 sidecar 都不再被拒，新測試 `tests/sidecar-free-upload.tests.ps1`；前一版 v2.25.0 讓 `fetch-upstream-ref` 與 `merge-ff` 取得真正的上游 tip：NAS 主工作樹落後時報 `MAIN TREE LAGS UPSTREAM`，`merge-ff` 以 HEAD 實測核對；前一版 v2.24.1 為 SPEC gate 最終修正：所有重試路徑先查狀態再動作（revert-and-sync、rebase-continue、merge-ff、delete-branch 無事可做回 ALREADY_SYNCED，detached push 與 temp-worktree 建立重試先探測），push 後探測未確認上游 tip 的發布回 PARTIAL / PUBLISHED_UNVERIFIED 而非 COMPLETED，SKILL.md 的 `-Force` 與 COMPLETED 敘述更正，新增 permission hook 呼叫形式測試；v2.24.0 為文件與死碼清理：移除只作用於舊 claude-skills repo 的 taxonomy rule engine 與 auto-skill-sync 死碼、companion 腳本退役移入 `archive/`、SKILL.md 新增 action 選擇表，各 action 行為不變；publish 的 pull 步驟自 AC5 起不再使用 `--autostash`（下列 v2.17.0／v2.18.1 為當時的歷史描述）；v2.23.0 在 `sync-upload-ahead` 發布成功後，對 FileMap 的 `local` 若是本機 clone 內該已發布路徑的工作副本且 blob 與發布 commit 相同就還原（印 `RESTORED:`），blob 不同只印 `LEFT:` 不動，發布流程不再在 clone 留下已發布檔的未提交副本，測試 `tests/self/publish-restore-local-copy.ps1`；v2.22.1 修正 `fetch-upstream-ref` 在沒有 config.json、不帶身分參數時仍先讀身分設定而失敗：local-only 判斷移到讀 config 之前，其他 action 行為不變，測試 `tests/self/fetch-upstream-ref-no-identity-config.ps1`；v2.22.0 新增 Upload guard（見下一條）；v2.21.0 新增 Upstream baseline rule（見下一條）；v2.20.0 新增 `read -Ref`：`-Action read -Ref <ref>` 讀取該 ref 已 commit 的內容並登記同一基準的 baseline，詳見下一條；v2.19.0 新增 `merge-ff`：NAS 主工作樹乾淨時，用 `git merge --ff-only` 把 NAS 側分支（裸名稱）或剛 fetch 的上游（`origin/<目前分支>`）快轉進目前分支，不 push；髒樹、detached HEAD、分支不存在、非 HEAD 後代一律拒絕；`delete-branch` 遇到上游沒有的 NAS 專屬分支時略過第二跳、仍刪本地；測試 `tests/merge-ff.tests.ps1`（live NAS 拋棄式 repo）；v2.18.1 為 `rebase-continue` 推送補強：卡住期間上游前進導致 push 被拒時，照 publish 的 pull 步驟（`pull --rebase --autostash`）整合一次再推，整合又衝突就停在 rebase 中並列出未合併檔，改好後再跑一次；已無 rebase 但有未推 commit 時直接走推送段、不需 `-Paths`；測試 `tests/rebase-continue.tests.ps1` R5／R6；v2.18.0 新增 `rebase-continue`：NAS 主工作樹停在 rebase 衝突時，先用 `write` 把衝突檔改好，再用本動作收尾；`-Paths` 必須剛好等於未合併檔清單、檔內不得殘留衝突標記，才會 `git add`＋`rebase --continue`＋依分支名 push，取代「請使用者允許原生 ssh」；測試 `tests/rebase-continue.tests.ps1`（live NAS 拋棄式 repo）；v2.17.1 為純文件：SKILL.md 新增 Bash 工具呼叫慣例——一律以 `powershell -NoProfile -File "<入口>" -Action ...` 直接呼叫入口，不用變數前綴＋`-Command "& $backend"`、不加 `export MSYS_NO_PATHCONV` 前綴，才會命中既有 `-File` allow rule，不新增任何 allow rule；測試 `tests/self/synology-git-backend-call-convention-v2171.ps1`；v2.17.0 為 publish 的 pull 步驟改成 `git pull --rebase --autostash origin <目前分支>`：peer session 的 unstaged／staged 髒檔不再造成 `cannot pull with rebase: You have unstaged changes`，多值 `branch.<n>.merge` 不再出現 `Cannot rebase onto multiple branches`；push 同樣指定分支名（含 `-SkipRebase`／staged 殘留而跳過 rebase 時，只要分支存在於 origin）；detached HEAD 或分支不在 origin 時退回不帶分支名的 `--autostash` 並印 WARNING；autostash 無法乾淨還原時保留 stash 並印 WARNING、commit 仍會推送；peer 原本已 staged 的變更經 autostash 還原後變成 unstaged（內容與刪除都保留，只是 index 狀態需重新 add）；`-SkipRebase` 不跑 pull 的行為不變；測試 `tests/publish-pull-autostash.tests.ps1`（live NAS 拋棄式 repo）；v2.16.0 新增連線參數預設身分：`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` 省略時由 `identity-defaults.ps1` 的 `Resolve-IdentityDefaults` 從 backend 自己的 `%APPDATA%\synology-git-backend\config.json`（`remoteHost`/`port`/`sshUser`/`sshKey`；環境變數 `SGB_CONFIG_PATH` 可覆寫路徑）補齊，只讀這一份檔、不讀其他資產的 config；顯式參數永遠優先；`-RemoteRoot` 永遠不從 config 補、仍須明示；config 不存在或缺欄位時報錯並點名欄位與預期路徑；測試 `tests/identity-defaults.tests.ps1`（離線）與 `tests/identity-defaults-live.tests.ps1`（live，在 NAS 的 /tmp/sgb-* 拋棄式 repo 內執行、結束即移除，NAS 不可達時 SKIP）；v2.15.0（v2.15.0 新增 opt-in `sync-upload-ahead -TempWorktree`：NAS 主工作樹有無關髒改動時改走一次性 detached worktree 發布；僅在髒檔與上傳/刪除範圍重疊時拒絕；`-SkipRebase` 在此模式無效、NAS 本地分支會落後 origin 直到下次 pull（`read`/`verify-published`/`diff-paths`/`nas-rev-sync` 在此之前看到舊內容）、dirty probe 與建 worktree 之間有 TOCTOU 視窗、與 peer 共用 `.git` 的 ref/worktree 鎖仍可能衝突；稽核寫入 `publish-tempworktree-audit.log` 或 `-AuditLogPath`；wrapper 一律傳 `-Force`；預設行為不變；v2.14.1 為 publish 大量 `-Paths` 分塊；v2.14.0 為 `remove`/`remove-commit` 順手清掉變空的父目錄、`write`/`write-commit` 上傳後驗證遠端檔案大小；v2.12.0 新增 `nas-rev-sync`/`nas-commit-native`/`sync-upload-ahead` 三個動作時 bump；v2.13.0 為 publish 已 staged 刪除／rename 舊路徑修復；v2.13.1 為 Git Bash `-RemoteRoot` 路徑被 MSYS 改寫的自動還原；v2.13.2 為 Git Bash 本機路徑參數 `/c/...` 自動轉 `C:\...`）
skill/synology-git-backend/README.md: - MEMORY `[[reference-asset-storage-path-synology-git-backend-script]]` 是本機安裝路徑的權威來源；原本記載在此的兩筆舊 MEMORY slug 經 2026-10-02 全文搜尋確認已不存在、已從 SKILL.md 的 Related MEMORY slugs 表移除（細節見 SKILL.md 同表下方附註）；呼叫慣例請見本檔下方「呼叫慣例與已知陷阱」一節
skill/synology-git-backend/README.md: - Action 選擇與阻擋處理（SPEC 第 4 節；表格與完整規則在 SKILL.md「Action selection」）：單檔更新用 `write`、單檔上傳＋提交＋發布用 `write-commit`、單路徑刪除並發布用 `remove-commit`、多檔批次發布用 `push-files`、多檔上傳 NAS 成單一 commit 用 `sync-upload-ahead`、提交遠端既有的指定路徑用 `publish -Paths`、驗證第二跳用 `verify-published`、檢查 NAS 工作樹用 `nas-rev-sync`；範圍外 dirty files 預設停止，`-IgnoreNoise` 與 `-Force` 是不同的旗標、都不是一般故障排除手段，失敗時只照結果的 `safe_next_action` 做下一步，不改用 `-Force`、盲目重試、換 action 或加寬 allow rule；呼叫端只在結果 `published: true` 且 `verified: true`、並且 `verify-published`（NAS 工作樹用 `nas-rev-sync`）通過後才可回報任務完成；後端結果的 `status: COMPLETED` 是 action status（該 action 自己的步驟做完），不是呼叫端的 completion claim：`COMPLETED` 且 `published: false` 表示什麼都沒發布（dry-run rehearsal、`merge-ff`、`write` 等），push 後探測未確認上游 tip 則回 `PARTIAL` / `PUBLISHED_UNVERIFIED`；`-Force` 只跳過三個拒絕（`.basehash` 基準檢查、`move` 目的地已存在、`archive-plan` 同日碰撞），不豁免 upload-guard
skill/synology-git-backend/README.md: - Git Bash 呼叫本工具不需要 `export MSYS_NO_PATHCONV=1`／`MSYS2_ARG_CONV_EXCL='*'` 前綴（SKILL.md「呼叫慣例」）：`-RemoteRoot` 被 MSYS 改寫時由 `Resolve-RemoteRoot` 自動還原（v2.13.1+），本機路徑參數 `-LocalFile`/`-MessageFile`/`-SshKey`/`-FileMapFile`/`-AuditLogPath` 若收到 `/c/...` 由 `Resolve-LocalPath` 自動轉成 `C:\...`（v2.13.2+）；只有 `/tmp` 開頭的 `-RemoteRoot` 要寫成 `//tmp/...`
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/SKILL.md: description: PowerShell script asset -- synology-git backend for asset-storage-path. Main entry is `synology-git-backend.ps1`; SKILL.md documents capabilities.
skill/synology-git-backend/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-git-backend.ps1` and its 42 contract actions; this SKILL.md is the entry map, not the runtime.
skill/synology-git-backend/SKILL.md: This script always lives alongside this SKILL.md under `.claude\skills\synology-git-backend\`; resolve it relative to `$env:USERPROFILE` rather than hand-typing an absolute path -- that way it keeps working across machines and accounts, and across future relocations.
skill/synology-git-backend/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for the current session.
skill/synology-git-backend/SKILL.md: 2. If the current task conflicts with `README.md` bullets, stop and clarify with the user before proceeding.
skill/synology-git-backend/SKILL.md: 1. Read `README.md` -- understand the intended outcome for this session.
skill/synology-git-backend/SKILL.md: 3. Self-review against `README.md`'s goal bullets before declaring done.
REFERENCED-FILES:
commands/auto-project-run.md
commands/close-check-rumi.md
commands/memory-consolidate.md
project/space-install/README.md
README.md
skill/auto-project-run/SKILL.md
skill/close-check-rumi-scan/README.md
skill/close-check-rumi-scan/SKILL.md
skill/git-fix/SKILL.md
skill/permission-lifecycle/archive/v1.1.0/README.md
skill/permission-lifecycle/archive/v1.2.0/README.md
skill/permission-lifecycle/archive/v1.2.1/README.md
skill/permission-lifecycle/archive/v1.3.0/README.md
skill/permission-lifecycle/archive/v1.6.2/README.md
skill/permission-lifecycle/archive/v1.7.0/README.md
skill/permission-lifecycle/README.md
skill/permission-lifecycle/SKILL.md
skill/synology-agent-script/README.md
skill/synology-agent-script/SKILL.md
skill/synology-git-backend/README.md
skill/synology-git-backend/SKILL.md
CHECK-REFERENCES: exit=0 paths=3 files=21
```
exit=0

Label: ascii
Recorded command: C:/Program Files/Git/usr/bin/grep.exe -nP [^[:ascii:]] script/synology-agent-script.ps1 tests/self/upload-ahead-dirty-verified.ps1 tests/git-sync-upload-ahead.tests.ps1 tests/self/executions-audit.ps1 tests/self/upload-ahead-binary-safe.ps1 tests/self/wrapper-failure-record-docs.ps1
```text
(no output)
```
exit=1

Label: check-references-all
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-framework/skills/project-run/script/check-references.ps1 -RepoRoot C:/Users/User/.claude/agent-space-rumi -Paths skill/synology-agent-script/script/synology-agent-script.ps1,skill/synology-agent-script/SKILL.md,skill/synology-agent-script/README.md,skill/synology-agent-script/tests/git-sync-upload-ahead.tests.ps1,skill/synology-agent-script/tests/self/upload-ahead-dirty-verified.ps1,skill/synology-agent-script/tests/self/executions-audit.ps1,skill/synology-agent-script/tests/self/upload-ahead-binary-safe.ps1,skill/synology-agent-script/tests/self/wrapper-failure-record-docs.ps1
```text
README.md: Already a pro? Just edit this README.md and make it your own. Want to make it easy? [Use the template at the bottom](#editing-this-readme)!
commands/auto-project-run.md: 3. 專案所維護的 asset 的 `README.md`／`SKILL.md`（以及其 command 檔）。
commands/auto-project-run.md: - 由沒參與本輪改動、唯讀的 fresh subagent 回答，只給位置（simply-check 的 `SKILL.md`、targets、sources），不給說明；一個 subagent 可一次答多個 item，每個 item 一行答案。主 session 不自己回答，答案行原樣帶到 review-8。
commands/auto-project-run.md: 跑 `python3 skill/auto-project-run/script/list_runnable.py <專案根目錄> [--base <資料夾>]`，它依共用「item 內的交接段」的定義逐項判定（輸出格式見 `skill/auto-project-run/SKILL.md`）。處理過的 item 會因封存或新增 `- [ ]` 待裁決而不再列入。`RUNNABLE-COUNT 0` 就跳到 run-8。輸出最後一行 `NEXT:` 直接寫出下一步：有可跑的 item 時是排在最前面的 `RUNNABLE` 路徑，沒有時是 `run-8`；照這一行接著做就是下一步（2026-10-30 使用者裁示「先改機制／提案 1 照你說的方式修改」，原文見 `skill/auto-project-run/USER-PROMPT.md`）。
commands/auto-project-run.md: 1. `STATE.md`／`README.md` 明示的核心參照文件（例如 `AGENT-ENVIRONMENT-ARCHITECTURE.md`）。
commands/auto-project-run.md: 3. 專案所維護的 asset 的 `README.md`／`SKILL.md`（以及其 command 檔）。
commands/auto-project-run.md: 對每個仍待辦的項目，檢查它要修改的範圍（會動到的檔案、資產、環境）是不是本專案的負責範圍。負責範圍以 review-0 的核心文件為準（例如 `STATE.md` 的「範疇」段、`README.md`、`TARGET.md`）。
commands/auto-project-run.md: - **不在範圍內，且能確定負責的專案**（依據本專案核心文件、或對方專案 `STATE.md` 的「範疇」段／`README.md`；分列、切 task、本地佇列的機制 item 屬 token-saving，見 review-3）：移到該專案。
commands/close-check-rumi.md: 1. 執行 `skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath <本專案目錄> -FixOrphan`。腳本以檔名為鍵，對每個 ORPHANED 檔案補一列索引（冪等，重複執行不會重複列），並輸出 `FIXED: <path>`；排除 `README.md` 與 `_` 開頭檔案。
commands/memory-consolidate.md: | SKILL | 描述「做某件事該怎麼做／要避開什麼」，且有對應的現有 SKILL（掃 `~/.claude/skills/*/SKILL.md` 與 agent-space-rumi、agent-framework 的 `skill/`） | 併入該 SKILL 的 SKILL.md；慣例見 `asset-set` SKILL（規則放 SKILL.md、累積的踩雷放 wiki） |
project/space-install/README.md:   `agent-workspace-maintain` 專案負責，見該專案 `README.md`）
skill/auto-project-run/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/auto-project-run/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/close-check-rumi-scan/README.md: - 每個 item 剛好一列，格式為 `RESULT<TAB>檔名<TAB>說明`，依檔名排序；`README.md`、底線開頭的檔、非 `.md` 檔不算 item。
skill/close-check-rumi-scan/SKILL.md: 1. Read `README.md` to confirm what "done" looks like.
skill/close-check-rumi-scan/SKILL.md: - Reads every `*.md` in `<items-dir>` except `README.md` and names starting with `_`.
skill/close-check-rumi-scan/SKILL.md: - An item is enforced when its name is `close-check-rumi-item-<YYYYMMDD-HHMMSS>-<4hex>-<slug>.md` with a timestamp at or after the cutoff (default `20261021-000000`, `--from` overrides it). Every other `*.md` (legacy numbering, older timestamps, `README.md`, names starting with `_`) is skipped and only counted. `--only` limits the candidates to the named files.
skill/close-check-rumi-scan/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/close-check-rumi-scan/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/git-fix/SKILL.md: Read `README.md` first to confirm the goal: four repos, three layers, fully synced. Deploy-layer method details belong to agent-framework's `framework-lifecycle` skill (`## Install flow`); this file records the order and the judgment calls.
skill/git-fix/SKILL.md: 1. Read `README.md`.
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
skill/permission-lifecycle/README.md: - 完整 hook 邏輯、I/O 契約、CLI 參數判準、目錄結構、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
skill/permission-lifecycle/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for this session.
skill/permission-lifecycle/SKILL.md: 1. Read `README.md` -- confirm the goal bullets are satisfied.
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
skill/permission-lifecycle/archive/v1.7.0/README.md: > v1.6.0 起原「Script Gateway」子系統（把重複操作包成 script）遷出至 [[asset-governance]] create-flow——那才是資產化的自然發生地。SKILL.md §A 保留為 pointer。
skill/permission-lifecycle/archive/v1.7.0/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.7.0/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/synology-agent-script/README.md: - skills-delete performs the asset-set-mandated archive flow (remote tar.gz to 08-archive/skill/, original path removed, committed, pushed) through synology-git-backend.ps1's `write` (archive upload, independent call) + `remove-commit` (original path removal and commit+push, atomic within a single remote-lock hold) actions -- see SKILL.md "skills-delete implementation note" for why write stays a separate call and what the prior three-step (write/remove/publish) design's failure gap was
skill/synology-agent-script/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-agent-script.ps1` and its actions below; this SKILL.md is the entry map, not the runtime.
skill/synology-agent-script/SKILL.md: All actions are invoked via `synology-agent-script.ps1 -Action <name>`.
skill/synology-agent-script/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for the current session.
skill/synology-agent-script/SKILL.md: 2. If the current task conflicts with `README.md` bullets, stop and clarify with the user before proceeding.
skill/synology-agent-script/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/synology-agent-script/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/synology-agent-script/SKILL.md: Tests: `tests/git-sync-upload-ahead.tests.ps1 -Only
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/README.md: - `synology-git-backend.ps1` 提供 42 個契約動作（status / read / write / list / remove / move / publish / describe / rev-parse / diff-paths / find / grep / log / archive-plan / revert-and-sync / push-files / verify-published / delete-branch / write-commit / remove-commit / nas-rev-sync / nas-commit-native / sync-upload-ahead / rebase-continue / merge-ff / fetch-upstream-ref / realign-main-tree / reclaim-uploads / branch-heads / push-branch / snapshot-backup / archive-branch / bundle-branch / retire-branch / queue-hold / queue-release / sync-local-clone / record-note / stash-list / stash-show / stash-drop），寫入類動作全部帶 baseline-guard（`remove`/`remove-commit`/`nas-commit-native` 除外——刪除操作、以及直接 commit 既有 dirty 內容的操作，沒有單一「新內容」blob 可比對雜湊，語意由 SKILL.md 定義）
skill/synology-git-backend/README.md: - Header 版本、`describe` 輸出的 `version`、SKILL.md frontmatter `version` 三處必須一致；三者目前已一併收斂到 v2.37.0（v2.37.0：新增 `init-identity-config`，本機建立 backend 自己的身分設定檔，已存在不覆蓋；）v2.36.0（v2.36.0：`record-note` 新增 `-Result FAIL:<CODE>`，失敗寫成 `FAIL:<CODE>` 列、不給時仍是 NOTE，其他值一律 ARGUMENT_INVALID 不寫列，表不可用時進 backlog 結果不變；）v2.35.0（v2.35.0：新增唯讀 `stash-list`／`stash-show` 與受保護的 `stash-drop`；`stash-show` 逐檔比對 stash（含 `stash^3` 未追蹤檔）與 NAS 工作樹、上游 tip，新內容相同或刪除型已不存在就算已存在，輸出每檔 `present` 與整份 `all_present`；`stash-drop -Ref <完整 sha>` 重新比對，只有 `all_present` 為 true 才丟，其餘 BLOCKED 不動 stash；）v2.34.0（v2.34.0：新增 `sync-local-clone`（realign → 驗證發布 sha 在 origin/master → 建 backup branch → 才 reset 本機 clone，任一步失敗不動 clone 並寫「git 排隊」表）與 `record-note`（`-Summary`／`-Detail` 寫一列 NOTE，密碼類字串先遮掉），測試 `tests/sync-local-clone-record-note.tests.ps1`；v2.33.0：git 排隊分頁加 I..M 欄，見下方 v2.33.0 條；v2.32.0：新增 git 排隊試算表（`git-queue-sheet.ps1`，見下一條）與 `queue-hold`／`queue-release` 兩個動作，測試 `tests/git-queue-sheet.tests.ps1`、`tests/self/git-queue-sheet-v2320.ps1`；v2.31.0：新增 `bundle-branch`（把 NAS 分支存成可還原驗證過的 git bundle 到 `/home/jenkins/git-bundles/<repo>/`）與 `retire-branch`（不 force、tip 必須吻合，在上游與 NAS 一起刪分支）；測試 `tests/bundle-retire.tests.ps1`；v2.30.0：新增 `snapshot-backup`（把 NAS 工作樹未 commit 的內容以暫存 index 備份成 `backup/pre-sync-<ts>` 分支並推上游驗證，`-Align` 另存 tar 後把工作樹清乾淨）與 `archive-branch`（不會 merge 的分支在 NAS 與上游改名為 `archive/<b>`，驗證後才刪舊名，內容不丟）；git-fix 不再需要原生 ssh；測試 `tests/snapshot-archive.tests.ps1`；v2.29.0：新增唯讀 `branch-heads`（列出 NAS 工作樹與上游的 `refs/heads`）與 `push-branch`（不 force，把指定分支在 NAS 與上游補成同一個 SHA，分歧、缺漏、被 secret scanner 擋都失敗且不動兩邊）；測試 `tests/branch-sync.tests.ps1`；v2.28.0：新增 `reclaim-uploads`——`push-files` 留在 NAS 主樹的自己的殘留，僅在工作副本與呼叫端本機檔逐位元相同時才還原／移除，任何一條無法證明是自己的就整批 BLOCKED 不動；測試 `tests/self/reclaim-uploads-behavior.ps1`、`tests/reclaim-uploads.tests.ps1`；v2.27.0：新增 `realign-main-tree`——分歧的 NAS 主工作樹，逐 commit 逐檔證明本地獨有 commit 的內容上游已有同一份 blob 才對齊到上游 tip，否則停下並列出差異，測試 `tests/self/realign-main-tree-behavior.ps1`、`tests/realign-main-tree.tests.ps1`；v2.26.0：帶 `-BaseCommit` 時上傳守門只看上游、不再看 `.basehash` sidecar，缺 sidecar、sidecar 過時或殘留舊 sidecar 都不再被拒，新測試 `tests/sidecar-free-upload.tests.ps1`；前一版 v2.25.0 讓 `fetch-upstream-ref` 與 `merge-ff` 取得真正的上游 tip：NAS 主工作樹落後時報 `MAIN TREE LAGS UPSTREAM`，`merge-ff` 以 HEAD 實測核對；前一版 v2.24.1 為 SPEC gate 最終修正：所有重試路徑先查狀態再動作（revert-and-sync、rebase-continue、merge-ff、delete-branch 無事可做回 ALREADY_SYNCED，detached push 與 temp-worktree 建立重試先探測），push 後探測未確認上游 tip 的發布回 PARTIAL / PUBLISHED_UNVERIFIED 而非 COMPLETED，SKILL.md 的 `-Force` 與 COMPLETED 敘述更正，新增 permission hook 呼叫形式測試；v2.24.0 為文件與死碼清理：移除只作用於舊 claude-skills repo 的 taxonomy rule engine 與 auto-skill-sync 死碼、companion 腳本退役移入 `archive/`、SKILL.md 新增 action 選擇表，各 action 行為不變；publish 的 pull 步驟自 AC5 起不再使用 `--autostash`（下列 v2.17.0／v2.18.1 為當時的歷史描述）；v2.23.0 在 `sync-upload-ahead` 發布成功後，對 FileMap 的 `local` 若是本機 clone 內該已發布路徑的工作副本且 blob 與發布 commit 相同就還原（印 `RESTORED:`），blob 不同只印 `LEFT:` 不動，發布流程不再在 clone 留下已發布檔的未提交副本，測試 `tests/self/publish-restore-local-copy.ps1`；v2.22.1 修正 `fetch-upstream-ref` 在沒有 config.json、不帶身分參數時仍先讀身分設定而失敗：local-only 判斷移到讀 config 之前，其他 action 行為不變，測試 `tests/self/fetch-upstream-ref-no-identity-config.ps1`；v2.22.0 新增 Upload guard（見下一條）；v2.21.0 新增 Upstream baseline rule（見下一條）；v2.20.0 新增 `read -Ref`：`-Action read -Ref <ref>` 讀取該 ref 已 commit 的內容並登記同一基準的 baseline，詳見下一條；v2.19.0 新增 `merge-ff`：NAS 主工作樹乾淨時，用 `git merge --ff-only` 把 NAS 側分支（裸名稱）或剛 fetch 的上游（`origin/<目前分支>`）快轉進目前分支，不 push；髒樹、detached HEAD、分支不存在、非 HEAD 後代一律拒絕；`delete-branch` 遇到上游沒有的 NAS 專屬分支時略過第二跳、仍刪本地；測試 `tests/merge-ff.tests.ps1`（live NAS 拋棄式 repo）；v2.18.1 為 `rebase-continue` 推送補強：卡住期間上游前進導致 push 被拒時，照 publish 的 pull 步驟（`pull --rebase --autostash`）整合一次再推，整合又衝突就停在 rebase 中並列出未合併檔，改好後再跑一次；已無 rebase 但有未推 commit 時直接走推送段、不需 `-Paths`；測試 `tests/rebase-continue.tests.ps1` R5／R6；v2.18.0 新增 `rebase-continue`：NAS 主工作樹停在 rebase 衝突時，先用 `write` 把衝突檔改好，再用本動作收尾；`-Paths` 必須剛好等於未合併檔清單、檔內不得殘留衝突標記，才會 `git add`＋`rebase --continue`＋依分支名 push，取代「請使用者允許原生 ssh」；測試 `tests/rebase-continue.tests.ps1`（live NAS 拋棄式 repo）；v2.17.1 為純文件：SKILL.md 新增 Bash 工具呼叫慣例——一律以 `powershell -NoProfile -File "<入口>" -Action ...` 直接呼叫入口，不用變數前綴＋`-Command "& $backend"`、不加 `export MSYS_NO_PATHCONV` 前綴，才會命中既有 `-File` allow rule，不新增任何 allow rule；測試 `tests/self/synology-git-backend-call-convention-v2171.ps1`；v2.17.0 為 publish 的 pull 步驟改成 `git pull --rebase --autostash origin <目前分支>`：peer session 的 unstaged／staged 髒檔不再造成 `cannot pull with rebase: You have unstaged changes`，多值 `branch.<n>.merge` 不再出現 `Cannot rebase onto multiple branches`；push 同樣指定分支名（含 `-SkipRebase`／staged 殘留而跳過 rebase 時，只要分支存在於 origin）；detached HEAD 或分支不在 origin 時退回不帶分支名的 `--autostash` 並印 WARNING；autostash 無法乾淨還原時保留 stash 並印 WARNING、commit 仍會推送；peer 原本已 staged 的變更經 autostash 還原後變成 unstaged（內容與刪除都保留，只是 index 狀態需重新 add）；`-SkipRebase` 不跑 pull 的行為不變；測試 `tests/publish-pull-autostash.tests.ps1`（live NAS 拋棄式 repo）；v2.16.0 新增連線參數預設身分：`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` 省略時由 `identity-defaults.ps1` 的 `Resolve-IdentityDefaults` 從 backend 自己的 `%APPDATA%\synology-git-backend\config.json`（`remoteHost`/`port`/`sshUser`/`sshKey`；環境變數 `SGB_CONFIG_PATH` 可覆寫路徑）補齊，只讀這一份檔、不讀其他資產的 config；顯式參數永遠優先；`-RemoteRoot` 永遠不從 config 補、仍須明示；config 不存在或缺欄位時報錯並點名欄位與預期路徑；測試 `tests/identity-defaults.tests.ps1`（離線）與 `tests/identity-defaults-live.tests.ps1`（live，在 NAS 的 /tmp/sgb-* 拋棄式 repo 內執行、結束即移除，NAS 不可達時 SKIP）；v2.15.0（v2.15.0 新增 opt-in `sync-upload-ahead -TempWorktree`：NAS 主工作樹有無關髒改動時改走一次性 detached worktree 發布；僅在髒檔與上傳/刪除範圍重疊時拒絕；`-SkipRebase` 在此模式無效、NAS 本地分支會落後 origin 直到下次 pull（`read`/`verify-published`/`diff-paths`/`nas-rev-sync` 在此之前看到舊內容）、dirty probe 與建 worktree 之間有 TOCTOU 視窗、與 peer 共用 `.git` 的 ref/worktree 鎖仍可能衝突；稽核寫入 `publish-tempworktree-audit.log` 或 `-AuditLogPath`；wrapper 一律傳 `-Force`；預設行為不變；v2.14.1 為 publish 大量 `-Paths` 分塊；v2.14.0 為 `remove`/`remove-commit` 順手清掉變空的父目錄、`write`/`write-commit` 上傳後驗證遠端檔案大小；v2.12.0 新增 `nas-rev-sync`/`nas-commit-native`/`sync-upload-ahead` 三個動作時 bump；v2.13.0 為 publish 已 staged 刪除／rename 舊路徑修復；v2.13.1 為 Git Bash `-RemoteRoot` 路徑被 MSYS 改寫的自動還原；v2.13.2 為 Git Bash 本機路徑參數 `/c/...` 自動轉 `C:\...`）
skill/synology-git-backend/README.md: - MEMORY `[[reference-asset-storage-path-synology-git-backend-script]]` 是本機安裝路徑的權威來源；原本記載在此的兩筆舊 MEMORY slug 經 2026-10-02 全文搜尋確認已不存在、已從 SKILL.md 的 Related MEMORY slugs 表移除（細節見 SKILL.md 同表下方附註）；呼叫慣例請見本檔下方「呼叫慣例與已知陷阱」一節
skill/synology-git-backend/README.md: - Action 選擇與阻擋處理（SPEC 第 4 節；表格與完整規則在 SKILL.md「Action selection」）：單檔更新用 `write`、單檔上傳＋提交＋發布用 `write-commit`、單路徑刪除並發布用 `remove-commit`、多檔批次發布用 `push-files`、多檔上傳 NAS 成單一 commit 用 `sync-upload-ahead`、提交遠端既有的指定路徑用 `publish -Paths`、驗證第二跳用 `verify-published`、檢查 NAS 工作樹用 `nas-rev-sync`；範圍外 dirty files 預設停止，`-IgnoreNoise` 與 `-Force` 是不同的旗標、都不是一般故障排除手段，失敗時只照結果的 `safe_next_action` 做下一步，不改用 `-Force`、盲目重試、換 action 或加寬 allow rule；呼叫端只在結果 `published: true` 且 `verified: true`、並且 `verify-published`（NAS 工作樹用 `nas-rev-sync`）通過後才可回報任務完成；後端結果的 `status: COMPLETED` 是 action status（該 action 自己的步驟做完），不是呼叫端的 completion claim：`COMPLETED` 且 `published: false` 表示什麼都沒發布（dry-run rehearsal、`merge-ff`、`write` 等），push 後探測未確認上游 tip 則回 `PARTIAL` / `PUBLISHED_UNVERIFIED`；`-Force` 只跳過三個拒絕（`.basehash` 基準檢查、`move` 目的地已存在、`archive-plan` 同日碰撞），不豁免 upload-guard
skill/synology-git-backend/README.md: - Git Bash 呼叫本工具不需要 `export MSYS_NO_PATHCONV=1`／`MSYS2_ARG_CONV_EXCL='*'` 前綴（SKILL.md「呼叫慣例」）：`-RemoteRoot` 被 MSYS 改寫時由 `Resolve-RemoteRoot` 自動還原（v2.13.1+），本機路徑參數 `-LocalFile`/`-MessageFile`/`-SshKey`/`-FileMapFile`/`-AuditLogPath` 若收到 `/c/...` 由 `Resolve-LocalPath` 自動轉成 `C:\...`（v2.13.2+）；只有 `/tmp` 開頭的 `-RemoteRoot` 要寫成 `//tmp/...`
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/SKILL.md: description: PowerShell script asset -- synology-git backend for asset-storage-path. Main entry is `synology-git-backend.ps1`; SKILL.md documents capabilities.
skill/synology-git-backend/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-git-backend.ps1` and its 42 contract actions; this SKILL.md is the entry map, not the runtime.
skill/synology-git-backend/SKILL.md: This script always lives alongside this SKILL.md under `.claude\skills\synology-git-backend\`; resolve it relative to `$env:USERPROFILE` rather than hand-typing an absolute path -- that way it keeps working across machines and accounts, and across future relocations.
skill/synology-git-backend/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for the current session.
skill/synology-git-backend/SKILL.md: 2. If the current task conflicts with `README.md` bullets, stop and clarify with the user before proceeding.
skill/synology-git-backend/SKILL.md: 1. Read `README.md` -- understand the intended outcome for this session.
skill/synology-git-backend/SKILL.md: 3. Self-review against `README.md`'s goal bullets before declaring done.
REFERENCED-FILES:
commands/auto-project-run.md
commands/close-check-rumi.md
commands/memory-consolidate.md
project/space-install/README.md
README.md
skill/auto-project-run/SKILL.md
skill/close-check-rumi-scan/README.md
skill/close-check-rumi-scan/SKILL.md
skill/git-fix/SKILL.md
skill/permission-lifecycle/archive/v1.1.0/README.md
skill/permission-lifecycle/archive/v1.2.0/README.md
skill/permission-lifecycle/archive/v1.2.1/README.md
skill/permission-lifecycle/archive/v1.3.0/README.md
skill/permission-lifecycle/archive/v1.6.2/README.md
skill/permission-lifecycle/archive/v1.7.0/README.md
skill/permission-lifecycle/README.md
skill/permission-lifecycle/SKILL.md
skill/synology-agent-script/README.md
skill/synology-agent-script/SKILL.md
skill/synology-git-backend/README.md
skill/synology-git-backend/SKILL.md
CHECK-REFERENCES: exit=0 paths=8 files=21
```
exit=0

Label: skill-tests-self
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-framework/skills/execute-item/script/run-self-tests.ps1 -AssetPath C:/Users/User/.claude/agent-space-rumi/skill/synology-agent-script
```text
GREEN archive-move-cwd-guard.ps1
GREEN archive-move-dest-config.ps1
GREEN executions-audit.ps1
GREEN get-config-backfills-missing-fields.ps1
RED local-readme-matches-remote-noop-confirmed.ps1: reads outside the repo ('C:\ClaudeCode\tmp\item51-merge-draft\remote-check'); a self-test only reads files committed inside the repo
RED nas-leg-msys-warning.ps1: reads outside the repo ('C:/Program'); a self-test only reads files committed inside the repo
GREEN nas-unreachable-classification.ps1
RED ps1-ascii-and-portability.ps1: reads outside the repo ('C:\\\\Users\\\\[A-Za-z0-9_'); a self-test only reads files committed inside the repo
GREEN readme-describe-manifest-actions.ps1
GREEN readme-shared-config-backend-transport.ps1
GREEN readme-skills-actions-and-delete-archive.ps1
GREEN script-version-v1-3-8.ps1
RED skill-md-seven-classifications.ps1: reads outside the repo ('C:\\\\Users\\\\[A-Za-z0-9_'); a self-test only reads files committed inside the repo
RED synology-git-backend-invariants-reverified.ps1: reads outside the repo ('C:\Users\Synology\.claude\skills\synology-git-backend'); a self-test only reads files committed inside the repo
GREEN upload-ahead-binary-safe.ps1
GREEN upload-ahead-dirty-verified.ps1
RED upload-ahead-publish-chain.ps1: exit code 1: FAIL: describe actions differ from the v1.3.9 list: [describe,skills-drift,skills-sync-folder,skills-add,skills-delete,skills-init,skills-show-config,memory-rea
GREEN upload-base-real-tip.ps1
GREEN upload-guard-wrapper-base-commit.ps1
GREEN wrapper-failure-record-docs.ps1
SELF-TESTS: run=20 green=14 red=6
SELF-TESTS-EXIT: 1
```
exit=1

Label: publish-out
```text
{"ok":true,"repo_name":"agent-space-rumi","branch":"master","uploaded":["project/synology-agent-script-maintain/STATE.md","project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116-split/out/split.tsv","project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116-split/prl-run.log","project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116-split/review.tsv","project/synology-agent-script-maintain/items/todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116/_audit.log","project/synology-agent-script-maintain/items/todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116/item.md","skill/synology-agent-script/README.md","skill/synology-agent-script/SKILL.md","skill/synology-agent-script/script/synology-agent-script.ps1","skill/synology-agent-script/tests/git-sync-upload-ahead.tests.ps1","skill/synology-agent-script/tests/self/executions-audit.ps1","skill/synology-agent-script/tests/self/upload-ahead-binary-safe.ps1","skill/synology-agent-script/tests/self/upload-ahead-dirty-verified.ps1","skill/synology-agent-script/tests/self/wrapper-failure-record-docs.ps1"],"deleted":["project/synology-agent-script-maintain/items/todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116.md"],"head_sha":"5860a080897e7ea193e8425862270f0790b5372b","published_sha":"5860a080897e7ea193e8425862270f0790b5372b","upstream_tip":"5860a080897e7ea193e8425862270f0790b5372b","verified":true,"message":"git-sync-upload-ahead: uploaded 14 file(s), deleted 1 file(s) for agent-space-rumi (master); published 5860a080897e7ea193e8425862270f0790b5372b verified on upstream; local aligned onto origin/master (5860a080897e7ea193e8425862270f0790b5372b)"}
```

Label: contract-commit-evidence
Recorded command: git -C C:/Users/User/.claude/agent-space-rumi show --name-status --format=%H %ci %s b7efae29
```text
b7efae2912ece190155a7244658573cb8438035d 2026-11-29 08:21:09 +0800 Contract for upload-ahead dirty-worktree verified item, with step 0 handoff artifacts

A	project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116-split/out/split.tsv
A	project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116-split/prl-run.log
A	project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116-split/review.tsv
M	project/synology-agent-script-maintain/items/todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116.md
```
exit=0

Label: contract-commit-order
Recorded command: git -C C:/Users/User/.claude/agent-space-rumi log --no-walk --format=%h %ci %s b7efae29 48c0b311 d6e4c4bf a934220a 158c5c2f 1eae5860
```text
1eae5860 2026-11-30 11:01:19 +0800 synology-agent-script v1.11.0: dirty-worktree result carries verified, refresh index stat before status
158c5c2f 2026-11-29 15:07:43 +0800 Contract amend: name SKILL.md, README.md and three version-pinned self-tests in outputs
a934220a 2026-11-29 08:26:13 +0800 Contract review log for dirty-worktree verified item (PASS round 2)
d6e4c4bf 2026-11-29 08:25:03 +0800 Contract amend: criterion 6 names baseline-self record (review round 1)
48c0b311 2026-11-29 08:23:00 +0800 Convert dirty-worktree verified item to item folder
b7efae29 2026-11-29 08:21:09 +0800 Contract for upload-ahead dirty-worktree verified item, with step 0 handoff artifacts
```
exit=0
- PROJECT-RUN-MARK: end kind=DONE at=2026-12-01T01:59:42+08:00

## Contract review log

Dispatch issued for round 1.

### Contract review round 1

```text
contract-review-1 | yes | evidence: item.md lines 45-51 and correspondence table lines 78-85 | deviation:
contract-review-2 | no | evidence: item.md line 68 (criterion 6) | deviation: Criterion 6 cannot be judged objectively: it does not name where the baseline failing list is stored and is not pinned to a stored full output.
contract-review-3 | yes | evidence: item.md lines 61-76 | deviation:
```

Verdict: CONTINUE (round 1, no on question 2)
Script output (exit 1): CONTINUE: round 1, no on question 2; amend the Contract (SKILL section 15 point 6), run check-contract-ready.ps1, commit, then -Dispatch for a new fresh reviewer

Dispatch issued for round 2.

### Contract review round 2

```text
contract-review-1 | yes | evidence: item.md:45-51 (the verbatim instruction), item.md:78-85 (correspondence table) | deviation:
contract-review-2 | yes | evidence: item.md:63-76 criteria 1-14, item.md:68 criterion 6 names skill-tests-self and baseline-self blocks | deviation:
contract-review-3 | yes | evidence: item.md:68, item.md:69, item.md:74-76 | deviation:
```

Verdict: PASS (round 2, all three questions yes)
Script output (exit 0): PASS: round 2, all three questions yes; the Contract is fixed for the run
Contract hash at PASS: a3a815d55ff8422e

Dispatch issued for round 1.

### Contract review round 1

```text
contract-review-1 | yes | evidence: item.md:45-51 (verbatim instruction) against item.md:78-85 (correspondence table) and criteria at item.md:63-76. The goal sentence maps to criteria 1-5. The core-documents sentence maps to 1(d) and 13. The rules sentence maps to 2, 3, 6-13. The method sentence maps to 1(b), 4, 7 and 14. | deviation:
contract-review-2 | yes | evidence: item.md:63-76. Criteria 1-5 and 8-10 are decided by a named script or test exit code or a record label. Criterion 6 (item.md:68) is decided from the skill-tests-self and baseline-self record blocks. Criterion 7 (item.md:69) is a path-by-path comparison against a closed list that includes the three loosened self-tests named at item.md:59. | deviation:
contract-review-3 | yes | evidence: item.md:68, item.md:69, item.md:74, item.md:76. | deviation:
```

Verdict: PASS (round 1, all three questions yes)
Script output (exit 0): PASS: round 1, all three questions yes; the Contract is fixed for the run
Contract hash at PASS: 7eddc4093a080b7c

## Final check log

### Final check round 1

```text
qa-15.1 | yes | evidence: item.md:167-172 green-dirty-self exit=0; self-test has assertions (a)-(d); script v1.11.0 consistent at script:1, script:1645, SKILL.md:4; ascii grep no output | deviation:
qa-15.2 | yes | evidence: item.md:141-154 red-dirty-self exit=1 before item.md:167-172 green-dirty-self exit=0 | deviation:
qa-15.3 | yes | evidence: item.md:156-165 red-dirty-live exit=1; item.md:174-181 green-dirty-live exit=0 with verified:true and published_sha | deviation:
qa-15.4 | yes | evidence: item.md:183-190 green-stale-live exit=0, verified:true; stale-stat-not-dirty scenario asserts local HEAD equals NAS tip | deviation:
qa-15.5 | yes | evidence: item.md:192-332 green-upload-ahead-all PASS exit=0 | deviation:
qa-15.6 | yes | evidence: last skill-tests-self block item.md:3682-3708 has 6 FAILs, all named in baseline-self item.md:114-139 | deviation:
qa-15.7 | yes | evidence: git show --stat 5860a080 lists only Contract-allowed paths; b03f5ce6 only item.md | deviation:
qa-15.8 | yes | evidence: last ascii block item.md:3585-3590 exit=1 no output; independent re-run on 6 .ps1 files no output | deviation:
qa-15.9 | yes | evidence: item.md:3592-3680 check-references-all exit=0 paths=8 files=21 | deviation:
qa-15.10 | yes | evidence: item.md:3710-3713 publish-out has verified:true, published_sha equals upstream_tip 5860a080 | deviation:
qa-15.11 | no | evidence: git show 7bf0beb9 and git log -S find the Contract first at 5860a080 together with outputs | deviation: the Contract-alone commit b7efae29 was squashed away by the upstream sync and is no longer on any branch
qa-15.12 | no | evidence: no gate round recorded in item.md at that time; 15.11 no | deviation: 15.11 not satisfied and no recorded round
qa-15.13 | no | evidence: no qa-16/qa-19 record in item.md at that time | deviation: no recorded yes for qa-16 and qa-19
qa-15.14 | yes | evidence: item.md:29-39 one row recovered, eight cancelled, none pending; item.md:91 | deviation:
qa-16 | yes | evidence: item.md:45-51 vs 78-85; contract-ready GREEN 14 criteria | deviation:
qa-17 | yes | evidence: branch table item.md; _audit.log COMPLETE items=8 | deviation:
qa-18 | yes | evidence: last skill-tests-self run=20 green=14 red=6, same 6 reds as baseline-self; check-references exit=0 | deviation:
qa-19 | yes | evidence: all commits within Contract outputs; product unchanged after 5860a080 | deviation:
qa-20 | yes | evidence: STATE.md:290 todo row; STATE.md:43 merged row | deviation:
qa-21 | yes | evidence: three old self-tests only loosen version match; one new self-test maps to criterion 1; no new refusal condition | deviation:
note | 15.11: upstream sync squashes the Contract-alone commit (b7efae29 unreachable now); the object still exists locally and is recorded in item.md blocks contract-commit-evidence and contract-commit-order. | evidence: item.md contract-commit-evidence and gate round records
note | 15.12 and 15.13 are circular in a first round: they need a recorded round with qa-16 and qa-19 yes. | evidence: item.md contract-commit-evidence and gate round records
note | The stale README v2.26.0 line is a known backlog item, not handled here. Skill USER-PROMPT.md not appended because the basis is the /auto-project-run instruction. | evidence: item.md contract-commit-evidence and gate round records
```

Verdict: CONTINUE (round 1, no on qa-15.11,qa-15.12,qa-15.13)
Script output (exit 1): CONTINUE: round 1, no on qa-15.11,qa-15.12,qa-15.13; redo only the branches owning the no questions, then a new fresh agent reruns the whole final check and its lines are recorded here

### Final check round 2

```text
qa-15.1 | yes | evidence: self-test rerun PASS exit 0; item.md:167-172 green-dirty-self exit=0; v1.11.0 consistent in script, SKILL.md:4 | deviation:
qa-15.2 | yes | evidence: item.md:141-154 red-dirty-self exit=1 before item.md:167-172 green-dirty-self exit=0 | deviation:
qa-15.3 | yes | evidence: item.md:156-165 red-dirty-live exit=1; item.md:174-181 green-dirty-live exit=0 with verified and published_sha | deviation:
qa-15.4 | yes | evidence: item.md:183-190 green-stale-live exit=0 PASS stale-stat-not-dirty | deviation:
qa-15.5 | yes | evidence: item.md:192-332 green-upload-ahead-all PASS exit=0 | deviation:
qa-15.6 | yes | evidence: item.md:3682-3708 run=20 green=14 red=6, all 6 in baseline-self item.md:114-139 | deviation:
qa-15.7 | yes | evidence: git show --name-status 5860a080 and intermediate commits, all paths within Contract outputs | deviation:
qa-15.8 | yes | evidence: item.md:3585-3590 ascii exit=1 no output; independent rerun no output | deviation:
qa-15.9 | yes | evidence: item.md:3592-3680 check-references-all exit=0 paths=8 files=21 | deviation:
qa-15.10 | yes | evidence: item.md:3710-3713 publish-out verified:true published_sha equals upstream_tip | deviation:
qa-15.11 | yes | evidence: b7efae29 holds only delegate artifacts and item.md and precedes RED/GREEN commits; item.md:3715-3738 contract-commit-evidence and contract-commit-order | deviation:
qa-15.12 | no | evidence: item.md:3786-3815 the only recorded gate round has no on qa-15.11, qa-15.12, qa-15.13 | deviation: last recorded round is not all yes
qa-15.13 | yes | evidence: item.md:3803 and 3806 qa-16 and qa-19 yes | deviation:
qa-15.14 | yes | evidence: item.md:29-39 one recovered, eight cancelled, none pending; item.md:91 | deviation:
qa-16 | yes | evidence: item.md:45-51 against item.md:78-85; contract-ready GREEN 14 criteria 4 rows | deviation:
qa-17 | yes | evidence: item.md:94-96 branch table; _audit.log:1 COMPLETE items=8 | deviation:
qa-18 | yes | evidence: item.md:3682-3708 red=6 same as baseline-self; check-references exit=0 item.md:3678 | deviation:
qa-19 | yes | evidence: git show --stat 5860a080 all within Contract; no synology-git-backend path | deviation:
qa-20 | yes | evidence: STATE.md:290 todo row; STATE.md:43 merged row | deviation:
qa-21 | yes | evidence: diff 7bf0beb9..5860a080 only loosens version match, no new mechanism | deviation:
note | Skill USER-PROMPT.md not appended: the basis is a command-generated instruction, asset-set Completion step 6 not triggered | evidence: item.md:43-51
note | Other actions Get-LocalGitLeg and Do-GitSyncFf lack update-index refresh; outside Contract | evidence: script/synology-agent-script.ps1:679 and :832
note | 15.12 is circular: it needs a recorded all-yes final round | evidence: item.md:3786-3815
```

Verdict: CONTINUE (round 2, no on qa-15.12)
Script output (exit 1): CONTINUE: round 2, no on qa-15.12; redo only the branches owning the no questions, then a new fresh agent reruns the whole final check and its lines are recorded here

### Final check round 3

```text
qa-15.1 | yes | evidence: self-test rerun PASS exit 0; item.md:167-172 green-dirty-self exit=0; v1.11.0 in script:1, script:1645, SKILL.md:4 | deviation:
qa-15.2 | yes | evidence: item.md:141-154 red-dirty-self exit=1 before item.md:167-172 green-dirty-self exit=0 | deviation:
qa-15.3 | yes | evidence: item.md:156-165 red-dirty-live exit=1; item.md:174-181 green-dirty-live exit=0 | deviation:
qa-15.4 | yes | evidence: item.md:183-190 green-stale-live exit=0; tests/git-sync-upload-ahead.tests.ps1:797 stale-stat-not-dirty | deviation:
qa-15.5 | yes | evidence: item.md:192-332 green-upload-ahead-all exit=0 | deviation:
qa-15.6 | yes | evidence: item.md:3682-3708 run=20 green=14 red=6, all in baseline-self item.md:114-139 | deviation:
qa-15.7 | yes | evidence: git show --name-only 5860a080 and b03f5ce6, all within Contract outputs | deviation:
qa-15.8 | yes | evidence: item.md:3585-3590 ascii exit=1 no output; independent rerun no output | deviation:
qa-15.9 | yes | evidence: item.md:3592-3680 check-references-all exit=0 | deviation:
qa-15.10 | yes | evidence: item.md:3710-3713 publish-out verified:true published_sha equals upstream_tip | deviation:
qa-15.11 | yes | evidence: b7efae29 holds only delegate artifacts and item.md, precedes RED/GREEN; item.md:3715-3737 contract-commit-evidence and contract-commit-order | deviation:
qa-15.12 | yes | evidence: earlier rounds recorded at item.md:3786-3815 and item.md:3817-3846; every other question yes this round | deviation:
qa-15.13 | yes | evidence: item.md:3803 and 3806 qa-16 and qa-19 yes; no synology-git-backend path touched | deviation:
qa-15.14 | yes | evidence: item.md:29-39 one recovered, eight cancelled, none pending; item.md:91 | deviation:
qa-16 | yes | evidence: item.md:45-51 against item.md:78-85; contract-ready GREEN 14 criteria 4 rows | deviation:
qa-17 | yes | evidence: item.md:94-96 branch table; _audit.log:1 COMPLETE items=8 | deviation:
qa-18 | yes | evidence: item.md:3682-3708 same 6 reds as baseline-self; check-references exit=0 item.md:3592-3680 | deviation:
qa-19 | yes | evidence: git show --stat 5860a080 all within Contract outputs; no synology-git-backend path | deviation:
qa-20 | yes | evidence: STATE.md:290 todo row; STATE.md:43 merged row | deviation:
qa-21 | yes | evidence: diff 5860a080 only loosens version match, no new mechanism | deviation:
note | Live tests 15.3-15.5 were not rerun by the reviewer because they touch the NAS; judged from recorded blocks | evidence: item.md:156-332
note | Get-LocalGitLeg and Do-GitSyncFf lack update-index refresh; outside Contract | evidence: script/synology-agent-script.ps1:679 and :832
note | b7efae29 squashed away by upstream sync, kept only as a local object and in item records | evidence: item.md:3715-3737
note | Skill USER-PROMPT.md not appended: basis is a command-generated instruction | evidence: item.md:43-51
```

Verdict: PASS (round 3, all 20 questions yes)
Script output (exit 0): PASS: round 3, all 20 questions yes; go on to the closeout (project-run SKILL section 9)
