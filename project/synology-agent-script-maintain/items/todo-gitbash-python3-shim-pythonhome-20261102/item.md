# git-bash 沒有可用的 python3，每次要手動接 shim 加 PYTHONHOME

- 建立：2026-11-02（/close-check-rumi Intent 2：不需要 LLM 介入的固定動作）
- 類型：固定動作待腳本化
- Priority：中

## 現象

這台 PC 的 git-bash 裡 `python3`／`python` 不能直接用（Windows Store alias 或找不到 stdlib）。2026-11-02 session 每次跑 framework／agent-space-rumi 的 Python 腳本（`archive_item.py`、`check_state_items_consistency.py`、local-queue 的 `cut-task.py` 等）都要先手動組這段：

```
P=/c/tmp/lq1102/py; export PYTHONHOME=$(cygpath -m /c/Users/User/AppData/Local/Programs/Python/Python313) PATH="$P:$PATH" PYTHONUTF8=1 MSYS_NO_PATHCONV=1
```

其中 `/c/tmp/lq1102/py` 是臨時做的 `python3` shim 目錄；腳本路徑還必須寫成 `C:/tmp/...`（寫 `/c/tmp/...` 在 `MSYS_NO_PATHCONV=1` 下變成 `C:\c\tmp` 找不到檔），並加 `</dev/null`。

## 建議下一步

做成固定入口（例如 `synology-agent-script` 的一個 action 或 `~/.claude` 下的 `py3` wrapper），自動找 Python313、設 PYTHONHOME／PYTHONUTF8，轉換 `/c/...` 腳本路徑後執行；是否動手、放哪個 asset，由使用者另行裁示（本項只記錄這個固定動作存在）。

## 本地佇列

執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-gitbash-python3-shim-pythonhome-20261102.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| todo-gitbash-python3-shim-pythonhome-20261102-split | `delegate/todo-gitbash-python3-shim-pythonhome-20261102-split/out/` | 撤下（handoff：已 collect，無待處理 task） |
| todo-gitbash-python3-shim-pythonhome-20261102-split-c1 | `delegate/todo-gitbash-python3-shim-pythonhome-20261102-split-c1/out/` | 撤下（handoff：已 collect，無待處理 task） |
| todo-gitbash-python3-shim-pythonhome-20261102-split-c2 | `delegate/todo-gitbash-python3-shim-pythonhome-20261102-split-c2/out/` | 撤下（handoff：已 collect，無待處理 task） |
| todo-gitbash-python3-shim-pythonhome-20261102-split-c5 | `delegate/todo-gitbash-python3-shim-pythonhome-20261102-split-c5/out/` | 撤下（handoff：已 collect，無待處理 task） |
| todo-gitbash-python3-shim-pythonhome-20261102-split-c6 | `delegate/todo-gitbash-python3-shim-pythonhome-20261102-split-c6/out/` | 撤下（handoff：已 collect，無待處理 task） |
| todo-gitbash-python3-shim-pythonhome-20261102-split-c7 | `delegate/todo-gitbash-python3-shim-pythonhome-20261102-split-c7/out/` | 撤下（handoff：已 collect，無待處理 task） |

## 執行指示

（2026-11-27，/auto-project-run review-7）

# 第 1 段：git-bash 有可用的 python3，不必每次手接 shim 與 PYTHONHOME

- 目標：git-bash 有可用的 python3，不必每次手接 shim 與 PYTHONHOME。
- 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。
- 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa。
- 做法：在 synology-agent-script 提供固定的 shim 安裝或呼叫方式（含 PYTHONHOME），裝好後用 `python3 -c` 驗證；補測試並更新 SKILL。
- 本輪授權：使用者 2026-11-27 AskUserQuestion 回答「全部授權本輪改並發布（建議）」。
- 已裁決：
  - 使用者 2026-11-27 AskUserQuestion 回答「全部做，放進 synology-agent-script（建議）」。

## Contract

### 目標與必須存在的成果

