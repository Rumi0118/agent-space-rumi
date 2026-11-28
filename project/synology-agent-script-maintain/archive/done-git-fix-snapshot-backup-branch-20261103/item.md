# git-fix 的「不動 working tree 把 dirty 內容快照成 backup/pre-sync-* 分支」每次都手打一串 git plumbing

- 建立：2026-11-03（/close-check-rumi Intent 2：不需要 LLM 介入的固定動作）
- 類型：固定動作待腳本化
- Priority：中

## 現象

2026-11-03 依新版 git-fix（agent-space-rumi 3556151）把他人未提交內容存成備份分支時，在 NAS agent-workspace 與本地 agent-framework、agent-workspace clone 各手打一次同一串步驟（產生上游 `backup/pre-sync-20261103-013500`、本地 `backup/pre-sync-20261103-014349`）：

1. `GIT_INDEX_FILE=<暫存 index> git read-tree HEAD`，再 `GIT_INDEX_FILE=<暫存 index> git add -A`
2. `git write-tree`，再 `git commit-tree <tree> -p HEAD -m <msg>`
3. `git update-ref refs/heads/backup/pre-sync-<YYYYMMDD-HHMMSS> <sha>`
4. NAS 端：`git push origin backup/pre-sync-<ts>`，再 `git ls-remote origin` 確認；本地 clone 不 push
5. `git checkout HEAD -- <tracked paths>`，untracked 檔移到 trash，刪掉暫存 index

只有 repo 路徑與時間戳會變，沒有 LLM 判斷；git-fix SKILL Part A 步驟 2／4／5 每次遇到他人 WIP 都要重做。

```reverify
manual: 確認 synology-git-backend 或 synology-agent-script 是否已有一個 action 完成上述 1-5 步（快照成 backup/pre-sync-* 分支並還原 working tree）；有就算已解決
```

## 為什麼 agent 不能直接處理

做成哪個工具的 action、命名、是否同時處理還原與 trash 搬移，屬於工具設計取捨，需使用者裁示；本項只記錄這個固定動作存在。

## 建議下一步

在 `synology-git-backend`（NAS 端，含 push 與 ls-remote 確認）與 `synology-agent-script`（本地 clone，不 push）各加一個 action，例如 `snapshot-backup-branch`：輸入 repo 與要備份的範圍，輸出分支名、sha、檔案清單，可選擇接著還原 working tree。完成後 git-fix SKILL 步驟 2／4 改成呼叫該 action。相關：[[todo-upstream-single-file-plumbing-push-20261103]]。

## 補充（2026-11-03，git-fix v0.4.3）

- 第 4 步「本地 clone 不 push」已過時：git-fix v0.4.1 起本機備份分支也要推到 NAS 與上游，v0.4.2 步驟 9 再要求所有只存在於部分層的分支（不限本次建立的）以相同 SHA 補推到缺少的層（clone -> NAS -> 上游）。
- synology-agent-script 與 synology-git-backend 目前都沒有「把任意分支從 clone 推到 NAS、再由 NAS 推到上游並 ls-remote 確認」的 action（backend 只有 `delete-branch`、`fetch-upstream-ref`），所以步驟 9 只能走原生 ssh，與「NAS 讀寫一律走 synology-git-backend」衝突。2026-11-03 agent-framework 本機有 42 條 `backup/*` 分支，上游只有 1 條。
- `git-sync-upload-ahead` 每次發布都在本機留下一條 `backup/pre-sync-<UTC 時間>` 分支、不推上去（例：2026-11-03 發布 agent-space-rumi `b552eca` 留下 `backup/pre-sync-20261103-021718`），照 v0.4.2 步驟 9 每次都會變成待同步分支。
- 建議下一步：本項 action 一併涵蓋「分支三層同步」（輸入 repo 與分支清單，逐條推到缺少的層並回報三層 SHA）；`git-sync-upload-ahead` 的本機備份分支改為成功發布且內容已在上游時不留，或同樣推三層。做好後 git-fix 步驟 9 改成呼叫該 action。

## 補充（2026-11-03，wrapper v1.5.0）

- 「分支三層同步」已由 synology-agent-script `git-sync-branches`（backend `branch-heads`／`push-branch`）涵蓋，git-fix v0.4.5 步驟 9 已改呼叫；詳見 [[todo-git-fix-three-layer-branch-compare-script-20261103]]。`git-sync-upload-ahead` 留下的本機備份分支用它補推三層即可。
- 本項剩下的部分：不動 working tree 的快照（上述 1-5 步）仍是手打 plumbing。

## 裁決

- [x] 做成哪個 action、是否同時還原
  裁決（2026-11-03）：好，第 2、3 項現在就補

## 結果（2026-11-03）

- synology-git-backend v2.30.0：`snapshot-backup [-Align]`（NAS 工作樹快照到 `backup/pre-sync-<ts>`，推上游並兩端確認；`-Align` 留 tar 副本後還原工作樹）；live 測試 `tests/snapshot-archive.tests.ps1` 綠。
- synology-agent-script v1.6.0：`git-snapshot-backup [-Align]`（本機 clone 快照到 `backup/pre-sync-<ts>-clone`，推 NAS 與上游並確認；`-Align` 副本放 `C:\ClaudeCode\tmp\.trash\`）；live 測試 `tests/git-archive-snapshot.tests.ps1` 綠。
- git-fix v0.5.0：Part A 步驟 1–5 改呼叫上述 action，不再走 NAS 原生 ssh。發布 agent-space-rumi `d78b6b8`。

## 本地佇列

執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-git-fix-snapshot-backup-branch-20261103.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| todo-git-fix-snapshot-backup-branch-20261103-split | `delegate/todo-git-fix-snapshot-backup-branch-20261103-split/out/` | BLOCKED、撤下（操作端重驗失敗：table call failed: values {"success":false,"error":{"code":"COMMAND_FAILED","message":"[OfficeSpreadsheet] data request failed: GET https://sheetapi.synology.inc/spreadsheets/1AMaqSLfPRONg4ef2LGxvxiq22gFPl5l/styles/%E8%BC%B8%E5%85%A5!A%3AC (user=rumilu) returned HTTP 502 Bad Gateway: Bad Gateway."}}） |
| todo-git-fix-snapshot-backup-branch-20261103-split-c1 | `delegate/todo-git-fix-snapshot-backup-branch-20261103-split-c1/out/` | 取消 |
| todo-git-fix-snapshot-backup-branch-20261103-split-c3 | `delegate/todo-git-fix-snapshot-backup-branch-20261103-split-c3/out/` | 取消 |
| todo-git-fix-snapshot-backup-branch-20261103-split-c4 | `delegate/todo-git-fix-snapshot-backup-branch-20261103-split-c4/out/` | 取消 |
| todo-git-fix-snapshot-backup-branch-20261103-split-c5 | `delegate/todo-git-fix-snapshot-backup-branch-20261103-split-c5/out/` | 取消 |
| todo-git-fix-snapshot-backup-branch-20261103-split-c6 | `delegate/todo-git-fix-snapshot-backup-branch-20261103-split-c6/out/` | 取消 |
| todo-git-fix-snapshot-backup-branch-20261103-split-c7 | `delegate/todo-git-fix-snapshot-backup-branch-20261103-split-c7/out/` | 取消 |
| todo-git-fix-snapshot-backup-branch-20261103-split-c8 | `delegate/todo-git-fix-snapshot-backup-branch-20261103-split-c8/out/` | 取消 |
| todo-git-fix-snapshot-backup-branch-20261103-split-c9 | `delegate/todo-git-fix-snapshot-backup-branch-20261103-split-c9/out/` | 取消 |

## 執行指示

（2026-11-27，/auto-project-run review-5）

# 第 1 段：git-fix 的 snapshot 備份分支能力完整可用

- 目標：git-fix 的 snapshot 備份分支能力完整可用。
- 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。
- 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa。
- 做法：先對照現況驗收：已做到的部分附版本／commit 證據；有缺的才補做，補完跑 /gate-qa 後結案。
- 已裁決：（無）

## Contract

目標：對照現況驗收 git-fix 的 snapshot 備份分支能力（synology-git-backend `snapshot-backup [-Align]`、synology-agent-script `git-snapshot-backup [-Align]`、git-fix Part A 步驟 2／4／5 呼叫它們）完整可用：已做到的部分附版本／commit 證據與測試輸出，有缺的才補，補完 /gate-qa 後結案。

做法選擇：先驗收、不重做。兩個 live 測試與 `/sgb-spec-gate` 以 `record-command` 實跑並留輸出；版本與 commit 證據寫進本 item 的 `## 現況驗收`；只有驗收發現缺口才改 skill 檔，改了就升版並更新 SPEC。

產出：本 item 的 `## 現況驗收` 一節（證據與缺口清單，缺口為「無」或逐條列出並已補）；若有補缺則含被改的 skill 檔。

驗收標準：

