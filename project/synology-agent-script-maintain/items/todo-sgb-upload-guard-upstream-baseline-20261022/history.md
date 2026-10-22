# Contract history (superseded, verbatim)

## Contract v1 (superseded after review round 1)

## Contract

來源：2026-10-22 `/project-run` 派工原文（逐字見對照表）＋NAS item `todo-sgb-whole-file-upload-overwrites-others-published-edits-20261022` 的 2026-10-22 補記＋核心文件 `../../Synology-git-backend-SPEC.md` 與 `CONTRACT-PLAN-EXECUTE-QA-SPEC.md`。範圍判定：既有專案 `synology-agent-script-maintain`，one-shot；Tier 1（共用治理資產 `skill/synology-git-backend` 與 `skill/synology-agent-script`）。起點 commit：`ee0446b`（origin/master）。NAS item 上文「要做」的上游比對在 `-TempWorktree` Phase 2 已存在，不照上文重做；本項補的是該比對被 Force 跳過、其他模式與包裝層沒有、基底只靠 sidecar 的缺口。

**要處理的機制**：「上傳內容以哪個基底編輯」沒有被帶進 backend，所以 backend 只能比對自己的 sidecar，Force 一帶就全跳過。機制修法：上傳動作（write、write-commit、push-files、sync-upload-ahead、archive）新增 `-BaseCommit <sha>`，呼叫端宣告編輯基底；backend 先 fetch 上游，若上游該檔自基底以來變了、且上傳內容不等於上游內容，就拒絕並印差異行；此檢查不被 `-Force` 跳過；已存在於上游的檔案在沒有 `-BaseCommit` 時拒絕（fail-closed，新檔不受限）。

**目標與產出**：(1) `upstream-baseline.ps1` 新增純函式 `Test-UploadBaseCurrent`（吃 RunGit scriptblock）；(2) `synology-git-backend.ps1` 的 `Assert-UploadBasedOnUpstream` 接到五個上傳 action，audit 行補 force、base、root；(3) 包裝層 `git-sync-upload-ahead` 傳 `-BaseCommit`；(4) tests/self 每條路徑先 RED 再 GREEN；(5) SKILL.md、README.md、SPEC 條款與版本；(6) 本 item 內查證紀錄、Baseline、RED-GREEN 證據；(7) `STATE.md` 索引列。

**驗收標準（Acceptance Criteria）**：