讓這台 PC 的 git-bash 有可用的 `python3`／`python`，不必每次手動接 shim、設 PYTHONHOME 或改寫腳本路徑。做法：在 synology-agent-script wrapper 新增 action `py3-shim-install`，把一個固定的 shim 目錄（內含 bash 形式的 `python3`、`python`）裝好，shim 內自動帶 PYTHONHOME 與 PYTHONUTF8、把 `/c/...` 形式的參數轉成 `C:/...` 後執行 Python313；可選 `-AddToBashrc` 把該目錄放進 `~/.bashrc` 的 PATH 最前面。

成果：(a) wrapper 新 action 與對應離線測試；(b) wrapper 版本 v1.14.0、SKILL.md／README.md／USER-PROMPT.md 同步；(c) 已經 synology-git-backend 發布；(d) 本機實際安裝並用 `python3 -c` 驗證。範圍外：synology-git-backend（不改，所以不需 SPEC 同步與 /sgb-spec-gate）、其他 skill、其他電腦的安裝（各機自己執行同一個 action）、替呼叫端加 `</dev/null`。

### 驗收標準

1. wrapper 有 action `py3-shim-install`：`describe` 輸出的 `actions` 含它，`version` 為 `v1.14.0`；evidence：`skill/synology-agent-script/tests/py3-shim-install.tests.ps1` 的 describe 斷言 GREEN（結束碼 0）。
2. 以暫存目錄當 `-ShimDir` 執行 `py3-shim-install` 後，該目錄有 `python3` 與 `python` 兩個檔，輸出 JSON 的 `ok` 為 true、含 `shim_dir`、`python_home`；在 Git Bash 內只把該目錄放到 PATH 最前面、且未設 PYTHONHOME，`python3 -c "print(40+2)"` 與 `python -c "print(40+2)"` 都印 `42`；evidence：同一測試檔的安裝與執行斷言 GREEN。
3. `/c/...` 形式的腳本路徑在 `MSYS_NO_PATHCONV=1` 下也能執行：測試先寫一個 `.py` 到暫存目錄，用 `python3 /c/<該路徑>` 跑，印出預期內容；evidence：同一測試檔的路徑轉換斷言 GREEN。
4. 重複執行是冪等的：連跑兩次 `-ShimDir` 同一目錄，第二次也 `ok:true` 且檔案內容不變；加 `-AddToBashrc -BashrcPath <暫存檔>` 連跑兩次，暫存 bashrc 內該區塊（以固定標記包住）恰好出現一次，第二次輸出的 `bashrc` 為 `present`；沒給 `-AddToBashrc` 時 `bashrc` 為 `skipped` 且不建立或改動 bashrc 檔；evidence：同一測試檔的冪等斷言 GREEN。
5. 找不到 Python 時失敗封閉：`-PythonHome` 指向沒有 `python.exe` 的目錄時，結束碼非 0、輸出 `ok:false` 與 `reason`（`python-not-found`）、不寫任何 shim 檔；evidence：同一測試檔的失敗斷言 GREEN。
6. 文件同步：`skill/synology-agent-script/SKILL.md` frontmatter `version: v1.14.0`，且 SKILL.md、README.md 都描述 `py3-shim-install`（含 `-ShimDir`、`-AddToBashrc`）；`USER-PROMPT.md` 附上本次使用者原話；evidence：`skill/synology-agent-script/tests/self/` 新增的內容斷言腳本（RED 先於修改）經 `run-self-tests.ps1` 為 GREEN。
7. 先寫測試再實作：`py3-shim-install.tests.ps1` 與第 6 條的內容斷言腳本，在實作與文件修改前各跑一次為 RED（結束碼非 0，原因是 action 不存在或文件沒有描述），實作後 GREEN；evidence：`script/record-command.ps1` 把 RED 與 GREEN 輸出分別記進 item `## Session Log`。
8. 既有測試不退化：基線紅名單固定存在 item 的 `## Baseline` 段（修改前跑完 wrapper `run-self-tests` 並把每個紅項名稱寫進該段，沒有紅項就寫「無」）；修改後 wrapper `run-self-tests` 的紅項必須全部列在 `## Baseline` 段，不在該段的紅項即為 no；wrapper 既有測試 `git-sync-upload-ahead.tests.ps1` 離線項結束碼 0；evidence：`script/record-command.ps1` 記進 item `## Session Log` 的輸出。
9. 範圍限制：改動只動 `skill/synology-agent-script/**` 與 `project/synology-agent-script-maintain/**`；evidence：`git diff --name-only fe3a26dfb3aad77269919f1a30a1a20392244438..<本 item 最後一個實作發布 commit，記在 item State Tracker 分支表> -- skill project/synology-agent-script-maintain` 列出的路徑全在這兩個目錄內，記進 item `## Session Log`。；本次實際改動的檔案逐一列出：`script/synology-agent-script.ps1`、`tests/self/py3-shim-install-docs.ps1`、`tests/self/upload-ahead-binary-safe.ps1`、`tests/self/wrapper-failure-record-docs.ps1`（後兩個只更新版本釘選到 v1.14.0），全在 `skill/synology-agent-script/**` 內；文件與測試檔逐一列出：`SKILL.md`、`README.md`、`USER-PROMPT.md`、`tests/py3-shim-install.tests.ps1`
10. 發布與部署後成立（總檢查在發布與安裝之後才跑）：變更已經 wrapper `git-sync-upload-ahead` 發布，backend `verify-published` 對本 run 的 commit 通過；`~/.claude/skills/synology-agent-script` 部署位置的 ps1 `describe` 版本為 `v1.14.0` 且 actions 含 `py3-shim-install`；evidence：`verify-published` 與 `describe` 輸出，記進 item `## Session Log`。
11. 實機通過：在這台機器用部署位置的 wrapper 對預設 shim 目錄執行 `py3-shim-install -AddToBashrc`（預設 `-BashrcPath` 為使用者家目錄的 `.bashrc`）後，開一個新的 Git Bash（`bash -lc`）不手動設 PATH 與 PYTHONHOME，`python3 -c "print(40+2)"` 印 `42`，`command -v python3` 指到 shim 目錄；evidence：該指令輸出與驗證輸出記進 item `## Session Log`。

