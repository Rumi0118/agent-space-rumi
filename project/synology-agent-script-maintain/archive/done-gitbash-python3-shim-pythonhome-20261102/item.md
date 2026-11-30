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

- final check: gate-qa PASS recorded (round 2, 17 questions yes). next: closeout section 9.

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

Label: check-references
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/skills/project-run/script/check-references.ps1 -RepoRoot C:/Users/User/.claude/agent-space-rumi -Paths skill/synology-agent-script/script/synology-agent-script.ps1,skill/synology-agent-script/tests/self/py3-shim-install-docs.ps1,skill/synology-agent-script/tests/self/upload-ahead-binary-safe.ps1,skill/synology-agent-script/tests/self/wrapper-failure-record-docs.ps1,skill/synology-agent-script/tests/py3-shim-install.tests.ps1,skill/synology-agent-script/SKILL.md,skill/synology-agent-script/README.md,skill/synology-agent-script/USER-PROMPT.md,project/synology-agent-script-maintain/items/todo-gitbash-python3-shim-pythonhome-20261102.md,project/synology-agent-script-maintain/items/todo-gitbash-python3-shim-pythonhome-20261102/item.md,project/synology-agent-script-maintain/items/todo-gitbash-python3-shim-pythonhome-20261102/_audit.log
```text
DELETED: project/synology-agent-script-maintain/items/todo-gitbash-python3-shim-pythonhome-20261102.md
README.md: Already a pro? Just edit this README.md and make it your own. Want to make it easy? [Use the template at the bottom](#editing-this-readme)!
commands/auto-project-run.md: 3. 專案所維護的 asset 的 `README.md`／`SKILL.md`（以及其 command 檔）。
commands/auto-project-run.md: - 由沒參與本輪改動、唯讀的 fresh subagent 回答，只給位置（simply-check 的 `SKILL.md`、targets、sources），不給說明；一個 subagent 可一次答多個 item，每個 item 一行答案。主 session 不自己回答，答案行原樣帶到 review-8。
commands/auto-project-run.md: 跑 `python3 skill/auto-project-run/script/list_runnable.py <專案根目錄> [--base <資料夾>]`，它依共用「item 內的交接段」的定義逐項判定（輸出格式見 `skill/auto-project-run/SKILL.md`）。處理過的 item 會因封存或新增 `- [ ]` 待裁決而不再列入。`RUNNABLE-COUNT 0` 就跳到 run-8。輸出最後一行 `NEXT:` 直接寫出下一步：有可跑的 item 時是排在最前面的 `RUNNABLE` 路徑，沒有時是 `run-8`；照這一行接著做就是下一步（2026-10-30 使用者裁示「先改機制／提案 1 照你說的方式修改」，原文見 `skill/auto-project-run/USER-PROMPT.md`）。
commands/auto-project-run.md: 1. `STATE.md`／`README.md` 明示的核心參照文件（例如 `AGENT-ENVIRONMENT-ARCHITECTURE.md`）。
commands/auto-project-run.md: 3. 專案所維護的 asset 的 `README.md`／`SKILL.md`（以及其 command 檔）。
commands/auto-project-run.md: 對每個仍待辦的項目，檢查它要修改的範圍（會動到的檔案、資產、環境）是不是本專案的負責範圍。負責範圍以 review-0 的核心文件為準（例如 `STATE.md` 的「範疇」段、`README.md`、`TARGET.md`）。
commands/auto-project-run.md: - **不在範圍內，且能確定負責的專案**（依據本專案核心文件、或對方專案 `STATE.md` 的「範疇」段／`README.md`；分列、切 task、本地佇列的機制 item 屬 token-saving，見 review-3）：移到該專案。
commands/auto-project-run.md: - `## 待裁決`：run 寫入（run-4、run-5）。每個問題一條，格式 `- [ ] <日期> <問題：發生了什麼、卡在哪、可能的處理方式> 已試：<用過的現成工具與結果> 出處：<卡住它的 SPEC 章節或使用者原話>`，不得與該 item「已裁決」的答案矛盾（2026-11-02 使用者裁示，原文見 `skill/auto-project-run/USER-PROMPT.md`）。寫入前，理由先照 `[[project-run]]` SKILL 第 6 節過 `[[simply-check]]`，答案行附在條目下一行；答 no 的照該節不寫（2026-11-11 使用者：「agent 需要裁決的理由也要經過 /simply-check」）。review 問完後改成 `- [x]`，並在下一行縮排寫 `裁決（<日期>）：<使用者回答原文>`。
commands/auto-project-run.md: - sources：review-0 的核心運作文件，以及記錄使用者裁示原話的 `USER-PROMPT.md`／item。
commands/auto-project-run.md: - `no`：把答案行以日期標記追加到 item 文末（不改原文），照 simply-check「Fixing a no」交由該 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。
commands/auto-project-run.md: 跑 `python3 skill/auto-project-run/script/list_runnable.py <專案根目錄> [--base <資料夾>]`，它依共用「item 內的交接段」的定義逐項判定（輸出格式見 `skill/auto-project-run/SKILL.md`）。處理過的 item 會因封存或新增 `- [ ]` 待裁決而不再列入。`RUNNABLE-COUNT 0` 就跳到 run-8。輸出最後一行 `NEXT:` 直接寫出下一步：有可跑的 item 時是排在最前面的 `RUNNABLE` 路徑，沒有時是 `run-8`；照這一行接著做就是下一步（2026-10-30 使用者裁示「先改機制／提案 1 照你說的方式修改」，原文見 `skill/auto-project-run/USER-PROMPT.md`）。
commands/auto-project-run.md: 選定的 item 有 `## 本地佇列` 段時，由 `/project-run` 的 `--handoff` 步驟（`[[project-run]]` SKILL 第 2 節步驟 0）回收已 `PASS` 的 task、撤下還沒跑的 task，本模式不自己做；`/project-run` 用回收的成果寫 Contract、跑 gate，不重做本地佇列已做完的工作（2026-11-02 使用者裁示「也套用」，原文見 `skill/auto-project-run/USER-PROMPT.md`）。
commands/auto-project-run.md: 讀 `STATE.md` 與 `items/` 底下每一項（含資料夾形式的 `items/<prefix>-<slug>/item.md`）。逐項對照核心文件與 repo／環境的實際狀態，判定為以下其一，每一種對應一個封存前綴（`[[asset-set]]` §1「Archive-only prefixes」）：
commands/auto-project-run.md: 執行指示不寫分列、切 task 或重切的步驟：這些是本地佇列（review-4 的 split-all 與 Worker 串接）的職責；`/project-run` 在 `--handoff` 回收後直接處理 item 目標（2026-11-10 使用者：「project-run 執行的時候做回收之後就直接處理 item 目標」「分切的責任歸類是 /home/jenkins/agent-framework/commands/local-item.md 的職責」）。
commands/close-check-rumi.md: 1. 執行 `skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath <本專案目錄> -FixOrphan`。腳本以檔名為鍵，對每個 ORPHANED 檔案補一列索引（冪等，重複執行不會重複列），並輸出 `FIXED: <path>`；排除 `README.md` 與 `_` 開頭檔案。
commands/memory-consolidate.md: | SKILL | 描述「做某件事該怎麼做／要避開什麼」，且有對應的現有 SKILL（掃 `~/.claude/skills/*/SKILL.md` 與 agent-space-rumi、agent-framework 的 `skill/`） | 併入該 SKILL 的 SKILL.md；慣例見 `asset-set` SKILL（規則放 SKILL.md、累積的踩雷放 wiki） |
project/space-install/README.md:   `agent-workspace-maintain` 專案負責，見該專案 `README.md`）
skill/auto-project-run/README.md: - 封存機制（`archive_item.py`，含 `--base`，以及 `check_archive_prefixes.py`）屬公用機制，放在 agent-framework 的 `project-run`（`skills/project-run/script/`，SKILL 第 9 節），本資產不放（2026-11-02 使用者：機制類的應該要在 agent-framework，auto-project-run 只是個人習慣；原話見 `USER-PROMPT.md`）。
skill/auto-project-run/README.md: - `hooks/hook-stop-auto-run-guard.ps1` 是 Stop hook，只讀 transcript：最後一個人輸入是 `/auto-project-run` 且參數含 `--run`、之後最後一次執行 `list_runnable.py` 的 Bash 指令印出的 `RUNNABLE-COUNT <N>` 還沒有或不是 0，就擋下結束回合；別的指令印出的數字不算，印過 0 之後 `list_runnable.py` 又印出非 0 會重新擋（2026-11-10 使用者：他上次跑也沒有跑到0就停下來了；原話見 `USER-PROMPT.md`）並在 reason 給 NEXT（run-4、run-6、run-7）；其他情況都不擋。它和 agent-framework 的 project-run hook 互不引用（2026-11-09 使用者：可以用 hook 但是兩個不要混在一起；原話見 `USER-PROMPT.md`）。自測 `tests/self/self-test-run-mode-stop-guard.ps1` 通過。
skill/auto-project-run/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/auto-project-run/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/auto-project-run/SKILL.md: 6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
skill/auto-project-run/SKILL.md: Run mode step run-1. Read-only. Walks `items/` (base inferred from `STATE.md` links, or given by `--base`), takes every file-form `<prefix>-x.md` and folder-form `<prefix>-x/item.md` whose prefix is `todo-`, `contract-`, `plan-`, `execute-` or `qa-`, and classifies it by the item handoff sections defined in `commands/auto-project-run.md`:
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
skill/git-fix/SKILL.md: Read `README.md` first to confirm the goal: four repos, three layers, fully synced. Deploy-layer method details belong to agent-framework's `framework-lifecycle` skill (`## Install flow`); this file records the order and the judgment calls.
skill/git-fix/SKILL.md: 1. Read `README.md`.
skill/git-fix/SKILL.md:    - This session's own, or traceable through `git log` / `_audit.log` / STATE / items to an author session that has ended with complete content (for example an execute-item branch logged `COMPLETE`) -> publish it with wrapper `git-sync-upload-ahead` (it rebases a clean diverged clone onto `origin/<branch>` and checks the result with `verify-published`).
skill/git-fix/SKILL.md: Anything not fixed or merely set aside (a `backup/pre-sync-*` branch with others' content, a diverged repo with backup branch, a setup smoke timeout) becomes a three-part item (phenomenon / why the agent cannot handle it / suggested next step) in the owning project's `items/` with its `STATE.md` row; publish it through Part A step 3. The owning project is the one whose item or session produced the backed-up content (find it through the commit message, `_audit.log` or the item that names the touched files), not the project of the command that called git-fix; when no owner can be found, say so in the report. The suggested next step names the merge: which commits to rebase or cherry-pick onto which branch. Items that depend on that content get a `## 待裁決` entry pointing at it. An item records what was backed up or what failed; it never replaces the alignment itself.
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
skill/permission-lifecycle/README.md: - 完整 hook 邏輯、I/O 契約、CLI 參數判準、目錄結構、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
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
skill/synology-agent-script/README.md: - skills-delete performs the asset-set-mandated archive flow (remote tar.gz to 08-archive/skill/, original path removed, committed, pushed) through synology-git-backend.ps1's `write` (archive upload, independent call) + `remove-commit` (original path removal and commit+push, atomic within a single remote-lock hold) actions -- see SKILL.md "skills-delete implementation note" for why write stays a separate call and what the prior three-step (write/remove/publish) design's failure gap was
skill/synology-agent-script/README.md: - executions-audit 依 `_audit.log` 的 COMPLETE 紀錄列出 executions 目錄下可清理的 execution_id 目錄（預設只列出不改動）；加 `-Archive` 時每個候選只走 archive-move（壓縮、SHA256 驗證後才移除原件），目的 zip 已存在則 SKIP-EXISTS 不覆蓋，缺目錄或缺 `_audit.log` 時失敗關閉，動作本身不直接刪除
skill/synology-agent-script/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-agent-script.ps1` and its actions below; this SKILL.md is the entry map, not the runtime.
skill/synology-agent-script/SKILL.md: All actions are invoked via `synology-agent-script.ps1 -Action <name>`.
skill/synology-agent-script/SKILL.md: `py3-shim-install` (v1.14.0) gives Git Bash a working `python3` and `python`. It writes two extensionless bash shims into `-ShimDir` (default `~/.claude/py3-shim`). Each shim exports `PYTHONHOME` (the highest `%LOCALAPPDATA%\Programs\Python\Python3*` that holds `python.exe`, or `-PythonHome`) and `PYTHONUTF8=1`, converts any argument of the form `/<drive>/...` to `<drive>:/...` with `cygpath -m` (so a `/c/...` script path works under `MSYS_NO_PATHCONV=1`), then runs that `python.exe`. Install is idempotent: a file is rewritten only when its content differs. `-AddToBashrc` appends a marker block (`py3-shim-install begin` .. `end`) that puts the shim directory first on PATH in `-BashrcPath` (default `~/.bashrc`); the result field `bashrc` is `added`, `present` (marker already there, file untouched) or `skipped` (no `-AddToBashrc`, file never touched). A Git Bash check then runs `python3 -c 'print(40+2)'` with `PYTHONHOME` unset and expects 42. Output: one JSON line `{ok, shim_dir, python_home, files, bashrc, verified}`. Fail-closed: no `python.exe` found gives `{ok:false, reason:'python-not-found'}`, exit 1 and no file written; a failed Git Bash check gives `reason:'verify-failed'` and exit 1. Offline test: `tests/py3-shim-install.tests.ps1`.
skill/synology-agent-script/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for the current session.
skill/synology-agent-script/SKILL.md: 2. If the current task conflicts with `README.md` bullets, stop and clarify with the user before proceeding.
skill/synology-agent-script/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/synology-agent-script/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/synology-agent-script/SKILL.md: 6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
skill/synology-agent-script/SKILL.md: whose name equals the `execution_id` of a COMPLETE record in `_audit.log`
skill/synology-agent-script/SKILL.md: - Fail-closed: a missing `-ExecutionsDir` or a missing `_audit.log` exits
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/README.md: - `synology-git-backend.ps1` 提供 42 個契約動作（status / read / write / list / remove / move / publish / describe / rev-parse / diff-paths / find / grep / log / archive-plan / revert-and-sync / push-files / verify-published / delete-branch / write-commit / remove-commit / nas-rev-sync / nas-commit-native / sync-upload-ahead / rebase-continue / merge-ff / fetch-upstream-ref / realign-main-tree / reclaim-uploads / branch-heads / push-branch / snapshot-backup / archive-branch / bundle-branch / retire-branch / queue-hold / queue-release / sync-local-clone / record-note / stash-list / stash-show / stash-drop），寫入類動作全部帶 baseline-guard（`remove`/`remove-commit`/`nas-commit-native` 除外——刪除操作、以及直接 commit 既有 dirty 內容的操作，沒有單一「新內容」blob 可比對雜湊，語意由 SKILL.md 定義）
skill/synology-git-backend/README.md: - Header 版本、`describe` 輸出的 `version`、SKILL.md frontmatter `version` 三處必須一致；三者目前已一併收斂到 v2.37.0（v2.37.0：新增 `init-identity-config`，本機建立 backend 自己的身分設定檔，已存在不覆蓋；）v2.36.0（v2.36.0：`record-note` 新增 `-Result FAIL:<CODE>`，失敗寫成 `FAIL:<CODE>` 列、不給時仍是 NOTE，其他值一律 ARGUMENT_INVALID 不寫列，表不可用時進 backlog 結果不變；）v2.35.0（v2.35.0：新增唯讀 `stash-list`／`stash-show` 與受保護的 `stash-drop`；`stash-show` 逐檔比對 stash（含 `stash^3` 未追蹤檔）與 NAS 工作樹、上游 tip，新內容相同或刪除型已不存在就算已存在，輸出每檔 `present` 與整份 `all_present`；`stash-drop -Ref <完整 sha>` 重新比對，只有 `all_present` 為 true 才丟，其餘 BLOCKED 不動 stash；）v2.34.0（v2.34.0：新增 `sync-local-clone`（realign → 驗證發布 sha 在 origin/master → 建 backup branch → 才 reset 本機 clone，任一步失敗不動 clone 並寫「git 排隊」表）與 `record-note`（`-Summary`／`-Detail` 寫一列 NOTE，密碼類字串先遮掉），測試 `tests/sync-local-clone-record-note.tests.ps1`；v2.33.0：git 排隊分頁加 I..M 欄，見下方 v2.33.0 條；v2.32.0：新增 git 排隊試算表（`git-queue-sheet.ps1`，見下一條）與 `queue-hold`／`queue-release` 兩個動作，測試 `tests/git-queue-sheet.tests.ps1`、`tests/self/git-queue-sheet-v2320.ps1`；v2.31.0：新增 `bundle-branch`（把 NAS 分支存成可還原驗證過的 git bundle 到 `/home/jenkins/git-bundles/<repo>/`）與 `retire-branch`（不 force、tip 必須吻合，在上游與 NAS 一起刪分支）；測試 `tests/bundle-retire.tests.ps1`；v2.30.0：新增 `snapshot-backup`（把 NAS 工作樹未 commit 的內容以暫存 index 備份成 `backup/pre-sync-<ts>` 分支並推上游驗證，`-Align` 另存 tar 後把工作樹清乾淨）與 `archive-branch`（不會 merge 的分支在 NAS 與上游改名為 `archive/<b>`，驗證後才刪舊名，內容不丟）；git-fix 不再需要原生 ssh；測試 `tests/snapshot-archive.tests.ps1`；v2.29.0：新增唯讀 `branch-heads`（列出 NAS 工作樹與上游的 `refs/heads`）與 `push-branch`（不 force，把指定分支在 NAS 與上游補成同一個 SHA，分歧、缺漏、被 secret scanner 擋都失敗且不動兩邊）；測試 `tests/branch-sync.tests.ps1`；v2.28.0：新增 `reclaim-uploads`——`push-files` 留在 NAS 主樹的自己的殘留，僅在工作副本與呼叫端本機檔逐位元相同時才還原／移除，任何一條無法證明是自己的就整批 BLOCKED 不動；測試 `tests/self/reclaim-uploads-behavior.ps1`、`tests/reclaim-uploads.tests.ps1`；v2.27.0：新增 `realign-main-tree`——分歧的 NAS 主工作樹，逐 commit 逐檔證明本地獨有 commit 的內容上游已有同一份 blob 才對齊到上游 tip，否則停下並列出差異，測試 `tests/self/realign-main-tree-behavior.ps1`、`tests/realign-main-tree.tests.ps1`；v2.26.0：帶 `-BaseCommit` 時上傳守門只看上游、不再看 `.basehash` sidecar，缺 sidecar、sidecar 過時或殘留舊 sidecar 都不再被拒，新測試 `tests/sidecar-free-upload.tests.ps1`；前一版 v2.25.0 讓 `fetch-upstream-ref` 與 `merge-ff` 取得真正的上游 tip：NAS 主工作樹落後時報 `MAIN TREE LAGS UPSTREAM`，`merge-ff` 以 HEAD 實測核對；前一版 v2.24.1 為 SPEC gate 最終修正：所有重試路徑先查狀態再動作（revert-and-sync、rebase-continue、merge-ff、delete-branch 無事可做回 ALREADY_SYNCED，detached push 與 temp-worktree 建立重試先探測），push 後探測未確認上游 tip 的發布回 PARTIAL / PUBLISHED_UNVERIFIED 而非 COMPLETED，SKILL.md 的 `-Force` 與 COMPLETED 敘述更正，新增 permission hook 呼叫形式測試；v2.24.0 為文件與死碼清理：移除只作用於舊 claude-skills repo 的 taxonomy rule engine 與 auto-skill-sync 死碼、companion 腳本退役移入 `archive/`、SKILL.md 新增 action 選擇表，各 action 行為不變；publish 的 pull 步驟自 AC5 起不再使用 `--autostash`（下列 v2.17.0／v2.18.1 為當時的歷史描述）；v2.23.0 在 `sync-upload-ahead` 發布成功後，對 FileMap 的 `local` 若是本機 clone 內該已發布路徑的工作副本且 blob 與發布 commit 相同就還原（印 `RESTORED:`），blob 不同只印 `LEFT:` 不動，發布流程不再在 clone 留下已發布檔的未提交副本，測試 `tests/self/publish-restore-local-copy.ps1`；v2.22.1 修正 `fetch-upstream-ref` 在沒有 config.json、不帶身分參數時仍先讀身分設定而失敗：local-only 判斷移到讀 config 之前，其他 action 行為不變，測試 `tests/self/fetch-upstream-ref-no-identity-config.ps1`；v2.22.0 新增 Upload guard（見下一條）；v2.21.0 新增 Upstream baseline rule（見下一條）；v2.20.0 新增 `read -Ref`：`-Action read -Ref <ref>` 讀取該 ref 已 commit 的內容並登記同一基準的 baseline，詳見下一條；v2.19.0 新增 `merge-ff`：NAS 主工作樹乾淨時，用 `git merge --ff-only` 把 NAS 側分支（裸名稱）或剛 fetch 的上游（`origin/<目前分支>`）快轉進目前分支，不 push；髒樹、detached HEAD、分支不存在、非 HEAD 後代一律拒絕；`delete-branch` 遇到上游沒有的 NAS 專屬分支時略過第二跳、仍刪本地；測試 `tests/merge-ff.tests.ps1`（live NAS 拋棄式 repo）；v2.18.1 為 `rebase-continue` 推送補強：卡住期間上游前進導致 push 被拒時，照 publish 的 pull 步驟（`pull --rebase --autostash`）整合一次再推，整合又衝突就停在 rebase 中並列出未合併檔，改好後再跑一次；已無 rebase 但有未推 commit 時直接走推送段、不需 `-Paths`；測試 `tests/rebase-continue.tests.ps1` R5／R6；v2.18.0 新增 `rebase-continue`：NAS 主工作樹停在 rebase 衝突時，先用 `write` 把衝突檔改好，再用本動作收尾；`-Paths` 必須剛好等於未合併檔清單、檔內不得殘留衝突標記，才會 `git add`＋`rebase --continue`＋依分支名 push，取代「請使用者允許原生 ssh」；測試 `tests/rebase-continue.tests.ps1`（live NAS 拋棄式 repo）；v2.17.1 為純文件：SKILL.md 新增 Bash 工具呼叫慣例——一律以 `powershell -NoProfile -File "<入口>" -Action ...` 直接呼叫入口，不用變數前綴＋`-Command "& $backend"`、不加 `export MSYS_NO_PATHCONV` 前綴，才會命中既有 `-File` allow rule，不新增任何 allow rule；測試 `tests/self/synology-git-backend-call-convention-v2171.ps1`；v2.17.0 為 publish 的 pull 步驟改成 `git pull --rebase --autostash origin <目前分支>`：peer session 的 unstaged／staged 髒檔不再造成 `cannot pull with rebase: You have unstaged changes`，多值 `branch.<n>.merge` 不再出現 `Cannot rebase onto multiple branches`；push 同樣指定分支名（含 `-SkipRebase`／staged 殘留而跳過 rebase 時，只要分支存在於 origin）；detached HEAD 或分支不在 origin 時退回不帶分支名的 `--autostash` 並印 WARNING；autostash 無法乾淨還原時保留 stash 並印 WARNING、commit 仍會推送；peer 原本已 staged 的變更經 autostash 還原後變成 unstaged（內容與刪除都保留，只是 index 狀態需重新 add）；`-SkipRebase` 不跑 pull 的行為不變；測試 `tests/publish-pull-autostash.tests.ps1`（live NAS 拋棄式 repo）；v2.16.0 新增連線參數預設身分：`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` 省略時由 `identity-defaults.ps1` 的 `Resolve-IdentityDefaults` 從 backend 自己的 `%APPDATA%\synology-git-backend\config.json`（`remoteHost`/`port`/`sshUser`/`sshKey`；環境變數 `SGB_CONFIG_PATH` 可覆寫路徑）補齊，只讀這一份檔、不讀其他資產的 config；顯式參數永遠優先；`-RemoteRoot` 永遠不從 config 補、仍須明示；config 不存在或缺欄位時報錯並點名欄位與預期路徑；測試 `tests/identity-defaults.tests.ps1`（離線）與 `tests/identity-defaults-live.tests.ps1`（live，在 NAS 的 /tmp/sgb-* 拋棄式 repo 內執行、結束即移除，NAS 不可達時 SKIP）；v2.15.0（v2.15.0 新增 opt-in `sync-upload-ahead -TempWorktree`：NAS 主工作樹有無關髒改動時改走一次性 detached worktree 發布；僅在髒檔與上傳/刪除範圍重疊時拒絕；`-SkipRebase` 在此模式無效、NAS 本地分支會落後 origin 直到下次 pull（`read`/`verify-published`/`diff-paths`/`nas-rev-sync` 在此之前看到舊內容）、dirty probe 與建 worktree 之間有 TOCTOU 視窗、與 peer 共用 `.git` 的 ref/worktree 鎖仍可能衝突；稽核寫入 `publish-tempworktree-audit.log` 或 `-AuditLogPath`；wrapper 一律傳 `-Force`；預設行為不變；v2.14.1 為 publish 大量 `-Paths` 分塊；v2.14.0 為 `remove`/`remove-commit` 順手清掉變空的父目錄、`write`/`write-commit` 上傳後驗證遠端檔案大小；v2.12.0 新增 `nas-rev-sync`/`nas-commit-native`/`sync-upload-ahead` 三個動作時 bump；v2.13.0 為 publish 已 staged 刪除／rename 舊路徑修復；v2.13.1 為 Git Bash `-RemoteRoot` 路徑被 MSYS 改寫的自動還原；v2.13.2 為 Git Bash 本機路徑參數 `/c/...` 自動轉 `C:\...`）
skill/synology-git-backend/README.md: - MEMORY `[[reference-asset-storage-path-synology-git-backend-script]]` 是本機安裝路徑的權威來源；原本記載在此的兩筆舊 MEMORY slug 經 2026-10-02 全文搜尋確認已不存在、已從 SKILL.md 的 Related MEMORY slugs 表移除（細節見 SKILL.md 同表下方附註）；呼叫慣例請見本檔下方「呼叫慣例與已知陷阱」一節
skill/synology-git-backend/README.md: - Action 選擇與阻擋處理（SPEC 第 4 節；表格與完整規則在 SKILL.md「Action selection」）：單檔更新用 `write`、單檔上傳＋提交＋發布用 `write-commit`、單路徑刪除並發布用 `remove-commit`、多檔批次發布用 `push-files`、多檔上傳 NAS 成單一 commit 用 `sync-upload-ahead`、提交遠端既有的指定路徑用 `publish -Paths`、驗證第二跳用 `verify-published`、檢查 NAS 工作樹用 `nas-rev-sync`；範圍外 dirty files 預設停止，`-IgnoreNoise` 與 `-Force` 是不同的旗標、都不是一般故障排除手段，失敗時只照結果的 `safe_next_action` 做下一步，不改用 `-Force`、盲目重試、換 action 或加寬 allow rule；呼叫端只在結果 `published: true` 且 `verified: true`、並且 `verify-published`（NAS 工作樹用 `nas-rev-sync`）通過後才可回報任務完成；後端結果的 `status: COMPLETED` 是 action status（該 action 自己的步驟做完），不是呼叫端的 completion claim：`COMPLETED` 且 `published: false` 表示什麼都沒發布（dry-run rehearsal、`merge-ff`、`write` 等），push 後探測未確認上游 tip 則回 `PARTIAL` / `PUBLISHED_UNVERIFIED`；`-Force` 只跳過三個拒絕（`.basehash` 基準檢查、`move` 目的地已存在、`archive-plan` 同日碰撞），不豁免 upload-guard
skill/synology-git-backend/README.md: - Git Bash 呼叫本工具不需要 `export MSYS_NO_PATHCONV=1`／`MSYS2_ARG_CONV_EXCL='*'` 前綴（SKILL.md「呼叫慣例」）：`-RemoteRoot` 被 MSYS 改寫時由 `Resolve-RemoteRoot` 自動還原（v2.13.1+），本機路徑參數 `-LocalFile`/`-MessageFile`/`-SshKey`/`-FileMapFile`/`-AuditLogPath` 若收到 `/c/...` 由 `Resolve-LocalPath` 自動轉成 `C:\...`（v2.13.2+）；只有 `/tmp` 開頭的 `-RemoteRoot` 要寫成 `//tmp/...`
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/SKILL.md: description: PowerShell script asset -- synology-git backend for asset-storage-path. Main entry is `synology-git-backend.ps1`; SKILL.md documents capabilities.
skill/synology-git-backend/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-git-backend.ps1` and its 42 contract actions; this SKILL.md is the entry map, not the runtime.
skill/synology-git-backend/SKILL.md: This script always lives alongside this SKILL.md under `.claude\skills\synology-git-backend\`; resolve it relative to `$env:USERPROFILE` rather than hand-typing an absolute path -- that way it keeps working across machines and accounts, and across future relocations.
skill/synology-git-backend/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for the current session.
skill/synology-git-backend/SKILL.md: 2. If the current task conflicts with `README.md` bullets, stop and clarify with the user before proceeding.
skill/synology-git-backend/SKILL.md: 1. Read `README.md` -- understand the intended outcome for this session.
skill/synology-git-backend/SKILL.md: 3. Self-review against `README.md`'s goal bullets before declaring done.
skill/synology-git-backend/SKILL.md: 5. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
REFERENCED-FILES:
commands/auto-project-run.md
commands/close-check-rumi.md
commands/memory-consolidate.md
project/space-install/README.md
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
CHECK-REFERENCES: exit=0 paths=11 files=22
```
exit=0

Label: run-self-tests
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

Label: check-references-2
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/skills/project-run/script/check-references.ps1 -RepoRoot C:/Users/User/.claude/agent-space-rumi -Paths skill/synology-agent-script/script/synology-agent-script.ps1,skill/synology-agent-script/tests/self/py3-shim-install-docs.ps1,skill/synology-agent-script/tests/self/upload-ahead-binary-safe.ps1,skill/synology-agent-script/tests/self/wrapper-failure-record-docs.ps1,skill/synology-agent-script/tests/py3-shim-install.tests.ps1,skill/synology-agent-script/SKILL.md,skill/synology-agent-script/README.md,skill/synology-agent-script/USER-PROMPT.md,project/synology-agent-script-maintain/STATE.md,project/synology-agent-script-maintain/items/todo-gitbash-python3-shim-pythonhome-20261102.md,project/synology-agent-script-maintain/items/todo-gitbash-python3-shim-pythonhome-20261102/item.md,project/synology-agent-script-maintain/items/todo-gitbash-python3-shim-pythonhome-20261102/_audit.log
```text
DELETED: project/synology-agent-script-maintain/items/todo-gitbash-python3-shim-pythonhome-20261102.md
README.md: Already a pro? Just edit this README.md and make it your own. Want to make it easy? [Use the template at the bottom](#editing-this-readme)!
commands/auto-project-run.md: 3. 專案所維護的 asset 的 `README.md`／`SKILL.md`（以及其 command 檔）。
commands/auto-project-run.md: - 由沒參與本輪改動、唯讀的 fresh subagent 回答，只給位置（simply-check 的 `SKILL.md`、targets、sources），不給說明；一個 subagent 可一次答多個 item，每個 item 一行答案。主 session 不自己回答，答案行原樣帶到 review-8。
commands/auto-project-run.md: 跑 `python3 skill/auto-project-run/script/list_runnable.py <專案根目錄> [--base <資料夾>]`，它依共用「item 內的交接段」的定義逐項判定（輸出格式見 `skill/auto-project-run/SKILL.md`）。處理過的 item 會因封存或新增 `- [ ]` 待裁決而不再列入。`RUNNABLE-COUNT 0` 就跳到 run-8。輸出最後一行 `NEXT:` 直接寫出下一步：有可跑的 item 時是排在最前面的 `RUNNABLE` 路徑，沒有時是 `run-8`；照這一行接著做就是下一步（2026-10-30 使用者裁示「先改機制／提案 1 照你說的方式修改」，原文見 `skill/auto-project-run/USER-PROMPT.md`）。
commands/auto-project-run.md: 1. `STATE.md`／`README.md` 明示的核心參照文件（例如 `AGENT-ENVIRONMENT-ARCHITECTURE.md`）。
commands/auto-project-run.md: 3. 專案所維護的 asset 的 `README.md`／`SKILL.md`（以及其 command 檔）。
commands/auto-project-run.md: 對每個仍待辦的項目，檢查它要修改的範圍（會動到的檔案、資產、環境）是不是本專案的負責範圍。負責範圍以 review-0 的核心文件為準（例如 `STATE.md` 的「範疇」段、`README.md`、`TARGET.md`）。
commands/auto-project-run.md: - **不在範圍內，且能確定負責的專案**（依據本專案核心文件、或對方專案 `STATE.md` 的「範疇」段／`README.md`；分列、切 task、本地佇列的機制 item 屬 token-saving，見 review-3）：移到該專案。
commands/auto-project-run.md: - `## 待裁決`：run 寫入（run-4、run-5）。每個問題一條，格式 `- [ ] <日期> <問題：發生了什麼、卡在哪、可能的處理方式> 已試：<用過的現成工具與結果> 出處：<卡住它的 SPEC 章節或使用者原話>`，不得與該 item「已裁決」的答案矛盾（2026-11-02 使用者裁示，原文見 `skill/auto-project-run/USER-PROMPT.md`）。寫入前，理由先照 `[[project-run]]` SKILL 第 6 節過 `[[simply-check]]`，答案行附在條目下一行；答 no 的照該節不寫（2026-11-11 使用者：「agent 需要裁決的理由也要經過 /simply-check」）。review 問完後改成 `- [x]`，並在下一行縮排寫 `裁決（<日期>）：<使用者回答原文>`。
commands/auto-project-run.md: - sources：review-0 的核心運作文件，以及記錄使用者裁示原話的 `USER-PROMPT.md`／item。
commands/auto-project-run.md: - `no`：把答案行以日期標記追加到 item 文末（不改原文），照 simply-check「Fixing a no」交由該 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。
commands/auto-project-run.md: 跑 `python3 skill/auto-project-run/script/list_runnable.py <專案根目錄> [--base <資料夾>]`，它依共用「item 內的交接段」的定義逐項判定（輸出格式見 `skill/auto-project-run/SKILL.md`）。處理過的 item 會因封存或新增 `- [ ]` 待裁決而不再列入。`RUNNABLE-COUNT 0` 就跳到 run-8。輸出最後一行 `NEXT:` 直接寫出下一步：有可跑的 item 時是排在最前面的 `RUNNABLE` 路徑，沒有時是 `run-8`；照這一行接著做就是下一步（2026-10-30 使用者裁示「先改機制／提案 1 照你說的方式修改」，原文見 `skill/auto-project-run/USER-PROMPT.md`）。
commands/auto-project-run.md: 選定的 item 有 `## 本地佇列` 段時，由 `/project-run` 的 `--handoff` 步驟（`[[project-run]]` SKILL 第 2 節步驟 0）回收已 `PASS` 的 task、撤下還沒跑的 task，本模式不自己做；`/project-run` 用回收的成果寫 Contract、跑 gate，不重做本地佇列已做完的工作（2026-11-02 使用者裁示「也套用」，原文見 `skill/auto-project-run/USER-PROMPT.md`）。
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
commands/close-check-rumi.md: 1. 執行 `skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath <本專案目錄> -FixOrphan`。腳本以檔名為鍵，對每個 ORPHANED 檔案補一列索引（冪等，重複執行不會重複列），並輸出 `FIXED: <path>`；排除 `README.md` 與 `_` 開頭檔案。
commands/close-check-rumi.md: 依序執行下列八步。**本 command 只描述流程順序與參數覆蓋，不展開方法細節**——各步驟的方法一律以其委派對象為準。步驟 1 全程只讀；步驟 2 套用本機 MEMORY 的刪除清單、上傳本機 MEMORY 快照並更新計畫表，非只讀（寫入本機 MEMORY 與 agent-space-rumi 的 `project/close-check-rumi/memory/`，不執行 `--apply`）；步驟 3 依 `/git-fix` 主動把三層拉到完全同步，非只讀；步驟 4、5 依 `/git-fix` 在 verify 判定非 `OK`（含 `DIRTY`）時，接著把狀態拉齊，並非只讀；步驟 6 無條件執行,將本次執行中遇到的能力外事項記錄成待辦；步驟 6 另會先重驗既有待辦、自行封存現象已不成立者（寫入 `items/`／`archive/`／`STATE.md`）；步驟 7 執行 `/permissions-organize` 稽核並整理 allow rule,非唯讀（會寫入 settings.json）。
commands/close-check-rumi.md: > 1. Intent 2 中不需要 LLM 介入的固定動作 → 立刻加入待辦存到 `/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain`，不等使用者回覆、這層沒有前提條件。「加入待辦」只是記錄該動作存在，跟「動手解決該動作本身」是兩件事——後者仍需使用者另外裁示，不因為前者已無條件執行而跳過。寫完 item 後、發布前，對該目標專案跑 `skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath <目標專案目錄> -FixOrphan`（腳本對任一專案通用），讓 `STATE.md` 有對應索引列，並與新 item 同一個 commit 發布；exit 非 0 不發布。
commands/close-check-rumi.md: 執行過程中若遇到 agent 沒有能力直接處理的事情（例如：被 hook/自動模式權限分類器擋下、需要人工判斷才能定案的合併衝突或治理資產版本落差、其他 session 併發中尚未完成的工作等），依現象分類，逐項寫成三段式（現象／為什麼 agent 不能直接處理／建議下一步）記錄到 `agent-space-rumi/project/close-check-rumi` 的待辦事項（新 item 檔名為 `items/close-check-rumi-item-<YYYYMMDD-HHMMSS>-<4 位隨機 hex>-<slug>.md`，以時間戳加短 hash 取代「取現有最大編號加 1」，避免併發 session 撞號；舊有數字編號的檔案維持原名；`STATE.md` 索引列由下方腳本新增，不手動編輯（下方「重驗既有待辦」自行封存時，改該 item 自己已解決列者除外）；有既有項目關聯時用 `[[slug]]` 互相參照）。本 command 執行完使用者即關閉視窗、不會回覆，這一步不等待使用者確認、沒有前提條件，記錄內容必須交代完整（現象、原因、建議下一步都要寫清楚），不能只留標題或摘要等使用者事後補完。
commands/close-check-rumi.md: 2. 現象已不成立且屬事實類（不涉及需要使用者價值裁示的取捨）→ 自行 `rename-then-archive`（`git mv` 到 `archive/`），並只修改該 item 自己在 `STATE.md` 的索引列為已解決（連結改指向 `archive/` 下的新路徑）、註明驗證依據與日期（`-FixOrphan` 只補列、不改既有列，故此列由本規則手動改）。封存與其 `STATE.md` 變更在同一個 `--only` commit 發布。
commands/close-check-rumi.md: 5. 自行封存的 item 於步驟 8 回報時，以其 `STATE.md` 已解決列逐項列出作為佐證。
commands/close-check-rumi.md: 本步驟執行完畢前，固定對本專案 `STATE.md` 與 `items/`／`archive/` 目錄做一次機械化一致性核對與補列：
commands/close-check-rumi.md: 回報不得以「待使用者裁示」「待使用者決定」等需要使用者即時回覆才能續行的語氣收尾——本 command 執行完使用者即關閉視窗、不會回覆，任何留待回覆的措辭都會造成資訊遺失。開始彙整本步驟的報告前，先確認本次執行所有需要日後人工判斷的事實都已依步驟 6 落地到檔案（三段式待辦，或對應專案的 `STATE.md`／`items`）；報告只能引用這些已落地檔案的路徑作為佐證，不能把尚未落地的事實直接當作回報內容本身。
commands/memory-consolidate.md: | SKILL | 描述「做某件事該怎麼做／要避開什麼」，且有對應的現有 SKILL（掃 `~/.claude/skills/*/SKILL.md` 與 agent-space-rumi、agent-framework 的 `skill/`） | 併入該 SKILL 的 SKILL.md；慣例見 `asset-set` SKILL（規則放 SKILL.md、累積的踩雷放 wiki） |
project/close-check-rumi/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/close-check-rumi/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/space-install/README.md:   `agent-workspace-maintain` 專案負責，見該專案 `README.md`）
project/space-install/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/space-install/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-backend-lacks-nas-command-exec-action-split/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-backend-lacks-nas-command-exec-action-split/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-backend-lacks-nas-command-exec-action-split/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116-split/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116-split/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116-split/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120-split-1/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120-split-2/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-1/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-1/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-1/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-2/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-2/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-2/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-3/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-3/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-3/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-4/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-4/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-4/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-5/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-5/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-5/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-6/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-6/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-6/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-permissions-organize-uncheckable-command-prompts-20261014-split-1/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-permissions-organize-uncheckable-command-prompts-20261014-split-2/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-1/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-2/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-3/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-4/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split-2/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split-2/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split-2/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/todo-report/README.md: - 待辦事項：項目少時直接寫在 `STATE.md`；變多或單件內容變長時，一件一檔放 `items/todo-<slug>.md`，完成後搬到 `archive/`
project/todo-report/README.md: - SNQ 整組每周報告（週會，每週一 14:00～15:00 @10B101；我是參與者，不是 Host）：從中蒐集指派給我的任務、release 時程與跟我主持的會議有關的提醒，整理進 `STATE.md`。每週一檔 `meetings/snq-weekly/<YYYY-MM-DD>.md`（日期＝週會當天），存該週段落、拿掉截圖
project/todo-report/README.md: - SynoCam UI autotest：NAS `/home/jenkins/agent-workspace/synocam/synocam-web-ui-autotest/STATE.md` 的「主要運作順序」四階段與「階段 item 索引」。
project/todo-report/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/todo-report/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
skill/auto-project-run/README.md: - 封存機制（`archive_item.py`，含 `--base`，以及 `check_archive_prefixes.py`）屬公用機制，放在 agent-framework 的 `project-run`（`skills/project-run/script/`，SKILL 第 9 節），本資產不放（2026-11-02 使用者：機制類的應該要在 agent-framework，auto-project-run 只是個人習慣；原話見 `USER-PROMPT.md`）。
skill/auto-project-run/README.md: - `hooks/hook-stop-auto-run-guard.ps1` 是 Stop hook，只讀 transcript：最後一個人輸入是 `/auto-project-run` 且參數含 `--run`、之後最後一次執行 `list_runnable.py` 的 Bash 指令印出的 `RUNNABLE-COUNT <N>` 還沒有或不是 0，就擋下結束回合；別的指令印出的數字不算，印過 0 之後 `list_runnable.py` 又印出非 0 會重新擋（2026-11-10 使用者：他上次跑也沒有跑到0就停下來了；原話見 `USER-PROMPT.md`）並在 reason 給 NEXT（run-4、run-6、run-7）；其他情況都不擋。它和 agent-framework 的 project-run hook 互不引用（2026-11-09 使用者：可以用 hook 但是兩個不要混在一起；原話見 `USER-PROMPT.md`）。自測 `tests/self/self-test-run-mode-stop-guard.ps1` 通過。
skill/auto-project-run/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/auto-project-run/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/auto-project-run/SKILL.md: 6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
skill/auto-project-run/SKILL.md: Run mode step run-1. Read-only. Walks `items/` (base inferred from `STATE.md` links, or given by `--base`), takes every file-form `<prefix>-x.md` and folder-form `<prefix>-x/item.md` whose prefix is `todo-`, `contract-`, `plan-`, `execute-` or `qa-`, and classifies it by the item handoff sections defined in `commands/auto-project-run.md`:
skill/auto-project-run/SKILL.md: Run mode step run-1. Read-only. Walks `items/` (base inferred from `STATE.md` links, or given by `--base`), takes every file-form `<prefix>-x.md` and folder-form `<prefix>-x/item.md` whose prefix is `todo-`, `contract-`, `plan-`, `execute-` or `qa-`, and classifies it by the item handoff sections defined in `commands/auto-project-run.md`:
skill/close-check-rumi-scan/README.md: - 每個 item 剛好一列，格式為 `RESULT<TAB>檔名<TAB>說明`，依檔名排序；`README.md`、底線開頭的檔、非 `.md` 檔不算 item。
skill/close-check-rumi-scan/README.md: - 腳本不封存、不改 STATE.md、不寫任何檔案；封存仍由 `/close-check-rumi` 依自己的規則處理。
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
skill/git-fix/SKILL.md: Read `README.md` first to confirm the goal: four repos, three layers, fully synced. Deploy-layer method details belong to agent-framework's `framework-lifecycle` skill (`## Install flow`); this file records the order and the judgment calls.
skill/git-fix/SKILL.md: 1. Read `README.md`.
skill/git-fix/SKILL.md: Anything not fixed or merely set aside (a `backup/pre-sync-*` branch with others' content, a diverged repo with backup branch, a setup smoke timeout) becomes a three-part item (phenomenon / why the agent cannot handle it / suggested next step) in the owning project's `items/` with its `STATE.md` row; publish it through Part A step 3. The owning project is the one whose item or session produced the backed-up content (find it through the commit message, `_audit.log` or the item that names the touched files), not the project of the command that called git-fix; when no owner can be found, say so in the report. The suggested next step names the merge: which commits to rebase or cherry-pick onto which branch. Items that depend on that content get a `## 待裁決` entry pointing at it. An item records what was backed up or what failed; it never replaces the alignment itself.
skill/git-fix/SKILL.md:    - This session's own, or traceable through `git log` / `_audit.log` / STATE / items to an author session that has ended with complete content (for example an execute-item branch logged `COMPLETE`) -> publish it with wrapper `git-sync-upload-ahead` (it rebases a clean diverged clone onto `origin/<branch>` and checks the result with `verify-published`).
skill/git-fix/SKILL.md: Anything not fixed or merely set aside (a `backup/pre-sync-*` branch with others' content, a diverged repo with backup branch, a setup smoke timeout) becomes a three-part item (phenomenon / why the agent cannot handle it / suggested next step) in the owning project's `items/` with its `STATE.md` row; publish it through Part A step 3. The owning project is the one whose item or session produced the backed-up content (find it through the commit message, `_audit.log` or the item that names the touched files), not the project of the command that called git-fix; when no owner can be found, say so in the report. The suggested next step names the merge: which commits to rebase or cherry-pick onto which branch. Items that depend on that content get a `## 待裁決` entry pointing at it. An item records what was backed up or what failed; it never replaces the alignment itself.
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
skill/permission-lifecycle/README.md: - 完整 hook 邏輯、I/O 契約、CLI 參數判準、目錄結構、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
skill/permission-lifecycle/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for this session.
skill/permission-lifecycle/SKILL.md: 1. Read `README.md` -- confirm the goal bullets are satisfied.
skill/permission-lifecycle/SKILL.md: 5. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
skill/permission-lifecycle/SKILL.md: `hook-session-start.ps1` records one entry per day of the user-wide `~/.claude/settings.json` allow list into `rule-log.jsonl` (the count comes from the shared `Get-PLRuleCount` in `lib-analysis.ps1`, the same function `update-watermark` uses; project-level `settings.local.json` is never counted), and when the rule count grows past the last audit watermark by more than **`$PL_RULE_GROWTH_THRESHOLD` (v1.4.1 = 30)**, it **writes the `pending-audit.json` audit flag** (read by `hook-userpromptsubmit-analysis-check.ps1`, which then asks Claude to update the `permission-lifecycle-audit` project's ([[asset-set]] project kind) `STATE.md` -- as of v1.3.0 it no longer calls the now-deleted `todo-manager.ps1` directly, and as of v1.9.0 it no longer accumulates TODO entries via the `todo-management` SKILL).
skill/permission-lifecycle/SKILL.md: | **Full logic** | 1) dot-source `lib-analysis.ps1` to get `$PL_RULE_GROWTH_THRESHOLD` (v1.4.1 = 30). 2) Compute `currentCount` with `Get-PLRuleCount` (user-wide `~/.claude/settings.json` `permissions.allow` only). 3) If `rule-log.jsonl` hasn't logged an entry today yet (compare the last entry's `date`), append one `{date, ts, count, rules[]}`. 4) Read `count` from `watermark.json` and compute `delta = currentCount - watermark`; if `delta < THRESHOLD`, stop. 5) If `delta >= THRESHOLD` -> overwrite `pending-audit.json` (`{ts, currentCount, watermark, delta, threshold}`), which the UserPromptSubmit hook reads and then asks Claude to update the `permission-lifecycle-audit` project's `STATE.md`. |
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
skill/synology-agent-script/README.md: - executions-audit 依 `_audit.log` 的 COMPLETE 紀錄列出 executions 目錄下可清理的 execution_id 目錄（預設只列出不改動）；加 `-Archive` 時每個候選只走 archive-move（壓縮、SHA256 驗證後才移除原件），目的 zip 已存在則 SKIP-EXISTS 不覆蓋，缺目錄或缺 `_audit.log` 時失敗關閉，動作本身不直接刪除
skill/synology-agent-script/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-agent-script.ps1` and its actions below; this SKILL.md is the entry map, not the runtime.
skill/synology-agent-script/SKILL.md: All actions are invoked via `synology-agent-script.ps1 -Action <name>`.
skill/synology-agent-script/SKILL.md: `py3-shim-install` (v1.14.0) gives Git Bash a working `python3` and `python`. It writes two extensionless bash shims into `-ShimDir` (default `~/.claude/py3-shim`). Each shim exports `PYTHONHOME` (the highest `%LOCALAPPDATA%\Programs\Python\Python3*` that holds `python.exe`, or `-PythonHome`) and `PYTHONUTF8=1`, converts any argument of the form `/<drive>/...` to `<drive>:/...` with `cygpath -m` (so a `/c/...` script path works under `MSYS_NO_PATHCONV=1`), then runs that `python.exe`. Install is idempotent: a file is rewritten only when its content differs. `-AddToBashrc` appends a marker block (`py3-shim-install begin` .. `end`) that puts the shim directory first on PATH in `-BashrcPath` (default `~/.bashrc`); the result field `bashrc` is `added`, `present` (marker already there, file untouched) or `skipped` (no `-AddToBashrc`, file never touched). A Git Bash check then runs `python3 -c 'print(40+2)'` with `PYTHONHOME` unset and expects 42. Output: one JSON line `{ok, shim_dir, python_home, files, bashrc, verified}`. Fail-closed: no `python.exe` found gives `{ok:false, reason:'python-not-found'}`, exit 1 and no file written; a failed Git Bash check gives `reason:'verify-failed'` and exit 1. Offline test: `tests/py3-shim-install.tests.ps1`.
skill/synology-agent-script/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for the current session.
skill/synology-agent-script/SKILL.md: 2. If the current task conflicts with `README.md` bullets, stop and clarify with the user before proceeding.
skill/synology-agent-script/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/synology-agent-script/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/synology-agent-script/SKILL.md: 6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
skill/synology-agent-script/SKILL.md: whose name equals the `execution_id` of a COMPLETE record in `_audit.log`
skill/synology-agent-script/SKILL.md: - Fail-closed: a missing `-ExecutionsDir` or a missing `_audit.log` exits
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/README.md: - `synology-git-backend.ps1` 提供 42 個契約動作（status / read / write / list / remove / move / publish / describe / rev-parse / diff-paths / find / grep / log / archive-plan / revert-and-sync / push-files / verify-published / delete-branch / write-commit / remove-commit / nas-rev-sync / nas-commit-native / sync-upload-ahead / rebase-continue / merge-ff / fetch-upstream-ref / realign-main-tree / reclaim-uploads / branch-heads / push-branch / snapshot-backup / archive-branch / bundle-branch / retire-branch / queue-hold / queue-release / sync-local-clone / record-note / stash-list / stash-show / stash-drop），寫入類動作全部帶 baseline-guard（`remove`/`remove-commit`/`nas-commit-native` 除外——刪除操作、以及直接 commit 既有 dirty 內容的操作，沒有單一「新內容」blob 可比對雜湊，語意由 SKILL.md 定義）
skill/synology-git-backend/README.md: - Header 版本、`describe` 輸出的 `version`、SKILL.md frontmatter `version` 三處必須一致；三者目前已一併收斂到 v2.37.0（v2.37.0：新增 `init-identity-config`，本機建立 backend 自己的身分設定檔，已存在不覆蓋；）v2.36.0（v2.36.0：`record-note` 新增 `-Result FAIL:<CODE>`，失敗寫成 `FAIL:<CODE>` 列、不給時仍是 NOTE，其他值一律 ARGUMENT_INVALID 不寫列，表不可用時進 backlog 結果不變；）v2.35.0（v2.35.0：新增唯讀 `stash-list`／`stash-show` 與受保護的 `stash-drop`；`stash-show` 逐檔比對 stash（含 `stash^3` 未追蹤檔）與 NAS 工作樹、上游 tip，新內容相同或刪除型已不存在就算已存在，輸出每檔 `present` 與整份 `all_present`；`stash-drop -Ref <完整 sha>` 重新比對，只有 `all_present` 為 true 才丟，其餘 BLOCKED 不動 stash；）v2.34.0（v2.34.0：新增 `sync-local-clone`（realign → 驗證發布 sha 在 origin/master → 建 backup branch → 才 reset 本機 clone，任一步失敗不動 clone 並寫「git 排隊」表）與 `record-note`（`-Summary`／`-Detail` 寫一列 NOTE，密碼類字串先遮掉），測試 `tests/sync-local-clone-record-note.tests.ps1`；v2.33.0：git 排隊分頁加 I..M 欄，見下方 v2.33.0 條；v2.32.0：新增 git 排隊試算表（`git-queue-sheet.ps1`，見下一條）與 `queue-hold`／`queue-release` 兩個動作，測試 `tests/git-queue-sheet.tests.ps1`、`tests/self/git-queue-sheet-v2320.ps1`；v2.31.0：新增 `bundle-branch`（把 NAS 分支存成可還原驗證過的 git bundle 到 `/home/jenkins/git-bundles/<repo>/`）與 `retire-branch`（不 force、tip 必須吻合，在上游與 NAS 一起刪分支）；測試 `tests/bundle-retire.tests.ps1`；v2.30.0：新增 `snapshot-backup`（把 NAS 工作樹未 commit 的內容以暫存 index 備份成 `backup/pre-sync-<ts>` 分支並推上游驗證，`-Align` 另存 tar 後把工作樹清乾淨）與 `archive-branch`（不會 merge 的分支在 NAS 與上游改名為 `archive/<b>`，驗證後才刪舊名，內容不丟）；git-fix 不再需要原生 ssh；測試 `tests/snapshot-archive.tests.ps1`；v2.29.0：新增唯讀 `branch-heads`（列出 NAS 工作樹與上游的 `refs/heads`）與 `push-branch`（不 force，把指定分支在 NAS 與上游補成同一個 SHA，分歧、缺漏、被 secret scanner 擋都失敗且不動兩邊）；測試 `tests/branch-sync.tests.ps1`；v2.28.0：新增 `reclaim-uploads`——`push-files` 留在 NAS 主樹的自己的殘留，僅在工作副本與呼叫端本機檔逐位元相同時才還原／移除，任何一條無法證明是自己的就整批 BLOCKED 不動；測試 `tests/self/reclaim-uploads-behavior.ps1`、`tests/reclaim-uploads.tests.ps1`；v2.27.0：新增 `realign-main-tree`——分歧的 NAS 主工作樹，逐 commit 逐檔證明本地獨有 commit 的內容上游已有同一份 blob 才對齊到上游 tip，否則停下並列出差異，測試 `tests/self/realign-main-tree-behavior.ps1`、`tests/realign-main-tree.tests.ps1`；v2.26.0：帶 `-BaseCommit` 時上傳守門只看上游、不再看 `.basehash` sidecar，缺 sidecar、sidecar 過時或殘留舊 sidecar 都不再被拒，新測試 `tests/sidecar-free-upload.tests.ps1`；前一版 v2.25.0 讓 `fetch-upstream-ref` 與 `merge-ff` 取得真正的上游 tip：NAS 主工作樹落後時報 `MAIN TREE LAGS UPSTREAM`，`merge-ff` 以 HEAD 實測核對；前一版 v2.24.1 為 SPEC gate 最終修正：所有重試路徑先查狀態再動作（revert-and-sync、rebase-continue、merge-ff、delete-branch 無事可做回 ALREADY_SYNCED，detached push 與 temp-worktree 建立重試先探測），push 後探測未確認上游 tip 的發布回 PARTIAL / PUBLISHED_UNVERIFIED 而非 COMPLETED，SKILL.md 的 `-Force` 與 COMPLETED 敘述更正，新增 permission hook 呼叫形式測試；v2.24.0 為文件與死碼清理：移除只作用於舊 claude-skills repo 的 taxonomy rule engine 與 auto-skill-sync 死碼、companion 腳本退役移入 `archive/`、SKILL.md 新增 action 選擇表，各 action 行為不變；publish 的 pull 步驟自 AC5 起不再使用 `--autostash`（下列 v2.17.0／v2.18.1 為當時的歷史描述）；v2.23.0 在 `sync-upload-ahead` 發布成功後，對 FileMap 的 `local` 若是本機 clone 內該已發布路徑的工作副本且 blob 與發布 commit 相同就還原（印 `RESTORED:`），blob 不同只印 `LEFT:` 不動，發布流程不再在 clone 留下已發布檔的未提交副本，測試 `tests/self/publish-restore-local-copy.ps1`；v2.22.1 修正 `fetch-upstream-ref` 在沒有 config.json、不帶身分參數時仍先讀身分設定而失敗：local-only 判斷移到讀 config 之前，其他 action 行為不變，測試 `tests/self/fetch-upstream-ref-no-identity-config.ps1`；v2.22.0 新增 Upload guard（見下一條）；v2.21.0 新增 Upstream baseline rule（見下一條）；v2.20.0 新增 `read -Ref`：`-Action read -Ref <ref>` 讀取該 ref 已 commit 的內容並登記同一基準的 baseline，詳見下一條；v2.19.0 新增 `merge-ff`：NAS 主工作樹乾淨時，用 `git merge --ff-only` 把 NAS 側分支（裸名稱）或剛 fetch 的上游（`origin/<目前分支>`）快轉進目前分支，不 push；髒樹、detached HEAD、分支不存在、非 HEAD 後代一律拒絕；`delete-branch` 遇到上游沒有的 NAS 專屬分支時略過第二跳、仍刪本地；測試 `tests/merge-ff.tests.ps1`（live NAS 拋棄式 repo）；v2.18.1 為 `rebase-continue` 推送補強：卡住期間上游前進導致 push 被拒時，照 publish 的 pull 步驟（`pull --rebase --autostash`）整合一次再推，整合又衝突就停在 rebase 中並列出未合併檔，改好後再跑一次；已無 rebase 但有未推 commit 時直接走推送段、不需 `-Paths`；測試 `tests/rebase-continue.tests.ps1` R5／R6；v2.18.0 新增 `rebase-continue`：NAS 主工作樹停在 rebase 衝突時，先用 `write` 把衝突檔改好，再用本動作收尾；`-Paths` 必須剛好等於未合併檔清單、檔內不得殘留衝突標記，才會 `git add`＋`rebase --continue`＋依分支名 push，取代「請使用者允許原生 ssh」；測試 `tests/rebase-continue.tests.ps1`（live NAS 拋棄式 repo）；v2.17.1 為純文件：SKILL.md 新增 Bash 工具呼叫慣例——一律以 `powershell -NoProfile -File "<入口>" -Action ...` 直接呼叫入口，不用變數前綴＋`-Command "& $backend"`、不加 `export MSYS_NO_PATHCONV` 前綴，才會命中既有 `-File` allow rule，不新增任何 allow rule；測試 `tests/self/synology-git-backend-call-convention-v2171.ps1`；v2.17.0 為 publish 的 pull 步驟改成 `git pull --rebase --autostash origin <目前分支>`：peer session 的 unstaged／staged 髒檔不再造成 `cannot pull with rebase: You have unstaged changes`，多值 `branch.<n>.merge` 不再出現 `Cannot rebase onto multiple branches`；push 同樣指定分支名（含 `-SkipRebase`／staged 殘留而跳過 rebase 時，只要分支存在於 origin）；detached HEAD 或分支不在 origin 時退回不帶分支名的 `--autostash` 並印 WARNING；autostash 無法乾淨還原時保留 stash 並印 WARNING、commit 仍會推送；peer 原本已 staged 的變更經 autostash 還原後變成 unstaged（內容與刪除都保留，只是 index 狀態需重新 add）；`-SkipRebase` 不跑 pull 的行為不變；測試 `tests/publish-pull-autostash.tests.ps1`（live NAS 拋棄式 repo）；v2.16.0 新增連線參數預設身分：`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` 省略時由 `identity-defaults.ps1` 的 `Resolve-IdentityDefaults` 從 backend 自己的 `%APPDATA%\synology-git-backend\config.json`（`remoteHost`/`port`/`sshUser`/`sshKey`；環境變數 `SGB_CONFIG_PATH` 可覆寫路徑）補齊，只讀這一份檔、不讀其他資產的 config；顯式參數永遠優先；`-RemoteRoot` 永遠不從 config 補、仍須明示；config 不存在或缺欄位時報錯並點名欄位與預期路徑；測試 `tests/identity-defaults.tests.ps1`（離線）與 `tests/identity-defaults-live.tests.ps1`（live，在 NAS 的 /tmp/sgb-* 拋棄式 repo 內執行、結束即移除，NAS 不可達時 SKIP）；v2.15.0（v2.15.0 新增 opt-in `sync-upload-ahead -TempWorktree`：NAS 主工作樹有無關髒改動時改走一次性 detached worktree 發布；僅在髒檔與上傳/刪除範圍重疊時拒絕；`-SkipRebase` 在此模式無效、NAS 本地分支會落後 origin 直到下次 pull（`read`/`verify-published`/`diff-paths`/`nas-rev-sync` 在此之前看到舊內容）、dirty probe 與建 worktree 之間有 TOCTOU 視窗、與 peer 共用 `.git` 的 ref/worktree 鎖仍可能衝突；稽核寫入 `publish-tempworktree-audit.log` 或 `-AuditLogPath`；wrapper 一律傳 `-Force`；預設行為不變；v2.14.1 為 publish 大量 `-Paths` 分塊；v2.14.0 為 `remove`/`remove-commit` 順手清掉變空的父目錄、`write`/`write-commit` 上傳後驗證遠端檔案大小；v2.12.0 新增 `nas-rev-sync`/`nas-commit-native`/`sync-upload-ahead` 三個動作時 bump；v2.13.0 為 publish 已 staged 刪除／rename 舊路徑修復；v2.13.1 為 Git Bash `-RemoteRoot` 路徑被 MSYS 改寫的自動還原；v2.13.2 為 Git Bash 本機路徑參數 `/c/...` 自動轉 `C:\...`）
skill/synology-git-backend/README.md: - MEMORY `[[reference-asset-storage-path-synology-git-backend-script]]` 是本機安裝路徑的權威來源；原本記載在此的兩筆舊 MEMORY slug 經 2026-10-02 全文搜尋確認已不存在、已從 SKILL.md 的 Related MEMORY slugs 表移除（細節見 SKILL.md 同表下方附註）；呼叫慣例請見本檔下方「呼叫慣例與已知陷阱」一節
skill/synology-git-backend/README.md: - Action 選擇與阻擋處理（SPEC 第 4 節；表格與完整規則在 SKILL.md「Action selection」）：單檔更新用 `write`、單檔上傳＋提交＋發布用 `write-commit`、單路徑刪除並發布用 `remove-commit`、多檔批次發布用 `push-files`、多檔上傳 NAS 成單一 commit 用 `sync-upload-ahead`、提交遠端既有的指定路徑用 `publish -Paths`、驗證第二跳用 `verify-published`、檢查 NAS 工作樹用 `nas-rev-sync`；範圍外 dirty files 預設停止，`-IgnoreNoise` 與 `-Force` 是不同的旗標、都不是一般故障排除手段，失敗時只照結果的 `safe_next_action` 做下一步，不改用 `-Force`、盲目重試、換 action 或加寬 allow rule；呼叫端只在結果 `published: true` 且 `verified: true`、並且 `verify-published`（NAS 工作樹用 `nas-rev-sync`）通過後才可回報任務完成；後端結果的 `status: COMPLETED` 是 action status（該 action 自己的步驟做完），不是呼叫端的 completion claim：`COMPLETED` 且 `published: false` 表示什麼都沒發布（dry-run rehearsal、`merge-ff`、`write` 等），push 後探測未確認上游 tip 則回 `PARTIAL` / `PUBLISHED_UNVERIFIED`；`-Force` 只跳過三個拒絕（`.basehash` 基準檢查、`move` 目的地已存在、`archive-plan` 同日碰撞），不豁免 upload-guard
skill/synology-git-backend/README.md: - Git Bash 呼叫本工具不需要 `export MSYS_NO_PATHCONV=1`／`MSYS2_ARG_CONV_EXCL='*'` 前綴（SKILL.md「呼叫慣例」）：`-RemoteRoot` 被 MSYS 改寫時由 `Resolve-RemoteRoot` 自動還原（v2.13.1+），本機路徑參數 `-LocalFile`/`-MessageFile`/`-SshKey`/`-FileMapFile`/`-AuditLogPath` 若收到 `/c/...` 由 `Resolve-LocalPath` 自動轉成 `C:\...`（v2.13.2+）；只有 `/tmp` 開頭的 `-RemoteRoot` 要寫成 `//tmp/...`
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/README.md:   match any files` 中止整個 publish（2026-10-02 close-check-rumi STATE.md 發布時實際踩到，當下
skill/synology-git-backend/SKILL.md: description: PowerShell script asset -- synology-git backend for asset-storage-path. Main entry is `synology-git-backend.ps1`; SKILL.md documents capabilities.
skill/synology-git-backend/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-git-backend.ps1` and its 42 contract actions; this SKILL.md is the entry map, not the runtime.
skill/synology-git-backend/SKILL.md: This script always lives alongside this SKILL.md under `.claude\skills\synology-git-backend\`; resolve it relative to `$env:USERPROFILE` rather than hand-typing an absolute path -- that way it keeps working across machines and accounts, and across future relocations.
skill/synology-git-backend/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for the current session.
skill/synology-git-backend/SKILL.md: 2. If the current task conflicts with `README.md` bullets, stop and clarify with the user before proceeding.
skill/synology-git-backend/SKILL.md: 1. Read `README.md` -- understand the intended outcome for this session.
skill/synology-git-backend/SKILL.md: 3. Self-review against `README.md`'s goal bullets before declaring done.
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
CHECK-REFERENCES: exit=0 paths=12 files=56
```
exit=0

