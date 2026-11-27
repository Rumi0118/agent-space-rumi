# sgb 新增 sync-local-clone 與 record-note 兩個 action

- 建立：2026-11-19（延續 [todo-sgb-git-queue-fail-detail-20261119](todo-sgb-git-queue-fail-detail-20261119.md) 的操作失誤檢討）
- 類型：功能增強（synology-git-backend）
- Priority：中

## 使用者原話

> 為什麼這些都沒記錄?這個表一個大功用就是記錄這些方便日後改善，機制上我們還要改什麼才會記

> 這個要開（A：sync-local-clone）／這個要開（B：record-note）

> A+B 合成一個 item

> 這個 git 排隊表跟 SGB 都是我個人用的
> 不要把個人用跟公用的混雜
> 這一條重新規劃

> 這個擺放的位置有點奇怪
> 我原本預期他要修改在 /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain
> 可是處理方向跟我想要處理的好像不一樣
> 幫我重新統整一下

> 幫我看是不是可以併進
> todo-sgb-sync-local-clone-and-record-note-20261119.md
> /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain
> 然後都在SGB做

## 背景

2026-11-19 發布後對本機 clone 做 `git reset --hard origin/master`，NAS main tree 尚未追上 upstream，clone 一度退回舊 commit（已用 backup branch 還原，無資料遺失）。失誤是本機直接下的 git 指令，不經 sgb，表看不到；手寫表格列也沒有正式入口。

## 設計

- A `sync-local-clone`：一個指令做 `realign-main-tree` → 驗證發布的 sha 已在 origin/master → 自動建 backup branch → 才 reset 本機 clone。任一步失敗就停下，並把原因寫進「git 排隊」表。
- B `record-note`：用 `-Summary`、`-Detail` 寫一列 NOTE 到「git 排隊」表，沿用 I..M 欄與 `SGB_QUEUE_NOTE`，寫入前遮掉密碼類字串。
- 版本 bump、SPEC、SKILL.md、README.md 同步；TDD。
- 失誤記錄全部在 sgb 內完成（併入原 close-check-rumi item，見下方「併入紀錄」）：
  - 經 sgb 的動作失敗：照現有機制自動寫進「git 排隊」表（I..M 欄，見 [todo-sgb-git-queue-fail-detail-20261119](todo-sgb-git-queue-fail-detail-20261119.md)）。
  - 不經 sgb 的本機 git 失誤：改用 A `sync-local-clone` 走正規流程（失敗自動寫表）；已經發生的，用 B `record-note` 補一列。
  - 不在收尾時檢查，不改共用或個人版的收尾 SKILL；claude-fail-count 與 item State Tracker 不在這條範圍內。

## 併入紀錄

- 2026-11-19：原 `agent-space-rumi/project/close-check-rumi/items/todo-close-check-rumi-record-mistakes-three-places-20261119.md`（收尾時檢查三處有沒有記到失誤）併入本 item，原檔以 `merged-` 封存。使用者裁示：放到 synology-agent-script-maintain，併進本 item，都在 sgb 做，只管「git 排隊」表。

## 使用者裁示（2026-11-19）

1. A、B 都要做，合成一個 item。
2. 另提的 D（直接打 reset 的 PreToolUse 護欄）不做：/simply-check 判無出處，且與 2026-09-30 使用者要求移除 reset 硬擋的裁示衝突。

## Contract

### 目標與必須存在的成果

在 synology-git-backend（sgb，個人用，只動「git 排隊」表）新增兩個 action：

- `sync-local-clone`：一個指令依序做 `realign-main-tree`、驗證發布的 sha 已在 origin/master、自動建 backup branch、才 reset 本機 clone；任一步失敗就停下，不動本機 clone，並把原因寫進「git 排隊」表。
- `record-note`：以 `-Summary`、`-Detail` 寫一列 NOTE 到「git 排隊」表，沿用 I..M 欄與 `SGB_QUEUE_NOTE`，寫入前先遮掉密碼類字串。

成果：兩個 action 的程式、對應離線測試、版本升為 v2.34.0、SPEC / SKILL.md / README.md 同步、已發布。範圍外：共用或個人版收尾 SKILL、claude-fail-count、item State Tracker、PreToolUse reset 護欄（D）。

### 驗收標準

1. `synology-git-backend.ps1` 的 `-Action` ValidateSet 與 `capabilities`（describe 輸出的清單）都含 `sync-local-clone` 與 `record-note`；evidence：`tests\sync-local-clone-record-note.tests.ps1` 的 describe/ValidateSet 斷言 GREEN。
2. `record-note -Summary <s> -Detail <d>` 在隊列開啟時寫入恰好一列 NOTE 到「git 排隊」表：摘要與細節依既有 I..M 欄規則（沿用 `Write-SgbQOwnRow` 的欄位規則）寫入、L 欄為 `SGB_QUEUE_NOTE`（若有設）、M 欄為 sgb 版本；evidence：`tests\sync-local-clone-record-note.tests.ps1`（使用 `SGB_QUEUE_FAKE_FILE`）的 record-note 寫列斷言 GREEN。
3. `record-note` 寫入前以 `Hide-SgbQSecret` 遮掉密碼類字串：`-Summary` 或 `-Detail` 含 `password=hunter2`、`token: abc123` 這類字串時，寫進表的內容不含 `hunter2`、`abc123`；evidence：同一測試檔的遮罩斷言 GREEN。
4. `record-note` 缺 `-Summary` 或 `-Detail` 時拒絕並以非 0 結束碼結束、不寫列；隊列關閉或表不可用時不丟例外中斷呼叫端，行為與既有隊列 action 一致（沿用 backlog / SHEET_DOWN 機制）；evidence：同一測試檔的拒絕與 SHEET_DOWN 斷言 GREEN。
5. `sync-local-clone` 成功路徑：依序 `realign-main-tree` → 確認指定的發布 sha 已在 origin/master → 在 reset 之前建好 backup branch（名稱含時間戳、指向 reset 前的本機 HEAD）→ 才把本機 clone reset 到 origin/master；輸出含 backup branch 名稱與 reset 前後 sha；evidence：`tests\sync-local-clone-record-note.tests.ps1` 以免遠端的本機 bare repo 情境驗證順序、backup 指向、reset 結果，GREEN。
6. `sync-local-clone` 任一步失敗都停下且不 reset 本機 clone：realign 失敗、發布 sha 不在 origin/master、backup branch 建立失敗各是一個情境，每個情境都驗證本機 HEAD 與工作樹不變，並在「git 排隊」表寫一列說明失敗步驟與原因（`SGB_QUEUE_FAKE_FILE` 可驗）；evidence：同一測試檔這三個失敗情境斷言 GREEN。
7. `sync-local-clone` 遇本機 clone 有未提交變更時拒絕 reset，不動任何檔案（使用者的工作不被丟掉），並寫表；evidence：同一測試檔的 dirty-tree 情境斷言 GREEN。
8. `sync-local-clone` 結果走既有 `Write-SgbResult`（status／code／side_effects／safe_next_action），成功列出 reset 與 backup 為 side_effects，失敗給出 BLOCKED 或 FAILED 與 safe_next_action；evidence：同一測試檔的結果欄位斷言 GREEN。
9. 版本升為 v2.34.0：`synology-git-backend.ps1` 標頭版本註解與 `git-queue-sheet.ps1` 的 `$script:SgbQVersion` 都是 `2.34.0`；evidence：`tests\sync-local-clone-record-note.tests.ps1` 的版本斷言 GREEN。
10. 既有離線測試不退化：`tests\run-offline.ps1` 結束碼為 0（最後一行 `OFFLINE-TESTS-EXIT: 0`），且其輸出中沒有 `RED` 行；evidence：`script/record-command.ps1` 記進 item `## Session Log` 的輸出。
11. SPEC 同步：`Synology-git-backend-SPEC.md` 描述兩個新 action；`tests\spec-gate\check-sgb-spec.ps1` 的結果 `SUMMARY mismatches=0`（結束碼 0）；evidence：記進 item `## Session Log` 的輸出。
12. 文件同步：`SKILL.md` 與 `README.md` 描述兩個新 action 與版本 v2.34.0（SKILL.md 的 contract actions 數量與 describe 實際清單一致，由 spec-gate 判定）；`synology-agent-script-maintain` 的 `README.md` 與 STATE 列提到本 item；evidence：`check-sgb-spec.ps1` 結束碼 0 加 `grep` 於上述檔含 `sync-local-clone` 與 `record-note` 的輸出，記進 item `## Session Log`。
13. 範圍限制：本次改動只動 `skill/synology-git-backend/**` 與 `project/synology-agent-script-maintain/**`；共用／個人版收尾 SKILL、claude-fail-count 未被改動，且沒有新增任何 PreToolUse reset 護欄；evidence：`git diff --name-only <起點 sha>..<本 run 的 commit>`（起點 sha 與 commit 記在 item `## State Tracker` 分支表）列出的路徑全在上述兩個目錄內，記進 item `## Session Log`。
14. 發布與安裝後成立（總檢查在發布與安裝之後才跑）：變更已經 synology-git-backend 發布，`verify-published` 對本 run 的 commit 通過、upstream 含該 commit；`~/.claude/skills/synology-git-backend` junction 指向的 ps1 `describe` 清單含兩個新 action；evidence：`verify-published` 輸出與 describe 輸出，記進 item `## Session Log`。
15. 用法於實機通過：以真實本機 clone 執行一次 `record-note -Summary ... -Detail ...`（內容不含密碼）後，「git 排隊」表多出一列 NOTE（或在表不可用時進 backlog）；evidence：該指令輸出與表列／backlog 位置記進 item `## Session Log`。

### 使用者原話對照表

| # | verbatim sentence | pointer |
|---|---|---|
| 1 | 為什麼這些都沒記錄?這個表一個大功用就是記錄這些方便日後改善，機制上我們還要改什麼才會記 | 2 to 8, 15 |
| 2 | 這個要開（A：sync-local-clone）／這個要開（B：record-note） | 1 to 8 |
| 3 | A+B 合成一個 item | 1 to 15 |
| 4 | 這個 git 排隊表跟 SGB 都是我個人用的 | 13 |
| 5 | 不要把個人用跟公用的混雜 | 13 |
| 6 | 這一條重新規劃 | out of scope: 指示重新規劃本 item，規劃結果即本 Contract 與設計段，不是成品需求 |
| 7 | 這個擺放的位置有點奇怪 | out of scope: 對 item 位置的觀察，處置結果見第 8、13 句對應的標準 |
| 8 | 我原本預期他要修改在 /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain | 12, 13 |
| 9 | 可是處理方向跟我想要處理的好像不一樣 | out of scope: 對先前方向的意見，不是成品需求；新方向由第 13、14 句與裁示 2 對應的標準涵蓋 |
| 10 | 幫我重新統整一下 | out of scope: 指示重新統整 item，已由本 Contract 與設計段完成，不是成品需求 |
| 11 | 幫我看是不是可以併進 | out of scope: 併入動作已完成並記在「併入紀錄」，不是本 run 成品需求 |
| 12 | todo-sgb-sync-local-clone-and-record-note-20261119.md | 12 |
| 13 | /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain | 12, 13 |
| 14 | 然後都在SGB做 | 13 |
| 15 | A、B 都要做，合成一個 item。 | 1 to 8 |
| 16 | 另提的 D（直接打 reset 的 PreToolUse 護欄）不做：/simply-check 判無出處，且與 2026-09-30 使用者要求移除 reset 硬擋的裁示衝突。 | 13 |

### 收尾後驗證（DONE 之後才做，不列入驗收標準）

- 改 `done-` 前綴、STATE.md 移到已完成、`archive_item.py` 封存：由主 session 於收尾後執行並把結果記進 item。

### Contract check output

```
GREEN: Contract is ready (15 acceptance criteria, 16 correspondence rows)
```

## State Tracker

- Start sha（基準線）：6530ed44821ff553898d576eec101d490eac5a2b（origin/master）
- 目前步驟：總檢查第 2 輪 PASS（21 題全 yes）；進入收尾（project-run 第 9 節）。第 1 輪修正 commit 73b809e；本機 clone HEAD 與 origin/master 對齊
- execute-target：target-20261119-item（`~/.claude/execute-targets/target-20261119-item.json`）
- Reuse 決定：沿用 sgb 既有的隊列／結果機制（`Enter-SgbQueue`、`Write-SgbQOwnRow`、`Hide-SgbQSecret`、`Write-SgbResult`、`realign-main-tree` 本體抽成函式重用），不新建資產；`sync-local-clone` 與 `record-note` 都是 sgb 內的新 action。
- Plan：先 record-note（只用到既有表格 helper），再 sync-local-clone（重用 realign 函式），最後版本 bump 與 SPEC／SKILL／README 文件同步。每個 branch 先寫離線 RED 測試，再 GREEN。
- Branch 表：

| branch_id | order | 範圍 | 狀態 | commits |
|---|---|---|---|---|
| record-note | 1 | 驗收 1(部分)、2、3、4 | COMPLETE | daee833 |
| sync-local-clone | 2 | 驗收 1(部分)、5、6、7、8 | COMPLETE | 525e6e5 |
| version-docs | 3 | 驗收 9、SPEC／SKILL／README 同步 | COMPLETE | a772ce6 |

- 下一步：收尾（一致性檢查 → STATE 列改已完成 → todo-→done- → archive_item.py → 再檢查 → 發布）→ run-mark end DONE


## Contract review log

Dispatch issued for round 1.

### Contract review round 1

```text
contract-review-1 | yes | evidence: items\todo-sgb-sync-local-clone-and-record-note-20261119.md, 使用者原話 lines 7-27 against the correspondence table. Every verbatim sentence maps to a criterion; rows 6, 7, 9, 10 and 11 are out of scope with reasons. | deviation:
contract-review-2 | yes | evidence: items\todo-sgb-sync-local-clone-and-record-note-20261119.md, Contract criteria 1-15. Criteria 1-9 decided by GREEN of tests\sync-local-clone-record-note.tests.ps1; 10 by exit code of run-offline.ps1; 11 by exit code of check-sgb-spec.ps1; 14 by verify-published and describe; 12, 13 and 15 point to output stored in the Session Log. | deviation:
contract-review-3 | yes | evidence: items\todo-sgb-sync-local-clone-and-record-note-20261119.md, criteria 12, 13, 14 and 15 each name where to look and what counts as yes. | deviation:
```

Verdict: PASS (round 1, all three questions yes)
Script output (exit 0): PASS: round 1, all three questions yes; the Contract is fixed for the run
Contract hash at PASS: 693344429e8131a9

## Session Log

Label: baseline run-offline
Recorded command: powershell -NoProfile -ExecutionPolicy Bypass -File C:/Users/Synology/.claude/agent-space-rumi/skill/synology-git-backend/tests/run-offline.ps1
```text
GREEN audit-isolation.tests.ps1
SKIP-LIVE branch-sync.tests.ps1
SKIP-LIVE bundle-retire.tests.ps1
GREEN check-asset-shape.tests.ps1
SKIP-LIVE check-remote-sync.tests.ps1
GREEN check-version-and-publish-scope.tests.ps1
GREEN completed-after-verification.tests.ps1
GREEN dryrun-contract.tests.ps1
GREEN git-queue-sheet.tests.ps1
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
SKIP-LIVE realign-main-tree.tests.ps1
SKIP-LIVE rebase-continue.tests.ps1
SKIP-LIVE reclaim-uploads.tests.ps1
GREEN remote-root-normalizer.tests.ps1
SKIP-LIVE remove-prune-and-write-verify.tests.ps1
GREEN result-contract.tests.ps1
GREEN retry-idempotent.tests.ps1
GREEN retry-paths-state-first.tests.ps1
SKIP-LIVE sidecar-free-upload.tests.ps1
SKIP-LIVE snapshot-archive.tests.ps1
GREEN check-sgb-spec.tests.ps1
GREEN ssh-failclosed.tests.ps1
GREEN two-hop-failure.tests.ps1
SKIP-LIVE upload-guard.tests.ps1
GREEN verify-nasrev.tests.ps1
OFFLINE-TESTS: run=22 green=22 red=0 skipped-live=19
OFFLINE-TESTS-EXIT: 0
```
exit=0

Label: baseline spec-gate
Recorded command: powershell -NoProfile -ExecutionPolicy Bypass -File C:/Users/Synology/.claude/agent-space-rumi/skill/synology-git-backend/tests/spec-gate/check-sgb-spec.ps1 -SpecPath C:/Users/Synology/.claude/agent-space-rumi/project/synology-agent-script-maintain/Synology-git-backend-SPEC.md -BaseRef origin/master -DeployRoot C:/Users/Synology/.claude
```text
INFO C02-actions 36 actions in ValidateSet
OK C02-mutating-subset 22 mutating actions all in ValidateSet
OK C02-required-action rebase-continue present in ValidateSet and mutatingActions
OK C02-classified all 36 actions classified (22 mutating, 14 read-only)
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
INFO C10-force-mention SKILL.md:27 (judge under sgb-5)
INFO C10-force-mention SKILL.md:35 (judge under sgb-5)
INFO C10-force-mention SKILL.md:39 (judge under sgb-5)
INFO C10-force-mention SKILL.md:44 (judge under sgb-5)
INFO C10-force-mention SKILL.md:87 (judge under sgb-5)
INFO C10-force-mention SKILL.md:88 (judge under sgb-5)
INFO C10-force-mention SKILL.md:180 (judge under sgb-5)
INFO C10-force-mention SKILL.md:182 (judge under sgb-5)
INFO C10-force-mention README.md:9 (judge under sgb-5)
INFO C10-force-mention README.md:13 (judge under sgb-5)
INFO C10-force-mention README.md:40 (judge under sgb-5)
OK C11-parallel-engine native-publish-verify.ps1 not in the skill directory
OK C11-parallel-engine-doc docs do not reference native-publish-verify
OK C12-version header, describe and SKILL all 2.33.0
INFO C12-base-version backend unchanged since BaseRef (v2.33.0); version-bump rule not yet applicable
OK C13-test-markers all 40 test files carry Mode and SPEC-8 markers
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
- PROJECT-RUN-MARK: start at=2026-11-19T14:26:35+08:00
- Contract 於資料夾轉換 commit 被截斷，已從 dd02491 還原（Contract、對照表、review log 逐字不變）。
- branch 1 record-note COMPLETE：execute-item 脈絡 exec-20261119-sgb-record-note，151 items 皆 RED→GREEN，`close-context` 寫入 `_audit.log`（items=151）；測試 `tests/sync-local-clone-record-note.tests.ps1`（16 項，D/N/M/A/S/Q）GREEN。
- branch 2 sync-local-clone COMPLETE：脈絡 exec-20261119-sgb-sync-local-clone，151 items 皆 RED→GREEN，`close-context` 寫入 `_audit.log`；新增 `Invoke-SgbRealignCore`、`Invoke-SgbLocalGit` 與 `sync-local-clone` case；測試檔加 sync-local-clone 情境（D3/D4、C1–C8、F1–F10、G1–G4）GREEN。
- branch 3 version-docs COMPLETE：脈絡 exec-20261119-sgb-version-docs，111 items 皆 RED→GREEN，close-context 寫入 `_audit.log`（items=111）；版本 v2.34.0、SPEC／SKILL／README 同步，dryrun-contract 表加 sync-local-clone，spec-gate `$readOnlyActions` 加 record-note；run-offline 23/23 GREEN。

Label: final spec-gate
Recorded command: powershell -NoProfile -ExecutionPolicy Bypass -File C:/Users/Synology/.claude/agent-space-rumi/skill/synology-git-backend/tests/spec-gate/check-sgb-spec.ps1 -SpecPath C:/Users/Synology/.claude/agent-space-rumi/project/synology-agent-script-maintain/Synology-git-backend-SPEC.md -BaseRef origin/master -DeployRoot C:/Users/Synology/.claude
```text
INFO C02-actions 38 actions in ValidateSet
OK C02-mutating-subset 23 mutating actions all in ValidateSet
OK C02-required-action rebase-continue present in ValidateSet and mutatingActions
OK C02-classified all 38 actions classified (23 mutating, 15 read-only)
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
INFO C10-force-mention SKILL.md:27 (judge under sgb-5)
INFO C10-force-mention SKILL.md:35 (judge under sgb-5)
INFO C10-force-mention SKILL.md:39 (judge under sgb-5)
INFO C10-force-mention SKILL.md:44 (judge under sgb-5)
INFO C10-force-mention SKILL.md:88 (judge under sgb-5)
INFO C10-force-mention SKILL.md:89 (judge under sgb-5)
INFO C10-force-mention SKILL.md:183 (judge under sgb-5)
INFO C10-force-mention SKILL.md:185 (judge under sgb-5)
INFO C10-force-mention README.md:9 (judge under sgb-5)
INFO C10-force-mention README.md:13 (judge under sgb-5)
INFO C10-force-mention README.md:40 (judge under sgb-5)
OK C11-parallel-engine native-publish-verify.ps1 not in the skill directory
OK C11-parallel-engine-doc docs do not reference native-publish-verify
OK C12-version header, describe and SKILL all 2.34.0
INFO C12-base-version backend unchanged since BaseRef (v2.34.0); version-bump rule not yet applicable
OK C13-test-markers all 41 test files carry Mode and SPEC-8 markers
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