### 使用者原話對照表

| # | verbatim sentence | pointer |
|---|---|---|
| 1 | git-bash 沒有可用的 python3，每次要手動接 shim 加 PYTHONHOME | 2, 3, 11 |
| 2 | 做成固定入口（例如 `synology-agent-script` 的一個 action …），自動找 Python313、設 PYTHONHOME／PYTHONUTF8，轉換 `/c/...` 腳本路徑後執行 | 1 to 5 |
| 3 | 腳本路徑還必須寫成 `C:/tmp/...`（寫 `/c/tmp/...` 在 `MSYS_NO_PATHCONV=1` 下變成 `C:\c\tmp` 找不到檔），並加 `</dev/null` | 3；`</dev/null` 部分 out of scope: 那是呼叫端的重導向，shim 不能代為加上 |
| 4 | 目標：git-bash 有可用的 python3，不必每次手接 shim 與 PYTHONHOME。 | 2, 11 |
| 5 | 做法：在 synology-agent-script 提供固定的 shim 安裝或呼叫方式（含 PYTHONHOME），裝好後用 `python3 -c` 驗證；補測試並更新 SKILL。 | 1 to 7, 11 |
| 6 | 改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD | 7, 8（Contract 先 commit、TDD RED 先於實作由本 run 流程保證） |
| 7 | 改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate | out of scope: 本 item 不改 synology-git-backend，範圍限制見第 9 條 |
| 8 | 發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa | 10；/gate-qa 為本 run 的總檢查，不是成品需求 |
| 9 | 全部授權本輪改並發布（建議） | 9, 10 |
| 10 | 全部做，放進 synology-agent-script（建議） | 1, 9 |
| 11 | 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。 | out of scope: 只規定衝突時以哪份文件為準，不是成品需求；本 run 改 SKILL.md／README.md 時遵守，不另設標準 |
| 12 | 這台 PC 的 git-bash 裡 `python3`／`python` 不能直接用（Windows Store alias 或找不到 stdlib）；其中 `/c/tmp/lq1102/py` 是臨時做的 `python3` shim 目錄 | 2, 3, 11 |