1. 【查證紀錄】本 item 的「查證紀錄」節有證據（audit log 行、v1.6.0 版本、hash 對照）與路徑 P1 到 P9 逐條判定，每條有「確認／無法排除／排除」加理由，並說明查不出唯一路徑；yes 條件＝看該節，P1 到 P9 各有判定與理由，且有一句說明無法由 log 證實 Force。
2. 【純函式】`skill/synology-git-backend/upstream-baseline.ps1` 有函式 `Test-UploadBaseCurrent`；`tests/self/upload-guard-behavior.ps1` 以本機 bare upstream 跑：上游自基底改動且上傳不等於上游→拒；上游未變→過；上傳等於上游→過；新檔→過；上游有該檔但無基底→拒。證據：`run-self-tests.ps1` 該測試 GREEN，且改動前（函式不存在）同一測試為 RED，RED 輸出記於 `## RED-GREEN 證據`。
3. 【五個上傳 action 都擋，Force 不能跳過】`tests/self/upload-guard-actions.ps1` 對 write、write-commit、push-files、sync-upload-ahead（含 `-TempWorktree`）、archive 各有一個「帶 `-Force`、`-BaseCommit` 為舊 commit、上游已改同一檔」的案例，預期非零退出且輸出含 `upload-guard` 與差異行，上游檔案不變。每個 action 改動前 RED（被覆蓋）、改動後 GREEN。證據：該測試逐案例輸出，記於 `## RED-GREEN 證據`。
4. 【fail-closed】同一測試含「檔案已在上游、無 `-BaseCommit`、帶 `-Force`」案例，預期拒絕；另含「新檔、無 `-BaseCommit`」案例，預期放行。證據：同上。
5. 【合法路徑不被誤擋】同一測試含「`-BaseCommit` 等於上游目前 commit」與「基底舊但上游該檔未變」案例，預期放行。證據：同上。
6. 【包裝層】`skill/synology-agent-script/tests/git-sync-upload-ahead.tests.ps1` 的 stub 記錄 `base_commit`，案例驗證 `git-sync-upload-ahead` 傳出的 `-BaseCommit` 等於呼叫端 HEAD 的上游基底（`merge-base origin/<branch> HEAD`），且 `tests/self/` 有對應檢查；改動前 RED、改動後 GREEN。證據：`run-self-tests.ps1 -AssetPath skill/synology-agent-script` 輸出。
7. 【較舊 backend 不能默默寫入】新 `-BaseCommit` 參數在舊 backend 會因未知參數而失敗（fail-closed）：`tests/self/upload-guard-static.ps1` 檢查包裝層一律傳 `-BaseCommit`、backend 的 param 區塊宣告它，且 SKILL.md、README.md 寫明「舊複製（含本機 v1.6.0）無法由 repo 強制，已記於 `todo-backend-v2130-other-deployment-copies-sync-20261007`」。證據：該測試 GREEN；該 item 有本次追加的 v1.6.0 證據。
8. 【audit】`-TempWorktree` 以外的上傳 action 也寫 audit 行，欄位含 force 與 base；測試驗證行格式。證據：`upload-guard-actions.ps1` 的 audit 案例。
9. 【文件與版本】backend 版本升到 v2.22.0、包裝層版本遞增；`Synology-git-backend-SPEC.md` 新增條款（上傳須宣告基底、Force 不跳過、舊複製的限制）；SKILL.md／README.md 寫明 `-BaseCommit` 用法與新發布配方；`/sgb-spec-gate` 帶基準檔 exit 1 且彙總 `new=0 stale=0`。證據：gate 完整輸出記於 `## RED-GREEN 證據`。
10. 【不退步】`run-self-tests.ps1` 對兩個 asset：`## Baseline` 中 GREEN 的測試全部仍 GREEN，本次 RED 名稱集合是 Baseline RED 名稱集合的子集。證據：`## Baseline` 與 `## RED-GREEN 證據` 的逐行輸出。
11. 【關聯檢查】`check-references.ps1` 對所有改動路徑的輸出記於 item，並逐檔確認語意仍成立；`check-gate-ready.ps1` exit 0；`check-state-items-consistency.ps1` 無名指本項的 `ORPHANED`／`DANGLING`。證據：`## 總檢查前的記錄`。
12. 【處理原則】本項沒有繞過任何既有規則，發布只經 `synology-git-backend`，不請使用者允許違規、不問使用者；不處理他 session 未提交檔案與 NAS 主樹；`todo-sgb-spec-gate-regression-guard-20261021` 不碰。yes 條件：Session Log 沒有違反紀錄，發布紀錄附指令。
13. 【機制紀錄與回寫】本 item 記明缺口原因（基底只靠 sidecar、Force 全跳過）；記憶中的發布配方（`feedback_agent_workspace_auto_commit_push.md`）更新為帶 `-BaseCommit`；origin NAS item 有一行完成紀錄連到本 item。此條為收尾後驗證，不列入總檢查。

**收尾後驗證（不列入總檢查）**：發布後 `verify-published` 確認本項 commit 在 NAS 與 upstream 一致；`done-` 改名、`STATE.md` 列移到已完成、封存；記憶配方更新；origin NAS item 寫一行完成紀錄再封存。

**使用者原文對照表**：