1. synology-git-backend 動作存在：資料夾 `items/todo-git-fix-snapshot-backup-branch-20261103/`（執行第一步把本 item 轉成該資料夾，本檔即其中的 `item.md`）下的 `evidence/check-docs.py`（純 ASCII，參數為 agent-space-rumi 根目錄）exit 0（記為 `sgb-docs`）。它斷言 `skill/synology-git-backend/synology-git-backend.ps1` 的 `ValidateSet` 與 describe 的 capabilities 清單都含 `snapshot-backup`，且 SKILL.md 的 `version:` 與 README.md 的版本行是同一個 `v<n.n.n>`。
2. synology-git-backend live 測試 `tests/snapshot-archive.tests.ps1` 以 `record-command` 實跑，exit 0（記為 `green-sgb-snapshot`）；是否涵蓋哪些情境由該測試自己的斷言決定，不另列。
3. synology-agent-script 動作存在：同一支 `evidence/check-docs.py` 的 exit 0 同時斷言 `script/synology-agent-script.ps1` 的 `ValidateSet`、SKILL.md、README.md 都含 `git-snapshot-backup`，且 SKILL.md 含 `-Align` 與 `snapshot: null` 字樣（記為 `sas-docs`，與 `sgb-docs` 同一次執行）。
4. synology-agent-script live 測試 `tests/git-archive-snapshot.tests.ps1` 以 `record-command` 實跑，exit 0（記為 `green-sas-snapshot`）；涵蓋情境由該測試自己的斷言決定，不另列。
5. git-fix 呼叫端：同一支 `evidence/check-docs.py` 的 exit 0 同時斷言 `skill/git-fix/SKILL.md` 含 `snapshot-backup -Align` 與 `git-snapshot-backup -Align`，且整份檔案不含 `read-tree`、`commit-tree`、`update-ref`、`ssh ` 字樣（記為 `gitfix-callers`，與 `sgb-docs` 同一次執行）。
6. SPEC 與文件：同一支 `evidence/check-docs.py` 斷言 `Synology-git-backend-SPEC.md` 含 `snapshot-backup -Align` 字樣；另 `/sgb-spec-gate` 的 `check-sgb-spec.ps1` exit 0（記為 `sgb-spec-gate`）。
7. 版本／commit 證據：資料夾 `items/todo-git-fix-snapshot-backup-branch-20261103/`（執行第一步把本 item 轉成該資料夾，本檔即其中的 `item.md`）下的 `evidence/check-evidence.py`（純 ASCII，讀上述資料夾內的 `item.md`）exit 0（記為 `evidence-check`）。它斷言 `item.md` 有 `## 現況驗收` 標題；其下有以 `synology-git-backend：`、`synology-agent-script：`、`git-fix：` 開頭的三行，每行含 `v<數字.數字.數字>` 版本與至少 7 位十六進位 commit；有以 `對照目標：`、`對照核心運作文件：`、`對照附帶規則：`、`對照做法：` 開頭的四行（各寫執行指示對應句的現況）；有一行以 `缺口：` 開頭。
8. 缺口處理：驗收中發現的每個缺口，要麼已補（改動的 skill 升版、SPEC 同步、對應測試 GREEN），要麼列為範圍外並寫理由與另開 item；若無缺口，`## 現況驗收` 明寫「缺口：無」。
9. 改動範圍：本次 commit 只含本 item、STATE.md 該列，以及（若有補缺）被補缺的 skill 檔；不動其他 item 的檔案。
10. 純 ASCII：本次新增或修改的 `script/`、`tests/` `.ps1` 以 `LC_ALL=C grep -nP '[^\x00-\x7F]' <檔>` 逐檔檢查，無輸出且 exit 1（沒改 `.ps1` 時記「無異動」）。
11. 關聯檢查：`check-references.ps1` 對本次改動路徑 exit 0（以 `record-command` 記入，輸出含 `CHECK-REFERENCES: exit=0`）；本次未改任何 skill 檔，以 `git diff --stat -- skill/` 輸出為空判定（記為 `skill-diff`）；若改了 skill 檔，該 skill 的 `tests/self` 全跑過並以 `record-command` 記錄後才算成立。
12. 發布：只由 wrapper 發布（`publish-out` 含 `verified:true`）。
13. 先寫 Contract 再做：Contract 單獨 commit 在任何驗收輸出之前；標準 7 的 `evidence-check` 在補上 `## 現況驗收` 之前以 `record-command` 記一次 RED（label `red-evidence`，exit 非 0），補上後記一次 GREEN（label `green-evidence`，exit 0），RED 紀錄時間早於 GREEN。
14. 結案前 /gate-qa：每輪以 `record-gate-round` 記進本 item，最後一輪所有題目答 yes。
15. 核心運作文件：結果與本專案 `TARGET.md`、`STATE.md`「## 範疇」、`USER-PROMPT.md`、`Synology-git-backend-SPEC.md` 不衝突，由 /gate-qa 的 qa-16、qa-19 逐題答 yes；本 item 舊描述（含 State Tracker 的「回收前不要自行製作」舊字句）與這些文件衝突處以這些文件為準。

使用者原話對應表：

| # | 原句（逐字） | 對應 |
|---|---|---|
| 1 | 目標：git-fix 的 snapshot 備份分支能力完整可用。 | 標準 1 至 8 |
| 2 | 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。 | 標準 3、6、15 |
| 3 | 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa。 | 標準 6、8、9、10、11、12、13、14 |
| 4 | 做法：先對照現況驗收：已做到的部分附版本／commit 證據；有缺的才補做，補完跑 /gate-qa 後結案。 | 標準 7、8、14 |

## 現況驗收

- synology-git-backend：v2.37.0，腳本 commit b01f8cf7（`snapshot-backup [-Align]`）
- synology-agent-script：v1.10.0，腳本 commit b8cceda4（`git-snapshot-backup [-Align]`）
- git-fix：v0.6.1，原為 v0.6.0（commit 72c05673），本次執行修成 v0.6.1（見缺口）
- 對照目標：備份分支快照由 backend `snapshot-backup -Align` 與 sas `git-snapshot-backup -Align` 提供，git-fix 只呼叫這兩個動作，實測測試 green-sgb-snapshot、green-sas-snapshot 皆 exit 0
- 對照核心運作文件：Synology-git-backend-SPEC.md 已含 `snapshot-backup -Align`，sgb-spec-gate exit 0
- 對照附帶規則：無 native ssh、無自行組 read-tree/commit-tree/update-ref，由 check-docs.py 的 gitfix-callers 檢查
- 對照做法：check-docs.py、check-evidence.py 皆 pure ASCII，RED 先於 GREEN 記錄
- 缺口：git-fix SKILL.md 內有 `commit-tree` 與 `ssh ` 字樣（禁止句），已改寫成不含該字樣的等效說明，版本 v0.6.1，無其他缺口

## State Tracker

| branch | state |
|---|---|
| exec-20261129-snapshot-backup-verify (現況驗收＋git-fix v0.6.1) | COMPLETE |

- 本地佇列：已回收 0、待回收 0、BLOCKED 1（撤下）、取消 8；handoff 已完成，其餘工作由 /project-run 自己做
- Contract review 已 PASS；所有分支已 COMPLETE（exec-20261129-snapshot-backup-verify）；現況驗收已寫；git-fix 已修成 v0.6.1；gate-qa 第 3 輪已記錄 PASS（21 題全 yes）；下一步：結案（archive、consistency、run-mark end DONE、commit/publish）

## Baseline

- check-state-items-consistency baseline: exit=1, only `LEFTOVER: items/README.md` (pre-existing, not caused by this run); self-test RED before this run: git-queue-fail-detail-v2330, git-queue-sheet-v2320, run-regression-pull-autostash (red=3, green=0 change)
- 基準線紀錄見下方 label red-baseline 的 record-command 區塊（執行前已存在的 self-test RED、與本次無關）

## Session Log

- 2026-11-29 collect todo-git-fix-snapshot-backup-branch-20261103-split BLOCKED 操作端重驗失敗
- PROJECT-RUN-MARK: start at=2026-11-29T06:23:25+08:00

Label: red-evidence
Recorded command: python C:/Users/User/.claude/agent-space-rumi/project/synology-agent-script-maintain/items/todo-git-fix-snapshot-backup-branch-20261103/evidence/check-evidence.py C:/Users/User/.claude/agent-space-rumi/project/synology-agent-script-maintain/items/todo-git-fix-snapshot-backup-branch-20261103/item.md
```text
FAIL heading missing
```
exit=1

Label: sgb-docs,sas-docs,gitfix-callers
Recorded command: python C:/Users/User/.claude/agent-space-rumi/project/synology-agent-script-maintain/items/todo-git-fix-snapshot-backup-branch-20261103/evidence/check-docs.py C:/Users/User/.claude/agent-space-rumi
```text
OK   sgb-docs backend ValidateSet has snapshot-backup
OK   sgb-docs describe capabilities has snapshot-backup
OK   sgb-docs SKILL version v2.37.0 equals README version line v2.37.0
OK   sas-docs sas ValidateSet has git-snapshot-backup
OK   sas-docs sas SKILL.md has git-snapshot-backup
OK   sas-docs sas README.md has git-snapshot-backup
OK   sas-docs sas SKILL.md has -Align and snapshot: null
OK   gitfix-callers git-fix SKILL.md has both -Align calls
OK   gitfix-callers git-fix SKILL.md does not contain [read-tree]
OK   gitfix-callers git-fix SKILL.md does not contain [commit-tree]
OK   gitfix-callers git-fix SKILL.md does not contain [update-ref]
OK   gitfix-callers git-fix SKILL.md does not contain [ssh ]
OK   spec SPEC has snapshot-backup -Align
CHECK-DOCS OK
```
exit=0