### 收尾後驗證（DONE 之後才做，不列入驗收標準）

- 改 `done-` 前綴、STATE.md 移到已完成、`archive_item.py` 封存：由主 session 於收尾後執行並把結果記進 item。

### Contract check output

`check-contract-ready.ps1`：GREEN: Contract is ready (11 acceptance criteria, 12 correspondence rows)

## Baseline

Wrapper `run-self-tests` before any change (cc37b5e6 tree, recorded in Session Log label baseline-wrapper-self-tests): run=21 green=15 red=6. Red list:

- local-readme-matches-remote-noop-confirmed.ps1
- nas-leg-msys-warning.ps1
- ps1-ascii-and-portability.ps1
- skill-md-seven-classifications.ps1
- synology-git-backend-invariants-reverified.ps1
- upload-ahead-publish-chain.ps1

## State Tracker

| branch | state | note |
| --- | --- | --- |
| exec-20261201-py3-shim-install | COMPLETE | items=8; last implementation publish commit 05a1d6cd |

- 下一步：check-references、run-self-tests、check-gate-ready、/gate-qa、結案

## Contract review log

Dispatch issued for round 1.

Dispatch issued for round 1.

Dispatch issued for round 1.

### Round 1 (2026-12-01)

contract-review-1 | no | evidence: item Contract correspondence table | deviation: the 執行指示 "核心運作文件" sentence had no row (note: 現象 alias/shim sentences not listed). Fixed by rows 11 and 12 (commit 13b0bb3c).
contract-review-2 | yes
contract-review-3 | yes

### Round 2 (2026-12-01)

contract-review-1 | yes | evidence: item Contract correspondence table rows 1-12; the </dev/null, /sgb-spec-gate and document-precedence sentences are marked out of scope with reasons | deviation:
contract-review-2 | yes | evidence: item Contract criteria 1-11; criteria 1-6 each decided by a named test or self-test result, criterion 8 pinned to ## Baseline, criterion 9 gives a literal start hash and takes its end from the State Tracker branch table | deviation:
contract-review-3 | yes | evidence: item Contract criteria 7-11 each name the record location and the pass condition | deviation:

Verdict: CONTRACT REVIEW PASS (round 2).

## Session Log

- 2026-12-01 Contract committed (b1881a97, 13b0bb3c), review round 2 PASS (1f75a53a), converted to folder (edfb5146). Next: start mark, baseline, TDD.
- PROJECT-RUN-MARK: start at=2026-12-01T05:51:46+08:00