| # | verbatim sentence | pointer |
|---|---|---|
| R1 | /home/jenkins/agent-workspace/asset-maintain/project-running-maintain/items/todo-sgb-whole-file-upload-overwrites-others-published-edits-20261022.md | 1 to 13 |
| R2 | 處理這一項：讓 synology-git-backend 任何上傳路徑都不能以舊基底整檔覆蓋上游已發布的改動 | 3, 4, 5, 6 |
| R3 | 以 item 文末 2026-10-22 補記為準——上文「要做」的上游比對在 sync-upload-ahead -TempWorktree 已存在，不可照上文重做 | 2, 3（只補缺口，TempWorktree 既有比對保留） |
| R4 | 第一步先查證 agent-framework c8efb91（parent d8c4bd8，把 skills/project-run/SKILL.md 蓋回 cb49748 時的內容）是哪條路徑產生的：沒用暫存 worktree 模式、用了跳過 baseline 檢查的強制參數、該機器安裝的 backend 版本較舊、或不經 backend 由本機 clone 直接 push | 1 |
| R5 | 查證要有實際證據（audit log、版本、可重現的步驟），查不出來就如實記錄並列出每條可能路徑 | 1, 3 |
| R6 | 接著對每條確認或無法排除的路徑補防護（例如所有模式的 baseline 都對剛 fetch 的上游比對、較舊版本的 backend 拒絕執行寫入） | 2, 3, 4, 5, 6, 7, 8 |
| R7 | 每條都要有 tests/self 先重現 RED 再轉 GREEN | 2, 3, 6 |
| R8 | 核心運作文件：agent-space-rumi synology-git-backend 的 Synology-git-backend-SPEC.md（改完跑 /sgb-spec-gate）與 /home/jenkins/agent-workspace/asset-maintain/project-running-maintain/CONTRACT-PLAN-EXECUTE-QA-SPEC.md，item 舊描述與它們衝突時以它們為準 | 9, 11 |
| R9 | 選這項的原因：todo-contract-review-loop-no-stop-rule-20261021 的成品發布後被另一 session 整檔上傳悄悄蓋回，git 層沒有衝突、verify-published 也通過，只能靠人看到才發現；任何多 session 共用的檔案都可能再發生 | 3（上傳當下就拒，不靠人看到）；說明性，無獨立驗收 |
| R10 | 執行位置：這是 synology-git-backend 的缺口，依慣例在 agent-space-rumi project/synology-agent-script-maintain 建立對應 item 並在那裡處理，完成後回本 item 寫一行完成紀錄連過去再封存 | 11, 13 |
| R11 | NAS 讀寫一律走 synology-git-backend，卡在工具缺口就記 item 或以 BLOCKED 結束；不可處理或改動 NAS 主樹與本機 clone 上別的 session 未提交的檔案 | 12 |
| R12 | todo-sgb-spec-gate-regression-guard-20261021 的接手不在本項範圍 | 範圍外（另一 item 自己的 run） |
| R13 | 記得我們的處理原則 | 12 |
| R14 | 而且我們要處理機制而不是直接處理問題 | 2, 3, 13 |
| R15 | project-run 預期就是 agent 可以互相協助補足各自盲點 | 11 |
| R16 | 不需要使用者介入可以產出符合要求的成果 | 12 |
| R17 | 不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩 | 10（驗證只用既有 run-self-tests 與 gate，不另加檢查） |


## Contract v2 (superseded after review round 2)

## Contract

來源：2026-10-22 `/project-run` 派工原文（逐字見對照表）＋NAS item `todo-sgb-whole-file-upload-overwrites-others-published-edits-20261022` 的 2026-10-22 補記＋核心文件 `../../Synology-git-backend-SPEC.md` 與 `CONTRACT-PLAN-EXECUTE-QA-SPEC.md`。範圍判定：既有專案 `synology-agent-script-maintain`，one-shot；Tier 1（共用治理資產 `skill/synology-git-backend` 與 `skill/synology-agent-script`）。起點 commit：`ee0446b`（origin/master）。NAS item 上文「要做」的上游比對在 `-TempWorktree` Phase 2 已存在，不照上文重做；本項補的是該比對被 Force 跳過、其他模式與包裝層沒有、基底只靠 sidecar 的缺口。

**要處理的機制**：「上傳內容以哪個基底編輯」沒有被帶進 backend，所以 backend 只能比對自己的 sidecar，Force 一帶就全跳過。機制修法：上傳動作（write、write-commit、push-files、sync-upload-ahead、archive）新增 `-BaseCommit <sha>`，呼叫端宣告編輯基底；backend 先 fetch 上游，若上游該檔自基底以來變了、且上傳內容不等於上游內容，就拒絕並印差異行；此檢查不被 `-Force` 跳過；已存在於上游的檔案在沒有 `-BaseCommit` 時拒絕（fail-closed，新檔不受限）。