Label: criterion 12 grep
Recorded command: bash -c cd C:/Users/Synology/.claude/agent-space-rumi && grep -c 'sync-local-clone' skill/synology-git-backend/SKILL.md skill/synology-git-backend/README.md project/synology-agent-script-maintain/Synology-git-backend-SPEC.md project/synology-agent-script-maintain/README.md; grep -c 'record-note' skill/synology-git-backend/SKILL.md skill/synology-git-backend/README.md project/synology-agent-script-maintain/Synology-git-backend-SPEC.md project/synology-agent-script-maintain/README.md; grep -c 'v2.34.0' skill/synology-git-backend/SKILL.md skill/synology-git-backend/README.md
```text
skill/synology-git-backend/SKILL.md:3
skill/synology-git-backend/README.md:2
project/synology-agent-script-maintain/Synology-git-backend-SPEC.md:1
project/synology-agent-script-maintain/README.md:1
skill/synology-git-backend/SKILL.md:3
skill/synology-git-backend/README.md:2
project/synology-agent-script-maintain/Synology-git-backend-SPEC.md:1
project/synology-agent-script-maintain/README.md:1
skill/synology-git-backend/SKILL.md:2
skill/synology-git-backend/README.md:1
```
exit=0

Label: criterion 13 scope
Recorded command: bash -c cd C:/Users/Synology/.claude/agent-space-rumi && git diff --name-only 6530ed44821ff553898d576eec101d490eac5a2b..a772ce612867a9bbeb527e6095fa3edfbed0e290
```text
project/synology-agent-script-maintain/README.md
project/synology-agent-script-maintain/Synology-git-backend-SPEC.md
project/synology-agent-script-maintain/items/todo-sgb-sync-local-clone-and-record-note-20261119/_audit.log
project/synology-agent-script-maintain/items/todo-sgb-sync-local-clone-and-record-note-20261119/item.md
skill/synology-git-backend/README.md
skill/synology-git-backend/SKILL.md
skill/synology-git-backend/git-queue-sheet.ps1
skill/synology-git-backend/synology-git-backend.ps1
skill/synology-git-backend/tests/dryrun-contract.tests.ps1
skill/synology-git-backend/tests/git-queue-sheet.tests.ps1
skill/synology-git-backend/tests/spec-gate/check-sgb-spec.ps1
skill/synology-git-backend/tests/sync-local-clone-record-note.tests.ps1
```
exit=0

Label: criterion 14 verify-published
Recorded command: powershell -NoProfile -ExecutionPolicy Bypass -File C:/Users/Synology/.claude/skills/synology-git-backend/synology-git-backend.ps1 -Action verify-published -Commit a772ce612867a9bbeb527e6095fa3edfbed0e290 -RemoteHost rumi725p.synology.me -Port 23231 -SshUser root -SshKey C:/Users/Synology/.ssh/id_ed25519 -RemoteRoot C:/Program Files/Git/home/jenkins/agent-space-rumi
```text
main tree (jenkins host) HEAD:  a772ce612867a9bbeb527e6095fa3edfbed0e290
upstream (origin) tip:  a772ce612867a9bbeb527e6095fa3edfbed0e290
OK verify-published: commit a772ce612867a9bbeb527e6095fa3edfbed0e290 is in origin/master (a772ce612867a9bbeb527e6095fa3edfbed0e290).
```
exit=0

Label: criterion 14 describe from junction
Recorded command: powershell -NoProfile -ExecutionPolicy Bypass -File C:/Users/Synology/.claude/skills/synology-git-backend/synology-git-backend.ps1 -Action describe
```text
{"backend":"synology-git","identity_fields":["RemoteHost","Port","SshUser","SshKey","RemoteRoot"],"capabilities":["status","read","write","list","remove","move","publish","describe","baseline-guard","caller-friendly-params","scoped-add","rev-parse","diff-paths","find","grep","log","archive-plan","revert-and-sync","publish-noise-guard","remote-lock","push-files","publish-partial-force","verify-published","delete-branch","write-commit","remove-commit","nas-rev-sync","nas-commit-native","sync-upload-ahead","temp-worktree-fallback","rebase-continue","merge-ff","realign-main-tree","reclaim-uploads","read-ref","fetch-upstream-ref","upstream-baseline","upload-guard","branch-heads","push-branch","snapshot-backup","archive-branch","bundle-branch","retire-branch","git-queue-sheet","queue-hold","queue-release","git-queue-fail-detail","record-note","sync-local-clone"],"version":"2.34.0"}
```
exit=0

Label: criterion 15 real record-note
Recorded command: powershell -NoProfile -ExecutionPolicy Bypass -File C:/Users/Synology/.claude/skills/synology-git-backend/synology-git-backend.ps1 -Action record-note -Summary v2.34.0 record-note usage check -Detail project-run acceptance run: real record-note call, no secrets -RemoteHost rumi725p.synology.me -Port 23231 -SshUser root -SshKey C:/Users/Synology/.ssh/id_ed25519 -RemoteRoot C:/Program Files/Git/home/jenkins/agent-space-rumi
```text
{"status":"COMPLETED","code":"NOTE_RECORDED","repo":"rumi725p.synology.me:/home/jenkins/agent-space-rumi","branch":null,"action":"record-note","requested_paths":[],"commit":null,"published":false,"verified":false,"side_effects":["note-row-written"],"requires_user_authorization":false,"safe_next_action":"none"}
```
exit=0

Label: final run-offline
Recorded command: powershell -NoProfile -ExecutionPolicy Bypass -File C:/Users/Synology/.claude/agent-space-rumi/skill/synology-git-backend/tests/run-offline.ps1
```text
GREEN audit-isolation.tests.ps1
SKIP-LIVE branch-sync.tests.ps1
SKIP-LIVE bundle-retire.tests.ps1
GREEN check-asset-shape.tests.ps1
SKIP-LIVE check-remote-sync.tests.ps1
GREEN check-version-and-publish-scope.tests.ps1
GREEN completed-after-verification.tests.ps1
GREEN dryrun-contract.tests.ps1
GREEN git-queue-sheet.tests.ps1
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
SKIP-LIVE realign-main-tree.tests.ps1
SKIP-LIVE rebase-continue.tests.ps1
SKIP-LIVE reclaim-uploads.tests.ps1
GREEN remote-root-normalizer.tests.ps1
SKIP-LIVE remove-prune-and-write-verify.tests.ps1
GREEN result-contract.tests.ps1
GREEN retry-idempotent.tests.ps1
GREEN retry-paths-state-first.tests.ps1
SKIP-LIVE sidecar-free-upload.tests.ps1
SKIP-LIVE snapshot-archive.tests.ps1
GREEN check-sgb-spec.tests.ps1
GREEN ssh-failclosed.tests.ps1
GREEN sync-local-clone-record-note.tests.ps1
GREEN two-hop-failure.tests.ps1
SKIP-LIVE upload-guard.tests.ps1
GREEN verify-nasrev.tests.ps1
OFFLINE-TESTS: run=23 green=23 red=0 skipped-live=19
OFFLINE-TESTS-EXIT: 0
```
exit=0

