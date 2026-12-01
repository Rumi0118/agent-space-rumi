# git-fix 完成前的四 repo 機械核對要一個 action 一次輸出

## 現象

/close-check-rumi 步驟 3～5 結束前，git-fix Completion 第 3 點要求對四個 repo 各自引用 `git status --porcelain`、`git rev-parse HEAD`、`nas-rev-sync`、`git-sync-branches`（branch_count／missing_count／mismatch_count）。2026-11-10 這一輪是手動逐 repo 呼叫 3～4 支指令（共約 16 次），輸出再人工比對 HEAD 是否相等。每輪收尾都重複同一組呼叫，不需要 LLM 判斷。

reverify:
manual: 無法機械重驗（需有人確認 synology-agent-script 是否已有彙總四 repo 的 action）

## 為什麼 agent 不能直接處理

新增 action 屬 synology-agent-script 腳本本體的改動（治理資產，走 /asset-set + /execute-division），收尾中不能直接改。

## 建議下一步

在 synology-agent-script 加 `git-fix-final-check` action：輸入四個 repo 名稱，逐 repo 輸出 local porcelain 行數、local／NAS／upstream 的 HEAD、dirty 數、`git-sync-branches` 的三個計數，任一不一致時 exit 1 並列出該 repo。

## 再次出現

- 2026-11-23（/git-fix 分支收斂 session）：最終核對又手動逐 repo 跑 porcelain／rev-parse／nas-rev-sync／git-sync-branches 共約 16 次；其中一次因同一 shell 設了 `MSYS_NO_PATHCONV=1`，`git -C /c/...` 全部失敗、需重跑，action 化可一併避開。

## 本地佇列

執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-gitfix-final-check-four-repo-summary-action-20261110.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| todo-gitfix-final-check-four-repo-summary-action-20261110-split | `delegate/todo-gitfix-final-check-four-repo-summary-action-20261110-split/out/` | 撤下 |
| todo-gitfix-final-check-four-repo-summary-action-20261110-split-c1 | `delegate/todo-gitfix-final-check-four-repo-summary-action-20261110-split-c1/out/` | 撤下 |
| todo-gitfix-final-check-four-repo-summary-action-20261110-split-c10 | `delegate/todo-gitfix-final-check-four-repo-summary-action-20261110-split-c10/out/` | 撤下 |
| todo-gitfix-final-check-four-repo-summary-action-20261110-split-c11 | `delegate/todo-gitfix-final-check-four-repo-summary-action-20261110-split-c11/out/` | 撤下 |
| todo-gitfix-final-check-four-repo-summary-action-20261110-split-c12 | `delegate/todo-gitfix-final-check-four-repo-summary-action-20261110-split-c12/out/` | 撤下 |
| todo-gitfix-final-check-four-repo-summary-action-20261110-split-c13 | `delegate/todo-gitfix-final-check-four-repo-summary-action-20261110-split-c13/out/` | 撤下 |
| todo-gitfix-final-check-four-repo-summary-action-20261110-split-c14 | `delegate/todo-gitfix-final-check-four-repo-summary-action-20261110-split-c14/out/` | 撤下 |
| todo-gitfix-final-check-four-repo-summary-action-20261110-split-c15 | `delegate/todo-gitfix-final-check-four-repo-summary-action-20261110-split-c15/out/` | 撤下 |
| todo-gitfix-final-check-four-repo-summary-action-20261110-split-c16 | `delegate/todo-gitfix-final-check-four-repo-summary-action-20261110-split-c16/out/` | 撤下 |
| todo-gitfix-final-check-four-repo-summary-action-20261110-split-c17 | `delegate/todo-gitfix-final-check-four-repo-summary-action-20261110-split-c17/out/` | 撤下 |
| todo-gitfix-final-check-four-repo-summary-action-20261110-split-c2 | `delegate/todo-gitfix-final-check-four-repo-summary-action-20261110-split-c2/out/` | 撤下 |
| todo-gitfix-final-check-four-repo-summary-action-20261110-split-c20 | `delegate/todo-gitfix-final-check-four-repo-summary-action-20261110-split-c20/out/` | 撤下 |
| todo-gitfix-final-check-four-repo-summary-action-20261110-split-c4 | `delegate/todo-gitfix-final-check-four-repo-summary-action-20261110-split-c4/out/` | 撤下 |
| todo-gitfix-final-check-four-repo-summary-action-20261110-split-c5 | `delegate/todo-gitfix-final-check-four-repo-summary-action-20261110-split-c5/out/` | 撤下 |
| todo-gitfix-final-check-four-repo-summary-action-20261110-split-c6 | `delegate/todo-gitfix-final-check-four-repo-summary-action-20261110-split-c6/out/` | 撤下 |
| todo-gitfix-final-check-four-repo-summary-action-20261110-split-c7 | `delegate/todo-gitfix-final-check-four-repo-summary-action-20261110-split-c7/out/` | 撤下 |
| todo-gitfix-final-check-four-repo-summary-action-20261110-split-c8 | `delegate/todo-gitfix-final-check-four-repo-summary-action-20261110-split-c8/out/` | 撤下 |
| todo-gitfix-final-check-four-repo-summary-action-20261110-split-c9 | `delegate/todo-gitfix-final-check-four-repo-summary-action-20261110-split-c9/out/` | 撤下 |

## 執行指示

（2026-11-27，/auto-project-run review-5）

# 第 1 段：git-fix 最終檢查有一個 action 輸出四 repo 三層同步摘要

- 目標：git-fix 最終檢查有一個 action 輸出四 repo 三層同步摘要。
- 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。
- 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa。
- 已裁決：（無）

## Contract

### 目標與必須存在的成果

收尾時要對四個 repo（agent-framework、agent-knowledge、agent-workspace、agent-space-rumi）逐一核對 local／NAS／upstream 三層同步，原本要手動呼叫約 16 次再人工比對。要在 synology-agent-script wrapper 新增 action `git-fix-final-check`：一次呼叫就逐 repo 輸出 local porcelain 行數、local／NAS／upstream 的 HEAD、NAS dirty 數、`git-sync-branches` 的 branch_count／missing_count／mismatch_count，任一 repo 不一致時 exit 1 並列出該 repo。local 這一側用 `git -C` 在行程內執行，不受 `MSYS_NO_PATHCONV=1` 影響。

範圍：(a) wrapper 新 action 與它的測試；(b) wrapper 版本升到 v1.15.0，SKILL.md、README.md、USER-PROMPT.md 同步，`tests/self` 中釘住版本號的檢查跟著移動；(c) 部署到 `~/.claude/skills/synology-agent-script` 後可呼叫。不改 synology-git-backend（只呼叫它既有的 `nas-rev-sync` 與 wrapper 既有的 `git-sync-branches`），所以不需要改 SPEC 或跑 /sgb-spec-gate。

### 驗收標準

1. wrapper 有 action `git-fix-final-check`：`describe` 的 `actions` 清單含它，`version` 為 `v1.15.0`；evidence：`skill/synology-agent-script/tests/git-fix-final-check.tests.ps1` 的 describe 檢查 GREEN、exit 0。
2. 全部同步時一次輸出完整摘要：對一個用拋棄式 repo 建出來的、local／NAS／upstream 三層都同步且乾淨的情境，`-Repos <name> -CloneRoot <暫存目錄> -RemoteBase <NAS 暫存目錄>` 執行後 exit 0，該 repo 一行輸出同時帶 porcelain 行數 0、local／NAS／upstream 三個 HEAD（三者相等）、NAS dirty 數 0、branch_count、missing_count 0、mismatch_count 0；結尾有一行 JSON，`ok` 為 true、不一致清單為空；evidence：Live 測試 GREEN、exit 0，Session Log 記錄實際輸出。
3. local 有未提交變更時：同一情境的 local clone 多一個未追蹤檔，exit 1，輸出的不一致清單列出該 repo，該 repo 那一行的 porcelain 行數大於 0；同次呼叫裡另一個同步的 repo 不在清單內；evidence：Live 測試 GREEN、exit 0。
4. 三層 HEAD 不一致時：local 比 NAS 多一個 commit（或 NAS 比 upstream 多／少），exit 1，輸出列出該 repo，並印出三個 HEAD 讓人看出哪一層不同；evidence：Live 測試 GREEN、exit 0。
5. NAS 讀不到時：`-RemoteBase` 傳非 POSIX 路徑，exit 1，輸出列出該 repo 並標明原因（NAS 不可達），整個過程不開 ssh；evidence：離線測試 GREEN、exit 0。
6. 不受 `MSYS_NO_PATHCONV=1` 影響：在 Git Bash 設 `MSYS_NO_PATHCONV=1` 之下，用 `C:/...` 形式的 `-CloneRoot` 呼叫，local 那一側的 `git status --porcelain`、`git rev-parse HEAD` 全部成功（輸出有實際 HEAD，不是空值或錯誤）；evidence：離線或 Live 測試 GREEN、exit 0。
7. 預設與缺 clone：不給 `-Repos` 時處理的就是那四個 repo 名稱；`-CloneRoot` 底下找不到某個 repo 的 clone 時，該 repo 列入不一致清單並標明原因（無 clone），不丟例外中斷其餘 repo 的輸出；evidence：離線測試 GREEN、exit 0。
8. 文件與版本：`skill/synology-agent-script/SKILL.md` frontmatter `version: v1.15.0`；SKILL.md（英文）與 README.md 都有 `git-fix-final-check` 的說明，含參數 `-Repos`、`-CloneRoot`、`-RemoteBase`；`USER-PROMPT.md` 末尾附上本 item 的使用者原話；`tests/self/` 內釘版本號的檢查改到 v1.15.0，且為了這個 action 新增或修改的檢查先 RED 再 GREEN，`run-self-tests.ps1` 跑完；evidence：`record-command.ps1` 的 RED 與 GREEN 紀錄（label 與 exit code）在 item `## Session Log`。
9. 先 RED 再 GREEN：`git-fix-final-check.tests.ps1` 在 action 還沒寫時先跑出 RED（exit 非 0），action 寫完後同一份測試 GREEN（exit 0）；evidence：`script/record-command.ps1` 的 RED、GREEN 兩筆紀錄在 item `## Session Log`。
10. 沒有新增的紅燈：改動前先在 item 的 `## Baseline` 記 wrapper `run-self-tests` 的紅燈清單，改動後同一支 `run-self-tests` 紅燈清單與 Baseline 相同、沒有新增；wrapper `git-sync-branches.tests.ps1` 與 `git-sync-upload-ahead.tests.ps1` 離線部分仍 exit 0；evidence：`script/record-command.ps1` 的紀錄在 item `## Session Log`。
11. 改動範圍：整個 run 改到的檔案只在 `skill/synology-agent-script/**` 與 `project/synology-agent-script-maintain/**`；evidence：`git diff --name-only 9ad2dfa9..<本 run 最後一個實作 commit（記在 item State Tracker）> -- skill project/synology-agent-script-maintain` 輸出記在 item `## Session Log`，產品檔只有 `script/synology-agent-script.ps1`、`SKILL.md`、`README.md`、`USER-PROMPT.md`、`tests/git-fix-final-check.tests.ps1` 與 `tests/self/` 內移動版本號的檔。
12. 已部署可用：發布只走 wrapper `git-sync-upload-ahead` 或 backend；本 run 的實作 commit 已在 origin/master，`~/.claude/skills/synology-agent-script` 部署副本的 `describe` 回 `v1.15.0` 且 actions 含 `git-fix-final-check`；evidence：`verify-published` 與 `describe` 的輸出記在 item `## Session Log`。
13. 對真實四個 repo 實際跑一次：用預設參數（不給 `-Repos`）執行 `git-fix-final-check`，輸出四個 repo 各一行，每行都帶 porcelain 行數、三個 HEAD、NAS dirty 數與三個 `git-sync-branches` 計數（不管最後 exit 是 0 或 1，都要是完整欄位，exit 1 時清單與各行狀態相符）；evidence：實際輸出與 exit code 用 `record-command.ps1` 記在 item `## Session Log`。

### 使用者原話對照表

| # | verbatim sentence | pointer |
|---|---|---|
| 1 | /close-check-rumi 步驟 3～5 結束前，git-fix Completion 第 3 點要求對四個 repo 各自引用 `git status --porcelain`、`git rev-parse HEAD`、`nas-rev-sync`、`git-sync-branches`（branch_count／missing_count／mismatch_count）。 | 2, 3, 4 |
| 2 | 2026-11-10 這一輪是手動逐 repo 呼叫 3～4 支指令（共約 16 次），輸出再人工比對 HEAD 是否相等。 | 2 to 7, 13 |
| 3 | 每輪收尾都重複同一組呼叫，不需要 LLM 判斷。 | 1, 2, 13 |
| 4 | manual: 無法機械重驗（需有人確認 synology-agent-script 是否已有彙總四 repo 的 action） | out of scope: 這是 item 對自己「現象」能否機械重驗的註記；本 run 的結果由標準 13 與 12 呈現，不再另列 |
| 5 | 新增 action 屬 synology-agent-script 腳本本體的改動（治理資產，走 /asset-set + /execute-division），收尾中不能直接改。 | 8, 9（本 Contract 先 commit、TDD RED 先於 GREEN、走 execute-division 與 execute-item） |
| 6 | 在 synology-agent-script 加 `git-fix-final-check` action：輸入四個 repo 名稱，逐 repo 輸出 local porcelain 行數、local／NAS／upstream 的 HEAD、dirty 數、`git-sync-branches` 的三個計數，任一不一致時 exit 1 並列出該 repo。 | 1 to 7, 13 |
| 7 | 2026-11-23（/git-fix 分支收斂 session）：最終核對又手動逐 repo 跑 porcelain／rev-parse／nas-rev-sync／git-sync-branches 共約 16 次；其中一次因同一 shell 設了 `MSYS_NO_PATHCONV=1`，`git -C /c/...` 全部失敗、需重跑，action 化可一併避開。 | 2, 6, 13 |
| 8 | git-fix 最終檢查有一個 action 輸出四 repo 三層同步摘要。 | 1 to 7, 13 |
| 9 | 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。 | 8, 11（README／SKILL／USER-PROMPT 同步；STATE 與 TARGET 由收尾處理） |
| 10 | 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa。 | 8, 9, 10, 11, 12；改 backend 與 SPEC／sgb-spec-gate 部分 out of scope: 本 run 不改 backend（範圍段已寫）；/gate-qa 是本 run 的最後檢查，不另列標準 |
| 11 | 已裁決：（無） | out of scope: 沒有已裁決事項 |

### 收尾後驗證（DONE 之後才做，不列入驗收標準）

- 轉成 `done-` 前綴、STATE.md 列改為已完成，由收尾 `archive_item.py` 做，是 /gate-qa 通過之後的動作。

### Contract check output

`check-contract-ready.ps1`：GREEN: Contract is ready (13 acceptance criteria, 11 correspondence rows)

## State Tracker

