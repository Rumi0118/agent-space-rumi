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

- 現況：b1 與 7 個 state audit 皆 COMPLETE（_audit.log 已有機器紀錄）；已 commit 並 publish（verified:true, sha b8cceda4）；ascii-check／publish-out／deploy-version／live-audit／check-references 已記錄。下一步：check-gate-ready → /gate-qa → 結案。

| 分支 | 內容 | 狀態 |
| --- | --- | --- |
| exec-20261129-executions-dir-audit-cleanup | b1：executions-audit 動作、版本 v1.10.0、文件與自測（含 7 個 state audit） | COMPLETE |

已刪的限制（simply-check「Fixing a no」，第 4 句）：逐條核對 item 現象／建議下一步／執行指示的限制，沒有找到無出處的限制，故已刪 = 無；保留的限制「只列出與搬移後壓縮、不直接刪」出自使用者 2026-11-27 原句（已逐字 append 到 skill 的 USER-PROMPT.md）。

baseline 結果（改動前，record-command 標籤 baseline-sas-self-tests）：SELF-TESTS: run=18 green=12 red=6；改動後 after-sas-self-tests：run=19 green=13 red=6，RED 清單相同。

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

Label: publish-out
Recorded command: powershell -NoProfile -File C:/tmp/apr/pubout.ps1
```text
{"verified":true,"published_sha":"b8cceda4db8a91b755fb0f792642ae7825a7a617","upstream_tip":"b8cceda4db8a91b755fb0f792642ae7825a7a617","note":"git-sync-upload-ahead output tail"}
b8cceda4db8a91b755fb0f792642ae7825a7a617
#requires -Version 5.1
# executions-audit action (README bullet on executions-audit): lists, from the COMPLETE records of
```
exit=0

Label: deploy-version
Recorded command: grep -n ^version: C:/Users/User/.claude/skills/synology-agent-script/SKILL.md
```text
4:version: v1.10.0
```
exit=0