Label: upload-ahead-tests-offline
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-space-rumi/skill/synology-agent-script/tests/git-sync-upload-ahead.tests.ps1
```text
--- git-show-lf-normalization ---
warning: in the working copy of 'gone.txt', LF will be replaced by CRLF the next time Git touches it
warning: in the working copy of 'keep.txt', LF will be replaced by CRLF the next time Git touches it
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["caf.txt"],"deleted":[],"head_sha":"e687f359474d4a78a2b09d24debad7205ece2ee7","published_sha":"e687f359474d4a78a2b09d24debad7205ece2ee7","upstream_tip":"e687f359474d4a78a2b09d24debad7205ece2ee7","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published e687f359474d4a78a2b09d24debad7205ece2ee7 verified on upstream; local aligned onto origin/master (e687f359474d4a78a2b09d24debad7205ece2ee7)"}
--- trailing-blank-lines-preserved ---
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["blank.txt","crlf-blank.txt"],"deleted":[],"head_sha":"c13e86c2498ada543ffa13f8eb2f86d9c4e3f873","published_sha":"c13e86c2498ada543ffa13f8eb2f86d9c4e3f873","upstream_tip":"c13e86c2498ada543ffa13f8eb2f86d9c4e3f873","verified":true,"message":"git-sync-upload-ahead: uploaded 2 file(s), deleted 0 file(s) for fixture-repo (master); published c13e86c2498ada543ffa13f8eb2f86d9c4e3f873 verified on upstream; local aligned onto origin/master (c13e86c2498ada543ffa13f8eb2f86d9c4e3f873)"}
--- binary-png-roundtrip-exact ---
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["sample.png"],"deleted":[],"head_sha":"fb6d11e0188ed2a40255225cf3a09fcb9c066f6d","published_sha":"fb6d11e0188ed2a40255225cf3a09fcb9c066f6d","upstream_tip":"fb6d11e0188ed2a40255225cf3a09fcb9c066f6d","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published fb6d11e0188ed2a40255225cf3a09fcb9c066f6d verified on upstream; local aligned onto origin/master (fb6d11e0188ed2a40255225cf3a09fcb9c066f6d)"}
--- binary-exe-roundtrip-exact ---
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["sample.exe"],"deleted":[],"head_sha":"6e27b818d12bea0311608238d1ff59e38eccc455","published_sha":"6e27b818d12bea0311608238d1ff59e38eccc455","upstream_tip":"6e27b818d12bea0311608238d1ff59e38eccc455","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published 6e27b818d12bea0311608238d1ff59e38eccc455 verified on upstream; local aligned onto origin/master (6e27b818d12bea0311608238d1ff59e38eccc455)"}
--- filemap-and-delete-dispatch ---
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["keep.txt","new.txt"],"deleted":["gone.txt"],"head_sha":"c8933185a7cedc81ca42a783b492caa0a0df8917","published_sha":"c8933185a7cedc81ca42a783b492caa0a0df8917","upstream_tip":"c8933185a7cedc81ca42a783b492caa0a0df8917","verified":true,"message":"git-sync-upload-ahead: uploaded 2 file(s), deleted 1 file(s) for fixture-repo (master); published c8933185a7cedc81ca42a783b492caa0a0df8917 verified on upstream; local aligned onto origin/master (c8933185a7cedc81ca42a783b492caa0a0df8917)"}
--- force-forwarded ---
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["keep.txt"],"deleted":[],"head_sha":"31aff6e0edbb2f824fb07b1153877dcc52048192","published_sha":"31aff6e0edbb2f824fb07b1153877dcc52048192","upstream_tip":"31aff6e0edbb2f824fb07b1153877dcc52048192","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published 31aff6e0edbb2f824fb07b1153877dcc52048192 verified on upstream; local aligned onto origin/master (31aff6e0edbb2f824fb07b1153877dcc52048192)"}
--- tempworktree-forwarded ---
--- base-commit-forwarded ---
--- commit-body-forwarded ---
--- msys-remoteroot-restored ---
--- diverged-refused ---
git-sync-upload-ahead: fixture-repo (master) has diverged and rebasing the local commits onto origin/master conflicted;
 the rebase was aborted and the local branch is unchanged. Nothing was uploaded. Merge origin/master into the local bra
nch yourself (git merge origin/master), resolve it, then retry.
At C:\Users\User\.claude\agent-space-rumi\skill\synology-agent-script\script\synology-agent-script.ps1:307 char:5
+     throw $Message
+     ~~~~~~~~~~~~~~
    + CategoryInfo          : OperationStopped: (git-sync-upload...it, then retry.:String) [], RuntimeException
    + FullyQualifiedErrorId : git-sync-upload-ahead: fixture-repo (master) has diverged and rebasing the local commits
    onto origin/master conflicted; the rebase was aborted and the local branch is unchanged. Nothing was uploaded. Me
  rge origin/master into the local branch yourself (git merge origin/master), resolve it, then retry.

git-sync-upload-ahead: fixture-repo (master) has diverged -- origin/master is not an ancestor of HEAD, and the local wo
rking tree is dirty ( M gone.txt), so the local commits cannot be rebased onto origin/master. Nothing was uploaded. Cle
an the working tree, or merge origin/master into the local branch first (git merge), then retry.
At C:\Users\User\.claude\agent-space-rumi\skill\synology-agent-script\script\synology-agent-script.ps1:307 char:5
+     throw $Message
+     ~~~~~~~~~~~~~~
    + CategoryInfo          : OperationStopped: (git-sync-upload...e), then retry.:String) [], RuntimeException
    + FullyQualifiedErrorId : git-sync-upload-ahead: fixture-repo (master) has diverged -- origin/master is not an anc
   estor of HEAD, and the local working tree is dirty ( M gone.txt), so the local commits cannot be rebased onto orig
  in/master. Nothing was uploaded. Clean the working tree, or merge origin/master into the local branch first (git m
 erge), then retry.

--- main-tree-lags-upstream-refused ---
git-sync-upload-ahead: MAIN TREE LAGS UPSTREAM -- origin/master (c9c73f0e57b901283425fb93a3b0429741f4c7c3) is not the r
eal upstream tip cccccccccccccccccccccccccccccccccccccccc. Run merge-ff -BranchName origin/master, then git fetch origi
n and retry; nothing was uploaded.
At C:\Users\User\.claude\agent-space-rumi\skill\synology-agent-script\script\synology-agent-script.ps1:307 char:5
+     throw $Message
+     ~~~~~~~~~~~~~~
    + CategoryInfo          : OperationStopped: (git-sync-upload...g was uploaded.:String) [], RuntimeException
    + FullyQualifiedErrorId : git-sync-upload-ahead: MAIN TREE LAGS UPSTREAM -- origin/master (c9c73f0e57b901283425fb9
   3a3b0429741f4c7c3) is not the real upstream tip cccccccccccccccccccccccccccccccccccccccc. Run merge-ff -BranchName
   origin/master, then git fetch origin and retry; nothing was uploaded.

--- fetch-failed-refused ---
git-sync-upload-ahead: git fetch origin master failed (exit 128) -- cannot trust the local origin/master ref, so nothin
g was uploaded. Fix connectivity and retry.
At C:\Users\User\.claude\agent-space-rumi\skill\synology-agent-script\script\synology-agent-script.ps1:1061 char:13
+             throw "git-sync-upload-ahead: git fetch origin $Branch fa ...
+             ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : OperationStopped: (git-sync-upload...vity and retry.:String) [], RuntimeException
    + FullyQualifiedErrorId : git-sync-upload-ahead: git fetch origin master failed (exit 128) -- cannot trust the loc
   al origin/master ref, so nothing was uploaded. Fix connectivity and retry.

--- local-align-after-success ---
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["keep.txt"],"deleted":[],"head_sha":"734fd6e7dd16a3eeb3d7d62c0013a477c5ea25f0","published_sha":"734fd6e7dd16a3eeb3d7d62c0013a477c5ea25f0","upstream_tip":"734fd6e7dd16a3eeb3d7d62c0013a477c5ea25f0","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published 734fd6e7dd16a3eeb3d7d62c0013a477c5ea25f0 verified on upstream; local aligned onto origin/master (734fd6e7dd16a3eeb3d7d62c0013a477c5ea25f0)"}
--- dirty-worktree-aborts ---
{"ok":false,"repo_name":"fixture-repo","branch":"master","reason":"dirty-worktree","published_sha":"708d3490daa113b1ac89ebbef5db47673cb40366","message":"git-sync-upload-ahead: upload to NAS succeeded and is verified on upstream (708d3490daa113b1ac89ebbef5db47673cb40366); local working tree is dirty -- stopping before local alignment, no checkout -B performed. Dirty files:  M keep.txt","verified":true,"local_aligned":false,"upstream_tip":"708d3490daa113b1ac89ebbef5db47673cb40366","dirty_files":[" M keep.txt"]}
--- stale-stat-not-dirty ---
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["keep.txt"],"deleted":[],"head_sha":"88bfc207f0f7fbf0390bee2c1fff18b8a112aafd","published_sha":"88bfc207f0f7fbf0390bee2c1fff18b8a112aafd","upstream_tip":"88bfc207f0f7fbf0390bee2c1fff18b8a112aafd","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published 88bfc207f0f7fbf0390bee2c1fff18b8a112aafd verified on upstream; local aligned onto origin/master (88bfc207f0f7fbf0390bee2c1fff18b8a112aafd)"}
--- lagging-main-tree-merge-ff ---
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["keep.txt"],"deleted":[],"head_sha":"06dcd002c6164dad981aa092498f05a61559ea2d","published_sha":"06dcd002c6164dad981aa092498f05a61559ea2d","upstream_tip":"06dcd002c6164dad981aa092498f05a61559ea2d","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published 06dcd002c6164dad981aa092498f05a61559ea2d verified on upstream; local aligned onto origin/master (06dcd002c6164dad981aa092498f05a61559ea2d)"}
--- diverged-rebase-publish ---
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["keep.txt"],"deleted":[],"head_sha":"6ca6e0817db1ac08a1f03370b36bc15e0b677aac","published_sha":"6ca6e0817db1ac08a1f03370b36bc15e0b677aac","upstream_tip":"6ca6e0817db1ac08a1f03370b36bc15e0b677aac","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published 6ca6e0817db1ac08a1f03370b36bc15e0b677aac verified on upstream; local aligned onto origin/master (6ca6e0817db1ac08a1f03370b36bc15e0b677aac)"}
--- align-to-published-tip ---
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["keep.txt"],"deleted":[],"head_sha":"53819a1492d6b912a30b1d78557b94de726cfb95","published_sha":"53819a1492d6b912a30b1d78557b94de726cfb95","upstream_tip":"53819a1492d6b912a30b1d78557b94de726cfb95","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published 53819a1492d6b912a30b1d78557b94de726cfb95 verified on upstream; local aligned onto origin/master (53819a1492d6b912a30b1d78557b94de726cfb95)"}
--- unpublished-local-commit-kept ---
{"ok":false,"repo_name":"fixture-repo","branch":"master","reason":"unpublished-local-commits","published_sha":"f97293409e7ccfe86456a6565563d2cca334119d","message":"git-sync-upload-ahead: upload to NAS succeeded, but the local clone holds 1 commit(s) that were not part of this upload and are not on origin/master: e91fe76160de0ed7c722daa98367a02eba07a545. Aligning would drop them -- local clone left untouched, no checkout -B performed.","unpublished_commits":["e91fe76160de0ed7c722daa98367a02eba07a545"],"upstream_tip":"f97293409e7ccfe86456a6565563d2cca334119d"}
--- merge-ff-refused-stops ---
git-sync-upload-ahead: main-tree-not-fast-forwarded -- MAIN TREE LAGS UPSTREAM (da665e85b57b714e85e67a12bad4e0b9cc272c6
1 is behind the real upstream tip 9a5bdb12cddf599b94f3748e928ead41138bbed8) and the backend refused merge-ff -BranchNam
e origin/master, so the NAS main tree could not be caught up. Resolve what the refusal names (for example another sessi
on's uncommitted tracked files on the NAS main tree), then retry. Refusal: synology-git-backend failed (exit 1): stub m
erge-ff: refused, the main tree has uncommitted tracked changes (peer files) Nothing was uploaded; the local clone is u
nchanged.
At C:\Users\User\.claude\agent-space-rumi\skill\synology-agent-script\script\synology-agent-script.ps1:307 char:5
+     throw $Message
+     ~~~~~~~~~~~~~~
    + CategoryInfo          : OperationStopped: (git-sync-upload...e is unchanged.:String) [], RuntimeException
    + FullyQualifiedErrorId : git-sync-upload-ahead: main-tree-not-fast-forwarded -- MAIN TREE LAGS UPSTREAM (da665e85
   b57b714e85e67a12bad4e0b9cc272c61 is behind the real upstream tip 9a5bdb12cddf599b94f3748e928ead41138bbed8) and the
   backend refused merge-ff -BranchName origin/master, so the NAS main tree could not be caught up. Resolve what the
  refusal names (for example another session's uncommitted tracked files on the NAS main tree), then retry. Refusal
: synology-git-backend failed (exit 1): stub merge-ff: refused, the main tree has uncommitted tracked changes (pee    r
 files) Nothing was uploaded; the local clone is unchanged.

{"ok":false,"repo_name":"fixture-repo","branch":"master","reason":"main-tree-not-fast-forwarded","published_sha":"9c6323b868718dff75bddd22d0debde7df17db5d","message":"git-sync-upload-ahead: upload to NAS succeeded, but main-tree-not-fast-forwarded -- MAIN TREE LAGS UPSTREAM (8af15858fe4c0907d6548b09a4225360095c1679 is behind the real upstream tip 9c6323b868718dff75bddd22d0debde7df17db5d) and the backend refused merge-ff -BranchName origin/master, so the NAS main tree could not be caught up. Resolve what the refusal names (for example another session\u0027s uncommitted tracked files on the NAS main tree), then retry. Refusal: synology-git-backend failed (exit 1): stub merge-ff: refused, the main tree has uncommitted tracked changes (peer files) -- local clone left untouched, no checkout -B performed."}
--- failure-records-in-queue-sheet ---
--- end-to-end-disposable-repo-lf-roundtrip (live SSH, disposable NAS repo) ---
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
warning: You appear to have cloned an empty repository.
warning: in the working copy of 'ahead.txt', LF will be replaced by CRLF the next time Git touches it
From /tmp/gsua-e2e-1796078319/origin
 * branch            master     -> FETCH_HEAD
To /tmp/gsua-e2e-1796078319/origin.git
   0002718..2ebb894  master -> master
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["ahead.txt"],"deleted":[],"head_sha":"2ebb89432efa1172494811d1dcc745b461a0f8b3","published_sha":"2ebb89432efa1172494811d1dcc745b461a0f8b3","upstream_tip":"2ebb89432efa1172494811d1dcc745b461a0f8b3","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published 2ebb89432efa1172494811d1dcc745b461a0f8b3 verified on upstream; local aligned onto origin/master (2ebb89432efa1172494811d1dcc745b461a0f8b3)"}
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
  hex dump of committed ahead.txt on NAS:  6c 69 6e 65 20 6f 6e 65 0a 6c 69 6e 65 20 74 77  6f 20 43 4a 4b 20 e6 b8 ac e8 a9 a6 0a
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
--- e2e-modify-tracked-file (live SSH, disposable NAS repo) ---
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
warning: You appear to have cloned an empty repository.
From /tmp/gsua-e2e-mod-1796078346/origin
 * branch            master     -> FETCH_HEAD
To /tmp/gsua-e2e-mod-1796078346/origin.git
   9df0e09..a6358d0  master -> master
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["seed.txt"],"deleted":[],"head_sha":"a6358d0e32949c6a0a31570675d7cb656d917c34","published_sha":"a6358d0e32949c6a0a31570675d7cb656d917c34","upstream_tip":"a6358d0e32949c6a0a31570675d7cb656d917c34","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published a6358d0e32949c6a0a31570675d7cb656d917c34 verified on upstream; local aligned onto origin/master (a6358d0e32949c6a0a31570675d7cb656d917c34)"}
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
--- e2e-tempworktree-lag-heal (live SSH, disposable NAS repo) ---
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
warning: You appear to have cloned an empty repository.
To /tmp/gsua-e2e-lag-1796078371/origin.git
   9a6810a..2d92859  HEAD -> master
{"ok":true,"repo_name":"fixture-repo","branch":"master","uploaded":["seed.txt"],"deleted":[],"head_sha":"2d928595a9e440316f16a57fb379690a69ad207b","published_sha":"2d928595a9e440316f16a57fb379690a69ad207b","upstream_tip":"2d928595a9e440316f16a57fb379690a69ad207b","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for fixture-repo (master); published 2d928595a9e440316f16a57fb379690a69ad207b verified on upstream; local aligned onto origin/master (2d928595a9e440316f16a57fb379690a69ad207b)"}
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
Warning: Identity file C:\Users\Synology\.ssh\id_ed25519 not accessible: No such file or directory.
[PASS] git-sync-upload-ahead ($Only=all)
```
exit=0

