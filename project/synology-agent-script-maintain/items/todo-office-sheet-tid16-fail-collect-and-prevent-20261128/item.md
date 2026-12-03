---
狀態: 待辦
日期: 2026-11-28
---

# 蒐集試算表 tid=16 裡的 FAIL，並讓這些 FAIL 不再出現

## 來源

使用者 2026-11-28 原話：

```
在 /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain 加一個 item
就是蒐集
https://office.synology.com/oo/r/16hxfbz5j4kWqgimnzrCbcQAGCzTOnHu#tid=16
裡面的 FAIL，並想辦法讓 Fail 不要再出現，而且方法要經過 /home/jenkins/agent-knowledge/behaviors/initiative 檢查
```

## 要做的事

1. 用 synoagentcli 讀取試算表 `16hxfbz5j4kWqgimnzrCbcQAGCzTOnHu` 的分頁 tid=16，列出每一筆 FAIL（列號、內容、失敗原因）。
2. 依失敗原因歸類，每類找出根本原因。依本專案「處理機制，不直接處理問題」原則，針對機制提出修正方法，讓同類 FAIL 不再出現；不在本專案範疇的類別，移到負責的專案並在本項記下移往何處。
3. 每個方法都要先過 `/home/jenkins/agent-knowledge/behaviors/initiative` 的檢查（SKILL 的 General rule 與 Pre-closeout self-check）：卡住的地方要自己調查、補資料並解決，不能只記錄、分類或略過；真的解決不了，要寫明驗證了什麼、為什麼解決不了、建議怎麼做。
4. 修正後重跑原本會 FAIL 的情境，確認不再出現。

## 驗收

- 本項列出 tid=16 全部 FAIL 與歸類，每一類都有已落地的修正（附 commit 或檔案路徑）或已移出的去處。
- 每個方法都附上 initiative 檢查結果：沒有只記錄或略過的阻礙。
- 修正後重跑的結果：原本的 FAIL 不再出現。

## 執行指示

（2026-11-28，使用者新增 item 時指定）

# 第 1 段：蒐集 tid=16 的 FAIL，從機制上修正，讓它們不再出現

- 目標：蒐集試算表 tid=16 的 FAIL，從機制上修正，讓它們不再出現。
- 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。
- 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa；每個方法都要經過 `/home/jenkins/agent-knowledge/behaviors/initiative`（本機 `~/.claude/agent-knowledge/behaviors/initiative/SKILL.md`）的檢查。
- 已裁決：
  - 使用者 2026-11-28 原話見「## 來源」。

## Contract

### 目標與必須存在的成果

目標：把試算表 tid=16（分頁「git 排隊」，backend 的 git 排隊紀錄）裡的 FAIL 全部蒐集進本 item、依失敗碼歸類並找出根因，對「呼叫端寫錯、訊息沒有引導」這一類在 synology-git-backend 用引導式訊息（給範例與下一步，不新增封堵）修正；其餘各類記下去處（既有 item、新開 item、或只記錄的測試流量），並讓原本會出現的 FAIL 情境重跑後不再以無引導的形式出現。依使用者 2026-11-27 裁示：不用封堵的方式，用引導或其他方法。

範圍：
(a) 本 item `## FAIL 清單`：tid=16 的讀取方式與時間、資料列數、FAIL 列數、依失敗碼的類別表（每類的筆數、根因、處置、去處）。
(b) synology-git-backend 版本 v2.39.0（無新動作，動作數維持 43）：`-LocalFile not found` 三處訊息、`sync-local-clone` 的 `-LocalRepo`／`-Commit` 缺漏訊息、`bundle-branch` 的 `-BranchName` 格式訊息，改成帶範例與下一步的引導訊息；版本與文件、釘版本的測試同步更新。
(c) 新測試 `tests/guided-messages.tests.ps1` 與 `tests/self/guided-messages-docs.ps1`；SPEC 同步。
(d) 每個方法的 initiative 檢查結果寫在本 item。
(e) 屬於其他類別、本項不修的 FAIL：指到既有 item，沒有 item 的開新 todo item 並登記 STATE.md。

### 驗收標準

1. 蒐集：本 item 的 `## FAIL 清單` 記有 tid=16 的讀取時間、資料列數、FAIL 列數與類別表；類別表每一列有失敗碼、筆數、根因、處置、去處，所有列的筆數加總等於 FAIL 列數（加總數字與 label `fail16-count` 輸出的數字逐一對照）；FAIL 列數用 `script/record-command.ps1` 重新對 `C:/tmp/apr/tid16.json` 計數（label `fail16-count`）並等於清單載明的數字。另有逐筆清單 `evidence/tid16-fail-rows.md`：每一個 FAIL 列一行，含試算表列號、內容（id／repo／動作／時間）、失敗碼、結果原文與原因，行數等於 FAIL 列數（用 `grep -c` 計數，label `fail16-rows-count2`），並且已 commit 發布。evidence：`## Session Log` label `fetch-tid16`、`fail16-count`、`fail16-rows-count2`，與 `evidence/tid16-fail-rows.md`。
2. initiative：本項每個方法（每個修正與每個「去處」處置）各有一行 `initiative: <方法> | General rule: <卡住處如何調查並解決> | Pre-closeout: <結論>`，且 `~/.claude/agent-knowledge/behaviors/initiative/SKILL.md` 的讀取記在 `## Session Log` label `read-initiative`；沒有只記錄或略過的阻礙，解決不了的寫明驗證了什麼、為什麼、建議。evidence：item 內 `initiative:` 行與 label `read-initiative`。
3. 引導不封堵，先 RED：新測試 `tests/guided-messages.tests.ps1` 在改動前跑出 RED（exit 非 0），斷言：(a) `write` 的 `-LocalFile` 含 `${` 或 `$(` 時輸出含 `unexpanded shell variable` 與一個正確路徑的範例；(b) `-LocalFile` 是不含 `${` 的普通不存在路徑時，結果碼與改動前相同（PRECONDITION_REFUSED、exit 2）且不含該提示（沒有新增封堵）；(c) `sync-local-clone` 缺 `-LocalRepo`、缺 `-Commit` 各回 ARGUMENT_INVALID、exit 2、訊息含 `Example:`；(d) `bundle-branch` 的 `-BranchName master` 回 ARGUMENT_INVALID、訊息含 `master@<sha>` 範例。evidence：label `red-guided-messages`（exit 非 0）。
4. GREEN：同一支測試改動後 exit 0 且輸出 `GREEN: all scenarios passed`。evidence：label `green-guided-messages`。
5. 重跑原 FAIL 情境：用已部署的 backend 重跑 tid=16 中真實出現過的呼叫端錯誤情境（未展開的 `${R//\//\}` 路徑、缺 `-LocalRepo`、缺 `-Commit`、`-BranchName master`），每個輸出都含引導文字（範例或下一步）；用 grep 判定，缺一個即 no。evidence：label `replay-original-fails`。
6. 沒有新增紅燈：改動前把 backend `run-offline.ps1` 與 `tests/self` 的紅燈清單記在 `## Baseline`，改動後兩支的紅燈清單用 `comm -13 <改動前清單> <改動後清單>` 比對，輸出為空（新測試不得是新增紅燈）。evidence：labels `baseline-offline-backend`、`baseline-self-tests-backend`、`after-offline-backend`、`after-self-tests-backend`、`criterion6-comm13`。
7. 版本與文件：backend 檔頭、describe 的 `version`、`git-queue-sheet.ps1` 的 `SgbQVersion`、`SKILL.md` frontmatter 都是 2.39.0，describe 的動作數仍為 43，四個釘版本的測試（`git-queue-sheet.tests.ps1`、`identity-config-init.tests.ps1`、`stash-actions.tests.ps1`、`sync-local-clone-record-note.tests.ps1`）改釘 2.39.0。判定者是 `tests/self/guided-messages-docs.ps1`：它斷言上述四處版本與四個測試都含 2.39.0、不含 2.38.0，且 SKILL.md、README.md 含引導訊息的規則文字；它先 RED 後 GREEN，GREEN 輸出印出版本行。describe 的 `version` 與動作數另用 `-Action describe` 離線輸出記錄，輸出含 `"version":"2.39.0"`；actions 陣列長度另以 `record-command` 跑 python 對該輸出計數，記為 label `describe-actions-count`，其輸出就是數字 43（審查員只讀這兩個 label 的輸出，不自己數）。evidence：labels `red-guided-docs`（exit 非 0）、`green-guided-docs`（exit 0）、`describe-offline-version`（輸出含 2.39.0）、`describe-actions-count`（輸出 43）。
8. SPEC：`Synology-git-backend-SPEC.md` 記有「呼叫端錯誤的訊息要帶範例與下一步，不新增封堵」的現行規則（不寫歷程），`/sgb-spec-gate` 的 `check-sgb-spec.ps1` 帶 `-BaselineFile` 重跑，SUMMARY 的 `mismatches=0 new=0 stale=0`（讀自 label `spec-gate-run` 的輸出）、exit 0、沒有 `NEW` 或 `STALE` 行。evidence：label `spec-gate-run`。
9. 範圍：本次每個自己的 commit，`git show --name-only --format= <hash>` 列出的每個路徑都在 `skill/synology-git-backend/` 或 `project/synology-agent-script-maintain/` 之下。evidence：label `criterion9-scope`，其 hash 清單與 State Tracker 一致。
10. 已發布且已部署：用已部署的 backend 跑 `verify-published` 確認本項產品 commit 在 origin/master、`describe` 回 `"version":"2.39.0"`；發布只用 synology-git-backend／synology-agent-script wrapper，`## Session Log` 裡沒有以 `ssh ` 開頭的 agent 自己的指令。evidence：labels `verify-published-product`、`describe-deployed`。
11. 去處：類別表中處置為「既有 item」的，其路徑檔案存在（用 `Test-Path`／`ls` 驗證，label `dest-exists`）；處置為「新開 item」的，該 item 已建立且 `check_state_items_consistency.py` 無 ORPHANED／DANGLING 行（label `consistency-after`）。evidence：labels `dest-exists`、`consistency-after`。
12. 關聯檢查：`check-references.ps1` 對本次改動的檔案路徑執行，輸出含 `CHECK-REFERENCES: exit=0`；輸出 `REFERENCED-FILES:` 列的每一個檔案，本 item 都有一行 `reviewed: <路徑> | still holds: yes`（用 grep 逐一核對，缺一個即 no）。evidence：label `check-references`與本 item 的 `reviewed:` 行。

### 使用者原話對照表

| # | 使用者原話 | 對到 |
| --- | --- | --- |
| 1 | 在 /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain 加一個 item | out of scope: 加 item 這件事已完成（STATE.md 的 tid16 待辦列已存在） |
| 2 | 就是蒐集 https://office.synology.com/oo/r/16hxfbz5j4kWqgimnzrCbcQAGCzTOnHu#tid=16 裡面的 FAIL | 1 |
| 3 | 並想辦法讓 Fail 不要再出現 | 3, 4, 5, 6, 11 |
| 4 | 而且方法要經過 /home/jenkins/agent-knowledge/behaviors/initiative 檢查 | 2 |
| 5 | 用 synoagentcli 讀取試算表 16hxfbz5j4kWqgimnzrCbcQAGCzTOnHu 的分頁 tid=16，列出每一筆 FAIL（列號、內容、失敗原因） | 1（逐筆清單 `evidence/tid16-fail-rows.md`，行數 label `fail16-rows-count2`） |
| 6 | 依失敗原因歸類，每類找出根本原因 | 1 |
| 7 | 針對機制提出修正方法，讓同類 FAIL 不再出現 | 3, 4, 5 |
| 8 | 不在本專案範疇的類別，移到負責的專案並在本項記下移往何處 | 11 |
| 9 | 每個方法都要先過 initiative 的檢查（SKILL 的 General rule 與 Pre-closeout self-check） | 2 |
| 10 | 卡住的地方要自己調查、補資料並解決，不能只記錄、分類或略過；真的解決不了，要寫明驗證了什麼、為什麼解決不了、建議怎麼做 | 2 |
| 11 | 修正後重跑原本會 FAIL 的情境，確認不再出現 | 5 |
| 12 | 本項列出 tid=16 全部 FAIL 與歸類，每一類都有已落地的修正（附 commit 或檔案路徑）或已移出的去處 | 1, 11（每類的處置在類別表與 `initiative:` 行；去處檔案存在由 label `dest-exists` 證明） |
| 13 | 每個方法都附上 initiative 檢查結果：沒有只記錄或略過的阻礙 | 2 |
| 14 | 修正後重跑的結果：原本的 FAIL 不再出現 | 5 |
| 15 | 核心運作文件：TARGET.md、Synology-git-backend-SPEC.md、USER-PROMPT.md、STATE.md「## 範疇」，以及兩個 skill 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準 | 7, 8, 12 |
| 16 | 改 governed asset 依 [[asset-set]]＋[[execute-division]]，先寫 Contract 再 TDD | 3, 4, 7, 9 |
| 17 | 改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate | 8 |
| 18 | 發布只走 synology-git-backend／synology-agent-script wrapper | 10 |
| 19 | 結案前 /gate-qa | out of scope: /gate-qa 是本 Contract 之後由 project-run 執行的關卡，不是產品 |
| 20 | 不要用封堵的方式去做，看有沒有辦法用引導的或者其他方法（使用者 2026-11-27 常設裁示） | 3 |

### 收尾後驗證（DONE 之後才做，不列入驗收標準）

- 之後 tid=16 新出現的 FAIL 列，呼叫端錯誤類的訊息欄位應帶範例或下一步；由後續 close-check 抽查。

### Contract check output

GREEN: Contract is ready (12 acceptance criteria, 20 correspondence rows)

## Contract review log

Dispatch issued for round 1.

Dispatch issued for round 1.

Dispatch issued for round 1.

### Contract review round 1

```text
contract-review-1 | yes | evidence: item.md 使用者原話對照表第 1-20 列，原話每句都對到驗收標準 1-12 或標為 out of scope 並寫理由 | deviation:
contract-review-2 | yes | evidence: item.md 驗收標準 1-12，皆為具名測試或腳本結果；需讀數字的標準 1 與 7 指向 Session Log 的 label fail16-count 與 describe-actions-count，審查員只讀該 label 輸出 | deviation:
contract-review-3 | yes | evidence: item.md 標準 2、9、10 各寫明看哪裡（initiative 行與 label read-initiative、label criterion9-scope、Session Log 有無 ssh 開頭指令）與怎樣算是 | deviation:
```

Verdict: PASS (round 1, all three questions yes)
Script output (exit 0): PASS: round 1, all three questions yes; the Contract is fixed for the run
Contract hash at PASS: 08fb9d6663c7609d

## State Tracker

- 步驟: 產品 v2.39.0 已發布(d11ae821)、已部署、criterion 1-11 紀錄齊全；下一步 check-gate-ready 與 /gate-qa
- 自己的 commit: 0c17f6c0 55daf28e 1d1ff231 c4563bb f947ee04 6ebc0d16 e34c3f3d

| branch | 內容 | 狀態 |
|---|---|---|
| b1 | 引導式訊息 v2.39.0（RED 測試、實作、文件、SPEC；FAIL 清單與發布紀錄見 Session Log） | COMPLETE |

## Session Log
- PROJECT-RUN-MARK: start at=2026-12-03T09:49:35+08:00

Label: baseline-offline-backend
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-space-rumi/skill/synology-git-backend/tests/run-offline.ps1
```text
RED audit-isolation.tests.ps1: exit 1 FAIL A publish -IgnoreNoise exits 0 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-11432.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-2d0f04d4/nas && git commit -F /tmp/sgb-commit-msg-11432.txt -- 'a.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-2d0f04d4/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-2d0f04d4/nas","branch":null,"action":"publish","requested_paths":["a.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL A sync-upload-ahead -TempWorktree exits 0 === sync-upload-ahead: temp-worktree mode (/tmp/sgb-wt-d258e76fb7fb based on origin/master; NAS main tree not touched; -SkipRebase has no effect) === | === sync-upload-ahead: prechecks passed for 1 file(s); starting scp === | OK upload: docs/b.txt (from C:/Users/User/AppData/Local/Temp/sgb-offline-fx-2d0f04d4/b.txt) | === git status (pre-commit) === | fatal: not a git repository (or any of the parent directories): .git |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-wt-d258e76fb7fb. | FAIL: SSH step failed (exit 128): pre-commit status | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-2d0f04d4/nas","branch":null,"action":"sync-upload-ahead","requested_paths":["docs/b.txt"],"commit":null,"published":false,"verified":false,"side_effects":["uploaded docs/b.txt"],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL B explicit -AuditLogPath: exits 0 (no duplicate-parameter error) === git status (pre-commit) === |  | WARNING: -IgnoreNoise set -- proceeding with ONLY the -Paths files; leaving 2 noise path(s) untouched: |   a.txt |   noise.txt | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'c.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-6768.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-2d0f04d4/nas && git commit -F /tmp/sgb-commit-msg-6768.txt -- 'c.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-2d0f04d4/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-2d0f04d4/nas","branch":null,"action":"publish","requested_paths":["c.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"}
SKIP-LIVE branch-sync.tests.ps1
SKIP-LIVE bundle-retire.tests.ps1
GREEN check-asset-shape.tests.ps1
SKIP-LIVE check-remote-sync.tests.ps1
GREEN check-version-and-publish-scope.tests.ps1
RED completed-after-verification.tests.ps1: exit 1 FAIL V1 published but not verified: the commit is on upstream exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'v.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-14876.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-21278c36/nas && git commit -F /tmp/sgb-commit-msg-14876.txt -- 'v.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-21278c36/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-21278c36/nas","branch":null,"action":"publish","requested_paths":["v.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL V1 published true, verified false is not COMPLETED: PARTIAL, exit 3 exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'v.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-14876.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-21278c36/nas && git commit -F /tmp/sgb-commit-msg-14876.txt -- 'v.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-21278c36/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-21278c36/nas","branch":null,"action":"publish","requested_paths":["v.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL V1 code PUBLISHED_UNVERIFIED and safe_next_action names verify-published exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'v.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-14876.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-21278c36/nas && git commit -F /tmp/sgb-commit-msg-14876.txt -- 'v.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-21278c36/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-21278c36/nas","branch":null,"action":"publish","requested_paths":["v.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"}
SKIP-LIVE delete-bundle.tests.ps1
GREEN dryrun-contract.tests.ps1
RED git-queue-sheet.tests.ps1: exit 1   FAIL A1 publish with the queue on succeeds exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-2624.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-gq-f572d03a/nas && git commit -F /tmp/sgb-commit-msg-2624.txt -- 'a.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-gq-f572d03a/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-gq-f572d03a/nas","branch":null,"action":"publish","requested_paths":["a.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} |   FAIL A1 one row for our repo, status done, result OK <sha7> raw={"values":[["\u865f\u78bc\u724c","\u6a5f\u5668","repo","\u52d5\u4f5c","\u72c0\u614b","\u9032\u5834\u6642\u9593","\u5fc3\u8df3","\u7d50\u679c","\u6458\u8981","\u7d30\u7bc0","\u6301\u6709\u6642\u9593","\u5de5\u4f5c\u8b58\u5225","\u7248\u672c"],["other:1:aaaa","PC-X","/other/repo","publish","\u6301\u6709","2026-12-03T01:56:25Z","2026-12-03T01:56:25Z",""],["10401-DT-010:2624:3ce8c2c5","10401-DT-010","/tmp/sgb-offline-gq-f572d03a/nas","publish","\u5b8c\u6210","2026-12-03T01:56:28Z","2026-12-03T01:56:30Z","FAIL:SSH_FAILED","SSH step failed (exit 128): git commit","","2026-12-03T01:56:28Z","job-x","2.38.0"]]} repo=/tmp/sgb-offline-gq-f572d03a/nas |   FAIL C0 own row has 13 cells A-M and H stays a short code raw=13 result=FAIL:SSH_FAILED
GREEN hook-version-check.tests.ps1
GREEN identity-config-init.tests.ps1
GREEN identity-defaults.tests.ps1
SKIP-LIVE identity-defaults-live.tests.ps1
GREEN local-path-normalizer.tests.ps1
SKIP-LIVE merge-ff.tests.ps1
GREEN nas-rev-sync.tests.ps1
SKIP-LIVE nas-sync-actions.tests.ps1
RED offline-fixture.tests.ps1: exit 1 FAIL F1 publish exits 0 === git status (pre-commit) === |  | WARNING: -IgnoreNoise set -- proceeding with ONLY the -Paths files; leaving 1 noise path(s) untouched: |   peer.txt | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' '皜祈岫.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-5028.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-0f1e2898/nas && git commit -F /tmp/sgb-commit-msg-5028.txt -- 'a.txt' '皜祈岫.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-0f1e2898/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-0f1e2898/nas","branch":null,"action":"publish","requested_paths":["a.txt","皜祈岫.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL F1 upstream holds a.txt  | FAIL F1 peer.txt is still the only uncommitted entry
RED paths-noise-sidecar.tests.ps1: exit 1 FAIL P3 nas-commit-native with -Paths: COMPLETED, only a.txt published, other.txt not swept in exit=1 === git status (pre-commit) === | FAIL step: git commit | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-6e021e5a/nas.
GREEN permission-hook-call-form.tests.ps1
SKIP-LIVE publish-dir-prefix-nested.tests.ps1
SKIP-LIVE publish-many-paths.tests.ps1
SKIP-LIVE publish-pull-autostash.tests.ps1
SKIP-LIVE publish-staged-deletion.tests.ps1
SKIP-LIVE publish-temp-worktree.tests.ps1
RED push-files-archive-plan.tests.ps1: exit 1 FAIL P1 push-files -Message: COMPLETED, exit 0, published and verified exit=1 === push-files: prechecks passed for 2 file(s); starting scp === | OK write: docs/p1.txt (from C:/Users/User/AppData/Local/Temp/sgb-offline-fx-0371030b/local/p1.txt) | OK write: docs/sub/p2.txt (from C:/Users/User/AppData/Local/Temp/sgb-offline-fx-0371030b/local/p2.txt) |  | === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'docs/p1.txt' 'docs/sub/p2.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-13688.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-0371030b/nas && git commit -F /tmp/sgb-commit-msg-13688.txt -- 'docs/p1.txt' 'docs/sub/p2.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-0371030b/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-0371030b/nas","branch":null,"action":"push-files","requested_paths":["docs/p1.txt docs/sub/p2.txt"],"commit":null,"published":false,"verified":false,"side_effects":["uploaded docs/p1.txt","uploaded docs/sub/p2.txt"],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL P1 upstream holds both files in one new commit README.md
SKIP-LIVE read-ref.tests.ps1
SKIP-LIVE realign-main-tree.tests.ps1
SKIP-LIVE rebase-continue.tests.ps1
SKIP-LIVE reclaim-uploads.tests.ps1
GREEN remote-root-normalizer.tests.ps1
SKIP-LIVE remove-prune-and-write-verify.tests.ps1
RED result-contract.tests.ps1: exit 1 FAIL COMPLETED: status COMPLETED, exit 0, published true, commit equals the upstream tip exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-11284.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-2a82d52e/nas && git commit -F /tmp/sgb-commit-msg-11284.txt -- 'a.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-2a82d52e/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-2a82d52e/nas","branch":null,"action":"publish","requested_paths":["a.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL COMPLETED: action, requested_paths and side_effects are filled  | PASS FAILED last line is JSON with all 12 fields
RED retry-idempotent.tests.ps1: exit 1 FAIL A first publish: COMPLETED, exit 0 exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-12836.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-be9d4f7e/nas && git commit -F /tmp/sgb-commit-msg-12836.txt -- 'a.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-be9d4f7e/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-be9d4f7e/nas","branch":null,"action":"publish","requested_paths":["a.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL A retry: ALREADY_SYNCED, exit 0 (no false FAILED, does not die at git commit) exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-15504.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-be9d4f7e/nas && git commit -F /tmp/sgb-commit-msg-15504.txt -- 'a.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-be9d4f7e/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-be9d4f7e/nas","branch":null,"action":"publish","requested_paths":["a.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL A second retry: still ALREADY_SYNCED, counts unchanged
RED retry-paths-state-first.tests.ps1: exit 1 FAIL E setup: publish c.txt COMPLETED exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'c.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-10360.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-2d5a8eb7/nas && git commit -F /tmp/sgb-commit-msg-10360.txt -- 'c.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-2d5a8eb7/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-2d5a8eb7/nas","branch":null,"action":"publish","requested_paths":["c.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL E1 first revert-and-sync: COMPLETED, exit 0, published, verified exit=1 === commits to revert (newest first) === | 1a55329942cec215bb6e4d58d0507cae2df05fcd |  | === git revert (newest first) === | error: your local changes would be overwritten by revert. | hint: commit your changes or stash them to proceed. | fatal: revert failed | FAIL step: revert 1a55329942cec215bb6e4d58d0507cae2df05fcd | Remote command: cd /tmp/sgb-offline-fx-2d5a8eb7/nas && git revert --no-edit 1a55329942cec215bb6e4d58d0507cae2df05fcd | FAIL: SSH step failed (exit 128): revert 1a55329942cec215bb6e4d58d0507cae2df05fcd | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-2d5a8eb7/nas","branch":null,"action":"revert-and-sync","requested_paths":[],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL E2 retry: ALREADY_SYNCED, exit 0 (the revert already exists; it is not reverted again) exit=1 === commits to revert (newest first) === | 1a55329942cec215bb6e4d58d0507cae2df05fcd |  | === git revert (newest first) === | error: your local changes would be overwritten by revert. | hint: commit your changes or stash them to proceed. | fatal: revert failed | FAIL step: revert 1a55329942cec215bb6e4d58d0507cae2df05fcd | Remote command: cd /tmp/sgb-offline-fx-2d5a8eb7/nas && git revert --no-edit 1a55329942cec215bb6e4d58d0507cae2df05fcd | FAIL: SSH step failed (exit 128): revert 1a55329942cec215bb6e4d58d0507cae2df05fcd | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-2d5a8eb7/nas","branch":null,"action":"revert-and-sync","requested_paths":[],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"}
SKIP-LIVE sidecar-free-upload.tests.ps1
SKIP-LIVE snapshot-archive.tests.ps1
GREEN check-sgb-spec.tests.ps1
RED ssh-failclosed.tests.ps1: exit 1 PASS L1 every ssh fails: FAILED SSH_UNREACHABLE, exit 1 | PASS L2 only the lock script fails: FAILED SSH_UNREACHABLE, exit 1, not LOCK_TIMEOUT | PASS B1 hash probe fails: FAILED SSH_UNREACHABLE, exit 1 (not treated as "remote file absent")
GREEN stash-actions.tests.ps1
GREEN sync-local-clone-record-note.tests.ps1
RED two-hop-failure.tests.ps1: exit 1 FAIL publish status PARTIAL (not COMPLETED, not FAILED), exit 3 exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-10596.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-c21d8231/nas && git commit -F /tmp/sgb-commit-msg-10596.txt -- 'a.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-c21d8231/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-c21d8231/nas","branch":null,"action":"publish","requested_paths":["a.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL publish hop 1 kept (NAS HEAD is the commit field), hop 2 failed (upstream tip unchanged) commit= nas=5728d122949fd8ae2adda70aa1b000af5965fc8a | FAIL publish the rejected push is stated in the output
SKIP-LIVE upload-guard.tests.ps1
RED verify-nasrev.tests.ps1: exit 1 FAIL V1 setup: publish COMPLETED and upstream has the commit exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-3612.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-53ca5cb6/nas && git commit -F /tmp/sgb-commit-msg-3612.txt -- 'a.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-53ca5cb6/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-53ca5cb6/nas","branch":null,"action":"publish","requested_paths":["a.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | PASS V2 NAS on branch side, no -BranchName (upstream has no branch side): fails closed, never OK | FAIL V3 setup: temp-worktree push landed on upstream, NAS main tree HEAD did not move exit=1 === sync-upload-ahead: temp-worktree mode (/tmp/sgb-wt-afd236cfa154 based on origin/master; NAS main tree not touched; -SkipRebase has no effect) === | === sync-upload-ahead: prechecks passed for 1 file(s); starting scp === | OK upload: tw.txt (from C:\Users\User\AppData\Local\Temp\sgb-offline-fx-53ca5cb6\local\tw.txt) | === git status (pre-commit) === | fatal: not a git repository (or any of the parent directories): .git |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-wt-afd236cfa154. | FAIL: SSH step failed (exit 128): pre-commit status | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-53ca5cb6/nas","branch":null,"action":"sync-upload-ahead","requested_paths":["tw.txt"],"commit":null,"published":false,"verified":false,"side_effects":["uploaded tw.txt"],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"}
OFFLINE-TESTS: run=25 green=13 red=12 skipped-live=20
OFFLINE-TESTS-EXIT: 1
```
exit=1

