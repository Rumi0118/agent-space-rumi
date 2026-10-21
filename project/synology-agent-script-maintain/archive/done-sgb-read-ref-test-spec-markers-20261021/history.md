<!-- superseded Contract v1 (review round 1: Q3 no -> criteria 6 and 9 trimmed to outcomes) -->
## Contract

來源：2026-10-21 `/project-run` 派工原文（逐字見對照表）＋本 item 前文＋核心文件 `../../Synology-git-backend-SPEC.md` 第 8 節、`skill/synology-git-backend/SKILL.md` 的「SPEC gate (/sgb-spec-gate)」段。範圍判定：既有專案 `synology-agent-script-maintain`，one-shot；Tier 1（共用治理資產 `skill/synology-git-backend`，只動一個測試檔與基準檔）。起點 commit：`37fcd4a`（本機 clone HEAD，等於 origin v2.21.0；工作樹有他 session 的 WIP，本項只動、只 commit 自己的檔案）。item 舊描述只提類別 6 與 `C13-categories 6`；以 SPEC 第 8 節與 gate 規則為準：類別依測試實際驗的行為判斷，基準檔刪除的行等於「標記加上後 gate 不再報的 SUBJECT」。

**要處理的機制**：gate 帶基準檔就是「只減不增」的棘輪，v2.20.0 帶進的 NEW 讓它恆紅、失去訊號。本項不新增任何機制或規則，只讓既有棘輪回到有訊號的狀態（criteria 4、5），並記錄 NEW 是怎麼進來的（criterion 10）。

**目標與產出**：(1) `skill/synology-git-backend/tests/read-ref.tests.ps1` 帶上 SPEC 第 8 節標記；(2) `tests/spec-gate/baseline-subjects.txt` 只少掉因此不再發生的行；(3) 本 item 內的 Baseline、RED／GREEN 證據、Session Log；(4) `STATE.md` 有本項的索引列。

**驗收標準（Acceptance Criteria）**：

