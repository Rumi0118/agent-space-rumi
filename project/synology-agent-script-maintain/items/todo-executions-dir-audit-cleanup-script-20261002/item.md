# 新增待辦（2026-10-02）

## 現象

`C:\Users\User\.claude\executions\` 累積了大量歷史 `execute-item` 執行產物（透過 Glob `**/*` 粗估共 1292 個檔案），包含各次 `exec-YYYYMMDD-<slug>` 的 coverage artifacts（`.ps1` 驗證腳本、`.bullet.txt` coverage 擷取檔）、`compliance-manifest.md`、以及頂層 `ei-meta-process.log`／`ei-meta-coverage.log` 等。這是跨 session、長期累積的目錄，不是單一 session 造成。

## 為什麼不能直接處理

無法僅憑檔案存在與否判斷哪些已經可以安全刪除——`[[execute-item]]` 的 completion 流程在每次執行完成（COMPLETE）時只會刪除該次的 Execution Context 檔案本身並在 `_audit.log` append 一行稽核紀錄，不會自動清理對應的 artifacts 目錄。要安全判斷「哪些 artifacts 目錄已經完成且可清理」，必須把 `_audit.log` 裡的 COMPLETE 紀錄（含 `execution_id`）逐一比對實際 artifacts 目錄是否仍被其他地方引用或仍在使用中，這類交叉比對需要一個專用腳本做系統性比對。

## 建議下一步

寫一個稽核腳本（建議放進 `synology-agent-script` 或等效工具的腳本集合），邏輯為：讀取 `~/.claude/executions/_audit.log` 所有 COMPLETE 紀錄，取出每筆的 `execution_id`，比對 `~/.claude/executions/` 底下對應的 artifacts 目錄（例如 `cov-artifacts/<execution_id>/`、`artifacts/<execution_id>/`）是否仍存在；若存在即視為可清理候選；清理用 `synology-agent-script` 的 `archive-move` action（壓縮→搬到 NAS 網路分享→雜湊核對→核對通過才清空本機）。

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-executions-dir-audit-cleanup-script-20261002.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-executions-dir-audit-cleanup-script | `delegate/ts-cls-sasm-executions-dir-audit-cleanup-script/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-executions-dir-audit-cleanup-script executor=mac-mini reason=same failure: [C2][C5] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp-sasm-executions-dir-audit-cleanup-script-2026 | `delegate/sp-sasm-executions-dir-audit-cleanup-script-2026/out/split.tsv` | BLOCKED（PRL BLOCKED task=sp-sasm-executions-dir-audit-cleanup-script-2026 executor=mac-mini reason=same failure: [C4] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp2-sasm-executions-dir-audit-cleanup-script-2026 | `delegate/sp2-sasm-executions-dir-audit-cleanup-script-2026/out/split.tsv` | 已回收 |

2026-10-27 第 14 輪：ts-cls-sasm-executions-dir-audit-cleanup-script BLOCKED，依 Stuck 把失敗原因寫進 task.md，改用 Split 格式以新 id 重上佇列。
| sp3-sasm-executions-dir-audit-cleanup-script-2026 | `delegate/sp3-sasm-executions-dir-audit-cleanup-script-2026/out/split.tsv` | BLOCKED（PRL BLOCKED task=sp3-sasm-executions-dir-audit-cleanup-script-2026 executor=mac-mini reason=same failure: [C4] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| todo-executions-dir-audit-cleanup-script-20261002-split | `delegate/todo-executions-dir-audit-cleanup-script-20261002-split/out/` | BLOCKED（操作端重驗失敗：table call failed: values {"success":false,"error":{"code":"TYPEERROR","message":"The socket connection was closed unexpectedly. For more information, pass `verbose: true` in the second argument to fetch()"}}） |
| todo-executions-dir-audit-cleanup-script-20261002-split-c1 | `delegate/todo-executions-dir-audit-cleanup-script-20261002-split-c1/out/` | 已取消（撤下，/project-run 自己做） |
| todo-executions-dir-audit-cleanup-script-20261002-split-c2 | `delegate/todo-executions-dir-audit-cleanup-script-20261002-split-c2/out/` | 已取消（撤下，/project-run 自己做） |
| todo-executions-dir-audit-cleanup-script-20261002-split-c3 | `delegate/todo-executions-dir-audit-cleanup-script-20261002-split-c3/out/` | 已取消（撤下，/project-run 自己做） |
| todo-executions-dir-audit-cleanup-script-20261002-split-c4 | `delegate/todo-executions-dir-audit-cleanup-script-20261002-split-c4/out/` | 已取消（撤下，/project-run 自己做） |
| todo-executions-dir-audit-cleanup-script-20261002-split-c6 | `delegate/todo-executions-dir-audit-cleanup-script-20261002-split-c6/out/` | 已取消（撤下，/project-run 自己做） |
| todo-executions-dir-audit-cleanup-script-20261002-split-c7 | `delegate/todo-executions-dir-audit-cleanup-script-20261002-split-c7/out/` | 已取消（撤下，/project-run 自己做） |

## 執行指示

（2026-11-27，/auto-project-run review-5）

# 第 1 段：提供稽核腳本，依 `_audit.log` 的 COMPLETE 紀錄列出可清理的 executions 產物

- 目標：提供稽核腳本，依 `_audit.log` 的 COMPLETE 紀錄列出可清理的 executions 產物。
- 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。
- 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa。
- 做法：動手前先依 `[[simply-check]]`「Fixing a no」刪掉 item 裡沒有出處的限制，再依剩下的內容做。 腳本放 synology-agent-script，只列出與搬移後壓縮，不直接刪。
- 已裁決：（無）

## Contract

目標：synology-agent-script 新增 action `executions-audit`，依 `~/.claude/executions/_audit.log` 的 COMPLETE 紀錄列出可清理的 executions 產物；加 `-Archive` 時，只用既有 `archive-move` 的流程（壓縮→搬到 NAS 網路分享→雜湊核對→核對通過才清空本機）搬走，腳本自己不直接刪。

做法選擇：腳本放 synology-agent-script（使用者 2026-11-27 裁示「腳本放 synology-agent-script，只列出與搬移後壓縮，不直接刪」）。「可清理產物」＝名稱等於某筆 COMPLETE 紀錄的 `execution_id`（`_audit.log` 第 2 欄，第 3 欄為 `COMPLETE`），而且位在 `-ExecutionsDir`（預設 `$env:USERPROFILE\.claude\executions`）底下第一層或第二層的目錄（例如 `exec-<id>/`、`cov-artifacts/<id>/`、`artifacts/<id>/`）。預設只列出（唯讀）；`-Archive` 才搬，每個候選呼叫既有 `Do-ArchiveMove`，目的地為 `-DestShare`（預設用設定的 `archiveShareRoot`）下以「候選所在上一層的目錄名」命名的子資料夾（根層用 executions 目錄自己的名稱），這樣根層與 `cov-artifacts/` 下同名的候選不會互相覆蓋；目的地已有同名 zip 時略過該候選並印 `SKIP-EXISTS`，不覆蓋。以上依 item 的「現象」與「建議下一步」描述（`cov-artifacts/<execution_id>/`、`artifacts/<execution_id>/`）。

產出：`skill/synology-agent-script/script/synology-agent-script.ps1` 新增 action、`tests/self/executions-audit.ps1`（新）、同 skill 的 SKILL.md 與 README、描述清單 `describe`、版本升為 v1.10.0（SKILL.md、腳本檔頭、describe 三處一致）與被版本釘住的既有自測更新。

驗收標準：

1. `-Action describe` 的 `actions` 含 `executions-audit`、`version` 為 v1.10.0，腳本 switch 有對應分派項；`tests/self/readme-describe-manifest-actions.ps1` 與 `tests/self/executions-audit.ps1` 的 describe 案例 GREEN（exit 0）。
2. 列出：在暫存夾具（`_audit.log` 有 2 筆 COMPLETE（id A、B）、1 筆非 COMPLETE（id C）、1 行格式錯誤；目錄有根層 A、`cov-artifacts/A`、`artifacts/B`、根層 C、根層 `other`、以及一個名稱為 B 的檔案）跑 `executions-audit`：輸出恰好 3 行 `CANDIDATE <路徑>`（根層 A、cov-artifacts/A、artifacts/B），沒有 C、`other`、檔案 B；末行 `EXECUTIONS-AUDIT complete=2 candidates=3`；exit 0；跑完所有夾具路徑都還在。`tests/self/executions-audit.ps1` 此案例 GREEN。
3. 失敗要明說：`-ExecutionsDir` 不存在、或其下沒有 `_audit.log` 時 exit 非 0，錯誤訊息含該路徑，也不列出任何 `CANDIDATE`；測試 2 個案例 GREEN。
4. 搬移：加 `-Archive -DestShare <暫存夾具>` 時，3 個候選各自在 `<DestShare>\<上一層目錄名>\<leaf>.zip` 出現（根層 A 與 cov-artifacts/A 是兩個不同的 zip），原目錄不見，C、`other`、檔案 B 仍在；輸出末行含 `archived=3`、exit 0；測試 GREEN。
5. 不覆蓋：目的地已有同名 zip 時，該候選的原目錄仍在、zip 內容位元不變、輸出 `SKIP-EXISTS <路徑>`，其他候選照常搬移，輸出含 `skipped=1`；測試 GREEN。
6. 腳本自己不直接刪：測試用腳本原始碼檢查，以 `# executions-audit begin` 與 `# executions-audit end` 註解為界的區塊內不含 `Remove-Item`、`Remove-Variable`、`rmdir`、`Delete(` 任一字樣（移除只經 `Do-ArchiveMove`）；測試 GREEN。
7. 文件：SKILL.md 有 `executions-audit` 小節（參數、預設只列出、`-Archive` 經 `archive-move`、候選的定義、`SKIP-EXISTS`），README 有對應一條 bullet，SKILL.md 前置 `version: v1.10.0`；`tests/self/executions-audit.ps1` 文件案例 GREEN。
8. 被版本釘住的既有自測（`wrapper-failure-record-docs.ps1`、`upload-ahead-binary-safe.ps1`）改成接受 v1.10.0 後，該 skill 的 `tests/self` 在改動前後各跑一次（`record-command.ps1` 標籤 `baseline-sas-self-tests`、`after-sas-self-tests`），兩者 RED 項目清單相同（改動不新增 RED），`executions-audit.ps1` 在 after 那次 GREEN。
9. 本次新增或修改的 `script/`、`tests/` `.ps1` 檔全為純 ASCII（逐檔 `grep -P '[\x80-\xff]'` 無輸出，輸出記標籤 `ascii-check`）；`tests/self/ps1-ascii-and-portability.ps1` GREEN。
10. 發布與實跑：改動由 synology-agent-script wrapper 發布（輸出記標籤 `publish-out`，須有 `verified:true`）；本機部署副本 `~/.claude/skills/synology-agent-script/SKILL.md` 版本為 v1.10.0（`grep -n "^version:"` 輸出記標籤 `deploy-version`）；對真實 `~/.claude/executions` 實跑一次（只列出，不加 `-Archive`），輸出記標籤 `live-audit`，exit 0 且末行為 `EXECUTIONS-AUDIT complete=<n> candidates=<m>`。
11. 範圍外：對真實 `~/.claude/executions` 實際搬移（需使用者另行呼叫 `-Archive`）；新增 `local-file-delete` 動作；synology-git-backend（本次不改，故不需同步 SPEC 與 /sgb-spec-gate）；`execute-item` 的 COMPLETE 流程不改。

使用者原話對應表：

| # | 原句（逐字） | 對應 |
|---|---|---|
| 1 | 目標：提供稽核腳本，依 `_audit.log` 的 COMPLETE 紀錄列出可清理的 executions 產物。 | 標準 1-5 |
| 2 | 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。 | 標準 7、11（讀 sas README／SKILL 後依其慣例改；不碰 synology-git-backend） |
| 3 | 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa。 | 標準 7-10（asset-set 版本與純 ASCII；wrapper 發布）；synology-git-backend 條件未觸發，見標準 11 |
| 4 | 做法：動手前先依 `[[simply-check]]`「Fixing a no」刪掉 item 裡沒有出處的限制，再依剩下的內容做。 | State Tracker 末行記載已刪的限制；標準 2-5 依刪除後的內容 |
| 5 | 腳本放 synology-agent-script，只列出與搬移後壓縮，不直接刪。 | 標準 4、5、6（`-Archive` 經 archive-move；腳本不含直接刪除） |
| 6 | 已裁決：（無） | 範圍外（原話寫「無」，沒有裁決內容可對應標準） |

## State Tracker

- 本地佇列：已回收 1、待回收 0、BLOCKED 4、取消 6（撤下）；下一步：/project-run 自己寫 Contract 並做
- 2026-11-29 已刪沒有出處的限制：為什麼不能直接處理與建議下一步裡的 close-check-rumi 規則 3 引用、「不應憑單次 session…」、「不在本次 session 內實作」、State Tracker 的「回收前不要自行製作」。

## Session Log

- 2026-10-27 collect ts-cls-sasm-executions-dir-audit-cleanup-script BLOCKED secs=158 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 collect sp-sasm-executions-dir-audit-cleanup-script-2026 BLOCKED secs=150 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 /auto-project-run 第 15 輪：sp-sasm-executions-dir-audit-cleanup-script-2026 BLOCKED（[C4] 連兩輪 piece 非逐字或超出 6–120 字），加失敗原因與 input/lines.txt 後以 sp2-sasm-executions-dir-audit-cleanup-script-2026 重上佇列
- 2026-10-28 collect sp2-sasm-executions-dir-audit-cleanup-script-2026 已回收 secs=72 model=opencode/big-pickle J=417
- 2026-10-28 /auto-project-run 步驟 4：review sp2-sasm-executions-dir-audit-cleanup-script-2026：3 列全退回（標題行標成本地）→ 改任務後重上 sp3-sasm-executions-dir-audit-cleanup-script-2026
- 2026-11-27 collect sp3-sasm-executions-dir-audit-cleanup-script-2026 BLOCKED secs=216 model=ollama/qwen3.5-9b-16k J=
- 2026-11-29 collect todo-executions-dir-audit-cleanup-script-20261002-split BLOCKED 操作端重驗失敗
- PROJECT-RUN-MARK: start at=2026-11-29T03:39:50+08:00

Label: baseline-sas-self-tests
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-framework/skills/execute-item/script/run-self-tests.ps1 -AssetPath C:/Users/User/.claude/agent-space-rumi/skill/synology-agent-script
```text
GREEN archive-move-cwd-guard.ps1
GREEN archive-move-dest-config.ps1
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
SELF-TESTS: run=18 green=12 red=6
SELF-TESTS-EXIT: 1
```
exit=1

Label: after-sas-self-tests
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

Label: ascii-check
Recorded command: powershell -NoProfile -File C:/tmp/apr/ascii.ps1
```text
script/synology-agent-script.ps1 non-ascii-bytes=0
tests/self/executions-audit.ps1 non-ascii-bytes=0
tests/self/wrapper-failure-record-docs.ps1 non-ascii-bytes=0
tests/self/upload-ahead-binary-safe.ps1 non-ascii-bytes=0
```
exit=0




## 簡化檢查（2026-10-27，/auto-project-run 第 14 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/todo-executions-dir-audit-cleanup-script-20261002.md | simply-1 | no | evidence: items/todo-executions-dir-audit-cleanup-script-20261002.md:13 | deviation: The deletion limit cites close-check-rumi rule 3, which is not a named source, and the old "不在本次 session 內實作" limit can be deleted under the 2026-10-27 ruling.
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

## 2026-10-28 /auto-project-run 簡化檢查（simply-check）

simply-1 | no | evidence: items/todo-executions-dir-audit-cleanup-script-20261002.md:9, :13 | deviation: The deletion limit cites close-check-rumi rule 3, which is not a named source. The "不應憑單次 session…" and "不在本次 session 內實作" limits have no SPEC or user-ruling source.

## Contract review log

Dispatch issued for round 1.

### Contract review round 1

```text
contract-review-1 | yes | evidence: item ## Contract correspondence table rows 1-6 cover every sentence of ## 執行指示; criteria 1-10 and out-of-scope items in criterion 11 | deviation:
contract-review-2 | yes | evidence: item ## Contract criteria 1-7 and 9 are GREEN or exit 0 of named tests; criteria 8 and 10 are pinned to record-command labels baseline-sas-self-tests, after-sas-self-tests, publish-out, deploy-version, live-audit in Session Log | deviation:
contract-review-3 | yes | evidence: item ## Contract criteria 8 and 10 name which label to read and what counts as yes | deviation:
```

Verdict: PASS (round 1, all three questions yes)
Script output (exit 0): PASS: round 1, all three questions yes; the Contract is fixed for the run
Contract hash at PASS: be25a4a278e486a4