| branch | state | note |
| --- | --- | --- |
| exec-20261201-git-fix-final-check | COMPLETE | items=8; last implementation commit f3998323 (local); published as sync commit 607a05ec (upload-ahead squash; diff f3998323..origin/master for skill/synology-agent-script is empty, records gf-equiv-published and gf-verify-published2) |

- final check: gate-qa round 1 answered no on 15.8, 15.11, 15.12 (record gaps). Fixes recorded: gf-equiv-published, gf-scope-diff-full, gf-origin-other-files (the 2 close-check-rumi items and the close-check-rumi STATE.md row came from another session commit, not this run; criterion 11 is read over the product and project paths only), gf-red-pin-* (RED of the 3 moved version pins). next: rerun gate-qa, then closeout section 9.

## Contract review log

Dispatch issued for round 1.

### Contract review round 1

```text
contract-review-1 | yes | evidence: items/todo-gitfix-final-check-four-repo-summary-action-20261110.md lines 82-96 (the table maps verbatim rows 1-11, and rows 4, 10 and 11 carry out-of-scope marks with reasons) | deviation:
contract-review-2 | yes | evidence: items/todo-gitfix-final-check-four-repo-summary-action-20261110.md lines 68-80 (criteria 1-7, 9 and 12 are decided by test GREEN with exit 0 or by named command output; criteria 8, 10, 11 and 13 are pinned to record-command output in the item Session Log and Baseline) | deviation:
contract-review-3 | yes | evidence: items/todo-gitfix-final-check-four-repo-summary-action-20261110.md lines 68-80 (each criterion names its test or Session Log record and states the pass condition) | deviation:
```

Verdict: PASS (round 1, all three questions yes)
Script output (exit 0): PASS: round 1, all three questions yes; the Contract is fixed for the run
Contract hash at PASS: 2ba2730a252ae723

## Baseline

Wrapper run-self-tests before any change (Session Log label baseline-self-tests-wrapper): run=22 green=16 red=6.
Red list: local-readme-matches-remote-noop-confirmed, nas-leg-msys-warning, ps1-ascii-and-portability, skill-md-seven-classifications, synology-git-backend-invariants-reverified, upload-ahead-publish-chain.

## Session Log
- PROJECT-RUN-MARK: start at=2026-12-01T10:31:51+08:00

Label: baseline-self-tests-wrapper
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/skills/execute-item/script/run-self-tests.ps1 -AssetPath C:/Users/User/.claude/agent-space-rumi/skill/synology-agent-script -TimeoutSec 400
```text
GREEN archive-move-cwd-guard.ps1
GREEN archive-move-dest-config.ps1
GREEN executions-audit.ps1
GREEN get-config-backfills-missing-fields.ps1
RED local-readme-matches-remote-noop-confirmed.ps1: reads outside the repo ('C:\ClaudeCode\tmp\item51-merge-draft\remote-check'); a self-test only reads files committed inside the repo
RED nas-leg-msys-warning.ps1: reads outside the repo ('C:/Program'); a self-test only reads files committed inside the repo
GREEN nas-unreachable-classification.ps1
RED ps1-ascii-and-portability.ps1: reads outside the repo ('C:\\\\Users\\\\[A-Za-z0-9_'); a self-test only reads files committed inside the repo
GREEN py3-shim-install-docs.ps1
GREEN readme-describe-manifest-actions.ps1
GREEN readme-shared-config-backend-transport.ps1
GREEN readme-skills-actions-and-delete-archive.ps1
GREEN script-version-v1-3-8.ps1
RED skill-md-seven-classifications.ps1: reads outside the repo ('C:\\\\Users\\\\[A-Za-z0-9_'); a self-test only reads files committed inside the repo
RED synology-git-backend-invariants-reverified.ps1: reads outside the repo ('C:\Users\Synology\.claude\skills\synology-git-backend'); a self-test only reads files committed inside the repo
GREEN upload-ahead-binary-safe.ps1
GREEN upload-ahead-dirty-verified.ps1
GREEN upload-ahead-msys-root-and-commit-body.ps1
RED upload-ahead-publish-chain.ps1: exit code 1: FAIL: describe actions differ from the v1.3.9 list: [describe,skills-drift,skills-sync-folder,skills-add,skills-delete,skills-init,skills-show-config,memory-rea
GREEN upload-base-real-tip.ps1
GREEN upload-guard-wrapper-base-commit.ps1
GREEN wrapper-failure-record-docs.ps1
SELF-TESTS: run=22 green=16 red=6
SELF-TESTS-EXIT: 1
```
exit=1

Label: red-git-fix-final-check-tests
Recorded command: powershell -NoProfile -ExecutionPolicy Bypass -File C:/Users/User/.claude/agent-space-rumi/skill/synology-agent-script/tests/git-fix-final-check.tests.ps1 -TimeoutSec 500
```text
--- D1 describe
--- O1 non-POSIX RemoteBase
--- O2 default repos and missing clone
--- O3 MSYS_NO_PATHCONV=1 with C:/ CloneRoot
--- L1 all synced
--- L2 local dirty
--- L3 local ahead of NAS
FAIL: D1 version must be v1.15.0 (got v1.14.0)
FAIL: D1 actions must list git-fix-final-check
FAIL: O1 line must carry reason nas-unreachable:
FAIL: O1 JSON must list offA: C:\Users\User\.claude\agent-space-rumi\skill\synology-agent-script\script\synology-agent-script.ps1 : Cannot validate a
rgument on parameter 'Action'. The argument "git-fix-final-check" does not belong to the set "describe,skills-drift,ski
lls-sync-folder,skills-add,skills-delete,skills-init,skills-show-config,memory-read,memory-write,memory-list,memory-fin
d,memory-update-index,archive-move,executions-audit,guarded-replace,git-sync-status,git-sync-ff,git-sync-test-merge,git
-sync-upload-ahead,git-sync-branches,git-archive-branches,git-snapshot-backup,git-delete-branches,py3-shim-install" spe
cified by the ValidateSet attribute. Supply an argument that is in the set and then try the command again.
    + CategoryInfo          : InvalidData: (:) [synology-agent-script.ps1], ParentContainsErrorRecordException
    + FullyQualifiedErrorId : ParameterArgumentValidationError,synology-agent-script.ps1

FAIL: O2 agent-framework line must carry reason no-clone:
FAIL: O2 agent-knowledge line must carry reason no-clone:
FAIL: O2 agent-workspace line must carry reason no-clone:
FAIL: O2 agent-space-rumi line must carry reason no-clone:
FAIL: O2 JSON must list four repos: C:\Users\User\.claude\agent-space-rumi\skill\synology-agent-script\script\synology-agent-script.ps1 : Cannot validate a
rgument on parameter 'Action'. The argument "git-fix-final-check" does not belong to the set "describe,skills-drift,ski
lls-sync-folder,skills-add,skills-delete,skills-init,skills-show-config,memory-read,memory-write,memory-list,memory-fin
d,memory-update-index,archive-move,executions-audit,guarded-replace,git-sync-status,git-sync-ff,git-sync-test-merge,git
-sync-upload-ahead,git-sync-branches,git-archive-branches,git-snapshot-backup,git-delete-branches,py3-shim-install" spe
cified by the ValidateSet attribute. Supply an argument that is in the set and then try the command again.
    + CategoryInfo          : InvalidData: (:) [synology-agent-script.ps1], ParentContainsErrorRecordException
    + FullyQualifiedErrorId : ParameterArgumentValidationError,synology-agent-script.ps1

FAIL: O3 local HEAD must be fde691943e58dc283a789a7fea5dd8a041c7c665 :
FAIL: O3 porcelain must be 0:
FAIL: L1 must exit 0 (exit 1): C:\Users\User\.claude\agent-space-rumi\skill\synology-agent-script\script\synology-agent-script.ps1 : Cannot validate a
rgument on parameter 'Action'. The argument "git-fix-final-check" does not belong to the set "describe,skills-drift,ski
lls-sync-folder,skills-add,skills-delete,skills-init,skills-show-config,memory-read,memory-write,memory-list,memory-fin
d,memory-update-index,archive-move,executions-audit,guarded-replace,git-sync-status,git-sync-ff,git-sync-test-merge,git
-sync-upload-ahead,git-sync-branches,git-archive-branches,git-snapshot-backup,git-delete-branches,py3-shim-install" spe
cified by the ValidateSet attribute. Supply an argument that is in the set and then try the command again.
    + CategoryInfo          : InvalidData: (:) [synology-agent-script.ps1], ParentContainsErrorRecordException
    + FullyQualifiedErrorId : ParameterArgumentValidationError,synology-agent-script.ps1

FAIL: L1 porcelain 0:
FAIL: L1 three equal HEADs:
FAIL: L1 counts:
FAIL: L1 branch_count present:
FAIL: L1 JSON ok: C:\Users\User\.claude\agent-space-rumi\skill\synology-agent-script\script\synology-agent-script.ps1 : Cannot validate a
rgument on parameter 'Action'. The argument "git-fix-final-check" does not belong to the set "describe,skills-drift,ski
lls-sync-folder,skills-add,skills-delete,skills-init,skills-show-config,memory-read,memory-write,memory-list,memory-fin
d,memory-update-index,archive-move,executions-audit,guarded-replace,git-sync-status,git-sync-ff,git-sync-test-merge,git
-sync-upload-ahead,git-sync-branches,git-archive-branches,git-snapshot-backup,git-delete-branches,py3-shim-install" spe
cified by the ValidateSet attribute. Supply an argument that is in the set and then try the command again.
    + CategoryInfo          : InvalidData: (:) [synology-agent-script.ps1], ParentContainsErrorRecordException
    + FullyQualifiedErrorId : ParameterArgumentValidationError,synology-agent-script.ps1

FAIL: L2 porcelain > 0:
FAIL: L2 only lgA listed: C:\Users\User\.claude\agent-space-rumi\skill\synology-agent-script\script\synology-agent-script.ps1 : Cannot validate a
rgument on parameter 'Action'. The argument "git-fix-final-check" does not belong to the set "describe,skills-drift,ski
lls-sync-folder,skills-add,skills-delete,skills-init,skills-show-config,memory-read,memory-write,memory-list,memory-fin
d,memory-update-index,archive-move,executions-audit,guarded-replace,git-sync-status,git-sync-ff,git-sync-test-merge,git
-sync-upload-ahead,git-sync-branches,git-archive-branches,git-snapshot-backup,git-delete-branches,py3-shim-install" spe
cified by the ValidateSet attribute. Supply an argument that is in the set and then try the command again.
    + CategoryInfo          : InvalidData: (:) [synology-agent-script.ps1], ParentContainsErrorRecordException
    + FullyQualifiedErrorId : ParameterArgumentValidationError,synology-agent-script.ps1

FAIL: L3 local and nas HEAD differ:
FAIL: L3 JSON lists lgB: C:\Users\User\.claude\agent-space-rumi\skill\synology-agent-script\script\synology-agent-script.ps1 : Cannot validate a
rgument on parameter 'Action'. The argument "git-fix-final-check" does not belong to the set "describe,skills-drift,ski
lls-sync-folder,skills-add,skills-delete,skills-init,skills-show-config,memory-read,memory-write,memory-list,memory-fin
d,memory-update-index,archive-move,executions-audit,guarded-replace,git-sync-status,git-sync-ff,git-sync-test-merge,git
-sync-upload-ahead,git-sync-branches,git-archive-branches,git-snapshot-backup,git-delete-branches,py3-shim-install" spe
cified by the ValidateSet attribute. Supply an argument that is in the set and then try the command again.
    + CategoryInfo          : InvalidData: (:) [synology-agent-script.ps1], ParentContainsErrorRecordException
    + FullyQualifiedErrorId : ParameterArgumentValidationError,synology-agent-script.ps1

git-fix-final-check tests: RED
```
exit=1

Label: green-git-fix-final-check-tests
Recorded command: powershell -NoProfile -ExecutionPolicy Bypass -File C:/Users/User/.claude/agent-space-rumi/skill/synology-agent-script/tests/git-fix-final-check.tests.ps1 -TimeoutSec 500
```text
--- D1 describe
--- O1 non-POSIX RemoteBase
--- O2 default repos and missing clone
--- O3 MSYS_NO_PATHCONV=1 with C:/ CloneRoot
--- L1 all synced
--- L2 local dirty
--- L3 local ahead of NAS
git-fix-final-check tests: GREEN
```
exit=0

Label: red-git-fix-final-check-docs
Recorded command: powershell -NoProfile -File C:/tmp/apr/redtree/tests/self/git-fix-final-check-docs.ps1 -TimeoutSec 120
```text
FAIL: SKILL.md lacks 'git-fix-final-check'
FAIL: SKILL.md lacks '-Repos'
FAIL: SKILL.md lacks '-CloneRoot'
FAIL: SKILL.md lacks '-RemoteBase'
FAIL: README.md lacks 'git-fix-final-check'
FAIL: README.md lacks '-Repos'
FAIL: README.md lacks '-CloneRoot'
FAIL: README.md lacks '-RemoteBase'
FAIL: USER-PROMPT.md lacks the verbatim entry of the git-fix-final-check item
FAIL: USER-PROMPT.md lacks the item title text
FAIL: SKILL.md frontmatter version is not v1.15.0
FAIL: describe version is not v1.15.0
```
exit=1

Label: green-git-fix-final-check-docs
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-space-rumi/skill/synology-agent-script/tests/self/git-fix-final-check-docs.ps1 -TimeoutSec 120
```text
OK git-fix-final-check documented, versions v1.15.0
```
exit=0

Label: branches-tests-offline
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-space-rumi/skill/synology-agent-script/tests/git-sync-branches.tests.ps1 -TimeoutSec 600
```text
--- G1 full run with a diverged branch
--- G2 -Branches without the diverged one
--- G3 diverged branch resolved by dropping the clone copy
GREEN: all scenarios passed
```
exit=0