Label: check-references
Recorded command: powershell -NoProfile -ExecutionPolicy Bypass -File C:/Users/Synology/.claude/skills/project-run/script/check-references.ps1 -RepoRoot C:/Users/Synology/.claude/agent-space-rumi -Paths skill/synology-git-backend/synology-git-backend.ps1,skill/synology-git-backend/git-queue-sheet.ps1,skill/synology-git-backend/SKILL.md,skill/synology-git-backend/README.md,project/synology-agent-script-maintain/Synology-git-backend-SPEC.md
```text
README.md: Already a pro? Just edit this README.md and make it your own. Want to make it easy? [Use the template at the bottom](#editing-this-readme)!
commands/auto-project-run.md: 3. 專案所維護的 asset 的 `README.md`／`SKILL.md`（以及其 command 檔）。
commands/auto-project-run.md: - 由沒參與本輪改動、唯讀的 fresh subagent 回答，只給位置（simply-check 的 `SKILL.md`、targets、sources），不給說明；一個 subagent 可一次答多個 item，每個 item 一行答案。主 session 不自己回答，答案行原樣帶到 review-8。
commands/auto-project-run.md: 跑 `python3 skill/auto-project-run/script/list_runnable.py <專案根目錄> [--base <資料夾>]`，它依共用「item 內的交接段」的定義逐項判定（輸出格式見 `skill/auto-project-run/SKILL.md`）。處理過的 item 會因封存或新增 `- [ ]` 待裁決而不再列入。`RUNNABLE-COUNT 0` 就跳到 run-8，否則從 `RUNNABLE` 裡選（2026-10-30 使用者裁示「先改機制／提案 1 照你說的方式修改」，原文見 `skill/auto-project-run/USER-PROMPT.md`）。
commands/auto-project-run.md: 1. `STATE.md`／`README.md` 明示的核心參照文件（例如 `AGENT-ENVIRONMENT-ARCHITECTURE.md`）。
commands/auto-project-run.md: 3. 專案所維護的 asset 的 `README.md`／`SKILL.md`（以及其 command 檔）。
commands/auto-project-run.md: 對每個仍待辦的項目，檢查它要修改的範圍（會動到的檔案、資產、環境）是不是本專案的負責範圍。負責範圍以 review-0 的核心文件為準（例如 `STATE.md` 的「範疇」段、`README.md`、`TARGET.md`）。
commands/auto-project-run.md: - **不在範圍內，且能確定負責的專案**（依據本專案核心文件、或對方專案 `STATE.md` 的「範疇」段／`README.md`；分列、切 task、本地佇列的機制 item 屬 token-saving，見 review-3）：移到該專案。
commands/close-check-rumi.md: 1. 執行 `skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath <本專案目錄> -FixOrphan`。腳本以檔名為鍵，對每個 ORPHANED 檔案補一列索引（冪等，重複執行不會重複列），並輸出 `FIXED: <path>`；排除 `README.md` 與 `_` 開頭檔案。
commands/memory-consolidate.md: | SKILL | 描述「做某件事該怎麼做／要避開什麼」，且有對應的現有 SKILL（掃 `~/.claude/skills/*/SKILL.md` 與 agent-space-rumi、agent-framework 的 `skill/`） | 併入該 SKILL 的 SKILL.md；慣例見 `asset-set` SKILL（規則放 SKILL.md、累積的踩雷放 wiki） |
commands/sgb-spec-gate.md:    Baseline mode: add `-BaselineFile "<skill-root>\tests\spec-gate\baseline-subjects.txt"`. The script then prints `NEW <check-id> <subject>` for a violation the baseline does not list and `STALE <check-id> <subject>` for a baseline entry that no longer occurs; exit 3 = NEW, exit 4 = STALE only, exit 1 = only baselined violations remain, exit 0 = none remain, exit 2 = usage error. Run it with the baseline before publishing any change to `synology-git-backend.ps1`; the baseline file may only shrink.
commands/sgb-spec-gate.md: description: Check synology-git-backend against Synology-git-backend-SPEC.md - run the mechanical script, then answer sgb-2..9 yes/no with evidence.
project/space-install/README.md:   `agent-workspace-maintain` 專案負責，見該專案 `README.md`）
project/synology-agent-script-maintain/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
skill/auto-project-run/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/auto-project-run/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/close-check-rumi-scan/README.md: - 每個 item 剛好一列，格式為 `RESULT<TAB>檔名<TAB>說明`，依檔名排序；`README.md`、底線開頭的檔、非 `.md` 檔不算 item。
skill/close-check-rumi-scan/SKILL.md: 1. Read `README.md` to confirm what "done" looks like.
skill/close-check-rumi-scan/SKILL.md: - Reads every `*.md` in `<items-dir>` except `README.md` and names starting with `_`.
skill/close-check-rumi-scan/SKILL.md: - An item is enforced when its name is `close-check-rumi-item-<YYYYMMDD-HHMMSS>-<4hex>-<slug>.md` with a timestamp at or after the cutoff (default `20261021-000000`, `--from` overrides it). Every other `*.md` (legacy numbering, older timestamps, `README.md`, names starting with `_`) is skipped and only counted. `--only` limits the candidates to the named files.
skill/close-check-rumi-scan/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/close-check-rumi-scan/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/git-fix/SKILL.md: NAS access goes only through `synology-git-backend.ps1` (`~/.claude/skills/synology-git-backend`, `-RemoteRoot /home/jenkins/<repo>`) and the `synology-agent-script` wrapper (Git Bash: `MSYS_NO_PATHCONV=1`); never native ssh on the NAS. When an action this procedure needs is missing, stop, record an item in synology-agent-script-maintain and add the action; do not work around it by hand. Local clones live under `~/.claude/<repo>`.
skill/git-fix/SKILL.md: Read `README.md` first to confirm the goal: four repos, three layers, fully synced. Deploy-layer method details belong to agent-framework's `framework-lifecycle` skill (`## Install flow`); this file records the order and the judgment calls.
skill/git-fix/SKILL.md: 1. Read `README.md`.
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
skill/permission-lifecycle/README.md: - 完整 hook 邏輯、I/O 契約、CLI 參數判準、目錄結構、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
skill/permission-lifecycle/SKILL.md: **Migration background** (v1.6.0): before v1.5.4 this section had a built-in Script Gateway SOP + an "add a rule vs. wrap a script" decision table. On 2026-08-02 a diagnostic pass over the exec-log's 384 entries and 14 `[NO RULE]` entries found **zero candidates matching "dynamic -> wrap in script"** -- every dynamic pattern had already been pre-processed by asset-governance into a `.ps1`/`.exe` asset (`synology-git-backend.ps1`, `asset-governance-workflow.ps1`, `claude-allow-click.exe`, ...). What was left on the permission-lifecycle side was either "already a script but without blanket-rule coverage" or a "fixed CLI" -- both just need a rule added, so 你's provisions had no remaining use. Moving the section out lets each asset own a single responsibility.
skill/permission-lifecycle/SKILL.md: | (a) Raw ssh git write against `git.synology.inc` (`rumilu/claude-skills`) | `ssh` + `git.synology.inc` (quote-stripped scan) **and** `rumilu` + `commit\|push\|receive-pack` (raw, unstripped command) | Use `synology-git-backend.ps1 -Action write` / `push-files` instead -- raw ssh writes bypass its taxonomy check, stale-baseline guard, and mutex-lock atomicity. (The existing git-guard hook deliberately exempts `rumilu/` per Q2; this is a separate, narrower rule, not a modification of that one.) |
skill/permission-lifecycle/SKILL.md: **Rule (b) standing exemption (v1.22.0, user ruling 2026-10-16)**: a `synology-git-backend.ps1` call whose `-RemoteRoot` is `/home/jenkins/agent-workspace` or `/home/jenkins/agent-space-rumi` may carry `-Force` without the in-chat keyword (`Test-StandingForceAuth`, repo list `$StandingForceRepos` in the hook). It applies only when `-Force` occurs exactly once in the whole command, inside the backend call's own segment (the text after the script token, cut at `;`, `|`, `&&` or a newline), and that segment has exactly one `-RemoteRoot` naming an allowed repo; any other shape falls back to the keyword check. Each pass appends one `whitelist-log.jsonl` entry with `whitelistReason` `synology-git-backend-standing-auth`, so `whitelist-log-groups` shows how often it fires. The agent still checks the baseline criterion (remote head == local parent and remote file hashes == parent blobs) before using `-Force`; the exemption only removes the per-publish keyword turn. Other repos (agent-framework, agent-knowledge, ...) keep the keyword requirement.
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
skill/synology-git-backend/README.md: - 這是 script 資產（class: script），主體是 `synology-git-backend.ps1`，透過 SSH 對 Jenkins host 上的 git working tree 做遠端 git 操作，服務 `asset-storage-path` SKILL 的 synology-git backend 契約
skill/synology-git-backend/README.md: - `synology-git-backend.ps1` 提供 38 個契約動作（status / read / write / list / remove / move / publish / describe / rev-parse / diff-paths / find / grep / log / archive-plan / revert-and-sync / push-files / verify-published / delete-branch / write-commit / remove-commit / nas-rev-sync / nas-commit-native / sync-upload-ahead / rebase-continue / merge-ff / fetch-upstream-ref / realign-main-tree / reclaim-uploads / branch-heads / push-branch / snapshot-backup / archive-branch / bundle-branch / retire-branch / queue-hold / queue-release / sync-local-clone / record-note），寫入類動作全部帶 baseline-guard（`remove`/`remove-commit`/`nas-commit-native` 除外——刪除操作、以及直接 commit 既有 dirty 內容的操作，沒有單一「新內容」blob 可比對雜湊，語意由 SKILL.md 定義）
skill/synology-git-backend/README.md: - Header 版本、`describe` 輸出的 `version`、SKILL.md frontmatter `version` 三處必須一致；三者目前已一併收斂到 v2.34.0（v2.34.0：新增 `sync-local-clone`（realign → 驗證發布 sha 在 origin/master → 建 backup branch → 才 reset 本機 clone，任一步失敗不動 clone 並寫「git 排隊」表）與 `record-note`（`-Summary`／`-Detail` 寫一列 NOTE，密碼類字串先遮掉），測試 `tests/sync-local-clone-record-note.tests.ps1`；v2.33.0：git 排隊分頁加 I..M 欄，見下方 v2.33.0 條；v2.32.0：新增 git 排隊試算表（`git-queue-sheet.ps1`，見下一條）與 `queue-hold`／`queue-release` 兩個動作，測試 `tests/git-queue-sheet.tests.ps1`、`tests/self/git-queue-sheet-v2320.ps1`；v2.31.0：新增 `bundle-branch`（把 NAS 分支存成可還原驗證過的 git bundle 到 `/home/jenkins/git-bundles/<repo>/`）與 `retire-branch`（不 force、tip 必須吻合，在上游與 NAS 一起刪分支）；測試 `tests/bundle-retire.tests.ps1`；v2.30.0：新增 `snapshot-backup`（把 NAS 工作樹未 commit 的內容以暫存 index 備份成 `backup/pre-sync-<ts>` 分支並推上游驗證，`-Align` 另存 tar 後把工作樹清乾淨）與 `archive-branch`（不會 merge 的分支在 NAS 與上游改名為 `archive/<b>`，驗證後才刪舊名，內容不丟）；git-fix 不再需要原生 ssh；測試 `tests/snapshot-archive.tests.ps1`；v2.29.0：新增唯讀 `branch-heads`（列出 NAS 工作樹與上游的 `refs/heads`）與 `push-branch`（不 force，把指定分支在 NAS 與上游補成同一個 SHA，分歧、缺漏、被 secret scanner 擋都失敗且不動兩邊）；測試 `tests/branch-sync.tests.ps1`；v2.28.0：新增 `reclaim-uploads`——`push-files` 留在 NAS 主樹的自己的殘留，僅在工作副本與呼叫端本機檔逐位元相同時才還原／移除，任何一條無法證明是自己的就整批 BLOCKED 不動；測試 `tests/self/reclaim-uploads-behavior.ps1`、`tests/reclaim-uploads.tests.ps1`；v2.27.0：新增 `realign-main-tree`——分歧的 NAS 主工作樹，逐 commit 逐檔證明本地獨有 commit 的內容上游已有同一份 blob 才對齊到上游 tip，否則停下並列出差異，測試 `tests/self/realign-main-tree-behavior.ps1`、`tests/realign-main-tree.tests.ps1`；v2.26.0：帶 `-BaseCommit` 時上傳守門只看上游、不再看 `.basehash` sidecar，缺 sidecar、sidecar 過時或殘留舊 sidecar 都不再被拒，新測試 `tests/sidecar-free-upload.tests.ps1`；前一版 v2.25.0 讓 `fetch-upstream-ref` 與 `merge-ff` 取得真正的上游 tip：NAS 主工作樹落後時報 `MAIN TREE LAGS UPSTREAM`，`merge-ff` 以 HEAD 實測核對；前一版 v2.24.1 為 SPEC gate 最終修正：所有重試路徑先查狀態再動作（revert-and-sync、rebase-continue、merge-ff、delete-branch 無事可做回 ALREADY_SYNCED，detached push 與 temp-worktree 建立重試先探測），push 後探測未確認上游 tip 的發布回 PARTIAL / PUBLISHED_UNVERIFIED 而非 COMPLETED，SKILL.md 的 `-Force` 與 COMPLETED 敘述更正，新增 permission hook 呼叫形式測試；v2.24.0 為文件與死碼清理：移除只作用於舊 claude-skills repo 的 taxonomy rule engine 與 auto-skill-sync 死碼、companion 腳本退役移入 `archive/`、SKILL.md 新增 action 選擇表，各 action 行為不變；publish 的 pull 步驟自 AC5 起不再使用 `--autostash`（下列 v2.17.0／v2.18.1 為當時的歷史描述）；v2.23.0 在 `sync-upload-ahead` 發布成功後，對 FileMap 的 `local` 若是本機 clone 內該已發布路徑的工作副本且 blob 與發布 commit 相同就還原（印 `RESTORED:`），blob 不同只印 `LEFT:` 不動，發布流程不再在 clone 留下已發布檔的未提交副本，測試 `tests/self/publish-restore-local-copy.ps1`；v2.22.1 修正 `fetch-upstream-ref` 在沒有 config.json、不帶身分參數時仍先讀身分設定而失敗：local-only 判斷移到讀 config 之前，其他 action 行為不變，測試 `tests/self/fetch-upstream-ref-no-identity-config.ps1`；v2.22.0 新增 Upload guard（見下一條）；v2.21.0 新增 Upstream baseline rule（見下一條）；v2.20.0 新增 `read -Ref`：`-Action read -Ref <ref>` 讀取該 ref 已 commit 的內容並登記同一基準的 baseline，詳見下一條；v2.19.0 新增 `merge-ff`：NAS 主工作樹乾淨時，用 `git merge --ff-only` 把 NAS 側分支（裸名稱）或剛 fetch 的上游（`origin/<目前分支>`）快轉進目前分支，不 push；髒樹、detached HEAD、分支不存在、非 HEAD 後代一律拒絕；`delete-branch` 遇到上游沒有的 NAS 專屬分支時略過第二跳、仍刪本地；測試 `tests/merge-ff.tests.ps1`（live NAS 拋棄式 repo）；v2.18.1 為 `rebase-continue` 推送補強：卡住期間上游前進導致 push 被拒時，照 publish 的 pull 步驟（`pull --rebase --autostash`）整合一次再推，整合又衝突就停在 rebase 中並列出未合併檔，改好後再跑一次；已無 rebase 但有未推 commit 時直接走推送段、不需 `-Paths`；測試 `tests/rebase-continue.tests.ps1` R5／R6；v2.18.0 新增 `rebase-continue`：NAS 主工作樹停在 rebase 衝突時，先用 `write` 把衝突檔改好，再用本動作收尾；`-Paths` 必須剛好等於未合併檔清單、檔內不得殘留衝突標記，才會 `git add`＋`rebase --continue`＋依分支名 push，取代「請使用者允許原生 ssh」；測試 `tests/rebase-continue.tests.ps1`（live NAS 拋棄式 repo）；v2.17.1 為純文件：SKILL.md 新增 Bash 工具呼叫慣例——一律以 `powershell -NoProfile -File "<入口>" -Action ...` 直接呼叫入口，不用變數前綴＋`-Command "& $backend"`、不加 `export MSYS_NO_PATHCONV` 前綴，才會命中既有 `-File` allow rule，不新增任何 allow rule；測試 `tests/self/synology-git-backend-call-convention-v2171.ps1`；v2.17.0 為 publish 的 pull 步驟改成 `git pull --rebase --autostash origin <目前分支>`：peer session 的 unstaged／staged 髒檔不再造成 `cannot pull with rebase: You have unstaged changes`，多值 `branch.<n>.merge` 不再出現 `Cannot rebase onto multiple branches`；push 同樣指定分支名（含 `-SkipRebase`／staged 殘留而跳過 rebase 時，只要分支存在於 origin）；detached HEAD 或分支不在 origin 時退回不帶分支名的 `--autostash` 並印 WARNING；autostash 無法乾淨還原時保留 stash 並印 WARNING、commit 仍會推送；peer 原本已 staged 的變更經 autostash 還原後變成 unstaged（內容與刪除都保留，只是 index 狀態需重新 add）；`-SkipRebase` 不跑 pull 的行為不變；測試 `tests/publish-pull-autostash.tests.ps1`（live NAS 拋棄式 repo）；v2.16.0 新增連線參數預設身分：`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` 省略時由 `identity-defaults.ps1` 的 `Resolve-IdentityDefaults` 從 backend 自己的 `%APPDATA%\synology-git-backend\config.json`（`remoteHost`/`port`/`sshUser`/`sshKey`；環境變數 `SGB_CONFIG_PATH` 可覆寫路徑）補齊，只讀這一份檔、不讀其他資產的 config；顯式參數永遠優先；`-RemoteRoot` 永遠不從 config 補、仍須明示；config 不存在或缺欄位時報錯並點名欄位與預期路徑；測試 `tests/identity-defaults.tests.ps1`（離線）與 `tests/identity-defaults-live.tests.ps1`（live，在 NAS 的 /tmp/sgb-* 拋棄式 repo 內執行、結束即移除，NAS 不可達時 SKIP）；v2.15.0（v2.15.0 新增 opt-in `sync-upload-ahead -TempWorktree`：NAS 主工作樹有無關髒改動時改走一次性 detached worktree 發布；僅在髒檔與上傳/刪除範圍重疊時拒絕；`-SkipRebase` 在此模式無效、NAS 本地分支會落後 origin 直到下次 pull（`read`/`verify-published`/`diff-paths`/`nas-rev-sync` 在此之前看到舊內容）、dirty probe 與建 worktree 之間有 TOCTOU 視窗、與 peer 共用 `.git` 的 ref/worktree 鎖仍可能衝突；稽核寫入 `publish-tempworktree-audit.log` 或 `-AuditLogPath`；wrapper 一律傳 `-Force`；預設行為不變；v2.14.1 為 publish 大量 `-Paths` 分塊；v2.14.0 為 `remove`/`remove-commit` 順手清掉變空的父目錄、`write`/`write-commit` 上傳後驗證遠端檔案大小；v2.12.0 新增 `nas-rev-sync`/`nas-commit-native`/`sync-upload-ahead` 三個動作時 bump；v2.13.0 為 publish 已 staged 刪除／rename 舊路徑修復；v2.13.1 為 Git Bash `-RemoteRoot` 路徑被 MSYS 改寫的自動還原；v2.13.2 為 Git Bash 本機路徑參數 `/c/...` 自動轉 `C:\...`）
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/README.md: - `synology-git-backend.ps1` 提供 38 個契約動作（status / read / write / list / remove / move / publish / describe / rev-parse / diff-paths / find / grep / log / archive-plan / revert-and-sync / push-files / verify-published / delete-branch / write-commit / remove-commit / nas-rev-sync / nas-commit-native / sync-upload-ahead / rebase-continue / merge-ff / fetch-upstream-ref / realign-main-tree / reclaim-uploads / branch-heads / push-branch / snapshot-backup / archive-branch / bundle-branch / retire-branch / queue-hold / queue-release / sync-local-clone / record-note），寫入類動作全部帶 baseline-guard（`remove`/`remove-commit`/`nas-commit-native` 除外——刪除操作、以及直接 commit 既有 dirty 內容的操作，沒有單一「新內容」blob 可比對雜湊，語意由 SKILL.md 定義）
skill/synology-git-backend/README.md: - Header 版本、`describe` 輸出的 `version`、SKILL.md frontmatter `version` 三處必須一致；三者目前已一併收斂到 v2.34.0（v2.34.0：新增 `sync-local-clone`（realign → 驗證發布 sha 在 origin/master → 建 backup branch → 才 reset 本機 clone，任一步失敗不動 clone 並寫「git 排隊」表）與 `record-note`（`-Summary`／`-Detail` 寫一列 NOTE，密碼類字串先遮掉），測試 `tests/sync-local-clone-record-note.tests.ps1`；v2.33.0：git 排隊分頁加 I..M 欄，見下方 v2.33.0 條；v2.32.0：新增 git 排隊試算表（`git-queue-sheet.ps1`，見下一條）與 `queue-hold`／`queue-release` 兩個動作，測試 `tests/git-queue-sheet.tests.ps1`、`tests/self/git-queue-sheet-v2320.ps1`；v2.31.0：新增 `bundle-branch`（把 NAS 分支存成可還原驗證過的 git bundle 到 `/home/jenkins/git-bundles/<repo>/`）與 `retire-branch`（不 force、tip 必須吻合，在上游與 NAS 一起刪分支）；測試 `tests/bundle-retire.tests.ps1`；v2.30.0：新增 `snapshot-backup`（把 NAS 工作樹未 commit 的內容以暫存 index 備份成 `backup/pre-sync-<ts>` 分支並推上游驗證，`-Align` 另存 tar 後把工作樹清乾淨）與 `archive-branch`（不會 merge 的分支在 NAS 與上游改名為 `archive/<b>`，驗證後才刪舊名，內容不丟）；git-fix 不再需要原生 ssh；測試 `tests/snapshot-archive.tests.ps1`；v2.29.0：新增唯讀 `branch-heads`（列出 NAS 工作樹與上游的 `refs/heads`）與 `push-branch`（不 force，把指定分支在 NAS 與上游補成同一個 SHA，分歧、缺漏、被 secret scanner 擋都失敗且不動兩邊）；測試 `tests/branch-sync.tests.ps1`；v2.28.0：新增 `reclaim-uploads`——`push-files` 留在 NAS 主樹的自己的殘留，僅在工作副本與呼叫端本機檔逐位元相同時才還原／移除，任何一條無法證明是自己的就整批 BLOCKED 不動；測試 `tests/self/reclaim-uploads-behavior.ps1`、`tests/reclaim-uploads.tests.ps1`；v2.27.0：新增 `realign-main-tree`——分歧的 NAS 主工作樹，逐 commit 逐檔證明本地獨有 commit 的內容上游已有同一份 blob 才對齊到上游 tip，否則停下並列出差異，測試 `tests/self/realign-main-tree-behavior.ps1`、`tests/realign-main-tree.tests.ps1`；v2.26.0：帶 `-BaseCommit` 時上傳守門只看上游、不再看 `.basehash` sidecar，缺 sidecar、sidecar 過時或殘留舊 sidecar 都不再被拒，新測試 `tests/sidecar-free-upload.tests.ps1`；前一版 v2.25.0 讓 `fetch-upstream-ref` 與 `merge-ff` 取得真正的上游 tip：NAS 主工作樹落後時報 `MAIN TREE LAGS UPSTREAM`，`merge-ff` 以 HEAD 實測核對；前一版 v2.24.1 為 SPEC gate 最終修正：所有重試路徑先查狀態再動作（revert-and-sync、rebase-continue、merge-ff、delete-branch 無事可做回 ALREADY_SYNCED，detached push 與 temp-worktree 建立重試先探測），push 後探測未確認上游 tip 的發布回 PARTIAL / PUBLISHED_UNVERIFIED 而非 COMPLETED，SKILL.md 的 `-Force` 與 COMPLETED 敘述更正，新增 permission hook 呼叫形式測試；v2.24.0 為文件與死碼清理：移除只作用於舊 claude-skills repo 的 taxonomy rule engine 與 auto-skill-sync 死碼、companion 腳本退役移入 `archive/`、SKILL.md 新增 action 選擇表，各 action 行為不變；publish 的 pull 步驟自 AC5 起不再使用 `--autostash`（下列 v2.17.0／v2.18.1 為當時的歷史描述）；v2.23.0 在 `sync-upload-ahead` 發布成功後，對 FileMap 的 `local` 若是本機 clone 內該已發布路徑的工作副本且 blob 與發布 commit 相同就還原（印 `RESTORED:`），blob 不同只印 `LEFT:` 不動，發布流程不再在 clone 留下已發布檔的未提交副本，測試 `tests/self/publish-restore-local-copy.ps1`；v2.22.1 修正 `fetch-upstream-ref` 在沒有 config.json、不帶身分參數時仍先讀身分設定而失敗：local-only 判斷移到讀 config 之前，其他 action 行為不變，測試 `tests/self/fetch-upstream-ref-no-identity-config.ps1`；v2.22.0 新增 Upload guard（見下一條）；v2.21.0 新增 Upstream baseline rule（見下一條）；v2.20.0 新增 `read -Ref`：`-Action read -Ref <ref>` 讀取該 ref 已 commit 的內容並登記同一基準的 baseline，詳見下一條；v2.19.0 新增 `merge-ff`：NAS 主工作樹乾淨時，用 `git merge --ff-only` 把 NAS 側分支（裸名稱）或剛 fetch 的上游（`origin/<目前分支>`）快轉進目前分支，不 push；髒樹、detached HEAD、分支不存在、非 HEAD 後代一律拒絕；`delete-branch` 遇到上游沒有的 NAS 專屬分支時略過第二跳、仍刪本地；測試 `tests/merge-ff.tests.ps1`（live NAS 拋棄式 repo）；v2.18.1 為 `rebase-continue` 推送補強：卡住期間上游前進導致 push 被拒時，照 publish 的 pull 步驟（`pull --rebase --autostash`）整合一次再推，整合又衝突就停在 rebase 中並列出未合併檔，改好後再跑一次；已無 rebase 但有未推 commit 時直接走推送段、不需 `-Paths`；測試 `tests/rebase-continue.tests.ps1` R5／R6；v2.18.0 新增 `rebase-continue`：NAS 主工作樹停在 rebase 衝突時，先用 `write` 把衝突檔改好，再用本動作收尾；`-Paths` 必須剛好等於未合併檔清單、檔內不得殘留衝突標記，才會 `git add`＋`rebase --continue`＋依分支名 push，取代「請使用者允許原生 ssh」；測試 `tests/rebase-continue.tests.ps1`（live NAS 拋棄式 repo）；v2.17.1 為純文件：SKILL.md 新增 Bash 工具呼叫慣例——一律以 `powershell -NoProfile -File "<入口>" -Action ...` 直接呼叫入口，不用變數前綴＋`-Command "& $backend"`、不加 `export MSYS_NO_PATHCONV` 前綴，才會命中既有 `-File` allow rule，不新增任何 allow rule；測試 `tests/self/synology-git-backend-call-convention-v2171.ps1`；v2.17.0 為 publish 的 pull 步驟改成 `git pull --rebase --autostash origin <目前分支>`：peer session 的 unstaged／staged 髒檔不再造成 `cannot pull with rebase: You have unstaged changes`，多值 `branch.<n>.merge` 不再出現 `Cannot rebase onto multiple branches`；push 同樣指定分支名（含 `-SkipRebase`／staged 殘留而跳過 rebase 時，只要分支存在於 origin）；detached HEAD 或分支不在 origin 時退回不帶分支名的 `--autostash` 並印 WARNING；autostash 無法乾淨還原時保留 stash 並印 WARNING、commit 仍會推送；peer 原本已 staged 的變更經 autostash 還原後變成 unstaged（內容與刪除都保留，只是 index 狀態需重新 add）；`-SkipRebase` 不跑 pull 的行為不變；測試 `tests/publish-pull-autostash.tests.ps1`（live NAS 拋棄式 repo）；v2.16.0 新增連線參數預設身分：`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` 省略時由 `identity-defaults.ps1` 的 `Resolve-IdentityDefaults` 從 backend 自己的 `%APPDATA%\synology-git-backend\config.json`（`remoteHost`/`port`/`sshUser`/`sshKey`；環境變數 `SGB_CONFIG_PATH` 可覆寫路徑）補齊，只讀這一份檔、不讀其他資產的 config；顯式參數永遠優先；`-RemoteRoot` 永遠不從 config 補、仍須明示；config 不存在或缺欄位時報錯並點名欄位與預期路徑；測試 `tests/identity-defaults.tests.ps1`（離線）與 `tests/identity-defaults-live.tests.ps1`（live，在 NAS 的 /tmp/sgb-* 拋棄式 repo 內執行、結束即移除，NAS 不可達時 SKIP）；v2.15.0（v2.15.0 新增 opt-in `sync-upload-ahead -TempWorktree`：NAS 主工作樹有無關髒改動時改走一次性 detached worktree 發布；僅在髒檔與上傳/刪除範圍重疊時拒絕；`-SkipRebase` 在此模式無效、NAS 本地分支會落後 origin 直到下次 pull（`read`/`verify-published`/`diff-paths`/`nas-rev-sync` 在此之前看到舊內容）、dirty probe 與建 worktree 之間有 TOCTOU 視窗、與 peer 共用 `.git` 的 ref/worktree 鎖仍可能衝突；稽核寫入 `publish-tempworktree-audit.log` 或 `-AuditLogPath`；wrapper 一律傳 `-Force`；預設行為不變；v2.14.1 為 publish 大量 `-Paths` 分塊；v2.14.0 為 `remove`/`remove-commit` 順手清掉變空的父目錄、`write`/`write-commit` 上傳後驗證遠端檔案大小；v2.12.0 新增 `nas-rev-sync`/`nas-commit-native`/`sync-upload-ahead` 三個動作時 bump；v2.13.0 為 publish 已 staged 刪除／rename 舊路徑修復；v2.13.1 為 Git Bash `-RemoteRoot` 路徑被 MSYS 改寫的自動還原；v2.13.2 為 Git Bash 本機路徑參數 `/c/...` 自動轉 `C:\...`）
skill/synology-git-backend/README.md: - MEMORY `[[reference-asset-storage-path-synology-git-backend-script]]` 是本機安裝路徑的權威來源；原本記載在此的兩筆舊 MEMORY slug 經 2026-10-02 全文搜尋確認已不存在、已從 SKILL.md 的 Related MEMORY slugs 表移除（細節見 SKILL.md 同表下方附註）；呼叫慣例請見本檔下方「呼叫慣例與已知陷阱」一節
skill/synology-git-backend/README.md: - Action 選擇與阻擋處理（SPEC 第 4 節；表格與完整規則在 SKILL.md「Action selection」）：單檔更新用 `write`、單檔上傳＋提交＋發布用 `write-commit`、單路徑刪除並發布用 `remove-commit`、多檔批次發布用 `push-files`、多檔上傳 NAS 成單一 commit 用 `sync-upload-ahead`、提交遠端既有的指定路徑用 `publish -Paths`、驗證第二跳用 `verify-published`、檢查 NAS 工作樹用 `nas-rev-sync`；範圍外 dirty files 預設停止，`-IgnoreNoise` 與 `-Force` 是不同的旗標、都不是一般故障排除手段，失敗時只照結果的 `safe_next_action` 做下一步，不改用 `-Force`、盲目重試、換 action 或加寬 allow rule；呼叫端只在結果 `published: true` 且 `verified: true`、並且 `verify-published`（NAS 工作樹用 `nas-rev-sync`）通過後才可回報任務完成；後端結果的 `status: COMPLETED` 是 action status（該 action 自己的步驟做完），不是呼叫端的 completion claim：`COMPLETED` 且 `published: false` 表示什麼都沒發布（dry-run rehearsal、`merge-ff`、`write` 等），push 後探測未確認上游 tip 則回 `PARTIAL` / `PUBLISHED_UNVERIFIED`；`-Force` 只跳過三個拒絕（`.basehash` 基準檢查、`move` 目的地已存在、`archive-plan` 同日碰撞），不豁免 upload-guard
skill/synology-git-backend/README.md: - Git Bash 呼叫本工具不需要 `export MSYS_NO_PATHCONV=1`／`MSYS2_ARG_CONV_EXCL='*'` 前綴（SKILL.md「呼叫慣例」）：`-RemoteRoot` 被 MSYS 改寫時由 `Resolve-RemoteRoot` 自動還原（v2.13.1+），本機路徑參數 `-LocalFile`/`-MessageFile`/`-SshKey`/`-FileMapFile`/`-AuditLogPath` 若收到 `/c/...` 由 `Resolve-LocalPath` 自動轉成 `C:\...`（v2.13.2+）；只有 `/tmp` 開頭的 `-RemoteRoot` 要寫成 `//tmp/...`
skill/synology-git-backend/README.md: - SPEC 基準版本：`Synology-git-backend-SPEC.md` 目前記載的基準版本是 `v2.17.1`；本資產目前為 v2.26.0，SPEC 與較舊的 item 文字衝突時以 SPEC 為準
skill/synology-git-backend/SKILL.md: description: PowerShell script asset -- synology-git backend for asset-storage-path. Main entry is `synology-git-backend.ps1`; SKILL.md documents capabilities.
skill/synology-git-backend/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-git-backend.ps1` and its 38 contract actions; this SKILL.md is the entry map, not the runtime.
skill/synology-git-backend/SKILL.md: $backend = Join-Path $env:USERPROFILE '.claude\skills\synology-git-backend\synology-git-backend.ps1'
skill/synology-git-backend/SKILL.md: powershell -NoProfile -File "<home>\.claude\skills\synology-git-backend\synology-git-backend.ps1" -Action <action> -RemoteRoot <repo-abs-path> ...
skill/synology-git-backend/SKILL.md: Why: the permission allow rules match the command prefix `powershell -NoProfile -File *synology-git-backend.ps1*` (and the same with `-ExecutionPolicy Bypass`). Only the direct `-File` shape matches; every wrapped shape misses the rule and prompts. Never answer a prompt storm by adding a broad allow rule for the wrapped shapes (`powershell -Command *`, `export *`, `cd * && git *`) -- that would allow arbitrary commands; fix the call shape instead.
skill/synology-git-backend/SKILL.md: Rule: before any change to `synology-git-backend.ps1` is published, run the script with the baseline file; the run must show neither NEW nor STALE. When a change fixes a baselined violation, remove its lines from `baseline-subjects.txt` in the same change (the baseline may only shrink; never add a line to hide a new violation, fix the backend instead). `tests/self/synology-git-backend-spec-gate-no-new.ps1` enforces this through `run-self-tests.ps1`: it fails on exit 2, 3 or 4.
skill/synology-git-backend/SKILL.md: - **Git queue sheet and `queue-hold` / `queue-release` actions (v2.32.0, NEW)** -- `git-queue-sheet.ps1` keeps one row per publish in a Synology Office sheet tab (columns: token, machine, repo, action, status, entered, heartbeat, result; times UTC). Every mutating action that takes the NAS lock (not `-DryRun`, not `fetch-upstream-ref`) enters the queue first: FIFO per repo, rows of other repos never block; a same-repo row ahead whose heartbeat is older than 600 s is marked stale (`STALE_TAKEOVER:<token>`) and skipped; the heartbeat is refreshed at most once per 60 s while waiting or holding; waiting past `-LockTimeoutSec` ends `LOCK_TIMEOUT` naming the row ahead. On exit the row is closed done with a result: `OK <sha7>`, `FAIL:<code>`, `LOCK_TIMEOUT:<holder>` or `OTHER:<status> <code>`, plus any of `CUT_IN:<lock owner>` (NAS lock held outside the queue), `PUSHED_UNDER:<sha7 author>` (upstream moved under a stale base), `ROW_LOST`, `ROW_CHANGED:<old>`, `STOLEN:<who>`. If the sheet cannot be read or written, one `WARN: git queue sheet unavailable ... SHEET_DOWN` line is printed, the action goes on with the NAS lock only, and the result is kept in a local backlog file that the next working call appends as a done row. `queue-hold` prints `QUEUE_TOKEN <token>` and keeps the row held across several calls (pass `-QueueToken <token>` to each; `queue-hold -QueueToken` refreshes the heartbeat); `queue-release -QueueToken <token>` closes it. Environment: `SGB_QUEUE=off` disables the queue (queue actions answer `QUEUE_OFF`), `SGB_QUEUE_SHEET` / `SGB_QUEUE_TAB` / `SGB_QUEUE_CLI` select the sheet, tab and CLI, `SGB_QUEUE_POLL_SEC` / `SGB_QUEUE_BACKLOG` tune polling and the backlog path; `SGB_QUEUE_FAKE_FILE` / `SGB_QUEUE_FAKE_FAIL` are test hooks, and the offline fixture keeps the queue off unless a test sets one of them. Known limit: rows are read from row 1 of the tab (header in row 1). Tests: `tests/git-queue-sheet.tests.ps1` (offline) and `tests/self/git-queue-sheet-v2320.ps1`.
skill/synology-git-backend/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for the current session.
skill/synology-git-backend/SKILL.md: 2. If the current task conflicts with `README.md` bullets, stop and clarify with the user before proceeding.
skill/synology-git-backend/SKILL.md: 1. Read `README.md` -- understand the intended outcome for this session.
skill/synology-git-backend/SKILL.md: 3. Self-review against `README.md`'s goal bullets before declaring done.
skill/synology-git-backend/SKILL.md: `/sgb-spec-gate` checks this skill against `Synology-git-backend-SPEC.md` (the SPEC; it wins over any older item text). The question, answer and verdict rules are owned by `[[gate]]`; this section only lists the questions. Questions sgb-2..9 are judged from the files named in each question.
REFERENCED-FILES:
commands/auto-project-run.md
commands/close-check-rumi.md
commands/memory-consolidate.md
commands/sgb-spec-gate.md
project/space-install/README.md
project/synology-agent-script-maintain/README.md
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
skill/permission-lifecycle/archive/v1.6.2/SKILL.md
skill/permission-lifecycle/archive/v1.7.0/README.md
skill/permission-lifecycle/archive/v1.7.0/SKILL.md
skill/permission-lifecycle/README.md
skill/permission-lifecycle/SKILL.md
skill/synology-agent-script/README.md
skill/synology-agent-script/SKILL.md
skill/synology-git-backend/README.md
skill/synology-git-backend/SKILL.md
CHECK-REFERENCES: exit=0 paths=5 files=25
```
exit=0
- check-references 逐檔複核：REFERENCED-FILES 內的檔案僅提到 sgb 腳本名／連結，語意不受新增 action 與 v2.34.0 影響；掃出的 2.33.0／36 action 字樣只剩 README／SKILL 內的歷史版本說明，無需修改。

Label: self-tests synology-git-backend
Recorded command: powershell -NoProfile -ExecutionPolicy Bypass -File C:/Users/Synology/.claude/agent-framework/skills/execute-item/script/run-self-tests.ps1 -AssetPath C:/Users/Synology/.claude/agent-space-rumi/skill/synology-git-backend
```text
GREEN check-remote-sync-paths-and-eol.ps1
GREEN docs-real-upstream-tip.ps1
GREEN fetch-upstream-ref-no-identity-config.ps1
GREEN fetch-upstream-ref-real-tip.ps1
GREEN git-queue-fail-detail-v2330.ps1
GREEN git-queue-sheet-v2320.ps1
GREEN merge-ff-head-verified.ps1
GREEN publish-restore-local-copy.ps1
GREEN realign-main-tree-behavior.ps1
GREEN reclaim-uploads-behavior.ps1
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
SELF-TESTS: run=34 green=34 red=0
SELF-TESTS-EXIT: 0
```
exit=0

Label: check-references all changed
Recorded command: powershell -NoProfile -ExecutionPolicy Bypass -File C:/Users/Synology/.claude/skills/project-run/script/check-references.ps1 -RepoRoot C:/Users/Synology/.claude/agent-space-rumi -Paths project/synology-agent-script-maintain/README.md,project/synology-agent-script-maintain/Synology-git-backend-SPEC.md,project/synology-agent-script-maintain/items/todo-sgb-sync-local-clone-and-record-note-20261119/_audit.log,project/synology-agent-script-maintain/items/todo-sgb-sync-local-clone-and-record-note-20261119/item.md,skill/synology-git-backend/README.md,skill/synology-git-backend/SKILL.md,skill/synology-git-backend/git-queue-sheet.ps1,skill/synology-git-backend/synology-git-backend.ps1,skill/synology-git-backend/tests/dryrun-contract.tests.ps1,skill/synology-git-backend/tests/git-queue-sheet.tests.ps1,skill/synology-git-backend/tests/spec-gate/check-sgb-spec.ps1,skill/synology-git-backend/tests/sync-local-clone-record-note.tests.ps1
```text
README.md: Already a pro? Just edit this README.md and make it your own. Want to make it easy? [Use the template at the bottom](#editing-this-readme)!
README.md: Already a pro? Just edit this README.md and make it your own. Want to make it easy? [Use the template at the bottom](#editing-this-readme)!
commands/auto-project-run.md: 1. `STATE.md`／`README.md` 明示的核心參照文件（例如 `AGENT-ENVIRONMENT-ARCHITECTURE.md`）。
commands/auto-project-run.md: 3. 專案所維護的 asset 的 `README.md`／`SKILL.md`（以及其 command 檔）。
commands/auto-project-run.md: 對每個仍待辦的項目，檢查它要修改的範圍（會動到的檔案、資產、環境）是不是本專案的負責範圍。負責範圍以 review-0 的核心文件為準（例如 `STATE.md` 的「範疇」段、`README.md`、`TARGET.md`）。
commands/auto-project-run.md: - **不在範圍內，且能確定負責的專案**（依據本專案核心文件、或對方專案 `STATE.md` 的「範疇」段／`README.md`；分列、切 task、本地佇列的機制 item 屬 token-saving，見 review-3）：移到該專案。
commands/auto-project-run.md: 讀 `STATE.md` 與 `items/` 底下每一項（含資料夾形式的 `items/<prefix>-<slug>/item.md`）。逐項對照核心文件與 repo／環境的實際狀態，判定為以下其一，每一種對應一個封存前綴（`[[asset-set]]` §1「Archive-only prefixes」）：
commands/auto-project-run.md: 執行指示不寫分列、切 task 或重切的步驟：這些是本地佇列（review-4 的 split-all 與 Worker 串接）的職責；`/project-run` 在 `--handoff` 回收後直接處理 item 目標（2026-11-10 使用者：「project-run 執行的時候做回收之後就直接處理 item 目標」「分切的責任歸類是 /home/jenkins/agent-framework/commands/local-item.md 的職責」）。
commands/auto-project-run.md: 1. `STATE.md`／`README.md` 明示的核心參照文件（例如 `AGENT-ENVIRONMENT-ARCHITECTURE.md`）。
commands/auto-project-run.md: 3. 專案所維護的 asset 的 `README.md`／`SKILL.md`（以及其 command 檔）。
commands/auto-project-run.md: 對每個仍待辦的項目，檢查它要修改的範圍（會動到的檔案、資產、環境）是不是本專案的負責範圍。負責範圍以 review-0 的核心文件為準（例如 `STATE.md` 的「範疇」段、`README.md`、`TARGET.md`）。
commands/auto-project-run.md: - **不在範圍內，且能確定負責的專案**（依據本專案核心文件、或對方專案 `STATE.md` 的「範疇」段／`README.md`；分列、切 task、本地佇列的機制 item 屬 token-saving，見 review-3）：移到該專案。
commands/auto-project-run.md: 3. 專案所維護的 asset 的 `README.md`／`SKILL.md`（以及其 command 檔）。
commands/auto-project-run.md: - 由沒參與本輪改動、唯讀的 fresh subagent 回答，只給位置（simply-check 的 `SKILL.md`、targets、sources），不給說明；一個 subagent 可一次答多個 item，每個 item 一行答案。主 session 不自己回答，答案行原樣帶到 review-8。
commands/auto-project-run.md: 跑 `python3 skill/auto-project-run/script/list_runnable.py <專案根目錄> [--base <資料夾>]`，它依共用「item 內的交接段」的定義逐項判定（輸出格式見 `skill/auto-project-run/SKILL.md`）。處理過的 item 會因封存或新增 `- [ ]` 待裁決而不再列入。`RUNNABLE-COUNT 0` 就跳到 run-8，否則從 `RUNNABLE` 裡選（2026-10-30 使用者裁示「先改機制／提案 1 照你說的方式修改」，原文見 `skill/auto-project-run/USER-PROMPT.md`）。
commands/close-check-rumi.md: 1. 執行 `skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath <本專案目錄> -FixOrphan`。腳本以檔名為鍵，對每個 ORPHANED 檔案補一列索引（冪等，重複執行不會重複列），並輸出 `FIXED: <path>`；排除 `README.md` 與 `_` 開頭檔案。
commands/close-check-rumi.md: 1. 執行 `skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath <本專案目錄> -FixOrphan`。腳本以檔名為鍵，對每個 ORPHANED 檔案補一列索引（冪等，重複執行不會重複列），並輸出 `FIXED: <path>`；排除 `README.md` 與 `_` 開頭檔案。
commands/memory-consolidate.md: | SKILL | 描述「做某件事該怎麼做／要避開什麼」，且有對應的現有 SKILL（掃 `~/.claude/skills/*/SKILL.md` 與 agent-space-rumi、agent-framework 的 `skill/`） | 併入該 SKILL 的 SKILL.md；慣例見 `asset-set` SKILL（規則放 SKILL.md、累積的踩雷放 wiki） |
commands/sgb-spec-gate.md: description: Check synology-git-backend against Synology-git-backend-SPEC.md - run the mechanical script, then answer sgb-2..9 yes/no with evidence.
commands/sgb-spec-gate.md:    Baseline mode: add `-BaselineFile "<skill-root>\tests\spec-gate\baseline-subjects.txt"`. The script then prints `NEW <check-id> <subject>` for a violation the baseline does not list and `STALE <check-id> <subject>` for a baseline entry that no longer occurs; exit 3 = NEW, exit 4 = STALE only, exit 1 = only baselined violations remain, exit 0 = none remain, exit 2 = usage error. Run it with the baseline before publishing any change to `synology-git-backend.ps1`; the baseline file may only shrink.
commands/sgb-spec-gate.md: powershell -NoProfile -File "<skill-root>\tests\spec-gate\check-sgb-spec.ps1" -SpecPath "<SpecPath>" -BaseRef <BaseRef> -DeployRoot "<claude-home>"
project/space-install/README.md:   `agent-workspace-maintain` 專案負責，見該專案 `README.md`）
project/space-install/README.md:   `agent-workspace-maintain` 專案負責，見該專案 `README.md`）
project/synology-agent-script-maintain/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
skill/auto-project-run/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/auto-project-run/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/auto-project-run/SKILL.md: Run mode step run-1. Read-only. Walks `items/` (base inferred from `STATE.md` links, or given by `--base`), takes every file-form `<prefix>-x.md` and folder-form `<prefix>-x/item.md` whose prefix is `todo-`, `contract-`, `plan-`, `execute-` or `qa-`, and classifies it by the item handoff sections defined in `commands/auto-project-run.md`:
skill/auto-project-run/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/auto-project-run/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/close-check-rumi-scan/README.md: - 每個 item 剛好一列，格式為 `RESULT<TAB>檔名<TAB>說明`，依檔名排序；`README.md`、底線開頭的檔、非 `.md` 檔不算 item。
skill/close-check-rumi-scan/README.md: - 每個 item 剛好一列，格式為 `RESULT<TAB>檔名<TAB>說明`，依檔名排序；`README.md`、底線開頭的檔、非 `.md` 檔不算 item。
skill/close-check-rumi-scan/SKILL.md: 1. Read `README.md` to confirm what "done" looks like.
skill/close-check-rumi-scan/SKILL.md: - Reads every `*.md` in `<items-dir>` except `README.md` and names starting with `_`.
skill/close-check-rumi-scan/SKILL.md: - An item is enforced when its name is `close-check-rumi-item-<YYYYMMDD-HHMMSS>-<4hex>-<slug>.md` with a timestamp at or after the cutoff (default `20261021-000000`, `--from` overrides it). Every other `*.md` (legacy numbering, older timestamps, `README.md`, names starting with `_`) is skipped and only counted. `--only` limits the candidates to the named files.
skill/close-check-rumi-scan/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/close-check-rumi-scan/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/close-check-rumi-scan/SKILL.md: python3 script/convert_block.py extract  <item.md>
skill/close-check-rumi-scan/SKILL.md: python3 script/convert_block.py cases    <item.md> [<item.md> ...]
skill/close-check-rumi-scan/SKILL.md: python3 script/convert_block.py assemble <item.md> <directions.tsv>
skill/close-check-rumi-scan/SKILL.md: python3 script/convert_block.py apply    <item.md> <directions.tsv>
skill/close-check-rumi-scan/SKILL.md: 1. Read `README.md` to confirm what "done" looks like.
skill/close-check-rumi-scan/SKILL.md: - Reads every `*.md` in `<items-dir>` except `README.md` and names starting with `_`.
skill/close-check-rumi-scan/SKILL.md: - An item is enforced when its name is `close-check-rumi-item-<YYYYMMDD-HHMMSS>-<4hex>-<slug>.md` with a timestamp at or after the cutoff (default `20261021-000000`, `--from` overrides it). Every other `*.md` (legacy numbering, older timestamps, `README.md`, names starting with `_`) is skipped and only counted. `--only` limits the candidates to the named files.
skill/close-check-rumi-scan/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/close-check-rumi-scan/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/git-fix/SKILL.md: Read `README.md` first to confirm the goal: four repos, three layers, fully synced. Deploy-layer method details belong to agent-framework's `framework-lifecycle` skill (`## Install flow`); this file records the order and the judgment calls.
skill/git-fix/SKILL.md: 1. Read `README.md`.
skill/git-fix/SKILL.md:    - This session's own, or traceable through `git log` / `_audit.log` / STATE / items to an author session that has ended with complete content (for example an execute-item branch logged `COMPLETE`) -> publish it with wrapper `git-sync-upload-ahead` (it rebases a clean diverged clone onto `origin/<branch>` and checks the result with `verify-published`).
skill/git-fix/SKILL.md: Anything not fixed or merely set aside (a `backup/pre-sync-*` branch with others' content, a diverged repo with backup branch, a setup smoke timeout) becomes a three-part item (phenomenon / why the agent cannot handle it / suggested next step) in the owning project's `items/` with its `STATE.md` row; publish it through Part A step 3. The owning project is the one whose item or session produced the backed-up content (find it through the commit message, `_audit.log` or the item that names the touched files), not the project of the command that called git-fix; when no owner can be found, say so in the report. The suggested next step names the merge: which commits to rebase or cherry-pick onto which branch. Items that depend on that content get a `## 待裁決` entry pointing at it. An item records what was backed up or what failed; it never replaces the alignment itself.
skill/git-fix/SKILL.md: Read `README.md` first to confirm the goal: four repos, three layers, fully synced. Deploy-layer method details belong to agent-framework's `framework-lifecycle` skill (`## Install flow`); this file records the order and the judgment calls.
skill/git-fix/SKILL.md: 1. Read `README.md`.
skill/git-fix/SKILL.md: NAS access goes only through `synology-git-backend.ps1` (`~/.claude/skills/synology-git-backend`, `-RemoteRoot /home/jenkins/<repo>`) and the `synology-agent-script` wrapper (Git Bash: `MSYS_NO_PATHCONV=1`); never native ssh on the NAS. When an action this procedure needs is missing, stop, record an item in synology-agent-script-maintain and add the action; do not work around it by hand. Local clones live under `~/.claude/<repo>`.
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
skill/permission-lifecycle/README.md: - 完整 hook 邏輯、I/O 契約、CLI 參數判準、目錄結構、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for this session.
skill/permission-lifecycle/SKILL.md: 1. Read `README.md` -- confirm the goal bullets are satisfied.
skill/permission-lifecycle/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for this session.
skill/permission-lifecycle/SKILL.md: 1. Read `README.md` -- confirm the goal bullets are satisfied.
skill/permission-lifecycle/SKILL.md: **Migration background** (v1.6.0): before v1.5.4 this section had a built-in Script Gateway SOP + an "add a rule vs. wrap a script" decision table. On 2026-08-02 a diagnostic pass over the exec-log's 384 entries and 14 `[NO RULE]` entries found **zero candidates matching "dynamic -> wrap in script"** -- every dynamic pattern had already been pre-processed by asset-governance into a `.ps1`/`.exe` asset (`synology-git-backend.ps1`, `asset-governance-workflow.ps1`, `claude-allow-click.exe`, ...). What was left on the permission-lifecycle side was either "already a script but without blanket-rule coverage" or a "fixed CLI" -- both just need a rule added, so 你's provisions had no remaining use. Moving the section out lets each asset own a single responsibility.
skill/permission-lifecycle/SKILL.md: | (a) Raw ssh git write against `git.synology.inc` (`rumilu/claude-skills`) | `ssh` + `git.synology.inc` (quote-stripped scan) **and** `rumilu` + `commit\|push\|receive-pack` (raw, unstripped command) | Use `synology-git-backend.ps1 -Action write` / `push-files` instead -- raw ssh writes bypass its taxonomy check, stale-baseline guard, and mutex-lock atomicity. (The existing git-guard hook deliberately exempts `rumilu/` per Q2; this is a separate, narrower rule, not a modification of that one.) |
skill/permission-lifecycle/SKILL.md: **Rule (b) standing exemption (v1.22.0, user ruling 2026-10-16)**: a `synology-git-backend.ps1` call whose `-RemoteRoot` is `/home/jenkins/agent-workspace` or `/home/jenkins/agent-space-rumi` may carry `-Force` without the in-chat keyword (`Test-StandingForceAuth`, repo list `$StandingForceRepos` in the hook). It applies only when `-Force` occurs exactly once in the whole command, inside the backend call's own segment (the text after the script token, cut at `;`, `|`, `&&` or a newline), and that segment has exactly one `-RemoteRoot` naming an allowed repo; any other shape falls back to the keyword check. Each pass appends one `whitelist-log.jsonl` entry with `whitelistReason` `synology-git-backend-standing-auth`, so `whitelist-log-groups` shows how often it fires. The agent still checks the baseline criterion (remote head == local parent and remote file hashes == parent blobs) before using `-Force`; the exemption only removes the per-publish keyword turn. Other repos (agent-framework, agent-knowledge, ...) keep the keyword requirement.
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
skill/synology-agent-script/README.md: - skills-delete performs the asset-set-mandated archive flow (remote tar.gz to 08-archive/skill/, original path removed, committed, pushed) through synology-git-backend.ps1's `write` (archive upload, independent call) + `remove-commit` (original path removal and commit+push, atomic within a single remote-lock hold) actions -- see SKILL.md "skills-delete implementation note" for why write stays a separate call and what the prior three-step (write/remove/publish) design's failure gap was
skill/synology-agent-script/README.md: - All actions share a single config file; synology-git-backend.ps1 handles SSH transport
skill/synology-agent-script/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for the current session.
skill/synology-agent-script/SKILL.md: 2. If the current task conflicts with `README.md` bullets, stop and clarify with the user before proceeding.
skill/synology-agent-script/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/synology-agent-script/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/synology-agent-script/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for the current session.
skill/synology-agent-script/SKILL.md: 2. If the current task conflicts with `README.md` bullets, stop and clarify with the user before proceeding.
skill/synology-agent-script/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/synology-agent-script/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/synology-agent-script/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-agent-script.ps1` and its actions below; this SKILL.md is the entry map, not the runtime.
skill/synology-agent-script/SKILL.md: description: Unified agent CLI for general local file operations on this machine (skills-* / memory-* / archive-move / guarded-replace / git-sync-* actions). Split out of synology-git-tools -- git-* and todo-* responsibilities live elsewhere (synology-git-backend.ps1 directly, or script-steward.ps1). Boundary: this script owns local file manipulation and plain (non-git) file transfer to NAS shares, plus the local-clone-vs-NAS sync orchestration (git-sync-*) that calls into the backend for its NAS-side leg; synology-git-backend.ps1 owns the git/ssh-backed mutations themselves. The two collaborate (e.g. skills-delete and git-sync-* both call into the backend) but don't duplicate each other's scope.
skill/synology-agent-script/SKILL.md: a plain UNC network-share path -- no git/ssh, no synology-git-backend.ps1
skill/synology-agent-script/SKILL.md: asset's boundary (synology-git-backend.ps1 owns anything that needs a
skill/synology-agent-script/SKILL.md: the original path, commit, push) through `synology-git-backend.ps1`'s
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/README.md: - SPEC 基準版本：`Synology-git-backend-SPEC.md` 目前記載的基準版本是 `v2.17.1`；本資產目前為 v2.26.0，SPEC 與較舊的 item 文字衝突時以 SPEC 為準
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/README.md: - `synology-git-backend.ps1` 提供 38 個契約動作（status / read / write / list / remove / move / publish / describe / rev-parse / diff-paths / find / grep / log / archive-plan / revert-and-sync / push-files / verify-published / delete-branch / write-commit / remove-commit / nas-rev-sync / nas-commit-native / sync-upload-ahead / rebase-continue / merge-ff / fetch-upstream-ref / realign-main-tree / reclaim-uploads / branch-heads / push-branch / snapshot-backup / archive-branch / bundle-branch / retire-branch / queue-hold / queue-release / sync-local-clone / record-note），寫入類動作全部帶 baseline-guard（`remove`/`remove-commit`/`nas-commit-native` 除外——刪除操作、以及直接 commit 既有 dirty 內容的操作，沒有單一「新內容」blob 可比對雜湊，語意由 SKILL.md 定義）
skill/synology-git-backend/README.md: - Header 版本、`describe` 輸出的 `version`、SKILL.md frontmatter `version` 三處必須一致；三者目前已一併收斂到 v2.34.0（v2.34.0：新增 `sync-local-clone`（realign → 驗證發布 sha 在 origin/master → 建 backup branch → 才 reset 本機 clone，任一步失敗不動 clone 並寫「git 排隊」表）與 `record-note`（`-Summary`／`-Detail` 寫一列 NOTE，密碼類字串先遮掉），測試 `tests/sync-local-clone-record-note.tests.ps1`；v2.33.0：git 排隊分頁加 I..M 欄，見下方 v2.33.0 條；v2.32.0：新增 git 排隊試算表（`git-queue-sheet.ps1`，見下一條）與 `queue-hold`／`queue-release` 兩個動作，測試 `tests/git-queue-sheet.tests.ps1`、`tests/self/git-queue-sheet-v2320.ps1`；v2.31.0：新增 `bundle-branch`（把 NAS 分支存成可還原驗證過的 git bundle 到 `/home/jenkins/git-bundles/<repo>/`）與 `retire-branch`（不 force、tip 必須吻合，在上游與 NAS 一起刪分支）；測試 `tests/bundle-retire.tests.ps1`；v2.30.0：新增 `snapshot-backup`（把 NAS 工作樹未 commit 的內容以暫存 index 備份成 `backup/pre-sync-<ts>` 分支並推上游驗證，`-Align` 另存 tar 後把工作樹清乾淨）與 `archive-branch`（不會 merge 的分支在 NAS 與上游改名為 `archive/<b>`，驗證後才刪舊名，內容不丟）；git-fix 不再需要原生 ssh；測試 `tests/snapshot-archive.tests.ps1`；v2.29.0：新增唯讀 `branch-heads`（列出 NAS 工作樹與上游的 `refs/heads`）與 `push-branch`（不 force，把指定分支在 NAS 與上游補成同一個 SHA，分歧、缺漏、被 secret scanner 擋都失敗且不動兩邊）；測試 `tests/branch-sync.tests.ps1`；v2.28.0：新增 `reclaim-uploads`——`push-files` 留在 NAS 主樹的自己的殘留，僅在工作副本與呼叫端本機檔逐位元相同時才還原／移除，任何一條無法證明是自己的就整批 BLOCKED 不動；測試 `tests/self/reclaim-uploads-behavior.ps1`、`tests/reclaim-uploads.tests.ps1`；v2.27.0：新增 `realign-main-tree`——分歧的 NAS 主工作樹，逐 commit 逐檔證明本地獨有 commit 的內容上游已有同一份 blob 才對齊到上游 tip，否則停下並列出差異，測試 `tests/self/realign-main-tree-behavior.ps1`、`tests/realign-main-tree.tests.ps1`；v2.26.0：帶 `-BaseCommit` 時上傳守門只看上游、不再看 `.basehash` sidecar，缺 sidecar、sidecar 過時或殘留舊 sidecar 都不再被拒，新測試 `tests/sidecar-free-upload.tests.ps1`；前一版 v2.25.0 讓 `fetch-upstream-ref` 與 `merge-ff` 取得真正的上游 tip：NAS 主工作樹落後時報 `MAIN TREE LAGS UPSTREAM`，`merge-ff` 以 HEAD 實測核對；前一版 v2.24.1 為 SPEC gate 最終修正：所有重試路徑先查狀態再動作（revert-and-sync、rebase-continue、merge-ff、delete-branch 無事可做回 ALREADY_SYNCED，detached push 與 temp-worktree 建立重試先探測），push 後探測未確認上游 tip 的發布回 PARTIAL / PUBLISHED_UNVERIFIED 而非 COMPLETED，SKILL.md 的 `-Force` 與 COMPLETED 敘述更正，新增 permission hook 呼叫形式測試；v2.24.0 為文件與死碼清理：移除只作用於舊 claude-skills repo 的 taxonomy rule engine 與 auto-skill-sync 死碼、companion 腳本退役移入 `archive/`、SKILL.md 新增 action 選擇表，各 action 行為不變；publish 的 pull 步驟自 AC5 起不再使用 `--autostash`（下列 v2.17.0／v2.18.1 為當時的歷史描述）；v2.23.0 在 `sync-upload-ahead` 發布成功後，對 FileMap 的 `local` 若是本機 clone 內該已發布路徑的工作副本且 blob 與發布 commit 相同就還原（印 `RESTORED:`），blob 不同只印 `LEFT:` 不動，發布流程不再在 clone 留下已發布檔的未提交副本，測試 `tests/self/publish-restore-local-copy.ps1`；v2.22.1 修正 `fetch-upstream-ref` 在沒有 config.json、不帶身分參數時仍先讀身分設定而失敗：local-only 判斷移到讀 config 之前，其他 action 行為不變，測試 `tests/self/fetch-upstream-ref-no-identity-config.ps1`；v2.22.0 新增 Upload guard（見下一條）；v2.21.0 新增 Upstream baseline rule（見下一條）；v2.20.0 新增 `read -Ref`：`-Action read -Ref <ref>` 讀取該 ref 已 commit 的內容並登記同一基準的 baseline，詳見下一條；v2.19.0 新增 `merge-ff`：NAS 主工作樹乾淨時，用 `git merge --ff-only` 把 NAS 側分支（裸名稱）或剛 fetch 的上游（`origin/<目前分支>`）快轉進目前分支，不 push；髒樹、detached HEAD、分支不存在、非 HEAD 後代一律拒絕；`delete-branch` 遇到上游沒有的 NAS 專屬分支時略過第二跳、仍刪本地；測試 `tests/merge-ff.tests.ps1`（live NAS 拋棄式 repo）；v2.18.1 為 `rebase-continue` 推送補強：卡住期間上游前進導致 push 被拒時，照 publish 的 pull 步驟（`pull --rebase --autostash`）整合一次再推，整合又衝突就停在 rebase 中並列出未合併檔，改好後再跑一次；已無 rebase 但有未推 commit 時直接走推送段、不需 `-Paths`；測試 `tests/rebase-continue.tests.ps1` R5／R6；v2.18.0 新增 `rebase-continue`：NAS 主工作樹停在 rebase 衝突時，先用 `write` 把衝突檔改好，再用本動作收尾；`-Paths` 必須剛好等於未合併檔清單、檔內不得殘留衝突標記，才會 `git add`＋`rebase --continue`＋依分支名 push，取代「請使用者允許原生 ssh」；測試 `tests/rebase-continue.tests.ps1`（live NAS 拋棄式 repo）；v2.17.1 為純文件：SKILL.md 新增 Bash 工具呼叫慣例——一律以 `powershell -NoProfile -File "<入口>" -Action ...` 直接呼叫入口，不用變數前綴＋`-Command "& $backend"`、不加 `export MSYS_NO_PATHCONV` 前綴，才會命中既有 `-File` allow rule，不新增任何 allow rule；測試 `tests/self/synology-git-backend-call-convention-v2171.ps1`；v2.17.0 為 publish 的 pull 步驟改成 `git pull --rebase --autostash origin <目前分支>`：peer session 的 unstaged／staged 髒檔不再造成 `cannot pull with rebase: You have unstaged changes`，多值 `branch.<n>.merge` 不再出現 `Cannot rebase onto multiple branches`；push 同樣指定分支名（含 `-SkipRebase`／staged 殘留而跳過 rebase 時，只要分支存在於 origin）；detached HEAD 或分支不在 origin 時退回不帶分支名的 `--autostash` 並印 WARNING；autostash 無法乾淨還原時保留 stash 並印 WARNING、commit 仍會推送；peer 原本已 staged 的變更經 autostash 還原後變成 unstaged（內容與刪除都保留，只是 index 狀態需重新 add）；`-SkipRebase` 不跑 pull 的行為不變；測試 `tests/publish-pull-autostash.tests.ps1`（live NAS 拋棄式 repo）；v2.16.0 新增連線參數預設身分：`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` 省略時由 `identity-defaults.ps1` 的 `Resolve-IdentityDefaults` 從 backend 自己的 `%APPDATA%\synology-git-backend\config.json`（`remoteHost`/`port`/`sshUser`/`sshKey`；環境變數 `SGB_CONFIG_PATH` 可覆寫路徑）補齊，只讀這一份檔、不讀其他資產的 config；顯式參數永遠優先；`-RemoteRoot` 永遠不從 config 補、仍須明示；config 不存在或缺欄位時報錯並點名欄位與預期路徑；測試 `tests/identity-defaults.tests.ps1`（離線）與 `tests/identity-defaults-live.tests.ps1`（live，在 NAS 的 /tmp/sgb-* 拋棄式 repo 內執行、結束即移除，NAS 不可達時 SKIP）；v2.15.0（v2.15.0 新增 opt-in `sync-upload-ahead -TempWorktree`：NAS 主工作樹有無關髒改動時改走一次性 detached worktree 發布；僅在髒檔與上傳/刪除範圍重疊時拒絕；`-SkipRebase` 在此模式無效、NAS 本地分支會落後 origin 直到下次 pull（`read`/`verify-published`/`diff-paths`/`nas-rev-sync` 在此之前看到舊內容）、dirty probe 與建 worktree 之間有 TOCTOU 視窗、與 peer 共用 `.git` 的 ref/worktree 鎖仍可能衝突；稽核寫入 `publish-tempworktree-audit.log` 或 `-AuditLogPath`；wrapper 一律傳 `-Force`；預設行為不變；v2.14.1 為 publish 大量 `-Paths` 分塊；v2.14.0 為 `remove`/`remove-commit` 順手清掉變空的父目錄、`write`/`write-commit` 上傳後驗證遠端檔案大小；v2.12.0 新增 `nas-rev-sync`/`nas-commit-native`/`sync-upload-ahead` 三個動作時 bump；v2.13.0 為 publish 已 staged 刪除／rename 舊路徑修復；v2.13.1 為 Git Bash `-RemoteRoot` 路徑被 MSYS 改寫的自動還原；v2.13.2 為 Git Bash 本機路徑參數 `/c/...` 自動轉 `C:\...`）
skill/synology-git-backend/README.md: - MEMORY `[[reference-asset-storage-path-synology-git-backend-script]]` 是本機安裝路徑的權威來源；原本記載在此的兩筆舊 MEMORY slug 經 2026-10-02 全文搜尋確認已不存在、已從 SKILL.md 的 Related MEMORY slugs 表移除（細節見 SKILL.md 同表下方附註）；呼叫慣例請見本檔下方「呼叫慣例與已知陷阱」一節
skill/synology-git-backend/README.md: - Action 選擇與阻擋處理（SPEC 第 4 節；表格與完整規則在 SKILL.md「Action selection」）：單檔更新用 `write`、單檔上傳＋提交＋發布用 `write-commit`、單路徑刪除並發布用 `remove-commit`、多檔批次發布用 `push-files`、多檔上傳 NAS 成單一 commit 用 `sync-upload-ahead`、提交遠端既有的指定路徑用 `publish -Paths`、驗證第二跳用 `verify-published`、檢查 NAS 工作樹用 `nas-rev-sync`；範圍外 dirty files 預設停止，`-IgnoreNoise` 與 `-Force` 是不同的旗標、都不是一般故障排除手段，失敗時只照結果的 `safe_next_action` 做下一步，不改用 `-Force`、盲目重試、換 action 或加寬 allow rule；呼叫端只在結果 `published: true` 且 `verified: true`、並且 `verify-published`（NAS 工作樹用 `nas-rev-sync`）通過後才可回報任務完成；後端結果的 `status: COMPLETED` 是 action status（該 action 自己的步驟做完），不是呼叫端的 completion claim：`COMPLETED` 且 `published: false` 表示什麼都沒發布（dry-run rehearsal、`merge-ff`、`write` 等），push 後探測未確認上游 tip 則回 `PARTIAL` / `PUBLISHED_UNVERIFIED`；`-Force` 只跳過三個拒絕（`.basehash` 基準檢查、`move` 目的地已存在、`archive-plan` 同日碰撞），不豁免 upload-guard
skill/synology-git-backend/README.md: - Git Bash 呼叫本工具不需要 `export MSYS_NO_PATHCONV=1`／`MSYS2_ARG_CONV_EXCL='*'` 前綴（SKILL.md「呼叫慣例」）：`-RemoteRoot` 被 MSYS 改寫時由 `Resolve-RemoteRoot` 自動還原（v2.13.1+），本機路徑參數 `-LocalFile`/`-MessageFile`/`-SshKey`/`-FileMapFile`/`-AuditLogPath` 若收到 `/c/...` 由 `Resolve-LocalPath` 自動轉成 `C:\...`（v2.13.2+）；只有 `/tmp` 開頭的 `-RemoteRoot` 要寫成 `//tmp/...`
skill/synology-git-backend/README.md: - Header 版本、`describe` 輸出的 `version`、SKILL.md frontmatter `version` 三處必須一致；三者目前已一併收斂到 v2.34.0（v2.34.0：新增 `sync-local-clone`（realign → 驗證發布 sha 在 origin/master → 建 backup branch → 才 reset 本機 clone，任一步失敗不動 clone 並寫「git 排隊」表）與 `record-note`（`-Summary`／`-Detail` 寫一列 NOTE，密碼類字串先遮掉），測試 `tests/sync-local-clone-record-note.tests.ps1`；v2.33.0：git 排隊分頁加 I..M 欄，見下方 v2.33.0 條；v2.32.0：新增 git 排隊試算表（`git-queue-sheet.ps1`，見下一條）與 `queue-hold`／`queue-release` 兩個動作，測試 `tests/git-queue-sheet.tests.ps1`、`tests/self/git-queue-sheet-v2320.ps1`；v2.31.0：新增 `bundle-branch`（把 NAS 分支存成可還原驗證過的 git bundle 到 `/home/jenkins/git-bundles/<repo>/`）與 `retire-branch`（不 force、tip 必須吻合，在上游與 NAS 一起刪分支）；測試 `tests/bundle-retire.tests.ps1`；v2.30.0：新增 `snapshot-backup`（把 NAS 工作樹未 commit 的內容以暫存 index 備份成 `backup/pre-sync-<ts>` 分支並推上游驗證，`-Align` 另存 tar 後把工作樹清乾淨）與 `archive-branch`（不會 merge 的分支在 NAS 與上游改名為 `archive/<b>`，驗證後才刪舊名，內容不丟）；git-fix 不再需要原生 ssh；測試 `tests/snapshot-archive.tests.ps1`；v2.29.0：新增唯讀 `branch-heads`（列出 NAS 工作樹與上游的 `refs/heads`）與 `push-branch`（不 force，把指定分支在 NAS 與上游補成同一個 SHA，分歧、缺漏、被 secret scanner 擋都失敗且不動兩邊）；測試 `tests/branch-sync.tests.ps1`；v2.28.0：新增 `reclaim-uploads`——`push-files` 留在 NAS 主樹的自己的殘留，僅在工作副本與呼叫端本機檔逐位元相同時才還原／移除，任何一條無法證明是自己的就整批 BLOCKED 不動；測試 `tests/self/reclaim-uploads-behavior.ps1`、`tests/reclaim-uploads.tests.ps1`；v2.27.0：新增 `realign-main-tree`——分歧的 NAS 主工作樹，逐 commit 逐檔證明本地獨有 commit 的內容上游已有同一份 blob 才對齊到上游 tip，否則停下並列出差異，測試 `tests/self/realign-main-tree-behavior.ps1`、`tests/realign-main-tree.tests.ps1`；v2.26.0：帶 `-BaseCommit` 時上傳守門只看上游、不再看 `.basehash` sidecar，缺 sidecar、sidecar 過時或殘留舊 sidecar 都不再被拒，新測試 `tests/sidecar-free-upload.tests.ps1`；前一版 v2.25.0 讓 `fetch-upstream-ref` 與 `merge-ff` 取得真正的上游 tip：NAS 主工作樹落後時報 `MAIN TREE LAGS UPSTREAM`，`merge-ff` 以 HEAD 實測核對；前一版 v2.24.1 為 SPEC gate 最終修正：所有重試路徑先查狀態再動作（revert-and-sync、rebase-continue、merge-ff、delete-branch 無事可做回 ALREADY_SYNCED，detached push 與 temp-worktree 建立重試先探測），push 後探測未確認上游 tip 的發布回 PARTIAL / PUBLISHED_UNVERIFIED 而非 COMPLETED，SKILL.md 的 `-Force` 與 COMPLETED 敘述更正，新增 permission hook 呼叫形式測試；v2.24.0 為文件與死碼清理：移除只作用於舊 claude-skills repo 的 taxonomy rule engine 與 auto-skill-sync 死碼、companion 腳本退役移入 `archive/`、SKILL.md 新增 action 選擇表，各 action 行為不變；publish 的 pull 步驟自 AC5 起不再使用 `--autostash`（下列 v2.17.0／v2.18.1 為當時的歷史描述）；v2.23.0 在 `sync-upload-ahead` 發布成功後，對 FileMap 的 `local` 若是本機 clone 內該已發布路徑的工作副本且 blob 與發布 commit 相同就還原（印 `RESTORED:`），blob 不同只印 `LEFT:` 不動，發布流程不再在 clone 留下已發布檔的未提交副本，測試 `tests/self/publish-restore-local-copy.ps1`；v2.22.1 修正 `fetch-upstream-ref` 在沒有 config.json、不帶身分參數時仍先讀身分設定而失敗：local-only 判斷移到讀 config 之前，其他 action 行為不變，測試 `tests/self/fetch-upstream-ref-no-identity-config.ps1`；v2.22.0 新增 Upload guard（見下一條）；v2.21.0 新增 Upstream baseline rule（見下一條）；v2.20.0 新增 `read -Ref`：`-Action read -Ref <ref>` 讀取該 ref 已 commit 的內容並登記同一基準的 baseline，詳見下一條；v2.19.0 新增 `merge-ff`：NAS 主工作樹乾淨時，用 `git merge --ff-only` 把 NAS 側分支（裸名稱）或剛 fetch 的上游（`origin/<目前分支>`）快轉進目前分支，不 push；髒樹、detached HEAD、分支不存在、非 HEAD 後代一律拒絕；`delete-branch` 遇到上游沒有的 NAS 專屬分支時略過第二跳、仍刪本地；測試 `tests/merge-ff.tests.ps1`（live NAS 拋棄式 repo）；v2.18.1 為 `rebase-continue` 推送補強：卡住期間上游前進導致 push 被拒時，照 publish 的 pull 步驟（`pull --rebase --autostash`）整合一次再推，整合又衝突就停在 rebase 中並列出未合併檔，改好後再跑一次；已無 rebase 但有未推 commit 時直接走推送段、不需 `-Paths`；測試 `tests/rebase-continue.tests.ps1` R5／R6；v2.18.0 新增 `rebase-continue`：NAS 主工作樹停在 rebase 衝突時，先用 `write` 把衝突檔改好，再用本動作收尾；`-Paths` 必須剛好等於未合併檔清單、檔內不得殘留衝突標記，才會 `git add`＋`rebase --continue`＋依分支名 push，取代「請使用者允許原生 ssh」；測試 `tests/rebase-continue.tests.ps1`（live NAS 拋棄式 repo）；v2.17.1 為純文件：SKILL.md 新增 Bash 工具呼叫慣例——一律以 `powershell -NoProfile -File "<入口>" -Action ...` 直接呼叫入口，不用變數前綴＋`-Command "& $backend"`、不加 `export MSYS_NO_PATHCONV` 前綴，才會命中既有 `-File` allow rule，不新增任何 allow rule；測試 `tests/self/synology-git-backend-call-convention-v2171.ps1`；v2.17.0 為 publish 的 pull 步驟改成 `git pull --rebase --autostash origin <目前分支>`：peer session 的 unstaged／staged 髒檔不再造成 `cannot pull with rebase: You have unstaged changes`，多值 `branch.<n>.merge` 不再出現 `Cannot rebase onto multiple branches`；push 同樣指定分支名（含 `-SkipRebase`／staged 殘留而跳過 rebase 時，只要分支存在於 origin）；detached HEAD 或分支不在 origin 時退回不帶分支名的 `--autostash` 並印 WARNING；autostash 無法乾淨還原時保留 stash 並印 WARNING、commit 仍會推送；peer 原本已 staged 的變更經 autostash 還原後變成 unstaged（內容與刪除都保留，只是 index 狀態需重新 add）；`-SkipRebase` 不跑 pull 的行為不變；測試 `tests/publish-pull-autostash.tests.ps1`（live NAS 拋棄式 repo）；v2.16.0 新增連線參數預設身分：`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` 省略時由 `identity-defaults.ps1` 的 `Resolve-IdentityDefaults` 從 backend 自己的 `%APPDATA%\synology-git-backend\config.json`（`remoteHost`/`port`/`sshUser`/`sshKey`；環境變數 `SGB_CONFIG_PATH` 可覆寫路徑）補齊，只讀這一份檔、不讀其他資產的 config；顯式參數永遠優先；`-RemoteRoot` 永遠不從 config 補、仍須明示；config 不存在或缺欄位時報錯並點名欄位與預期路徑；測試 `tests/identity-defaults.tests.ps1`（離線）與 `tests/identity-defaults-live.tests.ps1`（live，在 NAS 的 /tmp/sgb-* 拋棄式 repo 內執行、結束即移除，NAS 不可達時 SKIP）；v2.15.0（v2.15.0 新增 opt-in `sync-upload-ahead -TempWorktree`：NAS 主工作樹有無關髒改動時改走一次性 detached worktree 發布；僅在髒檔與上傳/刪除範圍重疊時拒絕；`-SkipRebase` 在此模式無效、NAS 本地分支會落後 origin 直到下次 pull（`read`/`verify-published`/`diff-paths`/`nas-rev-sync` 在此之前看到舊內容）、dirty probe 與建 worktree 之間有 TOCTOU 視窗、與 peer 共用 `.git` 的 ref/worktree 鎖仍可能衝突；稽核寫入 `publish-tempworktree-audit.log` 或 `-AuditLogPath`；wrapper 一律傳 `-Force`；預設行為不變；v2.14.1 為 publish 大量 `-Paths` 分塊；v2.14.0 為 `remove`/`remove-commit` 順手清掉變空的父目錄、`write`/`write-commit` 上傳後驗證遠端檔案大小；v2.12.0 新增 `nas-rev-sync`/`nas-commit-native`/`sync-upload-ahead` 三個動作時 bump；v2.13.0 為 publish 已 staged 刪除／rename 舊路徑修復；v2.13.1 為 Git Bash `-RemoteRoot` 路徑被 MSYS 改寫的自動還原；v2.13.2 為 Git Bash 本機路徑參數 `/c/...` 自動轉 `C:\...`）
skill/synology-git-backend/README.md: - 這是 script 資產（class: script），主體是 `synology-git-backend.ps1`，透過 SSH 對 Jenkins host 上的 git working tree 做遠端 git 操作，服務 `asset-storage-path` SKILL 的 synology-git backend 契約
skill/synology-git-backend/README.md: - `synology-git-backend.ps1` 提供 38 個契約動作（status / read / write / list / remove / move / publish / describe / rev-parse / diff-paths / find / grep / log / archive-plan / revert-and-sync / push-files / verify-published / delete-branch / write-commit / remove-commit / nas-rev-sync / nas-commit-native / sync-upload-ahead / rebase-continue / merge-ff / fetch-upstream-ref / realign-main-tree / reclaim-uploads / branch-heads / push-branch / snapshot-backup / archive-branch / bundle-branch / retire-branch / queue-hold / queue-release / sync-local-clone / record-note），寫入類動作全部帶 baseline-guard（`remove`/`remove-commit`/`nas-commit-native` 除外——刪除操作、以及直接 commit 既有 dirty 內容的操作，沒有單一「新內容」blob 可比對雜湊，語意由 SKILL.md 定義）
skill/synology-git-backend/README.md: - Header 版本、`describe` 輸出的 `version`、SKILL.md frontmatter `version` 三處必須一致；三者目前已一併收斂到 v2.34.0（v2.34.0：新增 `sync-local-clone`（realign → 驗證發布 sha 在 origin/master → 建 backup branch → 才 reset 本機 clone，任一步失敗不動 clone 並寫「git 排隊」表）與 `record-note`（`-Summary`／`-Detail` 寫一列 NOTE，密碼類字串先遮掉），測試 `tests/sync-local-clone-record-note.tests.ps1`；v2.33.0：git 排隊分頁加 I..M 欄，見下方 v2.33.0 條；v2.32.0：新增 git 排隊試算表（`git-queue-sheet.ps1`，見下一條）與 `queue-hold`／`queue-release` 兩個動作，測試 `tests/git-queue-sheet.tests.ps1`、`tests/self/git-queue-sheet-v2320.ps1`；v2.31.0：新增 `bundle-branch`（把 NAS 分支存成可還原驗證過的 git bundle 到 `/home/jenkins/git-bundles/<repo>/`）與 `retire-branch`（不 force、tip 必須吻合，在上游與 NAS 一起刪分支）；測試 `tests/bundle-retire.tests.ps1`；v2.30.0：新增 `snapshot-backup`（把 NAS 工作樹未 commit 的內容以暫存 index 備份成 `backup/pre-sync-<ts>` 分支並推上游驗證，`-Align` 另存 tar 後把工作樹清乾淨）與 `archive-branch`（不會 merge 的分支在 NAS 與上游改名為 `archive/<b>`，驗證後才刪舊名，內容不丟）；git-fix 不再需要原生 ssh；測試 `tests/snapshot-archive.tests.ps1`；v2.29.0：新增唯讀 `branch-heads`（列出 NAS 工作樹與上游的 `refs/heads`）與 `push-branch`（不 force，把指定分支在 NAS 與上游補成同一個 SHA，分歧、缺漏、被 secret scanner 擋都失敗且不動兩邊）；測試 `tests/branch-sync.tests.ps1`；v2.28.0：新增 `reclaim-uploads`——`push-files` 留在 NAS 主樹的自己的殘留，僅在工作副本與呼叫端本機檔逐位元相同時才還原／移除，任何一條無法證明是自己的就整批 BLOCKED 不動；測試 `tests/self/reclaim-uploads-behavior.ps1`、`tests/reclaim-uploads.tests.ps1`；v2.27.0：新增 `realign-main-tree`——分歧的 NAS 主工作樹，逐 commit 逐檔證明本地獨有 commit 的內容上游已有同一份 blob 才對齊到上游 tip，否則停下並列出差異，測試 `tests/self/realign-main-tree-behavior.ps1`、`tests/realign-main-tree.tests.ps1`；v2.26.0：帶 `-BaseCommit` 時上傳守門只看上游、不再看 `.basehash` sidecar，缺 sidecar、sidecar 過時或殘留舊 sidecar 都不再被拒，新測試 `tests/sidecar-free-upload.tests.ps1`；前一版 v2.25.0 讓 `fetch-upstream-ref` 與 `merge-ff` 取得真正的上游 tip：NAS 主工作樹落後時報 `MAIN TREE LAGS UPSTREAM`，`merge-ff` 以 HEAD 實測核對；前一版 v2.24.1 為 SPEC gate 最終修正：所有重試路徑先查狀態再動作（revert-and-sync、rebase-continue、merge-ff、delete-branch 無事可做回 ALREADY_SYNCED，detached push 與 temp-worktree 建立重試先探測），push 後探測未確認上游 tip 的發布回 PARTIAL / PUBLISHED_UNVERIFIED 而非 COMPLETED，SKILL.md 的 `-Force` 與 COMPLETED 敘述更正，新增 permission hook 呼叫形式測試；v2.24.0 為文件與死碼清理：移除只作用於舊 claude-skills repo 的 taxonomy rule engine 與 auto-skill-sync 死碼、companion 腳本退役移入 `archive/`、SKILL.md 新增 action 選擇表，各 action 行為不變；publish 的 pull 步驟自 AC5 起不再使用 `--autostash`（下列 v2.17.0／v2.18.1 為當時的歷史描述）；v2.23.0 在 `sync-upload-ahead` 發布成功後，對 FileMap 的 `local` 若是本機 clone 內該已發布路徑的工作副本且 blob 與發布 commit 相同就還原（印 `RESTORED:`），blob 不同只印 `LEFT:` 不動，發布流程不再在 clone 留下已發布檔的未提交副本，測試 `tests/self/publish-restore-local-copy.ps1`；v2.22.1 修正 `fetch-upstream-ref` 在沒有 config.json、不帶身分參數時仍先讀身分設定而失敗：local-only 判斷移到讀 config 之前，其他 action 行為不變，測試 `tests/self/fetch-upstream-ref-no-identity-config.ps1`；v2.22.0 新增 Upload guard（見下一條）；v2.21.0 新增 Upstream baseline rule（見下一條）；v2.20.0 新增 `read -Ref`：`-Action read -Ref <ref>` 讀取該 ref 已 commit 的內容並登記同一基準的 baseline，詳見下一條；v2.19.0 新增 `merge-ff`：NAS 主工作樹乾淨時，用 `git merge --ff-only` 把 NAS 側分支（裸名稱）或剛 fetch 的上游（`origin/<目前分支>`）快轉進目前分支，不 push；髒樹、detached HEAD、分支不存在、非 HEAD 後代一律拒絕；`delete-branch` 遇到上游沒有的 NAS 專屬分支時略過第二跳、仍刪本地；測試 `tests/merge-ff.tests.ps1`（live NAS 拋棄式 repo）；v2.18.1 為 `rebase-continue` 推送補強：卡住期間上游前進導致 push 被拒時，照 publish 的 pull 步驟（`pull --rebase --autostash`）整合一次再推，整合又衝突就停在 rebase 中並列出未合併檔，改好後再跑一次；已無 rebase 但有未推 commit 時直接走推送段、不需 `-Paths`；測試 `tests/rebase-continue.tests.ps1` R5／R6；v2.18.0 新增 `rebase-continue`：NAS 主工作樹停在 rebase 衝突時，先用 `write` 把衝突檔改好，再用本動作收尾；`-Paths` 必須剛好等於未合併檔清單、檔內不得殘留衝突標記，才會 `git add`＋`rebase --continue`＋依分支名 push，取代「請使用者允許原生 ssh」；測試 `tests/rebase-continue.tests.ps1`（live NAS 拋棄式 repo）；v2.17.1 為純文件：SKILL.md 新增 Bash 工具呼叫慣例——一律以 `powershell -NoProfile -File "<入口>" -Action ...` 直接呼叫入口，不用變數前綴＋`-Command "& $backend"`、不加 `export MSYS_NO_PATHCONV` 前綴，才會命中既有 `-File` allow rule，不新增任何 allow rule；測試 `tests/self/synology-git-backend-call-convention-v2171.ps1`；v2.17.0 為 publish 的 pull 步驟改成 `git pull --rebase --autostash origin <目前分支>`：peer session 的 unstaged／staged 髒檔不再造成 `cannot pull with rebase: You have unstaged changes`，多值 `branch.<n>.merge` 不再出現 `Cannot rebase onto multiple branches`；push 同樣指定分支名（含 `-SkipRebase`／staged 殘留而跳過 rebase 時，只要分支存在於 origin）；detached HEAD 或分支不在 origin 時退回不帶分支名的 `--autostash` 並印 WARNING；autostash 無法乾淨還原時保留 stash 並印 WARNING、commit 仍會推送；peer 原本已 staged 的變更經 autostash 還原後變成 unstaged（內容與刪除都保留，只是 index 狀態需重新 add）；`-SkipRebase` 不跑 pull 的行為不變；測試 `tests/publish-pull-autostash.tests.ps1`（live NAS 拋棄式 repo）；v2.16.0 新增連線參數預設身分：`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` 省略時由 `identity-defaults.ps1` 的 `Resolve-IdentityDefaults` 從 backend 自己的 `%APPDATA%\synology-git-backend\config.json`（`remoteHost`/`port`/`sshUser`/`sshKey`；環境變數 `SGB_CONFIG_PATH` 可覆寫路徑）補齊，只讀這一份檔、不讀其他資產的 config；顯式參數永遠優先；`-RemoteRoot` 永遠不從 config 補、仍須明示；config 不存在或缺欄位時報錯並點名欄位與預期路徑；測試 `tests/identity-defaults.tests.ps1`（離線）與 `tests/identity-defaults-live.tests.ps1`（live，在 NAS 的 /tmp/sgb-* 拋棄式 repo 內執行、結束即移除，NAS 不可達時 SKIP）；v2.15.0（v2.15.0 新增 opt-in `sync-upload-ahead -TempWorktree`：NAS 主工作樹有無關髒改動時改走一次性 detached worktree 發布；僅在髒檔與上傳/刪除範圍重疊時拒絕；`-SkipRebase` 在此模式無效、NAS 本地分支會落後 origin 直到下次 pull（`read`/`verify-published`/`diff-paths`/`nas-rev-sync` 在此之前看到舊內容）、dirty probe 與建 worktree 之間有 TOCTOU 視窗、與 peer 共用 `.git` 的 ref/worktree 鎖仍可能衝突；稽核寫入 `publish-tempworktree-audit.log` 或 `-AuditLogPath`；wrapper 一律傳 `-Force`；預設行為不變；v2.14.1 為 publish 大量 `-Paths` 分塊；v2.14.0 為 `remove`/`remove-commit` 順手清掉變空的父目錄、`write`/`write-commit` 上傳後驗證遠端檔案大小；v2.12.0 新增 `nas-rev-sync`/`nas-commit-native`/`sync-upload-ahead` 三個動作時 bump；v2.13.0 為 publish 已 staged 刪除／rename 舊路徑修復；v2.13.1 為 Git Bash `-RemoteRoot` 路徑被 MSYS 改寫的自動還原；v2.13.2 為 Git Bash 本機路徑參數 `/c/...` 自動轉 `C:\...`）
skill/synology-git-backend/README.md: - v2.32.0 新增 git 排隊：多台電腦同時發布同一個 repo 時，以 Synology Office 試算表的「git 排隊」分頁當排隊本體，每個會動到 NAS 鎖的動作在取 NAS 鎖之前先在分頁登記一列（號碼牌｜機器｜repo｜動作｜狀態｜進場時間｜心跳｜結果，時間為 UTC），同一 repo 依進場順序先到先做、不同 repo 互不阻擋；排在前面的列超過 600 秒沒有心跳就標成逾時接手（`STALE_TAKEOVER`）。動作結束時把自己那列改成完成，並在「結果」欄記錄結果：正常結束 `OK <sha7>`、失敗 `FAIL:<code>`、排隊或鎖逾時 `LOCK_TIMEOUT:<持有者>`，以及被誰插隊（`CUT_IN`）、上傳期間上游被別人推進（`PUSHED_UNDER`）、自己那列被刪（`ROW_LOST`）、被改（`ROW_CHANGED`）、被別人標逾時（`STOLEN`）等狀況，方便日後除錯。試算表讀寫失敗時只印一行 `WARN ... SHEET_DOWN`、照樣只靠 NAS 鎖發布，結果先存本機 backlog，下次試算表可用時補寫成完成列。需要跨多次呼叫保留排隊位置時用 `queue-hold` 取得號碼牌（印 `QUEUE_TOKEN <token>`，帶 `-QueueToken` 再呼叫即刷新心跳），之後的動作帶 `-QueueToken` 沿用同一列，最後 `queue-release -QueueToken <token>` 結束；`SGB_QUEUE=off` 關閉排隊（排隊動作回 `QUEUE_OFF`）。測試 `tests/git-queue-sheet.tests.ps1`（離線，假試算表檔）與 `tests/self/git-queue-sheet-v2320.ps1`
skill/synology-git-backend/README.md: - v2.33.0 git 排隊分頁加 I..M 欄（`git-queue-fail-detail`）：欄位擴成 A..M，H「結果」仍是短碼，新增 I「摘要」（失敗時 sgb 結果訊息的第一行，password／token／secret 之類字串以 `***` 取代，單行最多 200 字，OK 列留空；`SHEET_DOWN` 列沒有其他訊息時放 SHEET_DOWN 原因）、J「細節」（`branch= base=（-BaseCommit 前 7 碼） commit=（前 7 碼） after=（最後一個 side effect，最多 80 字）`，有值才寫）、K「持有時間」（列被標成持有的 UTC 時間）、L「工作識別」（環境變數 `SGB_QUEUE_NOTE`，最多 80 字，沒設就留空）、M「版本」（sgb 版本）。舊 8 欄的 sheet 照常讀（缺的格子視為空白），表頭會就地升級成 13 格；逾時接手保留對方列的 I..M；backlog 每行帶 i/j/k/l/v，補寫時原樣寫回。`describe` 的 capabilities 多一項 `git-queue-fail-detail`。測試 `tests/git-queue-sheet.tests.ps1`（C0..C8）與 `tests/self/git-queue-fail-detail-v2330.ps1`
skill/synology-git-backend/README.md: - SPEC gate 的回歸防線：`tests/spec-gate/check-sgb-spec.ps1 -BaselineFile tests/spec-gate/baseline-subjects.txt` 把違規逐項（SUBJECT 內容鍵）與已提交的基準比對，新增違規為 `NEW`（exit 3）、基準已不再出現的為 `STALE`（exit 4）；基準檔只減不增，由 `tests/self/synology-git-backend-spec-gate-no-new.ps1` 經 `run-self-tests.ps1` 強制。
skill/synology-git-backend/README.md: - Header 版本、`describe` 輸出的 `version`、SKILL.md frontmatter `version` 三處必須一致；三者目前已一併收斂到 v2.34.0（v2.34.0：新增 `sync-local-clone`（realign → 驗證發布 sha 在 origin/master → 建 backup branch → 才 reset 本機 clone，任一步失敗不動 clone 並寫「git 排隊」表）與 `record-note`（`-Summary`／`-Detail` 寫一列 NOTE，密碼類字串先遮掉），測試 `tests/sync-local-clone-record-note.tests.ps1`；v2.33.0：git 排隊分頁加 I..M 欄，見下方 v2.33.0 條；v2.32.0：新增 git 排隊試算表（`git-queue-sheet.ps1`，見下一條）與 `queue-hold`／`queue-release` 兩個動作，測試 `tests/git-queue-sheet.tests.ps1`、`tests/self/git-queue-sheet-v2320.ps1`；v2.31.0：新增 `bundle-branch`（把 NAS 分支存成可還原驗證過的 git bundle 到 `/home/jenkins/git-bundles/<repo>/`）與 `retire-branch`（不 force、tip 必須吻合，在上游與 NAS 一起刪分支）；測試 `tests/bundle-retire.tests.ps1`；v2.30.0：新增 `snapshot-backup`（把 NAS 工作樹未 commit 的內容以暫存 index 備份成 `backup/pre-sync-<ts>` 分支並推上游驗證，`-Align` 另存 tar 後把工作樹清乾淨）與 `archive-branch`（不會 merge 的分支在 NAS 與上游改名為 `archive/<b>`，驗證後才刪舊名，內容不丟）；git-fix 不再需要原生 ssh；測試 `tests/snapshot-archive.tests.ps1`；v2.29.0：新增唯讀 `branch-heads`（列出 NAS 工作樹與上游的 `refs/heads`）與 `push-branch`（不 force，把指定分支在 NAS 與上游補成同一個 SHA，分歧、缺漏、被 secret scanner 擋都失敗且不動兩邊）；測試 `tests/branch-sync.tests.ps1`；v2.28.0：新增 `reclaim-uploads`——`push-files` 留在 NAS 主樹的自己的殘留，僅在工作副本與呼叫端本機檔逐位元相同時才還原／移除，任何一條無法證明是自己的就整批 BLOCKED 不動；測試 `tests/self/reclaim-uploads-behavior.ps1`、`tests/reclaim-uploads.tests.ps1`；v2.27.0：新增 `realign-main-tree`——分歧的 NAS 主工作樹，逐 commit 逐檔證明本地獨有 commit 的內容上游已有同一份 blob 才對齊到上游 tip，否則停下並列出差異，測試 `tests/self/realign-main-tree-behavior.ps1`、`tests/realign-main-tree.tests.ps1`；v2.26.0：帶 `-BaseCommit` 時上傳守門只看上游、不再看 `.basehash` sidecar，缺 sidecar、sidecar 過時或殘留舊 sidecar 都不再被拒，新測試 `tests/sidecar-free-upload.tests.ps1`；前一版 v2.25.0 讓 `fetch-upstream-ref` 與 `merge-ff` 取得真正的上游 tip：NAS 主工作樹落後時報 `MAIN TREE LAGS UPSTREAM`，`merge-ff` 以 HEAD 實測核對；前一版 v2.24.1 為 SPEC gate 最終修正：所有重試路徑先查狀態再動作（revert-and-sync、rebase-continue、merge-ff、delete-branch 無事可做回 ALREADY_SYNCED，detached push 與 temp-worktree 建立重試先探測），push 後探測未確認上游 tip 的發布回 PARTIAL / PUBLISHED_UNVERIFIED 而非 COMPLETED，SKILL.md 的 `-Force` 與 COMPLETED 敘述更正，新增 permission hook 呼叫形式測試；v2.24.0 為文件與死碼清理：移除只作用於舊 claude-skills repo 的 taxonomy rule engine 與 auto-skill-sync 死碼、companion 腳本退役移入 `archive/`、SKILL.md 新增 action 選擇表，各 action 行為不變；publish 的 pull 步驟自 AC5 起不再使用 `--autostash`（下列 v2.17.0／v2.18.1 為當時的歷史描述）；v2.23.0 在 `sync-upload-ahead` 發布成功後，對 FileMap 的 `local` 若是本機 clone 內該已發布路徑的工作副本且 blob 與發布 commit 相同就還原（印 `RESTORED:`），blob 不同只印 `LEFT:` 不動，發布流程不再在 clone 留下已發布檔的未提交副本，測試 `tests/self/publish-restore-local-copy.ps1`；v2.22.1 修正 `fetch-upstream-ref` 在沒有 config.json、不帶身分參數時仍先讀身分設定而失敗：local-only 判斷移到讀 config 之前，其他 action 行為不變，測試 `tests/self/fetch-upstream-ref-no-identity-config.ps1`；v2.22.0 新增 Upload guard（見下一條）；v2.21.0 新增 Upstream baseline rule（見下一條）；v2.20.0 新增 `read -Ref`：`-Action read -Ref <ref>` 讀取該 ref 已 commit 的內容並登記同一基準的 baseline，詳見下一條；v2.19.0 新增 `merge-ff`：NAS 主工作樹乾淨時，用 `git merge --ff-only` 把 NAS 側分支（裸名稱）或剛 fetch 的上游（`origin/<目前分支>`）快轉進目前分支，不 push；髒樹、detached HEAD、分支不存在、非 HEAD 後代一律拒絕；`delete-branch` 遇到上游沒有的 NAS 專屬分支時略過第二跳、仍刪本地；測試 `tests/merge-ff.tests.ps1`（live NAS 拋棄式 repo）；v2.18.1 為 `rebase-continue` 推送補強：卡住期間上游前進導致 push 被拒時，照 publish 的 pull 步驟（`pull --rebase --autostash`）整合一次再推，整合又衝突就停在 rebase 中並列出未合併檔，改好後再跑一次；已無 rebase 但有未推 commit 時直接走推送段、不需 `-Paths`；測試 `tests/rebase-continue.tests.ps1` R5／R6；v2.18.0 新增 `rebase-continue`：NAS 主工作樹停在 rebase 衝突時，先用 `write` 把衝突檔改好，再用本動作收尾；`-Paths` 必須剛好等於未合併檔清單、檔內不得殘留衝突標記，才會 `git add`＋`rebase --continue`＋依分支名 push，取代「請使用者允許原生 ssh」；測試 `tests/rebase-continue.tests.ps1`（live NAS 拋棄式 repo）；v2.17.1 為純文件：SKILL.md 新增 Bash 工具呼叫慣例——一律以 `powershell -NoProfile -File "<入口>" -Action ...` 直接呼叫入口，不用變數前綴＋`-Command "& $backend"`、不加 `export MSYS_NO_PATHCONV` 前綴，才會命中既有 `-File` allow rule，不新增任何 allow rule；測試 `tests/self/synology-git-backend-call-convention-v2171.ps1`；v2.17.0 為 publish 的 pull 步驟改成 `git pull --rebase --autostash origin <目前分支>`：peer session 的 unstaged／staged 髒檔不再造成 `cannot pull with rebase: You have unstaged changes`，多值 `branch.<n>.merge` 不再出現 `Cannot rebase onto multiple branches`；push 同樣指定分支名（含 `-SkipRebase`／staged 殘留而跳過 rebase 時，只要分支存在於 origin）；detached HEAD 或分支不在 origin 時退回不帶分支名的 `--autostash` 並印 WARNING；autostash 無法乾淨還原時保留 stash 並印 WARNING、commit 仍會推送；peer 原本已 staged 的變更經 autostash 還原後變成 unstaged（內容與刪除都保留，只是 index 狀態需重新 add）；`-SkipRebase` 不跑 pull 的行為不變；測試 `tests/publish-pull-autostash.tests.ps1`（live NAS 拋棄式 repo）；v2.16.0 新增連線參數預設身分：`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` 省略時由 `identity-defaults.ps1` 的 `Resolve-IdentityDefaults` 從 backend 自己的 `%APPDATA%\synology-git-backend\config.json`（`remoteHost`/`port`/`sshUser`/`sshKey`；環境變數 `SGB_CONFIG_PATH` 可覆寫路徑）補齊，只讀這一份檔、不讀其他資產的 config；顯式參數永遠優先；`-RemoteRoot` 永遠不從 config 補、仍須明示；config 不存在或缺欄位時報錯並點名欄位與預期路徑；測試 `tests/identity-defaults.tests.ps1`（離線）與 `tests/identity-defaults-live.tests.ps1`（live，在 NAS 的 /tmp/sgb-* 拋棄式 repo 內執行、結束即移除，NAS 不可達時 SKIP）；v2.15.0（v2.15.0 新增 opt-in `sync-upload-ahead -TempWorktree`：NAS 主工作樹有無關髒改動時改走一次性 detached worktree 發布；僅在髒檔與上傳/刪除範圍重疊時拒絕；`-SkipRebase` 在此模式無效、NAS 本地分支會落後 origin 直到下次 pull（`read`/`verify-published`/`diff-paths`/`nas-rev-sync` 在此之前看到舊內容）、dirty probe 與建 worktree 之間有 TOCTOU 視窗、與 peer 共用 `.git` 的 ref/worktree 鎖仍可能衝突；稽核寫入 `publish-tempworktree-audit.log` 或 `-AuditLogPath`；wrapper 一律傳 `-Force`；預設行為不變；v2.14.1 為 publish 大量 `-Paths` 分塊；v2.14.0 為 `remove`/`remove-commit` 順手清掉變空的父目錄、`write`/`write-commit` 上傳後驗證遠端檔案大小；v2.12.0 新增 `nas-rev-sync`/`nas-commit-native`/`sync-upload-ahead` 三個動作時 bump；v2.13.0 為 publish 已 staged 刪除／rename 舊路徑修復；v2.13.1 為 Git Bash `-RemoteRoot` 路徑被 MSYS 改寫的自動還原；v2.13.2 為 Git Bash 本機路徑參數 `/c/...` 自動轉 `C:\...`）
skill/synology-git-backend/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for the current session.
skill/synology-git-backend/SKILL.md: 2. If the current task conflicts with `README.md` bullets, stop and clarify with the user before proceeding.
skill/synology-git-backend/SKILL.md: 1. Read `README.md` -- understand the intended outcome for this session.
skill/synology-git-backend/SKILL.md: 3. Self-review against `README.md`'s goal bullets before declaring done.
skill/synology-git-backend/SKILL.md: `/sgb-spec-gate` checks this skill against `Synology-git-backend-SPEC.md` (the SPEC; it wins over any older item text). The question, answer and verdict rules are owned by `[[gate]]`; this section only lists the questions. Questions sgb-2..9 are judged from the files named in each question.
skill/synology-git-backend/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for the current session.
skill/synology-git-backend/SKILL.md: 2. If the current task conflicts with `README.md` bullets, stop and clarify with the user before proceeding.
skill/synology-git-backend/SKILL.md: 1. Read `README.md` -- understand the intended outcome for this session.
skill/synology-git-backend/SKILL.md: 3. Self-review against `README.md`'s goal bullets before declaring done.
skill/synology-git-backend/SKILL.md: - **Git queue sheet and `queue-hold` / `queue-release` actions (v2.32.0, NEW)** -- `git-queue-sheet.ps1` keeps one row per publish in a Synology Office sheet tab (columns: token, machine, repo, action, status, entered, heartbeat, result; times UTC). Every mutating action that takes the NAS lock (not `-DryRun`, not `fetch-upstream-ref`) enters the queue first: FIFO per repo, rows of other repos never block; a same-repo row ahead whose heartbeat is older than 600 s is marked stale (`STALE_TAKEOVER:<token>`) and skipped; the heartbeat is refreshed at most once per 60 s while waiting or holding; waiting past `-LockTimeoutSec` ends `LOCK_TIMEOUT` naming the row ahead. On exit the row is closed done with a result: `OK <sha7>`, `FAIL:<code>`, `LOCK_TIMEOUT:<holder>` or `OTHER:<status> <code>`, plus any of `CUT_IN:<lock owner>` (NAS lock held outside the queue), `PUSHED_UNDER:<sha7 author>` (upstream moved under a stale base), `ROW_LOST`, `ROW_CHANGED:<old>`, `STOLEN:<who>`. If the sheet cannot be read or written, one `WARN: git queue sheet unavailable ... SHEET_DOWN` line is printed, the action goes on with the NAS lock only, and the result is kept in a local backlog file that the next working call appends as a done row. `queue-hold` prints `QUEUE_TOKEN <token>` and keeps the row held across several calls (pass `-QueueToken <token>` to each; `queue-hold -QueueToken` refreshes the heartbeat); `queue-release -QueueToken <token>` closes it. Environment: `SGB_QUEUE=off` disables the queue (queue actions answer `QUEUE_OFF`), `SGB_QUEUE_SHEET` / `SGB_QUEUE_TAB` / `SGB_QUEUE_CLI` select the sheet, tab and CLI, `SGB_QUEUE_POLL_SEC` / `SGB_QUEUE_BACKLOG` tune polling and the backlog path; `SGB_QUEUE_FAKE_FILE` / `SGB_QUEUE_FAKE_FAIL` are test hooks, and the offline fixture keeps the queue off unless a test sets one of them. Known limit: rows are read from row 1 of the tab (header in row 1). Tests: `tests/git-queue-sheet.tests.ps1` (offline) and `tests/self/git-queue-sheet-v2320.ps1`.
skill/synology-git-backend/SKILL.md: description: PowerShell script asset -- synology-git backend for asset-storage-path. Main entry is `synology-git-backend.ps1`; SKILL.md documents capabilities.
skill/synology-git-backend/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-git-backend.ps1` and its 38 contract actions; this SKILL.md is the entry map, not the runtime.
skill/synology-git-backend/SKILL.md: $backend = Join-Path $env:USERPROFILE '.claude\skills\synology-git-backend\synology-git-backend.ps1'
skill/synology-git-backend/SKILL.md: powershell -NoProfile -File "<home>\.claude\skills\synology-git-backend\synology-git-backend.ps1" -Action <action> -RemoteRoot <repo-abs-path> ...
skill/synology-git-backend/SKILL.md: Why: the permission allow rules match the command prefix `powershell -NoProfile -File *synology-git-backend.ps1*` (and the same with `-ExecutionPolicy Bypass`). Only the direct `-File` shape matches; every wrapped shape misses the rule and prompts. Never answer a prompt storm by adding a broad allow rule for the wrapped shapes (`powershell -Command *`, `export *`, `cd * && git *`) -- that would allow arbitrary commands; fix the call shape instead.
skill/synology-git-backend/SKILL.md: Rule: before any change to `synology-git-backend.ps1` is published, run the script with the baseline file; the run must show neither NEW nor STALE. When a change fixes a baselined violation, remove its lines from `baseline-subjects.txt` in the same change (the baseline may only shrink; never add a line to hide a new violation, fix the backend instead). `tests/self/synology-git-backend-spec-gate-no-new.ps1` enforces this through `run-self-tests.ps1`: it fails on exit 2, 3 or 4.
skill/synology-git-backend/SKILL.md: Tests: `tests/dryrun-contract.tests.ps1` (state before and after, per action) and `tests/result-contract.tests.ps1` (all five statuses, exit codes, one result function).
skill/synology-git-backend/SKILL.md: - **Git queue sheet and `queue-hold` / `queue-release` actions (v2.32.0, NEW)** -- `git-queue-sheet.ps1` keeps one row per publish in a Synology Office sheet tab (columns: token, machine, repo, action, status, entered, heartbeat, result; times UTC). Every mutating action that takes the NAS lock (not `-DryRun`, not `fetch-upstream-ref`) enters the queue first: FIFO per repo, rows of other repos never block; a same-repo row ahead whose heartbeat is older than 600 s is marked stale (`STALE_TAKEOVER:<token>`) and skipped; the heartbeat is refreshed at most once per 60 s while waiting or holding; waiting past `-LockTimeoutSec` ends `LOCK_TIMEOUT` naming the row ahead. On exit the row is closed done with a result: `OK <sha7>`, `FAIL:<code>`, `LOCK_TIMEOUT:<holder>` or `OTHER:<status> <code>`, plus any of `CUT_IN:<lock owner>` (NAS lock held outside the queue), `PUSHED_UNDER:<sha7 author>` (upstream moved under a stale base), `ROW_LOST`, `ROW_CHANGED:<old>`, `STOLEN:<who>`. If the sheet cannot be read or written, one `WARN: git queue sheet unavailable ... SHEET_DOWN` line is printed, the action goes on with the NAS lock only, and the result is kept in a local backlog file that the next working call appends as a done row. `queue-hold` prints `QUEUE_TOKEN <token>` and keeps the row held across several calls (pass `-QueueToken <token>` to each; `queue-hold -QueueToken` refreshes the heartbeat); `queue-release -QueueToken <token>` closes it. Environment: `SGB_QUEUE=off` disables the queue (queue actions answer `QUEUE_OFF`), `SGB_QUEUE_SHEET` / `SGB_QUEUE_TAB` / `SGB_QUEUE_CLI` select the sheet, tab and CLI, `SGB_QUEUE_POLL_SEC` / `SGB_QUEUE_BACKLOG` tune polling and the backlog path; `SGB_QUEUE_FAKE_FILE` / `SGB_QUEUE_FAKE_FAIL` are test hooks, and the offline fixture keeps the queue off unless a test sets one of them. Known limit: rows are read from row 1 of the tab (header in row 1). Tests: `tests/git-queue-sheet.tests.ps1` (offline) and `tests/self/git-queue-sheet-v2320.ps1`.
skill/synology-git-backend/SKILL.md: - **Queue sheet I..M columns, `git-queue-fail-detail` (v2.33.0, NEW)** -- the git queue sheet tab now has 13 columns A..M: after the old A..H it adds I summary, J detail, K held-at, L job note, M version. H stays a short result code. I = first line of the sgb result message when the call did not end `OK` (password/token/secret-like strings replaced with `***`, one line, at most 200 characters; blank on an OK row; a `SHEET_DOWN` row with no other message gets the SHEET_DOWN reason). J = `branch=<name> base=<first 7 of -BaseCommit> commit=<sha7> after=<last side effect, at most 80 characters>`, only the fields that have a value. K = UTC time the row was marked held (the row's time of closing when it was never held). L = environment variable `SGB_QUEUE_NOTE` (job note, at most 80 characters, blank when unset), set it so a row says which job wrote it. M = the sgb version (`2.33.0`). Old 8-column sheets keep working: missing cells read as blank, and the header is upgraded to 13 cells in place. A stale takeover keeps the other row's I..M, and every backlog line carries i/j/k/l/v so a flushed row writes them back. `describe` lists capability `git-queue-fail-detail`. Tests: `tests/git-queue-sheet.tests.ps1` (checks C0..C8) and `tests/self/git-queue-fail-detail-v2330.ps1`.
skill/synology-git-backend/SKILL.md: - sgb-1: Does `tests/spec-gate/check-sgb-spec.ps1 -SpecPath <SPEC> -BaseRef <ref> -DeployRoot <claude-home>` exit 0 (no MISMATCH line)?
skill/synology-git-backend/SKILL.md: - **`sync-local-clone` and `record-note` actions (v2.34.0, NEW)** -- `sync-local-clone -LocalRepo <clone> -Commit <published sha>` runs realign-main-tree, checks the sha is in origin/master, creates a `backup/sync-local-clone-<timestamp>` branch at the old HEAD, and only then resets the local clone to origin/master; any failed step (or an uncommitted local clone) stops without touching the clone and writes the reason to the git queue sheet. `record-note -Summary <s> -Detail <d>` writes one NOTE row to the git queue sheet (I..M columns, `SGB_QUEUE_NOTE`), secrets masked first; it never fails the caller when the sheet is down (SHEET_DOWN, backlog). Tests: `tests/sync-local-clone-record-note.tests.ps1`.
REFERENCED-FILES:
commands/auto-project-run.md
commands/close-check-rumi.md
commands/memory-consolidate.md
commands/sgb-spec-gate.md
project/space-install/README.md
project/synology-agent-script-maintain/README.md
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
skill/permission-lifecycle/archive/v1.6.2/SKILL.md
skill/permission-lifecycle/archive/v1.7.0/README.md
skill/permission-lifecycle/archive/v1.7.0/SKILL.md
skill/permission-lifecycle/README.md
skill/permission-lifecycle/SKILL.md
skill/synology-agent-script/README.md
skill/synology-agent-script/SKILL.md
skill/synology-git-backend/README.md
skill/synology-git-backend/SKILL.md
CHECK-REFERENCES: exit=0 paths=12 files=25
```
exit=0

Label: criterion 15 real record-note sheet row
Recorded command: powershell -NoProfile -ExecutionPolicy Bypass -File C:/tmp/readnote.ps1
```text
SHEET-ROW=119 action=record-note status=完成 version=2.34.0 summary=v2.34.0 record-note usage check detail=project-run acceptance run: real record-note call, no secrets
BACKLOG-EXISTS=False
```
exit=0

Label: closeout consistency before
Recorded command: powershell -NoProfile -ExecutionPolicy Bypass -File C:/Users/Synology/.claude/skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath C:/Users/Synology/.claude/agent-space-rumi/project/synology-agent-script-maintain
```text
LEFTOVER: items/README.md
```
exit=1



## Baseline record (section 13 point 5)

基準線（start sha 6530ed44，第一個 branch 之前）：run-offline 與 spec-gate 於本 run 開頭已跑並記錄於 Session Log 的 "baseline run-offline"／"baseline spec-gate" 兩段，起始皆無 red；本 run 結束時 run-self-tests 全綠（見 Session Log "self-tests synology-git-backend"），故無 baseline-red 需另開 item。

baseline 結果：SELF-TESTS: run=34 green=34 red=0（baseline 無 red）

## Final check log

### Final check round 1

```text
qa-15.1 | yes | evidence: synology-git-backend.ps1:459 and :518 (ValidateSet and capabilities lines); item.md Session Log "criterion 14 describe from junction"; tests\sync-local-clone-record-note.tests.ps1:42,47,124,136 (D1-D4); item.md Session Log "final run-offline" GREEN sync-local-clone-record-note.tests.ps1 EXIT 0 | deviation:
qa-15.2 | yes | evidence: tests\sync-local-clone-record-note.tests.ps1:53-62 (N1-N6); synology-git-backend.ps1:1686-1696; item.md Session Log "final run-offline" GREEN | deviation:
qa-15.3 | yes | evidence: tests\sync-local-clone-record-note.tests.ps1:65-71 (M1, M2); item.md Session Log "final run-offline" GREEN | deviation:
qa-15.4 | yes | evidence: tests\sync-local-clone-record-note.tests.ps1:74-93 (A1-A3, S1-S2, Q1); synology-git-backend.ps1:1688-1691; item.md Session Log "final run-offline" GREEN | deviation:
qa-15.5 | yes | evidence: tests\sync-local-clone-record-note.tests.ps1:127-148 (C1-C8); synology-git-backend.ps1:2938-2953 (realign, verify, backup, reset in order); item.md Session Log "final run-offline" GREEN | deviation:
qa-15.6 | yes | evidence: tests\sync-local-clone-record-note.tests.ps1:151-190 (F1-F10); synology-git-backend.ps1:2938-2950; item.md Session Log "final run-offline" GREEN | deviation:
qa-15.7 | yes | evidence: tests\sync-local-clone-record-note.tests.ps1:193-206 (G1-G4); synology-git-backend.ps1:2935-2937 | deviation:
qa-15.8 | yes | evidence: synology-git-backend.ps1:2955-2957; tests\sync-local-clone-record-note.tests.ps1:137,145-147,158,171,185,189,201 | deviation:
qa-15.9 | yes | evidence: synology-git-backend.ps1:1 and :519; git-queue-sheet.ps1:35; tests\sync-local-clone-record-note.tests.ps1:208-217 (V1-V3); item.md Session Log "final run-offline" GREEN | deviation:
qa-15.10 | yes | evidence: item.md Session Log "final run-offline": OFFLINE-TESTS: run=23 green=23 red=0, exit 0 | deviation:
qa-15.11 | yes | evidence: item.md "final spec-gate": SUMMARY mismatches=0, exit=0; "criterion 12 grep": SPEC has sync-local-clone and record-note | deviation:
qa-15.12 | yes | evidence: item.md "final spec-gate" C12 and C09 OK; "criterion 12 grep" SKILL.md, README.md, maintain README.md hits; maintain README.md:20 and STATE.md:339 name the item | deviation:
qa-15.13 | yes | evidence: item.md "criterion 13 scope": git diff --name-only 6530ed44..a772ce61 lists only skill/synology-git-backend/ and project/synology-agent-script-maintain/ paths | deviation:
qa-15.14 | yes | evidence: item.md "criterion 14 verify-published" exit=0 and "criterion 14 describe from junction" lists record-note, sync-local-clone, version 2.34.0 | deviation:
qa-15.15 | no | evidence: item.md "criterion 15 real record-note" (only the JSON output NOTE_RECORDED, exit=0 recorded) | deviation: criterion 15 requires the table row or backlog location to be recorded in the Session Log; none was recorded
qa-16 | yes | evidence: item.md:7-27 against the table at item.md:83-100; check-contract-ready output at item.md:109 (15 criteria, 16 rows) | deviation:
qa-17 | yes | evidence: _audit.log lines 1-3 (three COMPLETE records); branch table item.md:121-125 | deviation:
qa-18 | no | evidence: skill/synology-git-backend/SKILL.md:221 (Completion step 5); git diff 6530ed44 a772ce6 --stat has no skill/synology-git-backend/USER-PROMPT.md entry | deviation: the update came from the user's words and the skill's own rule requires them appended verbatim to its USER-PROMPT.md; the run did not do this
qa-19 | yes | evidence: git diff --name-only 6530ed44..a772ce6 (item.md:375-386) lists only skill/synology-git-backend/** and project/synology-agent-script-maintain/** | deviation:
qa-20 | no | evidence: project/synology-agent-script-maintain/STATE.md:339 links items/todo-sgb-sync-local-clone-and-record-note-20261119.md which does not exist; the item is now the folder items/todo-sgb-sync-local-clone-and-record-note-20261119/item.md | deviation: STATE row exists but its link points to a file name that no longer exists
qa-21 | yes | evidence: git diff 6530ed44 a772ce6 (check-sgb-spec.ps1, dryrun-contract.tests.ps1, git-queue-sheet.tests.ps1 hunks and the new test file); item.md:182 and :458 run counts not reduced | deviation:
note | criterion 6 tests F2, F5, F8 check only HEAD (plus no backup branch) and not the working tree; product behaviour is correct | evidence: tests\sync-local-clone-record-note.tests.ps1:159,172,186
note | verify step runs git fetch in the local clone before a failure can be reported, moving remote-tracking refs only; no criterion forbids it | evidence: synology-git-backend.ps1:2940
note | STATE.md:339 link is stale (handled by qa-20 fix in this run) | evidence: STATE.md:339
note | skill/synology-git-backend/README.md still says "v2.26.0" and "SPEC baseline v2.17.1", pre-existing and not from this run | evidence: item.md:535
note | project/synology-agent-script-maintain/README.md bullet ends with a "(/project-run in progress)" status that goes stale after closeout | evidence: git diff of project/synology-agent-script-maintain/README.md
```

Verdict: CONTINUE (round 1, no on qa-15.15,qa-18,qa-20)
Script output (exit 1): CONTINUE: round 1, no on qa-15.15,qa-18,qa-20; redo only the branches owning the no questions, then a new fresh agent reruns the whole final check and its lines are recorded here

### Final check round 2

```text
qa-15.1 | yes | evidence: synology-git-backend.ps1:459 (ValidateSet), :518 (capabilities), :529 (mutatingActions); tests\sync-local-clone-record-note.tests.ps1:42,47,124,136 (D1-D4); item.md Session Log "criterion 14 describe from junction" (capabilities list both) and "final run-offline" line 454 `GREEN sync-local-clone-record-note.tests.ps1` | deviation:
qa-15.2 | yes | evidence: git-queue-sheet.ps1:597-618 (Invoke-SgbRecordNote: I=summary, J=detail, K=now, L=Get-SgbQNote, M=SgbQVersion, appends one row through Write-SgbQOwnRow); synology-git-backend.ps1:1686-1696; tests\sync-local-clone-record-note.tests.ps1:53-62 (N1-N6); item.md "final run-offline" line 454 GREEN | deviation:
qa-15.3 | yes | evidence: git-queue-sheet.ps1:303-308 (Hide-SgbQSecret) and :604,:606 (applied to both Summary and Detail before writing); tests\sync-local-clone-record-note.tests.ps1:65-71 (M1, M2); item.md "final run-offline" line 454 GREEN | deviation:
qa-15.4 | yes | evidence: synology-git-backend.ps1:1688-1691 (queue off gives BLOCKED QUEUE_OFF; missing -Summary or -Detail gives BLOCKED ARGUMENT_INVALID; both inside try with Write-SgbError, ending in `exit $script:SgbExit`); git-queue-sheet.ps1:609-616 (sheet error calls Set-SgbQDown, adds to backlog, returns SHEET_DOWN, no throw); tests\sync-local-clone-record-note.tests.ps1:74-93 (A1-A3, S1-S2, Q1); item.md "final run-offline" line 454 GREEN | deviation:
qa-15.5 | yes | evidence: synology-git-backend.ps1:2938 (realign), :2940-2945 (fetch, verify -Commit is an ancestor of origin/master), :2947-2949 (backup branch `backup/sync-local-clone-<yyyyMMddHHmmss>` at the old HEAD), :2950 (reset --hard), :2953 (output with backup name and before/after sha); tests\sync-local-clone-record-note.tests.ps1:127-148 (C1-C8, local bare-repo fixture); item.md "final run-offline" line 454 GREEN | deviation:
qa-15.6 | yes | evidence: synology-git-backend.ps1:2938-2949 (each failing step throws before the only local-clone-touching step, reset at :2950); tests\sync-local-clone-record-note.tests.ps1:151-190 (F1-F10: HEAD unchanged, no backup branch, sheet row naming realign / origin/master / backup at :161,:174,:188); item.md "final run-offline" line 454 GREEN | deviation:
qa-15.7 | yes | evidence: synology-git-backend.ps1:2935-2937 (dirty-tree check with `status --porcelain --untracked-files=no` runs before realign, fetch, backup and reset, and throws); tests\sync-local-clone-record-note.tests.ps1:193-206 (G1-G4: BLOCKED, HEAD and edited file unchanged, no backup, NAS untouched, sheet row with "uncommitted"); item.md "final run-offline" line 454 GREEN | deviation:
qa-15.8 | yes | evidence: synology-git-backend.ps1:2955-2957 (two Add-SgbSideEffect lines for backup and reset, then Write-SgbResult COMPLETED); :2931-2951 (failures throw into the Write-SgbError result path); tests\sync-local-clone-record-note.tests.ps1:137,145-147 (C1, C7, C8), :158,171,185,201 (F1, F4, F7, G1: BLOCKED or FAILED), :189 (F10: safe_next_action); item.md "final run-offline" line 454 GREEN | deviation:
qa-15.9 | yes | evidence: synology-git-backend.ps1:1 (header `(v2.34.0)`) and :519 (`version = '2.34.0'`); git-queue-sheet.ps1:35 (`$script:SgbQVersion = '2.34.0'`); tests\sync-local-clone-record-note.tests.ps1:210,213,217 (V1-V3 version assertions); item.md Session Log "final run-offline" shows GREEN sync-local-clone-record-note.tests.ps1 and OFFLINE-TESTS-EXIT: 0 | deviation:
qa-15.10 | yes | evidence: item.md Session Log "final run-offline" (lines 413-461): `OFFLINE-TESTS: run=23 green=23 red=0 skipped-live=19`, `OFFLINE-TESTS-EXIT: 0`, no RED line, exit=0 | deviation:
qa-15.11 | yes | evidence: item.md Session Log "final spec-gate" (lines 279-354): `SUMMARY mismatches=0`, exit=0; Synology-git-backend-SPEC.md:73-74 describe sync-local-clone and record-note | deviation:
qa-15.12 | yes | evidence: item.md "final spec-gate" (C09-skill-actions, C09-readme-actions, C12 version 2.34.0 all OK, exit=0); item.md "criterion 12 grep" (lines 356-370: sync-local-clone and record-note hit SKILL.md, README.md, SPEC and maintain README.md; v2.34.0 hit SKILL.md and README.md); project\synology-agent-script-maintain\README.md:20 and STATE.md:339 name the item (grep opened) | deviation:
qa-15.13 | yes | evidence: item.md "criterion 13 scope" (lines 372-388: every path under skill/synology-git-backend/ or project/synology-agent-script-maintain/); my own `git diff --name-only 6530ed44..HEAD` also lists only those two directories, including the later USER-PROMPT.md and STATE.md; `git diff 6530ed4..HEAD` shows PreToolUse only in the item's own text (Contract and USER-PROMPT lines), with no hook or guard file added | deviation:
qa-15.14 | yes | evidence: item.md "criterion 14 verify-published" (lines 390-397: `OK verify-published: commit a772ce61... is in origin/master`, exit=0); item.md "criterion 14 describe from junction" (lines 399-404: lists record-note and sync-local-clone, version 2.34.0); I re-ran `describe` through ~/.claude/skills/synology-git-backend (a symlink to agent-space-rumi/skill/synology-git-backend) and got `"record-note","sync-local-clone"],"version":"2.34.0"`; `git status -sb` shows master...origin/master | deviation:
qa-15.15 | yes | evidence: item.md Session Log "criterion 15 real record-note" (lines 406-411: record-note call with no secrets, `status":"COMPLETED","code":"NOTE_RECORDED"`, side_effects note-row-written, exit=0); item.md "criterion 15 real record-note sheet row" (lines 785-791: `SHEET-ROW=119 action=record-note ... version=2.34.0 summary=v2.34.0 record-note usage check`, `BACKLOG-EXISTS=False`, exit=0) | deviation:
qa-16 | yes | evidence: item.md:7-27 (verbatim) vs table item.md:83-100 (16 rows, each with a criterion pointer or an out-of-scope reason); item.md:109 `GREEN: Contract is ready (15 acceptance criteria, 16 correspondence rows)`; targets 1-15 exist at item.md:65-79 | deviation:
qa-17 | yes | evidence: item.md:121-125 branch table (record-note daee833, sync-local-clone 525e6e5, version-docs a772ce6, all COMPLETE); `_audit.log` lines 1-3 (`exec-20261119-sgb-record-note`, `-sync-local-clone`, `-version-docs`, each `COMPLETE`) | deviation:
qa-18 | yes | evidence: `git diff 6530ed4 73b809e --stat` includes skill/synology-git-backend/USER-PROMPT.md (+15 lines, pure append, no deleted lines); SKILL.md frontmatter `version: v2.34.0`, grep for non-ASCII bytes in SKILL.md returned nothing; SKILL.md:754 and README.md describe both actions; item.md Session Log "final spec-gate" `SUMMARY mismatches=0` (C09, C12, C16 OK); "self-tests" `SELF-TESTS: run=34 green=34 red=0` (includes `synology-git-backend-spec-gate-no-new.ps1`); "final run-offline" 23/23 GREEN; "check-references" and "check-references all changed" `CHECK-REFERENCES: exit=0`; asset-set SKILL.md:179-186, 289 (append-only USER-PROMPT), 294 (version bump) | deviation:
qa-19 | yes | evidence: `git diff --name-only 6530ed4 73b809e` lists only skill/synology-git-backend/** (README.md, SKILL.md, USER-PROMPT.md, both ps1 files, 4 test files) and project/synology-agent-script-maintain/** (README.md, STATE.md, SPEC, item folder); `git diff` of synology-git-backend.ps1 shows only `Invoke-SgbRealignCore`, `Invoke-SgbLocalGit`, `record-note`, `sync-local-clone`, the `Summary`/`Detail` params and the version/count bumps; the changed realign-main-tree case (the `Invoke-SgbRealignCore` refactor) is the Contract-stated reuse; no reset guard added (the grep and diff show none) | deviation:
qa-20 | yes | evidence: STATE.md:339 (in the todo index table) links `items/todo-sgb-sync-local-clone-and-record-note-20261119/item.md`, and that file exists (ls of the item folder shows item.md and _audit.log); `todo-` prefix matches a pending-table row; `git diff a772ce6 73b809e` on STATE.md shows the link fix; the merged item has a row at close-check-rumi/STATE.md:495 linking archive/merged-close-check-rumi-record-mistakes-three-places-20261119.md, and that file exists | deviation:
qa-21 | yes | evidence: `git diff 6530ed4 73b809e` of check-sgb-spec.ps1 (only `record-note` added to `$readOnlyActions`; the C02-classified check is kept), dryrun-contract.tests.ps1 (+1 `sync-local-clone` row), git-queue-sheet.tests.ps1 (only 2.33.0 changed to 2.34.0 in C5 and C8, assertions unchanged), git-queue-sheet.ps1 (version bump and `Invoke-SgbRecordNote`, which criterion 2 requires); item.md baseline run-offline 22 green, final run-offline 23 green red=0, spec-gate 36 to 38 actions with mismatches=0; no question, script or record was added beyond the two actions and their test file | deviation:
note | criterion 6 tests F2, F5, F8 assert only HEAD (plus no backup branch), not the working tree; product has no local write before reset, behaviour correct | evidence: tests\sync-local-clone-record-note.tests.ps1:159,172,186
note | sync-local-clone runs git fetch in the local clone before verify can fail, moving only remote-tracking refs; no criterion forbids it | evidence: synology-git-backend.ps1:2940
note | skill/synology-git-backend/README.md still says v2.26.0 and SPEC baseline v2.17.1, already in the baseline before this run | evidence: item.md:535
note | project/synology-agent-script-maintain/README.md bullet ends with a /project-run in progress status that goes stale after closeout | evidence: git diff of that README
note | fix commit 73b809e has no branch row or _audit.log record; qa-17 covers only dispatched branches | evidence: git show 73b809e --stat
```

Verdict: PASS (round 2, all 21 questions yes)
Script output (exit 0): PASS: round 2, all 21 questions yes; go on to the closeout (project-run SKILL section 9)

## Note handling (round 2)

- F2/F5/F8 只斷言 HEAD 未動、沒驗工作樹：不另開 item。產品在 reset 之前沒有任何寫本機工作樹的步驟（synology-git-backend.ps1 的 reset 行是唯一寫入），行為正確；測試缺口不影響本 run 結果。
- sync-local-clone 的 verify 步驟先 `git fetch`、只移動遠端追蹤 ref：不另開 item。沒有任何驗收標準禁止，HEAD 與工作樹不變。
- skill/synology-git-backend/README.md 的「v2.26.0」「SPEC 基準 v2.17.1」：不另開 item。是本 run 之前就存在的舊字樣，Contract 範圍沒有要求清它。
- project README 那條 bullet 的「進行中」字樣：已在收尾時移除並改指 archive 路徑（本 run 範圍內）。
- 修正 commit 73b809e 沒有 branch 列與 _audit.log 紀錄：不處理，qa-17 只涵蓋派出的 branch。
- 收尾一致性檢查（Session Log "closeout consistency before"）唯一輸出 `LEFTOVER: items/README.md`（exit 1）：本 run 之前就存在（該檔自 78ae3d3 起就在），既有 item 沒有承接（已核對），故另開 baseline-red todo item `todo-consistency-leftover-items-readme-false-positive-20261119.md`；不是本 run 造成。

- 收尾時 `archive_item.py` 印 `done index: header not found`（已知缺口，既有 item todo-archive-item-py-done-index-header-not-found-20261029 承接，不另開）；改以手動等價步驟完成：STATE 列從待辦表移到已完成表、`todo-`→`done-` 改名、搬進 `archive/`，表頭計數由 `-FixOrphan` 更正。