**目標與產出**：(1) `upstream-baseline.ps1` 新增純函式 `Test-UploadBaseCurrent`（吃 RunGit scriptblock）；(2) `synology-git-backend.ps1` 的 `Assert-UploadBasedOnUpstream` 接到五個上傳 action，audit 行補 force、base、root；(3) 包裝層 `git-sync-upload-ahead` 傳 `-BaseCommit`；(4) tests/self 每條路徑先 RED 再 GREEN；(5) SKILL.md、README.md、SPEC 條款與版本；(6) 本 item 內查證紀錄、Baseline、RED-GREEN 證據；(7) `STATE.md` 索引列。

**驗收標準（Acceptance Criteria）**：

1. 【查證紀錄】本 item 的「查證紀錄」節有證據（audit log 行、v1.6.0 版本、hash 對照）與路徑 P1 到 P9 逐條判定，每條有「確認／無法排除／排除」加理由，並說明查不出唯一路徑；yes 條件＝看該節，P1 到 P9 各有判定與理由，且有一句說明無法由 log 證實 Force。
2. 【純函式】`skill/synology-git-backend/upstream-baseline.ps1` 有函式 `Test-UploadBaseCurrent`；`tests/self/upload-guard-behavior.ps1` 以本機 bare upstream 跑：上游自基底改動且上傳不等於上游→拒；上游未變→過；上傳等於上游→過；新檔→過；上游有該檔但無基底→拒。證據：`run-self-tests.ps1` 該測試 GREEN，且改動前（函式不存在）同一測試為 RED，RED 輸出記於 `## RED-GREEN 證據`。
3. 【五個上傳 action 都擋，Force 不能跳過】`tests/self/upload-guard-actions.ps1` 對 write、write-commit、push-files、sync-upload-ahead（含 `-TempWorktree`）、archive 各有一個「帶 `-Force`、`-BaseCommit` 為舊 commit、上游已改同一檔」的案例，預期非零退出且輸出含 `upload-guard` 與差異行，上游檔案不變。每個 action 改動前 RED（被覆蓋）、改動後 GREEN。證據：該測試逐案例輸出，記於 `## RED-GREEN 證據`。
4. 【fail-closed】同一測試含「檔案已在上游、無 `-BaseCommit`、帶 `-Force`」案例，預期拒絕；另含「新檔、無 `-BaseCommit`」案例，預期放行。證據：同上。
5. 【合法路徑不被誤擋】同一測試含「`-BaseCommit` 等於上游目前 commit」與「基底舊但上游該檔未變」案例，預期放行。證據：同上。
6. 【包裝層】`skill/synology-agent-script/tests/git-sync-upload-ahead.tests.ps1` 的 stub 記錄 `base_commit`，案例驗證 `git-sync-upload-ahead` 傳出的 `-BaseCommit` 等於呼叫端 HEAD 的上游基底（`merge-base origin/<branch> HEAD`），且 `tests/self/` 有對應檢查；改動前 RED、改動後 GREEN。證據：`run-self-tests.ps1 -AssetPath skill/synology-agent-script` 輸出。
7. 【較舊 backend 不能默默寫入】新 `-BaseCommit` 參數在舊 backend 會因未知參數而失敗（fail-closed）：`tests/self/upload-guard-static.ps1` 檢查包裝層一律傳 `-BaseCommit`、backend 的 param 區塊宣告它，且 SKILL.md、README.md 寫明「舊複製（含本機 v1.6.0）無法由 repo 強制，已記於 `todo-backend-v2130-other-deployment-copies-sync-20261007`」。證據：該測試 GREEN；該 item 有本次追加的 v1.6.0 證據。
8. 【audit】`-TempWorktree` 以外的上傳 action 也寫 audit 行，欄位含 force 與 base；測試驗證行格式。證據：`upload-guard-actions.ps1` 的 audit 案例。
9. 【文件與版本】backend 版本升到 v2.22.0、包裝層版本遞增；`Synology-git-backend-SPEC.md` 新增條款（上傳須宣告基底、Force 不跳過、舊複製的限制）；SKILL.md／README.md 寫明 `-BaseCommit` 用法與新發布配方；`/sgb-spec-gate` 帶基準檔 exit 1 且彙總 `new=0 stale=0`。證據：gate 完整輸出記於 `## RED-GREEN 證據`。
10. 【不退步】`run-self-tests.ps1` 對兩個 asset：`## Baseline` 中 GREEN 的測試全部仍 GREEN，本次 RED 名稱集合是 Baseline RED 名稱集合的子集。證據：`## Baseline` 與 `## RED-GREEN 證據` 的逐行輸出。
11. 【關聯檢查】`check-references.ps1` 對所有改動路徑的輸出記於 `## 總檢查前的記錄`，其中每個被列出的關聯檔各有一行紀錄「檔名＋仍成立或已修（修的 commit）」；yes 條件＝腳本列出的每個檔案在該節都有一行這樣的紀錄，腳本回報無關聯者記「searched, result: no association」。`check-gate-ready.ps1` exit 0；`check-state-items-consistency.ps1` 輸出無名指本項的 `ORPHANED`／`DANGLING`。證據：`## 總檢查前的記錄`。
12. 【處理原則】本項沒有繞過任何既有規則，發布只經 `synology-git-backend`，不請使用者允許違規、不問使用者；不處理他 session 未提交檔案與 NAS 主樹；`todo-sgb-spec-gate-regression-guard-20261021` 不碰。yes 條件：Session Log 沒有違反紀錄，發布紀錄附指令。
13. 【機制紀錄與回寫】本 item 記明缺口原因（基底只靠 sidecar、Force 全跳過）；記憶中的發布配方（`feedback_agent_workspace_auto_commit_push.md`）更新為帶 `-BaseCommit`；origin NAS item 有一行完成紀錄連到本 item。此條為收尾後驗證，不列入總檢查。