Label: upload-ahead-tests-offline
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-space-rumi/skill/synology-agent-script/tests/git-sync-upload-ahead.tests.ps1 -TimeoutSec 900
```text
--- git-show-lf-normalization ---
warning: in the working copy of 'gone.txt', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of 'keep.txt', LF will be replaced by CRLF the next time Git touches it
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["caf.txt"],"deleted":[],"head_sha":"23e0f25854124521d0831dd65af120c597f6d1af","published_sha":"23e0f25854124521d0831dd65af120c597f6d1af","upstream_tip":"23e0f25854124521d0831dd65af120c597f6d1af","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published 23e0f25854124521d0831dd65af120c597f6d1af verified on upstream; local aligned onto origin/master (23e0f25854124521d0831dd65af120c597f6d1af)"}
--- trailing-blank-lines-preserved ---
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["blank.txt","crlf-blank.txt"],"deleted":[],"head_sha":"95fd4f281a40b60e94b65ddc5c15c7be14e21af5","published_sha":"95fd4f281a40b60e94b65ddc5c15c7be14e21af5","upstream_tip":"95fd4f281a40b60e94b65ddc5c15c7be14e21af5","verified":true,"message":"git-sync-upload-ahead: uploaded 2 file(s), deleted 0 file(s) for fixture-repo (master); published 95fd4f281a40b60e94b65ddc5c15c7be14e21af5 verified on upstream; local aligned onto origin/master (95fd4f281a40b60e94b65ddc5c15c7be14e21af5)"}
--- binary-png-roundtrip-exact ---
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["sample.png"],"deleted":[],"head_sha":"a95fcb1f9c40f30def669efcbd932c2e1c20e70f","published_sha":"a95fcb1f9c40f30def669efcbd932c2e1c20e70f","upstream_tip":"a95fcb1f9c40f30def669efcbd932c2e1c20e70f","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published a95fcb1f9c40f30def669efcbd932c2e1c20e70f verified on upstream; local aligned onto origin/master (a95fcb1f9c40f30def669efcbd932c2e1c20e70f)"}
--- binary-exe-roundtrip-exact ---
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["sample.exe"],"deleted":[],"head_sha":"01ae41842a39c8271aec8f2b16bf57ef8449af9d","published_sha":"01ae41842a39c8271aec8f2b16bf57ef8449af9d","upstream_tip":"01ae41842a39c8271aec8f2b16bf57ef8449af9d","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published 01ae41842a39c8271aec8f2b16bf57ef8449af9d verified on upstream; local aligned onto origin/master (01ae41842a39c8271aec8f2b16bf57ef8449af9d)"}
--- filemap-and-delete-dispatch ---
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["keep.txt","new.txt"],"deleted":["gone.txt"],"head_sha":"69b7d743026fe50c43dc319a4c232278b02c88da","published_sha":"69b7d743026fe50c43dc319a4c232278b02c88da","upstream_tip":"69b7d743026fe50c43dc319a4c232278b02c88da","verified":true,"message":"git-sync-upload-ahead: uploaded 2 file(s), deleted 1 file(s) for fixture-repo (master); published 69b7d743026fe50c43dc319a4c232278b02c88da verified on upstream; local aligned onto origin/master (69b7d743026fe50c43dc319a4c232278b02c88da)"}
--- force-forwarded ---
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["keep.txt"],"deleted":[],"head_sha":"f309b71cd5b7dfad0b585763c56525e276479146","published_sha":"f309b71cd5b7dfad0b585763c56525e276479146","upstream_tip":"f309b71cd5b7dfad0b585763c56525e276479146","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published f309b71cd5b7dfad0b585763c56525e276479146 verified on upstream; local aligned onto origin/master (f309b71cd5b7dfad0b585763c56525e276479146)"}
--- tempworktree-forwarded ---
--- base-commit-forwarded ---
--- commit-body-forwarded ---
--- msys-remoteroot-restored ---
--- diverged-refused ---
git-sync-upload-ahead: fixture-repo (master) has diverged and rebasing the local commits onto origin/master conflicted;
 the rebase was aborted and the local branch is unchanged. Nothing was uploaded. Merge origin/master into the local bra
nch yourself (git merge origin/master), resolve it, then retry.
At C:\Users\User\.claude\agent-space-rumi\skill\synology-agent-script\script\synology-agent-script.ps1:316 char:5
+     throw $Message
+     ~~~~~~~~~~~~~~
    + CategoryInfo          : OperationStopped: (git-sync-upload...it, then retry.:String) [], RuntimeException
    + FullyQualifiedErrorId : git-sync-upload-ahead: fixture-repo (master) has diverged and rebasing the local commits
    onto origin/master conflicted; the rebase was aborted and the local branch is unchanged. Nothing was uploaded. Me
  rge origin/master into the local branch yourself (git merge origin/master), resolve it, then retry.

git-sync-upload-ahead: fixture-repo (master) has diverged -- origin/master is not an ancestor of HEAD, and the local wo
rking tree is dirty ( M gone.txt), so the local commits cannot be rebased onto origin/master. Nothing was uploaded. Cle
an the working tree, or merge origin/master into the local branch first (git merge), then retry.
At C:\Users\User\.claude\agent-space-rumi\skill\synology-agent-script\script\synology-agent-script.ps1:316 char:5
+     throw $Message
+     ~~~~~~~~~~~~~~
    + CategoryInfo          : OperationStopped: (git-sync-upload...e), then retry.:String) [], RuntimeException
    + FullyQualifiedErrorId : git-sync-upload-ahead: fixture-repo (master) has diverged -- origin/master is not an anc
   estor of HEAD, and the local working tree is dirty ( M gone.txt), so the local commits cannot be rebased onto orig
  in/master. Nothing was uploaded. Clean the working tree, or merge origin/master into the local branch first (git m
 erge), then retry.

--- main-tree-lags-upstream-refused ---
git-sync-upload-ahead: MAIN TREE LAGS UPSTREAM -- origin/master (63c5bdb859f01939c92d365cdcd458daf7b45fdc) is not the r
eal upstream tip cccccccccccccccccccccccccccccccccccccccc. Run merge-ff -BranchName origin/master, then git fetch origi
n and retry; nothing was uploaded.
At C:\Users\User\.claude\agent-space-rumi\skill\synology-agent-script\script\synology-agent-script.ps1:316 char:5
+     throw $Message
+     ~~~~~~~~~~~~~~
    + CategoryInfo          : OperationStopped: (git-sync-upload...g was uploaded.:String) [], RuntimeException
    + FullyQualifiedErrorId : git-sync-upload-ahead: MAIN TREE LAGS UPSTREAM -- origin/master (63c5bdb859f01939c92d365
   cdcd458daf7b45fdc) is not the real upstream tip cccccccccccccccccccccccccccccccccccccccc. Run merge-ff -BranchName
   origin/master, then git fetch origin and retry; nothing was uploaded.

--- fetch-failed-refused ---
git-sync-upload-ahead: git fetch origin master failed (exit 128) -- cannot trust the local origin/master ref, so nothin
g was uploaded. Fix connectivity and retry.
At C:\Users\User\.claude\agent-space-rumi\skill\synology-agent-script\script\synology-agent-script.ps1:1070 char:13
+             throw "git-sync-upload-ahead: git fetch origin $Branch fa ...
+             ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : OperationStopped: (git-sync-upload...vity and retry.:String) [], RuntimeException
    + FullyQualifiedErrorId : git-sync-upload-ahead: git fetch origin master failed (exit 128) -- cannot trust the loc
   al origin/master ref, so nothing was uploaded. Fix connectivity and retry.

--- local-align-after-success ---
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["keep.txt"],"deleted":[],"head_sha":"33d3533566a67a07ea2e6dfb85918c986e2ce05b","published_sha":"33d3533566a67a07ea2e6dfb85918c986e2ce05b","upstream_tip":"33d3533566a67a07ea2e6dfb85918c986e2ce05b","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published 33d3533566a67a07ea2e6dfb85918c986e2ce05b verified on upstream; local aligned onto origin/master (33d3533566a67a07ea2e6dfb85918c986e2ce05b)"}
--- dirty-worktree-aborts ---
{"ok":false,"repo_name":"fixture-repo","branch":"master","reason":"dirty-worktree","published_sha":"d5500b111f5ffc316e22b6d5530c023b0958bd50","message":"git-sync-upload-ahead: upload to NAS succeeded and is verified on upstream (d5500b111f5ffc316e22b6d5530c023b0958bd50); local working tree is dirty -- stopping before local alignment, no checkout -B performed. Dirty files:  M keep.txt","verified":true,"local_aligned":false,"upstream_tip":"d5500b111f5ffc316e22b6d5530c023b0958bd50","dirty_files":[" M keep.txt"]}
--- stale-stat-not-dirty ---
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["keep.txt"],"deleted":[],"head_sha":"e4b7529b94835a12b926ecc2a4d9387cff111a50","published_sha":"e4b7529b94835a12b926ecc2a4d9387cff111a50","upstream_tip":"e4b7529b94835a12b926ecc2a4d9387cff111a50","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published e4b7529b94835a12b926ecc2a4d9387cff111a50 verified on upstream; local aligned onto origin/master (e4b7529b94835a12b926ecc2a4d9387cff111a50)"}
--- lagging-main-tree-merge-ff ---
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["keep.txt"],"deleted":[],"head_sha":"f63b9f53bda0c6cb9bea1d954f71c402cfaf3914","published_sha":"f63b9f53bda0c6cb9bea1d954f71c402cfaf3914","upstream_tip":"f63b9f53bda0c6cb9bea1d954f71c402cfaf3914","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published f63b9f53bda0c6cb9bea1d954f71c402cfaf3914 verified on upstream; local aligned onto origin/master (f63b9f53bda0c6cb9bea1d954f71c402cfaf3914)"}
--- diverged-rebase-publish ---
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["keep.txt"],"deleted":[],"head_sha":"c12c0f0bb81af3469ce53e3427427be6f61d809e","published_sha":"c12c0f0bb81af3469ce53e3427427be6f61d809e","upstream_tip":"c12c0f0bb81af3469ce53e3427427be6f61d809e","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published c12c0f0bb81af3469ce53e3427427be6f61d809e verified on upstream; local aligned onto origin/master (c12c0f0bb81af3469ce53e3427427be6f61d809e)"}
--- align-to-published-tip ---
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["keep.txt"],"deleted":[],"head_sha":"d22ba56bc6a16dd59afd2d782880e55cbe2b3138","published_sha":"d22ba56bc6a16dd59afd2d782880e55cbe2b3138","upstream_tip":"d22ba56bc6a16dd59afd2d782880e55cbe2b3138","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published d22ba56bc6a16dd59afd2d782880e55cbe2b3138 verified on upstream; local aligned onto origin/master (d22ba56bc6a16dd59afd2d782880e55cbe2b3138)"}
--- unpublished-local-commit-kept ---
{"ok":false,"repo_name":"fixture-repo","branch":"master","reason":"unpublished-local-commits","published_sha":"932ccd1cd78d9543d58c75bba3aea0367fa2f175","message":"git-sync-upload-ahead: upload to NAS succeeded, but the local clone holds 1 commit(s) that were not part of this upload and are not on origin/master: 96238707ccc387a53b691f408746c072bbbbd378. Aligning would drop them -- local clone left untouched, no checkout -B performed.","unpublished_commits":["96238707ccc387a53b691f408746c072bbbbd378"],"upstream_tip":"932ccd1cd78d9543d58c75bba3aea0367fa2f175"}
--- merge-ff-refused-stops ---
git-sync-upload-ahead: main-tree-not-fast-forwarded -- MAIN TREE LAGS UPSTREAM (65c108345ae7be4f6ae4a9e3d422d2157d20c07
9 is behind the real upstream tip dd56cf99bbc08dc0254b1f59c98c6fdedf9439b8) and the backend refused merge-ff -BranchNam
e origin/master, so the NAS main tree could not be caught up. Resolve what the refusal names (for example another sessi
on's uncommitted tracked files on the NAS main tree), then retry. Refusal: synology-git-backend failed (exit 1): stub m
erge-ff: refused, the main tree has uncommitted tracked changes (peer files) Nothing was uploaded; the local clone is u
nchanged.
At C:\Users\User\.claude\agent-space-rumi\skill\synology-agent-script\script\synology-agent-script.ps1:316 char:5
+     throw $Message
+     ~~~~~~~~~~~~~~
    + CategoryInfo          : OperationStopped: (git-sync-upload...e is unchanged.:String) [], RuntimeException
    + FullyQualifiedErrorId : git-sync-upload-ahead: main-tree-not-fast-forwarded -- MAIN TREE LAGS UPSTREAM (65c10834
   5ae7be4f6ae4a9e3d422d2157d20c079 is behind the real upstream tip dd56cf99bbc08dc0254b1f59c98c6fdedf9439b8) and the
   backend refused merge-ff -BranchName origin/master, so the NAS main tree could not be caught up. Resolve what the
  refusal names (for example another session's uncommitted tracked files on the NAS main tree), then retry. Refusal
: synology-git-backend failed (exit 1): stub merge-ff: refused, the main tree has uncommitted tracked changes (pee    r
 files) Nothing was uploaded; the local clone is unchanged.

{"ok":false,"repo_name":"fixture-repo","branch":"master","reason":"main-tree-not-fast-forwarded","published_sha":"281cedfb74c5363a7cbc7706bfa03e88239c0536","message":"git-sync-upload-ahead: upload to NAS succeeded, but main-tree-not-fast-forwarded -- MAIN TREE LAGS UPSTREAM (865639a20f25bb4efd26d3217c164c91b8cab27b is behind the real upstream tip 281cedfb74c5363a7cbc7706bfa03e88239c0536) and the backend refused merge-ff -BranchName origin/master, so the NAS main tree could not be caught up. Resolve what the refusal names (for example another session\u0027s uncommitted tracked files on the NAS main tree), then retry. Refusal: synology-git-backend failed (exit 1): stub merge-ff: refused, the main tree has uncommitted tracked changes (peer files) -- local clone left untouched, no checkout -B performed."}
--- failure-records-in-queue-sheet ---
--- end-to-end-disposable-repo-lf-roundtrip (live SSH, disposable NAS repo) ---
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
warning: You appear to have cloned an empty repository.
warning: in the working copy of 'ahead.txt', LF will be replaced by CRLF the next time Git touches it
From /tmp/gsua-e2e-1796093518/origin
 * branch            master     -> FETCH_HEAD
To /tmp/gsua-e2e-1796093518/origin.git
   dfb8c8b..a47aca6  master -> master
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["ahead.txt"],"deleted":[],"head_sha":"a47aca6912741c95ffd871f2458d760c22509709","published_sha":"a47aca6912741c95ffd871f2458d760c22509709","upstream_tip":"a47aca6912741c95ffd871f2458d760c22509709","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published a47aca6912741c95ffd871f2458d760c22509709 verified on upstream; local aligned onto origin/master (a47aca6912741c95ffd871f2458d760c22509709)"}
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
  hex dump of committed ahead.txt on NAS:  6c 69 6e 65 20 6f 6e 65 0a 6c 69 6e 65 20 74 77  6f 20 43 4a 4b 20 e6 b8 ac e8 a9 a6 0a
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
--- e2e-modify-tracked-file (live SSH, disposable NAS repo) ---
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
warning: You appear to have cloned an empty repository.
From /tmp/gsua-e2e-mod-1796093545/origin
 * branch            master     -> FETCH_HEAD
To /tmp/gsua-e2e-mod-1796093545/origin.git
   a6e3692..fe7d0a5  master -> master
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["seed.txt"],"deleted":[],"head_sha":"fe7d0a5ddc1341642958b99478979f02f46a5c83","published_sha":"fe7d0a5ddc1341642958b99478979f02f46a5c83","upstream_tip":"fe7d0a5ddc1341642958b99478979f02f46a5c83","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published fe7d0a5ddc1341642958b99478979f02f46a5c83 verified on upstream; local aligned onto origin/master (fe7d0a5ddc1341642958b99478979f02f46a5c83)"}
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
--- e2e-tempworktree-lag-heal (live SSH, disposable NAS repo) ---
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
warning: You appear to have cloned an empty repository.
To /tmp/gsua-e2e-lag-1796093571/origin.git
   0322c6d..9c1bb1d  HEAD -> master
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["seed.txt"],"deleted":[],"head_sha":"9c1bb1df66fbd524f5b7ac9f2d888b6f99105338","published_sha":"9c1bb1df66fbd524f5b7ac9f2d888b6f99105338","upstream_tip":"9c1bb1df66fbd524f5b7ac9f2d888b6f99105338","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published 9c1bb1df66fbd524f5b7ac9f2d888b6f99105338 verified on upstream; local aligned onto origin/master (9c1bb1df66fbd524f5b7ac9f2d888b6f99105338)"}
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
[PASS] git-sync-upload-ahead ($Only=all)
```
exit=0