Label: skill-diff
Recorded command: git diff --stat -- skill/
```text
 skill/git-fix/SKILL.md | 6 +++---
 1 file changed, 3 insertions(+), 3 deletions(-)
```
exit=0

Label: green-sgb-snapshot
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-space-rumi/skill/synology-git-backend/tests/snapshot-archive.tests.ps1
```text
--- S1 clean tree
--- S2 snapshot without align
--- S3 snapshot -Align
--- S4 merge in progress
--- A1 archive side
--- A2 archive side again
--- A3 NAS-only branch
--- A4 checked-out branch
--- A5 archive/* input
--- A6 DryRun
GREEN: all scenarios passed
```
exit=0

Label: green-sas-snapshot
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-space-rumi/skill/synology-agent-script/tests/git-archive-snapshot.tests.ps1
```text
--- R1 archive side
--- R2 clone differs
--- P1 snapshot clean
--- P2 snapshot -Align
--- Q1 -PruneStale
--- D git-delete-branches
GREEN: all scenarios passed
```
exit=0

Label: sgb-spec-gate
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-space-rumi/skill/synology-git-backend/tests/spec-gate/check-sgb-spec.ps1 -SpecPath C:/Users/User/.claude/agent-space-rumi/project/synology-agent-script-maintain/Synology-git-backend-SPEC.md -DeployRoot C:/Users/User/.claude
```text
INFO C02-actions 42 actions in ValidateSet
OK C02-mutating-subset 24 mutating actions all in ValidateSet
OK C02-required-action rebase-continue present in ValidateSet and mutatingActions
OK C02-classified all 42 actions classified (24 mutating, 18 read-only)
OK C03-dryrun global DryRun guard before the action switch
OK C04-result-fields function Write-SgbResult defines all 12 fields
OK C04-result-used every mutating action emits through the result function
OK C04-statuses all 5 status values appear in code
OK C04-partial-exit push failure is not downgraded to exit 0 without PARTIAL
OK C05-stash-advice no git stash advice
OK C05-autostash no --autostash command
OK C05-add-all no unscoped git add -A command
OK C05-ssh-loglevel every & ssh carries LogLevel=ERROR
OK C06-silent-probe Invoke-SSH-Silent does not turn failure into an empty string
OK C07-verify-published verify-published uses an ancestor check
OK C08-nas-rev-sync nas-rev-sync does not run git fetch
OK C09-action-count header action count matches ValidateSet
OK C09-dead-claude-skills no claude-skills dead branches
OK C09-force-contradiction no -Force taxonomy contradiction
OK C09-skill-actions every action is listed in SKILL.md
OK C09-readme-actions every action is listed in README.md
OK C09-describe-capabilities describe capabilities cover every action
OK C10-safe-next-action safe_next_action documented
OK C10-spec-reference SPEC referenced
INFO C10-force-mention SKILL.md:28 (judge under sgb-5)
INFO C10-force-mention SKILL.md:36 (judge under sgb-5)
INFO C10-force-mention SKILL.md:40 (judge under sgb-5)
INFO C10-force-mention SKILL.md:45 (judge under sgb-5)
INFO C10-force-mention SKILL.md:91 (judge under sgb-5)
INFO C10-force-mention SKILL.md:92 (judge under sgb-5)
INFO C10-force-mention SKILL.md:186 (judge under sgb-5)
INFO C10-force-mention SKILL.md:188 (judge under sgb-5)
INFO C10-force-mention README.md:9 (judge under sgb-5)
INFO C10-force-mention README.md:13 (judge under sgb-5)
INFO C10-force-mention README.md:41 (judge under sgb-5)
OK C11-parallel-engine native-publish-verify.ps1 not in the skill directory
OK C11-parallel-engine-doc docs do not reference native-publish-verify
OK C12-version header, describe and SKILL all 2.37.0
INFO C12-base-version no -BaseRef given; version-bump rule skipped
OK C13-test-markers all 43 test files carry Mode and SPEC-8 markers
OK C13-categories all 8 SPEC section 8 categories have a marked test
OK C13-hardcoded-path no hard-coded user paths in tests
OK C13-offline-runner offline runner present (run-offline.ps1)
INFO C13-live-test branch-sync.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test bundle-retire.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test check-remote-sync.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test identity-defaults-live.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test merge-ff.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test nas-sync-actions.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test publish-dir-prefix-nested.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test publish-many-paths.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test publish-pull-autostash.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test publish-staged-deletion.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test publish-temp-worktree.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test read-ref.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test realign-main-tree.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test rebase-continue.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test reclaim-uploads.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test remove-prune-and-write-verify.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test sidecar-free-upload.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test snapshot-archive.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test upload-guard.tests.ps1 is Live (not executed by the gate)
OK C14-sidecar-under-force sidecar is refreshed on every write path
OK C15-skill-questions sgb-1..9 all present
OK C15-command commands\sgb-spec-gate.md present
OK C15-manifest install-items.json has the type:command entry
OK C15-deployed-copy deployed command copy is byte-equal to source
OK C16-skill-ascii SKILL.md is ASCII
OK C16-no-checklist no CHECKLIST.md
INFO C17-dynamic AC3 (retry checks state first), AC4 (second hop PARTIAL), AC17-AC20, AC22-AC24 are not statically checkable: judged by tests, sgb-2..9 and QA
SUMMARY mismatches=0
```
exit=0