**收尾後驗證（不列入總檢查）**：發布後 `verify-published` 確認本項 commit 在 NAS 與 upstream 一致；`done-` 改名、`STATE.md` 列移到已完成、封存；記憶配方更新；origin NAS item 寫一行完成紀錄再封存。

**使用者原文對照表**：

| # | verbatim sentence | pointer |
|---|---|---|
| R1 | /home/jenkins/agent-workspace/asset-maintain/project-running-maintain/items/todo-sgb-whole-file-upload-overwrites-others-published-edits-20261022.md | 1 to 13 |
| R2 | 處理這一項：讓 synology-git-backend 任何上傳路徑都不能以舊基底整檔覆蓋上游已發布的改動 | 3, 4, 5, 6 |
| R3 | 以 item 文末 2026-10-22 補記為準——上文「要做」的上游比對在 sync-upload-ahead -TempWorktree 已存在，不可照上文重做 | 2, 3（只補缺口，TempWorktree 既有比對保留） |
| R4 | 第一步先查證 agent-framework c8efb91（parent d8c4bd8，把 skills/project-run/SKILL.md 蓋回 cb49748 時的內容）是哪條路徑產生的：沒用暫存 worktree 模式、用了跳過 baseline 檢查的強制參數、該機器安裝的 backend 版本較舊、或不經 backend 由本機 clone 直接 push | 1 |
| R5 | 查證要有實際證據（audit log、版本、可重現的步驟），查不出來就如實記錄並列出每條可能路徑 | 1, 3 |
| R6 | 接著對每條確認或無法排除的路徑補防護（例如所有模式的 baseline 都對剛 fetch 的上游比對、較舊版本的 backend 拒絕執行寫入） | 2, 3, 4, 5, 6, 7, 8 |
| R7 | 每條都要有 tests/self 先重現 RED 再轉 GREEN | 2, 3, 6 |
| R8 | 核心運作文件：agent-space-rumi synology-git-backend 的 Synology-git-backend-SPEC.md（改完跑 /sgb-spec-gate）與 /home/jenkins/agent-workspace/asset-maintain/project-running-maintain/CONTRACT-PLAN-EXECUTE-QA-SPEC.md，item 舊描述與它們衝突時以它們為準 | 9, 11 |
| R9 | 選這項的原因：todo-contract-review-loop-no-stop-rule-20261021 的成品發布後被另一 session 整檔上傳悄悄蓋回，git 層沒有衝突、verify-published 也通過，只能靠人看到才發現；任何多 session 共用的檔案都可能再發生 | 3（上傳當下就拒，不靠人看到）；說明性，無獨立驗收 |
| R10 | 執行位置：這是 synology-git-backend 的缺口，依慣例在 agent-space-rumi project/synology-agent-script-maintain 建立對應 item 並在那裡處理，完成後回本 item 寫一行完成紀錄連過去再封存 | 11, 13 |
| R11 | NAS 讀寫一律走 synology-git-backend，卡在工具缺口就記 item 或以 BLOCKED 結束；不可處理或改動 NAS 主樹與本機 clone 上別的 session 未提交的檔案 | 12 |
| R12 | todo-sgb-spec-gate-regression-guard-20261021 的接手不在本項範圍 | 範圍外（另一 item 自己的 run） |
| R13 | 記得我們的處理原則 | 12 |
| R14 | 而且我們要處理機制而不是直接處理問題 | 2, 3, 13 |
| R15 | project-run 預期就是 agent 可以互相協助補足各自盲點 | 11 |
| R16 | 不需要使用者介入可以產出符合要求的成果 | 12 |
| R17 | 不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩 | 10（驗證只用既有 run-self-tests 與 gate，不另加檢查） |