Label: scope-diff-names
Recorded command: git -C C:/Users/User/.claude/agent-space-rumi diff --name-only fe3a26dfb3aad77269919f1a30a1a20392244438..05a1d6cd -- skill project/synology-agent-script-maintain
```text
project/synology-agent-script-maintain/STATE.md
project/synology-agent-script-maintain/items/todo-gitbash-python3-shim-pythonhome-20261102.md
project/synology-agent-script-maintain/items/todo-gitbash-python3-shim-pythonhome-20261102/item.md
skill/synology-agent-script/README.md
skill/synology-agent-script/SKILL.md
skill/synology-agent-script/USER-PROMPT.md
skill/synology-agent-script/script/synology-agent-script.ps1
skill/synology-agent-script/tests/py3-shim-install.tests.ps1
skill/synology-agent-script/tests/self/py3-shim-install-docs.ps1
skill/synology-agent-script/tests/self/upload-ahead-binary-safe.ps1
skill/synology-agent-script/tests/self/wrapper-failure-record-docs.ps1
```
exit=0

Label: py3-shim-install-real
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/skills/synology-agent-script/script/synology-agent-script.ps1 -Action py3-shim-install -AddToBashrc
```text
{"ok":true,"shim_dir":"C:\\Users\\User\\.claude\\py3-shim","python_home":"C:\\Users\\User\\AppData\\Local\\Programs\\Python\\Python313","files":["C:\\Users\\User\\.claude\\py3-shim\\python3","C:\\Users\\User\\.claude\\py3-shim\\python"],"bashrc":"present","verified":true}
```
exit=0