Label: live-audit
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/skills/synology-agent-script/script/synology-agent-script.ps1 -Action executions-audit -ExecutionsDir C:/Users/User/.claude/executions
```text
CANDIDATE C:\Users\User\.claude\executions\artifacts\exec-20260901-sgb-push-files-mechlayer
CANDIDATE C:\Users\User\.claude\executions\artifacts\exec-20260906-agw-o1-skills-drift-audit
CANDIDATE C:\Users\User\.claude\executions\artifacts\exec-20260906-agw-o2-knowledge-audit
CANDIDATE C:\Users\User\.claude\executions\artifacts\exec-20260906-agw-o4-delete-knowledge
CANDIDATE C:\Users\User\.claude\executions\artifacts\exec-20260906-agw-o5-skillmd-audit
CANDIDATE C:\Users\User\.claude\executions\artifacts\exec-20260906-agw-o6-skillmd-fix
CANDIDATE C:\Users\User\.claude\executions\artifacts\exec-20260906-agw-o7-runcheck-audit
CANDIDATE C:\Users\User\.claude\executions\artifacts\exec-20260915-contract-md-j4-rewrite
CANDIDATE C:\Users\User\.claude\executions\artifacts\exec-20260915-project-run-command-steps
CANDIDATE C:\Users\User\.claude\executions\artifacts\exec-20260916-one-shot-todo-closeout
CANDIDATE C:\Users\User\.claude\executions\artifacts\exec-20260916-phase5-revision-round1
CANDIDATE C:\Users\User\.claude\executions\artifacts\exec-20260916-project-run-skill-rebuild
CANDIDATE C:\Users\User\.claude\executions\artifacts\exec-20260916-project-running-maintain-closeout
CANDIDATE C:\Users\User\.claude\executions\artifacts\exec-20260916-todo-cleanup-old-file
CANDIDATE C:\Users\User\.claude\executions\checks\exec-20260929-land-contract-check-asset
CANDIDATE C:\Users\User\.claude\executions\checks\exec-20260930-close-tier-s-todos
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20260831-create-hw-reset-knowledge-asset
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20260831-repoint-project-to-asset
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20260901-archive-execute-check
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20260901-archive-execute-core
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20260901-sgb-push-files-mechlayer
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20260901-sgt-b2-verify
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20260901-sgt-b2-verify-v2
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20260902-syno-agent-cli-readme-rewrite
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20260902-syno-agent-cli-readme-rewrite-v2
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20260902-syno-agent-cli-side-effect-audit
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20260902-syno-agent-cli-side-effect-audit-v2
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20260904-permission-lifecycle-routing
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20260904-pla-project-scaffold
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20260904-todo-migration
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20260906-agw-o2-knowledge-audit
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20260906-agw-o4-delete-knowledge
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20260906-agw-o5-skillmd-audit
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20260906-agw-o6-skillmd-fix
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20260906-agw-o7-runcheck-audit
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20260913-o1-skill-save-audit
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20260913-skill-save-create
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20260914-project-run-user-prompt-fidelity
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20260915-contract-md-j4-rewrite
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20260915-project-run-command-steps
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20260916-block-synology-git-closure
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20260916-c1-contract-commit
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20260916-c3-evidence-commit
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20260916-hook-check-auto-remediate
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20260916-o1-audit-reverify
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20260916-o2-state-md-fix
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20260916-plan-archive-background-git-pull-v8
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20260916-project-run-skill-rebuild
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20260917-close-session-check-knowledge-retirement
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20260919-sgb-readme-mojibake-caveat
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20260921-permission-lifecycle-regex-fix
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20260929-land-contract-check-asset
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20260930-asset-set-archive-convention
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20260930-close-tier-s-todos
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20260930-project-run-context-persistence
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261001-project-run-check-references-script
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261001-project-run-check-state-items-consistency-script
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261001-project-run-item-folder-on-execute
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261002-contract-check-scope-statement
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261002-heavy-path-contract-check-link
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261002-known-gap-fix
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261002-light-path-native-qa
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261002-tier-split
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261003-target-md-optional-variant
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261004-branch2-close-archive-convention
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261005-worker-pull-deploy-autorepair
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261006-b1-closeout-verification
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261006-b1-mechanical-plan-qa-gate
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261006-b2-plan-review-subagent-callsite
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261006-b3-post-execution-review-callsite
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261007-covfix-skill
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261007-csic-backtick
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261007-pers-persistence
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261007-pw-checkpoint-wording
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261007-qa-guardrails
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261007-rdme-readme
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261008-asset-set-archive-close-b1
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261008-asset-set-archive-close-b2
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261008-asset-set-archive-close-b3
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261008-guiding-doc-a-target-md
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261008-guiding-doc-b-systematize
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261010-gate-keep-simple
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261010-integrate-publish
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261010-pr-rule-dispute
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261010-prm-records
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261011-gate-keep-simple
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261011-gate-keep-simple-r2
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261011-gate-keep-simple-r3
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261011-gate-keep-simple-r4
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261011-integrate-publish
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261011-integrate-publish-r2
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261011-integrate-publish-r3
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261011-pr-rule-dispute
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261011-pr-rule-dispute-r2
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261011-pr-rule-dispute-r3
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261011-pr-rule-dispute-r4
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261011-prm-records
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261011-prm-records-r2
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261011-prm-records-r3
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261011-prm-records-r4
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261018-cov6-manifest-check
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261018-slides-b1
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261018-slides-b2
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261019-q19-b1
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261019-qa18-b1
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261019-selftest-b1
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261019-selftest-b2
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261019-selftest-b3
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261021-fulltext-b1
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261021-rangeto-a1
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261021-read-ref
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261021-upstream-b1
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261021-upstream-b2
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261021-upstream-b3
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261021-upstream-b4
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261022-contract-review-b1
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261022-contract-review-b2
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261022-contract-review-b3
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261022-verify-contract-review-v1
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261024-runner-b1
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261024-runner-b1r
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261024-runner-b2
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261024-runner-b2r
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261025-edtests-b1
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261025-edtests-b1r2
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261025-edtests-b1r3
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261025-tests-self-b1
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261025-tests-self-b2
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261025-tests-self-b3
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261027-gate-mirror-b1
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261027-gate-q3-b1
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261027-run-evidence-tools-b1
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261028-archive-b1
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261028-archive-b2
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261028-find-python-b1
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261028-prm-state-b1
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261028-stop-hook-b1
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261029-mcc-redo-a
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261029-mcc-redo-b
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261029-mcc-redo-c
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261029-mcc-redo-d
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261101-prm-state-new-item-b1
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261103-gd-b1
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261103-gd-b2
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261103-gd-b3
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261103-gd-b4
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261103-gd-b5
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261103-gd-b6
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261103-gd-b7
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261103-gd-b8
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261104-prm-mech-b1
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261104-prm-mech-b2
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261105-prm-ascii-b1
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261105-prm-audit-b1
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261105-prm-audit-b2
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261105-prm-baseline-clause-b1
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261105-prm-contract5-b1
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261105-prm-delmem-b1
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261105-prm-mech-b3
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261106-prm-fixorphan-c
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261106-prm-fourcaps-a
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261109-prm-readme-l12-a
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261109-prm-sec6-a
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261111-gm-rounds-1-12-a
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261111-inv4-fewer-paths-a
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261111-prestart-a
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261111-prm-slide11-a
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261111-review4-split-all-a
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261112-audit-eol
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261112-authority-role
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261112-check-lib
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261112-context-helper
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261112-cov-scope-state
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261112-cov-uniqueness
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261112-persist-rule
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261112-pretooluse-guard
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261113-cbd-batch-c
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261113-cbd-batch-d3
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261113-cra-order-a
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261113-ctx-archive-not-delete
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261113-driver-names
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261113-referenced-asset-gate
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261113-strict-utf8
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261113-targets-audit-done-gap
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261113-verify-script-call
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261116-retroactive-red-first
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261116-runner-network-invocation
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261116-runner-qa21-rework
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261116-stray-jsonl-b1
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261116-stray-jsonl-b2
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261116-synocam-b1
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261117-archive-samehdr-a
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261117-blocked-reason-a
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261117-gate-ready-rename-b
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261117-nonconv-record-gap-a
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261117-prm-userprompt-v3177-a
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261118-asset-set-deviations-b1
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261118-bullet41-relaxed
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261118-check-references-deleted-paths
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261118-slides-cmd-table-b1
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261118-slides-pyramid-b1
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261118-slides-pyramid-restyle
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261118-state-row-move-b1
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261119-dib-retrieved-limits-removed
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261119-readme-stale
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261119-sync1cb-12files
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261120-01intro-deploy-recheck
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261120-clone-guard-hook
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261120-commands-stale-ref
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261120-deploy-drift-cleanup
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261120-selftest-restore
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261120-stash-project-running-state
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261123-deadlock-b2-command-sync
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261123-deadlock-rule-publish
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261123-orphan-scan-a
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261123-orphan-scan-b
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261125-upstream-status-a
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261125-upstream-status-b
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261126-append-only-ruling
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261127-apr-asset-docs
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261127-apr-command-wording
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261127-apr-direction-1-item
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261127-apr-next-line
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261127-self-test-own-console
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261128-sgb-stale-copy-pointer
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261129-archive-item-date-summary-file
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261129-delete-action-authorization
CANDIDATE C:\Users\User\.claude\executions\cov-artifacts\exec-20261129-executions-dir-audit-cleanup
CANDIDATE C:\Users\User\.claude\executions\exec-20261101-prm-gqorig-b1
CANDIDATE C:\Users\User\.claude\executions\exec-20261101-prm-slides-b1
CANDIDATE C:\Users\User\.claude\executions\exec-20261101-prm-state-new-item-b1
CANDIDATE C:\Users\User\.claude\executions\exec-20261101-prm-xcheck-b1
CANDIDATE C:\Users\User\.claude\executions\exec-20261109-prm-unsrc2-a
CANDIDATE C:\Users\User\.claude\executions\verify-artifacts\exec-20261002-known-gap-fix
CANDIDATE C:\Users\User\.claude\executions\verify-artifacts\exec-20261002-tier-split
EXECUTIONS-AUDIT complete=341 candidates=235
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
skill/synology-git-backend/README.md: - `synology-git-backend.ps1` 提供 41 個契約動作（status / read / write / list / remove / move / publish / describe / rev-parse / diff-paths / find / grep / log / archive-plan / revert-and-sync / push-files / verify-published / delete-branch / write-commit / remove-commit / nas-rev-sync / nas-commit-native / sync-upload-ahead / rebase-continue / merge-ff / fetch-upstream-ref / realign-main-tree / reclaim-uploads / branch-heads / push-branch / snapshot-backup / archive-branch / bundle-branch / retire-branch / queue-hold / queue-release / sync-local-clone / record-note / stash-list / stash-show / stash-drop），寫入類動作全部帶 baseline-guard（`remove`/`remove-commit`/`nas-commit-native` 除外——刪除操作、以及直接 commit 既有 dirty 內容的操作，沒有單一「新內容」blob 可比對雜湊，語意由 SKILL.md 定義）
skill/synology-git-backend/README.md: - Header 版本、`describe` 輸出的 `version`、SKILL.md frontmatter `version` 三處必須一致；三者目前已一併收斂到 v2.36.0（v2.36.0：`record-note` 新增 `-Result FAIL:<CODE>`，失敗寫成 `FAIL:<CODE>` 列、不給時仍是 NOTE，其他值一律 ARGUMENT_INVALID 不寫列，表不可用時進 backlog 結果不變；）v2.35.0（v2.35.0：新增唯讀 `stash-list`／`stash-show` 與受保護的 `stash-drop`；`stash-show` 逐檔比對 stash（含 `stash^3` 未追蹤檔）與 NAS 工作樹、上游 tip，新內容相同或刪除型已不存在就算已存在，輸出每檔 `present` 與整份 `all_present`；`stash-drop -Ref <完整 sha>` 重新比對，只有 `all_present` 為 true 才丟，其餘 BLOCKED 不動 stash；）v2.34.0（v2.34.0：新增 `sync-local-clone`（realign → 驗證發布 sha 在 origin/master → 建 backup branch → 才 reset 本機 clone，任一步失敗不動 clone 並寫「git 排隊」表）與 `record-note`（`-Summary`／`-Detail` 寫一列 NOTE，密碼類字串先遮掉），測試 `tests/sync-local-clone-record-note.tests.ps1`；v2.33.0：git 排隊分頁加 I..M 欄，見下方 v2.33.0 條；v2.32.0：新增 git 排隊試算表（`git-queue-sheet.ps1`，見下一條）與 `queue-hold`／`queue-release` 兩個動作，測試 `tests/git-queue-sheet.tests.ps1`、`tests/self/git-queue-sheet-v2320.ps1`；v2.31.0：新增 `bundle-branch`（把 NAS 分支存成可還原驗證過的 git bundle 到 `/home/jenkins/git-bundles/<repo>/`）與 `retire-branch`（不 force、tip 必須吻合，在上游與 NAS 一起刪分支）；測試 `tests/bundle-retire.tests.ps1`；v2.30.0：新增 `snapshot-backup`（把 NAS 工作樹未 commit 的內容以暫存 index 備份成 `backup/pre-sync-<ts>` 分支並推上游驗證，`-Align` 另存 tar 後把工作樹清乾淨）與 `archive-branch`（不會 merge 的分支在 NAS 與上游改名為 `archive/<b>`，驗證後才刪舊名，內容不丟）；git-fix 不再需要原生 ssh；測試 `tests/snapshot-archive.tests.ps1`；v2.29.0：新增唯讀 `branch-heads`（列出 NAS 工作樹與上游的 `refs/heads`）與 `push-branch`（不 force，把指定分支在 NAS 與上游補成同一個 SHA，分歧、缺漏、被 secret scanner 擋都失敗且不動兩邊）；測試 `tests/branch-sync.tests.ps1`；v2.28.0：新增 `reclaim-uploads`——`push-files` 留在 NAS 主樹的自己的殘留，僅在工作副本與呼叫端本機檔逐位元相同時才還原／移除，任何一條無法證明是自己的就整批 BLOCKED 不動；測試 `tests/self/reclaim-uploads-behavior.ps1`、`tests/reclaim-uploads.tests.ps1`；v2.27.0：新增 `realign-main-tree`——分歧的 NAS 主工作樹，逐 commit 逐檔證明本地獨有 commit 的內容上游已有同一份 blob 才對齊到上游 tip，否則停下並列出差異，測試 `tests/self/realign-main-tree-behavior.ps1`、`tests/realign-main-tree.tests.ps1`；v2.26.0：帶 `-BaseCommit` 時上傳守門只看上游、不再看 `.basehash` sidecar，缺 sidecar、sidecar 過時或殘留舊 sidecar 都不再被拒，新測試 `tests/sidecar-free-upload.tests.ps1`；前一版 v2.25.0 讓 `fetch-upstream-ref` 與 `merge-ff` 取得真正的上游 tip：NAS 主工作樹落後時報 `MAIN TREE LAGS UPSTREAM`，`merge-ff` 以 HEAD 實測核對；前一版 v2.24.1 為 SPEC gate 最終修正：所有重試路徑先查狀態再動作（revert-and-sync、rebase-continue、merge-ff、delete-branch 無事可做回 ALREADY_SYNCED，detached push 與 temp-worktree 建立重試先探測），push 後探測未確認上游 tip 的發布回 PARTIAL / PUBLISHED_UNVERIFIED 而非 COMPLETED，SKILL.md 的 `-Force` 與 COMPLETED 敘述更正，新增 permission hook 呼叫形式測試；v2.24.0 為文件與死碼清理：移除只作用於舊 claude-skills repo 的 taxonomy rule engine 與 auto-skill-sync 死碼、companion 腳本退役移入 `archive/`、SKILL.md 新增 action 選擇表，各 action 行為不變；publish 的 pull 步驟自 AC5 起不再使用 `--autostash`（下列 v2.17.0／v2.18.1 為當時的歷史描述）；v2.23.0 在 `sync-upload-ahead` 發布成功後，對 FileMap 的 `local` 若是本機 clone 內該已發布路徑的工作副本且 blob 與發布 commit 相同就還原（印 `RESTORED:`），blob 不同只印 `LEFT:` 不動，發布流程不再在 clone 留下已發布檔的未提交副本，測試 `tests/self/publish-restore-local-copy.ps1`；v2.22.1 修正 `fetch-upstream-ref` 在沒有 config.json、不帶身分參數時仍先讀身分設定而失敗：local-only 判斷移到讀 config 之前，其他 action 行為不變，測試 `tests/self/fetch-upstream-ref-no-identity-config.ps1`；v2.22.0 新增 Upload guard（見下一條）；v2.21.0 新增 Upstream baseline rule（見下一條）；v2.20.0 新增 `read -Ref`：`-Action read -Ref <ref>` 讀取該 ref 已 commit 的內容並登記同一基準的 baseline，詳見下一條；v2.19.0 新增 `merge-ff`：NAS 主工作樹乾淨時，用 `git merge --ff-only` 把 NAS 側分支（裸名稱）或剛 fetch 的上游（`origin/<目前分支>`）快轉進目前分支，不 push；髒樹、detached HEAD、分支不存在、非 HEAD 後代一律拒絕；`delete-branch` 遇到上游沒有的 NAS 專屬分支時略過第二跳、仍刪本地；測試 `tests/merge-ff.tests.ps1`（live NAS 拋棄式 repo）；v2.18.1 為 `rebase-continue` 推送補強：卡住期間上游前進導致 push 被拒時，照 publish 的 pull 步驟（`pull --rebase --autostash`）整合一次再推，整合又衝突就停在 rebase 中並列出未合併檔，改好後再跑一次；已無 rebase 但有未推 commit 時直接走推送段、不需 `-Paths`；測試 `tests/rebase-continue.tests.ps1` R5／R6；v2.18.0 新增 `rebase-continue`：NAS 主工作樹停在 rebase 衝突時，先用 `write` 把衝突檔改好，再用本動作收尾；`-Paths` 必須剛好等於未合併檔清單、檔內不得殘留衝突標記，才會 `git add`＋`rebase --continue`＋依分支名 push，取代「請使用者允許原生 ssh」；測試 `tests/rebase-continue.tests.ps1`（live NAS 拋棄式 repo）；v2.17.1 為純文件：SKILL.md 新增 Bash 工具呼叫慣例——一律以 `powershell -NoProfile -File "<入口>" -Action ...` 直接呼叫入口，不用變數前綴＋`-Command "& $backend"`、不加 `export MSYS_NO_PATHCONV` 前綴，才會命中既有 `-File` allow rule，不新增任何 allow rule；測試 `tests/self/synology-git-backend-call-convention-v2171.ps1`；v2.17.0 為 publish 的 pull 步驟改成 `git pull --rebase --autostash origin <目前分支>`：peer session 的 unstaged／staged 髒檔不再造成 `cannot pull with rebase: You have unstaged changes`，多值 `branch.<n>.merge` 不再出現 `Cannot rebase onto multiple branches`；push 同樣指定分支名（含 `-SkipRebase`／staged 殘留而跳過 rebase 時，只要分支存在於 origin）；detached HEAD 或分支不在 origin 時退回不帶分支名的 `--autostash` 並印 WARNING；autostash 無法乾淨還原時保留 stash 並印 WARNING、commit 仍會推送；peer 原本已 staged 的變更經 autostash 還原後變成 unstaged（內容與刪除都保留，只是 index 狀態需重新 add）；`-SkipRebase` 不跑 pull 的行為不變；測試 `tests/publish-pull-autostash.tests.ps1`（live NAS 拋棄式 repo）；v2.16.0 新增連線參數預設身分：`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` 省略時由 `identity-defaults.ps1` 的 `Resolve-IdentityDefaults` 從 backend 自己的 `%APPDATA%\synology-git-backend\config.json`（`remoteHost`/`port`/`sshUser`/`sshKey`；環境變數 `SGB_CONFIG_PATH` 可覆寫路徑）補齊，只讀這一份檔、不讀其他資產的 config；顯式參數永遠優先；`-RemoteRoot` 永遠不從 config 補、仍須明示；config 不存在或缺欄位時報錯並點名欄位與預期路徑；測試 `tests/identity-defaults.tests.ps1`（離線）與 `tests/identity-defaults-live.tests.ps1`（live，在 NAS 的 /tmp/sgb-* 拋棄式 repo 內執行、結束即移除，NAS 不可達時 SKIP）；v2.15.0（v2.15.0 新增 opt-in `sync-upload-ahead -TempWorktree`：NAS 主工作樹有無關髒改動時改走一次性 detached worktree 發布；僅在髒檔與上傳/刪除範圍重疊時拒絕；`-SkipRebase` 在此模式無效、NAS 本地分支會落後 origin 直到下次 pull（`read`/`verify-published`/`diff-paths`/`nas-rev-sync` 在此之前看到舊內容）、dirty probe 與建 worktree 之間有 TOCTOU 視窗、與 peer 共用 `.git` 的 ref/worktree 鎖仍可能衝突；稽核寫入 `publish-tempworktree-audit.log` 或 `-AuditLogPath`；wrapper 一律傳 `-Force`；預設行為不變；v2.14.1 為 publish 大量 `-Paths` 分塊；v2.14.0 為 `remove`/`remove-commit` 順手清掉變空的父目錄、`write`/`write-commit` 上傳後驗證遠端檔案大小；v2.12.0 新增 `nas-rev-sync`/`nas-commit-native`/`sync-upload-ahead` 三個動作時 bump；v2.13.0 為 publish 已 staged 刪除／rename 舊路徑修復；v2.13.1 為 Git Bash `-RemoteRoot` 路徑被 MSYS 改寫的自動還原；v2.13.2 為 Git Bash 本機路徑參數 `/c/...` 自動轉 `C:\...`）
skill/synology-git-backend/README.md: - MEMORY `[[reference-asset-storage-path-synology-git-backend-script]]` 是本機安裝路徑的權威來源；原本記載在此的兩筆舊 MEMORY slug 經 2026-10-02 全文搜尋確認已不存在、已從 SKILL.md 的 Related MEMORY slugs 表移除（細節見 SKILL.md 同表下方附註）；呼叫慣例請見本檔下方「呼叫慣例與已知陷阱」一節
skill/synology-git-backend/README.md: - Action 選擇與阻擋處理（SPEC 第 4 節；表格與完整規則在 SKILL.md「Action selection」）：單檔更新用 `write`、單檔上傳＋提交＋發布用 `write-commit`、單路徑刪除並發布用 `remove-commit`、多檔批次發布用 `push-files`、多檔上傳 NAS 成單一 commit 用 `sync-upload-ahead`、提交遠端既有的指定路徑用 `publish -Paths`、驗證第二跳用 `verify-published`、檢查 NAS 工作樹用 `nas-rev-sync`；範圍外 dirty files 預設停止，`-IgnoreNoise` 與 `-Force` 是不同的旗標、都不是一般故障排除手段，失敗時只照結果的 `safe_next_action` 做下一步，不改用 `-Force`、盲目重試、換 action 或加寬 allow rule；呼叫端只在結果 `published: true` 且 `verified: true`、並且 `verify-published`（NAS 工作樹用 `nas-rev-sync`）通過後才可回報任務完成；後端結果的 `status: COMPLETED` 是 action status（該 action 自己的步驟做完），不是呼叫端的 completion claim：`COMPLETED` 且 `published: false` 表示什麼都沒發布（dry-run rehearsal、`merge-ff`、`write` 等），push 後探測未確認上游 tip 則回 `PARTIAL` / `PUBLISHED_UNVERIFIED`；`-Force` 只跳過三個拒絕（`.basehash` 基準檢查、`move` 目的地已存在、`archive-plan` 同日碰撞），不豁免 upload-guard
skill/synology-git-backend/README.md: - Git Bash 呼叫本工具不需要 `export MSYS_NO_PATHCONV=1`／`MSYS2_ARG_CONV_EXCL='*'` 前綴（SKILL.md「呼叫慣例」）：`-RemoteRoot` 被 MSYS 改寫時由 `Resolve-RemoteRoot` 自動還原（v2.13.1+），本機路徑參數 `-LocalFile`/`-MessageFile`/`-SshKey`/`-FileMapFile`/`-AuditLogPath` 若收到 `/c/...` 由 `Resolve-LocalPath` 自動轉成 `C:\...`（v2.13.2+）；只有 `/tmp` 開頭的 `-RemoteRoot` 要寫成 `//tmp/...`
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/SKILL.md: description: PowerShell script asset -- synology-git backend for asset-storage-path. Main entry is `synology-git-backend.ps1`; SKILL.md documents capabilities.
skill/synology-git-backend/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-git-backend.ps1` and its 41 contract actions; this SKILL.md is the entry map, not the runtime.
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

Label: check-contract-ready
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-framework/skills/project-run/script/check-contract-ready.ps1 -ItemPath C:/Users/User/.claude/agent-space-rumi/project/synology-agent-script-maintain/items/todo-executions-dir-audit-cleanup-script-20261002/item.md
```text
GREEN: Contract is ready (11 acceptance criteria, 6 correspondence rows)
```
exit=0

Label: check-references-all
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-framework/skills/project-run/script/check-references.ps1 -RepoRoot C:/Users/User/.claude/agent-space-rumi -Paths skill/synology-agent-script/script/synology-agent-script.ps1,skill/synology-agent-script/SKILL.md,skill/synology-agent-script/README.md,skill/synology-agent-script/tests/self/executions-audit.ps1,skill/synology-agent-script/tests/self/wrapper-failure-record-docs.ps1,skill/synology-agent-script/tests/self/upload-ahead-binary-safe.ps1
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
skill/synology-git-backend/README.md: - `synology-git-backend.ps1` 提供 41 個契約動作（status / read / write / list / remove / move / publish / describe / rev-parse / diff-paths / find / grep / log / archive-plan / revert-and-sync / push-files / verify-published / delete-branch / write-commit / remove-commit / nas-rev-sync / nas-commit-native / sync-upload-ahead / rebase-continue / merge-ff / fetch-upstream-ref / realign-main-tree / reclaim-uploads / branch-heads / push-branch / snapshot-backup / archive-branch / bundle-branch / retire-branch / queue-hold / queue-release / sync-local-clone / record-note / stash-list / stash-show / stash-drop），寫入類動作全部帶 baseline-guard（`remove`/`remove-commit`/`nas-commit-native` 除外——刪除操作、以及直接 commit 既有 dirty 內容的操作，沒有單一「新內容」blob 可比對雜湊，語意由 SKILL.md 定義）
skill/synology-git-backend/README.md: - Header 版本、`describe` 輸出的 `version`、SKILL.md frontmatter `version` 三處必須一致；三者目前已一併收斂到 v2.36.0（v2.36.0：`record-note` 新增 `-Result FAIL:<CODE>`，失敗寫成 `FAIL:<CODE>` 列、不給時仍是 NOTE，其他值一律 ARGUMENT_INVALID 不寫列，表不可用時進 backlog 結果不變；）v2.35.0（v2.35.0：新增唯讀 `stash-list`／`stash-show` 與受保護的 `stash-drop`；`stash-show` 逐檔比對 stash（含 `stash^3` 未追蹤檔）與 NAS 工作樹、上游 tip，新內容相同或刪除型已不存在就算已存在，輸出每檔 `present` 與整份 `all_present`；`stash-drop -Ref <完整 sha>` 重新比對，只有 `all_present` 為 true 才丟，其餘 BLOCKED 不動 stash；）v2.34.0（v2.34.0：新增 `sync-local-clone`（realign → 驗證發布 sha 在 origin/master → 建 backup branch → 才 reset 本機 clone，任一步失敗不動 clone 並寫「git 排隊」表）與 `record-note`（`-Summary`／`-Detail` 寫一列 NOTE，密碼類字串先遮掉），測試 `tests/sync-local-clone-record-note.tests.ps1`；v2.33.0：git 排隊分頁加 I..M 欄，見下方 v2.33.0 條；v2.32.0：新增 git 排隊試算表（`git-queue-sheet.ps1`，見下一條）與 `queue-hold`／`queue-release` 兩個動作，測試 `tests/git-queue-sheet.tests.ps1`、`tests/self/git-queue-sheet-v2320.ps1`；v2.31.0：新增 `bundle-branch`（把 NAS 分支存成可還原驗證過的 git bundle 到 `/home/jenkins/git-bundles/<repo>/`）與 `retire-branch`（不 force、tip 必須吻合，在上游與 NAS 一起刪分支）；測試 `tests/bundle-retire.tests.ps1`；v2.30.0：新增 `snapshot-backup`（把 NAS 工作樹未 commit 的內容以暫存 index 備份成 `backup/pre-sync-<ts>` 分支並推上游驗證，`-Align` 另存 tar 後把工作樹清乾淨）與 `archive-branch`（不會 merge 的分支在 NAS 與上游改名為 `archive/<b>`，驗證後才刪舊名，內容不丟）；git-fix 不再需要原生 ssh；測試 `tests/snapshot-archive.tests.ps1`；v2.29.0：新增唯讀 `branch-heads`（列出 NAS 工作樹與上游的 `refs/heads`）與 `push-branch`（不 force，把指定分支在 NAS 與上游補成同一個 SHA，分歧、缺漏、被 secret scanner 擋都失敗且不動兩邊）；測試 `tests/branch-sync.tests.ps1`；v2.28.0：新增 `reclaim-uploads`——`push-files` 留在 NAS 主樹的自己的殘留，僅在工作副本與呼叫端本機檔逐位元相同時才還原／移除，任何一條無法證明是自己的就整批 BLOCKED 不動；測試 `tests/self/reclaim-uploads-behavior.ps1`、`tests/reclaim-uploads.tests.ps1`；v2.27.0：新增 `realign-main-tree`——分歧的 NAS 主工作樹，逐 commit 逐檔證明本地獨有 commit 的內容上游已有同一份 blob 才對齊到上游 tip，否則停下並列出差異，測試 `tests/self/realign-main-tree-behavior.ps1`、`tests/realign-main-tree.tests.ps1`；v2.26.0：帶 `-BaseCommit` 時上傳守門只看上游、不再看 `.basehash` sidecar，缺 sidecar、sidecar 過時或殘留舊 sidecar 都不再被拒，新測試 `tests/sidecar-free-upload.tests.ps1`；前一版 v2.25.0 讓 `fetch-upstream-ref` 與 `merge-ff` 取得真正的上游 tip：NAS 主工作樹落後時報 `MAIN TREE LAGS UPSTREAM`，`merge-ff` 以 HEAD 實測核對；前一版 v2.24.1 為 SPEC gate 最終修正：所有重試路徑先查狀態再動作（revert-and-sync、rebase-continue、merge-ff、delete-branch 無事可做回 ALREADY_SYNCED，detached push 與 temp-worktree 建立重試先探測），push 後探測未確認上游 tip 的發布回 PARTIAL / PUBLISHED_UNVERIFIED 而非 COMPLETED，SKILL.md 的 `-Force` 與 COMPLETED 敘述更正，新增 permission hook 呼叫形式測試；v2.24.0 為文件與死碼清理：移除只作用於舊 claude-skills repo 的 taxonomy rule engine 與 auto-skill-sync 死碼、companion 腳本退役移入 `archive/`、SKILL.md 新增 action 選擇表，各 action 行為不變；publish 的 pull 步驟自 AC5 起不再使用 `--autostash`（下列 v2.17.0／v2.18.1 為當時的歷史描述）；v2.23.0 在 `sync-upload-ahead` 發布成功後，對 FileMap 的 `local` 若是本機 clone 內該已發布路徑的工作副本且 blob 與發布 commit 相同就還原（印 `RESTORED:`），blob 不同只印 `LEFT:` 不動，發布流程不再在 clone 留下已發布檔的未提交副本，測試 `tests/self/publish-restore-local-copy.ps1`；v2.22.1 修正 `fetch-upstream-ref` 在沒有 config.json、不帶身分參數時仍先讀身分設定而失敗：local-only 判斷移到讀 config 之前，其他 action 行為不變，測試 `tests/self/fetch-upstream-ref-no-identity-config.ps1`；v2.22.0 新增 Upload guard（見下一條）；v2.21.0 新增 Upstream baseline rule（見下一條）；v2.20.0 新增 `read -Ref`：`-Action read -Ref <ref>` 讀取該 ref 已 commit 的內容並登記同一基準的 baseline，詳見下一條；v2.19.0 新增 `merge-ff`：NAS 主工作樹乾淨時，用 `git merge --ff-only` 把 NAS 側分支（裸名稱）或剛 fetch 的上游（`origin/<目前分支>`）快轉進目前分支，不 push；髒樹、detached HEAD、分支不存在、非 HEAD 後代一律拒絕；`delete-branch` 遇到上游沒有的 NAS 專屬分支時略過第二跳、仍刪本地；測試 `tests/merge-ff.tests.ps1`（live NAS 拋棄式 repo）；v2.18.1 為 `rebase-continue` 推送補強：卡住期間上游前進導致 push 被拒時，照 publish 的 pull 步驟（`pull --rebase --autostash`）整合一次再推，整合又衝突就停在 rebase 中並列出未合併檔，改好後再跑一次；已無 rebase 但有未推 commit 時直接走推送段、不需 `-Paths`；測試 `tests/rebase-continue.tests.ps1` R5／R6；v2.18.0 新增 `rebase-continue`：NAS 主工作樹停在 rebase 衝突時，先用 `write` 把衝突檔改好，再用本動作收尾；`-Paths` 必須剛好等於未合併檔清單、檔內不得殘留衝突標記，才會 `git add`＋`rebase --continue`＋依分支名 push，取代「請使用者允許原生 ssh」；測試 `tests/rebase-continue.tests.ps1`（live NAS 拋棄式 repo）；v2.17.1 為純文件：SKILL.md 新增 Bash 工具呼叫慣例——一律以 `powershell -NoProfile -File "<入口>" -Action ...` 直接呼叫入口，不用變數前綴＋`-Command "& $backend"`、不加 `export MSYS_NO_PATHCONV` 前綴，才會命中既有 `-File` allow rule，不新增任何 allow rule；測試 `tests/self/synology-git-backend-call-convention-v2171.ps1`；v2.17.0 為 publish 的 pull 步驟改成 `git pull --rebase --autostash origin <目前分支>`：peer session 的 unstaged／staged 髒檔不再造成 `cannot pull with rebase: You have unstaged changes`，多值 `branch.<n>.merge` 不再出現 `Cannot rebase onto multiple branches`；push 同樣指定分支名（含 `-SkipRebase`／staged 殘留而跳過 rebase 時，只要分支存在於 origin）；detached HEAD 或分支不在 origin 時退回不帶分支名的 `--autostash` 並印 WARNING；autostash 無法乾淨還原時保留 stash 並印 WARNING、commit 仍會推送；peer 原本已 staged 的變更經 autostash 還原後變成 unstaged（內容與刪除都保留，只是 index 狀態需重新 add）；`-SkipRebase` 不跑 pull 的行為不變；測試 `tests/publish-pull-autostash.tests.ps1`（live NAS 拋棄式 repo）；v2.16.0 新增連線參數預設身分：`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` 省略時由 `identity-defaults.ps1` 的 `Resolve-IdentityDefaults` 從 backend 自己的 `%APPDATA%\synology-git-backend\config.json`（`remoteHost`/`port`/`sshUser`/`sshKey`；環境變數 `SGB_CONFIG_PATH` 可覆寫路徑）補齊，只讀這一份檔、不讀其他資產的 config；顯式參數永遠優先；`-RemoteRoot` 永遠不從 config 補、仍須明示；config 不存在或缺欄位時報錯並點名欄位與預期路徑；測試 `tests/identity-defaults.tests.ps1`（離線）與 `tests/identity-defaults-live.tests.ps1`（live，在 NAS 的 /tmp/sgb-* 拋棄式 repo 內執行、結束即移除，NAS 不可達時 SKIP）；v2.15.0（v2.15.0 新增 opt-in `sync-upload-ahead -TempWorktree`：NAS 主工作樹有無關髒改動時改走一次性 detached worktree 發布；僅在髒檔與上傳/刪除範圍重疊時拒絕；`-SkipRebase` 在此模式無效、NAS 本地分支會落後 origin 直到下次 pull（`read`/`verify-published`/`diff-paths`/`nas-rev-sync` 在此之前看到舊內容）、dirty probe 與建 worktree 之間有 TOCTOU 視窗、與 peer 共用 `.git` 的 ref/worktree 鎖仍可能衝突；稽核寫入 `publish-tempworktree-audit.log` 或 `-AuditLogPath`；wrapper 一律傳 `-Force`；預設行為不變；v2.14.1 為 publish 大量 `-Paths` 分塊；v2.14.0 為 `remove`/`remove-commit` 順手清掉變空的父目錄、`write`/`write-commit` 上傳後驗證遠端檔案大小；v2.12.0 新增 `nas-rev-sync`/`nas-commit-native`/`sync-upload-ahead` 三個動作時 bump；v2.13.0 為 publish 已 staged 刪除／rename 舊路徑修復；v2.13.1 為 Git Bash `-RemoteRoot` 路徑被 MSYS 改寫的自動還原；v2.13.2 為 Git Bash 本機路徑參數 `/c/...` 自動轉 `C:\...`）
skill/synology-git-backend/README.md: - MEMORY `[[reference-asset-storage-path-synology-git-backend-script]]` 是本機安裝路徑的權威來源；原本記載在此的兩筆舊 MEMORY slug 經 2026-10-02 全文搜尋確認已不存在、已從 SKILL.md 的 Related MEMORY slugs 表移除（細節見 SKILL.md 同表下方附註）；呼叫慣例請見本檔下方「呼叫慣例與已知陷阱」一節
skill/synology-git-backend/README.md: - Action 選擇與阻擋處理（SPEC 第 4 節；表格與完整規則在 SKILL.md「Action selection」）：單檔更新用 `write`、單檔上傳＋提交＋發布用 `write-commit`、單路徑刪除並發布用 `remove-commit`、多檔批次發布用 `push-files`、多檔上傳 NAS 成單一 commit 用 `sync-upload-ahead`、提交遠端既有的指定路徑用 `publish -Paths`、驗證第二跳用 `verify-published`、檢查 NAS 工作樹用 `nas-rev-sync`；範圍外 dirty files 預設停止，`-IgnoreNoise` 與 `-Force` 是不同的旗標、都不是一般故障排除手段，失敗時只照結果的 `safe_next_action` 做下一步，不改用 `-Force`、盲目重試、換 action 或加寬 allow rule；呼叫端只在結果 `published: true` 且 `verified: true`、並且 `verify-published`（NAS 工作樹用 `nas-rev-sync`）通過後才可回報任務完成；後端結果的 `status: COMPLETED` 是 action status（該 action 自己的步驟做完），不是呼叫端的 completion claim：`COMPLETED` 且 `published: false` 表示什麼都沒發布（dry-run rehearsal、`merge-ff`、`write` 等），push 後探測未確認上游 tip 則回 `PARTIAL` / `PUBLISHED_UNVERIFIED`；`-Force` 只跳過三個拒絕（`.basehash` 基準檢查、`move` 目的地已存在、`archive-plan` 同日碰撞），不豁免 upload-guard
skill/synology-git-backend/README.md: - Git Bash 呼叫本工具不需要 `export MSYS_NO_PATHCONV=1`／`MSYS2_ARG_CONV_EXCL='*'` 前綴（SKILL.md「呼叫慣例」）：`-RemoteRoot` 被 MSYS 改寫時由 `Resolve-RemoteRoot` 自動還原（v2.13.1+），本機路徑參數 `-LocalFile`/`-MessageFile`/`-SshKey`/`-FileMapFile`/`-AuditLogPath` 若收到 `/c/...` 由 `Resolve-LocalPath` 自動轉成 `C:\...`（v2.13.2+）；只有 `/tmp` 開頭的 `-RemoteRoot` 要寫成 `//tmp/...`
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/SKILL.md: description: PowerShell script asset -- synology-git backend for asset-storage-path. Main entry is `synology-git-backend.ps1`; SKILL.md documents capabilities.
skill/synology-git-backend/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-git-backend.ps1` and its 41 contract actions; this SKILL.md is the entry map, not the runtime.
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
CHECK-REFERENCES: exit=0 paths=6 files=21
```
exit=0