Label: baseline-offline-backend
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-space-rumi/skill/synology-git-backend/tests/run-offline.ps1
```text
RED audit-isolation.tests.ps1: exit 1 FAIL A publish -IgnoreNoise exits 0 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-5172.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-550dff18/nas && git commit -F /tmp/sgb-commit-msg-5172.txt -- 'a.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-550dff18/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-550dff18/nas","branch":null,"action":"publish","requested_paths":["a.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL A sync-upload-ahead -TempWorktree exits 0 === sync-upload-ahead: temp-worktree mode (/tmp/sgb-wt-3534fb6eb7c9 based on origin/master; NAS main tree not touched; -SkipRebase has no effect) === | === sync-upload-ahead: prechecks passed for 1 file(s); starting scp === | OK upload: docs/b.txt (from C:/Users/User/AppData/Local/Temp/sgb-offline-fx-550dff18/b.txt) | === git status (pre-commit) === | fatal: not a git repository (or any of the parent directories): .git |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-wt-3534fb6eb7c9. | FAIL: SSH step failed (exit 128): pre-commit status | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-550dff18/nas","branch":null,"action":"sync-upload-ahead","requested_paths":["docs/b.txt"],"commit":null,"published":false,"verified":false,"side_effects":["uploaded docs/b.txt"],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL B explicit -AuditLogPath: exits 0 (no duplicate-parameter error) === git status (pre-commit) === |  | WARNING: -IgnoreNoise set -- proceeding with ONLY the -Paths files; leaving 2 noise path(s) untouched: |   a.txt |   noise.txt | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'c.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-11324.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-550dff18/nas && git commit -F /tmp/sgb-commit-msg-11324.txt -- 'c.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-550dff18/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-550dff18/nas","branch":null,"action":"publish","requested_paths":["c.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"}
SKIP-LIVE branch-sync.tests.ps1
SKIP-LIVE bundle-retire.tests.ps1
GREEN check-asset-shape.tests.ps1
SKIP-LIVE check-remote-sync.tests.ps1
GREEN check-version-and-publish-scope.tests.ps1
RED completed-after-verification.tests.ps1: exit 1 FAIL V1 published but not verified: the commit is on upstream exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'v.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-4376.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-478fc0ae/nas && git commit -F /tmp/sgb-commit-msg-4376.txt -- 'v.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-478fc0ae/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-478fc0ae/nas","branch":null,"action":"publish","requested_paths":["v.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL V1 published true, verified false is not COMPLETED: PARTIAL, exit 3 exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'v.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-4376.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-478fc0ae/nas && git commit -F /tmp/sgb-commit-msg-4376.txt -- 'v.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-478fc0ae/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-478fc0ae/nas","branch":null,"action":"publish","requested_paths":["v.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL V1 code PUBLISHED_UNVERIFIED and safe_next_action names verify-published exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'v.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-4376.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-478fc0ae/nas && git commit -F /tmp/sgb-commit-msg-4376.txt -- 'v.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-478fc0ae/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-478fc0ae/nas","branch":null,"action":"publish","requested_paths":["v.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"}
SKIP-LIVE delete-bundle.tests.ps1
GREEN dryrun-contract.tests.ps1
RED git-queue-sheet.tests.ps1: exit 1   FAIL A1 publish with the queue on succeeds exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-8836.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-gq-9457a83e/nas && git commit -F /tmp/sgb-commit-msg-8836.txt -- 'a.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-gq-9457a83e/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-gq-9457a83e/nas","branch":null,"action":"publish","requested_paths":["a.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} |   FAIL A1 one row for our repo, status done, result OK <sha7> raw={"values":[["\u865f\u78bc\u724c","\u6a5f\u5668","repo","\u52d5\u4f5c","\u72c0\u614b","\u9032\u5834\u6642\u9593","\u5fc3\u8df3","\u7d50\u679c","\u6458\u8981","\u7d30\u7bc0","\u6301\u6709\u6642\u9593","\u5de5\u4f5c\u8b58\u5225","\u7248\u672c"],["other:1:aaaa","PC-X","/other/repo","publish","\u6301\u6709","2026-12-03T02:01:56Z","2026-12-03T02:01:56Z",""],["10401-DT-010:8836:e665aa49","10401-DT-010","/tmp/sgb-offline-gq-9457a83e/nas","publish","\u5b8c\u6210","2026-12-03T02:02:00Z","2026-12-03T02:02:03Z","FAIL:SSH_FAILED","SSH step failed (exit 128): git commit","","2026-12-03T02:02:01Z","job-x","2.38.0"]]} repo=/tmp/sgb-offline-gq-9457a83e/nas |   FAIL C0 own row has 13 cells A-M and H stays a short code raw=13 result=FAIL:SSH_FAILED
GREEN hook-version-check.tests.ps1
GREEN identity-config-init.tests.ps1
GREEN identity-defaults.tests.ps1
SKIP-LIVE identity-defaults-live.tests.ps1
GREEN local-path-normalizer.tests.ps1
SKIP-LIVE merge-ff.tests.ps1
GREEN nas-rev-sync.tests.ps1
SKIP-LIVE nas-sync-actions.tests.ps1
RED offline-fixture.tests.ps1: exit 1 FAIL F1 publish exits 0 === git status (pre-commit) === |  | WARNING: -IgnoreNoise set -- proceeding with ONLY the -Paths files; leaving 1 noise path(s) untouched: |   peer.txt | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' '皜祈岫.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-12740.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-6c3176e6/nas && git commit -F /tmp/sgb-commit-msg-12740.txt -- 'a.txt' '皜祈岫.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-6c3176e6/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-6c3176e6/nas","branch":null,"action":"publish","requested_paths":["a.txt","皜祈岫.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL F1 upstream holds a.txt  | FAIL F1 peer.txt is still the only uncommitted entry
RED paths-noise-sidecar.tests.ps1: exit 1 FAIL P3 nas-commit-native with -Paths: COMPLETED, only a.txt published, other.txt not swept in exit=1 === git status (pre-commit) === | FAIL step: git commit | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-0403e6e8/nas.
GREEN permission-hook-call-form.tests.ps1
SKIP-LIVE publish-dir-prefix-nested.tests.ps1
SKIP-LIVE publish-many-paths.tests.ps1
SKIP-LIVE publish-pull-autostash.tests.ps1
SKIP-LIVE publish-staged-deletion.tests.ps1
SKIP-LIVE publish-temp-worktree.tests.ps1
RED push-files-archive-plan.tests.ps1: exit 1 FAIL P1 push-files -Message: COMPLETED, exit 0, published and verified exit=1 === push-files: prechecks passed for 2 file(s); starting scp === | OK write: docs/p1.txt (from C:/Users/User/AppData/Local/Temp/sgb-offline-fx-77280c84/local/p1.txt) | OK write: docs/sub/p2.txt (from C:/Users/User/AppData/Local/Temp/sgb-offline-fx-77280c84/local/p2.txt) |  | === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'docs/p1.txt' 'docs/sub/p2.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-7764.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-77280c84/nas && git commit -F /tmp/sgb-commit-msg-7764.txt -- 'docs/p1.txt' 'docs/sub/p2.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-77280c84/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-77280c84/nas","branch":null,"action":"push-files","requested_paths":["docs/p1.txt docs/sub/p2.txt"],"commit":null,"published":false,"verified":false,"side_effects":["uploaded docs/p1.txt","uploaded docs/sub/p2.txt"],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL P1 upstream holds both files in one new commit README.md
SKIP-LIVE read-ref.tests.ps1
SKIP-LIVE realign-main-tree.tests.ps1
SKIP-LIVE rebase-continue.tests.ps1
SKIP-LIVE reclaim-uploads.tests.ps1
GREEN remote-root-normalizer.tests.ps1
SKIP-LIVE remove-prune-and-write-verify.tests.ps1
RED result-contract.tests.ps1: exit 1 FAIL COMPLETED: status COMPLETED, exit 0, published true, commit equals the upstream tip exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-5348.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-ad2a837e/nas && git commit -F /tmp/sgb-commit-msg-5348.txt -- 'a.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-ad2a837e/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-ad2a837e/nas","branch":null,"action":"publish","requested_paths":["a.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL COMPLETED: action, requested_paths and side_effects are filled  | PASS FAILED last line is JSON with all 12 fields
RED retry-idempotent.tests.ps1: exit 1 FAIL A first publish: COMPLETED, exit 0 exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-8328.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-febf865b/nas && git commit -F /tmp/sgb-commit-msg-8328.txt -- 'a.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-febf865b/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-febf865b/nas","branch":null,"action":"publish","requested_paths":["a.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL A retry: ALREADY_SYNCED, exit 0 (no false FAILED, does not die at git commit) exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-5620.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-febf865b/nas && git commit -F /tmp/sgb-commit-msg-5620.txt -- 'a.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-febf865b/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-febf865b/nas","branch":null,"action":"publish","requested_paths":["a.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL A second retry: still ALREADY_SYNCED, counts unchanged
RED retry-paths-state-first.tests.ps1: exit 1 FAIL E setup: publish c.txt COMPLETED exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'c.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-12480.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-2539a77c/nas && git commit -F /tmp/sgb-commit-msg-12480.txt -- 'c.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-2539a77c/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-2539a77c/nas","branch":null,"action":"publish","requested_paths":["c.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL E1 first revert-and-sync: COMPLETED, exit 0, published, verified exit=1 === commits to revert (newest first) === | 96495276edcbcb52384643a47fb6d804b87582b0 |  | === git revert (newest first) === | error: your local changes would be overwritten by revert. | hint: commit your changes or stash them to proceed. | fatal: revert failed | FAIL step: revert 96495276edcbcb52384643a47fb6d804b87582b0 | Remote command: cd /tmp/sgb-offline-fx-2539a77c/nas && git revert --no-edit 96495276edcbcb52384643a47fb6d804b87582b0 | FAIL: SSH step failed (exit 128): revert 96495276edcbcb52384643a47fb6d804b87582b0 | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-2539a77c/nas","branch":null,"action":"revert-and-sync","requested_paths":[],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL E2 retry: ALREADY_SYNCED, exit 0 (the revert already exists; it is not reverted again) exit=1 === commits to revert (newest first) === | 96495276edcbcb52384643a47fb6d804b87582b0 |  | === git revert (newest first) === | error: your local changes would be overwritten by revert. | hint: commit your changes or stash them to proceed. | fatal: revert failed | FAIL step: revert 96495276edcbcb52384643a47fb6d804b87582b0 | Remote command: cd /tmp/sgb-offline-fx-2539a77c/nas && git revert --no-edit 96495276edcbcb52384643a47fb6d804b87582b0 | FAIL: SSH step failed (exit 128): revert 96495276edcbcb52384643a47fb6d804b87582b0 | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-2539a77c/nas","branch":null,"action":"revert-and-sync","requested_paths":[],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"}
SKIP-LIVE sidecar-free-upload.tests.ps1
SKIP-LIVE snapshot-archive.tests.ps1
GREEN check-sgb-spec.tests.ps1
RED ssh-failclosed.tests.ps1: exit 1 PASS L1 every ssh fails: FAILED SSH_UNREACHABLE, exit 1 | PASS L2 only the lock script fails: FAILED SSH_UNREACHABLE, exit 1, not LOCK_TIMEOUT | PASS B1 hash probe fails: FAILED SSH_UNREACHABLE, exit 1 (not treated as "remote file absent")
GREEN stash-actions.tests.ps1
GREEN sync-local-clone-record-note.tests.ps1
RED two-hop-failure.tests.ps1: exit 1 FAIL publish status PARTIAL (not COMPLETED, not FAILED), exit 3 exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-10372.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-eab8481e/nas && git commit -F /tmp/sgb-commit-msg-10372.txt -- 'a.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-eab8481e/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-eab8481e/nas","branch":null,"action":"publish","requested_paths":["a.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL publish hop 1 kept (NAS HEAD is the commit field), hop 2 failed (upstream tip unchanged) commit= nas=92981101bcdab5584df2bb6be343455d970ec420 | FAIL publish the rejected push is stated in the output
SKIP-LIVE upload-guard.tests.ps1
RED verify-nasrev.tests.ps1: exit 1 FAIL V1 setup: publish COMPLETED and upstream has the commit exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-14652.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-d5e9349f/nas && git commit -F /tmp/sgb-commit-msg-14652.txt -- 'a.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-d5e9349f/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-d5e9349f/nas","branch":null,"action":"publish","requested_paths":["a.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | PASS V2 NAS on branch side, no -BranchName (upstream has no branch side): fails closed, never OK | FAIL V3 setup: temp-worktree push landed on upstream, NAS main tree HEAD did not move exit=1 === sync-upload-ahead: temp-worktree mode (/tmp/sgb-wt-e38c202f4dbe based on origin/master; NAS main tree not touched; -SkipRebase has no effect) === | === sync-upload-ahead: prechecks passed for 1 file(s); starting scp === | OK upload: tw.txt (from C:\Users\User\AppData\Local\Temp\sgb-offline-fx-d5e9349f\local\tw.txt) | === git status (pre-commit) === | fatal: not a git repository (or any of the parent directories): .git |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-wt-e38c202f4dbe. | FAIL: SSH step failed (exit 128): pre-commit status | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-d5e9349f/nas","branch":null,"action":"sync-upload-ahead","requested_paths":["tw.txt"],"commit":null,"published":false,"verified":false,"side_effects":["uploaded tw.txt"],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"}
OFFLINE-TESTS: run=25 green=13 red=12 skipped-live=20
OFFLINE-TESTS-EXIT: 1
```
exit=1

Label: baseline-self-tests-backend
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/skills/execute-item/script/run-self-tests.ps1 -AssetPath C:/Users/User/.claude/agent-space-rumi/skill/synology-git-backend
```text
GREEN check-remote-sync-paths-and-eol.ps1
GREEN delete-bundle-docs.ps1
GREEN docs-real-upstream-tip.ps1
GREEN fetch-upstream-ref-no-identity-config.ps1
GREEN fetch-upstream-ref-real-tip.ps1
RED git-queue-fail-detail-v2330.ps1: exit code 1: FAIL: git-queue-sheet.tests failed:   FAIL A1 publish with the queue on succeeds exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index
RED git-queue-sheet-v2320.ps1: exit code 1: FAIL: git-queue-sheet.tests failed:   FAIL A1 publish with the queue on succeeds exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index
GREEN merge-ff-head-verified.ps1
GREEN no-stale-deployment-copy-pointer.ps1
GREEN publish-restore-local-copy.ps1
GREEN realign-main-tree-behavior.ps1
GREEN reclaim-uploads-behavior.ps1
GREEN record-note-result-docs.ps1
RED run-regression-pull-autostash.ps1: exit code 1: PASS  check-remote-sync-paths-and-eol.ps1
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
SELF-TESTS: run=37 green=34 red=3
SELF-TESTS-EXIT: 1
```
exit=1

Label: fetch-tid16
Recorded command: python -I C:/tmp/apr/fetch16.py
```text
0 711105 b''
```
exit=0

Label: fail16-count
Recorded command: python -I C:/tmp/apr/fail16count.py
```text
DATA-ROWS 2276
FAIL-ROWS 530
88 PRECONDITION_REFUSED
73 UPLOAD_BASE_STALE; PUSHED_UNDER
62 ARGUMENT_INVALID
53 NOCODE
33 DIRTY_WORKTREE
26 NOISE_REFUSED
22 BASELINE_REFUSED
19 DIVERGED_DIRTY_WORKTREE
17 DIVERGED_REBASE_CONFLICT
13 UPSTREAM_TIP_UNVERIFIABLE
12 BRANCH_NOT_SYNCED
12 PRECONDITION_REFUSED; SHEET_DOWN
11 NAS_NOT_PUSHED_TO_UPSTREAM
10 ACTION_FAILED
10 MAIN_TREE_NOT_FAST_FORWARDED
7 SSH_FAILED
7 LOCAL_COMMITS_NOT_SUPERSEDED
6 ARGUMENT_INVALID; SHEET_DOWN
5 BUNDLE_NOT_CREATED
5 ACTION_FAILED; STOLEN
4 NOISE_REFUSED; SHEET_DOWN
4 UPLOAD_BASE_STALE; SHEET_DOWN; PUSHED_UNDER
4 SSH_UNREACHABLE
4 NOT_FOUND
3 CHECKOUT_B_FAILED
2 RECLAIM_FOREIGN_CHANGES
2 UPLOAD_BASE_BEHIND
2 BRANCH_NOT_ARCHIVED
2 PRECONDITION_REFUSED; SHEET_DOWN; CUT_IN
2 CONFIRM_REQUIRED
1 DIRTY_WORKTREE_AFTER_UPLOAD
1 DIVERGED_DIRTY_NO_UPLOAD
1 MERGE_BLOCKED_BY_OTHER_SESSION_DIRTY
1 REBASE_CONFLICT_ABORTED
1 GSWF_VERIFY
1 UNPUBLISHED_LOCAL_COMMITS
1 BASELINE_REFUSED; SHEET_DOWN; CUT_IN
1 WRAPPER_CRITERION
1 NOT_A_FILE; SHEET_DOWN
1 NOT_A_FILE
SUM 530
```
exit=0

Label: read-initiative
Recorded command: python -I -c print(open(r'C:/Users/User/.claude/agent-knowledge/behaviors/initiative/SKILL.md',encoding='utf-8').read())
```text
---
name: initiative
description: Proactive working attitude. When blocked, investigate, fill in missing information, solve it and recommend; never skip a blocker or close out carelessly. Load when the user types /initiative or points out the agent lacks initiative.
version: v1.0.0
---

# initiative

## Loading

When this skill is loaded, before doing any work:

1. Read `README.md` to confirm what the skill is for and what "done" looks like for this session.
2. If the current task conflicts with the goal bullets in README, stop and clarify with the user before proceeding.

This block runs at load time; it is the self-check that binds every session to README before any response is shaped.

---

The slash command `/initiative` (see [[initiative-command]]) only loads this skill. The rule lives here and nowhere else.

## General rule

Work proactively. When blocked, investigate on your own, fill in the missing information, find a way to solve it and give a recommendation. Do not skip a blocker and do not close out carelessly.

Apply the same judgment to every situation no rule covers. Do not wait for the user to add one more rule for each new case.

Signs of missing initiative that this rule corrects:

- a blocker is only recorded, filed or skipped instead of solved
- a question is put to the user without first checking past records and the current state, and without a useful recommendation
- the work is closed out carelessly
- a task is left out

## Pre-closeout self-check

Before closing out, ask: is there a blocker I only recorded, classified or skipped, without solving it?

- If there is, solve it first, then close out.
- If it truly cannot be solved, write down what was verified, why it cannot be solved, and the recommendation.

## When reminded

When the user reminds the agent (this is an adjustment of working attitude):

1. Stop the closeout in progress.
2. Go back and redo the work under the general rule and the self-check: investigate what needs investigating, fill in the missing information, give the recommendation, solve the blocker, then close out.
3. Keep this working style for the rest of the session.

## Done condition

The skill is done for a session when the general rule and the self-check were applied before every closeout: each blocker is either solved, or written down with what was verified, why it cannot be solved and the recommendation.

## Completion

This asset is outcome-driven. Route guidance is not defined here.

1. Read `README.md` — understand the intended outcome.
2. Check the personal LLM wiki for any prior caveat matching the current task.
3. Use the capabilities listed in this SKILL to reach the outcome.
4. Self-review against `README.md`'s goal-form bullets before declaring done.
5. If a new error or caveat surfaces that future runs should avoid, record it via `/wiki-save` to the personal LLM wiki instead of an asset-local file.
6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
7. When this run changes the asset directly (not inside a `/project-run` run) and the asset has a `tests/self`, run `[[execute-item]]`'s `script/run-self-tests.ps1 -AssetPath <asset-root>` and go on only when it exits 0.
8. Deliver only when the goal bullets are satisfied.
```
exit=0

Label: consistency-after
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath C:/Users/User/.claude/agent-space-rumi/project/synology-agent-script-maintain -FixOrphan
```text
FIXED: items/todo-sgb-guided-messages-filemap-json-longcmd-20261203.md
FIXED: items/todo-sgb-sync-gate-refusals-diverged-nas-upstream-no-guidance-20261203.md
FIXED-COUNT: 待辦索引表（80 項） header=80 -> 82
LEFTOVER: items/todo-gitbash-python3-shim-pythonhome-20261102
```
exit=1

Label: red-guided-messages
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-space-rumi/skill/synology-git-backend/tests/guided-messages.tests.ps1
```text
ASSERT: G1 hint text for 'C:/tmp/no-such-dir/${ITEM}/x.md': /no-such-dir/${ITEM}/x.md
{"status":"BLOCKED","code":"PRECONDITION_REFUSED","repo":"rumi725p.synology.me:/tmp/sgb-gm-1796265448/sgb-gm-1796265448","branch":null,"action":"write","requested_paths":["x.md"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"fix the refused precondition named above, then re-run the same command"}
ASSERT: G1 example for 'C:/tmp/no-such-dir/${ITEM}/x.md': /no-such-dir/${ITEM}/x.md
{"status":"BLOCKED","code":"PRECONDITION_REFUSED","repo":"rumi725p.synology.me:/tmp/sgb-gm-1796265448/sgb-gm-1796265448","branch":null,"action":"write","requested_paths":["x.md"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"fix the refused precondition named above, then re-run the same command"}
ASSERT: G1 hint text for 'C:/tmp/no-such-dir/$(pwd)/x.md': p/no-such-dir/$(pwd)/x.md
{"status":"BLOCKED","code":"PRECONDITION_REFUSED","repo":"rumi725p.synology.me:/tmp/sgb-gm-1796265448/sgb-gm-1796265448","branch":null,"action":"write","requested_paths":["x.md"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"fix the refused precondition named above, then re-run the same command"}
ASSERT: G1 example for 'C:/tmp/no-such-dir/$(pwd)/x.md': p/no-such-dir/$(pwd)/x.md
{"status":"BLOCKED","code":"PRECONDITION_REFUSED","repo":"rumi725p.synology.me:/tmp/sgb-gm-1796265448/sgb-gm-1796265448","branch":null,"action":"write","requested_paths":["x.md"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"fix the refused precondition named above, then re-run the same command"}
ASSERT: G2 code PRECONDITION_REFUSED: /no-such-dir/plain-missing.md
{"status":"BLOCKED","code":"ARGUMENT_INVALID","repo":"rumi725p.synology.me:/tmp/sgb-gm-1796265448/sgb-gm-1796265448","branch":null,"action":"write","requested_paths":["x.md"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"fix the refused precondition named above, then re-run the same command"}
ASSERT: G3a exit 2 (got 1)
ASSERT: G3a code ARGUMENT_INVALID: alRepo is needed (path of the local clone)
{"status":"FAILED","code":"ACTION_FAILED","repo":"rumi725p.synology.me:/tmp/sgb-gm-1796265448/sgb-gm-1796265448","branch":null,"action":"sync-local-clone","requested_paths":[],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"}
ASSERT: G3a example: alRepo is needed (path of the local clone)
{"status":"FAILED","code":"ACTION_FAILED","repo":"rumi725p.synology.me:/tmp/sgb-gm-1796265448/sgb-gm-1796265448","branch":null,"action":"sync-local-clone","requested_paths":[],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"}
ASSERT: G3b example: ust be in origin/master)
{"status":"BLOCKED","code":"ARGUMENT_INVALID","repo":"rumi725p.synology.me:/tmp/sgb-gm-1796265448/sgb-gm-1796265448","branch":null,"action":"sync-local-clone","requested_paths":[],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"fix the refused precondition named above, then re-run the same command"}
ASSERT: G4 example: er' (expected name@sha)
{"status":"BLOCKED","code":"ARGUMENT_INVALID","repo":"rumi725p.synology.me:/tmp/sgb-gm-1796265448/sgb-gm-1796265448","branch":"master","action":"bundle-branch","requested_paths":[],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"fix the refused precondition named above, then re-run the same command"}
FAIL: 10 assertion(s)
```
exit=1

Label: green-guided-messages
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-space-rumi/skill/synology-git-backend/tests/guided-messages.tests.ps1
```text
ASSERT: G2 code PRECONDITION_REFUSED: /no-such-dir/plain-missing.md
{"status":"BLOCKED","code":"ARGUMENT_INVALID","repo":"rumi725p.synology.me:/tmp/sgb-gm-1796265533/sgb-gm-1796265533","branch":null,"action":"write","requested_paths":["x.md"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"fix the refused precondition named above, then re-run the same command"}
FAIL: 1 assertion(s)
```
exit=1

Label: green-guided-messages
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-space-rumi/skill/synology-git-backend/tests/guided-messages.tests.ps1
```text
GREEN: all scenarios passed
```
exit=0

Label: red-guided-docs
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-space-rumi/skill/synology-git-backend/tests/self/guided-messages-docs.ps1
```text
FAIL: SKILL.md frontmatter version is not v2.39.0
FAIL: backend header is not v2.39.0
FAIL: describe version is not 2.39.0
FAIL: SgbQVersion is not 2.39.0
FAIL: README.md lacks v2.39.0
FAIL: SKILL.md lacks 'unexpanded shell variable'
FAIL: SKILL.md lacks 'Example:'
FAIL: SKILL.md lacks 'guided-messages.tests.ps1'
FAIL: README.md lacks 'guided-messages.tests.ps1'
FAIL: README.md lacks 'unexpanded shell variable'
FAIL: README.md lacks 'Example:'
FAIL: tests\git-queue-sheet.tests.ps1 still pins 2.38.0
FAIL: tests\git-queue-sheet.tests.ps1 does not pin 2.39.0
FAIL: tests\identity-config-init.tests.ps1 still pins 2.38.0
FAIL: tests\identity-config-init.tests.ps1 does not pin 2.39.0
FAIL: tests\stash-actions.tests.ps1 still pins 2.38.0
FAIL: tests\stash-actions.tests.ps1 does not pin 2.39.0
FAIL: tests\sync-local-clone-record-note.tests.ps1 still pins 2.38.0
FAIL: tests\sync-local-clone-record-note.tests.ps1 does not pin 2.39.0
FAIL: tests\delete-bundle.tests.ps1 still pins 2.38.0
FAIL: tests\delete-bundle.tests.ps1 does not pin 2.39.0
```
exit=1

Label: green-guided-docs
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-space-rumi/skill/synology-git-backend/tests/self/guided-messages-docs.ps1
```text
OK guided messages documented, versions 2.39.0
```
exit=0

Label: describe-offline-version
Recorded command: powershell -NoProfile -File C:/tmp/apr/desc.ps1 -Mode version
```text
version=2.39.0
```
exit=0

Label: describe-actions-count
Recorded command: powershell -NoProfile -File C:/tmp/apr/desc.ps1 -Mode count
```text
actions=43
```
exit=0

Label: spec-gate-run
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-space-rumi/skill/synology-git-backend/tests/spec-gate/check-sgb-spec.ps1 -SpecPath C:/Users/User/.claude/agent-space-rumi/project/synology-agent-script-maintain/Synology-git-backend-SPEC.md -BaseRef e391c14f -DeployRoot C:/Users/User/.claude -BaselineFile C:/Users/User/.claude/agent-space-rumi/skill/synology-git-backend/tests/spec-gate/baseline-subjects.txt
```text
INFO C02-actions 43 actions in ValidateSet
OK C02-mutating-subset 25 mutating actions all in ValidateSet
OK C02-required-action rebase-continue present in ValidateSet and mutatingActions
OK C02-classified all 43 actions classified (25 mutating, 18 read-only)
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
INFO C10-force-mention SKILL.md:30 (judge under sgb-5)
INFO C10-force-mention SKILL.md:38 (judge under sgb-5)
INFO C10-force-mention SKILL.md:42 (judge under sgb-5)
INFO C10-force-mention SKILL.md:47 (judge under sgb-5)
INFO C10-force-mention SKILL.md:93 (judge under sgb-5)
INFO C10-force-mention SKILL.md:94 (judge under sgb-5)
INFO C10-force-mention SKILL.md:188 (judge under sgb-5)
INFO C10-force-mention SKILL.md:190 (judge under sgb-5)
INFO C10-force-mention README.md:9 (judge under sgb-5)
INFO C10-force-mention README.md:13 (judge under sgb-5)
INFO C10-force-mention README.md:41 (judge under sgb-5)
OK C11-parallel-engine native-publish-verify.ps1 not in the skill directory
OK C11-parallel-engine-doc docs do not reference native-publish-verify
OK C12-version header, describe and SKILL all 2.39.0
OK C12-base-version version bumped v2.38.0 -> v2.39.0 since BaseRef
OK C13-test-markers all 45 test files carry Mode and SPEC-8 markers
OK C13-categories all 8 SPEC section 8 categories have a marked test
OK C13-hardcoded-path no hard-coded user paths in tests
OK C13-offline-runner offline runner present (run-offline.ps1)
INFO C13-live-test branch-sync.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test bundle-retire.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test check-remote-sync.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test delete-bundle.tests.ps1 is Live (not executed by the gate)
INFO C13-live-test guided-messages.tests.ps1 is Live (not executed by the gate)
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
SUMMARY mismatches=0 new=0 stale=0
```
exit=0

