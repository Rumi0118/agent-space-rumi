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

1. 蒐集：本 item 的 `## FAIL 清單` 記有 tid=16 的讀取時間、資料列數、FAIL 列數與類別表；類別表每一列有失敗碼、筆數、根因、處置、去處，所有列的筆數加總等於 FAIL 列數（加總數字與 label `fail16-count` 輸出的數字逐一對照）；FAIL 列數用 `script/record-command.ps1` 重新對 `C:/tmp/apr/tid16.json` 計數（label `fail16-count`）並等於清單載明的數字。evidence：`## Session Log` label `fetch-tid16`、`fail16-count`。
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
| 5 | 用 synoagentcli 讀取試算表 16hxfbz5j4kWqgimnzrCbcQAGCzTOnHu 的分頁 tid=16，列出每一筆 FAIL（列號、內容、失敗原因） | 1 |
| 6 | 依失敗原因歸類，每類找出根本原因 | 1 |
| 7 | 針對機制提出修正方法，讓同類 FAIL 不再出現 | 3, 4, 5 |
| 8 | 不在本專案範疇的類別，移到負責的專案並在本項記下移往何處 | 11 |
| 9 | 每個方法都要先過 initiative 的檢查（SKILL 的 General rule 與 Pre-closeout self-check） | 2 |
| 10 | 卡住的地方要自己調查、補資料並解決，不能只記錄、分類或略過；真的解決不了，要寫明驗證了什麼、為什麼解決不了、建議怎麼做 | 2 |
| 11 | 修正後重跑原本會 FAIL 的情境，確認不再出現 | 5 |
| 12 | 本項列出 tid=16 全部 FAIL 與歸類，每一類都有已落地的修正（附 commit 或檔案路徑）或已移出的去處 | 1, 11 |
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

- 步驟: Contract 已過審；準備 run-mark start、baseline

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




















## Baseline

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