1. 【標記】`tests/read-ref.tests.ps1` 含行首的 `# Mode: Live`、`# SPEC-8.1`、`# SPEC-8.6` 三行（gate 的正規式 `^#\s*Mode:\s*(Offline|Live)`、`^#\s*SPEC-8\.([1-8])` 能匹配）。判斷題：類別與模式依該檔實際行為，yes 條件＝看 `tests/read-ref.tests.ps1` 本體，(a) 它經 `ssh` 在 NAS 的 `/tmp` 建拋棄式 repo 實跑（故 Live）；(b) 步驟 RR1、RR2 驗「主工作樹落後且 peer 有 dirty 檔使 merge-ff 被拒、過期 baseline 的寫入被拒」（SPEC 第 8 節第 6 類：baseline 過期、併發）；(c) 步驟 RR3、RR4 驗「指定 ref 讀取與 scoped 寫入時，主工作樹 HEAD 與 dirty 檔狀態不變」（第 1 類：正常 scoped publish 與範圍外 dirty files）；三者各有對應步驟＝yes。證據：該檔 RR1 到 RR4 區段與 gate 輸出無 `C13-test-markers read-ref.tests.ps1`。
2. 【只加註解】`git diff <起點 commit> -- skill/synology-git-backend/tests/read-ref.tests.ps1` 無任何被刪除的行，且每個新增行都以 `#` 開頭；檔案仍可被 PowerShell 解析（`[System.Management.Automation.Language.Parser]::ParseFile` 回報 0 個錯誤）。證據：diff 輸出與解析輸出，記於本 item。
3. 【基準檔只減不增】`git diff <起點 commit> -- skill/synology-git-backend/tests/spec-gate/baseline-subjects.txt` 無任何新增行，被刪除的行恰為 `C13-categories 1` 與 `C13-categories 6` 兩行；檔案仍為純 ASCII。證據：diff 輸出與 ASCII 檢查輸出，記於本 item。
4. 【守門回到有訊號】`check-sgb-spec.ps1 -SpecPath <SPEC> -BaselineFile tests/spec-gate/baseline-subjects.txt` 對含本項改動的樹：exit 1，輸出不含任何 `NEW` 或 `STALE` 行，且彙總行含 `new=0 stale=0`（`mismatches` 的值不設驗收值，只以 gate 實跑輸出為準）。證據：本 item `## RED-GREEN 證據` 標題下的完整 gate 輸出與 exit code。
5. 【強制路徑 GREEN】`run-self-tests.ps1 -AssetPath skill/synology-git-backend` 的逐測試輸出中，`synology-git-backend-spec-gate-no-new` 為 `GREEN`；`## Baseline` 記錄中 GREEN 的測試全部仍 GREEN；本次的 RED 名稱集合是 `## Baseline` RED 名稱集合的子集（無本項新造成的 RED）。證據：`## Baseline` 與 `## RED-GREEN 證據` 的逐行 `GREEN|RED <test>` 輸出。
6. 【既有 skill 規則仍成立】`synology-git-backend` 的 `SKILL.md`、`README.md` 本項零變更（`git diff <起點 commit> -- skill/synology-git-backend/SKILL.md skill/synology-git-backend/README.md` 為空）；`tests/check-version-and-publish-scope.tests.ps1` 與 `tests/check-asset-shape.tests.ps1` 各首行 `[PASS]` 且 exit 0；`check-references.ps1` 對本項動過的路徑所列每個關聯檔，item 內各有一行「重讀、結論」。證據：diff、測試輸出、`## 總檢查前的記錄`。
7. 【不碰的範圍】本項各 commit 的檔案清單（`git show --name-only <hash>`）只含：`skill/synology-git-backend/tests/read-ref.tests.ps1`、`skill/synology-git-backend/tests/spec-gate/baseline-subjects.txt`、本專案 `items/` 下本項（含資料夾轉換）、`STATE.md`、`archive/`；不含 `synology-git-backend.ps1`、`hooks/`、`tests/spec-gate/check-sgb-spec.ps1`、`SPEC.md`、其他 skill 目錄與三個他 repo；他 session 的 WIP 不入 commit。證據：各 commit 的 `git show --name-only` 輸出，hash 記於 Session Log。
8. 【索引列】`STATE.md` 有本項的索引列，`check-state-items-consistency.ps1 -ProjectPath <專案根>` 的輸出中沒有名指本項的 `ORPHANED`／`DANGLING` 行（他 session 既有的行不算，已記於 `## Baseline`）。證據：該腳本輸出，記於本 item。
9. 【誠信】寫 target 檔（`read-ref.tests.ps1`、`baseline-subjects.txt`）只用 Edit／Write；不使用強制旗標（`-Force` 等）當解法；發布走 `synology-git-backend` 並顯式傳 `-RemoteHost -Port -SshUser -SshKey -RemoteRoot`，Session Log 逐字附完整指令列；不請使用者允許任何違規、全程不問使用者。yes 條件：Session Log 中沒有任何一筆顯示違反上述任一點。
10. 【機制紀錄】Session Log 有一筆標題含「機制」的條目，寫明：本 NEW 如何進來（v2.20.0 帶進 `read-ref.tests.ps1`、v2.21.0 在 gate exit 3 下發布）、既有棘輪為什麼沒擋住（只在 `run-self-tests.ps1` 強制，不阻擋發布），並指向已追蹤此缺口的 [[todo-sgb-spec-gate-regression-guard-20261021]] 的 2026-10-21 第 5 輪追加，或給出新立 item 的連結（二擇一，各有連結＝yes）；不在本項新增規則。
11. 【總檢查】`check-contract-ready.ps1`、`check-references.ps1`、`check-gate-ready.ps1`（exit 0）與 `check-state-items-consistency.ps1` 的輸出記於 item；新開、未參與的 agent 經 `[[gate]]` 逐條驗證本 Contract 全部標準並附 evidence。證據：`## 總檢查前的記錄` 與 Session Log 的總檢查條目。

**收尾後驗證（不列入總檢查）**：發布後 `verify-published` 確認本項 commit 在 NAS 並與 upstream 一致；`done-` 改名、`STATE.md` 列移到已完成、封存；發布後對 NAS 副本（先 `git fetch` 的 origin/master 樹）重跑 gate 帶基準檔（exit 1、無 NEW／STALE）並把結果附記進 item。

**使用者原文對照表**：