Label: after-offline-backend
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-space-rumi/skill/synology-git-backend/tests/run-offline.ps1
```text
RED audit-isolation.tests.ps1: exit 1 FAIL A publish -IgnoreNoise exits 0 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-1832.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-4c7723f0/nas && git commit -F /tmp/sgb-commit-msg-1832.txt -- 'a.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-4c7723f0/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-4c7723f0/nas","branch":null,"action":"publish","requested_paths":["a.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL A sync-upload-ahead -TempWorktree exits 0 === sync-upload-ahead: temp-worktree mode (/tmp/sgb-wt-8bc71fc8681e based on origin/master; NAS main tree not touched; -SkipRebase has no effect) === | === sync-upload-ahead: prechecks passed for 1 file(s); starting scp === | OK upload: docs/b.txt (from C:/Users/User/AppData/Local/Temp/sgb-offline-fx-4c7723f0/b.txt) | === git status (pre-commit) === | fatal: not a git repository (or any of the parent directories): .git |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-wt-8bc71fc8681e. | FAIL: SSH step failed (exit 128): pre-commit status | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-4c7723f0/nas","branch":null,"action":"sync-upload-ahead","requested_paths":["docs/b.txt"],"commit":null,"published":false,"verified":false,"side_effects":["uploaded docs/b.txt"],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL B explicit -AuditLogPath: exits 0 (no duplicate-parameter error) === git status (pre-commit) === |  | WARNING: -IgnoreNoise set -- proceeding with ONLY the -Paths files; leaving 2 noise path(s) untouched: |   a.txt |   noise.txt | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'c.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-15472.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-4c7723f0/nas && git commit -F /tmp/sgb-commit-msg-15472.txt -- 'c.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-4c7723f0/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-4c7723f0/nas","branch":null,"action":"publish","requested_paths":["c.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"}
SKIP-LIVE branch-sync.tests.ps1
SKIP-LIVE bundle-retire.tests.ps1
GREEN check-asset-shape.tests.ps1
SKIP-LIVE check-remote-sync.tests.ps1
GREEN check-version-and-publish-scope.tests.ps1
RED completed-after-verification.tests.ps1: exit 1 FAIL V1 published but not verified: the commit is on upstream exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'v.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-16712.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-f85ba217/nas && git commit -F /tmp/sgb-commit-msg-16712.txt -- 'v.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-f85ba217/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-f85ba217/nas","branch":null,"action":"publish","requested_paths":["v.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL V1 published true, verified false is not COMPLETED: PARTIAL, exit 3 exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'v.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-16712.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-f85ba217/nas && git commit -F /tmp/sgb-commit-msg-16712.txt -- 'v.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-f85ba217/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-f85ba217/nas","branch":null,"action":"publish","requested_paths":["v.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL V1 code PUBLISHED_UNVERIFIED and safe_next_action names verify-published exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'v.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-16712.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-f85ba217/nas && git commit -F /tmp/sgb-commit-msg-16712.txt -- 'v.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-f85ba217/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-f85ba217/nas","branch":null,"action":"publish","requested_paths":["v.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"}
SKIP-LIVE delete-bundle.tests.ps1
GREEN dryrun-contract.tests.ps1
RED git-queue-sheet.tests.ps1: exit 1   FAIL A1 publish with the queue on succeeds exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-8824.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-gq-bf9021ba/nas && git commit -F /tmp/sgb-commit-msg-8824.txt -- 'a.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-gq-bf9021ba/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-gq-bf9021ba/nas","branch":null,"action":"publish","requested_paths":["a.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} |   FAIL A1 one row for our repo, status done, result OK <sha7> raw={"values":[["\u865f\u78bc\u724c","\u6a5f\u5668","repo","\u52d5\u4f5c","\u72c0\u614b","\u9032\u5834\u6642\u9593","\u5fc3\u8df3","\u7d50\u679c","\u6458\u8981","\u7d30\u7bc0","\u6301\u6709\u6642\u9593","\u5de5\u4f5c\u8b58\u5225","\u7248\u672c"],["other:1:aaaa","PC-X","/other/repo","publish","\u6301\u6709","2026-12-03T02:52:58Z","2026-12-03T02:52:58Z",""],["10401-DT-010:8824:5f3cd874","10401-DT-010","/tmp/sgb-offline-gq-bf9021ba/nas","publish","\u5b8c\u6210","2026-12-03T02:53:01Z","2026-12-03T02:53:03Z","FAIL:SSH_FAILED","SSH step failed (exit 128): git commit","","2026-12-03T02:53:02Z","job-x","2.39.0"]]} repo=/tmp/sgb-offline-gq-bf9021ba/nas |   FAIL C0 own row has 13 cells A-M and H stays a short code raw=13 result=FAIL:SSH_FAILED
SKIP-LIVE guided-messages.tests.ps1
GREEN hook-version-check.tests.ps1
GREEN identity-config-init.tests.ps1
GREEN identity-defaults.tests.ps1
SKIP-LIVE identity-defaults-live.tests.ps1
GREEN local-path-normalizer.tests.ps1
SKIP-LIVE merge-ff.tests.ps1
GREEN nas-rev-sync.tests.ps1
SKIP-LIVE nas-sync-actions.tests.ps1
RED offline-fixture.tests.ps1: exit 1 FAIL F1 publish exits 0 === git status (pre-commit) === |  | WARNING: -IgnoreNoise set -- proceeding with ONLY the -Paths files; leaving 1 noise path(s) untouched: |   peer.txt | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' '皜祈岫.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-8884.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-5ffbb4a5/nas && git commit -F /tmp/sgb-commit-msg-8884.txt -- 'a.txt' '皜祈岫.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-5ffbb4a5/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-5ffbb4a5/nas","branch":null,"action":"publish","requested_paths":["a.txt","皜祈岫.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL F1 upstream holds a.txt  | FAIL F1 peer.txt is still the only uncommitted entry
RED paths-noise-sidecar.tests.ps1: exit 1 FAIL P3 nas-commit-native with -Paths: COMPLETED, only a.txt published, other.txt not swept in exit=1 === git status (pre-commit) === | FAIL step: git commit | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-399cf39f/nas.
GREEN permission-hook-call-form.tests.ps1
SKIP-LIVE publish-dir-prefix-nested.tests.ps1
SKIP-LIVE publish-many-paths.tests.ps1
SKIP-LIVE publish-pull-autostash.tests.ps1
SKIP-LIVE publish-staged-deletion.tests.ps1
SKIP-LIVE publish-temp-worktree.tests.ps1
RED push-files-archive-plan.tests.ps1: exit 1 FAIL P1 push-files -Message: COMPLETED, exit 0, published and verified exit=1 === push-files: prechecks passed for 2 file(s); starting scp === | OK write: docs/p1.txt (from C:/Users/User/AppData/Local/Temp/sgb-offline-fx-578d8060/local/p1.txt) | OK write: docs/sub/p2.txt (from C:/Users/User/AppData/Local/Temp/sgb-offline-fx-578d8060/local/p2.txt) |  | === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'docs/p1.txt' 'docs/sub/p2.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-10172.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-578d8060/nas && git commit -F /tmp/sgb-commit-msg-10172.txt -- 'docs/p1.txt' 'docs/sub/p2.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-578d8060/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-578d8060/nas","branch":null,"action":"push-files","requested_paths":["docs/p1.txt docs/sub/p2.txt"],"commit":null,"published":false,"verified":false,"side_effects":["uploaded docs/p1.txt","uploaded docs/sub/p2.txt"],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL P1 upstream holds both files in one new commit README.md
SKIP-LIVE read-ref.tests.ps1
SKIP-LIVE realign-main-tree.tests.ps1
SKIP-LIVE rebase-continue.tests.ps1
SKIP-LIVE reclaim-uploads.tests.ps1
GREEN remote-root-normalizer.tests.ps1
SKIP-LIVE remove-prune-and-write-verify.tests.ps1
RED result-contract.tests.ps1: exit 1 FAIL COMPLETED: status COMPLETED, exit 0, published true, commit equals the upstream tip exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-3124.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-4e98aff1/nas && git commit -F /tmp/sgb-commit-msg-3124.txt -- 'a.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-4e98aff1/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-4e98aff1/nas","branch":null,"action":"publish","requested_paths":["a.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL COMPLETED: action, requested_paths and side_effects are filled  | PASS FAILED last line is JSON with all 12 fields
RED retry-idempotent.tests.ps1: exit 1 FAIL A first publish: COMPLETED, exit 0 exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-12888.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-4f587a07/nas && git commit -F /tmp/sgb-commit-msg-12888.txt -- 'a.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-4f587a07/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-4f587a07/nas","branch":null,"action":"publish","requested_paths":["a.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL A retry: ALREADY_SYNCED, exit 0 (no false FAILED, does not die at git commit) exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-16668.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-4f587a07/nas && git commit -F /tmp/sgb-commit-msg-16668.txt -- 'a.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-4f587a07/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-4f587a07/nas","branch":null,"action":"publish","requested_paths":["a.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL A second retry: still ALREADY_SYNCED, counts unchanged
RED retry-paths-state-first.tests.ps1: exit 1 FAIL E setup: publish c.txt COMPLETED exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'c.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-4296.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-4704a633/nas && git commit -F /tmp/sgb-commit-msg-4296.txt -- 'c.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-4704a633/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-4704a633/nas","branch":null,"action":"publish","requested_paths":["c.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL E1 first revert-and-sync: COMPLETED, exit 0, published, verified exit=1 === commits to revert (newest first) === | 963afb0d26f49226373df566aa4653297429ccef |  | === git revert (newest first) === | error: your local changes would be overwritten by revert. | hint: commit your changes or stash them to proceed. | fatal: revert failed | FAIL step: revert 963afb0d26f49226373df566aa4653297429ccef | Remote command: cd /tmp/sgb-offline-fx-4704a633/nas && git revert --no-edit 963afb0d26f49226373df566aa4653297429ccef | FAIL: SSH step failed (exit 128): revert 963afb0d26f49226373df566aa4653297429ccef | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-4704a633/nas","branch":null,"action":"revert-and-sync","requested_paths":[],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL E2 retry: ALREADY_SYNCED, exit 0 (the revert already exists; it is not reverted again) exit=1 === commits to revert (newest first) === | 963afb0d26f49226373df566aa4653297429ccef |  | === git revert (newest first) === | error: your local changes would be overwritten by revert. | hint: commit your changes or stash them to proceed. | fatal: revert failed | FAIL step: revert 963afb0d26f49226373df566aa4653297429ccef | Remote command: cd /tmp/sgb-offline-fx-4704a633/nas && git revert --no-edit 963afb0d26f49226373df566aa4653297429ccef | FAIL: SSH step failed (exit 128): revert 963afb0d26f49226373df566aa4653297429ccef | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-4704a633/nas","branch":null,"action":"revert-and-sync","requested_paths":[],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"}
SKIP-LIVE sidecar-free-upload.tests.ps1
SKIP-LIVE snapshot-archive.tests.ps1
GREEN check-sgb-spec.tests.ps1
RED ssh-failclosed.tests.ps1: exit 1 PASS L1 every ssh fails: FAILED SSH_UNREACHABLE, exit 1 | PASS L2 only the lock script fails: FAILED SSH_UNREACHABLE, exit 1, not LOCK_TIMEOUT | PASS B1 hash probe fails: FAILED SSH_UNREACHABLE, exit 1 (not treated as "remote file absent")
GREEN stash-actions.tests.ps1
GREEN sync-local-clone-record-note.tests.ps1
RED two-hop-failure.tests.ps1: exit 1 FAIL publish status PARTIAL (not COMPLETED, not FAILED), exit 3 exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-12344.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-5b745acd/nas && git commit -F /tmp/sgb-commit-msg-12344.txt -- 'a.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-5b745acd/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-5b745acd/nas","branch":null,"action":"publish","requested_paths":["a.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | FAIL publish hop 1 kept (NAS HEAD is the commit field), hop 2 failed (upstream tip unchanged) commit= nas=ebc63777bea728ead5717ee42212b4e04a888e51 | FAIL publish the rejected push is stated in the output
SKIP-LIVE upload-guard.tests.ps1
RED verify-nasrev.tests.ps1: exit 1 FAIL V1 setup: publish COMPLETED and upstream has the commit exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index/HEAD) === | === git add -A -- 'a.txt' === | === git commit === | fatal: could not read log file '/tmp/sgb-commit-msg-14288.txt': No such file or directory | FAIL step: git commit | Remote command: cd /tmp/sgb-offline-fx-adb63483/nas && git commit -F /tmp/sgb-commit-msg-14288.txt -- 'a.txt' |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-offline-fx-adb63483/nas. | FAIL: SSH step failed (exit 128): git commit | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-adb63483/nas","branch":null,"action":"publish","requested_paths":["a.txt"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"} | PASS V2 NAS on branch side, no -BranchName (upstream has no branch side): fails closed, never OK | FAIL V3 setup: temp-worktree push landed on upstream, NAS main tree HEAD did not move exit=1 === sync-upload-ahead: temp-worktree mode (/tmp/sgb-wt-41a1970de383 based on origin/master; NAS main tree not touched; -SkipRebase has no effect) === | === sync-upload-ahead: prechecks passed for 1 file(s); starting scp === | OK upload: tw.txt (from C:\Users\User\AppData\Local\Temp\sgb-offline-fx-adb63483\local\tw.txt) | === git status (pre-commit) === | fatal: not a git repository (or any of the parent directories): .git |  | FAIL: publish failed. Inspect remote state manually on nas.test.invalid:/tmp/sgb-wt-41a1970de383. | FAIL: SSH step failed (exit 128): pre-commit status | {"status":"FAILED","code":"SSH_FAILED","repo":"nas.test.invalid:/tmp/sgb-offline-fx-adb63483/nas","branch":null,"action":"sync-upload-ahead","requested_paths":["tw.txt"],"commit":null,"published":false,"verified":false,"side_effects":["uploaded tw.txt"],"requires_user_authorization":false,"safe_next_action":"inspect the remote state with -Action status, then retry"}
OFFLINE-TESTS: run=25 green=13 red=12 skipped-live=21
OFFLINE-TESTS-EXIT: 1
```
exit=1

Label: after-self-tests-backend
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/skills/execute-item/script/run-self-tests.ps1 -AssetPath C:/Users/User/.claude/agent-space-rumi/skill/synology-git-backend
```text
GREEN check-remote-sync-paths-and-eol.ps1
GREEN delete-bundle-docs.ps1
GREEN docs-real-upstream-tip.ps1
GREEN fetch-upstream-ref-no-identity-config.ps1
GREEN fetch-upstream-ref-real-tip.ps1
RED git-queue-fail-detail-v2330.ps1: exit code 1: FAIL: git-queue-sheet.tests failed:   FAIL A1 publish with the queue on succeeds exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index
RED git-queue-sheet-v2320.ps1: exit code 1: FAIL: git-queue-sheet.tests failed:   FAIL A1 publish with the queue on succeeds exit=1 === git status (pre-commit) === |  | === classify -Paths (worktree/index
GREEN guided-messages-docs.ps1
GREEN merge-ff-head-verified.ps1
GREEN no-stale-deployment-copy-pointer.ps1
GREEN publish-restore-local-copy.ps1
GREEN realign-main-tree-behavior.ps1
GREEN reclaim-uploads-behavior.ps1
GREEN record-note-result-docs.ps1
RED run-regression-pull-autostash.ps1: exit code 1: PASS  check-remote-sync-paths-and-eol.ps1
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
SELF-TESTS: run=38 green=35 red=3
SELF-TESTS-EXIT: 1
```
exit=1

Label: criterion6-comm13
Recorded command: bash -c export LC_ALL=C; comm -13 C:/tmp/apr/base_off_red.txt C:/tmp/apr/after_off_red.txt; comm -13 C:/tmp/apr/base_self_red.txt C:/tmp/apr/after_self_red.txt
```text
(no output)
```
exit=0

Label: dest-exists
Recorded command: bash -c cd C:/Users/User/.claude/agent-space-rumi/project/synology-agent-script-maintain/items; for n in todo-git-publish-staged-dir-action-no-local-clone-20261130 todo-sgb-git-queue-fail-detail-20261119 todo-sgb-git-queue-sheet-20261118 todo-sgb-filemap-absolute-remote-misleading-noise-refused-20261128 todo-upstream-single-file-plumbing-push-20261103 todo-upload-ahead-refuses-on-others-dirty-files-needs-manual-stash-20261111 todo-realign-main-tree-no-discard-for-unpublishable-local-commits-20261126 todo-git-fix-realign-accept-backed-up-and-longpath-20261128 todo-git-sync-branches-not-synced-after-queue-wait-no-reason-20261128; do ls -d $n* ; done
```text
todo-git-publish-staged-dir-action-no-local-clone-20261130.md
todo-sgb-git-queue-fail-detail-20261119.md
todo-sgb-git-queue-sheet-20261118.md
todo-sgb-filemap-absolute-remote-misleading-noise-refused-20261128.md
todo-upstream-single-file-plumbing-push-20261103.md
todo-upload-ahead-refuses-on-others-dirty-files-needs-manual-stash-20261111.md
todo-realign-main-tree-no-discard-for-unpublishable-local-commits-20261126.md
todo-realign-main-tree-no-discard-for-unpublishable-local-commits-20261126.md.basehash
todo-git-fix-realign-accept-backed-up-and-longpath-20261128.md
todo-git-sync-branches-not-synced-after-queue-wait-no-reason-20261128.md
```
exit=0