Label: check-references-2
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/skills/project-run/script/check-references.ps1 -RepoRoot C:/Users/User/.claude/agent-space-rumi -Paths skill/synology-agent-script/script/synology-agent-script.ps1,skill/synology-agent-script/SKILL.md,skill/synology-agent-script/README.md,skill/synology-agent-script/USER-PROMPT.md,skill/synology-agent-script/tests/py3-shim-install.tests.ps1,skill/synology-agent-script/tests/self/py3-shim-install-docs.ps1,skill/synology-agent-script/tests/self/upload-ahead-binary-safe.ps1,skill/synology-agent-script/tests/self/wrapper-failure-record-docs.ps1
```text
README.md: Already a pro? Just edit this README.md and make it your own. Want to make it easy? [Use the template at the bottom](#editing-this-readme)!
commands/auto-project-run.md: 3. 專案所維護的 asset 的 `README.md`／`SKILL.md`（以及其 command 檔）。
commands/auto-project-run.md: - 由沒參與本輪改動、唯讀的 fresh subagent 回答，只給位置（simply-check 的 `SKILL.md`、targets、sources），不給說明；一個 subagent 可一次答多個 item，每個 item 一行答案。主 session 不自己回答，答案行原樣帶到 review-8。
commands/auto-project-run.md: 跑 `python3 skill/auto-project-run/script/list_runnable.py <專案根目錄> [--base <資料夾>]`，它依共用「item 內的交接段」的定義逐項判定（輸出格式見 `skill/auto-project-run/SKILL.md`）。處理過的 item 會因封存或新增 `- [ ]` 待裁決而不再列入。`RUNNABLE-COUNT 0` 就跳到 run-8。輸出最後一行 `NEXT:` 直接寫出下一步：有可跑的 item 時是排在最前面的 `RUNNABLE` 路徑，沒有時是 `run-8`；照這一行接著做就是下一步（2026-10-30 使用者裁示「先改機制／提案 1 照你說的方式修改」，原文見 `skill/auto-project-run/USER-PROMPT.md`）。
commands/auto-project-run.md: 1. `STATE.md`／`README.md` 明示的核心參照文件（例如 `AGENT-ENVIRONMENT-ARCHITECTURE.md`）。
commands/auto-project-run.md: 3. 專案所維護的 asset 的 `README.md`／`SKILL.md`（以及其 command 檔）。
commands/auto-project-run.md: 對每個仍待辦的項目，檢查它要修改的範圍（會動到的檔案、資產、環境）是不是本專案的負責範圍。負責範圍以 review-0 的核心文件為準（例如 `STATE.md` 的「範疇」段、`README.md`、`TARGET.md`）。
commands/auto-project-run.md: - **不在範圍內，且能確定負責的專案**（依據本專案核心文件、或對方專案 `STATE.md` 的「範疇」段／`README.md`；分列、切 task、本地佇列的機制 item 屬 token-saving，見 review-3）：移到該專案。
commands/auto-project-run.md: - `## 待裁決`：run 寫入（run-4、run-5）。每個問題一條，格式 `- [ ] <日期> <問題：發生了什麼、卡在哪、可能的處理方式> 已試：<用過的現成工具與結果> 出處：<卡住它的 SPEC 章節或使用者原話>`，不得與該 item「已裁決」的答案矛盾（2026-11-02 使用者裁示，原文見 `skill/auto-project-run/USER-PROMPT.md`）。寫入前，理由先照 `[[project-run]]` SKILL 第 6 節過 `[[simply-check]]`，答案行附在條目下一行；答 no 的照該節不寫（2026-11-11 使用者：「agent 需要裁決的理由也要經過 /simply-check」）。review 問完後改成 `- [x]`，並在下一行縮排寫 `裁決（<日期>）：<使用者回答原文>`。
commands/auto-project-run.md: - sources：review-0 的核心運作文件，以及記錄使用者裁示原話的 `USER-PROMPT.md`／item。
commands/auto-project-run.md: - `no`：把答案行以日期標記追加到 item 文末（不改原文），照 simply-check「Fixing a no」交由該 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。
commands/auto-project-run.md: 跑 `python3 skill/auto-project-run/script/list_runnable.py <專案根目錄> [--base <資料夾>]`，它依共用「item 內的交接段」的定義逐項判定（輸出格式見 `skill/auto-project-run/SKILL.md`）。處理過的 item 會因封存或新增 `- [ ]` 待裁決而不再列入。`RUNNABLE-COUNT 0` 就跳到 run-8。輸出最後一行 `NEXT:` 直接寫出下一步：有可跑的 item 時是排在最前面的 `RUNNABLE` 路徑，沒有時是 `run-8`；照這一行接著做就是下一步（2026-10-30 使用者裁示「先改機制／提案 1 照你說的方式修改」，原文見 `skill/auto-project-run/USER-PROMPT.md`）。
commands/auto-project-run.md: 選定的 item 有 `## 本地佇列` 段時，由 `/project-run` 的 `--handoff` 步驟（`[[project-run]]` SKILL 第 2 節步驟 0）回收已 `PASS` 的 task、撤下還沒跑的 task，本模式不自己做；`/project-run` 用回收的成果寫 Contract、跑 gate，不重做本地佇列已做完的工作（2026-11-02 使用者裁示「也套用」，原文見 `skill/auto-project-run/USER-PROMPT.md`）。
commands/close-check-rumi.md: 1. 執行 `skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath <本專案目錄> -FixOrphan`。腳本以檔名為鍵，對每個 ORPHANED 檔案補一列索引（冪等，重複執行不會重複列），並輸出 `FIXED: <path>`；排除 `README.md` 與 `_` 開頭檔案。
commands/memory-consolidate.md: | SKILL | 描述「做某件事該怎麼做／要避開什麼」，且有對應的現有 SKILL（掃 `~/.claude/skills/*/SKILL.md` 與 agent-space-rumi、agent-framework 的 `skill/`） | 併入該 SKILL 的 SKILL.md；慣例見 `asset-set` SKILL（規則放 SKILL.md、累積的踩雷放 wiki） |
project/space-install/README.md:   `agent-workspace-maintain` 專案負責，見該專案 `README.md`）
skill/auto-project-run/README.md: - 封存機制（`archive_item.py`，含 `--base`，以及 `check_archive_prefixes.py`）屬公用機制，放在 agent-framework 的 `project-run`（`skills/project-run/script/`，SKILL 第 9 節），本資產不放（2026-11-02 使用者：機制類的應該要在 agent-framework，auto-project-run 只是個人習慣；原話見 `USER-PROMPT.md`）。
skill/auto-project-run/README.md: - `hooks/hook-stop-auto-run-guard.ps1` 是 Stop hook，只讀 transcript：最後一個人輸入是 `/auto-project-run` 且參數含 `--run`、之後最後一次執行 `list_runnable.py` 的 Bash 指令印出的 `RUNNABLE-COUNT <N>` 還沒有或不是 0，就擋下結束回合；別的指令印出的數字不算，印過 0 之後 `list_runnable.py` 又印出非 0 會重新擋（2026-11-10 使用者：他上次跑也沒有跑到0就停下來了；原話見 `USER-PROMPT.md`）並在 reason 給 NEXT（run-4、run-6、run-7）；其他情況都不擋。它和 agent-framework 的 project-run hook 互不引用（2026-11-09 使用者：可以用 hook 但是兩個不要混在一起；原話見 `USER-PROMPT.md`）。自測 `tests/self/self-test-run-mode-stop-guard.ps1` 通過。
skill/auto-project-run/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/auto-project-run/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/auto-project-run/SKILL.md: 6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
skill/close-check-rumi-scan/README.md: - 每個 item 剛好一列，格式為 `RESULT<TAB>檔名<TAB>說明`，依檔名排序；`README.md`、底線開頭的檔、非 `.md` 檔不算 item。
skill/close-check-rumi-scan/SKILL.md: 1. Read `README.md` to confirm what "done" looks like.
skill/close-check-rumi-scan/SKILL.md: - Reads every `*.md` in `<items-dir>` except `README.md` and names starting with `_`.
skill/close-check-rumi-scan/SKILL.md: - An item is enforced when its name is `close-check-rumi-item-<YYYYMMDD-HHMMSS>-<4hex>-<slug>.md` with a timestamp at or after the cutoff (default `20261021-000000`, `--from` overrides it). Every other `*.md` (legacy numbering, older timestamps, `README.md`, names starting with `_`) is skipped and only counted. `--only` limits the candidates to the named files.
skill/close-check-rumi-scan/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/close-check-rumi-scan/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/close-check-rumi-scan/SKILL.md: 6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
skill/git-fix/SKILL.md: Read `README.md` first to confirm the goal: four repos, three layers, fully synced. Deploy-layer method details belong to agent-framework's `framework-lifecycle` skill (`## Install flow`); this file records the order and the judgment calls.
skill/git-fix/SKILL.md: 1. Read `README.md`.
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
skill/permission-lifecycle/README.md: - 完整 hook 邏輯、I/O 契約、CLI 參數判準、目錄結構、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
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
skill/synology-agent-script/README.md: - skills-delete performs the asset-set-mandated archive flow (remote tar.gz to 08-archive/skill/, original path removed, committed, pushed) through synology-git-backend.ps1's `write` (archive upload, independent call) + `remove-commit` (original path removal and commit+push, atomic within a single remote-lock hold) actions -- see SKILL.md "skills-delete implementation note" for why write stays a separate call and what the prior three-step (write/remove/publish) design's failure gap was
skill/synology-agent-script/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-agent-script.ps1` and its actions below; this SKILL.md is the entry map, not the runtime.
skill/synology-agent-script/SKILL.md: All actions are invoked via `synology-agent-script.ps1 -Action <name>`.
skill/synology-agent-script/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for the current session.
skill/synology-agent-script/SKILL.md: 2. If the current task conflicts with `README.md` bullets, stop and clarify with the user before proceeding.
skill/synology-agent-script/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/synology-agent-script/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/synology-agent-script/SKILL.md: 6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
skill/synology-agent-script/SKILL.md: `py3-shim-install` (v1.14.0) gives Git Bash a working `python3` and `python`. It writes two extensionless bash shims into `-ShimDir` (default `~/.claude/py3-shim`). Each shim exports `PYTHONHOME` (the highest `%LOCALAPPDATA%\Programs\Python\Python3*` that holds `python.exe`, or `-PythonHome`) and `PYTHONUTF8=1`, converts any argument of the form `/<drive>/...` to `<drive>:/...` with `cygpath -m` (so a `/c/...` script path works under `MSYS_NO_PATHCONV=1`), then runs that `python.exe`. Install is idempotent: a file is rewritten only when its content differs. `-AddToBashrc` appends a marker block (`py3-shim-install begin` .. `end`) that puts the shim directory first on PATH in `-BashrcPath` (default `~/.bashrc`); the result field `bashrc` is `added`, `present` (marker already there, file untouched) or `skipped` (no `-AddToBashrc`, file never touched). A Git Bash check then runs `python3 -c 'print(40+2)'` with `PYTHONHOME` unset and expects 42. Output: one JSON line `{ok, shim_dir, python_home, files, bashrc, verified}`. Fail-closed: no `python.exe` found gives `{ok:false, reason:'python-not-found'}`, exit 1 and no file written; a failed Git Bash check gives `reason:'verify-failed'` and exit 1. Offline test: `tests/py3-shim-install.tests.ps1`.
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/README.md: - `synology-git-backend.ps1` 提供 42 個契約動作（status / read / write / list / remove / move / publish / describe / rev-parse / diff-paths / find / grep / log / archive-plan / revert-and-sync / push-files / verify-published / delete-branch / write-commit / remove-commit / nas-rev-sync / nas-commit-native / sync-upload-ahead / rebase-continue / merge-ff / fetch-upstream-ref / realign-main-tree / reclaim-uploads / branch-heads / push-branch / snapshot-backup / archive-branch / bundle-branch / retire-branch / queue-hold / queue-release / sync-local-clone / record-note / stash-list / stash-show / stash-drop），寫入類動作全部帶 baseline-guard（`remove`/`remove-commit`/`nas-commit-native` 除外——刪除操作、以及直接 commit 既有 dirty 內容的操作，沒有單一「新內容」blob 可比對雜湊，語意由 SKILL.md 定義）
skill/synology-git-backend/README.md: - Header 版本、`describe` 輸出的 `version`、SKILL.md frontmatter `version` 三處必須一致；三者目前已一併收斂到 v2.37.0（v2.37.0：新增 `init-identity-config`，本機建立 backend 自己的身分設定檔，已存在不覆蓋；）v2.36.0（v2.36.0：`record-note` 新增 `-Result FAIL:<CODE>`，失敗寫成 `FAIL:<CODE>` 列、不給時仍是 NOTE，其他值一律 ARGUMENT_INVALID 不寫列，表不可用時進 backlog 結果不變；）v2.35.0（v2.35.0：新增唯讀 `stash-list`／`stash-show` 與受保護的 `stash-drop`；`stash-show` 逐檔比對 stash（含 `stash^3` 未追蹤檔）與 NAS 工作樹、上游 tip，新內容相同或刪除型已不存在就算已存在，輸出每檔 `present` 與整份 `all_present`；`stash-drop -Ref <完整 sha>` 重新比對，只有 `all_present` 為 true 才丟，其餘 BLOCKED 不動 stash；）v2.34.0（v2.34.0：新增 `sync-local-clone`（realign → 驗證發布 sha 在 origin/master → 建 backup branch → 才 reset 本機 clone，任一步失敗不動 clone 並寫「git 排隊」表）與 `record-note`（`-Summary`／`-Detail` 寫一列 NOTE，密碼類字串先遮掉），測試 `tests/sync-local-clone-record-note.tests.ps1`；v2.33.0：git 排隊分頁加 I..M 欄，見下方 v2.33.0 條；v2.32.0：新增 git 排隊試算表（`git-queue-sheet.ps1`，見下一條）與 `queue-hold`／`queue-release` 兩個動作，測試 `tests/git-queue-sheet.tests.ps1`、`tests/self/git-queue-sheet-v2320.ps1`；v2.31.0：新增 `bundle-branch`（把 NAS 分支存成可還原驗證過的 git bundle 到 `/home/jenkins/git-bundles/<repo>/`）與 `retire-branch`（不 force、tip 必須吻合，在上游與 NAS 一起刪分支）；測試 `tests/bundle-retire.tests.ps1`；v2.30.0：新增 `snapshot-backup`（把 NAS 工作樹未 commit 的內容以暫存 index 備份成 `backup/pre-sync-<ts>` 分支並推上游驗證，`-Align` 另存 tar 後把工作樹清乾淨）與 `archive-branch`（不會 merge 的分支在 NAS 與上游改名為 `archive/<b>`，驗證後才刪舊名，內容不丟）；git-fix 不再需要原生 ssh；測試 `tests/snapshot-archive.tests.ps1`；v2.29.0：新增唯讀 `branch-heads`（列出 NAS 工作樹與上游的 `refs/heads`）與 `push-branch`（不 force，把指定分支在 NAS 與上游補成同一個 SHA，分歧、缺漏、被 secret scanner 擋都失敗且不動兩邊）；測試 `tests/branch-sync.tests.ps1`；v2.28.0：新增 `reclaim-uploads`——`push-files` 留在 NAS 主樹的自己的殘留，僅在工作副本與呼叫端本機檔逐位元相同時才還原／移除，任何一條無法證明是自己的就整批 BLOCKED 不動；測試 `tests/self/reclaim-uploads-behavior.ps1`、`tests/reclaim-uploads.tests.ps1`；v2.27.0：新增 `realign-main-tree`——分歧的 NAS 主工作樹，逐 commit 逐檔證明本地獨有 commit 的內容上游已有同一份 blob 才對齊到上游 tip，否則停下並列出差異，測試 `tests/self/realign-main-tree-behavior.ps1`、`tests/realign-main-tree.tests.ps1`；v2.26.0：帶 `-BaseCommit` 時上傳守門只看上游、不再看 `.basehash` sidecar，缺 sidecar、sidecar 過時或殘留舊 sidecar 都不再被拒，新測試 `tests/sidecar-free-upload.tests.ps1`；前一版 v2.25.0 讓 `fetch-upstream-ref` 與 `merge-ff` 取得真正的上游 tip：NAS 主工作樹落後時報 `MAIN TREE LAGS UPSTREAM`，`merge-ff` 以 HEAD 實測核對；前一版 v2.24.1 為 SPEC gate 最終修正：所有重試路徑先查狀態再動作（revert-and-sync、rebase-continue、merge-ff、delete-branch 無事可做回 ALREADY_SYNCED，detached push 與 temp-worktree 建立重試先探測），push 後探測未確認上游 tip 的發布回 PARTIAL / PUBLISHED_UNVERIFIED 而非 COMPLETED，SKILL.md 的 `-Force` 與 COMPLETED 敘述更正，新增 permission hook 呼叫形式測試；v2.24.0 為文件與死碼清理：移除只作用於舊 claude-skills repo 的 taxonomy rule engine 與 auto-skill-sync 死碼、companion 腳本退役移入 `archive/`、SKILL.md 新增 action 選擇表，各 action 行為不變；publish 的 pull 步驟自 AC5 起不再使用 `--autostash`（下列 v2.17.0／v2.18.1 為當時的歷史描述）；v2.23.0 在 `sync-upload-ahead` 發布成功後，對 FileMap 的 `local` 若是本機 clone 內該已發布路徑的工作副本且 blob 與發布 commit 相同就還原（印 `RESTORED:`），blob 不同只印 `LEFT:` 不動，發布流程不再在 clone 留下已發布檔的未提交副本，測試 `tests/self/publish-restore-local-copy.ps1`；v2.22.1 修正 `fetch-upstream-ref` 在沒有 config.json、不帶身分參數時仍先讀身分設定而失敗：local-only 判斷移到讀 config 之前，其他 action 行為不變，測試 `tests/self/fetch-upstream-ref-no-identity-config.ps1`；v2.22.0 新增 Upload guard（見下一條）；v2.21.0 新增 Upstream baseline rule（見下一條）；v2.20.0 新增 `read -Ref`：`-Action read -Ref <ref>` 讀取該 ref 已 commit 的內容並登記同一基準的 baseline，詳見下一條；v2.19.0 新增 `merge-ff`：NAS 主工作樹乾淨時，用 `git merge --ff-only` 把 NAS 側分支（裸名稱）或剛 fetch 的上游（`origin/<目前分支>`）快轉進目前分支，不 push；髒樹、detached HEAD、分支不存在、非 HEAD 後代一律拒絕；`delete-branch` 遇到上游沒有的 NAS 專屬分支時略過第二跳、仍刪本地；測試 `tests/merge-ff.tests.ps1`（live NAS 拋棄式 repo）；v2.18.1 為 `rebase-continue` 推送補強：卡住期間上游前進導致 push 被拒時，照 publish 的 pull 步驟（`pull --rebase --autostash`）整合一次再推，整合又衝突就停在 rebase 中並列出未合併檔，改好後再跑一次；已無 rebase 但有未推 commit 時直接走推送段、不需 `-Paths`；測試 `tests/rebase-continue.tests.ps1` R5／R6；v2.18.0 新增 `rebase-continue`：NAS 主工作樹停在 rebase 衝突時，先用 `write` 把衝突檔改好，再用本動作收尾；`-Paths` 必須剛好等於未合併檔清單、檔內不得殘留衝突標記，才會 `git add`＋`rebase --continue`＋依分支名 push，取代「請使用者允許原生 ssh」；測試 `tests/rebase-continue.tests.ps1`（live NAS 拋棄式 repo）；v2.17.1 為純文件：SKILL.md 新增 Bash 工具呼叫慣例——一律以 `powershell -NoProfile -File "<入口>" -Action ...` 直接呼叫入口，不用變數前綴＋`-Command "& $backend"`、不加 `export MSYS_NO_PATHCONV` 前綴，才會命中既有 `-File` allow rule，不新增任何 allow rule；測試 `tests/self/synology-git-backend-call-convention-v2171.ps1`；v2.17.0 為 publish 的 pull 步驟改成 `git pull --rebase --autostash origin <目前分支>`：peer session 的 unstaged／staged 髒檔不再造成 `cannot pull with rebase: You have unstaged changes`，多值 `branch.<n>.merge` 不再出現 `Cannot rebase onto multiple branches`；push 同樣指定分支名（含 `-SkipRebase`／staged 殘留而跳過 rebase 時，只要分支存在於 origin）；detached HEAD 或分支不在 origin 時退回不帶分支名的 `--autostash` 並印 WARNING；autostash 無法乾淨還原時保留 stash 並印 WARNING、commit 仍會推送；peer 原本已 staged 的變更經 autostash 還原後變成 unstaged（內容與刪除都保留，只是 index 狀態需重新 add）；`-SkipRebase` 不跑 pull 的行為不變；測試 `tests/publish-pull-autostash.tests.ps1`（live NAS 拋棄式 repo）；v2.16.0 新增連線參數預設身分：`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` 省略時由 `identity-defaults.ps1` 的 `Resolve-IdentityDefaults` 從 backend 自己的 `%APPDATA%\synology-git-backend\config.json`（`remoteHost`/`port`/`sshUser`/`sshKey`；環境變數 `SGB_CONFIG_PATH` 可覆寫路徑）補齊，只讀這一份檔、不讀其他資產的 config；顯式參數永遠優先；`-RemoteRoot` 永遠不從 config 補、仍須明示；config 不存在或缺欄位時報錯並點名欄位與預期路徑；測試 `tests/identity-defaults.tests.ps1`（離線）與 `tests/identity-defaults-live.tests.ps1`（live，在 NAS 的 /tmp/sgb-* 拋棄式 repo 內執行、結束即移除，NAS 不可達時 SKIP）；v2.15.0（v2.15.0 新增 opt-in `sync-upload-ahead -TempWorktree`：NAS 主工作樹有無關髒改動時改走一次性 detached worktree 發布；僅在髒檔與上傳/刪除範圍重疊時拒絕；`-SkipRebase` 在此模式無效、NAS 本地分支會落後 origin 直到下次 pull（`read`/`verify-published`/`diff-paths`/`nas-rev-sync` 在此之前看到舊內容）、dirty probe 與建 worktree 之間有 TOCTOU 視窗、與 peer 共用 `.git` 的 ref/worktree 鎖仍可能衝突；稽核寫入 `publish-tempworktree-audit.log` 或 `-AuditLogPath`；wrapper 一律傳 `-Force`；預設行為不變；v2.14.1 為 publish 大量 `-Paths` 分塊；v2.14.0 為 `remove`/`remove-commit` 順手清掉變空的父目錄、`write`/`write-commit` 上傳後驗證遠端檔案大小；v2.12.0 新增 `nas-rev-sync`/`nas-commit-native`/`sync-upload-ahead` 三個動作時 bump；v2.13.0 為 publish 已 staged 刪除／rename 舊路徑修復；v2.13.1 為 Git Bash `-RemoteRoot` 路徑被 MSYS 改寫的自動還原；v2.13.2 為 Git Bash 本機路徑參數 `/c/...` 自動轉 `C:\...`）
skill/synology-git-backend/README.md: - MEMORY `[[reference-asset-storage-path-synology-git-backend-script]]` 是本機安裝路徑的權威來源；原本記載在此的兩筆舊 MEMORY slug 經 2026-10-02 全文搜尋確認已不存在、已從 SKILL.md 的 Related MEMORY slugs 表移除（細節見 SKILL.md 同表下方附註）；呼叫慣例請見本檔下方「呼叫慣例與已知陷阱」一節
skill/synology-git-backend/README.md: - Action 選擇與阻擋處理（SPEC 第 4 節；表格與完整規則在 SKILL.md「Action selection」）：單檔更新用 `write`、單檔上傳＋提交＋發布用 `write-commit`、單路徑刪除並發布用 `remove-commit`、多檔批次發布用 `push-files`、多檔上傳 NAS 成單一 commit 用 `sync-upload-ahead`、提交遠端既有的指定路徑用 `publish -Paths`、驗證第二跳用 `verify-published`、檢查 NAS 工作樹用 `nas-rev-sync`；範圍外 dirty files 預設停止，`-IgnoreNoise` 與 `-Force` 是不同的旗標、都不是一般故障排除手段，失敗時只照結果的 `safe_next_action` 做下一步，不改用 `-Force`、盲目重試、換 action 或加寬 allow rule；呼叫端只在結果 `published: true` 且 `verified: true`、並且 `verify-published`（NAS 工作樹用 `nas-rev-sync`）通過後才可回報任務完成；後端結果的 `status: COMPLETED` 是 action status（該 action 自己的步驟做完），不是呼叫端的 completion claim：`COMPLETED` 且 `published: false` 表示什麼都沒發布（dry-run rehearsal、`merge-ff`、`write` 等），push 後探測未確認上游 tip 則回 `PARTIAL` / `PUBLISHED_UNVERIFIED`；`-Force` 只跳過三個拒絕（`.basehash` 基準檢查、`move` 目的地已存在、`archive-plan` 同日碰撞），不豁免 upload-guard
skill/synology-git-backend/README.md: - Git Bash 呼叫本工具不需要 `export MSYS_NO_PATHCONV=1`／`MSYS2_ARG_CONV_EXCL='*'` 前綴（SKILL.md「呼叫慣例」）：`-RemoteRoot` 被 MSYS 改寫時由 `Resolve-RemoteRoot` 自動還原（v2.13.1+），本機路徑參數 `-LocalFile`/`-MessageFile`/`-SshKey`/`-FileMapFile`/`-AuditLogPath` 若收到 `/c/...` 由 `Resolve-LocalPath` 自動轉成 `C:\...`（v2.13.2+）；只有 `/tmp` 開頭的 `-RemoteRoot` 要寫成 `//tmp/...`
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/SKILL.md: description: PowerShell script asset -- synology-git backend for asset-storage-path. Main entry is `synology-git-backend.ps1`; SKILL.md documents capabilities.
skill/synology-git-backend/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-git-backend.ps1` and its 42 contract actions; this SKILL.md is the entry map, not the runtime.
skill/synology-git-backend/SKILL.md: This script always lives alongside this SKILL.md under `.claude\skills\synology-git-backend\`; resolve it relative to `$env:USERPROFILE` rather than hand-typing an absolute path -- that way it keeps working across machines and accounts, and across future relocations.
skill/synology-git-backend/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for the current session.
skill/synology-git-backend/SKILL.md: 2. If the current task conflicts with `README.md` bullets, stop and clarify with the user before proceeding.
skill/synology-git-backend/SKILL.md: 1. Read `README.md` -- understand the intended outcome for this session.
skill/synology-git-backend/SKILL.md: 3. Self-review against `README.md`'s goal bullets before declaring done.
skill/synology-git-backend/SKILL.md: 5. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
REFERENCED-FILES:
commands/auto-project-run.md
commands/close-check-rumi.md
commands/memory-consolidate.md
project/space-install/README.md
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
CHECK-REFERENCES: exit=0 paths=8 files=22
```
exit=0