## Contract v3 (superseded: criteria 3,4,5,8 assumed offline action-level cases; the self-test runner marks ssh strings RED, so action cases move to a Live test)

## Contract

來源：2026-10-22 `/project-run` 派工原文（逐字見對照表）＋NAS item `todo-sgb-whole-file-upload-overwrites-others-published-edits-20261022` 的 2026-10-22 補記＋核心文件 `../../Synology-git-backend-SPEC.md` 與 `CONTRACT-PLAN-EXECUTE-QA-SPEC.md`。範圍判定：既有專案 `synology-agent-script-maintain`，one-shot；Tier 1（共用治理資產 `skill/synology-git-backend` 與 `skill/synology-agent-script`）。起點 commit：`ee0446b`（origin/master）。NAS item 上文「要做」的上游比對在 `-TempWorktree` Phase 2 已存在，不照上文重做；本項補的是該比對被 Force 跳過、其他模式與包裝層沒有、基底只靠 sidecar 的缺口。

**要處理的機制**：「上傳內容以哪個基底編輯」沒有被帶進 backend，所以 backend 只能比對自己的 sidecar，Force 一帶就全跳過。機制修法：上傳動作（write、write-commit、push-files、sync-upload-ahead、archive）新增 `-BaseCommit <sha>`，呼叫端宣告編輯基底；backend 先 fetch 上游，若上游該檔自基底以來變了、且上傳內容不等於上游內容，就拒絕並印差異行；此檢查不被 `-Force` 跳過；已存在於上游的檔案在沒有 `-BaseCommit` 時拒絕（fail-closed，新檔不受限）。

**目標與產出**：(1) `upstream-baseline.ps1` 新增純函式 `Test-UploadBaseCurrent`（吃 RunGit scriptblock）；(2) `synology-git-backend.ps1` 的 `Assert-UploadBasedOnUpstream` 接到五個上傳 action，audit 行補 force、base、root；(3) 包裝層 `git-sync-upload-ahead` 傳 `-BaseCommit`；(4) tests/self 每條路徑先 RED 再 GREEN；(5) SKILL.md、README.md、SPEC 條款與版本；(6) 本 item 內查證紀錄、Baseline、RED-GREEN 證據；(7) `STATE.md` 索引列。

**驗收標準（Acceptance Criteria）**：