| # | verbatim sentence | pointer |
|---|---|---|
| R1 | /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-read-ref-test-spec-markers-20261021.md | 1 to 11 |
| R2 | 處理這一項：讓 /home/jenkins/agent-space-rumi/skill/synology-git-backend/tests/read-ref.tests.ps1 符合 SPEC §8 測試標記要求（`# Mode:` 與 `# SPEC-8.<n>`，類別依它實際驗的行為判斷） | 1, 2 |
| R3 | 依「基準檔只減不增」只刪除因此不再發生的 `tests/spec-gate/baseline-subjects.txt` 行 | 3 |
| R4 | 使 `check-sgb-spec.ps1 -BaselineFile tests/spec-gate/baseline-subjects.txt` 對最新 backend（v2.21.0 或之後）回到 new=0、stale=0（exit 1），`run-self-tests.ps1` 的 `synology-git-backend-spec-gate-no-new` 轉 GREEN | 4, 5 |
| R5 | 本項在 STATE.md 沒有索引列（ORPHANED），收尾時補列 | 8 |
| R6 | 核心運作文件：/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/Synology-git-backend-SPEC.md 與 /home/jenkins/agent-space-rumi/skill/synology-git-backend/SKILL.md 的「SPEC gate (/sgb-spec-gate)」段，item 舊描述與它衝突時以它為準 | 1, 3, 6 |
| R7 | 選這項的原因：v2.21.0 在 gate exit 3 的狀態下發布，守門目前恆紅、下一筆新違規不會改變任何狀態（見 /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-spec-gate-regression-guard-20261021/item.md 2026-10-21 第 5 輪追加）；本項修完守門才重新有訊號，也解鎖 regression-guard 項的收尾；範圍只有一個測試檔加基準檔一行，驗證方式明確（gate exit code 與 self-test 結果） | 4, 5, 7, 10; regression-guard 項的收尾本身 out of scope（另一個 item 自己的 run，不在本項） |
| R8 | 記得我們的處理原則 | 9 |
| R9 | 而且我們要處理機制而不是直接處理問題 | 4, 5, 10 |
| R10 | project-run 預期就是 agent 可以互相協助補足各自盲點 | 11 |
| R11 | 不需要使用者介入可以產出符合要求的成果 | 9 |
| R12 | 不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩 | 4 to 6 |

<!-- superseded Contract v2 (review round 2: Q3 no -> ParseFile and ASCII checks dropped from criteria 2, 3) -->
## Contract

來源：2026-10-21 `/project-run` 派工原文（逐字見對照表）＋本 item 前文＋核心文件 `../../Synology-git-backend-SPEC.md` 第 8 節、`skill/synology-git-backend/SKILL.md` 的「SPEC gate (/sgb-spec-gate)」段。範圍判定：既有專案 `synology-agent-script-maintain`，one-shot；Tier 1（共用治理資產 `skill/synology-git-backend`，只動一個測試檔與基準檔）。起點 commit：`37fcd4a`（本機 clone HEAD，等於 origin v2.21.0；工作樹有他 session 的 WIP，本項只動、只 commit 自己的檔案）。item 舊描述只提類別 6 與 `C13-categories 6`；以 SPEC 第 8 節與 gate 規則為準：類別依測試實際驗的行為判斷，基準檔刪除的行等於「標記加上後 gate 不再報的 SUBJECT」。

**要處理的機制**：gate 帶基準檔就是「只減不增」的棘輪，v2.20.0 帶進的 NEW 讓它恆紅、失去訊號。本項不新增任何機制或規則，只讓既有棘輪回到有訊號的狀態（criteria 4、5），並記錄 NEW 是怎麼進來的（criterion 10）。

**目標與產出**：(1) `skill/synology-git-backend/tests/read-ref.tests.ps1` 帶上 SPEC 第 8 節標記；(2) `tests/spec-gate/baseline-subjects.txt` 只少掉因此不再發生的行；(3) 本 item 內的 Baseline、RED／GREEN 證據、Session Log；(4) `STATE.md` 有本項的索引列。

**驗收標準（Acceptance Criteria）**：