Label: check-references-3
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/skills/project-run/script/check-references.ps1 -RepoRoot C:/Users/User/.claude/agent-space-rumi -Paths skill/synology-agent-script/script/synology-agent-script.ps1,skill/synology-agent-script/SKILL.md,skill/synology-agent-script/README.md,skill/synology-agent-script/USER-PROMPT.md,skill/synology-agent-script/tests/py3-shim-install.tests.ps1,skill/synology-agent-script/tests/self/py3-shim-install-docs.ps1,skill/synology-agent-script/tests/self/upload-ahead-binary-safe.ps1,skill/synology-agent-script/tests/self/wrapper-failure-record-docs.ps1
```text
README.md: Already a pro? Just edit this README.md and make it your own. Want to make it easy? [Use the template at the bottom](#editing-this-readme)!
commands/auto-project-run.md: 3. 專案所維護的 asset 的 `README.md`／`SKILL.md`（以及其 command 檔）。
commands/auto-project-run.md: - 由沒參與本輪改動、唯讀的 fresh subagent 回答，只給位置（simply-check 的 `SKILL.md`、targets、sources），不給說明；一個 subagent 可一次答多個 item，每個 item 一行答案。主 session 不自己回答，答案行原樣帶到 review-8。
commands/auto-project-run.md: 跑 `python3 skill/auto-project-run/script/list_runnable.py <專案根目錄> [--base <資料夾>]`，它依共用「item 內的交接段」的定義逐項判定（輸出格式見 `skill/auto-project-run/SKILL.md`）。處理過的 item 會因封存或新增 `- [ ]` 待裁決而不再列入。`RUNNABLE-COUNT 0` 就跳到 run-8。輸出最後一行 `NEXT:` 直接寫出下一步：有可跑的 item 時是排在最前面的 `RUNNABLE` 路徑，沒有時是 `run-8`；照這一行接著做就是下一步（2026-10-30 使用者裁示「先改機制／提案 1 照你說的方式修改」，原文見 `skill/auto-project-run/USER-PROMPT.md`）。
commands/auto-project-run.md: 1. `STATE.md`／`README.md` 明示的核心參照文件（例如 `AGENT-ENVIRONMENT-ARCHITECTURE.md`）。
commands/auto-project-run.md: 3. 專案所維護的 asset 的 `README.md`／`SKILL.md`（以及其 command 檔）。
commands/auto-project-run.md: 對每個仍待辦的項目，檢查它要修改的範圍（會動到的檔案、資產、環境）是不是本專案的負責範圍。負責範圍以 review-0 的核心文件為準（例如 `STATE.md` 的「範疇」段、`README.md`、`TARGET.md`）。
commands/auto-project-run.md: - **不在範圍內，且能確定負責的專案**（依據本專案核心文件、或對方專案 `STATE.md` 的「範疇」段／`README.md`；分列、切 task、本地佇列的機制 item 屬 token-saving，見 review-3）：移到該專案。
commands/auto-project-run.md: - `## 待裁決`：run 寫入（run-4、run-5）。每個問題一條，格式 `- [ ] <日期> <問題：發生了什麼、卡在哪、可能的處理方式> 已試：<用過的現成工具與結果> 出處：<卡住它的 SPEC 章節或使用者原話>`，不得與該 item「已裁決」的答案矛盾（2026-11-02 使用者裁示，原文見 `skill/auto-project-run/USER-PROMPT.md`）。寫入前，理由先照 `[[project-run]]` SKILL 第 6 節過 `[[simply-check]]`，答案行附在條目下一行；答 no 的照該節不寫（2026-11-11 使用者：「agent 需要裁決的理由也要經過 /simply-check」）。review 問完後改成 `- [x]`，並在下一行縮排寫 `裁決（<日期>）：<使用者回答原文>`。
commands/auto-project-run.md: - sources：review-0 的核心運作文件，以及記錄使用者裁示原話的 `USER-PROMPT.md`／item。
commands/auto-project-run.md: - `no`：把答案行以日期標記追加到 item 文末（不改原文），照 simply-check「Fixing a no」交由該 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。
commands/auto-project-run.md: 跑 `python3 skill/auto-project-run/script/list_runnable.py <專案根目錄> [--base <資料夾>]`，它依共用「item 內的交接段」的定義逐項判定（輸出格式見 `skill/auto-project-run/SKILL.md`）。處理過的 item 會因封存或新增 `- [ ]` 待裁決而不再列入。`RUNNABLE-COUNT 0` 就跳到 run-8。輸出最後一行 `NEXT:` 直接寫出下一步：有可跑的 item 時是排在最前面的 `RUNNABLE` 路徑，沒有時是 `run-8`；照這一行接著做就是下一步（2026-10-30 使用者裁示「先改機制／提案 1 照你說的方式修改」，原文見 `skill/auto-project-run/USER-PROMPT.md`）。
commands/auto-project-run.md: 選定的 item 有 `## 本地佇列` 段時，由 `/project-run` 的 `--handoff` 步驟（`[[project-run]]` SKILL 第 2 節步驟 0）回收已 `PASS` 的 task、撤下還沒跑的 task，本模式不自己做；`/project-run` 用回收的成果寫 Contract、跑 gate，不重做本地佇列已做完的工作（2026-11-02 使用者裁示「也套用」，原文見 `skill/auto-project-run/USER-PROMPT.md`）。
commands/close-check-rumi.md: 1. 執行 `skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath <本專案目錄> -FixOrphan`。腳本以檔名為鍵，對每個 ORPHANED 檔案補一列索引（冪等，重複執行不會重複列），並輸出 `FIXED: <path>`；排除 `README.md` 與 `_` 開頭檔案。
commands/memory-consolidate.md: | SKILL | 描述「做某件事該怎麼做／要避開什麼」，且有對應的現有 SKILL（掃 `~/.claude/skills/*/SKILL.md` 與 agent-space-rumi、agent-framework 的 `skill/`） | 併入該 SKILL 的 SKILL.md；慣例見 `asset-set` SKILL（規則放 SKILL.md、累積的踩雷放 wiki） |
project/space-install/README.md:   `agent-workspace-maintain` 專案負責，見該專案 `README.md`）
skill/auto-project-run/README.md: - 封存機制（`archive_item.py`，含 `--base`，以及 `check_archive_prefixes.py`）屬公用機制，放在 agent-framework 的 `project-run`（`skills/project-run/script/`，SKILL 第 9 節），本資產不放（2026-11-02 使用者：機制類的應該要在 agent-framework，auto-project-run 只是個人習慣；原話見 `USER-PROMPT.md`）。
skill/auto-project-run/README.md: - `hooks/hook-stop-auto-run-guard.ps1` 是 Stop hook，只讀 transcript：最後一個人輸入是 `/auto-project-run` 且參數含 `--run`、之後最後一次執行 `list_runnable.py` 的 Bash 指令印出的 `RUNNABLE-COUNT <N>` 還沒有或不是 0，就擋下結束回合；別的指令印出的數字不算，印過 0 之後 `list_runnable.py` 又印出非 0 會重新擋（2026-11-10 使用者：他上次跑也沒有跑到0就停下來了；原話見 `USER-PROMPT.md`）並在 reason 給 NEXT（run-4、run-6、run-7）；其他情況都不擋。它和 agent-framework 的 project-run hook 互不引用（2026-11-09 使用者：可以用 hook 但是兩個不要混在一起；原話見 `USER-PROMPT.md`）。自測 `tests/self/self-test-run-mode-stop-guard.ps1` 通過。
skill/auto-project-run/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/auto-project-run/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/auto-project-run/SKILL.md: 6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
skill/close-check-rumi-scan/README.md: - 每個 item 剛好一列，格式為 `RESULT<TAB>檔名<TAB>說明`，依檔名排序；`README.md`、底線開頭的檔、非 `.md` 檔不算 item。
skill/close-check-rumi-scan/SKILL.md: 1. Read `README.md` to confirm what "done" looks like.
skill/close-check-rumi-scan/SKILL.md: - Reads every `*.md` in `<items-dir>` except `README.md` and names starting with `_`.
skill/close-check-rumi-scan/SKILL.md: - An item is enforced when its name is `close-check-rumi-item-<YYYYMMDD-HHMMSS>-<4hex>-<slug>.md` with a timestamp at or after the cutoff (default `20261021-000000`, `--from` overrides it). Every other `*.md` (legacy numbering, older timestamps, `README.md`, names starting with `_`) is skipped and only counted. `--only` limits the candidates to the named files.
skill/close-check-rumi-scan/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/close-check-rumi-scan/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/close-check-rumi-scan/SKILL.md: 6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
skill/git-fix/SKILL.md: Read `README.md` first to confirm the goal: four repos, three layers, fully synced. Deploy-layer method details belong to agent-framework's `framework-lifecycle` skill (`## Install flow`); this file records the order and the judgment calls.
skill/git-fix/SKILL.md: 1. Read `README.md`.
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
skill/permission-lifecycle/README.md: - 完整 hook 邏輯、I/O 契約、CLI 參數判準、目錄結構、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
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
skill/synology-agent-script/README.md: - skills-delete performs the asset-set-mandated archive flow (remote tar.gz to 08-archive/skill/, original path removed, committed, pushed) through synology-git-backend.ps1's `write` (archive upload, independent call) + `remove-commit` (original path removal and commit+push, atomic within a single remote-lock hold) actions -- see SKILL.md "skills-delete implementation note" for why write stays a separate call and what the prior three-step (write/remove/publish) design's failure gap was
skill/synology-agent-script/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-agent-script.ps1` and its actions below; this SKILL.md is the entry map, not the runtime.
skill/synology-agent-script/SKILL.md: All actions are invoked via `synology-agent-script.ps1 -Action <name>`.
skill/synology-agent-script/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for the current session.
skill/synology-agent-script/SKILL.md: 2. If the current task conflicts with `README.md` bullets, stop and clarify with the user before proceeding.
skill/synology-agent-script/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/synology-agent-script/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/synology-agent-script/SKILL.md: 6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
skill/synology-agent-script/SKILL.md: `py3-shim-install` (v1.14.0) gives Git Bash a working `python3` and `python`. It writes two extensionless bash shims into `-ShimDir` (default `~/.claude/py3-shim`). Each shim exports `PYTHONHOME` (the highest `%LOCALAPPDATA%\Programs\Python\Python3*` that holds `python.exe`, or `-PythonHome`) and `PYTHONUTF8=1`, converts any argument of the form `/<drive>/...` to `<drive>:/...` with `cygpath -m` (so a `/c/...` script path works under `MSYS_NO_PATHCONV=1`), then runs that `python.exe`. Install is idempotent: a file is rewritten only when its content differs. `-AddToBashrc` appends a marker block (`py3-shim-install begin` .. `end`) that puts the shim directory first on PATH in `-BashrcPath` (default `~/.bashrc`); the result field `bashrc` is `added`, `present` (marker already there, file untouched) or `skipped` (no `-AddToBashrc`, file never touched). A Git Bash check then runs `python3 -c 'print(40+2)'` with `PYTHONHOME` unset and expects 42. Output: one JSON line `{ok, shim_dir, python_home, files, bashrc, verified}`. Fail-closed: no `python.exe` found gives `{ok:false, reason:'python-not-found'}`, exit 1 and no file written; a failed Git Bash check gives `reason:'verify-failed'` and exit 1. Offline test: `tests/py3-shim-install.tests.ps1`.
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/README.md: - `synology-git-backend.ps1` 提供 42 個契約動作（status / read / write / list / remove / move / publish / describe / rev-parse / diff-paths / find / grep / log / archive-plan / revert-and-sync / push-files / verify-published / delete-branch / write-commit / remove-commit / nas-rev-sync / nas-commit-native / sync-upload-ahead / rebase-continue / merge-ff / fetch-upstream-ref / realign-main-tree / reclaim-uploads / branch-heads / push-branch / snapshot-backup / archive-branch / bundle-branch / retire-branch / queue-hold / queue-release / sync-local-clone / record-note / stash-list / stash-show / stash-drop），寫入類動作全部帶 baseline-guard（`remove`/`remove-commit`/`nas-commit-native` 除外——刪除操作、以及直接 commit 既有 dirty 內容的操作，沒有單一「新內容」blob 可比對雜湊，語意由 SKILL.md 定義）
skill/synology-git-backend/README.md: - Header 版本、`describe` 輸出的 `version`、SKILL.md frontmatter `version` 三處必須一致；三者目前已一併收斂到 v2.37.0（v2.37.0：新增 `init-identity-config`，本機建立 backend 自己的身分設定檔，已存在不覆蓋；）v2.36.0（v2.36.0：`record-note` 新增 `-Result FAIL:<CODE>`，失敗寫成 `FAIL:<CODE>` 列、不給時仍是 NOTE，其他值一律 ARGUMENT_INVALID 不寫列，表不可用時進 backlog 結果不變；）v2.35.0（v2.35.0：新增唯讀 `stash-list`／`stash-show` 與受保護的 `stash-drop`；`stash-show` 逐檔比對 stash（含 `stash^3` 未追蹤檔）與 NAS 工作樹、上游 tip，新內容相同或刪除型已不存在就算已存在，輸出每檔 `present` 與整份 `all_present`；`stash-drop -Ref <完整 sha>` 重新比對，只有 `all_present` 為 true 才丟，其餘 BLOCKED 不動 stash；）v2.34.0（v2.34.0：新增 `sync-local-clone`（realign → 驗證發布 sha 在 origin/master → 建 backup branch → 才 reset 本機 clone，任一步失敗不動 clone 並寫「git 排隊」表）與 `record-note`（`-Summary`／`-Detail` 寫一列 NOTE，密碼類字串先遮掉），測試 `tests/sync-local-clone-record-note.tests.ps1`；v2.33.0：git 排隊分頁加 I..M 欄，見下方 v2.33.0 條；v2.32.0：新增 git 排隊試算表（`git-queue-sheet.ps1`，見下一條）與 `queue-hold`／`queue-release` 兩個動作，測試 `tests/git-queue-sheet.tests.ps1`、`tests/self/git-queue-sheet-v2320.ps1`；v2.31.0：新增 `bundle-branch`（把 NAS 分支存成可還原驗證過的 git bundle 到 `/home/jenkins/git-bundles/<repo>/`）與 `retire-branch`（不 force、tip 必須吻合，在上游與 NAS 一起刪分支）；測試 `tests/bundle-retire.tests.ps1`；v2.30.0：新增 `snapshot-backup`（把 NAS 工作樹未 commit 的內容以暫存 index 備份成 `backup/pre-sync-<ts>` 分支並推上游驗證，`-Align` 另存 tar 後把工作樹清乾淨）與 `archive-branch`（不會 merge 的分支在 NAS 與上游改名為 `archive/<b>`，驗證後才刪舊名，內容不丟）；git-fix 不再需要原生 ssh；測試 `tests/snapshot-archive.tests.ps1`；v2.29.0：新增唯讀 `branch-heads`（列出 NAS 工作樹與上游的 `refs/heads`）與 `push-branch`（不 force，把指定分支在 NAS 與上游補成同一個 SHA，分歧、缺漏、被 secret scanner 擋都失敗且不動兩邊）；測試 `tests/branch-sync.tests.ps1`；v2.28.0：新增 `reclaim-uploads`——`push-files` 留在 NAS 主樹的自己的殘留，僅在工作副本與呼叫端本機檔逐位元相同時才還原／移除，任何一條無法證明是自己的就整批 BLOCKED 不動；測試 `tests/self/reclaim-uploads-behavior.ps1`、`tests/reclaim-uploads.tests.ps1`；v2.27.0：新增 `realign-main-tree`——分歧的 NAS 主工作樹，逐 commit 逐檔證明本地獨有 commit 的內容上游已有同一份 blob 才對齊到上游 tip，否則停下並列出差異，測試 `tests/self/realign-main-tree-behavior.ps1`、`tests/realign-main-tree.tests.ps1`；v2.26.0：帶 `-BaseCommit` 時上傳守門只看上游、不再看 `.basehash` sidecar，缺 sidecar、sidecar 過時或殘留舊 sidecar 都不再被拒，新測試 `tests/sidecar-free-upload.tests.ps1`；前一版 v2.25.0 讓 `fetch-upstream-ref` 與 `merge-ff` 取得真正的上游 tip：NAS 主工作樹落後時報 `MAIN TREE LAGS UPSTREAM`，`merge-ff` 以 HEAD 實測核對；前一版 v2.24.1 為 SPEC gate 最終修正：所有重試路徑先查狀態再動作（revert-and-sync、rebase-continue、merge-ff、delete-branch 無事可做回 ALREADY_SYNCED，detached push 與 temp-worktree 建立重試先探測），push 後探測未確認上游 tip 的發布回 PARTIAL / PUBLISHED_UNVERIFIED 而非 COMPLETED，SKILL.md 的 `-Force` 與 COMPLETED 敘述更正，新增 permission hook 呼叫形式測試；v2.24.0 為文件與死碼清理：移除只作用於舊 claude-skills repo 的 taxonomy rule engine 與 auto-skill-sync 死碼、companion 腳本退役移入 `archive/`、SKILL.md 新增 action 選擇表，各 action 行為不變；publish 的 pull 步驟自 AC5 起不再使用 `--autostash`（下列 v2.17.0／v2.18.1 為當時的歷史描述）；v2.23.0 在 `sync-upload-ahead` 發布成功後，對 FileMap 的 `local` 若是本機 clone 內該已發布路徑的工作副本且 blob 與發布 commit 相同就還原（印 `RESTORED:`），blob 不同只印 `LEFT:` 不動，發布流程不再在 clone 留下已發布檔的未提交副本，測試 `tests/self/publish-restore-local-copy.ps1`；v2.22.1 修正 `fetch-upstream-ref` 在沒有 config.json、不帶身分參數時仍先讀身分設定而失敗：local-only 判斷移到讀 config 之前，其他 action 行為不變，測試 `tests/self/fetch-upstream-ref-no-identity-config.ps1`；v2.22.0 新增 Upload guard（見下一條）；v2.21.0 新增 Upstream baseline rule（見下一條）；v2.20.0 新增 `read -Ref`：`-Action read -Ref <ref>` 讀取該 ref 已 commit 的內容並登記同一基準的 baseline，詳見下一條；v2.19.0 新增 `merge-ff`：NAS 主工作樹乾淨時，用 `git merge --ff-only` 把 NAS 側分支（裸名稱）或剛 fetch 的上游（`origin/<目前分支>`）快轉進目前分支，不 push；髒樹、detached HEAD、分支不存在、非 HEAD 後代一律拒絕；`delete-branch` 遇到上游沒有的 NAS 專屬分支時略過第二跳、仍刪本地；測試 `tests/merge-ff.tests.ps1`（live NAS 拋棄式 repo）；v2.18.1 為 `rebase-continue` 推送補強：卡住期間上游前進導致 push 被拒時，照 publish 的 pull 步驟（`pull --rebase --autostash`）整合一次再推，整合又衝突就停在 rebase 中並列出未合併檔，改好後再跑一次；已無 rebase 但有未推 commit 時直接走推送段、不需 `-Paths`；測試 `tests/rebase-continue.tests.ps1` R5／R6；v2.18.0 新增 `rebase-continue`：NAS 主工作樹停在 rebase 衝突時，先用 `write` 把衝突檔改好，再用本動作收尾；`-Paths` 必須剛好等於未合併檔清單、檔內不得殘留衝突標記，才會 `git add`＋`rebase --continue`＋依分支名 push，取代「請使用者允許原生 ssh」；測試 `tests/rebase-continue.tests.ps1`（live NAS 拋棄式 repo）；v2.17.1 為純文件：SKILL.md 新增 Bash 工具呼叫慣例——一律以 `powershell -NoProfile -File "<入口>" -Action ...` 直接呼叫入口，不用變數前綴＋`-Command "& $backend"`、不加 `export MSYS_NO_PATHCONV` 前綴，才會命中既有 `-File` allow rule，不新增任何 allow rule；測試 `tests/self/synology-git-backend-call-convention-v2171.ps1`；v2.17.0 為 publish 的 pull 步驟改成 `git pull --rebase --autostash origin <目前分支>`：peer session 的 unstaged／staged 髒檔不再造成 `cannot pull with rebase: You have unstaged changes`，多值 `branch.<n>.merge` 不再出現 `Cannot rebase onto multiple branches`；push 同樣指定分支名（含 `-SkipRebase`／staged 殘留而跳過 rebase 時，只要分支存在於 origin）；detached HEAD 或分支不在 origin 時退回不帶分支名的 `--autostash` 並印 WARNING；autostash 無法乾淨還原時保留 stash 並印 WARNING、commit 仍會推送；peer 原本已 staged 的變更經 autostash 還原後變成 unstaged（內容與刪除都保留，只是 index 狀態需重新 add）；`-SkipRebase` 不跑 pull 的行為不變；測試 `tests/publish-pull-autostash.tests.ps1`（live NAS 拋棄式 repo）；v2.16.0 新增連線參數預設身分：`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` 省略時由 `identity-defaults.ps1` 的 `Resolve-IdentityDefaults` 從 backend 自己的 `%APPDATA%\synology-git-backend\config.json`（`remoteHost`/`port`/`sshUser`/`sshKey`；環境變數 `SGB_CONFIG_PATH` 可覆寫路徑）補齊，只讀這一份檔、不讀其他資產的 config；顯式參數永遠優先；`-RemoteRoot` 永遠不從 config 補、仍須明示；config 不存在或缺欄位時報錯並點名欄位與預期路徑；測試 `tests/identity-defaults.tests.ps1`（離線）與 `tests/identity-defaults-live.tests.ps1`（live，在 NAS 的 /tmp/sgb-* 拋棄式 repo 內執行、結束即移除，NAS 不可達時 SKIP）；v2.15.0（v2.15.0 新增 opt-in `sync-upload-ahead -TempWorktree`：NAS 主工作樹有無關髒改動時改走一次性 detached worktree 發布；僅在髒檔與上傳/刪除範圍重疊時拒絕；`-SkipRebase` 在此模式無效、NAS 本地分支會落後 origin 直到下次 pull（`read`/`verify-published`/`diff-paths`/`nas-rev-sync` 在此之前看到舊內容）、dirty probe 與建 worktree 之間有 TOCTOU 視窗、與 peer 共用 `.git` 的 ref/worktree 鎖仍可能衝突；稽核寫入 `publish-tempworktree-audit.log` 或 `-AuditLogPath`；wrapper 一律傳 `-Force`；預設行為不變；v2.14.1 為 publish 大量 `-Paths` 分塊；v2.14.0 為 `remove`/`remove-commit` 順手清掉變空的父目錄、`write`/`write-commit` 上傳後驗證遠端檔案大小；v2.12.0 新增 `nas-rev-sync`/`nas-commit-native`/`sync-upload-ahead` 三個動作時 bump；v2.13.0 為 publish 已 staged 刪除／rename 舊路徑修復；v2.13.1 為 Git Bash `-RemoteRoot` 路徑被 MSYS 改寫的自動還原；v2.13.2 為 Git Bash 本機路徑參數 `/c/...` 自動轉 `C:\...`）
skill/synology-git-backend/README.md: - MEMORY `[[reference-asset-storage-path-synology-git-backend-script]]` 是本機安裝路徑的權威來源；原本記載在此的兩筆舊 MEMORY slug 經 2026-10-02 全文搜尋確認已不存在、已從 SKILL.md 的 Related MEMORY slugs 表移除（細節見 SKILL.md 同表下方附註）；呼叫慣例請見本檔下方「呼叫慣例與已知陷阱」一節
skill/synology-git-backend/README.md: - Action 選擇與阻擋處理（SPEC 第 4 節；表格與完整規則在 SKILL.md「Action selection」）：單檔更新用 `write`、單檔上傳＋提交＋發布用 `write-commit`、單路徑刪除並發布用 `remove-commit`、多檔批次發布用 `push-files`、多檔上傳 NAS 成單一 commit 用 `sync-upload-ahead`、提交遠端既有的指定路徑用 `publish -Paths`、驗證第二跳用 `verify-published`、檢查 NAS 工作樹用 `nas-rev-sync`；範圍外 dirty files 預設停止，`-IgnoreNoise` 與 `-Force` 是不同的旗標、都不是一般故障排除手段，失敗時只照結果的 `safe_next_action` 做下一步，不改用 `-Force`、盲目重試、換 action 或加寬 allow rule；呼叫端只在結果 `published: true` 且 `verified: true`、並且 `verify-published`（NAS 工作樹用 `nas-rev-sync`）通過後才可回報任務完成；後端結果的 `status: COMPLETED` 是 action status（該 action 自己的步驟做完），不是呼叫端的 completion claim：`COMPLETED` 且 `published: false` 表示什麼都沒發布（dry-run rehearsal、`merge-ff`、`write` 等），push 後探測未確認上游 tip 則回 `PARTIAL` / `PUBLISHED_UNVERIFIED`；`-Force` 只跳過三個拒絕（`.basehash` 基準檢查、`move` 目的地已存在、`archive-plan` 同日碰撞），不豁免 upload-guard
skill/synology-git-backend/README.md: - Git Bash 呼叫本工具不需要 `export MSYS_NO_PATHCONV=1`／`MSYS2_ARG_CONV_EXCL='*'` 前綴（SKILL.md「呼叫慣例」）：`-RemoteRoot` 被 MSYS 改寫時由 `Resolve-RemoteRoot` 自動還原（v2.13.1+），本機路徑參數 `-LocalFile`/`-MessageFile`/`-SshKey`/`-FileMapFile`/`-AuditLogPath` 若收到 `/c/...` 由 `Resolve-LocalPath` 自動轉成 `C:\...`（v2.13.2+）；只有 `/tmp` 開頭的 `-RemoteRoot` 要寫成 `//tmp/...`
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/SKILL.md: description: PowerShell script asset -- synology-git backend for asset-storage-path. Main entry is `synology-git-backend.ps1`; SKILL.md documents capabilities.
skill/synology-git-backend/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-git-backend.ps1` and its 42 contract actions; this SKILL.md is the entry map, not the runtime.
skill/synology-git-backend/SKILL.md: This script always lives alongside this SKILL.md under `.claude\skills\synology-git-backend\`; resolve it relative to `$env:USERPROFILE` rather than hand-typing an absolute path -- that way it keeps working across machines and accounts, and across future relocations.
skill/synology-git-backend/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for the current session.
skill/synology-git-backend/SKILL.md: 2. If the current task conflicts with `README.md` bullets, stop and clarify with the user before proceeding.
skill/synology-git-backend/SKILL.md: 1. Read `README.md` -- understand the intended outcome for this session.
skill/synology-git-backend/SKILL.md: 3. Self-review against `README.md`'s goal bullets before declaring done.
skill/synology-git-backend/SKILL.md: 5. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
REFERENCED-FILES:
commands/auto-project-run.md
commands/close-check-rumi.md
commands/memory-consolidate.md
project/space-install/README.md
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
CHECK-REFERENCES: exit=0 paths=8 files=22
```
exit=0