1. 【查證紀錄】本 item 的「查證紀錄」節有證據（audit log 行、v1.6.0 版本、hash 對照）與路徑 P1 到 P9 逐條判定，每條有「確認／無法排除／排除」加理由，並說明查不出唯一路徑；yes 條件＝看該節，P1 到 P9 各有判定與理由，且有一句說明無法由 log 證實 Force。
2. 【純函式】`skill/synology-git-backend/upstream-baseline.ps1` 有函式 `Test-UploadBaseCurrent`；`tests/self/upload-guard-behavior.ps1` 以本機 bare upstream 跑：上游自基底改動且上傳不等於上游→拒；上游未變→過；上傳等於上游→過；新檔→過；上游有該檔但無基底→拒。證據：`run-self-tests.ps1` 該測試 GREEN，且改動前（函式不存在）同一測試為 RED，RED 輸出記於 `## RED-GREEN 證據`。
3. 【五個上傳 action 都擋，Force 不能跳過】`tests/self/upload-guard-actions.ps1` 對 write、write-commit、push-files、sync-upload-ahead（含 `-TempWorktree`）、archive 各有一個「帶 `-Force`、`-BaseCommit` 為舊 commit、上游已改同一檔」的案例，預期非零退出且輸出含 `upload-guard` 與差異行，上游檔案不變。每個 action 改動前 RED（被覆蓋）、改動後 GREEN。證據：該測試逐案例輸出，記於 `## RED-GREEN 證據`。
4. 【fail-closed】同一測試含「檔案已在上游、無 `-BaseCommit`、帶 `-Force`」案例，預期拒絕；另含「新檔、無 `-BaseCommit`」案例，預期放行。證據：同上。
5. 【合法路徑不被誤擋】同一測試含「`-BaseCommit` 等於上游目前 commit」與「基底舊但上游該檔未變」案例，預期放行。證據：同上。
6. 【包裝層】`skill/synology-agent-script/tests/git-sync-upload-ahead.tests.ps1` 的 stub 記錄 `base_commit`，案例驗證 `git-sync-upload-ahead` 傳出的 `-BaseCommit` 等於呼叫端 HEAD 的上游基底（`merge-base origin/<branch> HEAD`），且 `tests/self/` 有對應檢查；改動前 RED、改動後 GREEN。證據：`run-self-tests.ps1 -AssetPath skill/synology-agent-script` 輸出。
7. 【較舊 backend 不能默默寫入】新 `-BaseCommit` 參數在舊 backend 會因未知參數而失敗（fail-closed）：`tests/self/upload-guard-static.ps1` 檢查包裝層一律傳 `-BaseCommit`、backend 的 param 區塊宣告它，且 SKILL.md、README.md 寫明「舊複製（含本機 v1.6.0）無法由 repo 強制，已記於 `todo-backend-v2130-other-deployment-copies-sync-20261007`」。證據：該測試 GREEN；該 item 有本次追加的 v1.6.0 證據。
8. 【audit】`-TempWorktree` 以外的上傳 action 也寫 audit 行，欄位含 force 與 base；測試驗證行格式。證據：`upload-guard-actions.ps1` 的 audit 案例。
9. 【文件與版本】backend 版本升到 v2.22.0、包裝層版本遞增；`Synology-git-backend-SPEC.md` 新增條款（上傳須宣告基底、Force 不跳過、舊複製的限制）；SKILL.md／README.md 寫明 `-BaseCommit` 用法與新發布配方；`/sgb-spec-gate` 帶基準檔 exit 1 且彙總 `new=0 stale=0`。證據：gate 完整輸出記於 `## RED-GREEN 證據`。
10. 【不退步】`run-self-tests.ps1` 對兩個 asset：`## Baseline` 中 GREEN 的測試全部仍 GREEN，本次 RED 名稱集合是 Baseline RED 名稱集合的子集。證據：`## Baseline` 與 `## RED-GREEN 證據` 的逐行輸出。
11. 【關聯檢查】`check-references.ps1` 對所有改動路徑的輸出記於 `## 總檢查前的記錄`，其中每個被列出的關聯檔各有一行紀錄「檔名＋仍成立或已修（修的 commit）」；yes 條件＝腳本列出的每個檔案在該節都有一行這樣的紀錄，腳本回報無關聯者記「searched, result: no association」。`check-gate-ready.ps1` exit 0；`check-state-items-consistency.ps1` 輸出無名指本項的 `ORPHANED`／`DANGLING`。證據：`## 總檢查前的記錄`。
12. 【處理原則】本項沒有繞過任何既有規則，發布只經 `synology-git-backend`，不請使用者允許違規、不問使用者；不處理他 session 未提交檔案與 NAS 主樹；`todo-sgb-spec-gate-regression-guard-20261021` 不碰。yes 條件：Session Log 沒有違反紀錄，發布紀錄附指令。
13. 【機制紀錄】本 item 有標題含「機制」的節（Session Log 條目或獨立節），寫明缺口原因：編輯基底沒有被帶進 backend、baseline 只靠 sidecar（只證明最後一次讀）、`-Force` 整段跳過比對；yes 條件＝該節同時含這三點。證據：本 item 該節。