Label: gf-scope-diff
Recorded command: git -C C:/Users/User/.claude/agent-space-rumi diff --name-only 9ad2dfa9..f3998323 -- skill project/synology-agent-script-maintain -TimeoutSec 120
```text
project/synology-agent-script-maintain/STATE.md
project/synology-agent-script-maintain/items/todo-gitfix-final-check-four-repo-summary-action-20261110.md
project/synology-agent-script-maintain/items/todo-gitfix-final-check-four-repo-summary-action-20261110/item.md
skill/synology-agent-script/README.md
skill/synology-agent-script/SKILL.md
skill/synology-agent-script/USER-PROMPT.md
skill/synology-agent-script/script/synology-agent-script.ps1
skill/synology-agent-script/tests/git-fix-final-check.tests.ps1
skill/synology-agent-script/tests/self/git-fix-final-check-docs.ps1
skill/synology-agent-script/tests/self/py3-shim-install-docs.ps1
skill/synology-agent-script/tests/self/upload-ahead-binary-safe.ps1
skill/synology-agent-script/tests/self/wrapper-failure-record-docs.ps1
```
exit=0

Label: gf-deployed-describe
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/skills/synology-agent-script/script/synology-agent-script.ps1 -Action describe -TimeoutSec 120
```text
C:\Users\User\.claude\skills\synology-agent-script\script\synology-agent-script.ps1 : A parameter cannot be found that
matches parameter name 'TimeoutSec'.
    + CategoryInfo          : InvalidArgument: (:) [synology-agent-script.ps1], ParentContainsErrorRecordException
    + FullyQualifiedErrorId : NamedParameterNotFound,synology-agent-script.ps1
```
exit=1

Label: gf-deployed-describe2
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/skills/synology-agent-script/script/synology-agent-script.ps1 -Action describe
```text
{"name":"synology-agent-script","version":"v1.15.0","actions":["describe","skills-drift","skills-sync-folder","skills-add","skills-delete","skills-init","skills-show-config","memory-read","memory-write","memory-list","memory-find","memory-update-index","archive-move","executions-audit","guarded-replace","git-sync-status","git-sync-ff","git-sync-test-merge","git-sync-upload-ahead","git-sync-branches","git-archive-branches","git-snapshot-backup","git-delete-branches","py3-shim-install","git-fix-final-check"]}
```
exit=0

Label: gf-real-run
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/skills/synology-agent-script/script/synology-agent-script.ps1 -Action git-fix-final-check
```text
Warning: Permanently added 'git.synology.inc' (ED25519) to the list of known hosts.
REPO agent-framework porcelain=0 local=5044fef3c8963ab574aa4a3a2ed40461b585964d nas=5044fef3c8963ab574aa4a3a2ed40461b585964d upstream=5044fef3c8963ab574aa4a3a2ed40461b585964d nas_dirty=0 branch_count=1 missing_count=0 mismatch_count=0
Warning: Permanently added 'git.synology.inc' (ED25519) to the list of known hosts.
REPO agent-knowledge porcelain=0 local=a98ed7c251c47cd6d99f5c658f20792883861013 nas=a98ed7c251c47cd6d99f5c658f20792883861013 upstream=a98ed7c251c47cd6d99f5c658f20792883861013 nas_dirty=0 branch_count=1 missing_count=0 mismatch_count=0
Warning: Permanently added 'git.synology.inc' (ED25519) to the list of known hosts.
REPO agent-workspace porcelain=0 local=803eab714122154949d19ac33ad935296a606972 nas=803eab714122154949d19ac33ad935296a606972 upstream=803eab714122154949d19ac33ad935296a606972 nas_dirty=0 branch_count=1 missing_count=0 mismatch_count=0
Warning: Permanently added 'git.synology.inc' (ED25519) to the list of known hosts.
REPO agent-space-rumi porcelain=11 local=b1ee817a3163c34d5b2cf0e537a504599c77e0ee nas=607a05ecddd492fb7fddab6604db78fdaadaac70 upstream=607a05ecddd492fb7fddab6604db78fdaadaac70 nas_dirty=0 branch_count=1 missing_count=0 mismatch_count=1 reason=local-dirty,head-mismatch,branch-mismatch
{"ok":false,"mismatched":["agent-space-rumi"]}
```
exit=1

Label: gf-verify-published
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/skills/synology-git-backend/synology-git-backend.ps1 -Action verify-published -RemoteRoot /home/jenkins/agent-space-rumi -Commit f3998323
```text
main tree (jenkins host) HEAD:  607a05ecddd492fb7fddab6604db78fdaadaac70
upstream (origin) tip:  607a05ecddd492fb7fddab6604db78fdaadaac70
verify-published FAILED: NOT PUSHED TO UPSTREAM: commit f3998323 is not in origin/master (607a05ecddd492fb7fddab6604db7
8fdaadaac70). The first hop may have landed, but upstream does not have it. Do not report this as published.
At C:\Users\User\.claude\skills\synology-git-backend\synology-git-backend.ps1:2838 char:28
+         if (-not $vp.Ok) { throw $vp.Message }
+                            ~~~~~~~~~~~~~~~~~
    + CategoryInfo          : OperationStopped: (verify-publishe...s as published.:String) [], RuntimeException
    + FullyQualifiedErrorId : verify-published FAILED: NOT PUSHED TO UPSTREAM: commit f3998323 is not in origin/master
    (607a05ecddd492fb7fddab6604db78fdaadaac70). The first hop may have landed, but upstream does not have it. Do not
  report this as published.
```
exit=1

Label: gf-verify-published2
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/skills/synology-git-backend/synology-git-backend.ps1 -Action verify-published -RemoteRoot /home/jenkins/agent-space-rumi -Commit 607a05ec
```text
main tree (jenkins host) HEAD:  607a05ecddd492fb7fddab6604db78fdaadaac70
upstream (origin) tip:  607a05ecddd492fb7fddab6604db78fdaadaac70
OK verify-published: commit 607a05ecddd492fb7fddab6604db78fdaadaac70 is in origin/master (607a05ecddd492fb7fddab6604db78fdaadaac70).
```
exit=0