Label: after2-sas-self-tests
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

Label: check-references-all2
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-framework/skills/project-run/script/check-references.ps1 -RepoRoot C:/Users/User/.claude/agent-space-rumi -Paths skill/synology-agent-script/script/synology-agent-script.ps1,skill/synology-agent-script/README.md,skill/synology-agent-script/SKILL.md,skill/synology-agent-script/USER-PROMPT.md,skill/synology-agent-script/tests/self/executions-audit.ps1,skill/synology-agent-script/tests/self/wrapper-failure-record-docs.ps1,skill/synology-agent-script/tests/self/upload-ahead-binary-safe.ps1
```text
README.md: Already a pro? Just edit this README.md and make it your own. Want to make it easy? [Use the template at the bottom](#editing-this-readme)!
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
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
skill/permission-lifecycle/README.md: - 完整 hook 邏輯、I/O 契約、CLI 參數判準、目錄結構、從零安裝步驟見 `SKILL.md`。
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
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/README.md: - `synology-git-backend.ps1` 提供 41 個契約動作（status / read / write / list / remove / move / publish / describe / rev-parse / diff-paths / find / grep / log / archive-plan / revert-and-sync / push-files / verify-published / delete-branch / write-commit / remove-commit / nas-rev-sync / nas-commit-native / sync-upload-ahead / rebase-continue / merge-ff / fetch-upstream-ref / realign-main-tree / reclaim-uploads / branch-heads / push-branch / snapshot-backup / archive-branch / bundle-branch / retire-branch / queue-hold / queue-release / sync-local-clone / record-note / stash-list / stash-show / stash-drop），寫入類動作全部帶 baseline-guard（`remove`/`remove-commit`/`nas-commit-native` 除外——刪除操作、以及直接 commit 既有 dirty 內容的操作，沒有單一「新內容」blob 可比對雜湊，語意由 SKILL.md 定義）
skill/synology-git-backend/README.md: - Header 版本、`describe` 輸出的 `version`、SKILL.md frontmatter `version` 三處必須一致；三者目前已一併收斂到 v2.36.0（v2.36.0：`record-note` 新增 `-Result FAIL:<CODE>`，失敗寫成 `FAIL:<CODE>` 列、不給時仍是 NOTE，其他值一律 ARGUMENT_INVALID 不寫列，表不可用時進 backlog 結果不變；）v2.35.0（v2.35.0：新增唯讀 `stash-list`／`stash-show` 與受保護的 `stash-drop`；`stash-show` 逐檔比對 stash（含 `stash^3` 未追蹤檔）與 NAS 工作樹、上游 tip，新內容相同或刪除型已不存在就算已存在，輸出每檔 `present` 與整份 `all_present`；`stash-drop -Ref <完整 sha>` 重新比對，只有 `all_present` 為 true 才丟，其餘 BLOCKED 不動 stash；）v2.34.0（v2.34.0：新增 `sync-local-clone`（realign → 驗證發布 sha 在 origin/master → 建 backup branch → 才 reset 本機 clone，任一步失敗不動 clone 並寫「git 排隊」表）與 `record-note`（`-Summary`／`-Detail` 寫一列 NOTE，密碼類字串先遮掉），測試 `tests/sync-local-clone-record-note.tests.ps1`；v2.33.0：git 排隊分頁加 I..M 欄，見下方 v2.33.0 條；v2.32.0：新增 git 排隊試算表（`git-queue-sheet.ps1`，見下一條）與 `queue-hold`／`queue-release` 兩個動作，測試 `tests/git-queue-sheet.tests.ps1`、`tests/self/git-queue-sheet-v2320.ps1`；v2.31.0：新增 `bundle-branch`（把 NAS 分支存成可還原驗證過的 git bundle 到 `/home/jenkins/git-bundles/<repo>/`）與 `retire-branch`（不 force、tip 必須吻合，在上游與 NAS 一起刪分支）；測試 `tests/bundle-retire.tests.ps1`；v2.30.0：新增 `snapshot-backup`（把 NAS 工作樹未 commit 的內容以暫存 index 備份成 `backup/pre-sync-<ts>` 分支並推上游驗證，`-Align` 另存 tar 後把工作樹清乾淨）與 `archive-branch`（不會 merge 的分支在 NAS 與上游改名為 `archive/<b>`，驗證後才刪舊名，內容不丟）；git-fix 不再需要原生 ssh；測試 `tests/snapshot-archive.tests.ps1`；v2.29.0：新增唯讀 `branch-heads`（列出 NAS 工作樹與上游的 `refs/heads`）與 `push-branch`（不 force，把指定分支在 NAS 與上游補成同一個 SHA，分歧、缺漏、被 secret scanner 擋都失敗且不動兩邊）；測試 `tests/branch-sync.tests.ps1`；v2.28.0：新增 `reclaim-uploads`——`push-files` 留在 NAS 主樹的自己的殘留，僅在工作副本與呼叫端本機檔逐位元相同時才還原／移除，任何一條無法證明是自己的就整批 BLOCKED 不動；測試 `tests/self/reclaim-uploads-behavior.ps1`、`tests/reclaim-uploads.tests.ps1`；v2.27.0：新增 `realign-main-tree`——分歧的 NAS 主工作樹，逐 commit 逐檔證明本地獨有 commit 的內容上游已有同一份 blob 才對齊到上游 tip，否則停下並列出差異，測試 `tests/self/realign-main-tree-behavior.ps1`、`tests/realign-main-tree.tests.ps1`；v2.26.0：帶 `-BaseCommit` 時上傳守門只看上游、不再看 `.basehash` sidecar，缺 sidecar、sidecar 過時或殘留舊 sidecar 都不再被拒，新測試 `tests/sidecar-free-upload.tests.ps1`；前一版 v2.25.0 讓 `fetch-upstream-ref` 與 `merge-ff` 取得真正的上游 tip：NAS 主工作樹落後時報 `MAIN TREE LAGS UPSTREAM`，`merge-ff` 以 HEAD 實測核對；前一版 v2.24.1 為 SPEC gate 最終修正：所有重試路徑先查狀態再動作（revert-and-sync、rebase-continue、merge-ff、delete-branch 無事可做回 ALREADY_SYNCED，detached push 與 temp-worktree 建立重試先探測），push 後探測未確認上游 tip 的發布回 PARTIAL / PUBLISHED_UNVERIFIED 而非 COMPLETED，SKILL.md 的 `-Force` 與 COMPLETED 敘述更正，新增 permission hook 呼叫形式測試；v2.24.0 為文件與死碼清理：移除只作用於舊 claude-skills repo 的 taxonomy rule engine 與 auto-skill-sync 死碼、companion 腳本退役移入 `archive/`、SKILL.md 新增 action 選擇表，各 action 行為不變；publish 的 pull 步驟自 AC5 起不再使用 `--autostash`（下列 v2.17.0／v2.18.1 為當時的歷史描述）；v2.23.0 在 `sync-upload-ahead` 發布成功後，對 FileMap 的 `local` 若是本機 clone 內該已發布路徑的工作副本且 blob 與發布 commit 相同就還原（印 `RESTORED:`），blob 不同只印 `LEFT:` 不動，發布流程不再在 clone 留下已發布檔的未提交副本，測試 `tests/self/publish-restore-local-copy.ps1`；v2.22.1 修正 `fetch-upstream-ref` 在沒有 config.json、不帶身分參數時仍先讀身分設定而失敗：local-only 判斷移到讀 config 之前，其他 action 行為不變，測試 `tests/self/fetch-upstream-ref-no-identity-config.ps1`；v2.22.0 新增 Upload guard（見下一條）；v2.21.0 新增 Upstream baseline rule（見下一條）；v2.20.0 新增 `read -Ref`：`-Action read -Ref <ref>` 讀取該 ref 已 commit 的內容並登記同一基準的 baseline，詳見下一條；v2.19.0 新增 `merge-ff`：NAS 主工作樹乾淨時，用 `git merge --ff-only` 把 NAS 側分支（裸名稱）或剛 fetch 的上游（`origin/<目前分支>`）快轉進目前分支，不 push；髒樹、detached HEAD、分支不存在、非 HEAD 後代一律拒絕；`delete-branch` 遇到上游沒有的 NAS 專屬分支時略過第二跳、仍刪本地；測試 `tests/merge-ff.tests.ps1`（live NAS 拋棄式 repo）；v2.18.1 為 `rebase-continue` 推送補強：卡住期間上游前進導致 push 被拒時，照 publish 的 pull 步驟（`pull --rebase --autostash`）整合一次再推，整合又衝突就停在 rebase 中並列出未合併檔，改好後再跑一次；已無 rebase 但有未推 commit 時直接走推送段、不需 `-Paths`；測試 `tests/rebase-continue.tests.ps1` R5／R6；v2.18.0 新增 `rebase-continue`：NAS 主工作樹停在 rebase 衝突時，先用 `write` 把衝突檔改好，再用本動作收尾；`-Paths` 必須剛好等於未合併檔清單、檔內不得殘留衝突標記，才會 `git add`＋`rebase --continue`＋依分支名 push，取代「請使用者允許原生 ssh」；測試 `tests/rebase-continue.tests.ps1`（live NAS 拋棄式 repo）；v2.17.1 為純文件：SKILL.md 新增 Bash 工具呼叫慣例——一律以 `powershell -NoProfile -File "<入口>" -Action ...` 直接呼叫入口，不用變數前綴＋`-Command "& $backend"`、不加 `export MSYS_NO_PATHCONV` 前綴，才會命中既有 `-File` allow rule，不新增任何 allow rule；測試 `tests/self/synology-git-backend-call-convention-v2171.ps1`；v2.17.0 為 publish 的 pull 步驟改成 `git pull --rebase --autostash origin <目前分支>`：peer session 的 unstaged／staged 髒檔不再造成 `cannot pull with rebase: You have unstaged changes`，多值 `branch.<n>.merge` 不再出現 `Cannot rebase onto multiple branches`；push 同樣指定分支名（含 `-SkipRebase`／staged 殘留而跳過 rebase 時，只要分支存在於 origin）；detached HEAD 或分支不在 origin 時退回不帶分支名的 `--autostash` 並印 WARNING；autostash 無法乾淨還原時保留 stash 並印 WARNING、commit 仍會推送；peer 原本已 staged 的變更經 autostash 還原後變成 unstaged（內容與刪除都保留，只是 index 狀態需重新 add）；`-SkipRebase` 不跑 pull 的行為不變；測試 `tests/publish-pull-autostash.tests.ps1`（live NAS 拋棄式 repo）；v2.16.0 新增連線參數預設身分：`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` 省略時由 `identity-defaults.ps1` 的 `Resolve-IdentityDefaults` 從 backend 自己的 `%APPDATA%\synology-git-backend\config.json`（`remoteHost`/`port`/`sshUser`/`sshKey`；環境變數 `SGB_CONFIG_PATH` 可覆寫路徑）補齊，只讀這一份檔、不讀其他資產的 config；顯式參數永遠優先；`-RemoteRoot` 永遠不從 config 補、仍須明示；config 不存在或缺欄位時報錯並點名欄位與預期路徑；測試 `tests/identity-defaults.tests.ps1`（離線）與 `tests/identity-defaults-live.tests.ps1`（live，在 NAS 的 /tmp/sgb-* 拋棄式 repo 內執行、結束即移除，NAS 不可達時 SKIP）；v2.15.0（v2.15.0 新增 opt-in `sync-upload-ahead -TempWorktree`：NAS 主工作樹有無關髒改動時改走一次性 detached worktree 發布；僅在髒檔與上傳/刪除範圍重疊時拒絕；`-SkipRebase` 在此模式無效、NAS 本地分支會落後 origin 直到下次 pull（`read`/`verify-published`/`diff-paths`/`nas-rev-sync` 在此之前看到舊內容）、dirty probe 與建 worktree 之間有 TOCTOU 視窗、與 peer 共用 `.git` 的 ref/worktree 鎖仍可能衝突；稽核寫入 `publish-tempworktree-audit.log` 或 `-AuditLogPath`；wrapper 一律傳 `-Force`；預設行為不變；v2.14.1 為 publish 大量 `-Paths` 分塊；v2.14.0 為 `remove`/`remove-commit` 順手清掉變空的父目錄、`write`/`write-commit` 上傳後驗證遠端檔案大小；v2.12.0 新增 `nas-rev-sync`/`nas-commit-native`/`sync-upload-ahead` 三個動作時 bump；v2.13.0 為 publish 已 staged 刪除／rename 舊路徑修復；v2.13.1 為 Git Bash `-RemoteRoot` 路徑被 MSYS 改寫的自動還原；v2.13.2 為 Git Bash 本機路徑參數 `/c/...` 自動轉 `C:\...`）
skill/synology-git-backend/README.md: - MEMORY `[[reference-asset-storage-path-synology-git-backend-script]]` 是本機安裝路徑的權威來源；原本記載在此的兩筆舊 MEMORY slug 經 2026-10-02 全文搜尋確認已不存在、已從 SKILL.md 的 Related MEMORY slugs 表移除（細節見 SKILL.md 同表下方附註）；呼叫慣例請見本檔下方「呼叫慣例與已知陷阱」一節
skill/synology-git-backend/README.md: - Action 選擇與阻擋處理（SPEC 第 4 節；表格與完整規則在 SKILL.md「Action selection」）：單檔更新用 `write`、單檔上傳＋提交＋發布用 `write-commit`、單路徑刪除並發布用 `remove-commit`、多檔批次發布用 `push-files`、多檔上傳 NAS 成單一 commit 用 `sync-upload-ahead`、提交遠端既有的指定路徑用 `publish -Paths`、驗證第二跳用 `verify-published`、檢查 NAS 工作樹用 `nas-rev-sync`；範圍外 dirty files 預設停止，`-IgnoreNoise` 與 `-Force` 是不同的旗標、都不是一般故障排除手段，失敗時只照結果的 `safe_next_action` 做下一步，不改用 `-Force`、盲目重試、換 action 或加寬 allow rule；呼叫端只在結果 `published: true` 且 `verified: true`、並且 `verify-published`（NAS 工作樹用 `nas-rev-sync`）通過後才可回報任務完成；後端結果的 `status: COMPLETED` 是 action status（該 action 自己的步驟做完），不是呼叫端的 completion claim：`COMPLETED` 且 `published: false` 表示什麼都沒發布（dry-run rehearsal、`merge-ff`、`write` 等），push 後探測未確認上游 tip 則回 `PARTIAL` / `PUBLISHED_UNVERIFIED`；`-Force` 只跳過三個拒絕（`.basehash` 基準檢查、`move` 目的地已存在、`archive-plan` 同日碰撞），不豁免 upload-guard
skill/synology-git-backend/README.md: - Git Bash 呼叫本工具不需要 `export MSYS_NO_PATHCONV=1`／`MSYS2_ARG_CONV_EXCL='*'` 前綴（SKILL.md「呼叫慣例」）：`-RemoteRoot` 被 MSYS 改寫時由 `Resolve-RemoteRoot` 自動還原（v2.13.1+），本機路徑參數 `-LocalFile`/`-MessageFile`/`-SshKey`/`-FileMapFile`/`-AuditLogPath` 若收到 `/c/...` 由 `Resolve-LocalPath` 自動轉成 `C:\...`（v2.13.2+）；只有 `/tmp` 開頭的 `-RemoteRoot` 要寫成 `//tmp/...`
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for the current session.
skill/synology-git-backend/SKILL.md: 2. If the current task conflicts with `README.md` bullets, stop and clarify with the user before proceeding.
skill/synology-git-backend/SKILL.md: 1. Read `README.md` -- understand the intended outcome for this session.
skill/synology-git-backend/SKILL.md: 3. Self-review against `README.md`'s goal bullets before declaring done.
skill/synology-git-backend/SKILL.md: description: PowerShell script asset -- synology-git backend for asset-storage-path. Main entry is `synology-git-backend.ps1`; SKILL.md documents capabilities.
skill/synology-git-backend/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-git-backend.ps1` and its 41 contract actions; this SKILL.md is the entry map, not the runtime.
skill/synology-git-backend/SKILL.md: This script always lives alongside this SKILL.md under `.claude\skills\synology-git-backend\`; resolve it relative to `$env:USERPROFILE` rather than hand-typing an absolute path -- that way it keeps working across machines and accounts, and across future relocations.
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
CHECK-REFERENCES: exit=0 paths=7 files=22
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

- 2026-11-29 execute-item 機器 COMPLETE（exec-20261129-executions-dir-audit-cleanup，items=8）；commit d57c6b7b 經 git-sync-upload-ahead 發布為 b8cceda4（verified:true）。

## Final check log

### Final check round 1

```text
qa-15.1 | yes | evidence: script:126,1645,1669, version v1.10.0; executions-audit.ps1 PASS | deviation:
qa-15.2 | yes | evidence: tests/self/executions-audit.ps1:61-74 list case; script:540-571 | deviation:
qa-15.3 | yes | evidence: script:540-546 fail-closed; test case 3 | deviation:
qa-15.4 | yes | evidence: test case 4; script:560-584 | deviation:
qa-15.5 | yes | evidence: test case 5; script:572-576 | deviation:
qa-15.6 | yes | evidence: script:532-587 block has no direct delete, calls Do-ArchiveMove | deviation:
qa-15.7 | yes | evidence: SKILL.md:4,43,127; README.md:14 | deviation:
qa-15.8 | yes | evidence: baseline run=18 green=12 red=6; after run=19 green=13 red=6, same RED list | deviation:
qa-15.9 | yes | evidence: ascii-check non-ascii-bytes=0 for 4 ps1 | deviation:
note | the runner marks ps1-ascii-and-portability.ps1 RED under the reads-outside-repo rule; direct run PASS | evidence: gate-qa round 1 return
qa-15.10 | yes | evidence: publish-out verified:true b8cceda4; deploy-version v1.10.0; live-audit exit 0 | deviation:
qa-15.11 | yes | evidence: commit touches no synology-git-backend or execute-item path; live-audit list-only | deviation:
qa-16 | no | evidence: item State Tracker, SKILL.md, USER-PROMPT.md | deviation: sentence 4 row says State Tracker last line records the deleted limits; no such record existed
qa-17 | yes | evidence: branch table exec-20261129-executions-dir-audit-cleanup COMPLETE; _audit.log line present | deviation:
qa-18 | no | evidence: item State Tracker, SKILL.md, USER-PROMPT.md | deviation: (1) USER-PROMPT.md lacks the user's 2026-11-27 ruling quote (SKILL Completion step 6); (2) SKILL.md:131 embeds a concrete path (asset-set section 4)
qa-19 | yes | evidence: changed files all inside Contract outputs | deviation:
qa-20 | yes | evidence: STATE.md:291 row exists, link and prefix consistent; consistency script only LEFTOVER items/README.md | deviation:
qa-21 | yes | evidence: no mechanism that replaces a check was added | deviation:
note | Contract subfolder naming and SKIP-EXISTS have no direct user-quote source (Contract review scope) | evidence: gate-qa round 1 return
```

Verdict: CONTINUE (round 1, no on qa-16,qa-18)
Script output (exit 1): CONTINUE: round 1, no on qa-16,qa-18; redo only the branches owning the no questions, then a new fresh agent reruns the whole final check and its lines are recorded here

### Final check round 2

```text
qa-15.1 | yes | evidence: describe v1.10.0, script:1669, executions-audit.ps1 PASS | deviation:
qa-15.2 | yes | evidence: tests/self/executions-audit.ps1:61-74, script:553-584 | deviation:
qa-15.3 | yes | evidence: script:540-546, test:76-87 | deviation:
qa-15.4 | yes | evidence: script:561-582, test:89-106 | deviation:
qa-15.5 | yes | evidence: script:571-575, test:108-123 | deviation:
qa-15.6 | yes | evidence: script:532-587 no direct delete, test:125-139 | deviation:
qa-15.7 | yes | evidence: SKILL.md:4,127-144, README.md:14 | deviation:
qa-15.8 | yes | evidence: item baseline run=18 red=6, after run=19 red=6 same RED list, after2 same | deviation:
qa-15.9 | yes | evidence: non-ascii-bytes=0, ps1-ascii-and-portability PASS direct | deviation:
note | runner marks ps1-ascii-and-portability.ps1 RED under reads-outside-repo rule, same in baseline | evidence: item.md:112,139
qa-15.10 | yes | evidence: publish-out verified:true, deploy-version v1.10.0, live-audit exit 0 | deviation:
qa-15.11 | yes | evidence: commit touches no synology-git-backend or execute-item path | deviation:
qa-16 | yes | evidence: item.md:88 deleted-limits record, USER-PROMPT.md:29 | deviation:
note | the deleted-limits record is in the State Tracker but not its last line | evidence: item.md:76,88,90
qa-17 | yes | evidence: item.md:86, _audit.log:348 COMPLETE | deviation:
qa-18 | yes | evidence: USER-PROMPT.md:29 quote appended, SKILL.md:131 abstract wording, after2 self-tests same RED list | deviation:
note | SKILL.md:97 and :193 embed concrete paths against asset-set section 4, present before this run | evidence: SKILL.md:97,193
qa-19 | yes | evidence: git diff stat 11 files inside Contract outputs | deviation:
note | Contract outputs list omits USER-PROMPT.md | evidence: item.md:53
qa-20 | yes | evidence: STATE.md:291 row exists, consistency script only LEFTOVER items/README.md | deviation:
qa-21 | yes | evidence: no mechanism replacing a check added | deviation:
```

Verdict: PASS (round 2, all 17 questions yes)
Script output (exit 0): PASS: round 2, all 17 questions yes; go on to the closeout (project-run SKILL section 9)

## gate-qa 第 2 輪 note 處理（2026-11-29）

- SKILL.md:97、:193 內嵌具體路徑：本次改動前就有，另開 item `items/todo-skill-md-embedded-concrete-paths-20261129.md`。
- Contract「產出」清單未列 USER-PROMPT.md：該檔 append 符合使用者原話與 asset-set，無需另開 item。
- 已刪的限制記在 State Tracker 但不在最後一行：記載存在，內容符合 Contract，無需處理。
- runner 將 ps1-ascii-and-portability.ps1 判 RED：baseline 同樣 RED（reads-outside-repo 規則），既有狀況，無需另開 item。