Label: final3-self-tests-wrapper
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

Label: check-references-4
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/skills/project-run/script/check-references.ps1 -RepoRoot C:/Users/User/.claude/agent-space-rumi -Paths skill/synology-agent-script/script/synology-agent-script.ps1,skill/synology-agent-script/SKILL.md,skill/synology-agent-script/README.md,skill/synology-agent-script/USER-PROMPT.md,skill/synology-agent-script/tests/py3-shim-install.tests.ps1,skill/synology-agent-script/tests/self/py3-shim-install-docs.ps1,skill/synology-agent-script/tests/self/upload-ahead-binary-safe.ps1,skill/synology-agent-script/tests/self/wrapper-failure-record-docs.ps1
```text
README.md: Already a pro? Just edit this README.md and make it your own. Want to make it easy? [Use the template at the bottom](#editing-this-readme)!
commands/auto-project-run.md: 3. 專案所維護的 asset 的 `README.md`／`SKILL.md`（以及其 command 檔）。
commands/auto-project-run.md: - 由沒參與本輪改動、唯讀的 fresh subagent 回答，只給位置（simply-check 的 `SKILL.md`、targets、sources），不給說明；一個 subagent 可一次答多個 item，每個 item 一行答案。主 session 不自己回答，答案行原樣帶到 review-8。
commands/auto-project-run.md: 跑 `python3 skill/auto-project-run/script/list_runnable.py <專案根目錄> [--base <資料夾>]`，它依共用「item 內的交接段」的定義逐項判定（輸出格式見 `skill/auto-project-run/SKILL.md`）。處理過的 item 會因封存或新增 `- [ ]` 待裁決而不再列入。`RUNNABLE-COUNT 0` 就跳到 run-8。輸出最後一行 `NEXT:` 直接寫出下一步：有可跑的 item 時是排在最前面的 `RUNNABLE` 路徑，沒有時是 `run-8`；照這一行接著做就是下一步（2026-10-30 使用者裁示「先改機制／提案 1 照你說的方式修改」，原文見 `skill/auto-project-run/USER-PROMPT.md`）。
commands/auto-project-run.md: 1. `STATE.md`／`README.md` 明示的核心參照文件（例如 `AGENT-ENVIRONMENT-ARCHITECTURE.md`）。
commands/auto-project-run.md: 3. 專案所維護的 asset 的 `README.md`／`SKILL.md`（以及其 command 檔）。
commands/auto-project-run.md: 對每個仍待辦的項目，檢查它要修改的範圍（會動到的檔案、資產、環境）是不是本專案的負責範圍。負責範圍以 review-0 的核心文件為準（例如 `STATE.md` 的「範疇」段、`README.md`、`TARGET.md`）。
commands/auto-project-run.md: - **不在範圍內，且能確定負責的專案**（依據本專案核心文件、或對方專案 `STATE.md` 的「範疇」段／`README.md`；分列、切 task、本地佇列的機制 item 屬 token-saving，見 review-3）：移到該專案。
commands/auto-project-run.md: - `## 待裁決`：run 寫入（run-4、run-5）。每個問題一條，格式 `- [ ] <日期> <問題：發生了什麼、卡在哪、可能的處理方式> 已試：<用過的現成工具與結果> 出處：<卡住它的 SPEC 章節或使用者原話>`，不得與該 item「已裁決」的答案矛盾（2026-11-02 使用者裁示，原文見 `skill/auto-project-run/USER-PROMPT.md`）。寫入前，理由先照 `[[project-run]]` SKILL 第 6 節過 `[[simply-check]]`，答案行附在條目下一行；答 no 的照該節不寫（2026-11-11 使用者：「agent 需要裁決的理由也要經過 /simply-check」）。review 問完後改成 `- [x]`，並在下一行縮排寫 `裁決（<日期>）：<使用者回答原文>`。
commands/auto-project-run.md: - sources：review-0 的核心運作文件，以及記錄使用者裁示原話的 `USER-PROMPT.md`／item。
commands/auto-project-run.md: - `no`：把答案行以日期標記追加到 item 文末（不改原文），照 simply-check「Fixing a no」交由該 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。
commands/auto-project-run.md: 跑 `python3 skill/auto-project-run/script/list_runnable.py <專案根目錄> [--base <資料夾>]`，它依共用「item 內的交接段」的定義逐項判定（輸出格式見 `skill/auto-project-run/SKILL.md`）。處理過的 item 會因封存或新增 `- [ ]` 待裁決而不再列入。`RUNNABLE-COUNT 0` 就跳到 run-8。輸出最後一行 `NEXT:` 直接寫出下一步：有可跑的 item 時是排在最前面的 `RUNNABLE` 路徑，沒有時是 `run-8`；照這一行接著做就是下一步（2026-10-30 使用者裁示「先改機制／提案 1 照你說的方式修改」，原文見 `skill/auto-project-run/USER-PROMPT.md`）。
commands/auto-project-run.md: 選定的 item 有 `## 本地佇列` 段時，由 `/project-run` 的 `--handoff` 步驟（`[[project-run]]` SKILL 第 2 節步驟 0）回收已 `PASS` 的 task、撤下還沒跑的 task，本模式不自己做；`/project-run` 用回收的成果寫 Contract、跑 gate，不重做本地佇列已做完的工作（2026-11-02 使用者裁示「也套用」，原文見 `skill/auto-project-run/USER-PROMPT.md`）。
commands/close-check-rumi.md: 1. 執行 `skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath <本專案目錄> -FixOrphan`。腳本以檔名為鍵，對每個 ORPHANED 檔案補一列索引（冪等，重複執行不會重複列），並輸出 `FIXED: <path>`；排除 `README.md` 與 `_` 開頭檔案。
commands/memory-consolidate.md: | SKILL | 描述「做某件事該怎麼做／要避開什麼」，且有對應的現有 SKILL（掃 `~/.claude/skills/*/SKILL.md` 與 agent-space-rumi、agent-framework 的 `skill/`） | 併入該 SKILL 的 SKILL.md；慣例見 `asset-set` SKILL（規則放 SKILL.md、累積的踩雷放 wiki） |
project/space-install/README.md:   `agent-workspace-maintain` 專案負責，見該專案 `README.md`）
skill/auto-project-run/README.md: - 封存機制（`archive_item.py`，含 `--base`，以及 `check_archive_prefixes.py`）屬公用機制，放在 agent-framework 的 `project-run`（`skills/project-run/script/`，SKILL 第 9 節），本資產不放（2026-11-02 使用者：機制類的應該要在 agent-framework，auto-project-run 只是個人習慣；原話見 `USER-PROMPT.md`）。
skill/auto-project-run/README.md: - `hooks/hook-stop-auto-run-guard.ps1` 是 Stop hook，只讀 transcript：最後一個人輸入是 `/auto-project-run` 且參數含 `--run`、之後最後一次執行 `list_runnable.py` 的 Bash 指令印出的 `RUNNABLE-COUNT <N>` 還沒有或不是 0，就擋下結束回合；別的指令印出的數字不算，印過 0 之後 `list_runnable.py` 又印出非 0 會重新擋（2026-11-10 使用者：他上次跑也沒有跑到0就停下來了；原話見 `USER-PROMPT.md`）並在 reason 給 NEXT（run-4、run-6、run-7）；其他情況都不擋。它和 agent-framework 的 project-run hook 互不引用（2026-11-09 使用者：可以用 hook 但是兩個不要混在一起；原話見 `USER-PROMPT.md`）。自測 `tests/self/self-test-run-mode-stop-guard.ps1` 通過。
skill/auto-project-run/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/auto-project-run/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/auto-project-run/SKILL.md: 6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
skill/close-check-rumi-scan/README.md: - 每個 item 剛好一列，格式為 `RESULT<TAB>檔名<TAB>說明`，依檔名排序；`README.md`、底線開頭的檔、非 `.md` 檔不算 item。
skill/close-check-rumi-scan/SKILL.md: 1. Read `README.md` to confirm what "done" looks like.
skill/close-check-rumi-scan/SKILL.md: - Reads every `*.md` in `<items-dir>` except `README.md` and names starting with `_`.
skill/close-check-rumi-scan/SKILL.md: - An item is enforced when its name is `close-check-rumi-item-<YYYYMMDD-HHMMSS>-<4hex>-<slug>.md` with a timestamp at or after the cutoff (default `20261021-000000`, `--from` overrides it). Every other `*.md` (legacy numbering, older timestamps, `README.md`, names starting with `_`) is skipped and only counted. `--only` limits the candidates to the named files.
skill/close-check-rumi-scan/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/close-check-rumi-scan/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/close-check-rumi-scan/SKILL.md: 6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
skill/git-fix/SKILL.md: Read `README.md` first to confirm the goal: four repos, three layers, fully synced. Deploy-layer method details belong to agent-framework's `framework-lifecycle` skill (`## Install flow`); this file records the order and the judgment calls.
skill/git-fix/SKILL.md: 1. Read `README.md`.
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
skill/permission-lifecycle/README.md: - 完整 hook 邏輯、I/O 契約、CLI 參數判準、目錄結構、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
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
skill/synology-agent-script/README.md: - skills-delete performs the asset-set-mandated archive flow (remote tar.gz to 08-archive/skill/, original path removed, committed, pushed) through synology-git-backend.ps1's `write` (archive upload, independent call) + `remove-commit` (original path removal and commit+push, atomic within a single remote-lock hold) actions -- see SKILL.md "skills-delete implementation note" for why write stays a separate call and what the prior three-step (write/remove/publish) design's failure gap was
skill/synology-agent-script/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-agent-script.ps1` and its actions below; this SKILL.md is the entry map, not the runtime.
skill/synology-agent-script/SKILL.md: All actions are invoked via `synology-agent-script.ps1 -Action <name>`.
skill/synology-agent-script/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for the current session.
skill/synology-agent-script/SKILL.md: 2. If the current task conflicts with `README.md` bullets, stop and clarify with the user before proceeding.
skill/synology-agent-script/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/synology-agent-script/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/synology-agent-script/SKILL.md: 6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
skill/synology-agent-script/SKILL.md: `py3-shim-install` (v1.14.0) gives Git Bash a working `python3` and `python`. It writes two extensionless bash shims into `-ShimDir` (default `~/.claude/py3-shim`). Each shim exports `PYTHONHOME` (the highest `%LOCALAPPDATA%\Programs\Python\Python3*` that holds `python.exe`, or `-PythonHome`) and `PYTHONUTF8=1`, converts any argument of the form `/<drive>/...` to `<drive>:/...` with `cygpath -m` (so a `/c/...` script path works under `MSYS_NO_PATHCONV=1`), then runs that `python.exe`. Install is idempotent: a file is rewritten only when its content differs. `-AddToBashrc` appends a marker block (`py3-shim-install begin` .. `end`) that puts the shim directory first on PATH in `-BashrcPath` (default `~/.bashrc`); the result field `bashrc` is `added`, `present` (marker already there, file untouched) or `skipped` (no `-AddToBashrc`, file never touched). A Git Bash check then runs `python3 -c 'print(40+2)'` with `PYTHONHOME` unset and expects 42. Output: one JSON line `{ok, shim_dir, python_home, files, bashrc, verified}`. Fail-closed: no `python.exe` found gives `{ok:false, reason:'python-not-found'}`, exit 1 and no file written; a failed Git Bash check gives `reason:'verify-failed'` and exit 1. Offline test: `tests/py3-shim-install.tests.ps1`.
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/README.md: - `synology-git-backend.ps1` 提供 42 個契約動作（status / read / write / list / remove / move / publish / describe / rev-parse / diff-paths / find / grep / log / archive-plan / revert-and-sync / push-files / verify-published / delete-branch / write-commit / remove-commit / nas-rev-sync / nas-commit-native / sync-upload-ahead / rebase-continue / merge-ff / fetch-upstream-ref / realign-main-tree / reclaim-uploads / branch-heads / push-branch / snapshot-backup / archive-branch / bundle-branch / retire-branch / queue-hold / queue-release / sync-local-clone / record-note / stash-list / stash-show / stash-drop），寫入類動作全部帶 baseline-guard（`remove`/`remove-commit`/`nas-commit-native` 除外——刪除操作、以及直接 commit 既有 dirty 內容的操作，沒有單一「新內容」blob 可比對雜湊，語意由 SKILL.md 定義）
skill/synology-git-backend/README.md: - Header 版本、`describe` 輸出的 `version`、SKILL.md frontmatter `version` 三處必須一致；三者目前已一併收斂到 v2.37.0（v2.37.0：新增 `init-identity-config`，本機建立 backend 自己的身分設定檔，已存在不覆蓋；）v2.36.0（v2.36.0：`record-note` 新增 `-Result FAIL:<CODE>`，失敗寫成 `FAIL:<CODE>` 列、不給時仍是 NOTE，其他值一律 ARGUMENT_INVALID 不寫列，表不可用時進 backlog 結果不變；）v2.35.0（v2.35.0：新增唯讀 `stash-list`／`stash-show` 與受保護的 `stash-drop`；`stash-show` 逐檔比對 stash（含 `stash^3` 未追蹤檔）與 NAS 工作樹、上游 tip，新內容相同或刪除型已不存在就算已存在，輸出每檔 `present` 與整份 `all_present`；`stash-drop -Ref <完整 sha>` 重新比對，只有 `all_present` 為 true 才丟，其餘 BLOCKED 不動 stash；）v2.34.0（v2.34.0：新增 `sync-local-clone`（realign → 驗證發布 sha 在 origin/master → 建 backup branch → 才 reset 本機 clone，任一步失敗不動 clone 並寫「git 排隊」表）與 `record-note`（`-Summary`／`-Detail` 寫一列 NOTE，密碼類字串先遮掉），測試 `tests/sync-local-clone-record-note.tests.ps1`；v2.33.0：git 排隊分頁加 I..M 欄，見下方 v2.33.0 條；v2.32.0：新增 git 排隊試算表（`git-queue-sheet.ps1`，見下一條）與 `queue-hold`／`queue-release` 兩個動作，測試 `tests/git-queue-sheet.tests.ps1`、`tests/self/git-queue-sheet-v2320.ps1`；v2.31.0：新增 `bundle-branch`（把 NAS 分支存成可還原驗證過的 git bundle 到 `/home/jenkins/git-bundles/<repo>/`）與 `retire-branch`（不 force、tip 必須吻合，在上游與 NAS 一起刪分支）；測試 `tests/bundle-retire.tests.ps1`；v2.30.0：新增 `snapshot-backup`（把 NAS 工作樹未 commit 的內容以暫存 index 備份成 `backup/pre-sync-<ts>` 分支並推上游驗證，`-Align` 另存 tar 後把工作樹清乾淨）與 `archive-branch`（不會 merge 的分支在 NAS 與上游改名為 `archive/<b>`，驗證後才刪舊名，內容不丟）；git-fix 不再需要原生 ssh；測試 `tests/snapshot-archive.tests.ps1`；v2.29.0：新增唯讀 `branch-heads`（列出 NAS 工作樹與上游的 `refs/heads`）與 `push-branch`（不 force，把指定分支在 NAS 與上游補成同一個 SHA，分歧、缺漏、被 secret scanner 擋都失敗且不動兩邊）；測試 `tests/branch-sync.tests.ps1`；v2.28.0：新增 `reclaim-uploads`——`push-files` 留在 NAS 主樹的自己的殘留，僅在工作副本與呼叫端本機檔逐位元相同時才還原／移除，任何一條無法證明是自己的就整批 BLOCKED 不動；測試 `tests/self/reclaim-uploads-behavior.ps1`、`tests/reclaim-uploads.tests.ps1`；v2.27.0：新增 `realign-main-tree`——分歧的 NAS 主工作樹，逐 commit 逐檔證明本地獨有 commit 的內容上游已有同一份 blob 才對齊到上游 tip，否則停下並列出差異，測試 `tests/self/realign-main-tree-behavior.ps1`、`tests/realign-main-tree.tests.ps1`；v2.26.0：帶 `-BaseCommit` 時上傳守門只看上游、不再看 `.basehash` sidecar，缺 sidecar、sidecar 過時或殘留舊 sidecar 都不再被拒，新測試 `tests/sidecar-free-upload.tests.ps1`；前一版 v2.25.0 讓 `fetch-upstream-ref` 與 `merge-ff` 取得真正的上游 tip：NAS 主工作樹落後時報 `MAIN TREE LAGS UPSTREAM`，`merge-ff` 以 HEAD 實測核對；前一版 v2.24.1 為 SPEC gate 最終修正：所有重試路徑先查狀態再動作（revert-and-sync、rebase-continue、merge-ff、delete-branch 無事可做回 ALREADY_SYNCED，detached push 與 temp-worktree 建立重試先探測），push 後探測未確認上游 tip 的發布回 PARTIAL / PUBLISHED_UNVERIFIED 而非 COMPLETED，SKILL.md 的 `-Force` 與 COMPLETED 敘述更正，新增 permission hook 呼叫形式測試；v2.24.0 為文件與死碼清理：移除只作用於舊 claude-skills repo 的 taxonomy rule engine 與 auto-skill-sync 死碼、companion 腳本退役移入 `archive/`、SKILL.md 新增 action 選擇表，各 action 行為不變；publish 的 pull 步驟自 AC5 起不再使用 `--autostash`（下列 v2.17.0／v2.18.1 為當時的歷史描述）；v2.23.0 在 `sync-upload-ahead` 發布成功後，對 FileMap 的 `local` 若是本機 clone 內該已發布路徑的工作副本且 blob 與發布 commit 相同就還原（印 `RESTORED:`），blob 不同只印 `LEFT:` 不動，發布流程不再在 clone 留下已發布檔的未提交副本，測試 `tests/self/publish-restore-local-copy.ps1`；v2.22.1 修正 `fetch-upstream-ref` 在沒有 config.json、不帶身分參數時仍先讀身分設定而失敗：local-only 判斷移到讀 config 之前，其他 action 行為不變，測試 `tests/self/fetch-upstream-ref-no-identity-config.ps1`；v2.22.0 新增 Upload guard（見下一條）；v2.21.0 新增 Upstream baseline rule（見下一條）；v2.20.0 新增 `read -Ref`：`-Action read -Ref <ref>` 讀取該 ref 已 commit 的內容並登記同一基準的 baseline，詳見下一條；v2.19.0 新增 `merge-ff`：NAS 主工作樹乾淨時，用 `git merge --ff-only` 把 NAS 側分支（裸名稱）或剛 fetch 的上游（`origin/<目前分支>`）快轉進目前分支，不 push；髒樹、detached HEAD、分支不存在、非 HEAD 後代一律拒絕；`delete-branch` 遇到上游沒有的 NAS 專屬分支時略過第二跳、仍刪本地；測試 `tests/merge-ff.tests.ps1`（live NAS 拋棄式 repo）；v2.18.1 為 `rebase-continue` 推送補強：卡住期間上游前進導致 push 被拒時，照 publish 的 pull 步驟（`pull --rebase --autostash`）整合一次再推，整合又衝突就停在 rebase 中並列出未合併檔，改好後再跑一次；已無 rebase 但有未推 commit 時直接走推送段、不需 `-Paths`；測試 `tests/rebase-continue.tests.ps1` R5／R6；v2.18.0 新增 `rebase-continue`：NAS 主工作樹停在 rebase 衝突時，先用 `write` 把衝突檔改好，再用本動作收尾；`-Paths` 必須剛好等於未合併檔清單、檔內不得殘留衝突標記，才會 `git add`＋`rebase --continue`＋依分支名 push，取代「請使用者允許原生 ssh」；測試 `tests/rebase-continue.tests.ps1`（live NAS 拋棄式 repo）；v2.17.1 為純文件：SKILL.md 新增 Bash 工具呼叫慣例——一律以 `powershell -NoProfile -File "<入口>" -Action ...` 直接呼叫入口，不用變數前綴＋`-Command "& $backend"`、不加 `export MSYS_NO_PATHCONV` 前綴，才會命中既有 `-File` allow rule，不新增任何 allow rule；測試 `tests/self/synology-git-backend-call-convention-v2171.ps1`；v2.17.0 為 publish 的 pull 步驟改成 `git pull --rebase --autostash origin <目前分支>`：peer session 的 unstaged／staged 髒檔不再造成 `cannot pull with rebase: You have unstaged changes`，多值 `branch.<n>.merge` 不再出現 `Cannot rebase onto multiple branches`；push 同樣指定分支名（含 `-SkipRebase`／staged 殘留而跳過 rebase 時，只要分支存在於 origin）；detached HEAD 或分支不在 origin 時退回不帶分支名的 `--autostash` 並印 WARNING；autostash 無法乾淨還原時保留 stash 並印 WARNING、commit 仍會推送；peer 原本已 staged 的變更經 autostash 還原後變成 unstaged（內容與刪除都保留，只是 index 狀態需重新 add）；`-SkipRebase` 不跑 pull 的行為不變；測試 `tests/publish-pull-autostash.tests.ps1`（live NAS 拋棄式 repo）；v2.16.0 新增連線參數預設身分：`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` 省略時由 `identity-defaults.ps1` 的 `Resolve-IdentityDefaults` 從 backend 自己的 `%APPDATA%\synology-git-backend\config.json`（`remoteHost`/`port`/`sshUser`/`sshKey`；環境變數 `SGB_CONFIG_PATH` 可覆寫路徑）補齊，只讀這一份檔、不讀其他資產的 config；顯式參數永遠優先；`-RemoteRoot` 永遠不從 config 補、仍須明示；config 不存在或缺欄位時報錯並點名欄位與預期路徑；測試 `tests/identity-defaults.tests.ps1`（離線）與 `tests/identity-defaults-live.tests.ps1`（live，在 NAS 的 /tmp/sgb-* 拋棄式 repo 內執行、結束即移除，NAS 不可達時 SKIP）；v2.15.0（v2.15.0 新增 opt-in `sync-upload-ahead -TempWorktree`：NAS 主工作樹有無關髒改動時改走一次性 detached worktree 發布；僅在髒檔與上傳/刪除範圍重疊時拒絕；`-SkipRebase` 在此模式無效、NAS 本地分支會落後 origin 直到下次 pull（`read`/`verify-published`/`diff-paths`/`nas-rev-sync` 在此之前看到舊內容）、dirty probe 與建 worktree 之間有 TOCTOU 視窗、與 peer 共用 `.git` 的 ref/worktree 鎖仍可能衝突；稽核寫入 `publish-tempworktree-audit.log` 或 `-AuditLogPath`；wrapper 一律傳 `-Force`；預設行為不變；v2.14.1 為 publish 大量 `-Paths` 分塊；v2.14.0 為 `remove`/`remove-commit` 順手清掉變空的父目錄、`write`/`write-commit` 上傳後驗證遠端檔案大小；v2.12.0 新增 `nas-rev-sync`/`nas-commit-native`/`sync-upload-ahead` 三個動作時 bump；v2.13.0 為 publish 已 staged 刪除／rename 舊路徑修復；v2.13.1 為 Git Bash `-RemoteRoot` 路徑被 MSYS 改寫的自動還原；v2.13.2 為 Git Bash 本機路徑參數 `/c/...` 自動轉 `C:\...`）
skill/synology-git-backend/README.md: - MEMORY `[[reference-asset-storage-path-synology-git-backend-script]]` 是本機安裝路徑的權威來源；原本記載在此的兩筆舊 MEMORY slug 經 2026-10-02 全文搜尋確認已不存在、已從 SKILL.md 的 Related MEMORY slugs 表移除（細節見 SKILL.md 同表下方附註）；呼叫慣例請見本檔下方「呼叫慣例與已知陷阱」一節
skill/synology-git-backend/README.md: - Action 選擇與阻擋處理（SPEC 第 4 節；表格與完整規則在 SKILL.md「Action selection」）：單檔更新用 `write`、單檔上傳＋提交＋發布用 `write-commit`、單路徑刪除並發布用 `remove-commit`、多檔批次發布用 `push-files`、多檔上傳 NAS 成單一 commit 用 `sync-upload-ahead`、提交遠端既有的指定路徑用 `publish -Paths`、驗證第二跳用 `verify-published`、檢查 NAS 工作樹用 `nas-rev-sync`；範圍外 dirty files 預設停止，`-IgnoreNoise` 與 `-Force` 是不同的旗標、都不是一般故障排除手段，失敗時只照結果的 `safe_next_action` 做下一步，不改用 `-Force`、盲目重試、換 action 或加寬 allow rule；呼叫端只在結果 `published: true` 且 `verified: true`、並且 `verify-published`（NAS 工作樹用 `nas-rev-sync`）通過後才可回報任務完成；後端結果的 `status: COMPLETED` 是 action status（該 action 自己的步驟做完），不是呼叫端的 completion claim：`COMPLETED` 且 `published: false` 表示什麼都沒發布（dry-run rehearsal、`merge-ff`、`write` 等），push 後探測未確認上游 tip 則回 `PARTIAL` / `PUBLISHED_UNVERIFIED`；`-Force` 只跳過三個拒絕（`.basehash` 基準檢查、`move` 目的地已存在、`archive-plan` 同日碰撞），不豁免 upload-guard
skill/synology-git-backend/README.md: - Git Bash 呼叫本工具不需要 `export MSYS_NO_PATHCONV=1`／`MSYS2_ARG_CONV_EXCL='*'` 前綴（SKILL.md「呼叫慣例」）：`-RemoteRoot` 被 MSYS 改寫時由 `Resolve-RemoteRoot` 自動還原（v2.13.1+），本機路徑參數 `-LocalFile`/`-MessageFile`/`-SshKey`/`-FileMapFile`/`-AuditLogPath` 若收到 `/c/...` 由 `Resolve-LocalPath` 自動轉成 `C:\...`（v2.13.2+）；只有 `/tmp` 開頭的 `-RemoteRoot` 要寫成 `//tmp/...`
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/SKILL.md: description: PowerShell script asset -- synology-git backend for asset-storage-path. Main entry is `synology-git-backend.ps1`; SKILL.md documents capabilities.
skill/synology-git-backend/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-git-backend.ps1` and its 42 contract actions; this SKILL.md is the entry map, not the runtime.
skill/synology-git-backend/SKILL.md: This script always lives alongside this SKILL.md under `.claude\skills\synology-git-backend\`; resolve it relative to `$env:USERPROFILE` rather than hand-typing an absolute path -- that way it keeps working across machines and accounts, and across future relocations.
skill/synology-git-backend/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for the current session.
skill/synology-git-backend/SKILL.md: 2. If the current task conflicts with `README.md` bullets, stop and clarify with the user before proceeding.
skill/synology-git-backend/SKILL.md: 1. Read `README.md` -- understand the intended outcome for this session.
skill/synology-git-backend/SKILL.md: 3. Self-review against `README.md`'s goal bullets before declaring done.
skill/synology-git-backend/SKILL.md: 5. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
REFERENCED-FILES:
commands/auto-project-run.md
commands/close-check-rumi.md
commands/memory-consolidate.md
project/space-install/README.md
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
CHECK-REFERENCES: exit=0 paths=8 files=22
```
exit=0
- PROJECT-RUN-MARK: end kind=DONE at=2026-12-01T07:07:47+08:00