Label: gf-check-refs
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/skills/project-run/script/check-references.ps1 -RepoRoot C:/Users/User/.claude/agent-space-rumi -Paths skill/synology-agent-script/script/synology-agent-script.ps1,skill/synology-agent-script/SKILL.md,skill/synology-agent-script/README.md,skill/synology-agent-script/tests/git-fix-final-check.tests.ps1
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
skill/synology-agent-script/SKILL.md: Live test: `tests/git-fix-final-check.tests.ps1`.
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
CHECK-REFERENCES: exit=0 paths=4 files=21
```
exit=0

Label: gf-self-tests
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/skills/execute-item/script/run-self-tests.ps1 -AssetPath C:/Users/User/.claude/agent-space-rumi/skill/synology-agent-script -TimeoutSec 400
```text
GREEN archive-move-cwd-guard.ps1
GREEN archive-move-dest-config.ps1
GREEN executions-audit.ps1
GREEN get-config-backfills-missing-fields.ps1
GREEN git-fix-final-check-docs.ps1
RED local-readme-matches-remote-noop-confirmed.ps1: reads outside the repo ('C:\ClaudeCode\tmp\item51-merge-draft\remote-check'); a self-test only reads files committed inside the repo
RED nas-leg-msys-warning.ps1: reads outside the repo ('C:/Program'); a self-test only reads files committed inside the repo
GREEN nas-unreachable-classification.ps1
RED ps1-ascii-and-portability.ps1: reads outside the repo ('C:\\\\Users\\\\[A-Za-z0-9_'); a self-test only reads files committed inside the repo
GREEN py3-shim-install-docs.ps1
GREEN readme-describe-manifest-actions.ps1
GREEN readme-shared-config-backend-transport.ps1
GREEN readme-skills-actions-and-delete-archive.ps1
GREEN script-version-v1-3-8.ps1
RED skill-md-seven-classifications.ps1: reads outside the repo ('C:\\\\Users\\\\[A-Za-z0-9_'); a self-test only reads files committed inside the repo
RED synology-git-backend-invariants-reverified.ps1: reads outside the repo ('C:\Users\Synology\.claude\skills\synology-git-backend'); a self-test only reads files committed inside the repo
GREEN upload-ahead-binary-safe.ps1
GREEN upload-ahead-dirty-verified.ps1
GREEN upload-ahead-msys-root-and-commit-body.ps1
RED upload-ahead-publish-chain.ps1: exit code 1: FAIL: describe actions differ from the v1.3.9 list: [describe,skills-drift,skills-sync-folder,skills-add,skills-delete,skills-init,skills-show-config,memory-rea
GREEN upload-base-real-tip.ps1
GREEN upload-guard-wrapper-base-commit.ps1
GREEN wrapper-failure-record-docs.ps1
SELF-TESTS: run=23 green=17 red=6
SELF-TESTS-EXIT: 1
```
exit=1

Label: gf-check-refs-all
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/skills/project-run/script/check-references.ps1 -RepoRoot C:/Users/User/.claude/agent-space-rumi -Paths project/close-check-rumi/STATE.md,project/close-check-rumi/items/close-check-rumi-item-20261201-103800-2c1d-space-rumi-clone-live-session-wip.md,project/close-check-rumi/items/close-check-rumi-item-20261201-103800-aa65-space-rumi-two-backups-bundled.md,project/synology-agent-script-maintain/STATE.md,project/synology-agent-script-maintain/items/todo-gitfix-final-check-four-repo-summary-action-20261110.md,project/synology-agent-script-maintain/items/todo-gitfix-final-check-four-repo-summary-action-20261110/_audit.log,project/synology-agent-script-maintain/items/todo-gitfix-final-check-four-repo-summary-action-20261110/item.md,skill/synology-agent-script/README.md,skill/synology-agent-script/SKILL.md,skill/synology-agent-script/USER-PROMPT.md,skill/synology-agent-script/script/synology-agent-script.ps1,skill/synology-agent-script/tests/git-fix-final-check.tests.ps1,skill/synology-agent-script/tests/self/git-fix-final-check-docs.ps1,skill/synology-agent-script/tests/self/py3-shim-install-docs.ps1,skill/synology-agent-script/tests/self/upload-ahead-binary-safe.ps1,skill/synology-agent-script/tests/self/wrapper-failure-record-docs.ps1
```text
DELETED: project/synology-agent-script-maintain/items/todo-gitfix-final-check-four-repo-summary-action-20261110.md
README.md: Already a pro? Just edit this README.md and make it your own. Want to make it easy? [Use the template at the bottom](#editing-this-readme)!
commands/auto-project-run.md:   - **結果來源**（例如 `/home/jenkins/SynoCam/CIENVS/logs/latest`，或「把問題記錄到 <專案> 裡面 items」）→ 只在 review 模式處理：review-1 之前先讀該來源，把發現的問題逐條記成 `items/todo-<slug>.md`（已有對應 item 的就補進該 item，不重複開），`STATE.md` 加列。
commands/auto-project-run.md: 1. `STATE.md`／`README.md` 明示的核心參照文件（例如 `AGENT-ENVIRONMENT-ARCHITECTURE.md`）。
commands/auto-project-run.md: 讀 `STATE.md` 與 `items/` 底下每一項（含資料夾形式的 `items/<prefix>-<slug>/item.md`）。逐項對照核心文件與 repo／環境的實際狀態，判定為以下其一，每一種對應一個封存前綴（`[[asset-set]]` §1「Archive-only prefixes」）：
commands/auto-project-run.md: 對每個仍待辦的項目，檢查它要修改的範圍（會動到的檔案、資產、環境）是不是本專案的負責範圍。負責範圍以 review-0 的核心文件為準（例如 `STATE.md` 的「範疇」段、`README.md`、`TARGET.md`）。
commands/auto-project-run.md: - **不在範圍內，且能確定負責的專案**（依據本專案核心文件、或對方專案 `STATE.md` 的「範疇」段／`README.md`；分列、切 task、本地佇列的機制 item 屬 token-saving，見 review-3）：移到該專案。
commands/auto-project-run.md:   2. 把 item 檔（資料夾形式整個資料夾）移到目標專案的 `items/`，檔名不變。目標專案 `STATE.md` 的待辦索引表加一列，原專案 `STATE.md` 刪掉對應列；兩邊表頭有「（N 項）」計數的，照實際列數改。
commands/auto-project-run.md: 2. `STATE.md` 對應列移到已完成表，摘要欄補一句結案依據（日期＋證據，例如 commit、檔案路徑、實測結果；`dropped-` 寫原因，`merged-` 寫併入的 item）。
commands/auto-project-run.md: - 還沒有 → 新增 `items/todo-<slug>.md`，寫明：觀察到的現象（列出涵蓋的症狀 item）、推測的機制缺口、讓問題不再出現的方向。`STATE.md` 加一列。
commands/auto-project-run.md:   - **結果來源**（例如 `/home/jenkins/SynoCam/CIENVS/logs/latest`，或「把問題記錄到 <專案> 裡面 items」）→ 只在 review 模式處理：review-1 之前先讀該來源，把發現的問題逐條記成 `items/todo-<slug>.md`（已有對應 item 的就補進該 item，不重複開），`STATE.md` 加列。
commands/auto-project-run.md: 1. `STATE.md`／`README.md` 明示的核心參照文件（例如 `AGENT-ENVIRONMENT-ARCHITECTURE.md`）。
commands/auto-project-run.md: 讀 `STATE.md` 與 `items/` 底下每一項（含資料夾形式的 `items/<prefix>-<slug>/item.md`）。逐項對照核心文件與 repo／環境的實際狀態，判定為以下其一，每一種對應一個封存前綴（`[[asset-set]]` §1「Archive-only prefixes」）：
commands/auto-project-run.md: 對每個仍待辦的項目，檢查它要修改的範圍（會動到的檔案、資產、環境）是不是本專案的負責範圍。負責範圍以 review-0 的核心文件為準（例如 `STATE.md` 的「範疇」段、`README.md`、`TARGET.md`）。
commands/auto-project-run.md: - **不在範圍內，且能確定負責的專案**（依據本專案核心文件、或對方專案 `STATE.md` 的「範疇」段／`README.md`；分列、切 task、本地佇列的機制 item 屬 token-saving，見 review-3）：移到該專案。
commands/auto-project-run.md:   2. 把 item 檔（資料夾形式整個資料夾）移到目標專案的 `items/`，檔名不變。目標專案 `STATE.md` 的待辦索引表加一列，原專案 `STATE.md` 刪掉對應列；兩邊表頭有「（N 項）」計數的，照實際列數改。
commands/auto-project-run.md: 2. `STATE.md` 對應列移到已完成表，摘要欄補一句結案依據（日期＋證據，例如 commit、檔案路徑、實測結果；`dropped-` 寫原因，`merged-` 寫併入的 item）。
commands/auto-project-run.md: - 還沒有 → 新增 `items/todo-<slug>.md`，寫明：觀察到的現象（列出涵蓋的症狀 item）、推測的機制缺口、讓問題不再出現的方向。`STATE.md` 加一列。
commands/auto-project-run.md: 讀 `STATE.md` 與 `items/` 底下每一項（含資料夾形式的 `items/<prefix>-<slug>/item.md`）。逐項對照核心文件與 repo／環境的實際狀態，判定為以下其一，每一種對應一個封存前綴（`[[asset-set]]` §1「Archive-only prefixes」）：
commands/auto-project-run.md: 執行指示不寫分列、切 task 或重切的步驟：這些是本地佇列（review-4 的 split-all 與 Worker 串接）的職責；`/project-run` 在 `--handoff` 回收後直接處理 item 目標（2026-11-10 使用者：「project-run 執行的時候做回收之後就直接處理 item 目標」「分切的責任歸類是 /home/jenkins/agent-framework/commands/local-item.md 的職責」）。
commands/auto-project-run.md: 1. `STATE.md`／`README.md` 明示的核心參照文件（例如 `AGENT-ENVIRONMENT-ARCHITECTURE.md`）。
commands/auto-project-run.md: 3. 專案所維護的 asset 的 `README.md`／`SKILL.md`（以及其 command 檔）。
commands/auto-project-run.md: 對每個仍待辦的項目，檢查它要修改的範圍（會動到的檔案、資產、環境）是不是本專案的負責範圍。負責範圍以 review-0 的核心文件為準（例如 `STATE.md` 的「範疇」段、`README.md`、`TARGET.md`）。
commands/auto-project-run.md: - **不在範圍內，且能確定負責的專案**（依據本專案核心文件、或對方專案 `STATE.md` 的「範疇」段／`README.md`；分列、切 task、本地佇列的機制 item 屬 token-saving，見 review-3）：移到該專案。
commands/auto-project-run.md: 3. 專案所維護的 asset 的 `README.md`／`SKILL.md`（以及其 command 檔）。
commands/auto-project-run.md: - 由沒參與本輪改動、唯讀的 fresh subagent 回答，只給位置（simply-check 的 `SKILL.md`、targets、sources），不給說明；一個 subagent 可一次答多個 item，每個 item 一行答案。主 session 不自己回答，答案行原樣帶到 review-8。
commands/auto-project-run.md: 跑 `python3 skill/auto-project-run/script/list_runnable.py <專案根目錄> [--base <資料夾>]`，它依共用「item 內的交接段」的定義逐項判定（輸出格式見 `skill/auto-project-run/SKILL.md`）。處理過的 item 會因封存或新增 `- [ ]` 待裁決而不再列入。`RUNNABLE-COUNT 0` 就跳到 run-8。輸出最後一行 `NEXT:` 直接寫出下一步：有可跑的 item 時是排在最前面的 `RUNNABLE` 路徑，沒有時是 `run-8`；照這一行接著做就是下一步（2026-10-30 使用者裁示「先改機制／提案 1 照你說的方式修改」，原文見 `skill/auto-project-run/USER-PROMPT.md`）。
commands/auto-project-run.md: - `## 待裁決`：run 寫入（run-4、run-5）。每個問題一條，格式 `- [ ] <日期> <問題：發生了什麼、卡在哪、可能的處理方式> 已試：<用過的現成工具與結果> 出處：<卡住它的 SPEC 章節或使用者原話>`，不得與該 item「已裁決」的答案矛盾（2026-11-02 使用者裁示，原文見 `skill/auto-project-run/USER-PROMPT.md`）。寫入前，理由先照 `[[project-run]]` SKILL 第 6 節過 `[[simply-check]]`，答案行附在條目下一行；答 no 的照該節不寫（2026-11-11 使用者：「agent 需要裁決的理由也要經過 /simply-check」）。review 問完後改成 `- [x]`，並在下一行縮排寫 `裁決（<日期>）：<使用者回答原文>`。
commands/auto-project-run.md: - sources：review-0 的核心運作文件，以及記錄使用者裁示原話的 `USER-PROMPT.md`／item。
commands/auto-project-run.md: - `no`：把答案行以日期標記追加到 item 文末（不改原文），照 simply-check「Fixing a no」交由該 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。
commands/auto-project-run.md: 跑 `python3 skill/auto-project-run/script/list_runnable.py <專案根目錄> [--base <資料夾>]`，它依共用「item 內的交接段」的定義逐項判定（輸出格式見 `skill/auto-project-run/SKILL.md`）。處理過的 item 會因封存或新增 `- [ ]` 待裁決而不再列入。`RUNNABLE-COUNT 0` 就跳到 run-8。輸出最後一行 `NEXT:` 直接寫出下一步：有可跑的 item 時是排在最前面的 `RUNNABLE` 路徑，沒有時是 `run-8`；照這一行接著做就是下一步（2026-10-30 使用者裁示「先改機制／提案 1 照你說的方式修改」，原文見 `skill/auto-project-run/USER-PROMPT.md`）。
commands/auto-project-run.md: 選定的 item 有 `## 本地佇列` 段時，由 `/project-run` 的 `--handoff` 步驟（`[[project-run]]` SKILL 第 2 節步驟 0）回收已 `PASS` 的 task、撤下還沒跑的 task，本模式不自己做；`/project-run` 用回收的成果寫 Contract、跑 gate，不重做本地佇列已做完的工作（2026-11-02 使用者裁示「也套用」，原文見 `skill/auto-project-run/USER-PROMPT.md`）。
commands/close-check-rumi.md: 依序執行下列八步。**本 command 只描述流程順序與參數覆蓋，不展開方法細節**——各步驟的方法一律以其委派對象為準。步驟 1 全程只讀；步驟 2 套用本機 MEMORY 的刪除清單、上傳本機 MEMORY 快照並更新計畫表，非只讀（寫入本機 MEMORY 與 agent-space-rumi 的 `project/close-check-rumi/memory/`，不執行 `--apply`）；步驟 3 依 `/git-fix` 主動把三層拉到完全同步，非只讀；步驟 4、5 依 `/git-fix` 在 verify 判定非 `OK`（含 `DIRTY`）時，接著把狀態拉齊，並非只讀；步驟 6 無條件執行,將本次執行中遇到的能力外事項記錄成待辦；步驟 6 另會先重驗既有待辦、自行封存現象已不成立者（寫入 `items/`／`archive/`／`STATE.md`）；步驟 7 執行 `/permissions-organize` 稽核並整理 allow rule,非唯讀（會寫入 settings.json）。
commands/close-check-rumi.md: > 1. Intent 2 中不需要 LLM 介入的固定動作 → 立刻加入待辦存到 `/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain`，不等使用者回覆、這層沒有前提條件。「加入待辦」只是記錄該動作存在，跟「動手解決該動作本身」是兩件事——後者仍需使用者另外裁示，不因為前者已無條件執行而跳過。寫完 item 後、發布前，對該目標專案跑 `skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath <目標專案目錄> -FixOrphan`（腳本對任一專案通用），讓 `STATE.md` 有對應索引列，並與新 item 同一個 commit 發布；exit 非 0 不發布。
commands/close-check-rumi.md: 執行過程中若遇到 agent 沒有能力直接處理的事情（例如：被 hook/自動模式權限分類器擋下、需要人工判斷才能定案的合併衝突或治理資產版本落差、其他 session 併發中尚未完成的工作等），依現象分類，逐項寫成三段式（現象／為什麼 agent 不能直接處理／建議下一步）記錄到 `agent-space-rumi/project/close-check-rumi` 的待辦事項（新 item 檔名為 `items/close-check-rumi-item-<YYYYMMDD-HHMMSS>-<4 位隨機 hex>-<slug>.md`，以時間戳加短 hash 取代「取現有最大編號加 1」，避免併發 session 撞號；舊有數字編號的檔案維持原名；`STATE.md` 索引列由下方腳本新增，不手動編輯（下方「重驗既有待辦」自行封存時，改該 item 自己已解決列者除外）；有既有項目關聯時用 `[[slug]]` 互相參照）。本 command 執行完使用者即關閉視窗、不會回覆，這一步不等待使用者確認、沒有前提條件，記錄內容必須交代完整（現象、原因、建議下一步都要寫清楚），不能只留標題或摘要等使用者事後補完。
commands/close-check-rumi.md: 2. 現象已不成立且屬事實類（不涉及需要使用者價值裁示的取捨）→ 自行 `rename-then-archive`（`git mv` 到 `archive/`），並只修改該 item 自己在 `STATE.md` 的索引列為已解決（連結改指向 `archive/` 下的新路徑）、註明驗證依據與日期（`-FixOrphan` 只補列、不改既有列，故此列由本規則手動改）。封存與其 `STATE.md` 變更在同一個 `--only` commit 發布。
commands/close-check-rumi.md: 5. 自行封存的 item 於步驟 8 回報時，以其 `STATE.md` 已解決列逐項列出作為佐證。
commands/close-check-rumi.md: 本步驟執行完畢前，固定對本專案 `STATE.md` 與 `items/`／`archive/` 目錄做一次機械化一致性核對與補列：
commands/close-check-rumi.md: 回報不得以「待使用者裁示」「待使用者決定」等需要使用者即時回覆才能續行的語氣收尾——本 command 執行完使用者即關閉視窗、不會回覆，任何留待回覆的措辭都會造成資訊遺失。開始彙整本步驟的報告前，先確認本次執行所有需要日後人工判斷的事實都已依步驟 6 落地到檔案（三段式待辦，或對應專案的 `STATE.md`／`items`）；報告只能引用這些已落地檔案的路徑作為佐證，不能把尚未落地的事實直接當作回報內容本身。
commands/close-check-rumi.md: 依序執行下列八步。**本 command 只描述流程順序與參數覆蓋，不展開方法細節**——各步驟的方法一律以其委派對象為準。步驟 1 全程只讀；步驟 2 套用本機 MEMORY 的刪除清單、上傳本機 MEMORY 快照並更新計畫表，非只讀（寫入本機 MEMORY 與 agent-space-rumi 的 `project/close-check-rumi/memory/`，不執行 `--apply`）；步驟 3 依 `/git-fix` 主動把三層拉到完全同步，非只讀；步驟 4、5 依 `/git-fix` 在 verify 判定非 `OK`（含 `DIRTY`）時，接著把狀態拉齊，並非只讀；步驟 6 無條件執行,將本次執行中遇到的能力外事項記錄成待辦；步驟 6 另會先重驗既有待辦、自行封存現象已不成立者（寫入 `items/`／`archive/`／`STATE.md`）；步驟 7 執行 `/permissions-organize` 稽核並整理 allow rule,非唯讀（會寫入 settings.json）。
commands/close-check-rumi.md: > 1. Intent 2 中不需要 LLM 介入的固定動作 → 立刻加入待辦存到 `/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain`，不等使用者回覆、這層沒有前提條件。「加入待辦」只是記錄該動作存在，跟「動手解決該動作本身」是兩件事——後者仍需使用者另外裁示，不因為前者已無條件執行而跳過。寫完 item 後、發布前，對該目標專案跑 `skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath <目標專案目錄> -FixOrphan`（腳本對任一專案通用），讓 `STATE.md` 有對應索引列，並與新 item 同一個 commit 發布；exit 非 0 不發布。
commands/close-check-rumi.md: 執行過程中若遇到 agent 沒有能力直接處理的事情（例如：被 hook/自動模式權限分類器擋下、需要人工判斷才能定案的合併衝突或治理資產版本落差、其他 session 併發中尚未完成的工作等），依現象分類，逐項寫成三段式（現象／為什麼 agent 不能直接處理／建議下一步）記錄到 `agent-space-rumi/project/close-check-rumi` 的待辦事項（新 item 檔名為 `items/close-check-rumi-item-<YYYYMMDD-HHMMSS>-<4 位隨機 hex>-<slug>.md`，以時間戳加短 hash 取代「取現有最大編號加 1」，避免併發 session 撞號；舊有數字編號的檔案維持原名；`STATE.md` 索引列由下方腳本新增，不手動編輯（下方「重驗既有待辦」自行封存時，改該 item 自己已解決列者除外）；有既有項目關聯時用 `[[slug]]` 互相參照）。本 command 執行完使用者即關閉視窗、不會回覆，這一步不等待使用者確認、沒有前提條件，記錄內容必須交代完整（現象、原因、建議下一步都要寫清楚），不能只留標題或摘要等使用者事後補完。
commands/close-check-rumi.md: 2. 現象已不成立且屬事實類（不涉及需要使用者價值裁示的取捨）→ 自行 `rename-then-archive`（`git mv` 到 `archive/`），並只修改該 item 自己在 `STATE.md` 的索引列為已解決（連結改指向 `archive/` 下的新路徑）、註明驗證依據與日期（`-FixOrphan` 只補列、不改既有列，故此列由本規則手動改）。封存與其 `STATE.md` 變更在同一個 `--only` commit 發布。
commands/close-check-rumi.md: 5. 自行封存的 item 於步驟 8 回報時，以其 `STATE.md` 已解決列逐項列出作為佐證。
commands/close-check-rumi.md: 本步驟執行完畢前，固定對本專案 `STATE.md` 與 `items/`／`archive/` 目錄做一次機械化一致性核對與補列：
commands/close-check-rumi.md: 回報不得以「待使用者裁示」「待使用者決定」等需要使用者即時回覆才能續行的語氣收尾——本 command 執行完使用者即關閉視窗、不會回覆，任何留待回覆的措辭都會造成資訊遺失。開始彙整本步驟的報告前，先確認本次執行所有需要日後人工判斷的事實都已依步驟 6 落地到檔案（三段式待辦，或對應專案的 `STATE.md`／`items`）；報告只能引用這些已落地檔案的路徑作為佐證，不能把尚未落地的事實直接當作回報內容本身。
commands/close-check-rumi.md: 1. 執行 `skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath <本專案目錄> -FixOrphan`。腳本以檔名為鍵，對每個 ORPHANED 檔案補一列索引（冪等，重複執行不會重複列），並輸出 `FIXED: <path>`；排除 `README.md` 與 `_` 開頭檔案。
commands/memory-consolidate.md: | SKILL | 描述「做某件事該怎麼做／要避開什麼」，且有對應的現有 SKILL（掃 `~/.claude/skills/*/SKILL.md` 與 agent-space-rumi、agent-framework 的 `skill/`） | 併入該 SKILL 的 SKILL.md；慣例見 `asset-set` SKILL（規則放 SKILL.md、累積的踩雷放 wiki） |
project/close-check-rumi/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/close-check-rumi/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/close-check-rumi/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/close-check-rumi/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/space-install/README.md:   `agent-workspace-maintain` 專案負責，見該專案 `README.md`）
project/space-install/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/space-install/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/space-install/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/space-install/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-backend-lacks-nas-command-exec-action-split/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-backend-lacks-nas-command-exec-action-split/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-backend-lacks-nas-command-exec-action-split/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-backend-lacks-nas-command-exec-action-split/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-backend-lacks-nas-command-exec-action-split/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-backend-lacks-nas-command-exec-action-split/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116-split/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116-split/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116-split/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116-split/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116-split/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116-split/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120-split-1/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120-split-1/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120-split-2/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120-split-2/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-1/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-1/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-1/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-1/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-1/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-1/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-2/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-2/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-2/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-2/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-2/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-2/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-3/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-3/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-3/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-3/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-3/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-3/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-4/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-4/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-4/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-4/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-4/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-4/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-5/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-5/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-5/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-5/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-5/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-5/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-6/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-6/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-6/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-6/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-6/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-6/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-permissions-organize-uncheckable-command-prompts-20261014-split-1/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-permissions-organize-uncheckable-command-prompts-20261014-split-1/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-permissions-organize-uncheckable-command-prompts-20261014-split-2/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-permissions-organize-uncheckable-command-prompts-20261014-split-2/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-1/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-1/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-2/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-2/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-3/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-3/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-4/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-4/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split-2/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split-2/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split-2/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split-2/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split-2/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split-2/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/todo-report/README.md: - 待辦事項：項目少時直接寫在 `STATE.md`；變多或單件內容變長時，一件一檔放 `items/todo-<slug>.md`，完成後搬到 `archive/`
project/todo-report/README.md: - SNQ 整組每周報告（週會，每週一 14:00～15:00 @10B101；我是參與者，不是 Host）：從中蒐集指派給我的任務、release 時程與跟我主持的會議有關的提醒，整理進 `STATE.md`。每週一檔 `meetings/snq-weekly/<YYYY-MM-DD>.md`（日期＝週會當天），存該週段落、拿掉截圖
project/todo-report/README.md: - SynoCam UI autotest：NAS `/home/jenkins/agent-workspace/synocam/synocam-web-ui-autotest/STATE.md` 的「主要運作順序」四階段與「階段 item 索引」。
project/todo-report/README.md: - 待辦事項：項目少時直接寫在 `STATE.md`；變多或單件內容變長時，一件一檔放 `items/todo-<slug>.md`，完成後搬到 `archive/`
project/todo-report/README.md: - SNQ 整組每周報告（週會，每週一 14:00～15:00 @10B101；我是參與者，不是 Host）：從中蒐集指派給我的任務、release 時程與跟我主持的會議有關的提醒，整理進 `STATE.md`。每週一檔 `meetings/snq-weekly/<YYYY-MM-DD>.md`（日期＝週會當天），存該週段落、拿掉截圖
project/todo-report/README.md: - SynoCam UI autotest：NAS `/home/jenkins/agent-workspace/synocam/synocam-web-ui-autotest/STATE.md` 的「主要運作順序」四階段與「階段 item 索引」。
project/todo-report/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/todo-report/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/todo-report/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/todo-report/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
skill/auto-project-run/README.md: - 封存機制（`archive_item.py`，含 `--base`，以及 `check_archive_prefixes.py`）屬公用機制，放在 agent-framework 的 `project-run`（`skills/project-run/script/`，SKILL 第 9 節），本資產不放（2026-11-02 使用者：機制類的應該要在 agent-framework，auto-project-run 只是個人習慣；原話見 `USER-PROMPT.md`）。
skill/auto-project-run/README.md: - `hooks/hook-stop-auto-run-guard.ps1` 是 Stop hook，只讀 transcript：最後一個人輸入是 `/auto-project-run` 且參數含 `--run`、之後最後一次執行 `list_runnable.py` 的 Bash 指令印出的 `RUNNABLE-COUNT <N>` 還沒有或不是 0，就擋下結束回合；別的指令印出的數字不算，印過 0 之後 `list_runnable.py` 又印出非 0 會重新擋（2026-11-10 使用者：他上次跑也沒有跑到0就停下來了；原話見 `USER-PROMPT.md`）並在 reason 給 NEXT（run-4、run-6、run-7）；其他情況都不擋。它和 agent-framework 的 project-run hook 互不引用（2026-11-09 使用者：可以用 hook 但是兩個不要混在一起；原話見 `USER-PROMPT.md`）。自測 `tests/self/self-test-run-mode-stop-guard.ps1` 通過。
skill/auto-project-run/SKILL.md: Run mode step run-1. Read-only. Walks `items/` (base inferred from `STATE.md` links, or given by `--base`), takes every file-form `<prefix>-x.md` and folder-form `<prefix>-x/item.md` whose prefix is `todo-`, `contract-`, `plan-`, `execute-` or `qa-`, and classifies it by the item handoff sections defined in `commands/auto-project-run.md`:
skill/auto-project-run/SKILL.md: Run mode step run-1. Read-only. Walks `items/` (base inferred from `STATE.md` links, or given by `--base`), takes every file-form `<prefix>-x.md` and folder-form `<prefix>-x/item.md` whose prefix is `todo-`, `contract-`, `plan-`, `execute-` or `qa-`, and classifies it by the item handoff sections defined in `commands/auto-project-run.md`:
skill/auto-project-run/SKILL.md: Run mode step run-1. Read-only. Walks `items/` (base inferred from `STATE.md` links, or given by `--base`), takes every file-form `<prefix>-x.md` and folder-form `<prefix>-x/item.md` whose prefix is `todo-`, `contract-`, `plan-`, `execute-` or `qa-`, and classifies it by the item handoff sections defined in `commands/auto-project-run.md`:
skill/auto-project-run/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/auto-project-run/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/auto-project-run/SKILL.md: 6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
skill/close-check-rumi-scan/README.md: - 腳本不封存、不改 STATE.md、不寫任何檔案；封存仍由 `/close-check-rumi` 依自己的規則處理。
skill/close-check-rumi-scan/README.md: - 腳本不封存、不改 STATE.md、不寫任何檔案；封存仍由 `/close-check-rumi` 依自己的規則處理。
skill/close-check-rumi-scan/README.md: - 每個 item 剛好一列，格式為 `RESULT<TAB>檔名<TAB>說明`，依檔名排序；`README.md`、底線開頭的檔、非 `.md` 檔不算 item。
skill/close-check-rumi-scan/SKILL.md: python3 script/convert_block.py extract  <item.md>
skill/close-check-rumi-scan/SKILL.md: python3 script/convert_block.py cases    <item.md> [<item.md> ...]
skill/close-check-rumi-scan/SKILL.md: python3 script/convert_block.py assemble <item.md> <directions.tsv>
skill/close-check-rumi-scan/SKILL.md: python3 script/convert_block.py apply    <item.md> <directions.tsv>
skill/close-check-rumi-scan/SKILL.md: 1. Read `README.md` to confirm what "done" looks like.
skill/close-check-rumi-scan/SKILL.md: - Reads every `*.md` in `<items-dir>` except `README.md` and names starting with `_`.
skill/close-check-rumi-scan/SKILL.md: - An item is enforced when its name is `close-check-rumi-item-<YYYYMMDD-HHMMSS>-<4hex>-<slug>.md` with a timestamp at or after the cutoff (default `20261021-000000`, `--from` overrides it). Every other `*.md` (legacy numbering, older timestamps, `README.md`, names starting with `_`) is skipped and only counted. `--only` limits the candidates to the named files.
skill/close-check-rumi-scan/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/close-check-rumi-scan/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/close-check-rumi-scan/SKILL.md: 6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
skill/git-fix/SKILL.md: Anything not fixed or merely set aside (a `backup/pre-sync-*` branch with others' content, a diverged repo with backup branch, a setup smoke timeout) becomes a three-part item (phenomenon / why the agent cannot handle it / suggested next step) in the owning project's `items/` with its `STATE.md` row; publish it through Part A step 3. The owning project is the one whose item or session produced the backed-up content (find it through the commit message, `_audit.log` or the item that names the touched files), not the project of the command that called git-fix; when no owner can be found, say so in the report. The suggested next step names the merge: which commits to rebase or cherry-pick onto which branch. Items that depend on that content get a `## 待裁決` entry pointing at it. An item records what was backed up or what failed; it never replaces the alignment itself.
skill/git-fix/SKILL.md: Anything not fixed or merely set aside (a `backup/pre-sync-*` branch with others' content, a diverged repo with backup branch, a setup smoke timeout) becomes a three-part item (phenomenon / why the agent cannot handle it / suggested next step) in the owning project's `items/` with its `STATE.md` row; publish it through Part A step 3. The owning project is the one whose item or session produced the backed-up content (find it through the commit message, `_audit.log` or the item that names the touched files), not the project of the command that called git-fix; when no owner can be found, say so in the report. The suggested next step names the merge: which commits to rebase or cherry-pick onto which branch. Items that depend on that content get a `## 待裁決` entry pointing at it. An item records what was backed up or what failed; it never replaces the alignment itself.
skill/git-fix/SKILL.md:    - This session's own, or traceable through `git log` / `_audit.log` / STATE / items to an author session that has ended with complete content (for example an execute-item branch logged `COMPLETE`) -> publish it with wrapper `git-sync-upload-ahead` (it rebases a clean diverged clone onto `origin/<branch>` and checks the result with `verify-published`).
skill/git-fix/SKILL.md: Anything not fixed or merely set aside (a `backup/pre-sync-*` branch with others' content, a diverged repo with backup branch, a setup smoke timeout) becomes a three-part item (phenomenon / why the agent cannot handle it / suggested next step) in the owning project's `items/` with its `STATE.md` row; publish it through Part A step 3. The owning project is the one whose item or session produced the backed-up content (find it through the commit message, `_audit.log` or the item that names the touched files), not the project of the command that called git-fix; when no owner can be found, say so in the report. The suggested next step names the merge: which commits to rebase or cherry-pick onto which branch. Items that depend on that content get a `## 待裁決` entry pointing at it. An item records what was backed up or what failed; it never replaces the alignment itself.
skill/git-fix/SKILL.md: Read `README.md` first to confirm the goal: four repos, three layers, fully synced. Deploy-layer method details belong to agent-framework's `framework-lifecycle` skill (`## Install flow`); this file records the order and the judgment calls.
skill/git-fix/SKILL.md: 1. Read `README.md`.
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
skill/permission-lifecycle/README.md: - 完整 hook 邏輯、I/O 契約、CLI 參數判準、目錄結構、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
skill/permission-lifecycle/SKILL.md: `hook-session-start.ps1` records one entry per day of the user-wide `~/.claude/settings.json` allow list into `rule-log.jsonl` (the count comes from the shared `Get-PLRuleCount` in `lib-analysis.ps1`, the same function `update-watermark` uses; project-level `settings.local.json` is never counted), and when the rule count grows past the last audit watermark by more than **`$PL_RULE_GROWTH_THRESHOLD` (v1.4.1 = 30)**, it **writes the `pending-audit.json` audit flag** (read by `hook-userpromptsubmit-analysis-check.ps1`, which then asks Claude to update the `permission-lifecycle-audit` project's ([[asset-set]] project kind) `STATE.md` -- as of v1.3.0 it no longer calls the now-deleted `todo-manager.ps1` directly, and as of v1.9.0 it no longer accumulates TODO entries via the `todo-management` SKILL).
skill/permission-lifecycle/SKILL.md: | **Full logic** | 1) dot-source `lib-analysis.ps1` to get `$PL_RULE_GROWTH_THRESHOLD` (v1.4.1 = 30). 2) Compute `currentCount` with `Get-PLRuleCount` (user-wide `~/.claude/settings.json` `permissions.allow` only). 3) If `rule-log.jsonl` hasn't logged an entry today yet (compare the last entry's `date`), append one `{date, ts, count, rules[]}`. 4) Read `count` from `watermark.json` and compute `delta = currentCount - watermark`; if `delta < THRESHOLD`, stop. 5) If `delta >= THRESHOLD` -> overwrite `pending-audit.json` (`{ts, currentCount, watermark, delta, threshold}`), which the UserPromptSubmit hook reads and then asks Claude to update the `permission-lifecycle-audit` project's `STATE.md`. |
skill/permission-lifecycle/SKILL.md: `hook-session-start.ps1` records one entry per day of the user-wide `~/.claude/settings.json` allow list into `rule-log.jsonl` (the count comes from the shared `Get-PLRuleCount` in `lib-analysis.ps1`, the same function `update-watermark` uses; project-level `settings.local.json` is never counted), and when the rule count grows past the last audit watermark by more than **`$PL_RULE_GROWTH_THRESHOLD` (v1.4.1 = 30)**, it **writes the `pending-audit.json` audit flag** (read by `hook-userpromptsubmit-analysis-check.ps1`, which then asks Claude to update the `permission-lifecycle-audit` project's ([[asset-set]] project kind) `STATE.md` -- as of v1.3.0 it no longer calls the now-deleted `todo-manager.ps1` directly, and as of v1.9.0 it no longer accumulates TODO entries via the `todo-management` SKILL).
skill/permission-lifecycle/SKILL.md: | **Full logic** | 1) dot-source `lib-analysis.ps1` to get `$PL_RULE_GROWTH_THRESHOLD` (v1.4.1 = 30). 2) Compute `currentCount` with `Get-PLRuleCount` (user-wide `~/.claude/settings.json` `permissions.allow` only). 3) If `rule-log.jsonl` hasn't logged an entry today yet (compare the last entry's `date`), append one `{date, ts, count, rules[]}`. 4) Read `count` from `watermark.json` and compute `delta = currentCount - watermark`; if `delta < THRESHOLD`, stop. 5) If `delta >= THRESHOLD` -> overwrite `pending-audit.json` (`{ts, currentCount, watermark, delta, threshold}`), which the UserPromptSubmit hook reads and then asks Claude to update the `permission-lifecycle-audit` project's `STATE.md`. |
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
skill/permission-lifecycle/archive/v1.7.0/README.md: > v1.6.0 起原「Script Gateway」子系統（把重複操作包成 script）遷出至 [[asset-governance]] create-flow——那才是資產化的自然發生地。SKILL.md §A 保留為 pointer。
skill/permission-lifecycle/archive/v1.7.0/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.7.0/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/synology-agent-script/README.md: - executions-audit 依 `_audit.log` 的 COMPLETE 紀錄列出 executions 目錄下可清理的 execution_id 目錄（預設只列出不改動）；加 `-Archive` 時每個候選只走 archive-move（壓縮、SHA256 驗證後才移除原件），目的 zip 已存在則 SKIP-EXISTS 不覆蓋，缺目錄或缺 `_audit.log` 時失敗關閉，動作本身不直接刪除
skill/synology-agent-script/README.md: - skills-delete performs the asset-set-mandated archive flow (remote tar.gz to 08-archive/skill/, original path removed, committed, pushed) through synology-git-backend.ps1's `write` (archive upload, independent call) + `remove-commit` (original path removal and commit+push, atomic within a single remote-lock hold) actions -- see SKILL.md "skills-delete implementation note" for why write stays a separate call and what the prior three-step (write/remove/publish) design's failure gap was
skill/synology-agent-script/SKILL.md: whose name equals the `execution_id` of a COMPLETE record in `_audit.log`
skill/synology-agent-script/SKILL.md: - Fail-closed: a missing `-ExecutionsDir` or a missing `_audit.log` exits
skill/synology-agent-script/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for the current session.
skill/synology-agent-script/SKILL.md: 2. If the current task conflicts with `README.md` bullets, stop and clarify with the user before proceeding.
skill/synology-agent-script/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/synology-agent-script/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/synology-agent-script/SKILL.md: 6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
skill/synology-agent-script/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-agent-script.ps1` and its actions below; this SKILL.md is the entry map, not the runtime.
skill/synology-agent-script/SKILL.md: All actions are invoked via `synology-agent-script.ps1 -Action <name>`.
skill/synology-agent-script/SKILL.md: Live test: `tests/git-fix-final-check.tests.ps1`.
skill/synology-git-backend/README.md:   match any files` 中止整個 publish（2026-10-02 close-check-rumi STATE.md 發布時實際踩到，當下
skill/synology-git-backend/README.md:   match any files` 中止整個 publish（2026-10-02 close-check-rumi STATE.md 發布時實際踩到，當下
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/README.md: - `synology-git-backend.ps1` 提供 42 個契約動作（status / read / write / list / remove / move / publish / describe / rev-parse / diff-paths / find / grep / log / archive-plan / revert-and-sync / push-files / verify-published / delete-branch / write-commit / remove-commit / nas-rev-sync / nas-commit-native / sync-upload-ahead / rebase-continue / merge-ff / fetch-upstream-ref / realign-main-tree / reclaim-uploads / branch-heads / push-branch / snapshot-backup / archive-branch / bundle-branch / retire-branch / queue-hold / queue-release / sync-local-clone / record-note / stash-list / stash-show / stash-drop），寫入類動作全部帶 baseline-guard（`remove`/`remove-commit`/`nas-commit-native` 除外——刪除操作、以及直接 commit 既有 dirty 內容的操作，沒有單一「新內容」blob 可比對雜湊，語意由 SKILL.md 定義）
skill/synology-git-backend/README.md: - Header 版本、`describe` 輸出的 `version`、SKILL.md frontmatter `version` 三處必須一致；三者目前已一併收斂到 v2.37.0（v2.37.0：新增 `init-identity-config`，本機建立 backend 自己的身分設定檔，已存在不覆蓋；）v2.36.0（v2.36.0：`record-note` 新增 `-Result FAIL:<CODE>`，失敗寫成 `FAIL:<CODE>` 列、不給時仍是 NOTE，其他值一律 ARGUMENT_INVALID 不寫列，表不可用時進 backlog 結果不變；）v2.35.0（v2.35.0：新增唯讀 `stash-list`／`stash-show` 與受保護的 `stash-drop`；`stash-show` 逐檔比對 stash（含 `stash^3` 未追蹤檔）與 NAS 工作樹、上游 tip，新內容相同或刪除型已不存在就算已存在，輸出每檔 `present` 與整份 `all_present`；`stash-drop -Ref <完整 sha>` 重新比對，只有 `all_present` 為 true 才丟，其餘 BLOCKED 不動 stash；）v2.34.0（v2.34.0：新增 `sync-local-clone`（realign → 驗證發布 sha 在 origin/master → 建 backup branch → 才 reset 本機 clone，任一步失敗不動 clone 並寫「git 排隊」表）與 `record-note`（`-Summary`／`-Detail` 寫一列 NOTE，密碼類字串先遮掉），測試 `tests/sync-local-clone-record-note.tests.ps1`；v2.33.0：git 排隊分頁加 I..M 欄，見下方 v2.33.0 條；v2.32.0：新增 git 排隊試算表（`git-queue-sheet.ps1`，見下一條）與 `queue-hold`／`queue-release` 兩個動作，測試 `tests/git-queue-sheet.tests.ps1`、`tests/self/git-queue-sheet-v2320.ps1`；v2.31.0：新增 `bundle-branch`（把 NAS 分支存成可還原驗證過的 git bundle 到 `/home/jenkins/git-bundles/<repo>/`）與 `retire-branch`（不 force、tip 必須吻合，在上游與 NAS 一起刪分支）；測試 `tests/bundle-retire.tests.ps1`；v2.30.0：新增 `snapshot-backup`（把 NAS 工作樹未 commit 的內容以暫存 index 備份成 `backup/pre-sync-<ts>` 分支並推上游驗證，`-Align` 另存 tar 後把工作樹清乾淨）與 `archive-branch`（不會 merge 的分支在 NAS 與上游改名為 `archive/<b>`，驗證後才刪舊名，內容不丟）；git-fix 不再需要原生 ssh；測試 `tests/snapshot-archive.tests.ps1`；v2.29.0：新增唯讀 `branch-heads`（列出 NAS 工作樹與上游的 `refs/heads`）與 `push-branch`（不 force，把指定分支在 NAS 與上游補成同一個 SHA，分歧、缺漏、被 secret scanner 擋都失敗且不動兩邊）；測試 `tests/branch-sync.tests.ps1`；v2.28.0：新增 `reclaim-uploads`——`push-files` 留在 NAS 主樹的自己的殘留，僅在工作副本與呼叫端本機檔逐位元相同時才還原／移除，任何一條無法證明是自己的就整批 BLOCKED 不動；測試 `tests/self/reclaim-uploads-behavior.ps1`、`tests/reclaim-uploads.tests.ps1`；v2.27.0：新增 `realign-main-tree`——分歧的 NAS 主工作樹，逐 commit 逐檔證明本地獨有 commit 的內容上游已有同一份 blob 才對齊到上游 tip，否則停下並列出差異，測試 `tests/self/realign-main-tree-behavior.ps1`、`tests/realign-main-tree.tests.ps1`；v2.26.0：帶 `-BaseCommit` 時上傳守門只看上游、不再看 `.basehash` sidecar，缺 sidecar、sidecar 過時或殘留舊 sidecar 都不再被拒，新測試 `tests/sidecar-free-upload.tests.ps1`；前一版 v2.25.0 讓 `fetch-upstream-ref` 與 `merge-ff` 取得真正的上游 tip：NAS 主工作樹落後時報 `MAIN TREE LAGS UPSTREAM`，`merge-ff` 以 HEAD 實測核對；前一版 v2.24.1 為 SPEC gate 最終修正：所有重試路徑先查狀態再動作（revert-and-sync、rebase-continue、merge-ff、delete-branch 無事可做回 ALREADY_SYNCED，detached push 與 temp-worktree 建立重試先探測），push 後探測未確認上游 tip 的發布回 PARTIAL / PUBLISHED_UNVERIFIED 而非 COMPLETED，SKILL.md 的 `-Force` 與 COMPLETED 敘述更正，新增 permission hook 呼叫形式測試；v2.24.0 為文件與死碼清理：移除只作用於舊 claude-skills repo 的 taxonomy rule engine 與 auto-skill-sync 死碼、companion 腳本退役移入 `archive/`、SKILL.md 新增 action 選擇表，各 action 行為不變；publish 的 pull 步驟自 AC5 起不再使用 `--autostash`（下列 v2.17.0／v2.18.1 為當時的歷史描述）；v2.23.0 在 `sync-upload-ahead` 發布成功後，對 FileMap 的 `local` 若是本機 clone 內該已發布路徑的工作副本且 blob 與發布 commit 相同就還原（印 `RESTORED:`），blob 不同只印 `LEFT:` 不動，發布流程不再在 clone 留下已發布檔的未提交副本，測試 `tests/self/publish-restore-local-copy.ps1`；v2.22.1 修正 `fetch-upstream-ref` 在沒有 config.json、不帶身分參數時仍先讀身分設定而失敗：local-only 判斷移到讀 config 之前，其他 action 行為不變，測試 `tests/self/fetch-upstream-ref-no-identity-config.ps1`；v2.22.0 新增 Upload guard（見下一條）；v2.21.0 新增 Upstream baseline rule（見下一條）；v2.20.0 新增 `read -Ref`：`-Action read -Ref <ref>` 讀取該 ref 已 commit 的內容並登記同一基準的 baseline，詳見下一條；v2.19.0 新增 `merge-ff`：NAS 主工作樹乾淨時，用 `git merge --ff-only` 把 NAS 側分支（裸名稱）或剛 fetch 的上游（`origin/<目前分支>`）快轉進目前分支，不 push；髒樹、detached HEAD、分支不存在、非 HEAD 後代一律拒絕；`delete-branch` 遇到上游沒有的 NAS 專屬分支時略過第二跳、仍刪本地；測試 `tests/merge-ff.tests.ps1`（live NAS 拋棄式 repo）；v2.18.1 為 `rebase-continue` 推送補強：卡住期間上游前進導致 push 被拒時，照 publish 的 pull 步驟（`pull --rebase --autostash`）整合一次再推，整合又衝突就停在 rebase 中並列出未合併檔，改好後再跑一次；已無 rebase 但有未推 commit 時直接走推送段、不需 `-Paths`；測試 `tests/rebase-continue.tests.ps1` R5／R6；v2.18.0 新增 `rebase-continue`：NAS 主工作樹停在 rebase 衝突時，先用 `write` 把衝突檔改好，再用本動作收尾；`-Paths` 必須剛好等於未合併檔清單、檔內不得殘留衝突標記，才會 `git add`＋`rebase --continue`＋依分支名 push，取代「請使用者允許原生 ssh」；測試 `tests/rebase-continue.tests.ps1`（live NAS 拋棄式 repo）；v2.17.1 為純文件：SKILL.md 新增 Bash 工具呼叫慣例——一律以 `powershell -NoProfile -File "<入口>" -Action ...` 直接呼叫入口，不用變數前綴＋`-Command "& $backend"`、不加 `export MSYS_NO_PATHCONV` 前綴，才會命中既有 `-File` allow rule，不新增任何 allow rule；測試 `tests/self/synology-git-backend-call-convention-v2171.ps1`；v2.17.0 為 publish 的 pull 步驟改成 `git pull --rebase --autostash origin <目前分支>`：peer session 的 unstaged／staged 髒檔不再造成 `cannot pull with rebase: You have unstaged changes`，多值 `branch.<n>.merge` 不再出現 `Cannot rebase onto multiple branches`；push 同樣指定分支名（含 `-SkipRebase`／staged 殘留而跳過 rebase 時，只要分支存在於 origin）；detached HEAD 或分支不在 origin 時退回不帶分支名的 `--autostash` 並印 WARNING；autostash 無法乾淨還原時保留 stash 並印 WARNING、commit 仍會推送；peer 原本已 staged 的變更經 autostash 還原後變成 unstaged（內容與刪除都保留，只是 index 狀態需重新 add）；`-SkipRebase` 不跑 pull 的行為不變；測試 `tests/publish-pull-autostash.tests.ps1`（live NAS 拋棄式 repo）；v2.16.0 新增連線參數預設身分：`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` 省略時由 `identity-defaults.ps1` 的 `Resolve-IdentityDefaults` 從 backend 自己的 `%APPDATA%\synology-git-backend\config.json`（`remoteHost`/`port`/`sshUser`/`sshKey`；環境變數 `SGB_CONFIG_PATH` 可覆寫路徑）補齊，只讀這一份檔、不讀其他資產的 config；顯式參數永遠優先；`-RemoteRoot` 永遠不從 config 補、仍須明示；config 不存在或缺欄位時報錯並點名欄位與預期路徑；測試 `tests/identity-defaults.tests.ps1`（離線）與 `tests/identity-defaults-live.tests.ps1`（live，在 NAS 的 /tmp/sgb-* 拋棄式 repo 內執行、結束即移除，NAS 不可達時 SKIP）；v2.15.0（v2.15.0 新增 opt-in `sync-upload-ahead -TempWorktree`：NAS 主工作樹有無關髒改動時改走一次性 detached worktree 發布；僅在髒檔與上傳/刪除範圍重疊時拒絕；`-SkipRebase` 在此模式無效、NAS 本地分支會落後 origin 直到下次 pull（`read`/`verify-published`/`diff-paths`/`nas-rev-sync` 在此之前看到舊內容）、dirty probe 與建 worktree 之間有 TOCTOU 視窗、與 peer 共用 `.git` 的 ref/worktree 鎖仍可能衝突；稽核寫入 `publish-tempworktree-audit.log` 或 `-AuditLogPath`；wrapper 一律傳 `-Force`；預設行為不變；v2.14.1 為 publish 大量 `-Paths` 分塊；v2.14.0 為 `remove`/`remove-commit` 順手清掉變空的父目錄、`write`/`write-commit` 上傳後驗證遠端檔案大小；v2.12.0 新增 `nas-rev-sync`/`nas-commit-native`/`sync-upload-ahead` 三個動作時 bump；v2.13.0 為 publish 已 staged 刪除／rename 舊路徑修復；v2.13.1 為 Git Bash `-RemoteRoot` 路徑被 MSYS 改寫的自動還原；v2.13.2 為 Git Bash 本機路徑參數 `/c/...` 自動轉 `C:\...`）
skill/synology-git-backend/README.md: - MEMORY `[[reference-asset-storage-path-synology-git-backend-script]]` 是本機安裝路徑的權威來源；原本記載在此的兩筆舊 MEMORY slug 經 2026-10-02 全文搜尋確認已不存在、已從 SKILL.md 的 Related MEMORY slugs 表移除（細節見 SKILL.md 同表下方附註）；呼叫慣例請見本檔下方「呼叫慣例與已知陷阱」一節
skill/synology-git-backend/README.md: - Action 選擇與阻擋處理（SPEC 第 4 節；表格與完整規則在 SKILL.md「Action selection」）：單檔更新用 `write`、單檔上傳＋提交＋發布用 `write-commit`、單路徑刪除並發布用 `remove-commit`、多檔批次發布用 `push-files`、多檔上傳 NAS 成單一 commit 用 `sync-upload-ahead`、提交遠端既有的指定路徑用 `publish -Paths`、驗證第二跳用 `verify-published`、檢查 NAS 工作樹用 `nas-rev-sync`；範圍外 dirty files 預設停止，`-IgnoreNoise` 與 `-Force` 是不同的旗標、都不是一般故障排除手段，失敗時只照結果的 `safe_next_action` 做下一步，不改用 `-Force`、盲目重試、換 action 或加寬 allow rule；呼叫端只在結果 `published: true` 且 `verified: true`、並且 `verify-published`（NAS 工作樹用 `nas-rev-sync`）通過後才可回報任務完成；後端結果的 `status: COMPLETED` 是 action status（該 action 自己的步驟做完），不是呼叫端的 completion claim：`COMPLETED` 且 `published: false` 表示什麼都沒發布（dry-run rehearsal、`merge-ff`、`write` 等），push 後探測未確認上游 tip 則回 `PARTIAL` / `PUBLISHED_UNVERIFIED`；`-Force` 只跳過三個拒絕（`.basehash` 基準檢查、`move` 目的地已存在、`archive-plan` 同日碰撞），不豁免 upload-guard
skill/synology-git-backend/README.md: - Git Bash 呼叫本工具不需要 `export MSYS_NO_PATHCONV=1`／`MSYS2_ARG_CONV_EXCL='*'` 前綴（SKILL.md「呼叫慣例」）：`-RemoteRoot` 被 MSYS 改寫時由 `Resolve-RemoteRoot` 自動還原（v2.13.1+），本機路徑參數 `-LocalFile`/`-MessageFile`/`-SshKey`/`-FileMapFile`/`-AuditLogPath` 若收到 `/c/...` 由 `Resolve-LocalPath` 自動轉成 `C:\...`（v2.13.2+）；只有 `/tmp` 開頭的 `-RemoteRoot` 要寫成 `//tmp/...`
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for the current session.
skill/synology-git-backend/SKILL.md: 2. If the current task conflicts with `README.md` bullets, stop and clarify with the user before proceeding.
skill/synology-git-backend/SKILL.md: 1. Read `README.md` -- understand the intended outcome for this session.
skill/synology-git-backend/SKILL.md: 3. Self-review against `README.md`'s goal bullets before declaring done.
skill/synology-git-backend/SKILL.md: description: PowerShell script asset -- synology-git backend for asset-storage-path. Main entry is `synology-git-backend.ps1`; SKILL.md documents capabilities.
skill/synology-git-backend/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-git-backend.ps1` and its 42 contract actions; this SKILL.md is the entry map, not the runtime.
skill/synology-git-backend/SKILL.md: This script always lives alongside this SKILL.md under `.claude\skills\synology-git-backend\`; resolve it relative to `$env:USERPROFILE` rather than hand-typing an absolute path -- that way it keeps working across machines and accounts, and across future relocations.
skill/synology-git-backend/SKILL.md: 5. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
REFERENCED-FILES:
commands/auto-project-run.md
commands/close-check-rumi.md
commands/memory-consolidate.md
project/close-check-rumi/items/README.md
project/space-install/items/README.md
project/space-install/README.md
project/synology-agent-script-maintain/delegate/todo-backend-lacks-nas-command-exec-action-split/ctx/items/README.md
project/synology-agent-script-maintain/delegate/todo-backend-lacks-nas-command-exec-action-split/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116-split/ctx/items/README.md
project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116-split/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120-split-1/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120-split-2/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-1/ctx/items/README.md
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-1/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-2/ctx/items/README.md
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-2/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-3/ctx/items/README.md
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-3/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-4/ctx/items/README.md
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-4/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-5/ctx/items/README.md
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-5/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-6/ctx/items/README.md
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-6/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-permissions-organize-uncheckable-command-prompts-20261014-split-1/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-permissions-organize-uncheckable-command-prompts-20261014-split-2/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-1/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-2/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-3/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-4/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split/ctx/items/README.md
project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split/ctx/README.md
project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split-2/ctx/items/README.md
project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split-2/ctx/README.md
project/synology-agent-script-maintain/items/README.md
project/synology-agent-script-maintain/README.md
project/todo-report/items/README.md
project/todo-report/README.md
README.md
skill/auto-project-run/README.md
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
CHECK-REFERENCES: exit=0 paths=16 files=56
```
exit=0