Label: baseline-wrapper-self-tests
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
GREEN upload-ahead-msys-root-and-commit-body.ps1
RED upload-ahead-publish-chain.ps1: exit code 1: FAIL: describe actions differ from the v1.3.9 list: [describe,skills-drift,skills-sync-folder,skills-add,skills-delete,skills-init,skills-show-config,memory-rea
GREEN upload-base-real-tip.ps1
GREEN upload-guard-wrapper-base-commit.ps1
GREEN wrapper-failure-record-docs.ps1
SELF-TESTS: run=21 green=15 red=6
SELF-TESTS-EXIT: 1
```
exit=1

Label: red-py3-shim-install-tests
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-space-rumi/skill/synology-agent-script/tests/py3-shim-install.tests.ps1
```text
FAIL: A1: describe version is 'v1.13.0', expected v1.14.0
FAIL: A1: describe actions lacks py3-shim-install
FAIL: B1: install exit code 1: C:\Users\User\.claude\agent-space-rumi\skill\synology-agent-script\script\synology-agent-script.ps1 : Cannot validate a
rgument on parameter 'Action'. The argument "py3-shim-install" does not belong to the set "describe,skills-drift,skills
-sync-folder,skills-add,skills-delete,skills-init,skills-show-config,memory-read,memory-write,memory-list,memory-find,m
emory-update-index,archive-move,executions-audit,guarded-replace,git-sync-status,git-sync-ff,git-sync-test-merge,git-sy
nc-upload-ahead,git-sync-branches,git-archive-branches,git-snapshot-backup,git-delete-branches" specified by the Valida
teSet attribute. Supply an argument that is in the set and then try the command again.
    + CategoryInfo          : InvalidData: (:) [synology-agent-script.ps1], ParentContainsErrorRecordException
    + FullyQualifiedErrorId : ParameterArgumentValidationError,synology-agent-script.ps1

FAIL: B1: ok is not true: C:\Users\User\.claude\agent-space-rumi\skill\synology-agent-script\script\synology-agent-script.ps1 : Cannot validate a
rgument on parameter 'Action'. The argument "py3-shim-install" does not belong to the set "describe,skills-drift,skills
-sync-folder,skills-add,skills-delete,skills-init,skills-show-config,memory-read,memory-write,memory-list,memory-find,m
emory-update-index,archive-move,executions-audit,guarded-replace,git-sync-status,git-sync-ff,git-sync-test-merge,git-sy
nc-upload-ahead,git-sync-branches,git-archive-branches,git-snapshot-backup,git-delete-branches" specified by the Valida
teSet attribute. Supply an argument that is in the set and then try the command again.
    + CategoryInfo          : InvalidData: (:) [synology-agent-script.ps1], ParentContainsErrorRecordException
    + FullyQualifiedErrorId : ParameterArgumentValidationError,synology-agent-script.ps1

FAIL: B1: python3 shim missing
FAIL: B1: python shim missing
FAIL: B2/C1: shim files or Git Bash missing, cannot run
FAIL: D1: second install not ok: C:\Users\User\.claude\agent-space-rumi\skill\synology-agent-script\script\synology-agent-script.ps1 : Cannot validate a
rgument on parameter 'Action'. The argument "py3-shim-install" does not belong to the set "describe,skills-drift,skills
-sync-folder,skills-add,skills-delete,skills-init,skills-show-config,memory-read,memory-write,memory-list,memory-find,m
emory-update-index,archive-move,executions-audit,guarded-replace,git-sync-status,git-sync-ff,git-sync-test-merge,git-sy
nc-upload-ahead,git-sync-branches,git-archive-branches,git-snapshot-backup,git-delete-branches" specified by the Valida
teSet attribute. Supply an argument that is in the set and then try the command again.
    + CategoryInfo          : InvalidData: (:) [synology-agent-script.ps1], ParentContainsErrorRecordException
    + FullyQualifiedErrorId : ParameterArgumentValidationError,synology-agent-script.ps1

FAIL: D2: first -AddToBashrc bashrc is not 'added': C:\Users\User\.claude\agent-space-rumi\skill\synology-agent-script\script\synology-agent-script.ps1 : Cannot validate a
rgument on parameter 'Action'. The argument "py3-shim-install" does not belong to the set "describe,skills-drift,skills
-sync-folder,skills-add,skills-delete,skills-init,skills-show-config,memory-read,memory-write,memory-list,memory-find,m
emory-update-index,archive-move,executions-audit,guarded-replace,git-sync-status,git-sync-ff,git-sync-test-merge,git-sy
nc-upload-ahead,git-sync-branches,git-archive-branches,git-snapshot-backup,git-delete-branches" specified by the Valida
teSet attribute. Supply an argument that is in the set and then try the command again.
    + CategoryInfo          : InvalidData: (:) [synology-agent-script.ps1], ParentContainsErrorRecordException
    + FullyQualifiedErrorId : ParameterArgumentValidationError,synology-agent-script.ps1

FAIL: D2: second -AddToBashrc bashrc is not 'present': C:\Users\User\.claude\agent-space-rumi\skill\synology-agent-script\script\synology-agent-script.ps1 : Cannot validate a
rgument on parameter 'Action'. The argument "py3-shim-install" does not belong to the set "describe,skills-drift,skills
-sync-folder,skills-add,skills-delete,skills-init,skills-show-config,memory-read,memory-write,memory-list,memory-find,m
emory-update-index,archive-move,executions-audit,guarded-replace,git-sync-status,git-sync-ff,git-sync-test-merge,git-sy
nc-upload-ahead,git-sync-branches,git-archive-branches,git-snapshot-backup,git-delete-branches" specified by the Valida
teSet attribute. Supply an argument that is in the set and then try the command again.
    + CategoryInfo          : InvalidData: (:) [synology-agent-script.ps1], ParentContainsErrorRecordException
    + FullyQualifiedErrorId : ParameterArgumentValidationError,synology-agent-script.ps1

FAIL: D2: bashrc test file was not created
FAIL: D3: without -AddToBashrc bashrc is not 'skipped': C:\Users\User\.claude\agent-space-rumi\skill\synology-agent-script\script\synology-agent-script.ps1 : Cannot validate a
rgument on parameter 'Action'. The argument "py3-shim-install" does not belong to the set "describe,skills-drift,skills
-sync-folder,skills-add,skills-delete,skills-init,skills-show-config,memory-read,memory-write,memory-list,memory-find,m
emory-update-index,archive-move,executions-audit,guarded-replace,git-sync-status,git-sync-ff,git-sync-test-merge,git-sy
nc-upload-ahead,git-sync-branches,git-archive-branches,git-snapshot-backup,git-delete-branches" specified by the Valida
teSet attribute. Supply an argument that is in the set and then try the command again.
    + CategoryInfo          : InvalidData: (:) [synology-agent-script.ps1], ParentContainsErrorRecordException
    + FullyQualifiedErrorId : ParameterArgumentValidationError,synology-agent-script.ps1

FAIL: E1: ok is not false: C:\Users\User\.claude\agent-space-rumi\skill\synology-agent-script\script\synology-agent-script.ps1 : Cannot validate a
rgument on parameter 'Action'. The argument "py3-shim-install" does not belong to the set "describe,skills-drift,skills
-sync-folder,skills-add,skills-delete,skills-init,skills-show-config,memory-read,memory-write,memory-list,memory-find,m
emory-update-index,archive-move,executions-audit,guarded-replace,git-sync-status,git-sync-ff,git-sync-test-merge,git-sy
nc-upload-ahead,git-sync-branches,git-archive-branches,git-snapshot-backup,git-delete-branches" specified by the Valida
teSet attribute. Supply an argument that is in the set and then try the command again.
    + CategoryInfo          : InvalidData: (:) [synology-agent-script.ps1], ParentContainsErrorRecordException
    + FullyQualifiedErrorId : ParameterArgumentValidationError,synology-agent-script.ps1

FAIL: E1: reason is not python-not-found: C:\Users\User\.claude\agent-space-rumi\skill\synology-agent-script\script\synology-agent-script.ps1 : Cannot validate a
rgument on parameter 'Action'. The argument "py3-shim-install" does not belong to the set "describe,skills-drift,skills
-sync-folder,skills-add,skills-delete,skills-init,skills-show-config,memory-read,memory-write,memory-list,memory-find,m
emory-update-index,archive-move,executions-audit,guarded-replace,git-sync-status,git-sync-ff,git-sync-test-merge,git-sy
nc-upload-ahead,git-sync-branches,git-archive-branches,git-snapshot-backup,git-delete-branches" specified by the Valida
teSet attribute. Supply an argument that is in the set and then try the command again.
    + CategoryInfo          : InvalidData: (:) [synology-agent-script.ps1], ParentContainsErrorRecordException
    + FullyQualifiedErrorId : ParameterArgumentValidationError,synology-agent-script.ps1
```
exit=1

Label: red-py3-shim-install-docs
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-space-rumi/skill/synology-agent-script/tests/self/py3-shim-install-docs.ps1
```text
FAIL: SKILL.md lacks 'py3-shim-install'
FAIL: SKILL.md lacks '-ShimDir'
FAIL: SKILL.md lacks '-AddToBashrc'
FAIL: README.md lacks 'py3-shim-install'
FAIL: README.md lacks '-ShimDir'
FAIL: README.md lacks '-AddToBashrc'
FAIL: USER-PROMPT.md lacks the py3-shim-install request
FAIL: SKILL.md frontmatter version is not v1.14.0
FAIL: describe version is not v1.14.0
```
exit=1

Label: green-py3-shim-install-tests
Recorded command: powershell -NoProfile -File skill/synology-agent-script/tests/py3-shim-install.tests.ps1
```text
OK py3-shim-install scenarios GREEN
```
exit=0

Label: green-py3-shim-install-docs
Recorded command: powershell -NoProfile -File skill/synology-agent-script/tests/self/py3-shim-install-docs.ps1
```text
OK py3-shim-install documented, versions v1.14.0
```
exit=0

Label: after-wrapper-self-tests
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/skills/execute-item/script/run-self-tests.ps1 -AssetPath skill/synology-agent-script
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
RED script-version-v1-3-8.ps1: exit code 1: [FAIL] 2 issue(s):
RED skill-md-seven-classifications.ps1: reads outside the repo ('C:\\\\Users\\\\[A-Za-z0-9_'); a self-test only reads files committed inside the repo
RED synology-git-backend-invariants-reverified.ps1: reads outside the repo ('C:\Users\Synology\.claude\skills\synology-git-backend'); a self-test only reads files committed inside the repo
RED upload-ahead-binary-safe.ps1: exit code 1: FAIL: describe does not report version v1.13.0
RED upload-ahead-dirty-verified.ps1: exit code 1: FAIL: versions differ: header v1.13.0 describe v1.14.0 SKILL.md v1.14.0
GREEN upload-ahead-msys-root-and-commit-body.ps1
RED upload-ahead-publish-chain.ps1: exit code 1: FAIL: describe actions differ from the v1.3.9 list: [describe,skills-drift,skills-sync-folder,skills-add,skills-delete,skills-init,skills-show-config,memory-rea
GREEN upload-base-real-tip.ps1
GREEN upload-guard-wrapper-base-commit.ps1
RED wrapper-failure-record-docs.ps1: exit code 1: FAIL: SKILL.md frontmatter version is not v1.13.0
SELF-TESTS: run=22 green=12 red=10
SELF-TESTS-EXIT: 1
```
exit=1

Label: after-wrapper-self-tests-2
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/skills/execute-item/script/run-self-tests.ps1 -AssetPath skill/synology-agent-script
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

Label: crit10-deployed-describe
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/skills/synology-agent-script/script/synology-agent-script.ps1 -Action describe
```text
{"name":"synology-agent-script","version":"v1.14.0","actions":["describe","skills-drift","skills-sync-folder","skills-add","skills-delete","skills-init","skills-show-config","memory-read","memory-write","memory-list","memory-find","memory-update-index","archive-move","executions-audit","guarded-replace","git-sync-status","git-sync-ff","git-sync-test-merge","git-sync-upload-ahead","git-sync-branches","git-archive-branches","git-snapshot-backup","git-delete-branches","py3-shim-install"]}
```
exit=0

Label: crit11-real-bash-login
Recorded command: C:/Program Files/Git/bin/bash.exe -lc python3 -c "print(40+2)"; command -v python3
```text
/usr/bin/bash: -c: line 1: syntax error near unexpected token `('
/usr/bin/bash: -c: line 1: `python3 -c print(40+2); command -v python3'
```
exit=2

Label: crit11-real-bash-login-2
Recorded command: C:/Program Files/Git/bin/bash.exe -l C:/tmp/apr/crit11.sh
```text
42
/c/Users/User/.claude/py3-shim/python3
PYTHONHOME_unset_in_parent=unset
```
exit=0

Label: crit10-verify-published
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/skills/synology-git-backend/synology-git-backend.ps1 -Action verify-published -RemoteHost rumi725p.synology.me -Port 23231 -SshUser root -SshKey C:/Users/User/.ssh/id_ed25519 -RemoteRoot /home/jenkins/agent-space-rumi -Commit 05a1d6cd -BranchName master
```text
main tree (jenkins host) HEAD:  05a1d6cd6df6ac3768193281b2a0e4df9e15e3e3
upstream (origin) tip:  05a1d6cd6df6ac3768193281b2a0e4df9e15e3e3
OK verify-published: commit 05a1d6cd6df6ac3768193281b2a0e4df9e15e3e3 is in origin/master (05a1d6cd6df6ac3768193281b2a0e4df9e15e3e3).
```
exit=0