Label: check-references-all
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/skills/project-run/script/check-references.ps1 -RepoRoot C:/Users/User/.claude/agent-space-rumi -Paths commands/close-check-rumi.md,project/close-check-rumi/STATE.md,project/close-check-rumi/USER-PROMPT.md,project/close-check-rumi/archive/close-check-rumi-item-20261201-155500-6f3a-space-clone-live-session-bundle-delete-contract.md,project/close-check-rumi/items/close-check-rumi-item-20261203-152004-a7c3-tid16-item-md-wip-only-on-backup-branch.md,project/close-check-rumi/memory/PLAN.md,project/close-check-rumi/memory/machines/10206-DT-016/C--AI-cowork/MEMORY.md,project/close-check-rumi/memory/machines/10206-DT-016/C--AI-cowork/reference_web_share_url.md,project/close-check-rumi/memory/machines/10206-DT-016/_snapshot.txt,project/close-check-rumi/memory/machines/10401-DT-010/_snapshot.txt,project/synology-agent-script-maintain/STATE.md,project/synology-agent-script-maintain/Synology-git-backend-SPEC.md,project/synology-agent-script-maintain/items/close-check-rumi-item-20261202-173000-3b7e-backend-stale-lock-pid-reuse-and-batch-basecommit.md,project/synology-agent-script-maintain/items/todo-office-sheet-tid16-fail-collect-and-prevent-20261128.md,project/synology-agent-script-maintain/items/todo-office-sheet-tid16-fail-collect-and-prevent-20261128/item.md,project/synology-agent-script-maintain/items/todo-sgb-guided-messages-filemap-json-longcmd-20261203.md,project/synology-agent-script-maintain/items/todo-sgb-sync-gate-refusals-diverged-nas-upstream-no-guidance-20261203.md,skill/close-check-rumi-scan/script/backup-repos.ps1,skill/synology-git-backend/README.md,skill/synology-git-backend/SKILL.md,skill/synology-git-backend/git-queue-sheet.ps1,skill/synology-git-backend/synology-git-backend.ps1,skill/synology-git-backend/tests/delete-bundle.tests.ps1,skill/synology-git-backend/tests/git-queue-sheet.tests.ps1,skill/synology-git-backend/tests/guided-messages.tests.ps1,skill/synology-git-backend/tests/identity-config-init.tests.ps1,skill/synology-git-backend/tests/self/delete-bundle-docs.ps1,skill/synology-git-backend/tests/self/guided-messages-docs.ps1,skill/synology-git-backend/tests/stash-actions.tests.ps1,skill/synology-git-backend/tests/sync-local-clone-record-note.tests.ps1
```text
DELETED: project/synology-agent-script-maintain/items/todo-office-sheet-tid16-fail-collect-and-prevent-20261128.md
README.md: Already a pro? Just edit this README.md and make it your own. Want to make it easy? [Use the template at the bottom](#editing-this-readme)!
commands/auto-project-run.md:   - **結果來源**（例如 `/home/jenkins/SynoCam/CIENVS/logs/latest`，或「把問題記錄到 <專案> 裡面 items」）→ 只在 review 模式處理：review-1 之前先讀該來源，把發現的問題逐條記成 `items/todo-<slug>.md`（已有對應 item 的就補進該 item，不重複開），`STATE.md` 加列。
commands/auto-project-run.md: 1. `STATE.md`／`README.md` 明示的核心參照文件（例如 `AGENT-ENVIRONMENT-ARCHITECTURE.md`）。
commands/auto-project-run.md: 讀 `STATE.md` 與 `items/` 底下每一項（含資料夾形式的 `items/<prefix>-<slug>/item.md`）。逐項對照核心文件與 repo／環境的實際狀態，判定為以下其一，每一種對應一個封存前綴（`[[asset-set]]` §1「Archive-only prefixes」）：
commands/auto-project-run.md: 對每個仍待辦的項目，檢查它要修改的範圍（會動到的檔案、資產、環境）是不是本專案的負責範圍。負責範圍以 review-0 的核心文件為準（例如 `STATE.md` 的「範疇」段、`README.md`、`TARGET.md`）。
commands/auto-project-run.md: - **不在範圍內，且能確定負責的專案**（依據本專案核心文件、或對方專案 `STATE.md` 的「範疇」段／`README.md`；分列、切 task、本地佇列的機制 item 屬 token-saving，見 review-3）：移到該專案。
commands/auto-project-run.md:   2. 把 item 檔（資料夾形式整個資料夾）移到目標專案的 `items/`，檔名不變。目標專案 `STATE.md` 的待辦索引表加一列，原專案 `STATE.md` 刪掉對應列；兩邊表頭有「（N 項）」計數的，照實際列數改。
commands/auto-project-run.md: 2. `STATE.md` 對應列移到已完成表，摘要欄補一句結案依據（日期＋證據，例如 commit、檔案路徑、實測結果；`dropped-` 寫原因，`merged-` 寫併入的 item）。
commands/auto-project-run.md: - 還沒有 → 新增 `items/todo-<slug>.md`，寫明：觀察到的現象（列出涵蓋的症狀 item）、推測的機制缺口、讓問題不再出現的方向。`STATE.md` 加一列。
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
commands/auto-project-run.md: 1. `STATE.md`／`README.md` 明示的核心參照文件（例如 `AGENT-ENVIRONMENT-ARCHITECTURE.md`）。
commands/auto-project-run.md: 3. 專案所維護的 asset 的 `README.md`／`SKILL.md`（以及其 command 檔）。
commands/auto-project-run.md: 對每個仍待辦的項目，檢查它要修改的範圍（會動到的檔案、資產、環境）是不是本專案的負責範圍。負責範圍以 review-0 的核心文件為準（例如 `STATE.md` 的「範疇」段、`README.md`、`TARGET.md`）。
commands/auto-project-run.md: - **不在範圍內，且能確定負責的專案**（依據本專案核心文件、或對方專案 `STATE.md` 的「範疇」段／`README.md`；分列、切 task、本地佇列的機制 item 屬 token-saving，見 review-3）：移到該專案。
commands/auto-project-run.md: 3. 專案所維護的 asset 的 `README.md`／`SKILL.md`（以及其 command 檔）。
commands/auto-project-run.md: - 由沒參與本輪改動、唯讀的 fresh subagent 回答，只給位置（simply-check 的 `SKILL.md`、targets、sources），不給說明；一個 subagent 可一次答多個 item，每個 item 一行答案。主 session 不自己回答，答案行原樣帶到 review-8。
commands/auto-project-run.md: 跑 `python3 skill/auto-project-run/script/list_runnable.py <專案根目錄> [--base <資料夾>]`，它依共用「item 內的交接段」的定義逐項判定（輸出格式見 `skill/auto-project-run/SKILL.md`）。處理過的 item 會因封存或新增 `- [ ]` 待裁決而不再列入。`RUNNABLE-COUNT 0` 就跳到 run-8。輸出最後一行 `NEXT:` 直接寫出下一步：有可跑的 item 時是排在最前面的 `RUNNABLE` 路徑，沒有時是 `run-8`；照這一行接著做就是下一步（2026-10-30 使用者裁示「先改機制／提案 1 照你說的方式修改」，原文見 `skill/auto-project-run/USER-PROMPT.md`）。
commands/close-check-rumi.md: 依序執行下列八步。**本 command 只描述流程順序與參數覆蓋，不展開方法細節**——各步驟的方法一律以其委派對象為準。步驟 1 全程只讀；步驟 2 套用本機 MEMORY 的刪除清單、上傳本機 MEMORY 快照並更新計畫表，非只讀（寫入本機 MEMORY 與 agent-space-rumi 的 `project/close-check-rumi/memory/`，不執行 `--apply`）；步驟 3 依 `/git-fix` 主動把三層拉到完全同步，非只讀；步驟 4、5 依 `/git-fix` 在 verify 判定非 `OK`（含 `DIRTY`）時，接著把狀態拉齊，並非只讀；步驟 6 無條件執行,將本次執行中遇到的能力外事項記錄成待辦；步驟 6 另會先重驗既有待辦、自行封存現象已不成立者（寫入 `items/`／`archive/`／`STATE.md`）；步驟 7 執行 `/permissions-organize` 稽核並整理 allow rule,非唯讀（會寫入 settings.json）。
commands/close-check-rumi.md: > 1. Intent 2 中不需要 LLM 介入的固定動作 → 立刻加入待辦存到 `/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain`，不等使用者回覆、這層沒有前提條件。「加入待辦」只是記錄該動作存在，跟「動手解決該動作本身」是兩件事——後者仍需使用者另外裁示，不因為前者已無條件執行而跳過。寫完 item 後、通過步驟 6 的審核閘門、發布前，對該目標專案跑 `skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath <目標專案目錄> -FixOrphan`（腳本對任一專案通用），讓 `STATE.md` 有對應索引列，並與新 item 同一個 commit 發布；exit 非 0 不發布。
commands/close-check-rumi.md: **先判定歸屬再寫檔**：每一項寫檔前，先以「要修改／處理的對象歸哪個專案維護」判定負責專案（不以「在哪一步發現」判定），依據為各候選專案的 `README.md` 範圍段與 `STATE.md` 範疇；候選專案為 `agent-space-rumi/project/*` 與 `agent-workspace/` 下含 `STATE.md` 的專案目錄。
commands/close-check-rumi.md: 寫到其他專案的 item，寫完後、發布前對該目標專案跑 `skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath <目標專案目錄> -FixOrphan`，讓其 `STATE.md` 有對應索引列，並與新 item 同一個 commit 發布（目標專案在 agent-workspace 時，於 agent-workspace 發布）；exit 非 0 不發布。
commands/close-check-rumi.md: 新 item 檔名一律為 `items/close-check-rumi-item-<YYYYMMDD-HHMMSS>-<4 位隨機 hex>-<slug>.md`（以時間戳加短 hash 取代「取現有最大編號加 1」，避免併發 session 撞號；舊有數字編號的檔案維持原名；`STATE.md` 索引列由下方腳本新增，不手動編輯（下方「重驗既有待辦」自行封存時，改該 item 自己已解決列者除外）；有既有項目關聯時用 `[[slug]]` 互相參照）。本 command 執行完使用者即關閉視窗、不會回覆，這一步不等待使用者確認、沒有前提條件，記錄內容必須交代完整（現象、原因、建議下一步都要寫清楚），不能只留標題或摘要等使用者事後補完。
commands/close-check-rumi.md: 2. 現象已不成立且屬事實類（不涉及需要使用者價值裁示的取捨）→ 自行 `rename-then-archive`（`git mv` 到 `archive/`），並只修改該 item 自己在 `STATE.md` 的索引列為已解決（連結改指向 `archive/` 下的新路徑）、註明驗證依據與日期（`-FixOrphan` 只補列、不改既有列，故此列由本規則手動改）。封存與其 `STATE.md` 變更在同一個 `--only` commit 發布。
commands/close-check-rumi.md: 5. 自行封存的 item 於步驟 8 回報時，以其 `STATE.md` 已解決列逐項列出作為佐證。
commands/close-check-rumi.md: 本步驟執行完畢前，固定對本專案 `STATE.md` 與 `items/`／`archive/` 目錄做一次機械化一致性核對與補列：
commands/close-check-rumi.md: 回報不得以「待使用者裁示」「待使用者決定」等需要使用者即時回覆才能續行的語氣收尾——本 command 執行完使用者即關閉視窗、不會回覆，任何留待回覆的措辭都會造成資訊遺失。開始彙整本步驟的報告前，先確認本次執行所有需要日後人工判斷的事實都已依步驟 6 落地到檔案（三段式待辦，或對應專案的 `STATE.md`／`items`）；報告只能引用這些已落地檔案的路徑作為佐證，不能把尚未落地的事實直接當作回報內容本身。
commands/close-check-rumi.md: **審核閘門：本 command 任何步驟新建的 item（含步驟 1 收尾要求 1 的 item），寫完檔後、發布前都要通過 `/initiative` 與 `/simply-check`**（使用者裁示 2026-12-01，見 `project/close-check-rumi/USER-PROMPT.md`）：
commands/close-check-rumi.md: 2. 對留下的新 item 跑 `/simply-check`（誰回答、no 怎麼修見 `simply-check` SKILL），target = 這些新 item，sources = 本步驟與各 item 負責專案的 `README.md`／`USER-PROMPT.md`；`SIMPLY FAIL` 就修正後重跑，`SIMPLY PASS` 才發布。回答行與判定逐字納入步驟 8 回報。
commands/close-check-rumi.md: 依 `/memory-consolidate` 的步驟 1 處理本機 MEMORY：先套用本機 `machines/<COMPUTERNAME>/_pending-removal.txt`（有清單才做，依清單刪除本機對應 MEMORY 條目並回報），再上傳本機 MEMORY 快照到 `project/close-check-rumi/memory/machines/<COMPUTERNAME>/`，並更新 `project/close-check-rumi/memory/PLAN.md` 計畫表。本步驟放在四 repo 同步之前，讓快照 commit 在同一輪被同步。
commands/close-check-rumi.md: 依序執行下列八步。**本 command 只描述流程順序與參數覆蓋，不展開方法細節**——各步驟的方法一律以其委派對象為準。步驟 1 全程只讀；步驟 2 套用本機 MEMORY 的刪除清單、上傳本機 MEMORY 快照並更新計畫表，非只讀（寫入本機 MEMORY 與 agent-space-rumi 的 `project/close-check-rumi/memory/`，不執行 `--apply`）；步驟 3 依 `/git-fix` 主動把三層拉到完全同步，非只讀；步驟 4、5 依 `/git-fix` 在 verify 判定非 `OK`（含 `DIRTY`）時，接著把狀態拉齊，並非只讀；步驟 6 無條件執行,將本次執行中遇到的能力外事項記錄成待辦；步驟 6 另會先重驗既有待辦、自行封存現象已不成立者（寫入 `items/`／`archive/`／`STATE.md`）；步驟 7 執行 `/permissions-organize` 稽核並整理 allow rule,非唯讀（會寫入 settings.json）。
commands/close-check-rumi.md: > 1. Intent 2 中不需要 LLM 介入的固定動作 → 立刻加入待辦存到 `/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain`，不等使用者回覆、這層沒有前提條件。「加入待辦」只是記錄該動作存在，跟「動手解決該動作本身」是兩件事——後者仍需使用者另外裁示，不因為前者已無條件執行而跳過。寫完 item 後、通過步驟 6 的審核閘門、發布前，對該目標專案跑 `skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath <目標專案目錄> -FixOrphan`（腳本對任一專案通用），讓 `STATE.md` 有對應索引列，並與新 item 同一個 commit 發布；exit 非 0 不發布。
commands/close-check-rumi.md: **先判定歸屬再寫檔**：每一項寫檔前，先以「要修改／處理的對象歸哪個專案維護」判定負責專案（不以「在哪一步發現」判定），依據為各候選專案的 `README.md` 範圍段與 `STATE.md` 範疇；候選專案為 `agent-space-rumi/project/*` 與 `agent-workspace/` 下含 `STATE.md` 的專案目錄。
commands/close-check-rumi.md: 寫到其他專案的 item，寫完後、發布前對該目標專案跑 `skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath <目標專案目錄> -FixOrphan`，讓其 `STATE.md` 有對應索引列，並與新 item 同一個 commit 發布（目標專案在 agent-workspace 時，於 agent-workspace 發布）；exit 非 0 不發布。
commands/close-check-rumi.md: 新 item 檔名一律為 `items/close-check-rumi-item-<YYYYMMDD-HHMMSS>-<4 位隨機 hex>-<slug>.md`（以時間戳加短 hash 取代「取現有最大編號加 1」，避免併發 session 撞號；舊有數字編號的檔案維持原名；`STATE.md` 索引列由下方腳本新增，不手動編輯（下方「重驗既有待辦」自行封存時，改該 item 自己已解決列者除外）；有既有項目關聯時用 `[[slug]]` 互相參照）。本 command 執行完使用者即關閉視窗、不會回覆，這一步不等待使用者確認、沒有前提條件，記錄內容必須交代完整（現象、原因、建議下一步都要寫清楚），不能只留標題或摘要等使用者事後補完。
commands/close-check-rumi.md: 2. 現象已不成立且屬事實類（不涉及需要使用者價值裁示的取捨）→ 自行 `rename-then-archive`（`git mv` 到 `archive/`），並只修改該 item 自己在 `STATE.md` 的索引列為已解決（連結改指向 `archive/` 下的新路徑）、註明驗證依據與日期（`-FixOrphan` 只補列、不改既有列，故此列由本規則手動改）。封存與其 `STATE.md` 變更在同一個 `--only` commit 發布。
commands/close-check-rumi.md: 5. 自行封存的 item 於步驟 8 回報時，以其 `STATE.md` 已解決列逐項列出作為佐證。
commands/close-check-rumi.md: 本步驟執行完畢前，固定對本專案 `STATE.md` 與 `items/`／`archive/` 目錄做一次機械化一致性核對與補列：
commands/close-check-rumi.md: 回報不得以「待使用者裁示」「待使用者決定」等需要使用者即時回覆才能續行的語氣收尾——本 command 執行完使用者即關閉視窗、不會回覆，任何留待回覆的措辭都會造成資訊遺失。開始彙整本步驟的報告前，先確認本次執行所有需要日後人工判斷的事實都已依步驟 6 落地到檔案（三段式待辦，或對應專案的 `STATE.md`／`items`）；報告只能引用這些已落地檔案的路徑作為佐證，不能把尚未落地的事實直接當作回報內容本身。
commands/close-check-rumi.md: **同步完成後再做一次備份**：執行 `powershell -NoProfile -ExecutionPolicy Bypass -File C:\Users\User\.claude\agent-space-rumi\skill\close-check-rumi-scan\script\backup-repos.ps1 < /dev/null`，把上列四個 repo 各打包成 `<repo>.tar.gz` 直接覆蓋到 `\\10.17.173.1\File Storage - Rumi\temp`；其中 `agent-framework.tar.gz` 與 `agent-space-rumi.tar.gz` 另多存一份到 `\\rumihome.synology.me\download\claude-skills`。
commands/close-check-rumi.md: **先判定歸屬再寫檔**：每一項寫檔前，先以「要修改／處理的對象歸哪個專案維護」判定負責專案（不以「在哪一步發現」判定），依據為各候選專案的 `README.md` 範圍段與 `STATE.md` 範疇；候選專案為 `agent-space-rumi/project/*` 與 `agent-workspace/` 下含 `STATE.md` 的專案目錄。
commands/close-check-rumi.md: 2. 對留下的新 item 跑 `/simply-check`（誰回答、no 怎麼修見 `simply-check` SKILL），target = 這些新 item，sources = 本步驟與各 item 負責專案的 `README.md`／`USER-PROMPT.md`；`SIMPLY FAIL` 就修正後重跑，`SIMPLY PASS` 才發布。回答行與判定逐字納入步驟 8 回報。
commands/close-check-rumi.md: 1. 執行 `skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath <本專案目錄> -FixOrphan`。腳本以檔名為鍵，對每個 ORPHANED 檔案補一列索引（冪等，重複執行不會重複列），並輸出 `FIXED: <path>`；排除 `README.md` 與 `_` 開頭檔案。
commands/memory-consolidate.md: 輸出一張表，每條（合併重複後）一列：來源機器（幾台）、name、類型、建議歸宿（具體到檔案路徑與要插入的位置）、動作、信心（高／中／低）。同一份表寫進固定檔 `project/close-check-rumi/memory/PLAN.md`，每次執行整份覆寫。表後附：
commands/memory-consolidate.md: 1. 列舉本機所有 `~/.claude/projects/*/memory/`（含 `MEMORY.md` 與各 `*.md`），略過空目錄。
commands/memory-consolidate.md: 讀所有機器的所有 memory 檔，每個檔視為一條（或一個 `MEMORY.md` 索引行指向的一條）。記錄：來源機器、來源專案目錄、name、type（user / feedback / project / reference）、內容。
commands/memory-consolidate.md: 3. 從本機 MEMORY 移除已歸位的條目（刪檔並更新 `MEMORY.md` 索引）。其他機器的 MEMORY 本 command 碰不到：在 `machines/<COMPUTERNAME>/_pending-removal.txt` 寫下該機該刪的 name 清單，下次那台機器跑本 command 時，步驟 1 之前先依清單刪除並回報。
commands/memory-consolidate.md: 2. 複製到本機 clone：`~/.claude/agent-space-rumi/project/close-check-rumi/memory/machines/<COMPUTERNAME>/<project-dir-name>/`。整個機器目錄以本次快照覆蓋；本機已不存在的檔案從快照移除。每台機器另寫 `machines/<COMPUTERNAME>/_snapshot.txt`，記錄時間與檔案數。
commands/memory-consolidate.md: fetch／對齊本機 clone 到上游最新（`fetch-upstream-ref` 或 `read -Ref origin/master`），列出 `machines/*/_snapshot.txt`。回報每台機器的快照時間；超過 14 天或不存在的機器標記「缺快照」，提醒使用者到該機器跑 `/memory-consolidate --collect-only`。缺快照不阻擋流程，但計畫中註明「未涵蓋」。
commands/memory-consolidate.md: 2. 複製到本機 clone：`~/.claude/agent-space-rumi/project/close-check-rumi/memory/machines/<COMPUTERNAME>/<project-dir-name>/`。整個機器目錄以本次快照覆蓋；本機已不存在的檔案從快照移除。每台機器另寫 `machines/<COMPUTERNAME>/_snapshot.txt`，記錄時間與檔案數。
commands/memory-consolidate.md: fetch／對齊本機 clone 到上游最新（`fetch-upstream-ref` 或 `read -Ref origin/master`），列出 `machines/*/_snapshot.txt`。回報每台機器的快照時間；超過 14 天或不存在的機器標記「缺快照」，提醒使用者到該機器跑 `/memory-consolidate --collect-only`。缺快照不阻擋流程，但計畫中註明「未涵蓋」。
commands/memory-consolidate.md: | SKILL | 描述「做某件事該怎麼做／要避開什麼」，且有對應的現有 SKILL（掃 `~/.claude/skills/*/SKILL.md` 與 agent-space-rumi、agent-framework 的 `skill/`） | 併入該 SKILL 的 SKILL.md；慣例見 `asset-set` SKILL（規則放 SKILL.md、累積的踩雷放 wiki） |
commands/permissions-organize.md: 2. **Review gate: every handling decision passes `/initiative` and `/simply-check` before any real write** (user ruling 2026-12-01, see `skill/permission-lifecycle/USER-PROMPT.md`). In step 1, run every writing action that has `-DryRun` as DryRun only and make no other write, and write each decision as one line of a decision-list file: the item, its outcome, the SKILL 低-3 table row or step it relies on, and the exact rule text (or rewrite) it would write. Then:
commands/permissions-organize.md:    2. Run `/simply-check` (the `simply-check` SKILL defines who answers and how a no is fixed) with target = the decision list and sources = `permission-lifecycle` SKILL 低-3 and `skill/permission-lifecycle/USER-PROMPT.md`; on `SIMPLY FAIL`, fix and rerun. Only on `SIMPLY PASS` run the same actions for real, then the closing actions.
commands/sgb-spec-gate.md: description: Check synology-git-backend against Synology-git-backend-SPEC.md - run the mechanical script, then answer sgb-2..9 yes/no with evidence.
commands/sgb-spec-gate.md:    Baseline mode: add `-BaselineFile "<skill-root>\tests\spec-gate\baseline-subjects.txt"`. The script then prints `NEW <check-id> <subject>` for a violation the baseline does not list and `STALE <check-id> <subject>` for a baseline entry that no longer occurs; exit 3 = NEW, exit 4 = STALE only, exit 1 = only baselined violations remain, exit 0 = none remain, exit 2 = usage error. Run it with the baseline before publishing any change to `synology-git-backend.ps1`; the baseline file may only shrink.
project/close-check-rumi/README.md: - `commands/close-check-rumi.md` 本身的規則調整、待驗證項目
project/close-check-rumi/README.md: - 每一條 MEMORY 的歸類決定都列在計畫表（`memory/PLAN.md`），從提出到歸位／保留／刪除都查得到（原 `memory-consolidate` 專案已併入，2026-10-29）
project/close-check-rumi/README.md: - `/memory-consolidate` 指令本身（`commands/memory-consolidate.md`）的維護，以及它在 `memory/` 下的產出：各機快照（`memory/machines/<電腦名>/`）、計畫表（`memory/PLAN.md`，每次覆寫）、`memory/backup/`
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
project/synology-agent-script-maintain/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
project/synology-agent-script-maintain/delegate/todo-backend-lacks-nas-command-exec-action-split/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-backend-lacks-nas-command-exec-action-split/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-backend-lacks-nas-command-exec-action-split/ctx/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
project/synology-agent-script-maintain/delegate/todo-backend-lacks-nas-command-exec-action-split/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-backend-lacks-nas-command-exec-action-split/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-backend-lacks-nas-command-exec-action-split/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-backend-lacks-nas-command-exec-action-split/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116-split/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116-split/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116-split/ctx/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116-split/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116-split/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116-split/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116-split/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120-split-1/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120-split-1/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120-split-1/ctx/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
project/synology-agent-script-maintain/delegate/todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120-split-2/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120-split-2/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120-split-2/ctx/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-1/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-1/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-1/ctx/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-1/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-1/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-1/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-1/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-2/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-2/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-2/ctx/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-2/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-2/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-2/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-2/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-3/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-3/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-3/ctx/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-3/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-3/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-3/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-3/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-4/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-4/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-4/ctx/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-4/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-4/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-4/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-4/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-5/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-5/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-5/ctx/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-5/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-5/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-5/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-5/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-6/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-6/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-6/ctx/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-6/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-6/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-6/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-6/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-permissions-organize-uncheckable-command-prompts-20261014-split-1/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-permissions-organize-uncheckable-command-prompts-20261014-split-1/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-permissions-organize-uncheckable-command-prompts-20261014-split-1/ctx/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
project/synology-agent-script-maintain/delegate/todo-permissions-organize-uncheckable-command-prompts-20261014-split-2/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-permissions-organize-uncheckable-command-prompts-20261014-split-2/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-permissions-organize-uncheckable-command-prompts-20261014-split-2/ctx/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-1/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-1/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-1/ctx/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-2/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-2/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-2/ctx/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-3/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-3/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-3/ctx/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-4/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-4/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-4/ctx/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split/ctx/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split/ctx/items/README.md: 完成後搬到 `../archive/`（不是原地改檔名）；`STATE.md` 只放索引，完整內容放這裡。
project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split/ctx/items/README.md: 項目不多時不必用這個資料夾，直接寫在 `STATE.md` 即可。
project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split-2/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split-2/ctx/README.md: - 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split-2/ctx/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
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
skill/auto-project-run/SKILL.md: 6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
skill/auto-project-run/SKILL.md: Run mode step run-1. Read-only. Walks `items/` (base inferred from `STATE.md` links, or given by `--base`), takes every file-form `<prefix>-x.md` and folder-form `<prefix>-x/item.md` whose prefix is `todo-`, `contract-`, `plan-`, `execute-` or `qa-`, and classifies it by the item handoff sections defined in `commands/auto-project-run.md`:
skill/auto-project-run/SKILL.md: Run mode step run-1. Read-only. Walks `items/` (base inferred from `STATE.md` links, or given by `--base`), takes every file-form `<prefix>-x.md` and folder-form `<prefix>-x/item.md` whose prefix is `todo-`, `contract-`, `plan-`, `execute-` or `qa-`, and classifies it by the item handoff sections defined in `commands/auto-project-run.md`:
skill/auto-project-run/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/auto-project-run/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/close-check-rumi-scan/README.md: - `commands/close-check-rumi.md` 步驟 5 先跑腳本、只讀結果表，並要求新寫的待辦使用 reverify block。
skill/close-check-rumi-scan/README.md: - `commands/close-check-rumi.md` 步驟 5 在新待辦寫完後跑 `check_block.py`，有 `FAIL` 必須補齊重跑到 exit 0，缺 block 的新待辦因此被機械擋下，而不只靠規則文字。
skill/close-check-rumi-scan/README.md: - 腳本不封存、不改 STATE.md、不寫任何檔案；封存仍由 `/close-check-rumi` 依自己的規則處理。
skill/close-check-rumi-scan/README.md: - 腳本不封存、不改 STATE.md、不寫任何檔案；封存仍由 `/close-check-rumi` 依自己的規則處理。
skill/close-check-rumi-scan/README.md: - 每個 item 剛好一列，格式為 `RESULT<TAB>檔名<TAB>說明`，依檔名排序；`README.md`、底線開頭的檔、非 `.md` 檔不算 item。
skill/close-check-rumi-scan/SKILL.md: 6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
skill/close-check-rumi-scan/SKILL.md: python3 script/convert_block.py extract  <item.md>
skill/close-check-rumi-scan/SKILL.md: python3 script/convert_block.py cases    <item.md> [<item.md> ...]
skill/close-check-rumi-scan/SKILL.md: python3 script/convert_block.py assemble <item.md> <directions.tsv>
skill/close-check-rumi-scan/SKILL.md: python3 script/convert_block.py apply    <item.md> <directions.tsv>
skill/close-check-rumi-scan/SKILL.md: 1. Read `README.md` to confirm what "done" looks like.
skill/close-check-rumi-scan/SKILL.md: - Reads every `*.md` in `<items-dir>` except `README.md` and names starting with `_`.
skill/close-check-rumi-scan/SKILL.md: - An item is enforced when its name is `close-check-rumi-item-<YYYYMMDD-HHMMSS>-<4hex>-<slug>.md` with a timestamp at or after the cutoff (default `20261021-000000`, `--from` overrides it). Every other `*.md` (legacy numbering, older timestamps, `README.md`, names starting with `_`) is skipped and only counted. `--only` limits the candidates to the named files.
skill/close-check-rumi-scan/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/close-check-rumi-scan/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/git-fix/SKILL.md: Anything not fixed or merely set aside (a `backup/pre-sync-*` branch with others' content, a diverged repo with backup branch, a setup smoke timeout) becomes a three-part item (phenomenon / why the agent cannot handle it / suggested next step) in the owning project's `items/` with its `STATE.md` row; publish it through Part A step 3. The owning project is the one whose item or session produced the backed-up content (find it through the commit message, `_audit.log` or the item that names the touched files), not the project of the command that called git-fix; when no owner can be found, say so in the report. The suggested next step names the merge: which commits to rebase or cherry-pick onto which branch. Items that depend on that content get a `## 待裁決` entry pointing at it. An item records what was backed up or what failed; it never replaces the alignment itself.
skill/git-fix/SKILL.md: Anything not fixed or merely set aside (a `backup/pre-sync-*` branch with others' content, a diverged repo with backup branch, a setup smoke timeout) becomes a three-part item (phenomenon / why the agent cannot handle it / suggested next step) in the owning project's `items/` with its `STATE.md` row; publish it through Part A step 3. The owning project is the one whose item or session produced the backed-up content (find it through the commit message, `_audit.log` or the item that names the touched files), not the project of the command that called git-fix; when no owner can be found, say so in the report. The suggested next step names the merge: which commits to rebase or cherry-pick onto which branch. Items that depend on that content get a `## 待裁決` entry pointing at it. An item records what was backed up or what failed; it never replaces the alignment itself.
skill/git-fix/SKILL.md: Read `README.md` first to confirm the goal: four repos, three layers, fully synced. Deploy-layer method details belong to agent-framework's `framework-lifecycle` skill (`## Install flow`); this file records the order and the judgment calls.
skill/git-fix/SKILL.md: 1. Read `README.md`.
skill/git-fix/SKILL.md: NAS access goes only through `synology-git-backend.ps1` (`~/.claude/skills/synology-git-backend`, `-RemoteRoot /home/jenkins/<repo>`) and the `synology-agent-script` wrapper (Git Bash: `MSYS_NO_PATHCONV=1`); never a native `ssh` command on the NAS. When an action this procedure needs is missing, stop, record an item in synology-agent-script-maintain and add the action; do not work around it by hand. Local clones live under `~/.claude/<repo>`.
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
skill/permission-lifecycle/README.md: - 完整 hook 邏輯、I/O 契約、CLI 參數判準、目錄結構、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/SKILL.md: `hook-session-start.ps1` records one entry per day of the user-wide `~/.claude/settings.json` allow list into `rule-log.jsonl` (the count comes from the shared `Get-PLRuleCount` in `lib-analysis.ps1`, the same function `update-watermark` uses; project-level `settings.local.json` is never counted), and when the rule count grows past the last audit watermark by more than **`$PL_RULE_GROWTH_THRESHOLD` (v1.4.1 = 30)**, it **writes the `pending-audit.json` audit flag** (read by `hook-userpromptsubmit-analysis-check.ps1`, which then asks Claude to update the `permission-lifecycle-audit` project's ([[asset-set]] project kind) `STATE.md` -- as of v1.3.0 it no longer calls the now-deleted `todo-manager.ps1` directly, and as of v1.9.0 it no longer accumulates TODO entries via the `todo-management` SKILL).
skill/permission-lifecycle/SKILL.md: | **Full logic** | 1) dot-source `lib-analysis.ps1` to get `$PL_RULE_GROWTH_THRESHOLD` (v1.4.1 = 30). 2) Compute `currentCount` with `Get-PLRuleCount` (user-wide `~/.claude/settings.json` `permissions.allow` only). 3) If `rule-log.jsonl` hasn't logged an entry today yet (compare the last entry's `date`), append one `{date, ts, count, rules[]}`. 4) Read `count` from `watermark.json` and compute `delta = currentCount - watermark`; if `delta < THRESHOLD`, stop. 5) If `delta >= THRESHOLD` -> overwrite `pending-audit.json` (`{ts, currentCount, watermark, delta, threshold}`), which the UserPromptSubmit hook reads and then asks Claude to update the `permission-lifecycle-audit` project's `STATE.md`. |
skill/permission-lifecycle/SKILL.md: 5. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
skill/permission-lifecycle/SKILL.md: `hook-session-start.ps1` records one entry per day of the user-wide `~/.claude/settings.json` allow list into `rule-log.jsonl` (the count comes from the shared `Get-PLRuleCount` in `lib-analysis.ps1`, the same function `update-watermark` uses; project-level `settings.local.json` is never counted), and when the rule count grows past the last audit watermark by more than **`$PL_RULE_GROWTH_THRESHOLD` (v1.4.1 = 30)**, it **writes the `pending-audit.json` audit flag** (read by `hook-userpromptsubmit-analysis-check.ps1`, which then asks Claude to update the `permission-lifecycle-audit` project's ([[asset-set]] project kind) `STATE.md` -- as of v1.3.0 it no longer calls the now-deleted `todo-manager.ps1` directly, and as of v1.9.0 it no longer accumulates TODO entries via the `todo-management` SKILL).
skill/permission-lifecycle/SKILL.md: | **Full logic** | 1) dot-source `lib-analysis.ps1` to get `$PL_RULE_GROWTH_THRESHOLD` (v1.4.1 = 30). 2) Compute `currentCount` with `Get-PLRuleCount` (user-wide `~/.claude/settings.json` `permissions.allow` only). 3) If `rule-log.jsonl` hasn't logged an entry today yet (compare the last entry's `date`), append one `{date, ts, count, rules[]}`. 4) Read `count` from `watermark.json` and compute `delta = currentCount - watermark`; if `delta < THRESHOLD`, stop. 5) If `delta >= THRESHOLD` -> overwrite `pending-audit.json` (`{ts, currentCount, watermark, delta, threshold}`), which the UserPromptSubmit hook reads and then asks Claude to update the `permission-lifecycle-audit` project's `STATE.md`. |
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
skill/synology-agent-script/SKILL.md: 6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
skill/synology-agent-script/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for the current session.
skill/synology-agent-script/SKILL.md: 2. If the current task conflicts with `README.md` bullets, stop and clarify with the user before proceeding.
skill/synology-agent-script/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/synology-agent-script/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/synology-agent-script/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-agent-script.ps1` and its actions below; this SKILL.md is the entry map, not the runtime.
skill/synology-agent-script/SKILL.md: description: Unified agent CLI for general local file operations on this machine (skills-* / memory-* / archive-move / guarded-replace / git-sync-* actions). Split out of synology-git-tools -- git-* and todo-* responsibilities live elsewhere (synology-git-backend.ps1 directly, or script-steward.ps1). Boundary: this script owns local file manipulation and plain (non-git) file transfer to NAS shares, plus the local-clone-vs-NAS sync orchestration (git-sync-*) that calls into the backend for its NAS-side leg; synology-git-backend.ps1 owns the git/ssh-backed mutations themselves. The two collaborate (e.g. skills-delete and git-sync-* both call into the backend) but don't duplicate each other's scope.
skill/synology-agent-script/SKILL.md: a plain UNC network-share path -- no git/ssh, no synology-git-backend.ps1
skill/synology-agent-script/SKILL.md: asset's boundary (synology-git-backend.ps1 owns anything that needs a
skill/synology-agent-script/SKILL.md: the original path, commit, push) through `synology-git-backend.ps1`'s
skill/synology-git-backend/README.md:   match any files` 中止整個 publish（2026-10-02 close-check-rumi STATE.md 發布時實際踩到，當下
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/README.md:   match any files` 中止整個 publish（2026-10-02 close-check-rumi STATE.md 發布時實際踩到，當下
skill/synology-git-backend/README.md: - SPEC 基準版本：`Synology-git-backend-SPEC.md` 目前記載的基準版本是 `v2.17.1`；本資產目前為 v2.26.0，SPEC 與較舊的 item 文字衝突時以 SPEC 為準
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/README.md: - `synology-git-backend.ps1` 提供 43 個契約動作（status / read / write / list / remove / move / publish / describe / rev-parse / diff-paths / find / grep / log / archive-plan / revert-and-sync / push-files / verify-published / delete-branch / write-commit / remove-commit / nas-rev-sync / nas-commit-native / sync-upload-ahead / rebase-continue / merge-ff / fetch-upstream-ref / realign-main-tree / reclaim-uploads / branch-heads / push-branch / snapshot-backup / archive-branch / bundle-branch / retire-branch / queue-hold / queue-release / sync-local-clone / record-note / stash-list / stash-show / stash-drop / delete-bundle），寫入類動作全部帶 baseline-guard（`remove`/`remove-commit`/`nas-commit-native` 除外——刪除操作、以及直接 commit 既有 dirty 內容的操作，沒有單一「新內容」blob 可比對雜湊，語意由 SKILL.md 定義）
skill/synology-git-backend/README.md: - Header 版本、`describe` 輸出的 `version`、SKILL.md frontmatter `version` 三處必須一致；三者目前已一併收斂到 v2.39.0（v2.39.0：呼叫端錯誤的訊息帶範例與下一步、不新增封堵；`-LocalFile` 路徑含 `${...}` 或 `$(...)` 時，訊息加 unexpanded shell variable 提示與 `Example:`，`sync-local-clone` 缺 `-LocalRepo`／`-Commit` 與 `bundle-branch` 的 `-BranchName` 缺 `@sha` 也附 `Example:`，失敗碼與 exit code 不變；測試 `tests\guided-messages.tests.ps1`；）v2.38.0（v2.38.0：新增 `delete-bundle`，刪除 NAS `git-bundles` 下單一 .bundle 檔，需 `-ConfirmDelete`；）v2.37.0（v2.37.0：新增 `init-identity-config`，本機建立 backend 自己的身分設定檔，已存在不覆蓋；）v2.36.0（v2.36.0：`record-note` 新增 `-Result FAIL:<CODE>`，失敗寫成 `FAIL:<CODE>` 列、不給時仍是 NOTE，其他值一律 ARGUMENT_INVALID 不寫列，表不可用時進 backlog 結果不變；）v2.35.0（v2.35.0：新增唯讀 `stash-list`／`stash-show` 與受保護的 `stash-drop`；`stash-show` 逐檔比對 stash（含 `stash^3` 未追蹤檔）與 NAS 工作樹、上游 tip，新內容相同或刪除型已不存在就算已存在，輸出每檔 `present` 與整份 `all_present`；`stash-drop -Ref <完整 sha>` 重新比對，只有 `all_present` 為 true 才丟，其餘 BLOCKED 不動 stash；）v2.34.0（v2.34.0：新增 `sync-local-clone`（realign → 驗證發布 sha 在 origin/master → 建 backup branch → 才 reset 本機 clone，任一步失敗不動 clone 並寫「git 排隊」表）與 `record-note`（`-Summary`／`-Detail` 寫一列 NOTE，密碼類字串先遮掉），測試 `tests/sync-local-clone-record-note.tests.ps1`；v2.33.0：git 排隊分頁加 I..M 欄，見下方 v2.33.0 條；v2.32.0：新增 git 排隊試算表（`git-queue-sheet.ps1`，見下一條）與 `queue-hold`／`queue-release` 兩個動作，測試 `tests/git-queue-sheet.tests.ps1`、`tests/self/git-queue-sheet-v2320.ps1`；v2.31.0：新增 `bundle-branch`（把 NAS 分支存成可還原驗證過的 git bundle 到 `/home/jenkins/git-bundles/<repo>/`）與 `retire-branch`（不 force、tip 必須吻合，在上游與 NAS 一起刪分支）；測試 `tests/bundle-retire.tests.ps1`；v2.30.0：新增 `snapshot-backup`（把 NAS 工作樹未 commit 的內容以暫存 index 備份成 `backup/pre-sync-<ts>` 分支並推上游驗證，`-Align` 另存 tar 後把工作樹清乾淨）與 `archive-branch`（不會 merge 的分支在 NAS 與上游改名為 `archive/<b>`，驗證後才刪舊名，內容不丟）；git-fix 不再需要原生 ssh；測試 `tests/snapshot-archive.tests.ps1`；v2.29.0：新增唯讀 `branch-heads`（列出 NAS 工作樹與上游的 `refs/heads`）與 `push-branch`（不 force，把指定分支在 NAS 與上游補成同一個 SHA，分歧、缺漏、被 secret scanner 擋都失敗且不動兩邊）；測試 `tests/branch-sync.tests.ps1`；v2.28.0：新增 `reclaim-uploads`——`push-files` 留在 NAS 主樹的自己的殘留，僅在工作副本與呼叫端本機檔逐位元相同時才還原／移除，任何一條無法證明是自己的就整批 BLOCKED 不動；測試 `tests/self/reclaim-uploads-behavior.ps1`、`tests/reclaim-uploads.tests.ps1`；v2.27.0：新增 `realign-main-tree`——分歧的 NAS 主工作樹，逐 commit 逐檔證明本地獨有 commit 的內容上游已有同一份 blob 才對齊到上游 tip，否則停下並列出差異，測試 `tests/self/realign-main-tree-behavior.ps1`、`tests/realign-main-tree.tests.ps1`；v2.26.0：帶 `-BaseCommit` 時上傳守門只看上游、不再看 `.basehash` sidecar，缺 sidecar、sidecar 過時或殘留舊 sidecar 都不再被拒，新測試 `tests/sidecar-free-upload.tests.ps1`；前一版 v2.25.0 讓 `fetch-upstream-ref` 與 `merge-ff` 取得真正的上游 tip：NAS 主工作樹落後時報 `MAIN TREE LAGS UPSTREAM`，`merge-ff` 以 HEAD 實測核對；前一版 v2.24.1 為 SPEC gate 最終修正：所有重試路徑先查狀態再動作（revert-and-sync、rebase-continue、merge-ff、delete-branch 無事可做回 ALREADY_SYNCED，detached push 與 temp-worktree 建立重試先探測），push 後探測未確認上游 tip 的發布回 PARTIAL / PUBLISHED_UNVERIFIED 而非 COMPLETED，SKILL.md 的 `-Force` 與 COMPLETED 敘述更正，新增 permission hook 呼叫形式測試；v2.24.0 為文件與死碼清理：移除只作用於舊 claude-skills repo 的 taxonomy rule engine 與 auto-skill-sync 死碼、companion 腳本退役移入 `archive/`、SKILL.md 新增 action 選擇表，各 action 行為不變；publish 的 pull 步驟自 AC5 起不再使用 `--autostash`（下列 v2.17.0／v2.18.1 為當時的歷史描述）；v2.23.0 在 `sync-upload-ahead` 發布成功後，對 FileMap 的 `local` 若是本機 clone 內該已發布路徑的工作副本且 blob 與發布 commit 相同就還原（印 `RESTORED:`），blob 不同只印 `LEFT:` 不動，發布流程不再在 clone 留下已發布檔的未提交副本，測試 `tests/self/publish-restore-local-copy.ps1`；v2.22.1 修正 `fetch-upstream-ref` 在沒有 config.json、不帶身分參數時仍先讀身分設定而失敗：local-only 判斷移到讀 config 之前，其他 action 行為不變，測試 `tests/self/fetch-upstream-ref-no-identity-config.ps1`；v2.22.0 新增 Upload guard（見下一條）；v2.21.0 新增 Upstream baseline rule（見下一條）；v2.20.0 新增 `read -Ref`：`-Action read -Ref <ref>` 讀取該 ref 已 commit 的內容並登記同一基準的 baseline，詳見下一條；v2.19.0 新增 `merge-ff`：NAS 主工作樹乾淨時，用 `git merge --ff-only` 把 NAS 側分支（裸名稱）或剛 fetch 的上游（`origin/<目前分支>`）快轉進目前分支，不 push；髒樹、detached HEAD、分支不存在、非 HEAD 後代一律拒絕；`delete-branch` 遇到上游沒有的 NAS 專屬分支時略過第二跳、仍刪本地；測試 `tests/merge-ff.tests.ps1`（live NAS 拋棄式 repo）；v2.18.1 為 `rebase-continue` 推送補強：卡住期間上游前進導致 push 被拒時，照 publish 的 pull 步驟（`pull --rebase --autostash`）整合一次再推，整合又衝突就停在 rebase 中並列出未合併檔，改好後再跑一次；已無 rebase 但有未推 commit 時直接走推送段、不需 `-Paths`；測試 `tests/rebase-continue.tests.ps1` R5／R6；v2.18.0 新增 `rebase-continue`：NAS 主工作樹停在 rebase 衝突時，先用 `write` 把衝突檔改好，再用本動作收尾；`-Paths` 必須剛好等於未合併檔清單、檔內不得殘留衝突標記，才會 `git add`＋`rebase --continue`＋依分支名 push，取代「請使用者允許原生 ssh」；測試 `tests/rebase-continue.tests.ps1`（live NAS 拋棄式 repo）；v2.17.1 為純文件：SKILL.md 新增 Bash 工具呼叫慣例——一律以 `powershell -NoProfile -File "<入口>" -Action ...` 直接呼叫入口，不用變數前綴＋`-Command "& $backend"`、不加 `export MSYS_NO_PATHCONV` 前綴，才會命中既有 `-File` allow rule，不新增任何 allow rule；測試 `tests/self/synology-git-backend-call-convention-v2171.ps1`；v2.17.0 為 publish 的 pull 步驟改成 `git pull --rebase --autostash origin <目前分支>`：peer session 的 unstaged／staged 髒檔不再造成 `cannot pull with rebase: You have unstaged changes`，多值 `branch.<n>.merge` 不再出現 `Cannot rebase onto multiple branches`；push 同樣指定分支名（含 `-SkipRebase`／staged 殘留而跳過 rebase 時，只要分支存在於 origin）；detached HEAD 或分支不在 origin 時退回不帶分支名的 `--autostash` 並印 WARNING；autostash 無法乾淨還原時保留 stash 並印 WARNING、commit 仍會推送；peer 原本已 staged 的變更經 autostash 還原後變成 unstaged（內容與刪除都保留，只是 index 狀態需重新 add）；`-SkipRebase` 不跑 pull 的行為不變；測試 `tests/publish-pull-autostash.tests.ps1`（live NAS 拋棄式 repo）；v2.16.0 新增連線參數預設身分：`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` 省略時由 `identity-defaults.ps1` 的 `Resolve-IdentityDefaults` 從 backend 自己的 `%APPDATA%\synology-git-backend\config.json`（`remoteHost`/`port`/`sshUser`/`sshKey`；環境變數 `SGB_CONFIG_PATH` 可覆寫路徑）補齊，只讀這一份檔、不讀其他資產的 config；顯式參數永遠優先；`-RemoteRoot` 永遠不從 config 補、仍須明示；config 不存在或缺欄位時報錯並點名欄位與預期路徑；測試 `tests/identity-defaults.tests.ps1`（離線）與 `tests/identity-defaults-live.tests.ps1`（live，在 NAS 的 /tmp/sgb-* 拋棄式 repo 內執行、結束即移除，NAS 不可達時 SKIP）；v2.15.0（v2.15.0 新增 opt-in `sync-upload-ahead -TempWorktree`：NAS 主工作樹有無關髒改動時改走一次性 detached worktree 發布；僅在髒檔與上傳/刪除範圍重疊時拒絕；`-SkipRebase` 在此模式無效、NAS 本地分支會落後 origin 直到下次 pull（`read`/`verify-published`/`diff-paths`/`nas-rev-sync` 在此之前看到舊內容）、dirty probe 與建 worktree 之間有 TOCTOU 視窗、與 peer 共用 `.git` 的 ref/worktree 鎖仍可能衝突；稽核寫入 `publish-tempworktree-audit.log` 或 `-AuditLogPath`；wrapper 一律傳 `-Force`；預設行為不變；v2.14.1 為 publish 大量 `-Paths` 分塊；v2.14.0 為 `remove`/`remove-commit` 順手清掉變空的父目錄、`write`/`write-commit` 上傳後驗證遠端檔案大小；v2.12.0 新增 `nas-rev-sync`/`nas-commit-native`/`sync-upload-ahead` 三個動作時 bump；v2.13.0 為 publish 已 staged 刪除／rename 舊路徑修復；v2.13.1 為 Git Bash `-RemoteRoot` 路徑被 MSYS 改寫的自動還原；v2.13.2 為 Git Bash 本機路徑參數 `/c/...` 自動轉 `C:\...`）
skill/synology-git-backend/README.md: - MEMORY `[[reference-asset-storage-path-synology-git-backend-script]]` 是本機安裝路徑的權威來源；原本記載在此的兩筆舊 MEMORY slug 經 2026-10-02 全文搜尋確認已不存在、已從 SKILL.md 的 Related MEMORY slugs 表移除（細節見 SKILL.md 同表下方附註）；呼叫慣例請見本檔下方「呼叫慣例與已知陷阱」一節
skill/synology-git-backend/README.md: - Action 選擇與阻擋處理（SPEC 第 4 節；表格與完整規則在 SKILL.md「Action selection」）：單檔更新用 `write`、單檔上傳＋提交＋發布用 `write-commit`、單路徑刪除並發布用 `remove-commit`、多檔批次發布用 `push-files`、多檔上傳 NAS 成單一 commit 用 `sync-upload-ahead`、提交遠端既有的指定路徑用 `publish -Paths`、驗證第二跳用 `verify-published`、檢查 NAS 工作樹用 `nas-rev-sync`；範圍外 dirty files 預設停止，`-IgnoreNoise` 與 `-Force` 是不同的旗標、都不是一般故障排除手段，失敗時只照結果的 `safe_next_action` 做下一步，不改用 `-Force`、盲目重試、換 action 或加寬 allow rule；呼叫端只在結果 `published: true` 且 `verified: true`、並且 `verify-published`（NAS 工作樹用 `nas-rev-sync`）通過後才可回報任務完成；後端結果的 `status: COMPLETED` 是 action status（該 action 自己的步驟做完），不是呼叫端的 completion claim：`COMPLETED` 且 `published: false` 表示什麼都沒發布（dry-run rehearsal、`merge-ff`、`write` 等），push 後探測未確認上游 tip 則回 `PARTIAL` / `PUBLISHED_UNVERIFIED`；`-Force` 只跳過三個拒絕（`.basehash` 基準檢查、`move` 目的地已存在、`archive-plan` 同日碰撞），不豁免 upload-guard
skill/synology-git-backend/README.md: - Git Bash 呼叫本工具不需要 `export MSYS_NO_PATHCONV=1`／`MSYS2_ARG_CONV_EXCL='*'` 前綴（SKILL.md「呼叫慣例」）：`-RemoteRoot` 被 MSYS 改寫時由 `Resolve-RemoteRoot` 自動還原（v2.13.1+），本機路徑參數 `-LocalFile`/`-MessageFile`/`-SshKey`/`-FileMapFile`/`-AuditLogPath` 若收到 `/c/...` 由 `Resolve-LocalPath` 自動轉成 `C:\...`（v2.13.2+）；只有 `/tmp` 開頭的 `-RemoteRoot` 要寫成 `//tmp/...`
skill/synology-git-backend/README.md: - Header 版本、`describe` 輸出的 `version`、SKILL.md frontmatter `version` 三處必須一致；三者目前已一併收斂到 v2.39.0（v2.39.0：呼叫端錯誤的訊息帶範例與下一步、不新增封堵；`-LocalFile` 路徑含 `${...}` 或 `$(...)` 時，訊息加 unexpanded shell variable 提示與 `Example:`，`sync-local-clone` 缺 `-LocalRepo`／`-Commit` 與 `bundle-branch` 的 `-BranchName` 缺 `@sha` 也附 `Example:`，失敗碼與 exit code 不變；測試 `tests\guided-messages.tests.ps1`；）v2.38.0（v2.38.0：新增 `delete-bundle`，刪除 NAS `git-bundles` 下單一 .bundle 檔，需 `-ConfirmDelete`；）v2.37.0（v2.37.0：新增 `init-identity-config`，本機建立 backend 自己的身分設定檔，已存在不覆蓋；）v2.36.0（v2.36.0：`record-note` 新增 `-Result FAIL:<CODE>`，失敗寫成 `FAIL:<CODE>` 列、不給時仍是 NOTE，其他值一律 ARGUMENT_INVALID 不寫列，表不可用時進 backlog 結果不變；）v2.35.0（v2.35.0：新增唯讀 `stash-list`／`stash-show` 與受保護的 `stash-drop`；`stash-show` 逐檔比對 stash（含 `stash^3` 未追蹤檔）與 NAS 工作樹、上游 tip，新內容相同或刪除型已不存在就算已存在，輸出每檔 `present` 與整份 `all_present`；`stash-drop -Ref <完整 sha>` 重新比對，只有 `all_present` 為 true 才丟，其餘 BLOCKED 不動 stash；）v2.34.0（v2.34.0：新增 `sync-local-clone`（realign → 驗證發布 sha 在 origin/master → 建 backup branch → 才 reset 本機 clone，任一步失敗不動 clone 並寫「git 排隊」表）與 `record-note`（`-Summary`／`-Detail` 寫一列 NOTE，密碼類字串先遮掉），測試 `tests/sync-local-clone-record-note.tests.ps1`；v2.33.0：git 排隊分頁加 I..M 欄，見下方 v2.33.0 條；v2.32.0：新增 git 排隊試算表（`git-queue-sheet.ps1`，見下一條）與 `queue-hold`／`queue-release` 兩個動作，測試 `tests/git-queue-sheet.tests.ps1`、`tests/self/git-queue-sheet-v2320.ps1`；v2.31.0：新增 `bundle-branch`（把 NAS 分支存成可還原驗證過的 git bundle 到 `/home/jenkins/git-bundles/<repo>/`）與 `retire-branch`（不 force、tip 必須吻合，在上游與 NAS 一起刪分支）；測試 `tests/bundle-retire.tests.ps1`；v2.30.0：新增 `snapshot-backup`（把 NAS 工作樹未 commit 的內容以暫存 index 備份成 `backup/pre-sync-<ts>` 分支並推上游驗證，`-Align` 另存 tar 後把工作樹清乾淨）與 `archive-branch`（不會 merge 的分支在 NAS 與上游改名為 `archive/<b>`，驗證後才刪舊名，內容不丟）；git-fix 不再需要原生 ssh；測試 `tests/snapshot-archive.tests.ps1`；v2.29.0：新增唯讀 `branch-heads`（列出 NAS 工作樹與上游的 `refs/heads`）與 `push-branch`（不 force，把指定分支在 NAS 與上游補成同一個 SHA，分歧、缺漏、被 secret scanner 擋都失敗且不動兩邊）；測試 `tests/branch-sync.tests.ps1`；v2.28.0：新增 `reclaim-uploads`——`push-files` 留在 NAS 主樹的自己的殘留，僅在工作副本與呼叫端本機檔逐位元相同時才還原／移除，任何一條無法證明是自己的就整批 BLOCKED 不動；測試 `tests/self/reclaim-uploads-behavior.ps1`、`tests/reclaim-uploads.tests.ps1`；v2.27.0：新增 `realign-main-tree`——分歧的 NAS 主工作樹，逐 commit 逐檔證明本地獨有 commit 的內容上游已有同一份 blob 才對齊到上游 tip，否則停下並列出差異，測試 `tests/self/realign-main-tree-behavior.ps1`、`tests/realign-main-tree.tests.ps1`；v2.26.0：帶 `-BaseCommit` 時上傳守門只看上游、不再看 `.basehash` sidecar，缺 sidecar、sidecar 過時或殘留舊 sidecar 都不再被拒，新測試 `tests/sidecar-free-upload.tests.ps1`；前一版 v2.25.0 讓 `fetch-upstream-ref` 與 `merge-ff` 取得真正的上游 tip：NAS 主工作樹落後時報 `MAIN TREE LAGS UPSTREAM`，`merge-ff` 以 HEAD 實測核對；前一版 v2.24.1 為 SPEC gate 最終修正：所有重試路徑先查狀態再動作（revert-and-sync、rebase-continue、merge-ff、delete-branch 無事可做回 ALREADY_SYNCED，detached push 與 temp-worktree 建立重試先探測），push 後探測未確認上游 tip 的發布回 PARTIAL / PUBLISHED_UNVERIFIED 而非 COMPLETED，SKILL.md 的 `-Force` 與 COMPLETED 敘述更正，新增 permission hook 呼叫形式測試；v2.24.0 為文件與死碼清理：移除只作用於舊 claude-skills repo 的 taxonomy rule engine 與 auto-skill-sync 死碼、companion 腳本退役移入 `archive/`、SKILL.md 新增 action 選擇表，各 action 行為不變；publish 的 pull 步驟自 AC5 起不再使用 `--autostash`（下列 v2.17.0／v2.18.1 為當時的歷史描述）；v2.23.0 在 `sync-upload-ahead` 發布成功後，對 FileMap 的 `local` 若是本機 clone 內該已發布路徑的工作副本且 blob 與發布 commit 相同就還原（印 `RESTORED:`），blob 不同只印 `LEFT:` 不動，發布流程不再在 clone 留下已發布檔的未提交副本，測試 `tests/self/publish-restore-local-copy.ps1`；v2.22.1 修正 `fetch-upstream-ref` 在沒有 config.json、不帶身分參數時仍先讀身分設定而失敗：local-only 判斷移到讀 config 之前，其他 action 行為不變，測試 `tests/self/fetch-upstream-ref-no-identity-config.ps1`；v2.22.0 新增 Upload guard（見下一條）；v2.21.0 新增 Upstream baseline rule（見下一條）；v2.20.0 新增 `read -Ref`：`-Action read -Ref <ref>` 讀取該 ref 已 commit 的內容並登記同一基準的 baseline，詳見下一條；v2.19.0 新增 `merge-ff`：NAS 主工作樹乾淨時，用 `git merge --ff-only` 把 NAS 側分支（裸名稱）或剛 fetch 的上游（`origin/<目前分支>`）快轉進目前分支，不 push；髒樹、detached HEAD、分支不存在、非 HEAD 後代一律拒絕；`delete-branch` 遇到上游沒有的 NAS 專屬分支時略過第二跳、仍刪本地；測試 `tests/merge-ff.tests.ps1`（live NAS 拋棄式 repo）；v2.18.1 為 `rebase-continue` 推送補強：卡住期間上游前進導致 push 被拒時，照 publish 的 pull 步驟（`pull --rebase --autostash`）整合一次再推，整合又衝突就停在 rebase 中並列出未合併檔，改好後再跑一次；已無 rebase 但有未推 commit 時直接走推送段、不需 `-Paths`；測試 `tests/rebase-continue.tests.ps1` R5／R6；v2.18.0 新增 `rebase-continue`：NAS 主工作樹停在 rebase 衝突時，先用 `write` 把衝突檔改好，再用本動作收尾；`-Paths` 必須剛好等於未合併檔清單、檔內不得殘留衝突標記，才會 `git add`＋`rebase --continue`＋依分支名 push，取代「請使用者允許原生 ssh」；測試 `tests/rebase-continue.tests.ps1`（live NAS 拋棄式 repo）；v2.17.1 為純文件：SKILL.md 新增 Bash 工具呼叫慣例——一律以 `powershell -NoProfile -File "<入口>" -Action ...` 直接呼叫入口，不用變數前綴＋`-Command "& $backend"`、不加 `export MSYS_NO_PATHCONV` 前綴，才會命中既有 `-File` allow rule，不新增任何 allow rule；測試 `tests/self/synology-git-backend-call-convention-v2171.ps1`；v2.17.0 為 publish 的 pull 步驟改成 `git pull --rebase --autostash origin <目前分支>`：peer session 的 unstaged／staged 髒檔不再造成 `cannot pull with rebase: You have unstaged changes`，多值 `branch.<n>.merge` 不再出現 `Cannot rebase onto multiple branches`；push 同樣指定分支名（含 `-SkipRebase`／staged 殘留而跳過 rebase 時，只要分支存在於 origin）；detached HEAD 或分支不在 origin 時退回不帶分支名的 `--autostash` 並印 WARNING；autostash 無法乾淨還原時保留 stash 並印 WARNING、commit 仍會推送；peer 原本已 staged 的變更經 autostash 還原後變成 unstaged（內容與刪除都保留，只是 index 狀態需重新 add）；`-SkipRebase` 不跑 pull 的行為不變；測試 `tests/publish-pull-autostash.tests.ps1`（live NAS 拋棄式 repo）；v2.16.0 新增連線參數預設身分：`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` 省略時由 `identity-defaults.ps1` 的 `Resolve-IdentityDefaults` 從 backend 自己的 `%APPDATA%\synology-git-backend\config.json`（`remoteHost`/`port`/`sshUser`/`sshKey`；環境變數 `SGB_CONFIG_PATH` 可覆寫路徑）補齊，只讀這一份檔、不讀其他資產的 config；顯式參數永遠優先；`-RemoteRoot` 永遠不從 config 補、仍須明示；config 不存在或缺欄位時報錯並點名欄位與預期路徑；測試 `tests/identity-defaults.tests.ps1`（離線）與 `tests/identity-defaults-live.tests.ps1`（live，在 NAS 的 /tmp/sgb-* 拋棄式 repo 內執行、結束即移除，NAS 不可達時 SKIP）；v2.15.0（v2.15.0 新增 opt-in `sync-upload-ahead -TempWorktree`：NAS 主工作樹有無關髒改動時改走一次性 detached worktree 發布；僅在髒檔與上傳/刪除範圍重疊時拒絕；`-SkipRebase` 在此模式無效、NAS 本地分支會落後 origin 直到下次 pull（`read`/`verify-published`/`diff-paths`/`nas-rev-sync` 在此之前看到舊內容）、dirty probe 與建 worktree 之間有 TOCTOU 視窗、與 peer 共用 `.git` 的 ref/worktree 鎖仍可能衝突；稽核寫入 `publish-tempworktree-audit.log` 或 `-AuditLogPath`；wrapper 一律傳 `-Force`；預設行為不變；v2.14.1 為 publish 大量 `-Paths` 分塊；v2.14.0 為 `remove`/`remove-commit` 順手清掉變空的父目錄、`write`/`write-commit` 上傳後驗證遠端檔案大小；v2.12.0 新增 `nas-rev-sync`/`nas-commit-native`/`sync-upload-ahead` 三個動作時 bump；v2.13.0 為 publish 已 staged 刪除／rename 舊路徑修復；v2.13.1 為 Git Bash `-RemoteRoot` 路徑被 MSYS 改寫的自動還原；v2.13.2 為 Git Bash 本機路徑參數 `/c/...` 自動轉 `C:\...`）
skill/synology-git-backend/README.md: - 這是 script 資產（class: script），主體是 `synology-git-backend.ps1`，透過 SSH 對 Jenkins host 上的 git working tree 做遠端 git 操作，服務 `asset-storage-path` SKILL 的 synology-git backend 契約
skill/synology-git-backend/README.md: - `synology-git-backend.ps1` 提供 43 個契約動作（status / read / write / list / remove / move / publish / describe / rev-parse / diff-paths / find / grep / log / archive-plan / revert-and-sync / push-files / verify-published / delete-branch / write-commit / remove-commit / nas-rev-sync / nas-commit-native / sync-upload-ahead / rebase-continue / merge-ff / fetch-upstream-ref / realign-main-tree / reclaim-uploads / branch-heads / push-branch / snapshot-backup / archive-branch / bundle-branch / retire-branch / queue-hold / queue-release / sync-local-clone / record-note / stash-list / stash-show / stash-drop / delete-bundle），寫入類動作全部帶 baseline-guard（`remove`/`remove-commit`/`nas-commit-native` 除外——刪除操作、以及直接 commit 既有 dirty 內容的操作，沒有單一「新內容」blob 可比對雜湊，語意由 SKILL.md 定義）
skill/synology-git-backend/README.md: - Header 版本、`describe` 輸出的 `version`、SKILL.md frontmatter `version` 三處必須一致；三者目前已一併收斂到 v2.39.0（v2.39.0：呼叫端錯誤的訊息帶範例與下一步、不新增封堵；`-LocalFile` 路徑含 `${...}` 或 `$(...)` 時，訊息加 unexpanded shell variable 提示與 `Example:`，`sync-local-clone` 缺 `-LocalRepo`／`-Commit` 與 `bundle-branch` 的 `-BranchName` 缺 `@sha` 也附 `Example:`，失敗碼與 exit code 不變；測試 `tests\guided-messages.tests.ps1`；）v2.38.0（v2.38.0：新增 `delete-bundle`，刪除 NAS `git-bundles` 下單一 .bundle 檔，需 `-ConfirmDelete`；）v2.37.0（v2.37.0：新增 `init-identity-config`，本機建立 backend 自己的身分設定檔，已存在不覆蓋；）v2.36.0（v2.36.0：`record-note` 新增 `-Result FAIL:<CODE>`，失敗寫成 `FAIL:<CODE>` 列、不給時仍是 NOTE，其他值一律 ARGUMENT_INVALID 不寫列，表不可用時進 backlog 結果不變；）v2.35.0（v2.35.0：新增唯讀 `stash-list`／`stash-show` 與受保護的 `stash-drop`；`stash-show` 逐檔比對 stash（含 `stash^3` 未追蹤檔）與 NAS 工作樹、上游 tip，新內容相同或刪除型已不存在就算已存在，輸出每檔 `present` 與整份 `all_present`；`stash-drop -Ref <完整 sha>` 重新比對，只有 `all_present` 為 true 才丟，其餘 BLOCKED 不動 stash；）v2.34.0（v2.34.0：新增 `sync-local-clone`（realign → 驗證發布 sha 在 origin/master → 建 backup branch → 才 reset 本機 clone，任一步失敗不動 clone 並寫「git 排隊」表）與 `record-note`（`-Summary`／`-Detail` 寫一列 NOTE，密碼類字串先遮掉），測試 `tests/sync-local-clone-record-note.tests.ps1`；v2.33.0：git 排隊分頁加 I..M 欄，見下方 v2.33.0 條；v2.32.0：新增 git 排隊試算表（`git-queue-sheet.ps1`，見下一條）與 `queue-hold`／`queue-release` 兩個動作，測試 `tests/git-queue-sheet.tests.ps1`、`tests/self/git-queue-sheet-v2320.ps1`；v2.31.0：新增 `bundle-branch`（把 NAS 分支存成可還原驗證過的 git bundle 到 `/home/jenkins/git-bundles/<repo>/`）與 `retire-branch`（不 force、tip 必須吻合，在上游與 NAS 一起刪分支）；測試 `tests/bundle-retire.tests.ps1`；v2.30.0：新增 `snapshot-backup`（把 NAS 工作樹未 commit 的內容以暫存 index 備份成 `backup/pre-sync-<ts>` 分支並推上游驗證，`-Align` 另存 tar 後把工作樹清乾淨）與 `archive-branch`（不會 merge 的分支在 NAS 與上游改名為 `archive/<b>`，驗證後才刪舊名，內容不丟）；git-fix 不再需要原生 ssh；測試 `tests/snapshot-archive.tests.ps1`；v2.29.0：新增唯讀 `branch-heads`（列出 NAS 工作樹與上游的 `refs/heads`）與 `push-branch`（不 force，把指定分支在 NAS 與上游補成同一個 SHA，分歧、缺漏、被 secret scanner 擋都失敗且不動兩邊）；測試 `tests/branch-sync.tests.ps1`；v2.28.0：新增 `reclaim-uploads`——`push-files` 留在 NAS 主樹的自己的殘留，僅在工作副本與呼叫端本機檔逐位元相同時才還原／移除，任何一條無法證明是自己的就整批 BLOCKED 不動；測試 `tests/self/reclaim-uploads-behavior.ps1`、`tests/reclaim-uploads.tests.ps1`；v2.27.0：新增 `realign-main-tree`——分歧的 NAS 主工作樹，逐 commit 逐檔證明本地獨有 commit 的內容上游已有同一份 blob 才對齊到上游 tip，否則停下並列出差異，測試 `tests/self/realign-main-tree-behavior.ps1`、`tests/realign-main-tree.tests.ps1`；v2.26.0：帶 `-BaseCommit` 時上傳守門只看上游、不再看 `.basehash` sidecar，缺 sidecar、sidecar 過時或殘留舊 sidecar 都不再被拒，新測試 `tests/sidecar-free-upload.tests.ps1`；前一版 v2.25.0 讓 `fetch-upstream-ref` 與 `merge-ff` 取得真正的上游 tip：NAS 主工作樹落後時報 `MAIN TREE LAGS UPSTREAM`，`merge-ff` 以 HEAD 實測核對；前一版 v2.24.1 為 SPEC gate 最終修正：所有重試路徑先查狀態再動作（revert-and-sync、rebase-continue、merge-ff、delete-branch 無事可做回 ALREADY_SYNCED，detached push 與 temp-worktree 建立重試先探測），push 後探測未確認上游 tip 的發布回 PARTIAL / PUBLISHED_UNVERIFIED 而非 COMPLETED，SKILL.md 的 `-Force` 與 COMPLETED 敘述更正，新增 permission hook 呼叫形式測試；v2.24.0 為文件與死碼清理：移除只作用於舊 claude-skills repo 的 taxonomy rule engine 與 auto-skill-sync 死碼、companion 腳本退役移入 `archive/`、SKILL.md 新增 action 選擇表，各 action 行為不變；publish 的 pull 步驟自 AC5 起不再使用 `--autostash`（下列 v2.17.0／v2.18.1 為當時的歷史描述）；v2.23.0 在 `sync-upload-ahead` 發布成功後，對 FileMap 的 `local` 若是本機 clone 內該已發布路徑的工作副本且 blob 與發布 commit 相同就還原（印 `RESTORED:`），blob 不同只印 `LEFT:` 不動，發布流程不再在 clone 留下已發布檔的未提交副本，測試 `tests/self/publish-restore-local-copy.ps1`；v2.22.1 修正 `fetch-upstream-ref` 在沒有 config.json、不帶身分參數時仍先讀身分設定而失敗：local-only 判斷移到讀 config 之前，其他 action 行為不變，測試 `tests/self/fetch-upstream-ref-no-identity-config.ps1`；v2.22.0 新增 Upload guard（見下一條）；v2.21.0 新增 Upstream baseline rule（見下一條）；v2.20.0 新增 `read -Ref`：`-Action read -Ref <ref>` 讀取該 ref 已 commit 的內容並登記同一基準的 baseline，詳見下一條；v2.19.0 新增 `merge-ff`：NAS 主工作樹乾淨時，用 `git merge --ff-only` 把 NAS 側分支（裸名稱）或剛 fetch 的上游（`origin/<目前分支>`）快轉進目前分支，不 push；髒樹、detached HEAD、分支不存在、非 HEAD 後代一律拒絕；`delete-branch` 遇到上游沒有的 NAS 專屬分支時略過第二跳、仍刪本地；測試 `tests/merge-ff.tests.ps1`（live NAS 拋棄式 repo）；v2.18.1 為 `rebase-continue` 推送補強：卡住期間上游前進導致 push 被拒時，照 publish 的 pull 步驟（`pull --rebase --autostash`）整合一次再推，整合又衝突就停在 rebase 中並列出未合併檔，改好後再跑一次；已無 rebase 但有未推 commit 時直接走推送段、不需 `-Paths`；測試 `tests/rebase-continue.tests.ps1` R5／R6；v2.18.0 新增 `rebase-continue`：NAS 主工作樹停在 rebase 衝突時，先用 `write` 把衝突檔改好，再用本動作收尾；`-Paths` 必須剛好等於未合併檔清單、檔內不得殘留衝突標記，才會 `git add`＋`rebase --continue`＋依分支名 push，取代「請使用者允許原生 ssh」；測試 `tests/rebase-continue.tests.ps1`（live NAS 拋棄式 repo）；v2.17.1 為純文件：SKILL.md 新增 Bash 工具呼叫慣例——一律以 `powershell -NoProfile -File "<入口>" -Action ...` 直接呼叫入口，不用變數前綴＋`-Command "& $backend"`、不加 `export MSYS_NO_PATHCONV` 前綴，才會命中既有 `-File` allow rule，不新增任何 allow rule；測試 `tests/self/synology-git-backend-call-convention-v2171.ps1`；v2.17.0 為 publish 的 pull 步驟改成 `git pull --rebase --autostash origin <目前分支>`：peer session 的 unstaged／staged 髒檔不再造成 `cannot pull with rebase: You have unstaged changes`，多值 `branch.<n>.merge` 不再出現 `Cannot rebase onto multiple branches`；push 同樣指定分支名（含 `-SkipRebase`／staged 殘留而跳過 rebase 時，只要分支存在於 origin）；detached HEAD 或分支不在 origin 時退回不帶分支名的 `--autostash` 並印 WARNING；autostash 無法乾淨還原時保留 stash 並印 WARNING、commit 仍會推送；peer 原本已 staged 的變更經 autostash 還原後變成 unstaged（內容與刪除都保留，只是 index 狀態需重新 add）；`-SkipRebase` 不跑 pull 的行為不變；測試 `tests/publish-pull-autostash.tests.ps1`（live NAS 拋棄式 repo）；v2.16.0 新增連線參數預設身分：`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` 省略時由 `identity-defaults.ps1` 的 `Resolve-IdentityDefaults` 從 backend 自己的 `%APPDATA%\synology-git-backend\config.json`（`remoteHost`/`port`/`sshUser`/`sshKey`；環境變數 `SGB_CONFIG_PATH` 可覆寫路徑）補齊，只讀這一份檔、不讀其他資產的 config；顯式參數永遠優先；`-RemoteRoot` 永遠不從 config 補、仍須明示；config 不存在或缺欄位時報錯並點名欄位與預期路徑；測試 `tests/identity-defaults.tests.ps1`（離線）與 `tests/identity-defaults-live.tests.ps1`（live，在 NAS 的 /tmp/sgb-* 拋棄式 repo 內執行、結束即移除，NAS 不可達時 SKIP）；v2.15.0（v2.15.0 新增 opt-in `sync-upload-ahead -TempWorktree`：NAS 主工作樹有無關髒改動時改走一次性 detached worktree 發布；僅在髒檔與上傳/刪除範圍重疊時拒絕；`-SkipRebase` 在此模式無效、NAS 本地分支會落後 origin 直到下次 pull（`read`/`verify-published`/`diff-paths`/`nas-rev-sync` 在此之前看到舊內容）、dirty probe 與建 worktree 之間有 TOCTOU 視窗、與 peer 共用 `.git` 的 ref/worktree 鎖仍可能衝突；稽核寫入 `publish-tempworktree-audit.log` 或 `-AuditLogPath`；wrapper 一律傳 `-Force`；預設行為不變；v2.14.1 為 publish 大量 `-Paths` 分塊；v2.14.0 為 `remove`/`remove-commit` 順手清掉變空的父目錄、`write`/`write-commit` 上傳後驗證遠端檔案大小；v2.12.0 新增 `nas-rev-sync`/`nas-commit-native`/`sync-upload-ahead` 三個動作時 bump；v2.13.0 為 publish 已 staged 刪除／rename 舊路徑修復；v2.13.1 為 Git Bash `-RemoteRoot` 路徑被 MSYS 改寫的自動還原；v2.13.2 為 Git Bash 本機路徑參數 `/c/...` 自動轉 `C:\...`）
skill/synology-git-backend/README.md: - v2.32.0 新增 git 排隊：多台電腦同時發布同一個 repo 時，以 Synology Office 試算表的「git 排隊」分頁當排隊本體，每個會動到 NAS 鎖的動作在取 NAS 鎖之前先在分頁登記一列（號碼牌｜機器｜repo｜動作｜狀態｜進場時間｜心跳｜結果，時間為 UTC），同一 repo 依進場順序先到先做、不同 repo 互不阻擋；排在前面的列超過 600 秒沒有心跳就標成逾時接手（`STALE_TAKEOVER`）。動作結束時把自己那列改成完成，並在「結果」欄記錄結果：正常結束 `OK <sha7>`、失敗 `FAIL:<code>`、排隊或鎖逾時 `LOCK_TIMEOUT:<持有者>`，以及被誰插隊（`CUT_IN`）、上傳期間上游被別人推進（`PUSHED_UNDER`）、自己那列被刪（`ROW_LOST`）、被改（`ROW_CHANGED`）、被別人標逾時（`STOLEN`）等狀況，方便日後除錯。試算表讀寫失敗時只印一行 `WARN ... SHEET_DOWN`、照樣只靠 NAS 鎖發布，結果先存本機 backlog，下次試算表可用時補寫成完成列。需要跨多次呼叫保留排隊位置時用 `queue-hold` 取得號碼牌（印 `QUEUE_TOKEN <token>`，帶 `-QueueToken` 再呼叫即刷新心跳），之後的動作帶 `-QueueToken` 沿用同一列，最後 `queue-release -QueueToken <token>` 結束；`SGB_QUEUE=off` 關閉排隊（排隊動作回 `QUEUE_OFF`）。測試 `tests/git-queue-sheet.tests.ps1`（離線，假試算表檔）與 `tests/self/git-queue-sheet-v2320.ps1`
skill/synology-git-backend/README.md: - v2.33.0 git 排隊分頁加 I..M 欄（`git-queue-fail-detail`）：欄位擴成 A..M，H「結果」仍是短碼，新增 I「摘要」（失敗時 sgb 結果訊息的第一行，password／token／secret 之類字串以 `***` 取代，單行最多 200 字，OK 列留空；`SHEET_DOWN` 列沒有其他訊息時放 SHEET_DOWN 原因）、J「細節」（`branch= base=（-BaseCommit 前 7 碼） commit=（前 7 碼） after=（最後一個 side effect，最多 80 字）`，有值才寫）、K「持有時間」（列被標成持有的 UTC 時間）、L「工作識別」（環境變數 `SGB_QUEUE_NOTE`，最多 80 字，沒設就留空）、M「版本」（sgb 版本）。舊 8 欄的 sheet 照常讀（缺的格子視為空白），表頭會就地升級成 13 格；逾時接手保留對方列的 I..M；backlog 每行帶 i/j/k/l/v，補寫時原樣寫回。`describe` 的 capabilities 多一項 `git-queue-fail-detail`。測試 `tests/git-queue-sheet.tests.ps1`（C0..C8）與 `tests/self/git-queue-fail-detail-v2330.ps1`
skill/synology-git-backend/README.md: - Header 版本、`describe` 輸出的 `version`、SKILL.md frontmatter `version` 三處必須一致；三者目前已一併收斂到 v2.39.0（v2.39.0：呼叫端錯誤的訊息帶範例與下一步、不新增封堵；`-LocalFile` 路徑含 `${...}` 或 `$(...)` 時，訊息加 unexpanded shell variable 提示與 `Example:`，`sync-local-clone` 缺 `-LocalRepo`／`-Commit` 與 `bundle-branch` 的 `-BranchName` 缺 `@sha` 也附 `Example:`，失敗碼與 exit code 不變；測試 `tests\guided-messages.tests.ps1`；）v2.38.0（v2.38.0：新增 `delete-bundle`，刪除 NAS `git-bundles` 下單一 .bundle 檔，需 `-ConfirmDelete`；）v2.37.0（v2.37.0：新增 `init-identity-config`，本機建立 backend 自己的身分設定檔，已存在不覆蓋；）v2.36.0（v2.36.0：`record-note` 新增 `-Result FAIL:<CODE>`，失敗寫成 `FAIL:<CODE>` 列、不給時仍是 NOTE，其他值一律 ARGUMENT_INVALID 不寫列，表不可用時進 backlog 結果不變；）v2.35.0（v2.35.0：新增唯讀 `stash-list`／`stash-show` 與受保護的 `stash-drop`；`stash-show` 逐檔比對 stash（含 `stash^3` 未追蹤檔）與 NAS 工作樹、上游 tip，新內容相同或刪除型已不存在就算已存在，輸出每檔 `present` 與整份 `all_present`；`stash-drop -Ref <完整 sha>` 重新比對，只有 `all_present` 為 true 才丟，其餘 BLOCKED 不動 stash；）v2.34.0（v2.34.0：新增 `sync-local-clone`（realign → 驗證發布 sha 在 origin/master → 建 backup branch → 才 reset 本機 clone，任一步失敗不動 clone 並寫「git 排隊」表）與 `record-note`（`-Summary`／`-Detail` 寫一列 NOTE，密碼類字串先遮掉），測試 `tests/sync-local-clone-record-note.tests.ps1`；v2.33.0：git 排隊分頁加 I..M 欄，見下方 v2.33.0 條；v2.32.0：新增 git 排隊試算表（`git-queue-sheet.ps1`，見下一條）與 `queue-hold`／`queue-release` 兩個動作，測試 `tests/git-queue-sheet.tests.ps1`、`tests/self/git-queue-sheet-v2320.ps1`；v2.31.0：新增 `bundle-branch`（把 NAS 分支存成可還原驗證過的 git bundle 到 `/home/jenkins/git-bundles/<repo>/`）與 `retire-branch`（不 force、tip 必須吻合，在上游與 NAS 一起刪分支）；測試 `tests/bundle-retire.tests.ps1`；v2.30.0：新增 `snapshot-backup`（把 NAS 工作樹未 commit 的內容以暫存 index 備份成 `backup/pre-sync-<ts>` 分支並推上游驗證，`-Align` 另存 tar 後把工作樹清乾淨）與 `archive-branch`（不會 merge 的分支在 NAS 與上游改名為 `archive/<b>`，驗證後才刪舊名，內容不丟）；git-fix 不再需要原生 ssh；測試 `tests/snapshot-archive.tests.ps1`；v2.29.0：新增唯讀 `branch-heads`（列出 NAS 工作樹與上游的 `refs/heads`）與 `push-branch`（不 force，把指定分支在 NAS 與上游補成同一個 SHA，分歧、缺漏、被 secret scanner 擋都失敗且不動兩邊）；測試 `tests/branch-sync.tests.ps1`；v2.28.0：新增 `reclaim-uploads`——`push-files` 留在 NAS 主樹的自己的殘留，僅在工作副本與呼叫端本機檔逐位元相同時才還原／移除，任何一條無法證明是自己的就整批 BLOCKED 不動；測試 `tests/self/reclaim-uploads-behavior.ps1`、`tests/reclaim-uploads.tests.ps1`；v2.27.0：新增 `realign-main-tree`——分歧的 NAS 主工作樹，逐 commit 逐檔證明本地獨有 commit 的內容上游已有同一份 blob 才對齊到上游 tip，否則停下並列出差異，測試 `tests/self/realign-main-tree-behavior.ps1`、`tests/realign-main-tree.tests.ps1`；v2.26.0：帶 `-BaseCommit` 時上傳守門只看上游、不再看 `.basehash` sidecar，缺 sidecar、sidecar 過時或殘留舊 sidecar 都不再被拒，新測試 `tests/sidecar-free-upload.tests.ps1`；前一版 v2.25.0 讓 `fetch-upstream-ref` 與 `merge-ff` 取得真正的上游 tip：NAS 主工作樹落後時報 `MAIN TREE LAGS UPSTREAM`，`merge-ff` 以 HEAD 實測核對；前一版 v2.24.1 為 SPEC gate 最終修正：所有重試路徑先查狀態再動作（revert-and-sync、rebase-continue、merge-ff、delete-branch 無事可做回 ALREADY_SYNCED，detached push 與 temp-worktree 建立重試先探測），push 後探測未確認上游 tip 的發布回 PARTIAL / PUBLISHED_UNVERIFIED 而非 COMPLETED，SKILL.md 的 `-Force` 與 COMPLETED 敘述更正，新增 permission hook 呼叫形式測試；v2.24.0 為文件與死碼清理：移除只作用於舊 claude-skills repo 的 taxonomy rule engine 與 auto-skill-sync 死碼、companion 腳本退役移入 `archive/`、SKILL.md 新增 action 選擇表，各 action 行為不變；publish 的 pull 步驟自 AC5 起不再使用 `--autostash`（下列 v2.17.0／v2.18.1 為當時的歷史描述）；v2.23.0 在 `sync-upload-ahead` 發布成功後，對 FileMap 的 `local` 若是本機 clone 內該已發布路徑的工作副本且 blob 與發布 commit 相同就還原（印 `RESTORED:`），blob 不同只印 `LEFT:` 不動，發布流程不再在 clone 留下已發布檔的未提交副本，測試 `tests/self/publish-restore-local-copy.ps1`；v2.22.1 修正 `fetch-upstream-ref` 在沒有 config.json、不帶身分參數時仍先讀身分設定而失敗：local-only 判斷移到讀 config 之前，其他 action 行為不變，測試 `tests/self/fetch-upstream-ref-no-identity-config.ps1`；v2.22.0 新增 Upload guard（見下一條）；v2.21.0 新增 Upstream baseline rule（見下一條）；v2.20.0 新增 `read -Ref`：`-Action read -Ref <ref>` 讀取該 ref 已 commit 的內容並登記同一基準的 baseline，詳見下一條；v2.19.0 新增 `merge-ff`：NAS 主工作樹乾淨時，用 `git merge --ff-only` 把 NAS 側分支（裸名稱）或剛 fetch 的上游（`origin/<目前分支>`）快轉進目前分支，不 push；髒樹、detached HEAD、分支不存在、非 HEAD 後代一律拒絕；`delete-branch` 遇到上游沒有的 NAS 專屬分支時略過第二跳、仍刪本地；測試 `tests/merge-ff.tests.ps1`（live NAS 拋棄式 repo）；v2.18.1 為 `rebase-continue` 推送補強：卡住期間上游前進導致 push 被拒時，照 publish 的 pull 步驟（`pull --rebase --autostash`）整合一次再推，整合又衝突就停在 rebase 中並列出未合併檔，改好後再跑一次；已無 rebase 但有未推 commit 時直接走推送段、不需 `-Paths`；測試 `tests/rebase-continue.tests.ps1` R5／R6；v2.18.0 新增 `rebase-continue`：NAS 主工作樹停在 rebase 衝突時，先用 `write` 把衝突檔改好，再用本動作收尾；`-Paths` 必須剛好等於未合併檔清單、檔內不得殘留衝突標記，才會 `git add`＋`rebase --continue`＋依分支名 push，取代「請使用者允許原生 ssh」；測試 `tests/rebase-continue.tests.ps1`（live NAS 拋棄式 repo）；v2.17.1 為純文件：SKILL.md 新增 Bash 工具呼叫慣例——一律以 `powershell -NoProfile -File "<入口>" -Action ...` 直接呼叫入口，不用變數前綴＋`-Command "& $backend"`、不加 `export MSYS_NO_PATHCONV` 前綴，才會命中既有 `-File` allow rule，不新增任何 allow rule；測試 `tests/self/synology-git-backend-call-convention-v2171.ps1`；v2.17.0 為 publish 的 pull 步驟改成 `git pull --rebase --autostash origin <目前分支>`：peer session 的 unstaged／staged 髒檔不再造成 `cannot pull with rebase: You have unstaged changes`，多值 `branch.<n>.merge` 不再出現 `Cannot rebase onto multiple branches`；push 同樣指定分支名（含 `-SkipRebase`／staged 殘留而跳過 rebase 時，只要分支存在於 origin）；detached HEAD 或分支不在 origin 時退回不帶分支名的 `--autostash` 並印 WARNING；autostash 無法乾淨還原時保留 stash 並印 WARNING、commit 仍會推送；peer 原本已 staged 的變更經 autostash 還原後變成 unstaged（內容與刪除都保留，只是 index 狀態需重新 add）；`-SkipRebase` 不跑 pull 的行為不變；測試 `tests/publish-pull-autostash.tests.ps1`（live NAS 拋棄式 repo）；v2.16.0 新增連線參數預設身分：`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` 省略時由 `identity-defaults.ps1` 的 `Resolve-IdentityDefaults` 從 backend 自己的 `%APPDATA%\synology-git-backend\config.json`（`remoteHost`/`port`/`sshUser`/`sshKey`；環境變數 `SGB_CONFIG_PATH` 可覆寫路徑）補齊，只讀這一份檔、不讀其他資產的 config；顯式參數永遠優先；`-RemoteRoot` 永遠不從 config 補、仍須明示；config 不存在或缺欄位時報錯並點名欄位與預期路徑；測試 `tests/identity-defaults.tests.ps1`（離線）與 `tests/identity-defaults-live.tests.ps1`（live，在 NAS 的 /tmp/sgb-* 拋棄式 repo 內執行、結束即移除，NAS 不可達時 SKIP）；v2.15.0（v2.15.0 新增 opt-in `sync-upload-ahead -TempWorktree`：NAS 主工作樹有無關髒改動時改走一次性 detached worktree 發布；僅在髒檔與上傳/刪除範圍重疊時拒絕；`-SkipRebase` 在此模式無效、NAS 本地分支會落後 origin 直到下次 pull（`read`/`verify-published`/`diff-paths`/`nas-rev-sync` 在此之前看到舊內容）、dirty probe 與建 worktree 之間有 TOCTOU 視窗、與 peer 共用 `.git` 的 ref/worktree 鎖仍可能衝突；稽核寫入 `publish-tempworktree-audit.log` 或 `-AuditLogPath`；wrapper 一律傳 `-Force`；預設行為不變；v2.14.1 為 publish 大量 `-Paths` 分塊；v2.14.0 為 `remove`/`remove-commit` 順手清掉變空的父目錄、`write`/`write-commit` 上傳後驗證遠端檔案大小；v2.12.0 新增 `nas-rev-sync`/`nas-commit-native`/`sync-upload-ahead` 三個動作時 bump；v2.13.0 為 publish 已 staged 刪除／rename 舊路徑修復；v2.13.1 為 Git Bash `-RemoteRoot` 路徑被 MSYS 改寫的自動還原；v2.13.2 為 Git Bash 本機路徑參數 `/c/...` 自動轉 `C:\...`）
skill/synology-git-backend/README.md: - v2.37.0 新增 `init-identity-config -RemoteHost <h> -Port <n> -SshKey <path> [-SshUser <u>]`：只在本機建立身分設定檔 `config.json`（路徑同 `Get-IdentityConfigPath`，環境變數 `SGB_CONFIG_PATH` 可蓋過），不連網、不需要 `-RemoteRoot`；檔案已存在就拒絕、不覆蓋；缺參數或 `-Port` 不是正整數就不寫任何東西；`-SshUser` 預設 root。找不到設定檔時的錯誤訊息會指出這個動作。測試 `tests/identity-config-init.tests.ps1`。
skill/synology-git-backend/README.md: - Header 版本、`describe` 輸出的 `version`、SKILL.md frontmatter `version` 三處必須一致；三者目前已一併收斂到 v2.39.0（v2.39.0：呼叫端錯誤的訊息帶範例與下一步、不新增封堵；`-LocalFile` 路徑含 `${...}` 或 `$(...)` 時，訊息加 unexpanded shell variable 提示與 `Example:`，`sync-local-clone` 缺 `-LocalRepo`／`-Commit` 與 `bundle-branch` 的 `-BranchName` 缺 `@sha` 也附 `Example:`，失敗碼與 exit code 不變；測試 `tests\guided-messages.tests.ps1`；）v2.38.0（v2.38.0：新增 `delete-bundle`，刪除 NAS `git-bundles` 下單一 .bundle 檔，需 `-ConfirmDelete`；）v2.37.0（v2.37.0：新增 `init-identity-config`，本機建立 backend 自己的身分設定檔，已存在不覆蓋；）v2.36.0（v2.36.0：`record-note` 新增 `-Result FAIL:<CODE>`，失敗寫成 `FAIL:<CODE>` 列、不給時仍是 NOTE，其他值一律 ARGUMENT_INVALID 不寫列，表不可用時進 backlog 結果不變；）v2.35.0（v2.35.0：新增唯讀 `stash-list`／`stash-show` 與受保護的 `stash-drop`；`stash-show` 逐檔比對 stash（含 `stash^3` 未追蹤檔）與 NAS 工作樹、上游 tip，新內容相同或刪除型已不存在就算已存在，輸出每檔 `present` 與整份 `all_present`；`stash-drop -Ref <完整 sha>` 重新比對，只有 `all_present` 為 true 才丟，其餘 BLOCKED 不動 stash；）v2.34.0（v2.34.0：新增 `sync-local-clone`（realign → 驗證發布 sha 在 origin/master → 建 backup branch → 才 reset 本機 clone，任一步失敗不動 clone 並寫「git 排隊」表）與 `record-note`（`-Summary`／`-Detail` 寫一列 NOTE，密碼類字串先遮掉），測試 `tests/sync-local-clone-record-note.tests.ps1`；v2.33.0：git 排隊分頁加 I..M 欄，見下方 v2.33.0 條；v2.32.0：新增 git 排隊試算表（`git-queue-sheet.ps1`，見下一條）與 `queue-hold`／`queue-release` 兩個動作，測試 `tests/git-queue-sheet.tests.ps1`、`tests/self/git-queue-sheet-v2320.ps1`；v2.31.0：新增 `bundle-branch`（把 NAS 分支存成可還原驗證過的 git bundle 到 `/home/jenkins/git-bundles/<repo>/`）與 `retire-branch`（不 force、tip 必須吻合，在上游與 NAS 一起刪分支）；測試 `tests/bundle-retire.tests.ps1`；v2.30.0：新增 `snapshot-backup`（把 NAS 工作樹未 commit 的內容以暫存 index 備份成 `backup/pre-sync-<ts>` 分支並推上游驗證，`-Align` 另存 tar 後把工作樹清乾淨）與 `archive-branch`（不會 merge 的分支在 NAS 與上游改名為 `archive/<b>`，驗證後才刪舊名，內容不丟）；git-fix 不再需要原生 ssh；測試 `tests/snapshot-archive.tests.ps1`；v2.29.0：新增唯讀 `branch-heads`（列出 NAS 工作樹與上游的 `refs/heads`）與 `push-branch`（不 force，把指定分支在 NAS 與上游補成同一個 SHA，分歧、缺漏、被 secret scanner 擋都失敗且不動兩邊）；測試 `tests/branch-sync.tests.ps1`；v2.28.0：新增 `reclaim-uploads`——`push-files` 留在 NAS 主樹的自己的殘留，僅在工作副本與呼叫端本機檔逐位元相同時才還原／移除，任何一條無法證明是自己的就整批 BLOCKED 不動；測試 `tests/self/reclaim-uploads-behavior.ps1`、`tests/reclaim-uploads.tests.ps1`；v2.27.0：新增 `realign-main-tree`——分歧的 NAS 主工作樹，逐 commit 逐檔證明本地獨有 commit 的內容上游已有同一份 blob 才對齊到上游 tip，否則停下並列出差異，測試 `tests/self/realign-main-tree-behavior.ps1`、`tests/realign-main-tree.tests.ps1`；v2.26.0：帶 `-BaseCommit` 時上傳守門只看上游、不再看 `.basehash` sidecar，缺 sidecar、sidecar 過時或殘留舊 sidecar 都不再被拒，新測試 `tests/sidecar-free-upload.tests.ps1`；前一版 v2.25.0 讓 `fetch-upstream-ref` 與 `merge-ff` 取得真正的上游 tip：NAS 主工作樹落後時報 `MAIN TREE LAGS UPSTREAM`，`merge-ff` 以 HEAD 實測核對；前一版 v2.24.1 為 SPEC gate 最終修正：所有重試路徑先查狀態再動作（revert-and-sync、rebase-continue、merge-ff、delete-branch 無事可做回 ALREADY_SYNCED，detached push 與 temp-worktree 建立重試先探測），push 後探測未確認上游 tip 的發布回 PARTIAL / PUBLISHED_UNVERIFIED 而非 COMPLETED，SKILL.md 的 `-Force` 與 COMPLETED 敘述更正，新增 permission hook 呼叫形式測試；v2.24.0 為文件與死碼清理：移除只作用於舊 claude-skills repo 的 taxonomy rule engine 與 auto-skill-sync 死碼、companion 腳本退役移入 `archive/`、SKILL.md 新增 action 選擇表，各 action 行為不變；publish 的 pull 步驟自 AC5 起不再使用 `--autostash`（下列 v2.17.0／v2.18.1 為當時的歷史描述）；v2.23.0 在 `sync-upload-ahead` 發布成功後，對 FileMap 的 `local` 若是本機 clone 內該已發布路徑的工作副本且 blob 與發布 commit 相同就還原（印 `RESTORED:`），blob 不同只印 `LEFT:` 不動，發布流程不再在 clone 留下已發布檔的未提交副本，測試 `tests/self/publish-restore-local-copy.ps1`；v2.22.1 修正 `fetch-upstream-ref` 在沒有 config.json、不帶身分參數時仍先讀身分設定而失敗：local-only 判斷移到讀 config 之前，其他 action 行為不變，測試 `tests/self/fetch-upstream-ref-no-identity-config.ps1`；v2.22.0 新增 Upload guard（見下一條）；v2.21.0 新增 Upstream baseline rule（見下一條）；v2.20.0 新增 `read -Ref`：`-Action read -Ref <ref>` 讀取該 ref 已 commit 的內容並登記同一基準的 baseline，詳見下一條；v2.19.0 新增 `merge-ff`：NAS 主工作樹乾淨時，用 `git merge --ff-only` 把 NAS 側分支（裸名稱）或剛 fetch 的上游（`origin/<目前分支>`）快轉進目前分支，不 push；髒樹、detached HEAD、分支不存在、非 HEAD 後代一律拒絕；`delete-branch` 遇到上游沒有的 NAS 專屬分支時略過第二跳、仍刪本地；測試 `tests/merge-ff.tests.ps1`（live NAS 拋棄式 repo）；v2.18.1 為 `rebase-continue` 推送補強：卡住期間上游前進導致 push 被拒時，照 publish 的 pull 步驟（`pull --rebase --autostash`）整合一次再推，整合又衝突就停在 rebase 中並列出未合併檔，改好後再跑一次；已無 rebase 但有未推 commit 時直接走推送段、不需 `-Paths`；測試 `tests/rebase-continue.tests.ps1` R5／R6；v2.18.0 新增 `rebase-continue`：NAS 主工作樹停在 rebase 衝突時，先用 `write` 把衝突檔改好，再用本動作收尾；`-Paths` 必須剛好等於未合併檔清單、檔內不得殘留衝突標記，才會 `git add`＋`rebase --continue`＋依分支名 push，取代「請使用者允許原生 ssh」；測試 `tests/rebase-continue.tests.ps1`（live NAS 拋棄式 repo）；v2.17.1 為純文件：SKILL.md 新增 Bash 工具呼叫慣例——一律以 `powershell -NoProfile -File "<入口>" -Action ...` 直接呼叫入口，不用變數前綴＋`-Command "& $backend"`、不加 `export MSYS_NO_PATHCONV` 前綴，才會命中既有 `-File` allow rule，不新增任何 allow rule；測試 `tests/self/synology-git-backend-call-convention-v2171.ps1`；v2.17.0 為 publish 的 pull 步驟改成 `git pull --rebase --autostash origin <目前分支>`：peer session 的 unstaged／staged 髒檔不再造成 `cannot pull with rebase: You have unstaged changes`，多值 `branch.<n>.merge` 不再出現 `Cannot rebase onto multiple branches`；push 同樣指定分支名（含 `-SkipRebase`／staged 殘留而跳過 rebase 時，只要分支存在於 origin）；detached HEAD 或分支不在 origin 時退回不帶分支名的 `--autostash` 並印 WARNING；autostash 無法乾淨還原時保留 stash 並印 WARNING、commit 仍會推送；peer 原本已 staged 的變更經 autostash 還原後變成 unstaged（內容與刪除都保留，只是 index 狀態需重新 add）；`-SkipRebase` 不跑 pull 的行為不變；測試 `tests/publish-pull-autostash.tests.ps1`（live NAS 拋棄式 repo）；v2.16.0 新增連線參數預設身分：`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` 省略時由 `identity-defaults.ps1` 的 `Resolve-IdentityDefaults` 從 backend 自己的 `%APPDATA%\synology-git-backend\config.json`（`remoteHost`/`port`/`sshUser`/`sshKey`；環境變數 `SGB_CONFIG_PATH` 可覆寫路徑）補齊，只讀這一份檔、不讀其他資產的 config；顯式參數永遠優先；`-RemoteRoot` 永遠不從 config 補、仍須明示；config 不存在或缺欄位時報錯並點名欄位與預期路徑；測試 `tests/identity-defaults.tests.ps1`（離線）與 `tests/identity-defaults-live.tests.ps1`（live，在 NAS 的 /tmp/sgb-* 拋棄式 repo 內執行、結束即移除，NAS 不可達時 SKIP）；v2.15.0（v2.15.0 新增 opt-in `sync-upload-ahead -TempWorktree`：NAS 主工作樹有無關髒改動時改走一次性 detached worktree 發布；僅在髒檔與上傳/刪除範圍重疊時拒絕；`-SkipRebase` 在此模式無效、NAS 本地分支會落後 origin 直到下次 pull（`read`/`verify-published`/`diff-paths`/`nas-rev-sync` 在此之前看到舊內容）、dirty probe 與建 worktree 之間有 TOCTOU 視窗、與 peer 共用 `.git` 的 ref/worktree 鎖仍可能衝突；稽核寫入 `publish-tempworktree-audit.log` 或 `-AuditLogPath`；wrapper 一律傳 `-Force`；預設行為不變；v2.14.1 為 publish 大量 `-Paths` 分塊；v2.14.0 為 `remove`/`remove-commit` 順手清掉變空的父目錄、`write`/`write-commit` 上傳後驗證遠端檔案大小；v2.12.0 新增 `nas-rev-sync`/`nas-commit-native`/`sync-upload-ahead` 三個動作時 bump；v2.13.0 為 publish 已 staged 刪除／rename 舊路徑修復；v2.13.1 為 Git Bash `-RemoteRoot` 路徑被 MSYS 改寫的自動還原；v2.13.2 為 Git Bash 本機路徑參數 `/c/...` 自動轉 `C:\...`）
skill/synology-git-backend/SKILL.md: 5. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
skill/synology-git-backend/SKILL.md: `/sgb-spec-gate` checks this skill against `Synology-git-backend-SPEC.md` (the SPEC; it wins over any older item text). The question, answer and verdict rules are owned by `[[gate]]`; this section only lists the questions. Questions sgb-2..9 are judged from the files named in each question.
skill/synology-git-backend/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for the current session.
skill/synology-git-backend/SKILL.md: 2. If the current task conflicts with `README.md` bullets, stop and clarify with the user before proceeding.
skill/synology-git-backend/SKILL.md: 1. Read `README.md` -- understand the intended outcome for this session.
skill/synology-git-backend/SKILL.md: 3. Self-review against `README.md`'s goal bullets before declaring done.
skill/synology-git-backend/SKILL.md: - **Git queue sheet and `queue-hold` / `queue-release` actions (v2.32.0, NEW)** -- `git-queue-sheet.ps1` keeps one row per publish in a Synology Office sheet tab (columns: token, machine, repo, action, status, entered, heartbeat, result; times UTC). Every mutating action that takes the NAS lock (not `-DryRun`, not `fetch-upstream-ref`) enters the queue first: FIFO per repo, rows of other repos never block; a same-repo row ahead whose heartbeat is older than 600 s is marked stale (`STALE_TAKEOVER:<token>`) and skipped; the heartbeat is refreshed at most once per 60 s while waiting or holding; waiting past `-LockTimeoutSec` ends `LOCK_TIMEOUT` naming the row ahead. On exit the row is closed done with a result: `OK <sha7>`, `FAIL:<code>`, `LOCK_TIMEOUT:<holder>` or `OTHER:<status> <code>`, plus any of `CUT_IN:<lock owner>` (NAS lock held outside the queue), `PUSHED_UNDER:<sha7 author>` (upstream moved under a stale base), `ROW_LOST`, `ROW_CHANGED:<old>`, `STOLEN:<who>`. If the sheet cannot be read or written, one `WARN: git queue sheet unavailable ... SHEET_DOWN` line is printed, the action goes on with the NAS lock only, and the result is kept in a local backlog file that the next working call appends as a done row. `queue-hold` prints `QUEUE_TOKEN <token>` and keeps the row held across several calls (pass `-QueueToken <token>` to each; `queue-hold -QueueToken` refreshes the heartbeat); `queue-release -QueueToken <token>` closes it. Environment: `SGB_QUEUE=off` disables the queue (queue actions answer `QUEUE_OFF`), `SGB_QUEUE_SHEET` / `SGB_QUEUE_TAB` / `SGB_QUEUE_CLI` select the sheet, tab and CLI, `SGB_QUEUE_POLL_SEC` / `SGB_QUEUE_BACKLOG` tune polling and the backlog path; `SGB_QUEUE_FAKE_FILE` / `SGB_QUEUE_FAKE_FAIL` are test hooks, and the offline fixture keeps the queue off unless a test sets one of them. Known limit: rows are read from row 1 of the tab (header in row 1). Tests: `tests/git-queue-sheet.tests.ps1` (offline) and `tests/self/git-queue-sheet-v2320.ps1`.
skill/synology-git-backend/SKILL.md: description: PowerShell script asset -- synology-git backend for asset-storage-path. Main entry is `synology-git-backend.ps1`; SKILL.md documents capabilities.
skill/synology-git-backend/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-git-backend.ps1` and its 43 contract actions; this SKILL.md is the entry map, not the runtime.
skill/synology-git-backend/SKILL.md: $backend = Join-Path $env:USERPROFILE '.claude\skills\synology-git-backend\synology-git-backend.ps1'
skill/synology-git-backend/SKILL.md: powershell -NoProfile -File "<home>\.claude\skills\synology-git-backend\synology-git-backend.ps1" -Action <action> -RemoteRoot <repo-abs-path> ...
skill/synology-git-backend/SKILL.md: Why: the permission allow rules match the command prefix `powershell -NoProfile -File *synology-git-backend.ps1*` (and the same with `-ExecutionPolicy Bypass`). Only the direct `-File` shape matches; every wrapped shape misses the rule and prompts. Never answer a prompt storm by adding a broad allow rule for the wrapped shapes (`powershell -Command *`, `export *`, `cd * && git *`) -- that would allow arbitrary commands; fix the call shape instead.
skill/synology-git-backend/SKILL.md: Rule: before any change to `synology-git-backend.ps1` is published, run the script with the baseline file; the run must show neither NEW nor STALE. When a change fixes a baselined violation, remove its lines from `baseline-subjects.txt` in the same change (the baseline may only shrink; never add a line to hide a new violation, fix the backend instead). `tests/self/synology-git-backend-spec-gate-no-new.ps1` enforces this through `run-self-tests.ps1`: it fails on exit 2, 3 or 4.
skill/synology-git-backend/SKILL.md: - **Git queue sheet and `queue-hold` / `queue-release` actions (v2.32.0, NEW)** -- `git-queue-sheet.ps1` keeps one row per publish in a Synology Office sheet tab (columns: token, machine, repo, action, status, entered, heartbeat, result; times UTC). Every mutating action that takes the NAS lock (not `-DryRun`, not `fetch-upstream-ref`) enters the queue first: FIFO per repo, rows of other repos never block; a same-repo row ahead whose heartbeat is older than 600 s is marked stale (`STALE_TAKEOVER:<token>`) and skipped; the heartbeat is refreshed at most once per 60 s while waiting or holding; waiting past `-LockTimeoutSec` ends `LOCK_TIMEOUT` naming the row ahead. On exit the row is closed done with a result: `OK <sha7>`, `FAIL:<code>`, `LOCK_TIMEOUT:<holder>` or `OTHER:<status> <code>`, plus any of `CUT_IN:<lock owner>` (NAS lock held outside the queue), `PUSHED_UNDER:<sha7 author>` (upstream moved under a stale base), `ROW_LOST`, `ROW_CHANGED:<old>`, `STOLEN:<who>`. If the sheet cannot be read or written, one `WARN: git queue sheet unavailable ... SHEET_DOWN` line is printed, the action goes on with the NAS lock only, and the result is kept in a local backlog file that the next working call appends as a done row. `queue-hold` prints `QUEUE_TOKEN <token>` and keeps the row held across several calls (pass `-QueueToken <token>` to each; `queue-hold -QueueToken` refreshes the heartbeat); `queue-release -QueueToken <token>` closes it. Environment: `SGB_QUEUE=off` disables the queue (queue actions answer `QUEUE_OFF`), `SGB_QUEUE_SHEET` / `SGB_QUEUE_TAB` / `SGB_QUEUE_CLI` select the sheet, tab and CLI, `SGB_QUEUE_POLL_SEC` / `SGB_QUEUE_BACKLOG` tune polling and the backlog path; `SGB_QUEUE_FAKE_FILE` / `SGB_QUEUE_FAKE_FAIL` are test hooks, and the offline fixture keeps the queue off unless a test sets one of them. Known limit: rows are read from row 1 of the tab (header in row 1). Tests: `tests/git-queue-sheet.tests.ps1` (offline) and `tests/self/git-queue-sheet-v2320.ps1`.
skill/synology-git-backend/SKILL.md: - **Queue sheet I..M columns, `git-queue-fail-detail` (v2.33.0, NEW)** -- the git queue sheet tab now has 13 columns A..M: after the old A..H it adds I summary, J detail, K held-at, L job note, M version. H stays a short result code. I = first line of the sgb result message when the call did not end `OK` (password/token/secret-like strings replaced with `***`, one line, at most 200 characters; blank on an OK row; a `SHEET_DOWN` row with no other message gets the SHEET_DOWN reason). J = `branch=<name> base=<first 7 of -BaseCommit> commit=<sha7> after=<last side effect, at most 80 characters>`, only the fields that have a value. K = UTC time the row was marked held (the row's time of closing when it was never held). L = environment variable `SGB_QUEUE_NOTE` (job note, at most 80 characters, blank when unset), set it so a row says which job wrote it. M = the sgb version (`2.33.0`). Old 8-column sheets keep working: missing cells read as blank, and the header is upgraded to 13 cells in place. A stale takeover keeps the other row's I..M, and every backlog line carries i/j/k/l/v so a flushed row writes them back. `describe` lists capability `git-queue-fail-detail`. Tests: `tests/git-queue-sheet.tests.ps1` (checks C0..C8) and `tests/self/git-queue-fail-detail-v2330.ps1`.
skill/synology-git-backend/SKILL.md: - **Guided caller-error messages (v2.39.0, NEW)** -- a caller mistake is answered with an example and the next step, never with a new block. A `-LocalFile` path that still holds bash syntax (`${...}` or `$(...)`) gets "the path looks like an unexpanded shell variable" plus `Example: -LocalFile <full path>`; plain missing paths keep the old text. `sync-local-clone` without `-LocalRepo` or `-Commit` now says "is required" with an `Example:` (code `ARGUMENT_INVALID`), and a `-BranchName` without `@sha` shows `Example: -BranchName master@<sha>`. Codes and exit codes are unchanged. The test is `tests/guided-messages.tests.ps1` (Live) and `tests/self/guided-messages-docs.ps1`.
skill/synology-git-backend/SKILL.md: - **Guided caller-error messages (v2.39.0, NEW)** -- a caller mistake is answered with an example and the next step, never with a new block. A `-LocalFile` path that still holds bash syntax (`${...}` or `$(...)`) gets "the path looks like an unexpanded shell variable" plus `Example: -LocalFile <full path>`; plain missing paths keep the old text. `sync-local-clone` without `-LocalRepo` or `-Commit` now says "is required" with an `Example:` (code `ARGUMENT_INVALID`), and a `-BranchName` without `@sha` shows `Example: -BranchName master@<sha>`. Codes and exit codes are unchanged. The test is `tests/guided-messages.tests.ps1` (Live) and `tests/self/guided-messages-docs.ps1`.
skill/synology-git-backend/SKILL.md: - **`stash-list` / `stash-show` / `stash-drop` actions (v2.35.0, NEW)** -- `stash-list` (read-only, no lock) prints one JSON line `{stashes:[{index,name,sha,subject}]}` (empty list, exit 0, when there is no stash). `stash-show -Ref <stash@{N}|full sha>` (read-only) fetches the upstream tip and prints one JSON line with one entry per file change of the stash (the `stash^3` untracked files count as additions): `path`, `change` (A/M/D), `same_in_worktree`, `same_in_upstream`, `present`, plus `all_present`. A file is present when the stash's new content equals the work tree file or the upstream tip file; a deletion is present when the file is already gone from the work tree or from the upstream tip; a stash with no file change has `all_present` false. `stash-drop -Ref <full 40-hex sha>` (mutating, protected) looks the sha up in the stash list, compares again, and drops only that stash when `all_present` is true (the index is looked up again right before the drop, so an earlier drop that shifted `stash@{N}` cannot drop another stash); it refuses with BLOCKED (`STASH_DROP_REFUSED`, nothing dropped, exit 2) when a file differs, `-Ref` is missing, is not a full sha (`stash@{N}` is refused), or the sha is not in the list. `-DryRun` of `stash-drop` only reports whether the sha is in the list. Tested by tests/stash-actions.tests.ps1.
skill/synology-git-backend/SKILL.md: - **`sync-local-clone` and `record-note` actions (v2.34.0, NEW)** -- `sync-local-clone -LocalRepo <clone> -Commit <published sha>` runs realign-main-tree, checks the sha is in origin/master, creates a `backup/sync-local-clone-<timestamp>` branch at the old HEAD, and only then resets the local clone to origin/master; any failed step (or an uncommitted local clone) stops without touching the clone and writes the reason to the git queue sheet. `record-note -Summary <s> -Detail <d>` writes one NOTE row to the git queue sheet (I..M columns, `SGB_QUEUE_NOTE`), secrets masked first; it never fails the caller when the sheet is down (SHEET_DOWN, backlog). Tests: `tests/sync-local-clone-record-note.tests.ps1`.
REFERENCED-FILES:
commands/auto-project-run.md
commands/close-check-rumi.md
commands/memory-consolidate.md
commands/permissions-organize.md
commands/sgb-spec-gate.md
project/close-check-rumi/items/README.md
project/close-check-rumi/README.md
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
skill/permission-lifecycle/archive/v1.6.2/SKILL.md
skill/permission-lifecycle/archive/v1.7.0/README.md
skill/permission-lifecycle/archive/v1.7.0/SKILL.md
skill/permission-lifecycle/README.md
skill/permission-lifecycle/SKILL.md
skill/synology-agent-script/README.md
skill/synology-agent-script/SKILL.md
skill/synology-git-backend/README.md
skill/synology-git-backend/SKILL.md
CHECK-REFERENCES: exit=0 paths=30 files=61
```
exit=0

Label: fail16-rows-count (exit=2 紀錄，因參數被轉壞而作廢，以 fail16-rows-count2 為準)
Recorded command: grep -c ^| [0-9]* | C:/Users/User/.claude/agent-space-rumi/project/synology-agent-script-maintain/items/todo-office-sheet-tid16-fail-collect-and-prevent-20261128/evidence/tid16-fail-rows.md
```text
/usr/bin/grep: C:/Users/User/.claude/agent-space-rumi/project/synology-agent-script-maintain/items/todo-office-sheet-tid16-fail-collect-and-prevent-20261128/evidence/tid16-fail-rows.md: No such file or directory
```
exit=2

Label: fail16-rows-count2
Recorded command: python -I C:/tmp/apr/cnt16.py
```text
FAIL-ROWS 530
```
exit=0

Label: criterion9-scope
Recorded command: bash C:/tmp/apr/scope9.sh
```text
commit 0c17f6c0
  ok project/synology-agent-script-maintain/items/todo-office-sheet-tid16-fail-collect-and-prevent-20261128.md
commit 55daf28e
  ok project/synology-agent-script-maintain/STATE.md
  ok project/synology-agent-script-maintain/items/todo-office-sheet-tid16-fail-collect-and-prevent-20261128/item.md
commit 1d1ff231
  ok project/synology-agent-script-maintain/items/todo-office-sheet-tid16-fail-collect-and-prevent-20261128/item.md
commit c4563bb
  ok project/synology-agent-script-maintain/items/todo-office-sheet-tid16-fail-collect-and-prevent-20261128/item.md
commit f947ee04
  ok project/synology-agent-script-maintain/items/todo-office-sheet-tid16-fail-collect-and-prevent-20261128/item.md
commit 6ebc0d16
  ok project/synology-agent-script-maintain/items/todo-office-sheet-tid16-fail-collect-and-prevent-20261128.md
  ok project/synology-agent-script-maintain/items/todo-office-sheet-tid16-fail-collect-and-prevent-20261128/item.md
commit e34c3f3d
  ok project/synology-agent-script-maintain/STATE.md
  ok project/synology-agent-script-maintain/Synology-git-backend-SPEC.md
  ok project/synology-agent-script-maintain/items/todo-office-sheet-tid16-fail-collect-and-prevent-20261128/item.md
  ok project/synology-agent-script-maintain/items/todo-sgb-guided-messages-filemap-json-longcmd-20261203.md
  ok project/synology-agent-script-maintain/items/todo-sgb-sync-gate-refusals-diverged-nas-upstream-no-guidance-20261203.md
  ok skill/synology-git-backend/README.md
  ok skill/synology-git-backend/SKILL.md
  ok skill/synology-git-backend/git-queue-sheet.ps1
  ok skill/synology-git-backend/synology-git-backend.ps1
  ok skill/synology-git-backend/tests/delete-bundle.tests.ps1
  ok skill/synology-git-backend/tests/git-queue-sheet.tests.ps1
  ok skill/synology-git-backend/tests/guided-messages.tests.ps1
  ok skill/synology-git-backend/tests/identity-config-init.tests.ps1
  ok skill/synology-git-backend/tests/self/delete-bundle-docs.ps1
  ok skill/synology-git-backend/tests/self/guided-messages-docs.ps1
  ok skill/synology-git-backend/tests/stash-actions.tests.ps1
  ok skill/synology-git-backend/tests/sync-local-clone-record-note.tests.ps1
OUT-OF-SCOPE=0
```
exit=0

Label: replay-original-fails
Recorded command: powershell -NoProfile -File C:/tmp/apr/replay.ps1
```text
CASE unexpanded-var exit=2 guided=True
  OUT FAIL: -LocalFile not found: ${R//\//\}/project/x/items/y.md || -LocalFile not found: ${R//\//\}/project/x/items/y.md || Hint: the path looks like an unexpanded shell variable (it still holds bash syntax). PowerShell does not expand it. Build the full path first and pass it literally. Example: -LocalFile C:/Users/User/.claude/agent-space-rumi/project/x/items/y.md || {"status":"BLOCKED","code":"PRECONDITION_REFUSED","repo":"rumi725p.synology.me:/tmp/sgb-gm-1796319734/sgb-gm-1796319734","branch":null,"action":"write","requested_paths":["x.md"],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"build the full local path first (PowerShell does not expand bash variables), then re-run the same command with the literal path"}
CASE missing-LocalRepo exit=2 guided=True
  OUT FAIL: sync-local-clone: -LocalRepo is required (path of the local clone). Example: -LocalRepo C:/Users/User/.claude/agent-space-rumi || {"status":"BLOCKED","code":"ARGUMENT_INVALID","repo":"rumi725p.synology.me:/tmp/sgb-gm-1796319734/sgb-gm-1796319734","branch":null,"action":"sync-local-clone","requested_paths":[],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"fix the refused precondition named above, then re-run the same command"}
CASE missing-Commit exit=2 guided=True
  OUT FAIL: sync-local-clone: -Commit is required (the published sha that must be in origin/master). Example: -Commit 0123456789abcdef0123456789abcdef01234567 (the sha the publish result printed) || {"status":"BLOCKED","code":"ARGUMENT_INVALID","repo":"rumi725p.synology.me:/tmp/sgb-gm-1796319734/sgb-gm-1796319734","branch":null,"action":"sync-local-clone","requested_paths":[],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"fix the refused precondition named above, then re-run the same command"}
CASE BranchName-master exit=2 guided=True
  OUT FAIL: invalid -BranchName entry 'master' (expected name@sha). Example: -BranchName master@0123456789abcdef0123456789abcdef01234567 || {"status":"BLOCKED","code":"ARGUMENT_INVALID","repo":"rumi725p.synology.me:/tmp/sgb-gm-1796319734/sgb-gm-1796319734","branch":"master","action":"bundle-branch","requested_paths":[],"commit":null,"published":false,"verified":false,"side_effects":[],"requires_user_authorization":false,"safe_next_action":"fix the refused precondition named above, then re-run the same command"}
REPLAY-UNGUIDED=0
```
exit=0

Label: dest-exists2
Recorded command: python -I C:/tmp/apr/dest.py
```text
EXISTS close-check-rumi-item-20261127-101700-d3c3-sgb-guard-overrides-need-user-authorization synology-agent-script-maintain/items/close-check-rumi-item-20261127-101700-d3c3-sgb-guard-overrides-need-user-authorization.md
EXISTS todo-git-fix-realign-accept-backed-up-and-longpath-20261128 synology-agent-script-maintain/items/todo-git-fix-realign-accept-backed-up-and-longpath-20261128.md
EXISTS todo-git-publish-staged-dir-action-no-local-clone-20261130 synology-agent-script-maintain/items/todo-git-publish-staged-dir-action-no-local-clone-20261130.md
EXISTS todo-git-sync-branches-not-synced-after-queue-wait-no-reason-20261128 synology-agent-script-maintain/items/todo-git-sync-branches-not-synced-after-queue-wait-no-reason-20261128.md
EXISTS todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116 synology-agent-script-maintain/archive/done-git-sync-upload-ahead-dirty-worktree-no-verified-20261116/item.md
EXISTS todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120 synology-agent-script-maintain/archive/done-git-sync-wrapper-failures-not-in-queue-sheet-20261120/item.md
EXISTS todo-gitbash-python3-shim-pythonhome-20261102 synology-agent-script-maintain/archive/done-gitbash-python3-shim-pythonhome-20261102/item.md
EXISTS todo-permission-lifecycle-audit-merged-source-20260925 synology-agent-script-maintain/items/todo-permission-lifecycle-audit-merged-source-20260925.md
EXISTS todo-permissions-organize-uncheckable-command-prompts-20261014 synology-agent-script-maintain/items/todo-permissions-organize-uncheckable-command-prompts-20261014/item.md
EXISTS todo-realign-main-tree-no-discard-for-unpublishable-local-commits-20261126 synology-agent-script-maintain/items/todo-realign-main-tree-no-discard-for-unpublishable-local-commits-20261126.md
EXISTS todo-sgb-filemap-absolute-remote-misleading-noise-refused-20261128 synology-agent-script-maintain/items/todo-sgb-filemap-absolute-remote-misleading-noise-refused-20261128.md
EXISTS todo-sgb-git-queue-fail-detail-20261119 synology-agent-script-maintain/items/todo-sgb-git-queue-fail-detail-20261119.md
EXISTS todo-sgb-git-queue-sheet-20261118 synology-agent-script-maintain/items/todo-sgb-git-queue-sheet-20261118.md
EXISTS todo-sgb-guided-messages-filemap-json-longcmd-20261203 synology-agent-script-maintain/items/todo-sgb-guided-messages-filemap-json-longcmd-20261203.md
EXISTS todo-sgb-spec-gate-regression-guard-20261021 synology-agent-script-maintain/items/todo-sgb-spec-gate-regression-guard-20261021/item.md
EXISTS todo-sgb-sync-gate-refusals-diverged-nas-upstream-no-guidance-20261203 synology-agent-script-maintain/items/todo-sgb-sync-gate-refusals-diverged-nas-upstream-no-guidance-20261203.md
EXISTS todo-todo-long-term-003-8items-20260907 synology-agent-script-maintain/items/todo-todo-long-term-003-8items-20260907.md
EXISTS todo-upload-ahead-refuses-on-others-dirty-files-needs-manual-stash-20261111 synology-agent-script-maintain/items/todo-upload-ahead-refuses-on-others-dirty-files-needs-manual-stash-20261111.md
EXISTS todo-upstream-single-file-plumbing-push-20261103 synology-agent-script-maintain/items/todo-upstream-single-file-plumbing-push-20261103.md
DEST-MISSING=0 total=19
```
exit=0

Label: consistency-after2
Recorded command: python -I C:/Users/User/.claude/skills/project-run/script/check_state_items_consistency.py C:/Users/User/.claude/agent-space-rumi/project/synology-agent-script-maintain
```text
LEFTOVER: items/README.md
LEFTOVER: items/todo-gitbash-python3-shim-pythonhome-20261102
```
exit=1

Label: verify-published-product
Recorded command: powershell -NoProfile -File C:/tmp/apr/vp.ps1 verify
```text
powershell.exe : bash: line 1: cd: /tmp/sgb-gm-1796320339/sgb-gm-1796320339: No such file or directory
At C:\tmp\apr\vp.ps1:8 char:3
+   & powershell -NoProfile -ExecutionPolicy Bypass -File $b @id -Actio ...
+   ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : NotSpecified: (bash: line 1: c...le or directory:String) [], RemoteException
    + FullyQualifiedErrorId : NativeCommandError

cannot determine the branch (detached HEAD?): pass -BranchName
At C:\Users\User\.claude\skills\synology-git-backend\upstream-baseline.ps1:22 char:58
+ ... ".Trim()) { throw 'cannot determine the branch (detached HEAD?): pass ...
+                 ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : OperationStopped: (cannot determin...ass -BranchName:String) [], RuntimeException
    + FullyQualifiedErrorId : cannot determine the branch (detached HEAD?): pass -BranchName
```
exit=1

Label: describe-deployed
Recorded command: powershell -NoProfile -File C:/tmp/apr/vp.ps1 describe
```text
{"backend":"synology-git","identity_fields":["RemoteHost","Port","SshUser","SshKey","RemoteRoot"],"capabilities":["stash-list","stash-show","stash-drop","status","read","write","list","remove","move","publish","describe","baseline-guard","caller-friendly-params","scoped-add","rev-parse","diff-paths","find","grep","log","archive-plan","revert-and-sync","publish-noise-guard","remote-lock","push-files","publish-partial-force","verify-published","delete-branch","write-commit","remove-commit","nas-rev-sync","nas-commit-native","sync-upload-ahead","temp-worktree-fallback","rebase-continue","merge-ff","realign-main-tree","reclaim-uploads","read-ref","fetch-upstream-ref","upstream-baseline","upload-guard","branch-heads","push-branch","snapshot-backup","archive-branch","bundle-branch","retire-branch","git-queue-sheet","queue-hold","queue-release","git-queue-fail-detail","record-note","sync-local-clone","init-identity-config","delete-bundle"],"actions":["stash-list","stash-show","stash-drop","status","read","write","list","remove","move","publish","describe","rev-parse","diff-paths","find","grep","log","archive-plan","revert-and-sync","push-files","verify-published","delete-branch","write-commit","remove-commit","nas-rev-sync","nas-commit-native","sync-upload-ahead","rebase-continue","merge-ff","fetch-upstream-ref","realign-main-tree","reclaim-uploads","branch-heads","push-branch","snapshot-backup","archive-branch","bundle-branch","retire-branch","queue-hold","queue-release","record-note","sync-local-clone","init-identity-config","delete-bundle"],"version":"2.39.0"}
```
exit=0

Label: verify-published-product2
Recorded command: powershell -NoProfile -File C:/tmp/apr/vp.ps1 verify
```text
main tree (jenkins host) HEAD:  3c02466a2dcd527e5cfbc6c6b08865cbb437c794
upstream (origin) tip:  3c02466a2dcd527e5cfbc6c6b08865cbb437c794
OK verify-published: commit d11ae821ddc56f8ce2ee4f4b74e735056dd80ec4 is in origin/master (3c02466a2dcd527e5cfbc6c6b08865cbb437c794).
```
exit=0






























- note 處理說明（`tests/self/delete-bundle-docs.ps1` 第 39 行的 `2\\\.38`）：不處理。該檔屬已結案的 delete-bundle item，不在本項 Contract 範圍；判定式 `2\.39\.0|2\\\.38` 的有效部分是第一個選項 `2\.39\.0`，第二個選項只會在測試檔裡出現舊版跳脫字串時多放行，而 `tests/self/guided-messages-docs.ps1` 第 41 行已獨立檢查舊版 2.38 釘選不得殘留，所以沒有漏檢；已併入 side-finding 另開 item 修正筆誤。

## Baseline

基準結果: red=12 (offline, run-offline), red=3 (self-tests); 這些在本次改動前就是紅燈，已列於下方並另開 item 處理。

改動前紅燈（記錄於 Session Log 的 baseline-offline-backend、baseline-self-tests-backend）：

### baseline-offline-backend 紅燈（12）

```text
audit-isolation.tests.ps1
completed-after-verification.tests.ps1
git-queue-sheet.tests.ps1
offline-fixture.tests.ps1
paths-noise-sidecar.tests.ps1
push-files-archive-plan.tests.ps1
result-contract.tests.ps1
retry-idempotent.tests.ps1
retry-paths-state-first.tests.ps1
ssh-failclosed.tests.ps1
two-hop-failure.tests.ps1
verify-nasrev.tests.ps1
```

### baseline-self-tests-backend 紅燈（3）

```text
git-queue-fail-detail-v2330.ps1
git-queue-sheet-v2320.ps1
run-regression-pull-autostash.ps1
```

### 一致性檢查（改動前）

```text
LEFTOVER: items/README.md
LEFTOVER: items/todo-gitbash-python3-shim-pythonhome-20261102
```

## FAIL 清單

- 讀取時間：2026-12-03；方法：`synoagentcli office spreadsheet values get <URL> --range "git 排隊!A1:J2277"`（label `fetch-tid16`），存 `C:/tmp/apr/tid16.json`。
- 資料列 2276；FAIL 列 530（任一格含 FAIL，不分大小寫；label `fail16-count`）。
- 逐筆清單（每個 FAIL 一行：列號、內容、失敗碼、結果原文、原因，共 530 行）：[evidence/tid16-fail-rows.md](evidence/tid16-fail-rows.md)；行數 label `fail16-rows-count2`。
- 折疊規則：取 result 加 summary 欄裡第一個 `FAIL:<碼>` 為失敗碼；找不到時改取 result 欄的大寫字（記為 `NOCODE-<名稱>`）；旗標 SHEET_DOWN、PUSHED_UNDER、CUT_IN、STOLEN 併入其基底碼。
- 其中「結果其實是 OK、只是寫排隊表失敗」共 53 列（NOCODE-SHEET_DOWN 29＋NOCODE-OTHER 22＋NOCODE-OK 2），屬紀錄層問題，不是 backend 動作失敗。測試流量（`sgb-*`、`gsua-e2e`、`test-environment*`，約 40 列）與預期拒絕（CONFIRM_REQUIRED、GSWF_VERIFY、WRAPPER_CRITERION）只記錄。

| 失敗碼 | 筆數 | 根因 | 處置 | 去處 |
| --- | --- | --- | --- | --- |
| PRECONDITION_REFUSED | 102 | 其中 -LocalFile not found 68 列：呼叫端把未展開的 bash 變數原樣傳給 PowerShell；其餘為 -FileMapFile／-MessageFile not found、NAS 主樹 dirty 守門、merge-ff 守門、sync-upload-ahead 的 local file not found | -LocalFile 68 列：v2.39.0 訊息加引導（本 item）；FileMapFile 等：新 item；守門拒絕：既有 item | 本 item（backend v2.39.0）；N1 `todo-sgb-guided-messages-filemap-json-longcmd-20261203`；既有 `todo-upload-ahead-refuses-on-others-dirty-files-needs-manual-stash-20261111` |
| UPLOAD_BASE_STALE | 77 | 上傳基底已落後 NAS 主樹，守門拒絕（合法），結果欄沒有下一步 | 既有 item 處理 | 既有 `todo-git-publish-staged-dir-action-no-local-clone-20261130`、`todo-sgb-git-queue-fail-detail-20261119` |
| ARGUMENT_INVALID | 68 | 呼叫端錯誤：Illegal characters in path 6、-BranchName 項目缺 @sha 6、sync-upload-ahead JSON 無效 5、entry 缺 local 4、sync-local-clone -Commit 缺 4、已有引導的缺參數 7、空訊息 2 等 | -BranchName、-Commit 缺：v2.39.0 加範例（本 item）；其餘訊息：新 item | 本 item（backend v2.39.0）；N1 `todo-sgb-guided-messages-filemap-json-longcmd-20261203` |
| DIRTY_WORKTREE | 33 | NAS 主樹有他人未提交變更，守門拒絕（合法） | 既有 item 處理 | 既有 `todo-upload-ahead-refuses-on-others-dirty-files-needs-manual-stash-20261111` |
| NOISE_REFUSED | 30 | -FileMapFile 用絕對遠端路徑時守門把雜訊檔當拒絕理由，訊息誤導 | 既有 item 處理 | 既有 `todo-sgb-filemap-absolute-remote-misleading-noise-refused-20261128`、`todo-upstream-single-file-plumbing-push-20261103` |
| NOCODE-SHEET_DOWN | 29 | 動作結果沒有失敗碼，是寫排隊表失敗（SHEET_DOWN）使該列含 FAIL 字樣；屬紀錄層問題 | 既有 item 處理 | 既有 `todo-sgb-git-queue-sheet-20261118`、`todo-sgb-git-queue-fail-detail-20261119` |
| BASELINE_REFUSED | 23 | baseline 守門拒絕（合法）；覆寫需要使用者授權 | 既有 item 處理 | 既有 `close-check-rumi-item-20261127-101700-d3c3-sgb-guard-overrides-need-user-authorization` |
| NOCODE-OTHER | 22 | 結果為 OK 但寫排隊表失敗，列內含 FAIL 字樣；屬紀錄層問題 | 既有 item 處理 | 既有 `todo-sgb-git-queue-sheet-20261118`、`todo-sgb-git-queue-fail-detail-20261119` |
| DIVERGED_DIRTY_WORKTREE | 19 | 本機 clone 與 NAS 分歧且工作樹 dirty，守門拒絕，結果沒有下一步 | 新 item 處理 | N2 `todo-sgb-sync-gate-refusals-diverged-nas-upstream-no-guidance-20261203` |
| DIVERGED_REBASE_CONFLICT | 17 | 分歧後 rebase 衝突，守門拒絕，結果沒有下一步 | 新 item 處理 | N2 `todo-sgb-sync-gate-refusals-diverged-nas-upstream-no-guidance-20261203` |
| ACTION_FAILED | 15 | ssh.exe 命令列過長 7、sync-local-clone -LocalRepo 缺 4（訊息未命中 ARGUMENT_INVALID 規則而落入 ACTION_FAILED）、路徑不合法 2、找不到路徑 1、merge/rebase 進行中 1 | -LocalRepo 缺：v2.39.0 訊息改成 required 加範例（本 item）；其餘：新 item | 本 item（backend v2.39.0）；N1 `todo-sgb-guided-messages-filemap-json-longcmd-20261203` |
| UPSTREAM_TIP_UNVERIFIABLE | 13 | 上游尖端無法驗證，守門拒絕 | 新 item 處理 | N2 `todo-sgb-sync-gate-refusals-diverged-nas-upstream-no-guidance-20261203` |
| BRANCH_NOT_SYNCED | 12 | 佇列等待後側分支沒同步，沒有原因 | 既有 item 處理 | 既有 `todo-git-sync-branches-not-synced-after-queue-wait-no-reason-20261128` |
| NAS_NOT_PUSHED_TO_UPSTREAM | 11 | NAS 還沒推上游，守門拒絕 | 新 item 處理 | N2 `todo-sgb-sync-gate-refusals-diverged-nas-upstream-no-guidance-20261203` |
| MAIN_TREE_NOT_FAST_FORWARDED | 10 | 主樹無法快轉，守門拒絕 | 新 item 處理 | N2 `todo-sgb-sync-gate-refusals-diverged-nas-upstream-no-guidance-20261203` |
| SSH_FAILED | 7 | ssh 層失敗，成因待調查 | 併入新 item 調查 | N1 `todo-sgb-guided-messages-filemap-json-longcmd-20261203` |
| LOCAL_COMMITS_NOT_SUPERSEDED | 7 | realign 不能丟掉無法發布的本機 commit，守門拒絕（合法） | 既有 item 處理 | 既有 `todo-realign-main-tree-no-discard-for-unpublishable-local-commits-20261126`、`todo-git-fix-realign-accept-backed-up-and-longpath-20261128` |
| BUNDLE_NOT_CREATED | 5 | bundle 沒建出，成因待調查 | 新 item 處理 | N2 `todo-sgb-sync-gate-refusals-diverged-nas-upstream-no-guidance-20261203` |
| SSH_UNREACHABLE | 4 | NAS 連不上，環境問題；紀錄層 | 既有 item 處理 | 既有 `todo-sgb-git-queue-sheet-20261118` |
| NOT_FOUND | 4 | 指定對象不存在，成因待調查 | 新 item 處理 | N2 `todo-sgb-sync-gate-refusals-diverged-nas-upstream-no-guidance-20261203` |
| CHECKOUT_B_FAILED | 3 | checkout -b 失敗，成因待調查 | 新 item 處理 | N2 `todo-sgb-sync-gate-refusals-diverged-nas-upstream-no-guidance-20261203` |
| RECLAIM_FOREIGN_CHANGES | 2 | 回收時遇到別人的變更，守門拒絕 | 新 item 處理 | N2 `todo-sgb-sync-gate-refusals-diverged-nas-upstream-no-guidance-20261203` |
| UPLOAD_BASE_BEHIND | 2 | 上傳基底落後，守門拒絕 | 新 item 處理 | N2 `todo-sgb-sync-gate-refusals-diverged-nas-upstream-no-guidance-20261203` |
| BRANCH_NOT_ARCHIVED | 2 | 分支沒封存，成因待調查 | 新 item 處理 | N2 `todo-sgb-sync-gate-refusals-diverged-nas-upstream-no-guidance-20261203` |
| CONFIRM_REQUIRED | 2 | 預期拒絕：破壞性動作要求確認（測試流量） | 只記錄，不處理 | 本表（預期行為） |
| NOT_A_FILE | 2 | 指定對象不是檔案，成因待調查 | 新 item 處理 | N2 `todo-sgb-sync-gate-refusals-diverged-nas-upstream-no-guidance-20261203` |
| 單筆碼（9 種各 1：NOCODE-OK 2 列、DIRTY_WORKTREE_AFTER_UPLOAD、DIVERGED_DIRTY_NO_UPLOAD、MERGE_BLOCKED_BY_OTHER_SESSION_DIRTY、REBASE_CONFLICT_ABORTED、GSWF_VERIFY、UNPUBLISHED_LOCAL_COMMITS、WRAPPER_CRITERION） | 9 | NOCODE-OK 為結果 OK 但寫表失敗（紀錄層）；GSWF_VERIFY、WRAPPER_CRITERION 為預期拒絕（測試流量）；其餘為守門拒絕 | OK 寫表失敗併既有 item；預期拒絕只記錄；守門拒絕併新 item | 既有 `todo-sgb-git-queue-sheet-20261118`；N2 `todo-sgb-sync-gate-refusals-diverged-nas-upstream-no-guidance-20261203` |
| 合計 | 530 | | | |

### initiative 檢查（每個方法一行）

- initiative: 修 -LocalFile not found 訊息（未展開 bash 變數加引導） | General rule: 先對現行 backend 實際重放該情境確認碼與訊息（PRECONDITION_REFUSED、無提示），再讀 2012／2062／2516 行確認三處一致；不加封堵，只在路徑含 `${`、`$(` 時附範例，普通路徑碼與 exit 不變 | Pre-closeout: 沒有只記錄的阻礙；重放原情境確認提示出現（label `replay-original-fails`）
- initiative: 修 sync-local-clone 缺 -LocalRepo／-Commit 與 bundle-branch -BranchName 格式訊息 | General rule: 重放確認缺 -LocalRepo 實為 ACTION_FAILED（因訊息未命中 ARGUMENT_INVALID 規則），改用 required 字樣即可，不改碼表也不封堵 | Pre-closeout: 無遺留阻礙；重放驗證
- initiative: 去處 N1（FileMapFile、JSON、local 欄、非法路徑、ssh.exe 命令列過長） | General rule: 已逐一查出程式位置並查過既有 item 無覆蓋（命令列過長只有已封存 item）；本輪範圍外，開新 item 並登記 STATE.md | Pre-closeout: 有去處，不是略過
- initiative: 去處 N2（同步守門拒絕各碼） | General rule: 已查既有 item 無 live 覆蓋；成因需逐碼讀程式與列細節，本輪不修，開新 item 並登記 STATE.md | Pre-closeout: 有去處，不是略過
- initiative: 去處既有 item（UPLOAD_BASE_STALE、DIRTY_WORKTREE、NOISE_REFUSED、BASELINE_REFUSED、LOCAL_COMMITS_NOT_SUPERSEDED、BRANCH_NOT_SYNCED、紀錄層） | General rule: 逐一用 Test-Path 確認檔案存在（label `dest-exists`），並比對各 item 的現況描述與該碼相符 | Pre-closeout: 全部有既有去處
- initiative: UPSTREAM_TIP_UNVERIFIABLE（13 列） | General rule: 調查：逐列看結果欄只有碼，沒有說明哪個上游、下一步；不能在本輪修的原因：成因分散在同步守門的多個分支，需逐碼讀程式，超出本輪「訊息引導」範圍；建議：在守門訊息附「怎麼確認上游尖端、下一步動作」；去處 N2 `todo-sgb-sync-gate-refusals-diverged-nas-upstream-no-guidance-20261203` | Pre-closeout: 有去處，不是略過，且不用封堵，只加引導
- initiative: NAS_NOT_PUSHED_TO_UPSTREAM（11 列） | General rule: 調查：守門拒絕合法，結果欄沒說先做哪個動作把 NAS 推上去；不能在本輪修的原因：同上，需逐碼讀程式與列細節；建議：訊息列出要先跑的動作；去處 N2 `todo-sgb-sync-gate-refusals-diverged-nas-upstream-no-guidance-20261203` | Pre-closeout: 有去處，不是略過，且不用封堵，只加引導
- initiative: MAIN_TREE_NOT_FAST_FORWARDED（10 列） | General rule: 調查：主樹無法快轉，結果欄沒說是誰的 commit 擋住；不能在本輪修的原因：同上；建議：訊息附擋住的 commit 與可用動作；去處 N2 `todo-sgb-sync-gate-refusals-diverged-nas-upstream-no-guidance-20261203` | Pre-closeout: 有去處，不是略過，且不用封堵，只加引導
- initiative: DIVERGED_DIRTY_WORKTREE（19 列）與 DIVERGED_REBASE_CONFLICT（17 列） | General rule: 調查：兩碼都是分歧後守門拒絕，結果沒有下一步；不能在本輪修的原因：同上，且 rebase 衝突需看衝突檔；建議：訊息附 realign／備份分支的指引；去處 N2 `todo-sgb-sync-gate-refusals-diverged-nas-upstream-no-guidance-20261203` | Pre-closeout: 有去處，不是略過，且不用封堵，只加引導
- initiative: BUNDLE_NOT_CREATED（5 列）、NOT_FOUND（4 列）、CHECKOUT_B_FAILED（3 列） | General rule: 調查：列細節只有碼，成因待查；不能在本輪修的原因：需重放才能知道成因，本輪沒有可重放的樣本；建議：先在 N2 補成因，再決定訊息；去處 N2 `todo-sgb-sync-gate-refusals-diverged-nas-upstream-no-guidance-20261203` | Pre-closeout: 有去處，不是略過，且不用封堵，只加引導
- initiative: RECLAIM_FOREIGN_CHANGES（2 列）、UPLOAD_BASE_BEHIND（2 列）、BRANCH_NOT_ARCHIVED（2 列）、NOT_A_FILE（2 列） | General rule: 調查：各 2 列，守門拒絕或成因待查；不能在本輪修的原因：樣本太少，本輪只能歸類；建議：併 N2 逐碼處理；去處 N2 `todo-sgb-sync-gate-refusals-diverged-nas-upstream-no-guidance-20261203` | Pre-closeout: 有去處，不是略過，且不用封堵，只加引導
- initiative: 單筆碼（DIRTY_WORKTREE_AFTER_UPLOAD、DIVERGED_DIRTY_NO_UPLOAD、MERGE_BLOCKED_BY_OTHER_SESSION_DIRTY、REBASE_CONFLICT_ABORTED、UNPUBLISHED_LOCAL_COMMITS） | General rule: 調查：各 1 列，都是守門拒絕；不能在本輪修的原因：樣本只有 1 列；建議：併 N2；去處 N2 `todo-sgb-sync-gate-refusals-diverged-nas-upstream-no-guidance-20261203` | Pre-closeout: 有去處，不是略過，且不用封堵，只加引導
- initiative: CONFIRM_REQUIRED（2 列）、GSWF_VERIFY、WRAPPER_CRITERION | General rule: 調查：測試流量中的預期拒絕：破壞性動作要求確認、測試刻意觸發；不能在本輪修的原因：這是預期行為，沒有要修的缺陷；建議：只記錄；使用者要求不再出現時，改在測試流量端別寫進正式佇列表 | Pre-closeout: 有去處，不是略過，且不用封堵，只加引導
- initiative: NOCODE-SHEET_DOWN（29 列）、NOCODE-OTHER（22 列）、NOCODE-OK（2 列） | General rule: 調查：動作結果其實是 OK 或 PARTIAL，是寫排隊表失敗使列內含 FAIL 字樣；不能在本輪修的原因：屬紀錄層，與 backend 動作成敗無關，修在排隊表寫入；建議：併既有 `todo-sgb-git-queue-sheet-20261118`、`todo-sgb-git-queue-fail-detail-20261119` | Pre-closeout: 有去處，不是略過，且不用封堵，只加引導
- initiative: SSH_FAILED（7 列）、SSH_UNREACHABLE（4 列） | General rule: 調查：ssh 層失敗與 NAS 連不上，環境問題；不能在本輪修的原因：連線問題不在 backend 訊息範圍；建議：SSH_FAILED 併 N1 調查，SSH_UNREACHABLE 併既有 `todo-sgb-git-queue-sheet-20261118` | Pre-closeout: 有去處，不是略過，且不用封堵，只加引導

## check-references 逐檔複查（v2.39.0 只改訊息文字，不改 action、參數、錯誤碼、退出碼；引用處語意不變）
reviewed: commands/auto-project-run.md | still holds: yes
reviewed: commands/close-check-rumi.md | still holds: yes
reviewed: commands/memory-consolidate.md | still holds: yes
reviewed: commands/permissions-organize.md | still holds: yes
reviewed: commands/sgb-spec-gate.md | still holds: yes
reviewed: project/close-check-rumi/items/README.md | still holds: yes
reviewed: project/close-check-rumi/README.md | still holds: yes
reviewed: project/space-install/items/README.md | still holds: yes
reviewed: project/space-install/README.md | still holds: yes
reviewed: project/synology-agent-script-maintain/delegate/todo-backend-lacks-nas-command-exec-action-split/ctx/items/README.md | still holds: yes
reviewed: project/synology-agent-script-maintain/delegate/todo-backend-lacks-nas-command-exec-action-split/ctx/README.md | still holds: yes
reviewed: project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116-split/ctx/items/README.md | still holds: yes
reviewed: project/synology-agent-script-maintain/delegate/todo-git-sync-upload-ahead-dirty-worktree-no-verified-20261116-split/ctx/README.md | still holds: yes
reviewed: project/synology-agent-script-maintain/delegate/todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120-split-1/ctx/README.md | still holds: yes
reviewed: project/synology-agent-script-maintain/delegate/todo-git-sync-wrapper-failures-not-in-queue-sheet-20261120-split-2/ctx/README.md | still holds: yes
reviewed: project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-1/ctx/items/README.md | still holds: yes
reviewed: project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-1/ctx/README.md | still holds: yes
reviewed: project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-2/ctx/items/README.md | still holds: yes
reviewed: project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-2/ctx/README.md | still holds: yes
reviewed: project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-3/ctx/items/README.md | still holds: yes
reviewed: project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-3/ctx/README.md | still holds: yes
reviewed: project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-4/ctx/items/README.md | still holds: yes
reviewed: project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-4/ctx/README.md | still holds: yes
reviewed: project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-5/ctx/items/README.md | still holds: yes
reviewed: project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-5/ctx/README.md | still holds: yes
reviewed: project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-6/ctx/items/README.md | still holds: yes
reviewed: project/synology-agent-script-maintain/delegate/todo-permission-lifecycle-audit-merged-source-20260925-split-6/ctx/README.md | still holds: yes
reviewed: project/synology-agent-script-maintain/delegate/todo-permissions-organize-uncheckable-command-prompts-20261014-split-1/ctx/README.md | still holds: yes
reviewed: project/synology-agent-script-maintain/delegate/todo-permissions-organize-uncheckable-command-prompts-20261014-split-2/ctx/README.md | still holds: yes
reviewed: project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-1/ctx/README.md | still holds: yes
reviewed: project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-2/ctx/README.md | still holds: yes
reviewed: project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-3/ctx/README.md | still holds: yes
reviewed: project/synology-agent-script-maintain/delegate/todo-sgb-spec-gate-regression-guard-20261021-split-4/ctx/README.md | still holds: yes
reviewed: project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split/ctx/items/README.md | still holds: yes
reviewed: project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split/ctx/README.md | still holds: yes
reviewed: project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split-2/ctx/items/README.md | still holds: yes
reviewed: project/synology-agent-script-maintain/delegate/todo-todo-long-term-003-8items-20260907-split-2/ctx/README.md | still holds: yes
reviewed: project/synology-agent-script-maintain/items/README.md | still holds: yes
reviewed: project/synology-agent-script-maintain/README.md | still holds: yes
reviewed: project/todo-report/items/README.md | still holds: yes
reviewed: project/todo-report/README.md | still holds: yes
reviewed: README.md | still holds: yes
reviewed: skill/auto-project-run/README.md | still holds: yes
reviewed: skill/auto-project-run/SKILL.md | still holds: yes
reviewed: skill/close-check-rumi-scan/README.md | still holds: yes
reviewed: skill/close-check-rumi-scan/SKILL.md | still holds: yes
reviewed: skill/git-fix/SKILL.md | still holds: yes
reviewed: skill/permission-lifecycle/archive/v1.1.0/README.md | still holds: yes
reviewed: skill/permission-lifecycle/archive/v1.2.0/README.md | still holds: yes
reviewed: skill/permission-lifecycle/archive/v1.2.1/README.md | still holds: yes
reviewed: skill/permission-lifecycle/archive/v1.3.0/README.md | still holds: yes
reviewed: skill/permission-lifecycle/archive/v1.6.2/README.md | still holds: yes
reviewed: skill/permission-lifecycle/archive/v1.6.2/SKILL.md | still holds: yes
reviewed: skill/permission-lifecycle/archive/v1.7.0/README.md | still holds: yes
reviewed: skill/permission-lifecycle/archive/v1.7.0/SKILL.md | still holds: yes
reviewed: skill/permission-lifecycle/README.md | still holds: yes
reviewed: skill/permission-lifecycle/SKILL.md | still holds: yes
reviewed: skill/synology-agent-script/README.md | still holds: yes
reviewed: skill/synology-agent-script/SKILL.md | still holds: yes
reviewed: skill/synology-git-backend/README.md | still holds: yes
reviewed: skill/synology-git-backend/SKILL.md | still holds: yes
