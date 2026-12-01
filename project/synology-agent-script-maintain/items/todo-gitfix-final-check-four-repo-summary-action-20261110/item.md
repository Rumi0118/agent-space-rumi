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

- 本地佇列：已回收 4（PASS：split、c4、c8、c16）、BLOCKED 14、取消 0；本段標「撤下」，由 /project-run 自己做（2026-12-01 handoff）。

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