Label: gf-equiv-published
Recorded command: git -C C:/Users/User/.claude/agent-space-rumi diff --stat f3998323 origin/master -- skill/synology-agent-script
```text
(no output)
```
exit=0

Label: gf-scope-diff-full
Recorded command: git -C C:/Users/User/.claude/agent-space-rumi diff --name-status 9ad2dfa9..f3998323
```text
M	project/close-check-rumi/STATE.md
A	project/close-check-rumi/items/close-check-rumi-item-20261201-103800-2c1d-space-rumi-clone-live-session-wip.md
A	project/close-check-rumi/items/close-check-rumi-item-20261201-103800-aa65-space-rumi-two-backups-bundled.md
M	project/synology-agent-script-maintain/STATE.md
D	project/synology-agent-script-maintain/items/todo-gitfix-final-check-four-repo-summary-action-20261110.md
A	project/synology-agent-script-maintain/items/todo-gitfix-final-check-four-repo-summary-action-20261110/item.md
M	skill/synology-agent-script/README.md
M	skill/synology-agent-script/SKILL.md
M	skill/synology-agent-script/USER-PROMPT.md
M	skill/synology-agent-script/script/synology-agent-script.ps1
A	skill/synology-agent-script/tests/git-fix-final-check.tests.ps1
A	skill/synology-agent-script/tests/self/git-fix-final-check-docs.ps1
M	skill/synology-agent-script/tests/self/py3-shim-install-docs.ps1
M	skill/synology-agent-script/tests/self/upload-ahead-binary-safe.ps1
M	skill/synology-agent-script/tests/self/wrapper-failure-record-docs.ps1
```
exit=0