1. 【標記】`tests/read-ref.tests.ps1` 含行首的 `# Mode: Live`、`# SPEC-8.1`、`# SPEC-8.6` 三行（gate 的正規式 `^#\s*Mode:\s*(Offline|Live)`、`^#\s*SPEC-8\.([1-8])` 能匹配）。判斷題：類別與模式依該檔實際行為，yes 條件＝看 `tests/read-ref.tests.ps1` 本體，(a) 它經 `ssh` 在 NAS 的 `/tmp` 建拋棄式 repo 實跑（故 Live）；(b) 步驟 RR1、RR2 驗「主工作樹落後且 peer 有 dirty 檔使 merge-ff 被拒、過期 baseline 的寫入被拒」（SPEC 第 8 節第 6 類：baseline 過期、併發）；(c) 步驟 RR3、RR4 驗「指定 ref 讀取與 scoped 寫入時，主工作樹 HEAD 與 dirty 檔狀態不變」（第 1 類：正常 scoped publish 與範圍外 dirty files）；三者各有對應步驟＝yes。證據：該檔 RR1 到 RR4 區段與 gate 輸出無 `C13-test-markers read-ref.tests.ps1`。
2. 【只加註解】`git diff <起點 commit> -- skill/synology-git-backend/tests/read-ref.tests.ps1` 無任何被刪除的行，且每個新增行都以 `#` 開頭；檔案仍可被 PowerShell 解析（`[System.Management.Automation.Language.Parser]::ParseFile` 回報 0 個錯誤）。證據：diff 輸出與解析輸出，記於本 item。
3. 【基準檔只減不增】`git diff <起點 commit> -- skill/synology-git-backend/tests/spec-gate/baseline-subjects.txt` 無任何新增行，被刪除的行恰為 `C13-categories 1` 與 `C13-categories 6` 兩行；檔案仍為純 ASCII。證據：diff 輸出與 ASCII 檢查輸出，記於本 item。
4. 【守門回到有訊號】`check-sgb-spec.ps1 -SpecPath <SPEC> -BaselineFile tests/spec-gate/baseline-subjects.txt` 對含本項改動的樹：exit 1，輸出不含任何 `NEW` 或 `STALE` 行，且彙總行含 `new=0 stale=0`（`mismatches` 的值不設驗收值，只以 gate 實跑輸出為準）。證據：本 item `## RED-GREEN 證據` 標題下的完整 gate 輸出與 exit code。
5. 【強制路徑 GREEN】`run-self-tests.ps1 -AssetPath skill/synology-git-backend` 的逐測試輸出中，`synology-git-backend-spec-gate-no-new` 為 `GREEN`；`## Baseline` 記錄中 GREEN 的測試全部仍 GREEN；本次的 RED 名稱集合是 `## Baseline` RED 名稱集合的子集（無本項新造成的 RED）。證據：`## Baseline` 與 `## RED-GREEN 證據` 的逐行 `GREEN|RED <test>` 輸出。
6. 【規格文件不被改動】`synology-git-backend` 的 `SKILL.md`、`README.md` 與 `Synology-git-backend-SPEC.md` 本項零變更（`git diff <起點 commit> -- skill/synology-git-backend/SKILL.md skill/synology-git-backend/README.md project/synology-agent-script-maintain/Synology-git-backend-SPEC.md` 為空）。證據：該 diff 輸出，記於本 item。
7. 【不碰的範圍】本項各 commit 的檔案清單（`git show --name-only <hash>`）只含：`skill/synology-git-backend/tests/read-ref.tests.ps1`、`skill/synology-git-backend/tests/spec-gate/baseline-subjects.txt`、本專案 `items/` 下本項（含資料夾轉換）、`STATE.md`、`archive/`；不含 `synology-git-backend.ps1`、`hooks/`、`tests/spec-gate/check-sgb-spec.ps1`、`SPEC.md`、其他 skill 目錄與三個他 repo；他 session 的 WIP 不入 commit。證據：各 commit 的 `git show --name-only` 輸出，hash 記於 Session Log。
8. 【索引列】`STATE.md` 有本項的索引列，`check-state-items-consistency.ps1 -ProjectPath <專案根>` 的輸出中沒有名指本項的 `ORPHANED`／`DANGLING` 行（他 session 既有的行不算，已記於 `## Baseline`）。證據：該腳本輸出，記於本 item。
9. 【處理原則】本項沒有繞過任何既有規則（沒有以強制旗標或另一條通道取代正規發布），發布只經 `synology-git-backend`，且全程不請使用者允許任何違規、不問使用者。yes 條件：Session Log 沒有任何一筆顯示上述任一點被違反，且發布紀錄各附所用指令。
10. 【機制紀錄】Session Log 有一筆標題含「機制」的條目，寫明：本 NEW 如何進來（v2.20.0 帶進 `read-ref.tests.ps1`、v2.21.0 在 gate exit 3 下發布）、既有棘輪為什麼沒擋住（只在 `run-self-tests.ps1` 強制，不阻擋發布），並指向已追蹤此缺口的 [[todo-sgb-spec-gate-regression-guard-20261021]] 的 2026-10-21 第 5 輪追加，或給出新立 item 的連結（二擇一，各有連結＝yes）；不在本項新增規則。
11. 【總檢查】`check-contract-ready.ps1`、`check-references.ps1`、`check-gate-ready.ps1`（exit 0）與 `check-state-items-consistency.ps1` 的輸出記於 item；新開、未參與的 agent 經 `[[gate]]` 逐條驗證本 Contract 全部標準並附 evidence。證據：`## 總檢查前的記錄` 與 Session Log 的總檢查條目。

