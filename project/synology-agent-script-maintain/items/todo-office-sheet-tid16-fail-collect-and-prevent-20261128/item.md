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

## Baseline

## FAIL 清單