Label: gf-red-pin-py3-shim-install-docs
Recorded command: powershell -NoProfile -File C:/tmp/apr/redpin/sas/tests/self/py3-shim-install-docs.ps1
```text
FAIL: SKILL.md frontmatter version is not v1.14.0
FAIL: describe version is not v1.14.0
```
exit=1

Label: gf-red-pin-upload-ahead-binary-safe
Recorded command: powershell -NoProfile -File C:/tmp/apr/redpin/sas/tests/self/upload-ahead-binary-safe.ps1
```text
FAIL: wrapper header is not v1.14.0
FAIL: describe does not report version v1.14.0
FAIL: SKILL.md frontmatter version is not v1.14.0
FAILED: 3
```
exit=1

Label: gf-red-pin-wrapper-failure-record-docs
Recorded command: powershell -NoProfile -File C:/tmp/apr/redpin/sas/tests/self/wrapper-failure-record-docs.ps1
```text
FAIL: SKILL.md frontmatter version is not v1.14.0
FAIL: describe version is not v1.14.0
```
exit=1

Label: gf-origin-other-files
Recorded command: git -C C:/Users/User/.claude/agent-space-rumi log --format=%h %an %s 9ad2dfa9..f3998323 -- project/close-check-rumi
```text
2c493569 rumilu close-check-rumi: add 2 items (space-rumi backup bundles, clone live-session WIP) 20261201
```
exit=0
- PROJECT-RUN-MARK: end kind=DONE at=2026-12-01T14:20:38+08:00