**收尾後驗證（不列入總檢查）**：記憶中的發布配方（`feedback_agent_workspace_auto_commit_push.md`）更新為帶 `-BaseCommit`；origin NAS item 有一行完成紀錄連到本 item；發布後 `verify-published` 確認本項 commit 在 NAS 與 upstream 一致；`done-` 改名、`STATE.md` 列移到已完成、封存；記憶配方更新；origin NAS item 寫一行完成紀錄再封存。

**使用者原文對照表**：

| # | verbatim sentence | pointer |
|---|---|---|
| R1 | /home/jenkins/agent-workspace/asset-maintain/project-running-maintain/items/todo-sgb-whole-file-upload-overwrites-others-published-edits-20261022.md | 1 to 13 |
| R2 | 處理這一項：讓 synology-git-backend 任何上傳路徑都不能以舊基底整檔覆蓋上游已發布的改動 | 3, 4, 5, 6 |
| R3 | 以 item 文末 2026-10-22 補記為準——上文「要做」的上游比對在 sync-upload-ahead -TempWorktree 已存在，不可照上文重做 | 2, 3（只補缺口，TempWorktree 既有比對保留） |
| R4 | 第一步先查證 agent-framework c8efb91（parent d8c4bd8，把 skills/project-run/SKILL.md 蓋回 cb49748 時的內容）是哪條路徑產生的：沒用暫存 worktree 模式、用了跳過 baseline 檢查的強制參數、該機器安裝的 backend 版本較舊、或不經 backend 由本機 clone 直接 push | 1 |
| R5 | 查證要有實際證據（audit log、版本、可重現的步驟），查不出來就如實記錄並列出每條可能路徑 | 1, 3 |
| R6 | 接著對每條確認或無法排除的路徑補防護（例如所有模式的 baseline 都對剛 fetch 的上游比對、較舊版本的 backend 拒絕執行寫入） | 2, 3, 4, 5, 6, 7, 8 |
| R7 | 每條都要有 tests/self 先重現 RED 再轉 GREEN | 2, 3, 6 |
| R8 | 核心運作文件：agent-space-rumi synology-git-backend 的 Synology-git-backend-SPEC.md（改完跑 /sgb-spec-gate）與 /home/jenkins/agent-workspace/asset-maintain/project-running-maintain/CONTRACT-PLAN-EXECUTE-QA-SPEC.md，item 舊描述與它們衝突時以它們為準 | 9, 11 |
| R9 | 選這項的原因：todo-contract-review-loop-no-stop-rule-20261021 的成品發布後被另一 session 整檔上傳悄悄蓋回，git 層沒有衝突、verify-published 也通過，只能靠人看到才發現；任何多 session 共用的檔案都可能再發生 | 3（上傳當下就拒，不靠人看到）；說明性，無獨立驗收 |
| R10 | 執行位置：這是 synology-git-backend 的缺口，依慣例在 agent-space-rumi project/synology-agent-script-maintain 建立對應 item 並在那裡處理，完成後回本 item 寫一行完成紀錄連過去再封存 | 11；完成紀錄回寫屬收尾後驗證，不列入總檢查 |
| R11 | NAS 讀寫一律走 synology-git-backend，卡在工具缺口就記 item 或以 BLOCKED 結束；不可處理或改動 NAS 主樹與本機 clone 上別的 session 未提交的檔案 | 12 |
| R12 | todo-sgb-spec-gate-regression-guard-20261021 的接手不在本項範圍 | 範圍外（另一 item 自己的 run） |
| R13 | 記得我們的處理原則 | 12 |
| R14 | 而且我們要處理機制而不是直接處理問題 | 2, 3, 13 |
| R15 | project-run 預期就是 agent 可以互相協助補足各自盲點 | 11 |
| R16 | 不需要使用者介入可以產出符合要求的成果 | 12 |
| R17 | 不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩 | 10（驗證只用既有 run-self-tests 與 gate，不另加檢查） |