## Final check log

### Final check round 1

```text
qa-15.1 | yes | evidence: item.md Session Log `green-py3-shim-install-tests` (exit=0); `tests/py3-shim-install.tests.ps1:60-65` asserts version v1.14.0 and `py3-shim-install` in actions; `crit10-deployed-describe` output shows the same | deviation:
qa-15.2 | yes | evidence: `tests/py3-shim-install.tests.ps1:68-83` (install, shim files, `shim_dir`/`python_home`, Git Bash with PYTHONHOME unset prints 42 for `python3` and `python`); `green-py3-shim-install-tests` OK, exit=0 | deviation:
qa-15.3 | yes | evidence: `tests/py3-shim-install.tests.ps1:85-90` (a `.py` file run via `/c/...` path with `MSYS_NO_PATHCONV=1` prints `shim-ok`); `green-py3-shim-install-tests` exit=0 | deviation:
qa-15.4 | yes | evidence: `tests/py3-shim-install.tests.ps1:96-120` (D1 file hashes unchanged on second install, D2 marker block exactly once and `present`, D3 `skipped` with no bashrc file created); `green-py3-shim-install-tests` exit=0 | deviation:
qa-15.5 | yes | evidence: `tests/py3-shim-install.tests.ps1:123-130` (non-zero exit, `ok:false`, `reason` `python-not-found`, no shim file written); `green-py3-shim-install-tests` exit=0 | deviation:
qa-15.6 | yes | evidence: `skill/synology-agent-script/SKILL.md` line 4 `version: v1.14.0`; SKILL.md and README.md both contain `py3-shim-install`, `-ShimDir` and `-AddToBashrc`; `USER-PROMPT.md:45` quotes the user's words; `tests/self/py3-shim-install-docs.ps1` is RED in `red-py3-shim-install-docs` and GREEN in `green-py3-shim-install-docs`; `GREEN py3-shim-install-docs.ps1` in `run-self-tests` | deviation:
qa-15.7 | yes | evidence: Session Log `red-py3-shim-install-tests` exit=1 (action not in ValidateSet) and `red-py3-shim-install-docs` exit=1 (docs lack the action), both recorded before the implementation; `green-py3-shim-install-tests` and `green-py3-shim-install-docs` exit=0 afterwards; each carries a `Recorded command:` line | deviation:
qa-15.8 | no | evidence: item.md Session Log, `## Baseline` (6 reds) and `run-self-tests` (reds are the same 6, `SELF-TESTS: run=22 green=16 red=6`); a search of item.md and `_audit.log` for `git-sync-upload-ahead.tests` finds only the Contract text at item.md:65 | deviation: the self-test part holds, but the Session Log has no recorded run of `git-sync-upload-ahead.tests.ps1` with exit 0, which the criterion names as evidence
qa-15.9 | no | evidence: the diff `fe3a26df..05a1d6cd` run on the product repo gives 8 paths, all under `skill/synology-agent-script/`, and none outside `skill` or `project/synology-agent-script-maintain`; item.md has no `git diff --name-only` entry in the Session Log (the search finds only the Contract text at item.md:66) | deviation: the scope holds, but the criterion requires the `git diff --name-only` output to be recorded in the Session Log and it is not
qa-15.10 | yes | evidence: Session Log `crit10-verify-published` (`OK verify-published: commit 05a1d6cd... is in origin/master`, exit=0); `crit10-deployed-describe` (v1.14.0, actions include `py3-shim-install`, exit=0); `git log` shows commit `05a1d6cd` "sync: upload 10 file(s)..." | deviation:
qa-15.11 | no | evidence: Session Log `crit11-real-bash-login-2` (login bash prints `42`, `command -v` gives `/c/Users/User/.claude/py3-shim/python3`, exit=0); on this machine `~/.claude/py3-shim/{python,python3}` and the marker block in `~/.bashrc` both exist | deviation: the product works, but the output of the deployed wrapper's `py3-shim-install -AddToBashrc` run was never recorded in the Session Log (no such label). The criterion requires both that output and the verification output; only the verification is there.
qa-16 | yes | evidence: item.md lines 70-85 (correspondence table, rows 1-12), line 93 (`check-contract-ready.ps1`: GREEN, 11 criteria, 12 rows), lines 5-46 and 38-46 (the user's sentences) | deviation:
qa-17 | yes | evidence: item.md:108-110 (one branch, `exec-20261201-py3-shim-install`, COMPLETE); `_audit.log:1` (`exec-20261201-py3-shim-install COMPLETE items=8`) | deviation:
qa-18 | no | evidence: `skill/synology-agent-script/USER-PROMPT.md` (last entry, appended by `git diff fe3a26df..05a1d6cd`); asset-set `SKILL.md:289` and `SKILL.md:423` (USER-PROMPT is append-only and the user's original text is appended verbatim); item.md:64 (Contract criterion 6, "附上本次使用者原話") | deviation: The new USER-PROMPT.md entry is not verbatim. It replaces the user's "例如 `synology-agent-script` 的一個 action 或 `~/.claude` 下的 `py3` wrapper" with the product's own action name `py3-shim-install`, and it adds a parenthetical item reference. It sits under the old "## 2026-11-20" heading, although the instruction dates from 2026-11-02 and 2026-11-27. The user's 2026-11-27 answers recorded in item.md:44-46 are not in it. The other asset-set rules I checked hold: the SKILL.md additions are English, the version is bumped to v1.14.0, and the SKILL.md and README.md describe the new action. The checks the item records also hold. `check-references` exits 0 (item.md:489 and 742), and the final `run-self-tests` gives run=22 green=16 red=6 (item.md:518). The six reds are the same six as the Baseline list at item.md:99-104, so they are not failures of this run.
qa-19 | yes | evidence: `git diff --name-status fe3a26df..05a1d6cd` lists 11 paths. Product paths are all under `skill/synology-agent-script/`: SKILL.md, README.md, USER-PROMPT.md, `script/synology-agent-script.ps1`, `tests/py3-shim-install.tests.ps1`, and `tests/self/py3-shim-install-docs.ps1`, `upload-ahead-binary-safe.ps1`, `wrapper-failure-record-docs.ps1`. The rest are the item, its STATE row and the old item file. `git diff --name-only 05a1d6cd..HEAD` shows only the item's `_audit.log` and `item.md`. item.md:66 names exactly these files. | deviation:
qa-20 | yes | evidence: STATE.md:319 sits in the "待辦索引表" (starts at line 284), links to `items/todo-gitbash-python3-shim-pythonhome-20261102/item.md`, and the item is `todo-` prefixed, which matches a pending row; the folder and item.md exist (read at that path); the old file path is DELETED in the diff | deviation:
qa-21 | yes | evidence: the diff of `tests/self/upload-ahead-binary-safe.ps1` and `tests/self/wrapper-failure-record-docs.ps1` only changes the v1.13.0 pins to v1.14.0, and every other assertion is kept. The only additions are the `py3-shim-install` action, its test, and the docs self-test, all required by the Contract (item.md:52-64). No checklist question or extra record mechanism was added. | deviation:
note | the first Git Bash attempt (`crit11-real-bash-login`) failed on quoting (exit=2); the rerun through `crit11.sh` passed. It does not affect the answers. | evidence: item.md Session Log `crit11-real-bash-login`
note | the Session Log has no entry for the first-round Contract check's final check-contract-ready output beyond the item text. It is not a Contract criterion. | evidence: item.md `### Contract check output`
note | The sentence "2026-11-02 session 每次跑 framework／agent-space-rumi 的 Python 腳本…都要先手動組這段：" has no row of its own. It only describes the manual steps. Criteria 2, 3 and 11 cover the behaviour it describes, so nothing is narrowed. | evidence: item.md:9, item.md:56-68
```

Verdict: CONTINUE (round 1, no on qa-15.11,qa-15.8,qa-15.9,qa-18)
Script output (exit 1): CONTINUE: round 1, no on qa-15.11,qa-15.8,qa-15.9,qa-18; redo only the branches owning the no questions, then a new fresh agent reruns the whole final check and its lines are recorded here

### Final check round 2

```text
qa-15.1 | yes | evidence: Session Log labels green-py3-shim-install-tests (exit=0), crit10-deployed-describe (v1.14.0); tests/py3-shim-install.tests.ps1:60-65 | deviation:
qa-15.2 | yes | evidence: tests/py3-shim-install.tests.ps1:68-83 (Git Bash with PYTHONHOME unset prints 42 for python3 and python); label green-py3-shim-install-tests exit=0 | deviation:
qa-15.3 | yes | evidence: tests/py3-shim-install.tests.ps1:85-90 (.py run through /c/... path with MSYS_NO_PATHCONV=1); label green-py3-shim-install-tests exit=0 | deviation:
qa-15.4 | yes | evidence: tests/py3-shim-install.tests.ps1:96-120 (D1 hashes unchanged, D2 marker block exactly once, D3 skipped with no bashrc created); label green-py3-shim-install-tests exit=0 | deviation:
qa-15.5 | yes | evidence: tests/py3-shim-install.tests.ps1:123-130 (non-zero exit, ok:false, reason python-not-found, no shim file written); label green-py3-shim-install-tests exit=0 | deviation:
qa-15.6 | yes | evidence: labels red-py3-shim-install-docs (exit=1) then green-py3-shim-install-docs (exit=0); GREEN py3-shim-install-docs.ps1 in label final3-self-tests-wrapper; USER-PROMPT.md verbatim 2026-12-01 entry | deviation:
qa-15.7 | yes | evidence: labels red-py3-shim-install-tests (exit=1) and red-py3-shim-install-docs (exit=1) recorded before the GREEN labels (exit=0) | deviation:
qa-15.8 | yes | evidence: item.md Baseline (6 reds) vs label final3-self-tests-wrapper (run=22 green=16 red=6, same 6 names); label upload-ahead-tests-offline ends [PASS] git-sync-upload-ahead exit=0 | deviation:
qa-15.9 | yes | evidence: label scope-diff-names (11 paths all under skill/synology-agent-script/ or project/synology-agent-script-maintain/, exit=0); State Tracker row names 05a1d6cd | deviation:
qa-15.10 | yes | evidence: label crit10-verify-published (commit 05a1d6cd is in origin/master); label crit10-deployed-describe (v1.14.0) | deviation:
qa-15.11 | yes | evidence: labels py3-shim-install-real (ok:true, bashrc present, verified:true, exit=0) and crit11-real-bash-login-2 (login bash prints 42 and the shim path, exit=0) | deviation:
qa-16 | yes | evidence: item.md:5-46 user sentences, :70-85 correspondence table rows 1-12, :93 check-contract-ready GREEN, Contract review log Round 2 PASS | deviation:
qa-17 | yes | evidence: _audit.log:1 exec-20261201-py3-shim-install COMPLETE items=8; State Tracker one branch COMPLETE | deviation:
qa-18 | yes | evidence: label final3-self-tests-wrapper run=22 green=16 red=6 (same 6 as Baseline); check-references-4 exit=0; reviewer reran the four changed tests, all exit=0; USER-PROMPT.md entry is verbatim | deviation:
qa-19 | yes | evidence: git diff --name-status fe3a26df..HEAD: 8 product paths all under skill/synology-agent-script/, matching Contract criterion 9 | deviation:
qa-20 | yes | evidence: project/synology-agent-script-maintain/STATE.md:319 pending row links items/todo-gitbash-python3-shim-pythonhome-20261102/item.md | deviation:
qa-21 | yes | evidence: git diff fe3a26df..HEAD of the two tests/self files only moves the version pins to v1.14.0; additions are named by Contract criteria 1-6; no gate question or rule added | deviation:
note | Two Session Log records share the label check-references-2; not tied to any requirement, no item needed | evidence: item.md:523, :912
note | Reviewers observed D3 does not assert the existing bashrc is untouched, crit11 script is not stored in the item, and the 現象 line has no correspondence-table row; none narrows a criterion, so no item is filed | evidence: item.md correspondence table
```

Verdict: PASS (round 2, all 17 questions yes)
Script output (exit 0): PASS: round 2, all 17 questions yes; go on to the closeout (project-run SKILL section 9)