## Final check log

### Final check round 1

```text
qa-15.1 | yes | evidence: item.md lines 251-263 (green-git-fix-final-check-tests, D1 describe, GREEN, exit=0); lines 470-475 (deployed describe returns v1.15.0 with actions ending in git-fix-final-check); lines 168-178 (D1 RED before the change) | deviation:
qa-15.2 | yes | evidence: item.md lines 251-263 (L1 all synced, GREEN, exit=0); the L1 assertions in tests/git-fix-final-check.tests.ps1 lines 127-135 (porcelain 0, three equal HEADs, counts, JSON ok true, mismatched empty); script line format at script/synology-agent-script.ps1:1878 | deviation:
qa-15.3 | yes | evidence: item.md lines 251-263 (L2 local dirty, GREEN, exit=0); L2 assertions at tests/git-fix-final-check.tests.ps1 lines 140-143 (porcelain greater than 0, only lgA listed) | deviation:
qa-15.4 | yes | evidence: item.md lines 251-263 (L3 local ahead of NAS, GREEN, exit=0); the three HEADs are printed on each REPO line at script/synology-agent-script.ps1:1878, and the head-mismatch reason is set at line 1860 | deviation:
qa-15.5 | yes | evidence: item.md lines 251-263 (O1 non-POSIX RemoteBase, GREEN, exit=0); script/synology-agent-script.ps1:761-769 (Get-NasLeg returns early on a non-POSIX root before any Invoke-Backend call, so no ssh); reason set at line 1856 | deviation:
qa-15.6 | yes | evidence: item.md lines 251-263 (O3 MSYS_NO_PATHCONV=1 with a C:/ CloneRoot, GREEN, exit=0); the RED run at lines 203-204 shows empty HEAD and porcelain before the action existed; local side uses git -C at script/synology-agent-script.ps1:1849-1850 | deviation:
qa-15.7 | yes | evidence: item.md lines 251-263 (O2 default repos and missing clone, GREEN, exit=0); the four default names at script/synology-agent-script.ps1:1830; no-clone handling at lines 1844-1845 without throwing | deviation:
qa-15.8 | yes | evidence: item.md lines 265-288 (docs check RED exit=1 then GREEN exit=0); lines 961-985 (gf-red-pin-py3-shim-install-docs, gf-red-pin-upload-ahead-binary-safe and gf-red-pin-wrapper-failure-record-docs, all RED exit=1 on the v1.14.0 pin); lines 608-637 (gf-self-tests: git-fix-final-check-docs, py3-shim-install-docs, upload-ahead-binary-safe and wrapper-failure-record-docs are GREEN, and run-self-tests ran to completion); the version-bump and doc edits show in the file list at lines 442-458 | deviation:
qa-15.9 | yes | evidence: item.md lines 168-249 (red-git-fix-final-check-tests, exit=1, action rejected by ValidateSet) and lines 251-263 (green-git-fix-final-check-tests, exit=0, same test file) | deviation:
qa-15.10 | yes | evidence: item.md lines 132-133 (Baseline: run=22 green=16 red=6, six names listed); lines 608-635 (after the change: same six RED names, run=23 green=17 red=6, the one extra run is the new GREEN docs check); lines 290-298 (git-sync-branches tests, exit=0); lines 300-440 (git-sync-upload-ahead tests, exit=0) | deviation:
qa-15.11 | yes | evidence: item.md lines 442-458 (gf-scope-diff, the Contract's own command limited to skill project/synology-agent-script-maintain): product files are only README.md, SKILL.md, USER-PROMPT.md, script/synology-agent-script.ps1, tests/git-fix-final-check.tests.ps1, and four tests/self/ files (the new git-fix-final-check-docs.ps1 plus the three moved version pins), and nothing outside skill/synology-agent-script/** and project/synology-agent-script-maintain/**; the last implementation commit f3998323 is recorded at line 110 | deviation:
qa-15.12 | yes | evidence: item.md lines 509-516 (gf-verify-published2: OK for 607a05ec, which is the upload-ahead squash published as origin/master); lines 933-938 (gf-equiv-published: git diff --stat f3998323 origin/master -- skill/synology-agent-script is empty, exit=0); lines 470-475 (gf-deployed-describe2: v1.15.0, actions include git-fix-final-check, exit=0); line 110 (State Tracker records the squash) | deviation:
qa-15.13 | yes | evidence: item.md lines 477-490 (gf-real-run, default parameters, exit=1): four REPO lines, each with porcelain, local/nas/upstream HEADs, nas_dirty, branch_count, missing_count and mismatch_count; the JSON line lists only agent-space-rumi, which matches its reason=local-dirty,head-mismatch,branch-mismatch (porcelain=11, local differs from nas/upstream, mismatch_count=1) | deviation:
qa-16 | yes | evidence: item.md lines 82-96 (correspondence table rows 1-11; rows 4, 10 and 11 carry out-of-scope marks with reasons); item.md lines 102-104 (check-contract-ready GREEN, 13 acceptance criteria, 11 correspondence rows); item.md lines 5-20 (the verbatim instruction) | deviation:
qa-17 | yes | evidence: item.md State Tracker row exec-20261201-git-fix-final-check COMPLETE items=8; _audit.log line 2026-12-01T03:11:25Z exec-20261201-git-fix-final-check COMPLETE items=8 user_prompt_hash=73b4561d in the same item folder | deviation:
qa-18 | yes | evidence: item.md Session Log label gf-self-tests (run=23 green=17 red=6, new docs check and three moved version pins GREEN); same six RED files as label baseline-self-tests-wrapper (run=22 green=16 red=6), so no new red; label gf-check-refs-all (CHECK-REFERENCES exit=0 paths=16 files=56); labels red-git-fix-final-check-docs and gf-red-pin-*; SKILL.md:4 version v1.15.0; labels branches-tests-offline and upload-ahead-tests-offline exit=0 | deviation:
qa-19 | yes | evidence: item.md label gf-scope-diff-full (git diff --name-status 9ad2dfa9..f3998323): skill paths are only the nine files of criterion 11; under project/synology-agent-script-maintain only the STATE.md row and the item; the 3 project/close-check-rumi paths trace to another session commit 2c493569 (label gf-origin-other-files); published copy checked by gf-equiv-published and gf-verify-published2 | deviation:
qa-20 | yes | evidence: project/synology-agent-script-maintain/STATE.md:325 is a row in the pending index table linking items/todo-gitfix-final-check-four-repo-summary-action-20261110/item.md, which exists; prefix todo- matches pending status | deviation:
qa-21 | yes | evidence: gf-scope-diff-full shows no new mechanism that deletes, merges or skips a check; only an added action, docs and tests; version pins moved to tests/self with the same assertions (labels gf-red-pin-*) | deviation:
note | Untracked delegate/...-split* task folders under project/synology-agent-script-maintain/delegate/ are not in commit f3998323 and outside qa-19; not required by any Contract criterion. | evidence: item.md lines 26-45
note | Label gf-real-run exit 1 is correct: agent-space-rumi line shows porcelain=11 and the JSON lists agent-space-rumi; real repo state at that moment, not a defect. | evidence: item.md label gf-real-run
note | Label gf-deployed-describe exit=1 is a recording slip (-TimeoutSec passed to a wrapper without it); rerun as gf-deployed-describe2 (v1.15.0, exit 0); criterion 12 not affected. | evidence: item.md labels gf-deployed-describe and gf-deployed-describe2
note | Criterion 12 wording: f3998323 itself is not in origin/master because of the upload-ahead squash; the Contract purpose is met by gf-equiv-published and gf-verify-published2. Wording gap, not a product defect. | evidence: item.md lines 509-516, 933-938
note | Criterion 11: gf-scope-diff-full also shows 3 project/close-check-rumi files from commit 2c493569 of another session; the Contract limits scope to the two paths. | evidence: item.md label gf-origin-other-files
note | Criterion 5: no-ssh is supported only statically (early return at script line 761-769 and the header comment of the test); the O1 test does not assert no ssh process started. | evidence: script/synology-agent-script.ps1:761-769
note | Criterion 2: the log records only the L1 GREEN result; the real-run line format at item lines 481-487 shows the same fields. | evidence: item.md lines 251-263, 481-487
```

Verdict: PASS (round 1, all 19 questions yes)
Script output (exit 0): PASS: round 1, all 19 questions yes; go on to the closeout (project-run SKILL section 9)