**收尾後驗證（不列入總檢查）**：發布後 `verify-published` 確認本項 commit 在 NAS 並與 upstream 一致；`done-` 改名、`STATE.md` 列移到已完成、封存；發布後對 NAS 副本（先 `git fetch` 的 origin/master 樹）重跑 gate 帶基準檔（exit 1、無 NEW／STALE）並把結果附記進 item。

**使用者原文對照表**：

| # | verbatim sentence | pointer |
|---|---|---|
| R1 | /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-read-ref-test-spec-markers-20261021.md | 1 to 11 |
| R2 | 處理這一項：讓 /home/jenkins/agent-space-rumi/skill/synology-git-backend/tests/read-ref.tests.ps1 符合 SPEC §8 測試標記要求（`# Mode:` 與 `# SPEC-8.<n>`，類別依它實際驗的行為判斷） | 1, 2 |
| R3 | 依「基準檔只減不增」只刪除因此不再發生的 `tests/spec-gate/baseline-subjects.txt` 行 | 3 |
| R4 | 使 `check-sgb-spec.ps1 -BaselineFile tests/spec-gate/baseline-subjects.txt` 對最新 backend（v2.21.0 或之後）回到 new=0、stale=0（exit 1），`run-self-tests.ps1` 的 `synology-git-backend-spec-gate-no-new` 轉 GREEN | 4, 5 |
| R5 | 本項在 STATE.md 沒有索引列（ORPHANED），收尾時補列 | 8 |
| R6 | 核心運作文件：/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/Synology-git-backend-SPEC.md 與 /home/jenkins/agent-space-rumi/skill/synology-git-backend/SKILL.md 的「SPEC gate (/sgb-spec-gate)」段，item 舊描述與它衝突時以它為準 | 1, 3, 6 |
| R7 | 選這項的原因：v2.21.0 在 gate exit 3 的狀態下發布，守門目前恆紅、下一筆新違規不會改變任何狀態（見 /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-spec-gate-regression-guard-20261021/item.md 2026-10-21 第 5 輪追加）；本項修完守門才重新有訊號，也解鎖 regression-guard 項的收尾；範圍只有一個測試檔加基準檔一行，驗證方式明確（gate exit code 與 self-test 結果） | 4, 5, 7, 10; regression-guard 項的收尾本身 out of scope（另一個 item 自己的 run，不在本項） |
| R8 | 記得我們的處理原則 | 9 |
| R9 | 而且我們要處理機制而不是直接處理問題 | 4, 5, 10 |
| R10 | project-run 預期就是 agent 可以互相協助補足各自盲點 | 11 |
| R11 | 不需要使用者介入可以產出符合要求的成果 | 9 |
| R12 | 不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩 | 4, 5, 6（驗證用 gate 與強制路徑 self-test 兩個既有判定，不另加檢查） |



## 2026-10-21 Contract 修訂（gate-qa 第 2 輪 qa-15.7 no）：標準 7 被取代的舊版逐字

7. 【不碰的範圍】本項各 commit 的檔案清單（`git show --name-only <hash>`）只含：`skill/synology-git-backend/tests/read-ref.tests.ps1`、`skill/synology-git-backend/tests/spec-gate/baseline-subjects.txt`、本專案 `items/` 下本項（含資料夾轉換）、`STATE.md`、`archive/`；不含 `synology-git-backend.ps1`、`hooks/`、`tests/spec-gate/check-sgb-spec.ps1`、`SPEC.md`、其他 skill 目錄與三個他 repo；他 session 的 WIP 不入 commit。證據：各 commit 的 `git show --name-only` 輸出，hash 記於 Session Log。