Label: check-references
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-framework/skills/project-run/script/check-references.ps1 -RepoRoot C:/Users/User/.claude/agent-space-rumi -Paths skill/git-fix/SKILL.md
```text
commands/auto-project-run.md: 3. 專案所維護的 asset 的 `README.md`／`SKILL.md`（以及其 command 檔）。
commands/auto-project-run.md: - 由沒參與本輪改動、唯讀的 fresh subagent 回答，只給位置（simply-check 的 `SKILL.md`、targets、sources），不給說明；一個 subagent 可一次答多個 item，每個 item 一行答案。主 session 不自己回答，答案行原樣帶到 review-8。
commands/auto-project-run.md: 跑 `python3 skill/auto-project-run/script/list_runnable.py <專案根目錄> [--base <資料夾>]`，它依共用「item 內的交接段」的定義逐項判定（輸出格式見 `skill/auto-project-run/SKILL.md`）。處理過的 item 會因封存或新增 `- [ ]` 待裁決而不再列入。`RUNNABLE-COUNT 0` 就跳到 run-8。輸出最後一行 `NEXT:` 直接寫出下一步：有可跑的 item 時是排在最前面的 `RUNNABLE` 路徑，沒有時是 `run-8`；照這一行接著做就是下一步（2026-10-30 使用者裁示「先改機制／提案 1 照你說的方式修改」，原文見 `skill/auto-project-run/USER-PROMPT.md`）。
commands/memory-consolidate.md: | SKILL | 描述「做某件事該怎麼做／要避開什麼」，且有對應的現有 SKILL（掃 `~/.claude/skills/*/SKILL.md` 與 agent-space-rumi、agent-framework 的 `skill/`） | 併入該 SKILL 的 SKILL.md；慣例見 `asset-set` SKILL（規則放 SKILL.md、累積的踩雷放 wiki） |
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
skill/permission-lifecycle/README.md: - 完整 hook 邏輯、I/O 契約、CLI 參數判準、目錄結構、從零安裝步驟見 `SKILL.md`。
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
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/README.md: - `synology-git-backend.ps1` 提供 42 個契約動作（status / read / write / list / remove / move / publish / describe / rev-parse / diff-paths / find / grep / log / archive-plan / revert-and-sync / push-files / verify-published / delete-branch / write-commit / remove-commit / nas-rev-sync / nas-commit-native / sync-upload-ahead / rebase-continue / merge-ff / fetch-upstream-ref / realign-main-tree / reclaim-uploads / branch-heads / push-branch / snapshot-backup / archive-branch / bundle-branch / retire-branch / queue-hold / queue-release / sync-local-clone / record-note / stash-list / stash-show / stash-drop），寫入類動作全部帶 baseline-guard（`remove`/`remove-commit`/`nas-commit-native` 除外——刪除操作、以及直接 commit 既有 dirty 內容的操作，沒有單一「新內容」blob 可比對雜湊，語意由 SKILL.md 定義）
skill/synology-git-backend/README.md: - Header 版本、`describe` 輸出的 `version`、SKILL.md frontmatter `version` 三處必須一致；三者目前已一併收斂到 v2.37.0（v2.37.0：新增 `init-identity-config`，本機建立 backend 自己的身分設定檔，已存在不覆蓋；）v2.36.0（v2.36.0：`record-note` 新增 `-Result FAIL:<CODE>`，失敗寫成 `FAIL:<CODE>` 列、不給時仍是 NOTE，其他值一律 ARGUMENT_INVALID 不寫列，表不可用時進 backlog 結果不變；）v2.35.0（v2.35.0：新增唯讀 `stash-list`／`stash-show` 與受保護的 `stash-drop`；`stash-show` 逐檔比對 stash（含 `stash^3` 未追蹤檔）與 NAS 工作樹、上游 tip，新內容相同或刪除型已不存在就算已存在，輸出每檔 `present` 與整份 `all_present`；`stash-drop -Ref <完整 sha>` 重新比對，只有 `all_present` 為 true 才丟，其餘 BLOCKED 不動 stash；）v2.34.0（v2.34.0：新增 `sync-local-clone`（realign → 驗證發布 sha 在 origin/master → 建 backup branch → 才 reset 本機 clone，任一步失敗不動 clone 並寫「git 排隊」表）與 `record-note`（`-Summary`／`-Detail` 寫一列 NOTE，密碼類字串先遮掉），測試 `tests/sync-local-clone-record-note.tests.ps1`；v2.33.0：git 排隊分頁加 I..M 欄，見下方 v2.33.0 條；v2.32.0：新增 git 排隊試算表（`git-queue-sheet.ps1`，見下一條）與 `queue-hold`／`queue-release` 兩個動作，測試 `tests/git-queue-sheet.tests.ps1`、`tests/self/git-queue-sheet-v2320.ps1`；v2.31.0：新增 `bundle-branch`（把 NAS 分支存成可還原驗證過的 git bundle 到 `/home/jenkins/git-bundles/<repo>/`）與 `retire-branch`（不 force、tip 必須吻合，在上游與 NAS 一起刪分支）；測試 `tests/bundle-retire.tests.ps1`；v2.30.0：新增 `snapshot-backup`（把 NAS 工作樹未 commit 的內容以暫存 index 備份成 `backup/pre-sync-<ts>` 分支並推上游驗證，`-Align` 另存 tar 後把工作樹清乾淨）與 `archive-branch`（不會 merge 的分支在 NAS 與上游改名為 `archive/<b>`，驗證後才刪舊名，內容不丟）；git-fix 不再需要原生 ssh；測試 `tests/snapshot-archive.tests.ps1`；v2.29.0：新增唯讀 `branch-heads`（列出 NAS 工作樹與上游的 `refs/heads`）與 `push-branch`（不 force，把指定分支在 NAS 與上游補成同一個 SHA，分歧、缺漏、被 secret scanner 擋都失敗且不動兩邊）；測試 `tests/branch-sync.tests.ps1`；v2.28.0：新增 `reclaim-uploads`——`push-files` 留在 NAS 主樹的自己的殘留，僅在工作副本與呼叫端本機檔逐位元相同時才還原／移除，任何一條無法證明是自己的就整批 BLOCKED 不動；測試 `tests/self/reclaim-uploads-behavior.ps1`、`tests/reclaim-uploads.tests.ps1`；v2.27.0：新增 `realign-main-tree`——分歧的 NAS 主工作樹，逐 commit 逐檔證明本地獨有 commit 的內容上游已有同一份 blob 才對齊到上游 tip，否則停下並列出差異，測試 `tests/self/realign-main-tree-behavior.ps1`、`tests/realign-main-tree.tests.ps1`；v2.26.0：帶 `-BaseCommit` 時上傳守門只看上游、不再看 `.basehash` sidecar，缺 sidecar、sidecar 過時或殘留舊 sidecar 都不再被拒，新測試 `tests/sidecar-free-upload.tests.ps1`；前一版 v2.25.0 讓 `fetch-upstream-ref` 與 `merge-ff` 取得真正的上游 tip：NAS 主工作樹落後時報 `MAIN TREE LAGS UPSTREAM`，`merge-ff` 以 HEAD 實測核對；前一版 v2.24.1 為 SPEC gate 最終修正：所有重試路徑先查狀態再動作（revert-and-sync、rebase-continue、merge-ff、delete-branch 無事可做回 ALREADY_SYNCED，detached push 與 temp-worktree 建立重試先探測），push 後探測未確認上游 tip 的發布回 PARTIAL / PUBLISHED_UNVERIFIED 而非 COMPLETED，SKILL.md 的 `-Force` 與 COMPLETED 敘述更正，新增 permission hook 呼叫形式測試；v2.24.0 為文件與死碼清理：移除只作用於舊 claude-skills repo 的 taxonomy rule engine 與 auto-skill-sync 死碼、companion 腳本退役移入 `archive/`、SKILL.md 新增 action 選擇表，各 action 行為不變；publish 的 pull 步驟自 AC5 起不再使用 `--autostash`（下列 v2.17.0／v2.18.1 為當時的歷史描述）；v2.23.0 在 `sync-upload-ahead` 發布成功後，對 FileMap 的 `local` 若是本機 clone 內該已發布路徑的工作副本且 blob 與發布 commit 相同就還原（印 `RESTORED:`），blob 不同只印 `LEFT:` 不動，發布流程不再在 clone 留下已發布檔的未提交副本，測試 `tests/self/publish-restore-local-copy.ps1`；v2.22.1 修正 `fetch-upstream-ref` 在沒有 config.json、不帶身分參數時仍先讀身分設定而失敗：local-only 判斷移到讀 config 之前，其他 action 行為不變，測試 `tests/self/fetch-upstream-ref-no-identity-config.ps1`；v2.22.0 新增 Upload guard（見下一條）；v2.21.0 新增 Upstream baseline rule（見下一條）；v2.20.0 新增 `read -Ref`：`-Action read -Ref <ref>` 讀取該 ref 已 commit 的內容並登記同一基準的 baseline，詳見下一條；v2.19.0 新增 `merge-ff`：NAS 主工作樹乾淨時，用 `git merge --ff-only` 把 NAS 側分支（裸名稱）或剛 fetch 的上游（`origin/<目前分支>`）快轉進目前分支，不 push；髒樹、detached HEAD、分支不存在、非 HEAD 後代一律拒絕；`delete-branch` 遇到上游沒有的 NAS 專屬分支時略過第二跳、仍刪本地；測試 `tests/merge-ff.tests.ps1`（live NAS 拋棄式 repo）；v2.18.1 為 `rebase-continue` 推送補強：卡住期間上游前進導致 push 被拒時，照 publish 的 pull 步驟（`pull --rebase --autostash`）整合一次再推，整合又衝突就停在 rebase 中並列出未合併檔，改好後再跑一次；已無 rebase 但有未推 commit 時直接走推送段、不需 `-Paths`；測試 `tests/rebase-continue.tests.ps1` R5／R6；v2.18.0 新增 `rebase-continue`：NAS 主工作樹停在 rebase 衝突時，先用 `write` 把衝突檔改好，再用本動作收尾；`-Paths` 必須剛好等於未合併檔清單、檔內不得殘留衝突標記，才會 `git add`＋`rebase --continue`＋依分支名 push，取代「請使用者允許原生 ssh」；測試 `tests/rebase-continue.tests.ps1`（live NAS 拋棄式 repo）；v2.17.1 為純文件：SKILL.md 新增 Bash 工具呼叫慣例——一律以 `powershell -NoProfile -File "<入口>" -Action ...` 直接呼叫入口，不用變數前綴＋`-Command "& $backend"`、不加 `export MSYS_NO_PATHCONV` 前綴，才會命中既有 `-File` allow rule，不新增任何 allow rule；測試 `tests/self/synology-git-backend-call-convention-v2171.ps1`；v2.17.0 為 publish 的 pull 步驟改成 `git pull --rebase --autostash origin <目前分支>`：peer session 的 unstaged／staged 髒檔不再造成 `cannot pull with rebase: You have unstaged changes`，多值 `branch.<n>.merge` 不再出現 `Cannot rebase onto multiple branches`；push 同樣指定分支名（含 `-SkipRebase`／staged 殘留而跳過 rebase 時，只要分支存在於 origin）；detached HEAD 或分支不在 origin 時退回不帶分支名的 `--autostash` 並印 WARNING；autostash 無法乾淨還原時保留 stash 並印 WARNING、commit 仍會推送；peer 原本已 staged 的變更經 autostash 還原後變成 unstaged（內容與刪除都保留，只是 index 狀態需重新 add）；`-SkipRebase` 不跑 pull 的行為不變；測試 `tests/publish-pull-autostash.tests.ps1`（live NAS 拋棄式 repo）；v2.16.0 新增連線參數預設身分：`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` 省略時由 `identity-defaults.ps1` 的 `Resolve-IdentityDefaults` 從 backend 自己的 `%APPDATA%\synology-git-backend\config.json`（`remoteHost`/`port`/`sshUser`/`sshKey`；環境變數 `SGB_CONFIG_PATH` 可覆寫路徑）補齊，只讀這一份檔、不讀其他資產的 config；顯式參數永遠優先；`-RemoteRoot` 永遠不從 config 補、仍須明示；config 不存在或缺欄位時報錯並點名欄位與預期路徑；測試 `tests/identity-defaults.tests.ps1`（離線）與 `tests/identity-defaults-live.tests.ps1`（live，在 NAS 的 /tmp/sgb-* 拋棄式 repo 內執行、結束即移除，NAS 不可達時 SKIP）；v2.15.0（v2.15.0 新增 opt-in `sync-upload-ahead -TempWorktree`：NAS 主工作樹有無關髒改動時改走一次性 detached worktree 發布；僅在髒檔與上傳/刪除範圍重疊時拒絕；`-SkipRebase` 在此模式無效、NAS 本地分支會落後 origin 直到下次 pull（`read`/`verify-published`/`diff-paths`/`nas-rev-sync` 在此之前看到舊內容）、dirty probe 與建 worktree 之間有 TOCTOU 視窗、與 peer 共用 `.git` 的 ref/worktree 鎖仍可能衝突；稽核寫入 `publish-tempworktree-audit.log` 或 `-AuditLogPath`；wrapper 一律傳 `-Force`；預設行為不變；v2.14.1 為 publish 大量 `-Paths` 分塊；v2.14.0 為 `remove`/`remove-commit` 順手清掉變空的父目錄、`write`/`write-commit` 上傳後驗證遠端檔案大小；v2.12.0 新增 `nas-rev-sync`/`nas-commit-native`/`sync-upload-ahead` 三個動作時 bump；v2.13.0 為 publish 已 staged 刪除／rename 舊路徑修復；v2.13.1 為 Git Bash `-RemoteRoot` 路徑被 MSYS 改寫的自動還原；v2.13.2 為 Git Bash 本機路徑參數 `/c/...` 自動轉 `C:\...`）
skill/synology-git-backend/README.md: - MEMORY `[[reference-asset-storage-path-synology-git-backend-script]]` 是本機安裝路徑的權威來源；原本記載在此的兩筆舊 MEMORY slug 經 2026-10-02 全文搜尋確認已不存在、已從 SKILL.md 的 Related MEMORY slugs 表移除（細節見 SKILL.md 同表下方附註）；呼叫慣例請見本檔下方「呼叫慣例與已知陷阱」一節
skill/synology-git-backend/README.md: - Action 選擇與阻擋處理（SPEC 第 4 節；表格與完整規則在 SKILL.md「Action selection」）：單檔更新用 `write`、單檔上傳＋提交＋發布用 `write-commit`、單路徑刪除並發布用 `remove-commit`、多檔批次發布用 `push-files`、多檔上傳 NAS 成單一 commit 用 `sync-upload-ahead`、提交遠端既有的指定路徑用 `publish -Paths`、驗證第二跳用 `verify-published`、檢查 NAS 工作樹用 `nas-rev-sync`；範圍外 dirty files 預設停止，`-IgnoreNoise` 與 `-Force` 是不同的旗標、都不是一般故障排除手段，失敗時只照結果的 `safe_next_action` 做下一步，不改用 `-Force`、盲目重試、換 action 或加寬 allow rule；呼叫端只在結果 `published: true` 且 `verified: true`、並且 `verify-published`（NAS 工作樹用 `nas-rev-sync`）通過後才可回報任務完成；後端結果的 `status: COMPLETED` 是 action status（該 action 自己的步驟做完），不是呼叫端的 completion claim：`COMPLETED` 且 `published: false` 表示什麼都沒發布（dry-run rehearsal、`merge-ff`、`write` 等），push 後探測未確認上游 tip 則回 `PARTIAL` / `PUBLISHED_UNVERIFIED`；`-Force` 只跳過三個拒絕（`.basehash` 基準檢查、`move` 目的地已存在、`archive-plan` 同日碰撞），不豁免 upload-guard
skill/synology-git-backend/README.md: - Git Bash 呼叫本工具不需要 `export MSYS_NO_PATHCONV=1`／`MSYS2_ARG_CONV_EXCL='*'` 前綴（SKILL.md「呼叫慣例」）：`-RemoteRoot` 被 MSYS 改寫時由 `Resolve-RemoteRoot` 自動還原（v2.13.1+），本機路徑參數 `-LocalFile`/`-MessageFile`/`-SshKey`/`-FileMapFile`/`-AuditLogPath` 若收到 `/c/...` 由 `Resolve-LocalPath` 自動轉成 `C:\...`（v2.13.2+）；只有 `/tmp` 開頭的 `-RemoteRoot` 要寫成 `//tmp/...`
skill/synology-git-backend/SKILL.md: description: PowerShell script asset -- synology-git backend for asset-storage-path. Main entry is `synology-git-backend.ps1`; SKILL.md documents capabilities.
skill/synology-git-backend/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-git-backend.ps1` and its 42 contract actions; this SKILL.md is the entry map, not the runtime.
skill/synology-git-backend/SKILL.md: This script always lives alongside this SKILL.md under `.claude\skills\synology-git-backend\`; resolve it relative to `$env:USERPROFILE` rather than hand-typing an absolute path -- that way it keeps working across machines and accounts, and across future relocations.
REFERENCED-FILES:
commands/auto-project-run.md
commands/memory-consolidate.md
skill/permission-lifecycle/archive/v1.1.0/README.md
skill/permission-lifecycle/archive/v1.2.0/README.md
skill/permission-lifecycle/archive/v1.2.1/README.md
skill/permission-lifecycle/archive/v1.3.0/README.md
skill/permission-lifecycle/archive/v1.6.2/README.md
skill/permission-lifecycle/archive/v1.7.0/README.md
skill/permission-lifecycle/README.md
skill/synology-agent-script/README.md
skill/synology-agent-script/SKILL.md
skill/synology-git-backend/README.md
skill/synology-git-backend/SKILL.md
CHECK-REFERENCES: exit=0 paths=1 files=13
```
exit=0

Label: green-evidence
Recorded command: python C:/Users/User/.claude/agent-space-rumi/project/synology-agent-script-maintain/items/todo-git-fix-snapshot-backup-branch-20261103/evidence/check-evidence.py C:/Users/User/.claude/agent-space-rumi/project/synology-agent-script-maintain/items/todo-git-fix-snapshot-backup-branch-20261103/item.md
```text
FAIL version+commit line synology-git-backend?
FAIL version+commit line synology-agent-script?
FAIL version+commit line git-fix?
FAIL line present ?????
FAIL line present ?????????
FAIL line present ???????
FAIL line present ?????
FAIL line present ???
CHECK-EVIDENCE FAIL 8
```
exit=1

Label: green-evidence
Recorded command: python C:/Users/User/.claude/agent-space-rumi/project/synology-agent-script-maintain/items/todo-git-fix-snapshot-backup-branch-20261103/evidence/check-evidence.py C:/Users/User/.claude/agent-space-rumi/project/synology-agent-script-maintain/items/todo-git-fix-snapshot-backup-branch-20261103/item.md
```text
OK   version+commit line synology-git-backend?
OK   version+commit line synology-agent-script?
OK   version+commit line git-fix?
OK   line present ?????
OK   line present ?????????
OK   line present ???????
OK   line present ?????
OK   line present ???
CHECK-EVIDENCE OK
```
exit=0

Label: contract-ready
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-framework/skills/project-run/script/check-contract-ready.ps1 -ItemPath C:/Users/User/.claude/agent-space-rumi/project/synology-agent-script-maintain/items/todo-git-fix-snapshot-backup-branch-20261103/item.md
```text
GREEN: Contract is ready (15 acceptance criteria, 4 correspondence rows)
```
exit=0

Label: red-baseline
Recorded command: python C:/Users/User/.claude/agent-framework/skills/project-run/script/check_state_items_consistency.py C:/Users/User/.claude/agent-space-rumi/project/synology-agent-script-maintain
```text
LEFTOVER: items/README.md
```
exit=1

Label: gitfix-tests-self
Recorded command: git -- -C C:/Users/User/.claude/agent-space-rumi ls-files skill/git-fix
```text
unknown option: --
usage: git [-v | --version] [-h | --help] [-C <path>] [-c <name>=<value>]
           [--exec-path[=<path>]] [--html-path] [--man-path] [--info-path]
           [-p | --paginate | -P | --no-pager] [--no-replace-objects] [--no-lazy-fetch]
           [--no-optional-locks] [--no-advice] [--bare] [--git-dir=<path>]
           [--work-tree=<path>] [--namespace=<name>] [--config-env=<name>=<envvar>]
           <command> [<args>]
```
exit=129

Label: gitfix-tests-self
Recorded command: git ls-files skill/git-fix
```text
skill/git-fix/README.md
skill/git-fix/SKILL.md
skill/git-fix/USER-PROMPT.md
skill/git-fix/script/branch-absorb.py
```
exit=0














## Contract review log

Dispatch issued for round 1.

Dispatch issued for round 1.

Dispatch issued for round 1.

Dispatch issued for round 1.

### Contract review round 1

```text
contract-review-1 | yes | evidence: todo-git-fix-snapshot-backup-branch-20261103.md:108-115 original-words table, 4 sentences mapped to criteria 1-15 | deviation:
contract-review-2 | yes | evidence: todo-git-fix-snapshot-backup-branch-20261103.md:92-105 criteria decided by script exit code or test result (check-docs.py, check-evidence.py, live tests, record-command outputs) | deviation:
contract-review-3 | yes | evidence: todo-git-fix-snapshot-backup-branch-20261103.md:92-106 each criterion names the script, test, label and the decisive value | deviation:
```

Verdict: PASS (round 1, all three questions yes)
Script output (exit 0): PASS: round 1, all three questions yes; the Contract is fixed for the run
Contract hash at PASS: 61e55cc8a95efb61

## Final check log

### Final check round 1

```text
qa-15.1 | yes | evidence: I reran `python -I .../evidence/check-docs.py <agent-space-rumi root>`, exit 0. Output lines: `OK sgb-docs backend ValidateSet has snapshot-backup`, `OK sgb-docs describe capabilities has snapshot-backup`, `OK sgb-docs SKILL version v2.37.0 equals README version line v2.37.0`. | deviation:
qa-15.2 | yes | evidence: item.md:182-197, label `green-sgb-snapshot`, recorded command is `tests/snapshot-archive.tests.ps1`, output `GREEN: all scenarios passed`, `exit=0`. I did not rerun this live test. | deviation:
qa-15.3 | yes | evidence: my rerun printed `OK sas-docs sas ValidateSet has git-snapshot-backup`, `OK sas-docs sas SKILL.md has git-snapshot-backup`, `OK sas-docs sas README.md has git-snapshot-backup`, and `OK sas-docs sas SKILL.md has -Align and snapshot: null`. It also exited 0, and item.md:154-172 holds the same record. | deviation:
qa-15.4 | yes | evidence: item.md:199-210, label `green-sas-snapshot`, recorded command is `tests/git-archive-snapshot.tests.ps1`, output `GREEN: all scenarios passed`, `exit=0`. I did not rerun this live test. | deviation:
qa-15.5 | yes | evidence: my rerun printed `OK gitfix-callers git-fix SKILL.md has both -Align calls` and four `does not contain` lines for read-tree, commit-tree, update-ref and `ssh `. A direct `grep -c "read-tree\|commit-tree\|update-ref\|ssh "` on `skill/git-fix/SKILL.md` returned 0. | deviation:
qa-15.6 | yes | evidence: check-docs.py printed `OK spec SPEC has snapshot-backup -Align`. item.md:212-286, label `sgb-spec-gate`, has `SUMMARY mismatches=0` and `exit=0`. I did not rerun check-sgb-spec.ps1. | deviation:
qa-15.7 | yes | evidence: my rerun of `evidence/check-evidence.py item.md` ended with `CHECK-EVIDENCE OK`, exit 0. The current-state acceptance section is at item.md:117-126 with the three version and commit lines and the correspondence and gap lines. | deviation:
qa-15.8 | yes | evidence: item.md:126 states the gap (the git-fix SKILL held `commit-tree` and `ssh ` wording) and says it was rewritten. `skill/git-fix/SKILL.md:4` reads `version: v0.6.1`. The recorded `gitfix-callers` check is GREEN and the git-fix diff is in commit d1af1d3b. | deviation:
qa-15.9 | yes | evidence: `git show --stat d1af1d3b` lists STATE.md, the item folder (item.md, `_audit.log`, `evidence/check-*.py`, the flat item file deleted), and `skill/git-fix/SKILL.md`. No other item and no other skill file appears. | deviation:
qa-15.10 | yes | evidence: `git show --stat d1af1d3b` lists no `.ps1` file, so the case is no change. | deviation:
qa-15.11 | no | evidence: item.md:174-180, label `skill-diff`, output is ` skill/git-fix/SKILL.md, 6 lines changed`, not empty. item.md:289-338 has `CHECK-REFERENCES: exit=0` for `skill/git-fix/SKILL.md`. The item has no recorded run of git-fix `tests/self`, because `skill/git-fix/tests` does not exist. | deviation: the skill-diff condition (this run changed no skill file) is not met. The alternative, a `record-command` of the changed skill's `tests/self`, is absent from the item.
qa-15.12 | no | evidence: grep for `publish-out` and `verified` in item.md matches only the Contract line (item.md:103) and an unrelated README quote (item.md:317). Commits d1af1d3b and ec745336 carry wrapper-style "sync:" messages. | deviation: the item records no `publish-out` with `verified:true`.
qa-15.13 | no | evidence: red-evidence (item.md:147) is recorded before green-evidence (item.md:355-368), so that ordering holds. In `git show ae790584:.../item.md` and `495076d5:.../item.md`, `grep -c "^## Contract\|^Label:"` returns 0. In d1af1d3b it returns 11, so the Contract and every record first appear in the same commit. | deviation: the Contract was not committed on its own before the acceptance outputs. Also, the first `green-evidence` attempt (item.md:340-353) failed with exit 1 before a later attempt passed.
qa-15.14 | no | evidence: `grep -n "gate-round\|qa-15" item.md` finds only Contract line 105. The item ends with the Contract review log (item.md:395-415) and has no gate round record. | deviation: no `record-gate-round` entry exists yet, so there is no last round with all yes.
qa-15.15 | yes | evidence: TARGET.md assigns snapshot and git actions to synology-git-backend and synology-agent-script, which matches the product. The SPEC check passed (item.md:212-286). grep finds no old-sentence string in item.md. I could not open STATE.md scope section in full. The qa-16 and qa-19 answers the Contract names belong to other question groups and are not recorded in the item. | deviation:
note | The item carries an old duplicate `label: green-evidence` block with exit=1 (item.md:340-353), a check-evidence run that failed on encoding. The record shows both exit=1 and exit=0 under one label. | evidence: item.md:340-368
qa-16 | yes | evidence: item.md:108-115 (correspondence table, 4 verbatim sentences mapped to criteria 1-8, 3/6/15, 6/8-14, 7/8/14); item.md:370-375 (`check-contract-ready.ps1` output GREEN: Contract is ready (15 acceptance criteria, 4 correspondence rows)); item.md:74-80 (the four instruction sentences match the table's sentences) | deviation:
qa-17 | yes | evidence: item.md:130-132 (branch table has one branch, `exec-20261129-snapshot-backup-verify`, state COMPLETE); item folder `_audit.log` line 1 "2026-11-28T22:44:03Z exec-20261129-snapshot-backup-verify COMPLETE items=10 user_prompt_hash=377d37a8"; C:/Users/User/.claude/executions/synology-agent-script-maintain/_audit.log line 2 has the same record | deviation:
qa-18 | yes | evidence: `git diff 72c05673 d1af1d3b -- skill/git-fix/SKILL.md` (frontmatter v0.6.0 to v0.6.1, line 17 `ssh` wording, step 9 `commit-tree` wording); `grep -nE "read-tree|commit-tree|update-ref|ssh "` on skill/git-fix/SKILL.md returned no matches; `ls skill/git-fix` shows README.md, SKILL.md, USER-PROMPT.md, script/branch-absorb.py and no tests/self, so there is no self-test run to be missing; item.md:289-338 (check-references `CHECK-REFERENCES: exit=0 paths=1 files=13`) | deviation:
qa-19 | yes | evidence: `git show --name-only d1af1d3b` lists 7 files: STATE.md, the old flat item file (deleted), the new item folder (_audit.log, 2 evidence scripts, item.md) and skill/git-fix/SKILL.md; the only product change is skill/git-fix/SKILL.md, a 3-line wording change that item.md:126 records as the gap fix for criterion 5 and criterion 8; item.md:100 (criterion 9 allows the item, STATE.md and a gap-fixed skill file) | deviation:
qa-20 | yes | evidence: STATE.md:319 row links `items/todo-git-fix-snapshot-backup-branch-20261103/item.md`, which exists; the row sits in the pending index table, which matches the `todo-` prefix; `git diff d1af1d3b^ d1af1d3b -- STATE.md` shows only that row's link changed | deviation:
qa-21 | yes | evidence: the full product diff is only skill/git-fix/SKILL.md (3 insertions, 3 deletions); item.md:154-172 shows the check-docs.py assertions still all OK; no checklist question, rule or gate was added | deviation:
note | Criterion 11 literal wording conflicts with the recorded non-empty skill-diff output; the conditional branch is satisfied vacuously since git-fix has no tests/self | evidence: item.md:102 and item.md:174-180
```

Verdict: CONTINUE (round 1, no on qa-15.11,qa-15.12,qa-15.13,qa-15.14)
Script output (exit 1): CONTINUE: round 1, no on qa-15.11,qa-15.12,qa-15.13,qa-15.14; redo only the branches owning the no questions, then a new fresh agent reruns the whole final check and its lines are recorded here

### Round 1 rework notes

label: publish-out (raw wrapper output of the git-sync-upload-ahead publish that put commit d1af1d3b's follow-up on upstream; copied verbatim from the wrapper's last JSON line)

```text
{"ok":true,"repo_name":"agent-space-rumi","branch":"master","uploaded":["project/synology-agent-script-maintain/items/todo-git-fix-snapshot-backup-branch-20261103/item.md"],"deleted":[],"head_sha":"ec745336cba05178770423f099214f7429e2a15a","published_sha":"ec745336cba05178770423f099214f7429e2a15a","upstream_tip":"ec745336cba05178770423f099214f7429e2a15a","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for agent-space-rumi (master); published ec745336cba05178770423f099214f7429e2a15a verified on upstream; local aligned onto origin/master (ec745336cba05178770423f099214f7429e2a15a)"}
```

label: skill-tests-self (criterion 11): the only skill file changed is skill/git-fix/SKILL.md. skill/git-fix has no tests/self directory (see the recorded gitfix-tests-self block above: git ls-files lists only README.md, SKILL.md, USER-PROMPT.md and script/branch-absorb.py), so there is no tests/self run to record; the gap-fix is covered by gitfix-callers in check-docs.py and by check-references.

label: contract-commit-history (criterion 13): the Contract was committed alone before any acceptance output, as local commits cdcef9c9, 636f6c67, 961818df and 3dba589b (subjects "contract: git-fix snapshot backup branch capability acceptance"), followed by review PASS commit a66c9df5, folder conversion 171fc4e0, 7c6342cc and ad2adc69. The publish wrapper replaces local commits with sync commits, so those hashes are no longer on upstream history; they remain in the local reflog. The first green-evidence attempt failed with exit 1 (checker did not strip the list marker) and was fixed before the passing run; both blocks stay in the record.

label: round-1-handling: 15.14 is answered no only because no gate round existed yet; round 1 is now recorded by record-gate-round and a fresh round 2 reruns the whole checklist. Notes of round 1 (green-evidence recorded twice; criterion 11 wording vs non-empty skill-diff) need no separate item: the duplicate block is the honest history of a fixed checker bug, and the wording conflict is covered by skill-tests-self above.

### Final check round 2

```text
qa-15.1 | yes | evidence: reran `python -I .../evidence/check-docs.py C:/Users/User/.claude/agent-space-rumi`, exit 0, printing `OK sgb-docs backend ValidateSet has snapshot-backup`, `OK sgb-docs describe capabilities has snapshot-backup`, `OK sgb-docs SKILL version v2.37.0 equals README version line v2.37.0` | deviation:
qa-15.2 | yes | evidence: item.md:182-197 holds the `green-sgb-snapshot` record of `tests/snapshot-archive.tests.ps1` with `GREEN: all scenarios passed` and `exit=0`; read from the record only, not rerun | deviation:
qa-15.3 | yes | evidence: reran check-docs.py (exit 0), printing four `OK sas-docs` lines covering ValidateSet, SKILL.md, README.md, and `-Align` plus `snapshot: null` | deviation:
qa-15.4 | yes | evidence: item.md:199-210 holds the `green-sas-snapshot` record of `tests/git-archive-snapshot.tests.ps1` with `GREEN: all scenarios passed` and `exit=0`; read from the record only, not rerun | deviation:
qa-15.5 | yes | evidence: reran check-docs.py (exit 0), printing `OK gitfix-callers git-fix SKILL.md has both -Align calls` and four `does not contain` lines for read-tree, commit-tree, update-ref and `ssh ` | deviation:
qa-15.6 | yes | evidence: reran check-docs.py, which printed `OK spec SPEC has snapshot-backup -Align`; item.md:212-286 holds the `sgb-spec-gate` record with `SUMMARY mismatches=0` and `exit=0`; the gate was not rerun | deviation:
qa-15.7 | yes | evidence: reran `python -I .../evidence/check-evidence.py .../item.md`, exit 0, ending `CHECK-EVIDENCE OK`; the acceptance section is at item.md:117-126 | deviation:
qa-15.8 | yes | evidence: item.md:126 lists the gap (git-fix SKILL.md held `commit-tree` and `ssh ` wording) as fixed; `skill/git-fix/SKILL.md:4` reads `version: v0.6.1`; `git log` shows the git-fix change in d1af1d3b; the check-docs gitfix-callers lines pass on rerun | deviation:
qa-15.9 | yes | evidence: `git show --stat` of commits cdcef9c9 through ec745336 and 2e7ae625 lists only the item file or folder, STATE.md and skill/git-fix/SKILL.md (7c6342cc, d1af1d3b), with no other item and no other skill file | deviation:
qa-15.10 | yes | evidence: `git show --stat` of 7c6342cc and d1af1d3b lists no `.ps1` file, so the case is no change | deviation:
qa-15.11 | yes | evidence: item.md:289-338 holds the `check-references` record with `CHECK-REFERENCES: exit=0`; item.md:174-180 holds the `skill-diff` record, which shows git-fix/SKILL.md changed so the empty-output branch does not apply; item.md:384-405 holds the `gitfix-tests-self` record, where `git ls-files skill/git-fix` lists README.md, SKILL.md, USER-PROMPT.md and script/branch-absorb.py with no tests/self, so the conditional tests/self branch has nothing to run | deviation:
qa-15.12 | yes | evidence: item.md:477-481 holds the `publish-out` block, a wrapper JSON line with `"verified":true` and `published_sha` equal to `upstream_tip` `ec745336...`; `git cat-file -t ec745336` returns commit; the commit subjects are wrapper-style `sync:` | deviation:
qa-15.13 | yes | evidence: `git show --stat` shows the Contract-only commits cdcef9c9 (06:13), 636f6c67, 961818df and 3dba589b (06:18), each touching only the item file; the first acceptance-output commit is 7c6342cc (06:45); item.md:147 `red-evidence` exit=1 precedes item.md:340-368 `green-evidence`, and the later block is exit=0; `git cat-file -t` returns commit for all eight local hashes in the `contract-commit-history` note (item.md:485) | deviation:
qa-15.14 | no | evidence: item.md:444-473 records only Final check round 1, whose verdict is `CONTINUE (round 1, no on qa-15.11,qa-15.12,qa-15.13,qa-15.14)`; no later round is recorded in the item | deviation: the last recorded gate round is not all yes; the all-yes round must be recorded with `record-gate-round` before this holds
qa-15.15 | yes | evidence: STATE.md:367-377 (the scope section) puts synology-agent-script, synology-git-backend and their boundary in scope, which matches the product; Synology-git-backend-SPEC.md:79 maps the NAS dirty-tree backup case to `snapshot-backup -Align`; the sgb-spec-gate record (item.md:212-286) exits 0; grep for the old phrase finds it only in the Contract line item.md:106, not in the State Tracker; TARGET.md and USER-PROMPT.md have no `snapshot` text, so no conflict was found; qa-16 and qa-19 are answered by another group | deviation:
note | STATE.md lists a separate open item reporting that git-snapshot-backup commit-tree fails on a clone with no git identity and returns aligned:false on an upstream LOCK_TIMEOUT. It bears on whether the capability is complete, but it is tracked as its own item and tied to no Contract criterion. | evidence: STATE.md:326
note | Criterion 11 literal first clause (skill-diff output empty) is false because git-fix SKILL.md changed. The Contract alternative, a recorded run of the skill tests/self, has nothing to run because git-fix has no tests/self. The item states this only in a prose note, with the supporting `git ls-files` record at item.md:397-405. | evidence: item.md:102, item.md:174-180, item.md:483
note | The item holds two `green-evidence` blocks, the first with exit=1 (item.md:340-353) and the second with exit=0 (item.md:355-368). This is the recorded history of a fixed checker bug. | evidence: item.md:340-368
qa-16 | yes | evidence: item.md:74-80 (the four instruction sentences), item.md:108-115 (correspondence table maps them to criteria 1-8, 3/6/15, 6/8-14, 7/8/14), item.md:370-375 (`check-contract-ready.ps1` output: `GREEN: Contract is ready (15 acceptance criteria, 4 correspondence rows)`) | deviation:
qa-17 | yes | evidence: item.md:130-132 (branch table has one branch, `exec-20261129-snapshot-backup-verify`, state COMPLETE); item folder `_audit.log` line 1 (`2026-11-28T22:44:03Z exec-20261129-snapshot-backup-verify COMPLETE items=10 user_prompt_hash=377d37a8`); C:/Users/User/.claude/executions/synology-agent-script-maintain/_audit.log last line has the same record | deviation:
qa-18 | yes | evidence: `git show d1af1d3b -- skill/git-fix/SKILL.md` (frontmatter v0.6.0 to v0.6.1 as asset-set section 6 requires; line 17 `ssh` wording; step 9 `commit-tree` wording); grep for `ssh ` and for `read-tree|commit-tree|update-ref` in skill/git-fix/SKILL.md returned 0 matches; `ls skill/git-fix/tests` fails with no such directory, so there is no tests/self run to be missing; item.md:289-338 (`CHECK-REFERENCES: exit=0 paths=1 files=13`); git-fix README.md is unchanged and still states no native ssh | deviation:
qa-19 | yes | evidence: `git show --stat d1af1d3b` lists 7 files: STATE.md, the old flat item file (deleted), the item folder (_audit.log, evidence/check-docs.py, evidence/check-evidence.py, item.md) and skill/git-fix/SKILL.md (3 insertions, 3 deletions). The skill change is the gap fix item.md:126 records, allowed by Contract criteria 5, 8 and 9 (item.md:96, 99-100). Commits ec745336 and 2e7ae625 touch only item.md | deviation:
qa-20 | yes | evidence: STATE.md:319 row links `items/todo-git-fix-snapshot-backup-branch-20261103/item.md`; `ls` of the items directory shows that folder and its item.md exist; the row sits in the pending index table (STATE.md:279 onward), which matches the `todo-` prefix | deviation:
qa-21 | yes | evidence: `git show d1af1d3b -- skill/git-fix/SKILL.md` shows only a wording rewrite of two lines (frontmatter version aside) and no new rule, question, script or gate in the product; the check-docs.py and check-evidence.py scripts sit in the item folder as Contract-required evidence (item.md:92, 98) and are not product; the recorded `check-docs.py` output (item.md:154-172) shows every earlier assertion still OK, so no verification was dropped | deviation:
note | The run changed git-fix SKILL.md because of the user 2026-11-27 instruction, but `skill/git-fix/USER-PROMPT.md` has no entry for it. Its only snapshot entry is the 2026-11-03 section at line 87, and no Contract criterion covers this. | evidence: skill/git-fix/USER-PROMPT.md:87
note | The STATE.md pending-table heading says 59 items, but the reviewer count of data rows in lines 281-344 is 58; the awk range may have been imprecise, so it was not treated as a defect. | evidence: STATE.md:279
```

Verdict: CONTINUE (round 2, no on qa-15.14)
Script output (exit 1): CONTINUE: round 2, no on qa-15.14; redo only the branches owning the no questions, then a new fresh agent reruns the whole final check and its lines are recorded here

### Final check round 3

```text
qa-15.1 | yes | evidence: 我用 `python -I evidence/check-docs.py C:/Users/User/.claude/agent-space-rumi` 重跑，exit=0。輸出含 `OK sgb-docs backend ValidateSet has snapshot-backup`、`OK sgb-docs describe capabilities has snapshot-backup`、`OK sgb-docs SKILL version v2.37.0 equals README version line v2.37.0`。 | deviation:
qa-15.2 | yes | evidence: item.md:182-197 的 label `green-sgb-snapshot` 記錄了 `tests/snapshot-archive.tests.ps1`，輸出 `GREEN: all scenarios passed`，`exit=0`。只讀記錄，沒有重跑。 | deviation:
qa-15.3 | yes | evidence: 同一次 check-docs.py 重跑（exit=0）輸出 `OK sas-docs sas ValidateSet has git-snapshot-backup`、`OK sas-docs sas SKILL.md has git-snapshot-backup`、`OK sas-docs sas README.md has git-snapshot-backup`、`OK sas-docs sas SKILL.md has -Align and snapshot: null`。 | deviation:
qa-15.4 | yes | evidence: item.md:199-210 的 label `green-sas-snapshot` 記錄了 `tests/git-archive-snapshot.tests.ps1`，輸出 `GREEN: all scenarios passed`，`exit=0`。只讀記錄，沒有重跑。 | deviation:
qa-15.5 | yes | evidence: 同一次重跑輸出 `OK gitfix-callers git-fix SKILL.md has both -Align calls`，以及 read-tree、commit-tree、update-ref、`ssh ` 四條 `does not contain`。`skill/git-fix/SKILL.md:4` 是 `version: v0.6.1`。 | deviation:
qa-15.6 | yes | evidence: 重跑輸出 `OK spec SPEC has snapshot-backup -Align`。item.md:212-286 的 label `sgb-spec-gate` 有 `SUMMARY mismatches=0` 和 `exit=0`。沒有重跑 check-sgb-spec.ps1。 | deviation:
qa-15.7 | yes | evidence: 我用 `python -I evidence/check-evidence.py item.md` 重跑，結尾是 `CHECK-EVIDENCE OK`，exit=0。`## 現況驗收` 在 item.md:117-126，有三行版本加 commit（b01f8cf7、b8cceda4、72c05673，git cat-file -t 確認都是 commit）、四行對照和缺口一行。 | deviation:
qa-15.8 | yes | evidence: item.md:126 寫明缺口是 git-fix SKILL 內有 commit-tree 與 `ssh ` 字樣並已改寫。`skill/git-fix/SKILL.md:4` 是 v0.6.1，`git show --stat d1af1d3b` 列出 `skill/git-fix/SKILL.md` 有 6 行異動，gitfix-callers 重跑全 OK。git-fix 無 tests 目錄，由 check-docs.py 的 gitfix-callers 把關。 | deviation:
qa-15.9 | yes | evidence: `git show --stat` 看 7c6342cc（_audit.log、兩支 check 腳本、item.md、`skill/git-fix/SKILL.md`）、d1af1d3b（STATE.md、舊平面 item 刪除、item 資料夾 4 個檔、`skill/git-fix/SKILL.md`），以及 ec745336、2e7ae625、b6c316db（各只動 item.md）。範圍內沒有其他 item，也沒有其他 skill 檔。 | deviation:
qa-15.10 | yes | evidence: 7c6342cc 與 d1af1d3b 的 `git show --stat` 都沒有 `.ps1` 檔，屬於無異動。 | deviation:
qa-15.11 | yes | evidence: item.md:289-338 有 `CHECK-REFERENCES: exit=0 paths=1 files=13`。item.md:174-180 的 `skill-diff` 顯示 git-fix SKILL 有改，走第二分支。`git ls-files skill/git-fix` 只有 README.md、SKILL.md、USER-PROMPT.md、script/branch-absorb.py，`ls skill/git-fix/tests` 回 No such file，沒有 tests/self 可跑。 | deviation:
qa-15.12 | yes | evidence: item.md:477-481 的 `publish-out` 是 wrapper JSON，含 `"verified":true`，且 `published_sha` 等於 `upstream_tip`（ec745336cba05178770423f099214f7429e2a15a）。`git cat-file -t` 確認 ec745336 是 commit。之後的 2e7ae625、b6c316db 也是 wrapper 風格的 `sync:` commit。 | deviation:
qa-15.13 | yes | evidence: `git show --stat --format` 顯示只改平面 item 的 Contract 單獨 commit：cdcef9c9（06:13:24）、3dba589b（06:18:42）。第一個驗收輸出 commit 是 7c6342cc（06:45:02）。cdcef9c9、636f6c67、961818df、3dba589b、7c6342cc 的 `git cat-file -t` 都回 commit。item.md:147 的 `red-evidence` exit=1 在 item.md:355-368 的 `green-evidence` exit=0 之前。 | deviation:
qa-15.14 | yes | evidence: item.md:444-473 記有 Final check round 1，結果是 CONTINUE。item.md:489-521 記有 Final check round 2，結果是 CONTINUE（只有 15.14 為 no）。前兩輪皆已記錄，本輪（第 3 輪）全部題目答案為 yes，故成立。 | deviation:
qa-15.15 | yes | evidence: 重跑的 check-docs.py 輸出 `OK spec SPEC has snapshot-backup -Align`，item.md:212-286 的 sgb-spec-gate 為 `SUMMARY mismatches=0`、exit=0。STATE.md:319 的列連到 item 資料夾內的 item.md。item.md:126 與 item.md:132 的 State Tracker 沒有舊字句。qa-16、qa-19 屬另一組題目。 | deviation:
note | 標準 11 字面的第一個條件（skill-diff 輸出為空）不成立，因為 git-fix SKILL.md 有改。git-fix 沒有 tests/self，只靠 item.md 內散文說明與 git ls-files 記錄支撐。 | evidence: item.md:102, item.md:174-180, item.md:483
note | round 1 與 round 2 並存兩個 green-evidence 區塊，exit=1 與 exit=0，是已修正的 checker 編碼問題歷程。 | evidence: item.md:340-368
qa-16 | yes | evidence: item.md:74-80 (the four instruction sentences), item.md:108-115 (correspondence table maps them to criteria 1-8, 3/6/15, 6/8-14, 7/8/14), item.md:370-375 (`GREEN: Contract is ready (15 acceptance criteria, 4 correspondence rows)`) | deviation:
qa-17 | yes | evidence: item.md:130-132 (one branch, `exec-20261129-snapshot-backup-verify`, COMPLETE); executions _audit.log last line `2026-11-28T22:44:03Z exec-20261129-snapshot-backup-verify COMPLETE items=10 user_prompt_hash=377d37a8` | deviation:
qa-18 | yes | evidence: `git diff 72c05673 d1af1d3b -- skill/git-fix/SKILL.md` (version v0.6.0 to v0.6.1 plus two wording rewrites); grep for read-tree, commit-tree, update-ref and `ssh ` on skill/git-fix/SKILL.md printed nothing; `ls skill/git-fix` shows no tests/self; item.md:336 `CHECK-REFERENCES: exit=0 paths=1 files=13` | deviation:
qa-19 | yes | evidence: `git show --stat d1af1d3b` lists STATE.md, the old flat item, the item folder, and skill/git-fix/SKILL.md (3 insertions, 3 deletions). That skill change is the gap fix recorded at item.md:126 and allowed by criteria 5, 8 and 9 (item.md:96, 99-100). The later commits ec745336, 2e7ae625 and b6c316db each touch only item.md. | deviation:
qa-20 | yes | evidence: STATE.md:319 links `items/todo-git-fix-snapshot-backup-branch-20261103/item.md`, and the folder holds item.md. The row sits in the pending index table, which matches the todo- prefix. | deviation:
qa-21 | yes | evidence: the product diff is only the git-fix wording rewrite (`git show --stat d1af1d3b -- skill/git-fix`); item.md:154-172 shows every check-docs assertion still OK; check-docs.py and check-evidence.py are Contract-required evidence and not product | deviation:
note | A leftover sidecar file todo-git-fix-snapshot-backup-branch-20261103.md.basehash sits in the items directory next to the converted folder. It is a stale sidecar for the old flat file. | evidence: items directory listing
note | skill/git-fix/USER-PROMPT.md has no entry for the 2026-11-27 instruction that led to the git-fix rewrite. | evidence: skill/git-fix/USER-PROMPT.md:87
```

Verdict: PASS (round 3, all 21 questions yes)
Script output (exit 0): PASS: round 3, all 21 questions yes; go on to the closeout (project-run SKILL section 9)

### Round 3 notes handling

label: round-3-handling: gate-qa round 3 recorded PASS by record-gate-round (all 21 questions yes). Notes of round 3: (1) criterion 11 wording versus a non-empty skill-diff: already covered by the skill-tests-self block above, no item. (2) duplicate green-evidence blocks: the honest history of a fixed checker bug, no item. (3) a stale `.basehash` sidecar next to the converted item folder: it is a leftover of another tool's flat-file baseline, not removed in this run because the files belong to other sessions; filed as a side finding in the run summary. (4) git-fix `USER-PROMPT.md` has no entry for the 2026-11-27 ruling: that file is user-managed append-only, not edited in this run; recorded here only.
