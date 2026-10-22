---
status: todo
original_date: 2026-10-22
source: /project-run NAS item todo-sgb-whole-file-upload-overwrites-others-published-edits-20261022 (agent-workspace/asset-maintain/project-running-maintain/items/)
---

# synology-git-backend 任何上傳路徑都不能以舊基底整檔覆蓋上游已發布的改動

## 觀察到的現象

2026-10-22 project-run `todo-contract-review-loop-no-stop-rule-20261021`：agent-framework `d8c4bd8` 發布 `skills/project-run/SKILL.md`（v3.7.0）後，`c8efb91`（parent `d8c4bd8`，2026-10-22 01:10:47 +0800）把同一檔以較舊的 `cb49748` 內容整檔蓋回；git 層無衝突、`verify-published` 通過，`a706d24` 之後才還原。

## 查證紀錄（c8efb91 是哪條路徑產生的）

證據：

- `~/.claude/skills/synology-git-backend/publish-tempworktree-audit.log` 第 24 行：`2026-10-21T17:10:43Z [temp-worktree] rumilu@10202-DT-005 paths=1 worktree=/tmp/sgb-wt-b8085bc004de`，在 `c8efb91` 的 commit 時間 17:10:47Z 前 4 秒，paths=1（c8efb91 只改一個檔）。同一份 log 第 23、25 行是同機同 session 前後的其他發布。
- 這機器還裝著 v1.6.0（`~/.claude/scripts/synology-git-backend/synology-git-backend.ps1`，`version = '1.6.0'`，不含 `TempWorktree`，故不會寫上述 audit 行；allow rule 仍在）。audit 行由 v2.x 的 `sync-upload-ahead -TempWorktree` 寫出。
- audit 行只記 paths 與 worktree，沒有 root、是否 `-Force`、基底 commit，所以無法從 log 證明當次有沒有跳過 Phase 2。
- 該 commit 的檔案內容是 CRLF，包裝層 `synology-agent-script git-sync-upload-ahead` 會上傳 LF 正規化內容，指向「直接以 backend 呼叫、用工作副本檔案」。
- 路徑與判定：

| # | 路徑 | 判定 | 理由 |
|---|---|---|---|
| P1 | `sync-upload-ahead -TempWorktree -Force`（Phase 2 baseline 比對被 `if (-not $Force)` 跳過） | 最可能；無法以 log 證實 | audit 行時間吻合，Force 跳過比對是唯一讓「剛 fetch 的上游」比對不發生的內建途徑 |
| P2 | `sync-upload-ahead` 不帶 `-TempWorktree` | 無法排除 | audit log 只記 TempWorktree 模式，其他模式無紀錄；baseline 比對對象是 NAS 主樹 |
| P3 | `write`／`write-commit` `-Force` | 無法排除 | 同樣 `if (-not $Force)` 跳過 baseline；記憶中的發布配方就是 `write -Force` |
| P4 | `push-files -Force` | 無法排除 | Phase 2 同樣被 Force 跳過 |
| P5 | `archive -Force` | 無法排除 | Force 覆蓋同日封存檔，無上游比對 |
| P6 | 包裝層 `git-sync-upload-ahead`（恆帶 `-Force`，只比對本機 `origin/<branch>`＝第一跳 NAS，不是真上游，且那個 ref 可能過期） | 無法排除 | 見 v1.3.7 `$backendArgs`（Force=$true） |
| P7 | 本機裝的 v1.6.0 舊複製 | 無法排除；但與 audit 行不符 | 舊版沒有任何上游比對，repo 層無法防護（見下） |
| P8 | 不經 backend 直接 `git push` | 排除（本事件） | `c8efb91` 的 hash 與本機 clone 的 `89d3daf` 不同；git 的 fast-forward 規則讓過期基底的直接 push 被拒 |
| P9 | `-Force` 之外的 baseline sidecar 過期 | 部分 | sidecar 只證明「最後一次讀」，不證明「編輯基底」；上傳端先讀新版、再用舊內容寫，sidecar 會通過 |

結論：查不出唯一路徑，P1 最可能，其餘如實列為無法排除；防護對 P1 到 P6 全部補（上傳前以剛 fetch 的上游對照呼叫端宣告的基底 commit，Force 不能跳過），P7 為舊複製、repo 層無法強制，記錄原因並把證據追加到 `todo-backend-v2130-other-deployment-copies-sync-20261007`。

## Contract

來源：2026-10-22 `/project-run` 派工原文（逐字見對照表）＋NAS item `todo-sgb-whole-file-upload-overwrites-others-published-edits-20261022` 的 2026-10-22 補記＋核心文件 `../../Synology-git-backend-SPEC.md` 與 `CONTRACT-PLAN-EXECUTE-QA-SPEC.md`。範圍判定：既有專案 `synology-agent-script-maintain`，one-shot；Tier 1（共用治理資產 `skill/synology-git-backend` 與 `skill/synology-agent-script`）。起點 commit：`ee0446b`（origin/master）。NAS item 上文「要做」的上游比對在 `-TempWorktree` Phase 2 已存在，不照上文重做；本項補的是該比對被 Force 跳過、其他模式與包裝層沒有、基底只靠 sidecar 的缺口。

**要處理的機制**：「上傳內容以哪個基底編輯」沒有被帶進 backend，所以 backend 只能比對自己的 sidecar，Force 一帶就全跳過。機制修法：上傳動作（write、write-commit、push-files、sync-upload-ahead、archive）新增 `-BaseCommit <sha>`，呼叫端宣告編輯基底；backend 先 fetch 上游，若上游該檔自基底以來變了、且上傳內容不等於上游內容，就拒絕並印差異行；此檢查不被 `-Force` 跳過；已存在於上游的檔案在沒有 `-BaseCommit` 時拒絕（fail-closed，新檔不受限）。

**目標與產出**：(1) `upstream-baseline.ps1` 新增純函式 `Test-UploadBaseCurrent`（吃 RunGit scriptblock）；(2) `synology-git-backend.ps1` 的 `Assert-UploadBasedOnUpstream` 接到五個上傳 action，audit 行補 force、base、root；(3) 包裝層 `git-sync-upload-ahead` 傳 `-BaseCommit`；(4) tests/self 每條路徑先 RED 再 GREEN；(5) SKILL.md、README.md、SPEC 條款與版本；(6) 本 item 內查證紀錄、Baseline、RED-GREEN 證據；(7) `STATE.md` 索引列。

**驗收標準（Acceptance Criteria）**：

1. 【查證紀錄】本 item 的「查證紀錄」節有證據（audit log 行、v1.6.0 版本、hash 對照）與路徑 P1 到 P9 逐條判定，每條有「確認／無法排除／排除」加理由，並說明查不出唯一路徑；yes 條件＝看該節，P1 到 P9 各有判定與理由，且有一句說明無法由 log 證實 Force。
2. 【純函式】`skill/synology-git-backend/upstream-baseline.ps1` 有函式 `Test-UploadBaseCurrent`；`tests/self/upload-guard-behavior.ps1` 以本機 bare upstream 跑：上游自基底改動且上傳不等於上游→拒；上游未變→過；上傳等於上游→過；新檔→過；上游有該檔但無基底→拒。證據：`run-self-tests.ps1` 該測試 GREEN，且改動前（函式不存在）同一測試為 RED，RED 輸出記於 `## RED-GREEN 證據`。
3. 【五個上傳 action 都接上守門，Force 不能跳過（離線）】`tests/self/upload-guard-static.ps1`（離線，不含網路字串）以 AST 取出 backend 的 `Assert-UploadBasedOnUpstream` 與 write、write-commit、push-files、sync-upload-ahead、archive 各 action 區塊，驗證：每個 action 區塊在其上傳（scp）之前呼叫該函式，且該呼叫不在任何 `if (-not $Force)` 內；函式本身不讀 `$Force`。改動前（函式與呼叫都不存在）RED，改動後 GREEN。證據：`run-self-tests.ps1 -AssetPath skill/synology-git-backend` 該測試的 RED、GREEN 輸出，記於 `## RED-GREEN 證據`。
4. 【五個上傳 action 端到端擋下（Live）】`tests/upload-guard.tests.ps1`（標 `# Mode: Live`、`# SPEC-8.6`，在 NAS `/tmp` 拋棄式 repo 實跑，模式同 `tests/read-ref.tests.ps1`）對 write、write-commit、push-files、sync-upload-ahead（含 `-TempWorktree`）、archive 各有一個「帶強制旗標、`-BaseCommit` 為舊 commit、上游已改同一檔」案例，預期非零退出且輸出含 `upload-guard` 與差異行、上游檔案不變；另有「檔案已在上游、無 `-BaseCommit`、帶強制旗標」案例預期拒絕。每個拒絕案例改動前 RED（被覆蓋）、改動後 GREEN。證據：該測試逐案例輸出，記於 `## RED-GREEN 證據`。
5. 【audit】上傳 action 都寫 audit 行（含 force 與 base 欄位）；`tests/upload-guard.tests.ps1` 的 audit 案例讀回該行驗證格式。證據：該測試輸出。
6. 【包裝層】`skill/synology-agent-script/tests/git-sync-upload-ahead.tests.ps1` 的 stub 記錄 `base_commit`，案例驗證 `git-sync-upload-ahead` 傳出的 `-BaseCommit` 等於呼叫端 HEAD 的上游基底（`merge-base origin/<branch> HEAD`），且 `tests/self/` 有對應檢查；改動前 RED、改動後 GREEN。證據：`run-self-tests.ps1 -AssetPath skill/synology-agent-script` 輸出。
7. 【較舊 backend 不能默默寫入】新 `-BaseCommit` 參數在舊 backend 會因未知參數而失敗（fail-closed）：backend 資產的 `tests/self/upload-guard-static.ps1` 檢查 param 區塊宣告 `-BaseCommit`、包裝層資產的 `tests/self/upload-guard-wrapper-base-commit.ps1` 檢查包裝層一律傳 `-BaseCommit`，且 SKILL.md、README.md 寫明「舊複製（含本機 v1.6.0）無法由 repo 強制，已記於 `todo-backend-v2130-other-deployment-copies-sync-20261007`」。證據：兩個測試 GREEN；該 item 有本次追加的 v1.6.0 證據。
8. 【合法路徑不被誤擋】`tests/upload-guard.tests.ps1` 另含「新檔、無 `-BaseCommit`」、「`-BaseCommit` 等於上游目前 commit」、「基底舊但上游該檔未變」三個案例，預期放行且上游內容為上傳內容。證據：該測試輸出，記於 `## RED-GREEN 證據`。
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
| R7 | 每條都要有 tests/self 先重現 RED 再轉 GREEN | 2, 3, 4, 6（離線 tests/self 先 RED 再 GREEN；網路字串會讓 run-self-tests 判紅，端到端案例放 Live 測試） |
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

## Contract review log

Dispatch issued for round 1.

### Contract review round 1

```text
contract-review-1 | yes | evidence: item.md 使用者原文對照表 R1-R17 pointers 1-13; R12 out of scope with reason | deviation:
contract-review-2 | no | evidence: item.md Contract criteria 1-13 | deviation: criterion 11, because "逐檔確認語意仍成立" has no script exit code or test result that decides it; only check-gate-ready exit 0 and ORPHANED/DANGLING parts are objective
contract-review-3 | no | evidence: item.md criterion 11 | deviation: criterion 11, because the semantic-check part names the place to look but does not say what counts as yes
```

Verdict: CONTINUE (round 1, no on question 2,3)

Dispatch issued for round 2.

### Contract review round 2

```text
contract-review-1 | yes | evidence: item.md 使用者原文對照表 R1-R17 | deviation:
contract-review-2 | no | evidence: item.md criterion 13 and 收尾後驗證 line | deviation: criterion 13 says it is a post-closeout check yet is numbered as an acceptance criterion; its memory-recipe update and origin NAS item line hold only after publish; they belong only under the post-closeout line and R10/R13 must be marked accordingly
contract-review-3 | yes | evidence: item.md criteria 1, 11, 12, 13 | deviation:
```

Verdict: CONTINUE (round 2, no on question 2)

Dispatch issued for round 3.

### Contract review round 3

```text
contract-review-1 | yes | evidence: item.md 使用者原文對照表 R1-R17 | deviation:
contract-review-2 | yes | evidence: item.md Contract criteria 1-13 and post-closeout line | deviation:
contract-review-3 | yes | evidence: item.md criteria 1, 11, 12, 13 | deviation:
```

Verdict: PASS (round 3, all three questions yes)

Dispatch issued for round 1.

### Contract review round 1

```text
contract-review-1 | yes | evidence: item.md 使用者原文對照表 R1-R17 | deviation:
contract-review-2 | yes | evidence: item.md Contract criteria 1-13 | deviation:
contract-review-3 | yes | evidence: item.md criteria 1,7,9,11,12,13 | deviation:
```

Verdict: PASS (round 1, all three questions yes)

## Baseline

起點 `ee0446b`。改動前 `run-self-tests.ps1`：`execution/selftest-baseline-synology-git-backend.txt`（run=24 green=9 red=15）、`execution/selftest-baseline-synology-agent-script.txt`（run=13 green=10 red=3）；RED 全為既有（`network/remote command in source`、`C13` 既有基準），不屬本項。`check-sgb-spec.ps1` 帶基準檔改動前 `new=0 stale=0`。

## RED-GREEN 證據

| 準則 | RED（改動前） | GREEN（改動後） |
|---|---|---|
| 2 純函式 | `execution/red-behavior.txt`：`Test-UploadBaseCurrent is not defined` | `execution/green-behavior.txt`：PASS |
| 3 五個 action 接守門、強制旗標不跳過 | `execution/red-static.txt`：param 無 `-BaseCommit`、函式未定義、五個 action 均未呼叫 | `execution/green-static.txt`：PASS |
| 4、5、8 Live 端到端（G1 到 G9、A1 到 A3、AU） | `execution/red-live.txt`：以 v2.21.0 複製執行，G1 到 G9 全 FAIL，G6、G7 實際覆蓋上游（舊版整檔蓋回的重現） | `execution/green-live.txt`：`[PASS] upload-guard` |
| 4 逐案例（第二輪補） | `execution/red-live-percase.txt`：同一支 Live 測試以 v2.21.0 複製執行並丟掉 `-BaseCommit`（舊呼叫端的處境，`SGB_UG_SCRIPT`、`SGB_UG_LEGACY=1`），13 個案例逐行 `[CASE] … FAIL`；G1 到 G7 為實際覆蓋上游（`must be refused (exit 0): OK write`），G8、G9 為無拒絕訊息，A1 到 A3 隨覆蓋後的上游狀態失敗（舊版不認新參數的連帶，非獨立 RED），AU 無稽核行 | `execution/green-live-percase.txt`：13 個案例逐行 `[CASE] … PASS`，`[PASS] upload-guard`，exit 0 |
| 6 包裝層 | `execution/red-wrapper.txt`、`execution/red-wrapper-stub.txt`（stub 收不到 `-BaseCommit`） | `execution/green-wrapper-stub.txt`：PASS；`execution/selftest-after-synology-agent-script.txt` |
| 7 舊 backend 失敗封閉 | `red-live.txt`：舊複製遇 `-BaseCommit` 回 `NamedParameterNotFound`（fail-closed，包裝層一律傳該參數） | `green-static.txt`、`upload-guard-wrapper-base-commit.ps1` GREEN |
| `read -Ref` 印出 `ref-commit=<sha>`（Live 揭露的文件與程式不符） | `execution/red-read-ref-commit.txt`（RR3 無 ref-commit、RR4 舊版不認 `-BaseCommit`） | `execution/green-read-ref-commit.txt`：`[PASS] read-ref` |
| 9 SPEC gate | -- | `execution/spec-gate.txt`：`SUMMARY mismatches=21 new=0 stale=0`（`C13-categories 8` 因新 Live 測試補上標記而 STALE，已自基準檔移除，commit `634e5aa`） |
| 10 不退步 | -- | `execution/selftest-after2-synology-git-backend.txt`：run=26 green=11 red=15，GREEN 清單為基準加 `upload-guard-behavior`、`upload-guard-static`，RED 清單與基準相同；`execution/selftest-after-synology-agent-script.txt`：run=14 green=11 red=3，RED 與基準相同，`script-version-v1-3-7` 被版本遞增後的 `script-version-v1-3-8` 取代（`ps1-ascii-and-portability` 的引用同步改）、新增 `upload-guard-wrapper-base-commit` GREEN |

Live 測試連帶更新：`remove-prune-and-write-verify`（拋棄式 repo 補 origin 與 seed commit）、`publish-temp-worktree` T6（第二次發布帶 `-BaseCommit`）、`read-ref` RR3、RR4（讀 `ref-commit` 並帶 `-BaseCommit`）；`read-ref`、`upload-guard` GREEN。`publish-temp-worktree` 的 `/tmp/sgb-wt-*` 殘留檢查會被其他 session 同時存在的暫存 worktree 擾動，非本項造成。

## 機制

缺口原因（三點）：(1) 編輯基底沒有被帶進 backend：呼叫端宣告不了「這份內容從哪個 commit 改的」，backend 無從判斷上游之後有沒有人改；(2) baseline 只靠 `.basehash` sidecar：它只證明「最後一次讀到什麼」，不證明「編輯從哪個基底開始」，先讀新版再用舊內容寫會通過；(3) `-Force` 整段跳過比對，且記憶中的發布配方與包裝層一律帶它。修法在機制層：五個上傳 action 一律 `-BaseCommit`、先 fetch 上游、強制旗標不可免、上游已有檔案無基底即拒（fail-closed），audit 行補 force／base／upstream。較舊的 backend 不認 `-BaseCommit`，呼叫即失敗（fail-closed）；本機 v1.6.0 複製無法由 repo 強制，證據已追加到 `todo-backend-v2130-other-deployment-copies-sync-20261007`。

## 總檢查前的記錄

`check-references.ps1 -RepoRoot . -Paths skill/synology-git-backend/synology-git-backend.ps1,skill/synology-git-backend/upstream-baseline.ps1,skill/synology-agent-script/script/synology-agent-script.ps1`，exit 0，完整輸出 `execution/check-references.txt`。每個被列出的關聯檔一行紀錄：

- `commands/close-check-rumi.md`：仍成立（只在 NAS 端原生 `git commit`／`push`，不做整檔上傳，不受上傳守門影響）。
- `commands/sgb-spec-gate.md`：仍成立（基準檔流程不變；本項只自基準檔移除一個 STALE 主題，`new=0 stale=0`）。
- `skill/permission-lifecycle/SKILL.md`：仍成立（allow rule 以指令前綴比對，`-BaseCommit` 只是新增參數，規則 (b) 豁免不變）。
- `skill/permission-lifecycle/archive/v1.6.2/SKILL.md`：仍成立（封存的歷史版本，不改）。
- `skill/permission-lifecycle/archive/v1.7.0/SKILL.md`：仍成立（封存的歷史版本，不改）。
- `skill/synology-agent-script/README.md`：仍成立（只描述 backend 為 SSH 傳輸，不涉上傳參數）。
- `skill/synology-agent-script/SKILL.md`：已修（commit `abe030e`，`git-sync-upload-ahead` 傳 `-BaseCommit`，版本 v1.3.8）。
- `skill/synology-git-backend/README.md`：已修（commit `0214179`，v2.22.0 上傳守門說明）。
- `skill/synology-git-backend/SKILL.md`：已修（commit `0214179`、`634e5aa`，`-BaseCommit`、`ref-commit=` 與發布配方）。

`check-state-items-consistency.ps1 -ProjectPath project/synology-agent-script-maintain`（2026-10-22，收尾前）：無輸出，exit 0（無 ORPHANED／DANGLING）。
`check-gate-ready.ps1 -ItemPath <本 item> -RepoRoot . -BaseRef ee0446b`：所有項目 OK，`INVENTORY OK`，exit 0（commit `4728420` 之後執行；之後追加的 commit 仍以收尾時重跑為準，見 Session Log）。
`check-gate-ready.ps1 -ItemPath <本 item> -RepoRoot . -BaseRef 7abfcbb`（併入他 session 的三個 commit 之後，基底改為併入點 `7abfcbb`，使 inv-4 只看本項改動；用 `ee0446b` 會把他人併入的 4 個檔算成本項改動）：見 Session Log 的最新一行。

runner 修正（commit 見 Session Log）之後的補跑，輸出都在 `execution/`：
- `check-references.ps1 -RepoRoot . -Paths skill/synology-git-backend/tests/self/upload-guard-runner-scope.ps1,.gitignore`（`check-references-runner-fix.txt`，exit 0）只列出 `skill/permission-lifecycle/README.md`：仍成立（它只說明該 skill 目錄下哪些執行期資料被 `.gitignore` 忽略，本次新增的是 `skill/synology-git-backend/upload-guard-audit.log` 一行，不影響該說明）。
- `run-self-tests.ps1 -AssetPath skill/synology-git-backend`（`selftest-after3-synology-git-backend.txt`）：`run=27 green=12 red=15`，RED 名稱集合與基準逐字相同（diff 無差異），新增的 `upload-guard-runner-scope.ps1` 為 GREEN。
- Live `tests/upload-guard.tests.ps1` 在修正後重跑：`[PASS] upload-guard`，exit 0（`green-live-after-runner-fix.txt`）。

## State Tracker

- 目前步驟：DONE（gate qa PASS；已改名 done- 並封存）。

| 分支 | 狀態 | commit |
|---|---|---|
| B1 backend 上傳守門（v2.22.0、read -Ref ref-commit、Live 測試） | COMPLETE | 0214179, 634e5aa |
| B2 包裝層 -BaseCommit（v1.3.8） | COMPLETE | abe030e |
| B3 文件、SPEC、基準檔、item 記錄 | COMPLETE | 634e5aa 及本 commit |

- 下一步：commit 與經 backend 發布、`check-gate-ready.ps1`、`/gate-qa`（fresh agent）、收尾（done- 改名、STATE.md、封存、記憶配方、origin NAS item 完成紀錄）。
- 阻塞：無。

## Session Log

- 2026-10-22 查證 c8efb91：P1 最可能、P2 到 P7 無法排除、P8 排除（見查證紀錄）。
- 2026-10-22 Contract 三輪 fresh-agent 審查 PASS；基準與 RED→GREEN 證據見上；backend v2.22.0、包裝層 v1.3.8。
- 2026-10-22 Live 測試揭露 `read -Ref` 文件寫「印出 sha」但程式未印，補 `ref-commit=<sha>`（RED `red-read-ref-commit.txt`→GREEN）。
- 2026-10-22 run-self-tests 兩資產與基準比對無退步；`ps1-ascii-and-portability` 引用的 v1-3-7 測試檔改名，同步修引用後回 GREEN。
- 2026-10-22 v1.6.0 本機舊複製的證據追加到 `todo-backend-v2130-other-deployment-copies-sync-20261007`。
- 發布只經 `synology-git-backend`；未動 NAS 主樹、他 session 檔案、`todo-sgb-spec-gate-regression-guard-20261021`。
- 2026-10-22 execute-item 紀錄（誠實註記：分支先實作、後補 context；RED = 同一支 verify 對 `ee0446b` 加新測試檔，GREEN = 對本 worktree HEAD；證據 `execution/exec-20261022-sgb-upload-guard-b<n>.{context.json,verify-red.txt,verify-green.txt}`，verify 腳本與產生器在 `~/.claude/executions/cov-artifacts/exec-20261022-sgb-upload-guard/`）：
  - 分支 B1：`2026-10-22T02:59:39Z	exec-20261022-sgb-upload-guard-b1	COMPLETE	items=1	user_prompt_hash=96edd245`
  - 分支 B2：`2026-10-22T02:59:46Z	exec-20261022-sgb-upload-guard-b2	COMPLETE	items=1	user_prompt_hash=96edd245`
  - 分支 B3：`2026-10-22T03:00:02Z	exec-20261022-sgb-upload-guard-b3	COMPLETE	items=1	user_prompt_hash=96edd245`
- 2026-10-22 發布前上游已前進（`origin/master` 由 `ee0446b` 到 `7abfcbb`，三個他 session 的 commit，其中 `STATE.md` 與本項同時改）：先 `git fetch` 再把 `origin/master` 併入 worktree（`7bb7424`，`STATE.md` 兩列各自新增，皆保留），之後才發布。這正是守門要擋的情境。
- 2026-10-22 第一次發布被自己的守門擋下（fail-closed 正確運作，但原因是缺陷）：`New-RemoteGitRunner` 用 `.GetNewClosure()`，以 `&` 在行程內呼叫 backend（包裝層即是這樣呼叫）時找不到 `Get-ShQuote`，所有受守門的上傳都被拒（`-File` 子行程呼叫的 Live 測試沒覆蓋到）。補 `tests/self/upload-guard-runner-scope.ps1`：RED（`execution/red-runner-scope.txt`，exit 1，Get-ShQuote 無法辨識）→ 去掉 `.GetNewClosure()` 後 GREEN（`execution/green-runner-scope.txt`）。屬 B1 的缺陷修正，在 Contract 範圍內（準則：每條上傳路徑都經守門且放行/拒絕正確），版本維持 v2.22.0（尚未發布過）。
- 2026-10-22 發布結果：同一指令（修正後）第二次執行成功，上游 `origin/master` `7abfcbb` → `0bcda2f3f77b63939e1c84c56641d79b4115ade0`（`git push origin` 輸出 `7abfcbb..0bcda2f HEAD -> master`，`PUBLISHED sha: 0bcda2f`）；守門稽核行 `action=sync-upload-ahead base=7abfcbb upstream=7abfcbb result=allow`；`verify-published` 輸出 `OK verify-published: commit 0bcda2f... is in origin/master`。NAS 主樹仍停在 `7abfcbb`（落後上游，依規則不動）。發布內容為 worktree HEAD `e4d15ed` 的樹（相對上游 55 個檔、1 個刪除）。
- 2026-10-22 本機 clone 的 `origin` 指向 NAS 主樹而非真上游，`fetch-upstream-ref` 以它為 LocalRepo 抓不到 `0bcda2f`；之後的增量發布改用 `publish.ps1 -Since <上次發布的本機 commit> -Base <上次發布的上游 commit>`（BaseCommit 是內容所依據的上游 commit，不是當下的上游 tip）。
- 2026-10-22 發布指令（backend v2.22.0 取自本 worktree，因為已部署的 `~/.claude/scripts/synology-git-backend/` 是 v1.6.0、沒有 `-BaseCommit`）：`powershell -NoProfile -ExecutionPolicy Bypass -File C:\Users\rumilu\.claude\executions\cov-artifacts\exec-20261022-sgb-upload-guard\publish.ps1`（複本 `execution/publish.ps1`）。它對 fetch 後的 `origin/master` 取 `-BaseCommit`、確認是 HEAD 祖先、用 `synology-git-backend.ps1 -Action sync-upload-ahead -TempWorktree -Force -BaseCommit <sha> -FileMapFile <HEAD 相對上游的差異檔> -MessageFile <訊息> -RemoteRoot /home/jenkins/agent-space-rumi`（連線參數 `-RemoteHost rumi725p.synology.me -Port 23231 -SshUser root -SshKey id_ed25519`）；`-Force` 不放行守門，守門以 `-BaseCommit` 比對上游。

## 總檢查前的腳本輸出

check-contract-ready：

```text
powershell -NoProfile -File skills/project-run/script/check-contract-ready.ps1 -ItemPath <this item>
GREEN: Contract is ready (13 acceptance criteria, 17 correspondence rows)
```

check-references：

```text
powershell -NoProfile -File skills/project-run/script/check-references.ps1 -RepoRoot . -Paths skill/synology-git-backend,skill/synology-agent-script,project/synology-agent-script-maintain
commands/auto-project-run.md: 路徑都是 NAS 端（`/home/jenkins/...`）的路徑；本機沒有對應 clone 時，用既有的 NAS 存取方式（ssh／`synology-git-backend`）讀寫。
commands/auto-project-run.md: - `agent-workspace`、`agent-space-rumi`：自動 commit，push 走 `synology-git-backend`。
commands/close-check-rumi.md: - NAS 端有未提交異動且已逐檔確認沒問題 → 在 NAS 端原生 `git commit -m <msg> --only -- <確認的路徑>` 只 commit 這些檔案，再 `push` 到上游，不透過 `synology-git-backend.ps1` wrapper（透過本機 git-bash 呼叫已知有假成功風險）；工作區有被跳過的他人 WIP 時不用 `pull --rebase`，push 被拒就跳過並記錄。
commands/close-check-rumi.md: > 1. Intent 2 中不需要 LLM 介入的固定動作 → 立刻加入待辦存到 `/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain`，不等使用者回覆、這層沒有前提條件。「加入待辦」只是記錄該動作存在，跟「動手解決該動作本身」是兩件事——後者仍需使用者另外裁示，不因為前者已無條件執行而跳過。寫完 item 後、發布前，對該目標專案跑 `skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath <目標專案目錄> -FixOrphan`（腳本對任一專案通用），讓 `STATE.md` 有對應索引列，並與新 item 同一個 commit 發布；exit 非 0 不發布。
commands/close-check-rumi.md: > 3. 只刪零價值本地檔：本地檔無額外價值，或已完成封存 → 才可刪除。「遠端已有 commit」不算零價值的理由。能確定用不到 → 直接刪除；刪除本身有疑慮（無法確認是否仍被排程工作／其他 session／未來計畫依賴，或單純無法百分之百確認零價值）→ 不必停下來問使用者，直接用 `synology-agent-script` 的 `archive-move` action（壓縮→搬到 NAS 網路分享→雜湊核對→核對通過才清空本機）處理。
commands/close-check-rumi.md: > 1. Intent 2 中不需要 LLM 介入的固定動作 → 立刻加入待辦存到 `/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain`，不等使用者回覆、這層沒有前提條件。「加入待辦」只是記錄該動作存在，跟「動手解決該動作本身」是兩件事——後者仍需使用者另外裁示，不因為前者已無條件執行而跳過。寫完 item 後、發布前，對該目標專案跑 `skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath <目標專案目錄> -FixOrphan`（腳本對任一專案通用），讓 `STATE.md` 有對應索引列，並與新 item 同一個 commit 發布；exit 非 0 不發布。
commands/offload-plan.md: 用 `synology-git-backend` 發布 token-saving 的變更（agent-workspace），只帶這次動過的路徑。不碰別人的未提交內容。
commands/offload-plan.md: - 用 synology-git-backend 發布，只帶明確的路徑清單。發布後跑 /space-verify，確認結果是 OK。
commands/offload-plan.md:    - `synology-agent-script`（`git-sync-status`／`ff`／`test-merge`／`upload-ahead` 等）
commands/sgb-spec-gate.md: description: Check synology-git-backend against Synology-git-backend-SPEC.md - run the mechanical script, then answer sgb-2..9 yes/no with evidence.
commands/sgb-spec-gate.md: 1. Load the `synology-git-backend` SKILL and read its `## SPEC gate (/sgb-spec-gate)` section. The yes/no and evidence rules are owned by `[[gate]]`; do not restate them.
commands/sgb-spec-gate.md:    Baseline mode: add `-BaselineFile "<skill-root>\tests\spec-gate\baseline-subjects.txt"`. The script then prints `NEW <check-id> <subject>` for a violation the baseline does not list and `STALE <check-id> <subject>` for a baseline entry that no longer occurs; exit 3 = NEW, exit 4 = STALE only, exit 1 = only baselined violations remain, exit 0 = none remain, exit 2 = usage error. Run it with the baseline before publishing any change to `synology-git-backend.ps1`; the baseline file may only shrink.
commands/sgb-spec-gate.md: Arguments: `<SpecPath> [BaseRef]` (SpecPath defaults to the SPEC in the synology-agent-script-maintain project; BaseRef is the commit the work started from).
commands/sgb-spec-gate.md: Arguments: `<SpecPath> [BaseRef]` (SpecPath defaults to the SPEC in the synology-agent-script-maintain project; BaseRef is the commit the work started from).
project/synology-agent-script-maintain/README.md: - `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
project/synology-agent-script-maintain/README.md: - 追蹤並協調 `synology-agent-script` 與 `synology-git-backend`（線上端 CLI，遠端讀寫/發布的實際執行者）
project/synology-agent-script-maintain/README.md: - 維護 `synology-agent-script`（本地端 agent CLI；前身依序為 `synology-git-tools`（2026-09-04 改名前）→
project/synology-agent-script-maintain/README.md:   `synology-agent-workspace`（2026-09-04～2026-09-21）→ 現名 `synology-agent-script`（2026-09-21 起））
project/synology-agent-script-maintain/README.md: - 追蹤並協調 `synology-agent-script` 與 `synology-git-backend`（線上端 CLI，遠端讀寫/發布的實際執行者）
project/synology-agent-script-maintain/README.md: - 稽核對象是 `permission-lifecycle` SKILL（allow 彈跳視窗），不是 `synology-agent-script` 本身；併入本專案的理由是目標讓「需要 allow 彈跳視窗」的操作步驟集中到 `synology-agent-script`，使 allow rule 只要允許 `synology-agent-script` 就能涵蓋大部分範圍（2026-09-25 使用者裁示），故在此一併追蹤，而非兩案分開各自維護
skill/permission-lifecycle/README.md: - agent-workspace 與 agent-space-rumi 兩個 repo 經 synology-git-backend 發布時帶 -Force 不需在對話打「允許」，hook 直接放行並記到 whitelist-log；其他 repo、其他指令或夾帶其他 -Force 的串接指令仍需「允許」（v1.22.0）。
skill/permission-lifecycle/SKILL.md: **Migration background** (v1.6.0): before v1.5.4 this section had a built-in Script Gateway SOP + an "add a rule vs. wrap a script" decision table. On 2026-08-02 a diagnostic pass over the exec-log's 384 entries and 14 `[NO RULE]` entries found **zero candidates matching "dynamic -> wrap in script"** -- every dynamic pattern had already been pre-processed by asset-governance into a `.ps1`/`.exe` asset (`synology-git-backend.ps1`, `asset-governance-workflow.ps1`, `claude-allow-click.exe`, ...). What was left on the permission-lifecycle side was either "already a script but without blanket-rule coverage" or a "fixed CLI" -- both just need a rule added, so §A's provisions had no remaining use. Moving the section out lets each asset own a single responsibility.
skill/permission-lifecycle/SKILL.md: | (a) Raw ssh git write against `git.synology.inc` (`rumilu/claude-skills`) | `ssh` + `git.synology.inc` (quote-stripped scan) **and** `rumilu` + `commit\|push\|receive-pack` (raw, unstripped command) | Use `synology-git-backend.ps1 -Action write` / `push-files` instead -- raw ssh writes bypass its taxonomy check, stale-baseline guard, and mutex-lock atomicity. (The existing git-guard hook deliberately exempts `rumilu/` per Q2; this is a separate, narrower rule, not a modification of that one.) |
skill/permission-lifecycle/SKILL.md: **Rule (b) standing exemption (v1.22.0, user ruling 2026-10-16)**: a `synology-git-backend.ps1` call whose `-RemoteRoot` is `/home/jenkins/agent-workspace` or `/home/jenkins/agent-space-rumi` may carry `-Force` without the in-chat keyword (`Test-StandingForceAuth`, repo list `$StandingForceRepos` in the hook). It applies only when `-Force` occurs exactly once in the whole command, inside the backend call's own segment (the text after the script token, cut at `;`, `|`, `&&` or a newline), and that segment has exactly one `-RemoteRoot` naming an allowed repo; any other shape falls back to the keyword check. Each pass appends one `whitelist-log.jsonl` entry with `whitelistReason` `synology-git-backend-standing-auth`, so `whitelist-log-groups` shows how often it fires. The agent still checks the baseline criterion (remote head == local parent and remote file hashes == parent blobs) before using `-Force`; the exemption only removes the per-publish keyword turn. Other repos (agent-framework, agent-knowledge, ...) keep the keyword requirement.
skill/permission-lifecycle/archive/v1.6.2/SKILL.md: **遷出背景**（v1.6.0）：v1.5.4 前本節內建 Script Gateway SOP + 「加 rule vs 包 script」判準表。2026-08-02 診斷 exec-log 384 筆、`[NO RULE]` 14 條，**符合「動態→包 script」的候選為零**——所有動態 pattern 都已被 asset-governance 前置處理成 `.ps1`／`.exe` 資產（`synology-git-backend.ps1`、`asset-governance-workflow.ps1`、`claude-allow-click.exe` …），permission-lifecycle 這頭剩下的都是「已是 script 但沒 blanket rule 覆蓋」或「固定 CLI」，加 rule 即可，§A 條文無用武之地。條文遷出讓職責回歸單一。
skill/permission-lifecycle/archive/v1.7.0/SKILL.md: **遷出背景**（v1.6.0）：v1.5.4 前本節內建 Script Gateway SOP + 「加 rule vs 包 script」判準表。2026-08-02 診斷 exec-log 384 筆、`[NO RULE]` 14 條，**符合「動態→包 script」的候選為零**——所有動態 pattern 都已被 asset-governance 前置處理成 `.ps1`／`.exe` 資產（`synology-git-backend.ps1`、`asset-governance-workflow.ps1`、`claude-allow-click.exe` …），permission-lifecycle 這頭剩下的都是「已是 script 但沒 blanket rule 覆蓋」或「固定 CLI」，加 rule 即可，§A 條文無用武之地。條文遷出讓職責回歸單一。
skill/synology-agent-script/README.md: - skills-delete performs the asset-set-mandated archive flow (remote tar.gz to 08-archive/skill/, original path removed, committed, pushed) through synology-git-backend.ps1's `write` (archive upload, independent call) + `remove-commit` (original path removal and commit+push, atomic within a single remote-lock hold) actions -- see SKILL.md "skills-delete implementation note" for why write stays a separate call and what the prior three-step (write/remove/publish) design's failure gap was
skill/synology-agent-script/README.md: - All actions share a single config file; synology-git-backend.ps1 handles SSH transport
skill/synology-agent-script/SKILL.md: description: Unified agent CLI for general local file operations on this machine (skills-* / memory-* / archive-move / guarded-replace / git-sync-* actions). Split out of synology-git-tools -- git-* and todo-* responsibilities live elsewhere (synology-git-backend.ps1 directly, or script-steward.ps1). Boundary: this script owns local file manipulation and plain (non-git) file transfer to NAS shares, plus the local-clone-vs-NAS sync orchestration (git-sync-*) that calls into the backend for its NAS-side leg; synology-git-backend.ps1 owns the git/ssh-backed mutations themselves. The two collaborate (e.g. skills-delete and git-sync-* both call into the backend) but don't duplicate each other's scope.
skill/synology-agent-script/SKILL.md: a plain UNC network-share path -- no git/ssh, no synology-git-backend.ps1
skill/synology-agent-script/SKILL.md: asset's boundary (synology-git-backend.ps1 owns anything that needs a
skill/synology-agent-script/SKILL.md: `git-sync-upload-ahead -TempWorktree` (v1.3.6+, opt-in) forwards the switch to the backend's `sync-upload-ahead -TempWorktree` (publish via a throw-away detached worktree when the NAS main tree is dirty with unrelated changes; see synology-git-backend v2.15.0 for refusal rules and caveats). Without it nothing changes.
skill/synology-agent-script/SKILL.md: the original path, commit, push) through `synology-git-backend.ps1`'s
skill/synology-agent-script/SKILL.md: name: synology-agent-script
skill/synology-agent-script/SKILL.md: # synology-agent-script
skill/synology-agent-script/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-agent-script.ps1` and its actions below; this SKILL.md is the entry map, not the runtime.
skill/synology-agent-script/SKILL.md: All actions are invoked via `synology-agent-script.ps1 -Action <name>`.
skill/synology-agent-script/SKILL.md: Default config path: `%APPDATA%\synology-agent-script\config.json`
skill/synology-git-backend/README.md: # synology-git-backend
skill/synology-git-backend/README.md: - 這是 script 資產（class: script），主體是 `synology-git-backend.ps1`，透過 SSH 對 Jenkins host 上的 git working tree 做遠端 git 操作，服務 `asset-storage-path` SKILL 的 synology-git backend 契約
skill/synology-git-backend/README.md: - `synology-git-backend.ps1` 提供 26 個契約動作（status / read / write / list / remove / move / publish / describe / rev-parse / diff-paths / find / grep / log / archive-plan / revert-and-sync / push-files / verify-published / delete-branch / write-commit / remove-commit / nas-rev-sync / nas-commit-native / sync-upload-ahead / rebase-continue / merge-ff / fetch-upstream-ref），寫入類動作全部帶 baseline-guard（`remove`/`remove-commit`/`nas-commit-native` 除外——刪除操作、以及直接 commit 既有 dirty 內容的操作，沒有單一「新內容」blob 可比對雜湊，語意由 SKILL.md 定義）
skill/synology-git-backend/README.md: - Header 版本、`describe` 輸出的 `version`、SKILL.md frontmatter `version` 三處必須一致；三者目前已一併收斂到 v2.22.0（v2.22.0 新增 Upload guard（見下一條）；v2.21.0 新增 Upstream baseline rule（見下一條）；v2.20.0 新增 `read -Ref`：`-Action read -Ref <ref>` 讀取該 ref 已 commit 的內容並登記同一基準的 baseline，詳見下一條；v2.19.0 新增 `merge-ff`：NAS 主工作樹乾淨時，用 `git merge --ff-only` 把 NAS 側分支（裸名稱）或剛 fetch 的上游（`origin/<目前分支>`）快轉進目前分支，不 push；髒樹、detached HEAD、分支不存在、非 HEAD 後代一律拒絕；`delete-branch` 遇到上游沒有的 NAS 專屬分支時略過第二跳、仍刪本地；測試 `tests/merge-ff.tests.ps1`（live NAS 拋棄式 repo）；v2.18.1 為 `rebase-continue` 推送補強：卡住期間上游前進導致 push 被拒時，照 publish 的 pull 步驟（`pull --rebase --autostash`）整合一次再推，整合又衝突就停在 rebase 中並列出未合併檔，改好後再跑一次；已無 rebase 但有未推 commit 時直接走推送段、不需 `-Paths`；測試 `tests/rebase-continue.tests.ps1` R5／R6；v2.18.0 新增 `rebase-continue`：NAS 主工作樹停在 rebase 衝突時，先用 `write` 把衝突檔改好，再用本動作收尾；`-Paths` 必須剛好等於未合併檔清單、檔內不得殘留衝突標記，才會 `git add`＋`rebase --continue`＋依分支名 push，取代「請使用者允許原生 ssh」；測試 `tests/rebase-continue.tests.ps1`（live NAS 拋棄式 repo）；v2.17.1 為純文件：SKILL.md 新增 Bash 工具呼叫慣例——一律以 `powershell -NoProfile -File "<入口>" -Action ...` 直接呼叫入口，不用變數前綴＋`-Command "& $backend"`、不加 `export MSYS_NO_PATHCONV` 前綴，才會命中既有 `-File` allow rule，不新增任何 allow rule；測試 `tests/self/synology-git-backend-call-convention-v2171.ps1`；v2.17.0 為 publish 的 pull 步驟改成 `git pull --rebase --autostash origin <目前分支>`：peer session 的 unstaged／staged 髒檔不再造成 `cannot pull with rebase: You have unstaged changes`，多值 `branch.<n>.merge` 不再出現 `Cannot rebase onto multiple branches`；push 同樣指定分支名（含 `-SkipRebase`／staged 殘留而跳過 rebase 時，只要分支存在於 origin）；detached HEAD 或分支不在 origin 時退回不帶分支名的 `--autostash` 並印 WARNING；autostash 無法乾淨還原時保留 stash 並印 WARNING、commit 仍會推送；peer 原本已 staged 的變更經 autostash 還原後變成 unstaged（內容與刪除都保留，只是 index 狀態需重新 add）；`-SkipRebase` 不跑 pull 的行為不變；測試 `tests/publish-pull-autostash.tests.ps1`（live NAS 拋棄式 repo）；v2.16.0 新增連線參數預設身分：`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` 省略時由 `identity-defaults.ps1` 的 `Resolve-IdentityDefaults` 從 backend 自己的 `%APPDATA%\synology-git-backend\config.json`（`remoteHost`/`port`/`sshUser`/`sshKey`；環境變數 `SGB_CONFIG_PATH` 可覆寫路徑）補齊，只讀這一份檔、不讀其他資產的 config；顯式參數永遠優先；`-RemoteRoot` 永遠不從 config 補、仍須明示；config 不存在或缺欄位時報錯並點名欄位與預期路徑；測試 `tests/identity-defaults.tests.ps1`（離線）與 `tests/identity-defaults-live.tests.ps1`（唯讀 live，NAS 不可達時 SKIP）；v2.15.0（v2.15.0 新增 opt-in `sync-upload-ahead -TempWorktree`：NAS 主工作樹有無關髒改動時改走一次性 detached worktree 發布；僅在髒檔與上傳/刪除範圍重疊時拒絕；`-SkipRebase` 在此模式無效、NAS 本地分支會落後 origin 直到下次 pull（`read`/`verify-published`/`diff-paths`/`nas-rev-sync` 在此之前看到舊內容）、dirty probe 與建 worktree 之間有 TOCTOU 視窗、與 peer 共用 `.git` 的 ref/worktree 鎖仍可能衝突；稽核寫入 `publish-tempworktree-audit.log` 或 `-AuditLogPath`；wrapper 一律傳 `-Force`；預設行為不變；v2.14.1 為 publish 大量 `-Paths` 分塊；v2.14.0 為 `remove`/`remove-commit` 順手清掉變空的父目錄、`write`/`write-commit` 上傳後驗證遠端檔案大小；v2.12.0 新增 `nas-rev-sync`/`nas-commit-native`/`sync-upload-ahead` 三個動作時 bump；v2.13.0 為 publish 已 staged 刪除／rename 舊路徑修復；v2.13.1 為 Git Bash `-RemoteRoot` 路徑被 MSYS 改寫的自動還原；v2.13.2 為 Git Bash 本機路徑參數 `/c/...` 自動轉 `C:\...`）
skill/synology-git-backend/README.md: - v2.22.0 新增 Upload guard：整檔上傳會取代上游那一份，所以 `write`、`write-commit`、`push-files`、`sync-upload-ahead`（含 `-TempWorktree`）、`archive-plan` 都要以 `-BaseCommit <sha>` 宣告檔案的編輯起點 commit（`read -Ref` 印出的 sha，或自己 clone 裡 `git merge-base <上游> HEAD`）。上傳前 backend 先 fetch 上游；檔案已在上游、上傳內容又不是上游本身的內容時，沒有 `-BaseCommit` 或上游自該 commit 起改過該檔就拒絕，訊息以 `upload-guard` 開頭並印出上游改過的行，請 `read -Ref` 後把自己的改動疊上去再上傳；新檔（上游沒有）不需基底。此檢查不受強制旗標影響，也不依賴 `.basehash`（`.basehash` 只證明最後一次讀取，不證明編輯起點）。每次呼叫寫一行 audit（`[upload-guard]`、action、force、base、上游 sha、root、path、result）到腳本旁的 `upload-guard-audit.log` 或 `-AuditLogPath`。舊版 backend 不認得 `-BaseCommit` 會因未知參數而拒絕（fail closed）；已部署的舊副本（例如 `~/.claude/scripts/synology-git-backend/` 的 v1.6.0）無法由本 repo 改正，要靠部署更新。wrapper `git-sync-upload-ahead`（v1.3.8）自己帶 `-BaseCommit`。測試 `tests/self/upload-guard-behavior.ps1`、`tests/self/upload-guard-static.ps1` 與 live `tests/upload-guard.tests.ps1`
skill/synology-git-backend/README.md: - v2.20.0 新增 `read -Ref`：NAS 主工作樹落後上游、又因 peer 未提交的追蹤檔讓 `merge-ff` 被拒時，`-Action read -Ref <ref> -RemotePath <p> -LocalFile <f>`（例如 `-Ref origin/master`；ref 以上游名開頭時先 fetch）取回該 ref 已 commit 的內容並登記該內容的 sha256 baseline，與 `sync-upload-ahead -TempWorktree` 比對的基準相同，之後寫入即可成功；只讀主樹、不動 peer 的檔案；`-LocalFile` 必填、ref／路徑字元檢查、任何失敗都不留下載檔與 `.basehash`（fail closed）；一般 `read` 行為不變；`-TempWorktree` 寫入因 baseline 被拒時，訊息會點名 `read -Ref`；測試 `tests/read-ref.tests.ps1`（live NAS 拋棄式 repo）與 `tests/self/synology-git-backend-read-ref-v2200.ps1`（靜態）
skill/synology-git-backend/README.md: - MEMORY `[[reference-asset-storage-path-synology-git-backend-script]]` 是本機安裝路徑的權威來源；原本記載在此的兩筆舊 MEMORY slug 經 2026-10-02 全文搜尋確認已不存在、已從 SKILL.md 的 Related MEMORY slugs 表移除（細節見 SKILL.md 同表下方附註）；呼叫慣例請見本檔下方「呼叫慣例與已知陷阱」一節
skill/synology-git-backend/README.md: - 本資產完成一輪更新後，須 publish 到 claude-skills repo 遠端 `03-skills/tools/synology-git-backend/`（README / USER-PROMPT / SKILL / .ps1 / hooks / tests），本機 `.basehash` sidecar 同步 refresh
skill/synology-git-backend/README.md: - 除本路徑外另有兩個實體部署點（`06-utils/claude-tools/synology-git-backend.ps1` 與本機非 git 管控的 `C:\Users\User\.claude\tools\synology-git-backend\synology-git-backend.ps1` 執行時實際使用的 runtime 副本，2026-09-20 修正——原記載的 `C:\ClaudeCode\work-script\...` 路徑已不存在，屬過期記錄）；三者是否收斂為一份、各自現況與消費者，見 `07-plans/synology-git-backend-upload-reliability/` 的 Evidence
skill/synology-git-backend/README.md: - SPEC gate 的回歸防線：`tests/spec-gate/check-sgb-spec.ps1 -BaselineFile tests/spec-gate/baseline-subjects.txt` 把違規逐項（SUBJECT 內容鍵）與已提交的基準比對，新增違規為 `NEW`（exit 3）、基準已不再出現的為 `STALE`（exit 4）；基準檔只減不增，由 `tests/self/synology-git-backend-spec-gate-no-new.ps1` 經 `run-self-tests.ps1` 強制。
skill/synology-git-backend/README.md: - 與本體 `synology-git-backend.ps1` 同資料夾下的獨立新檔案，**不修改、不依賴**本體的
skill/synology-git-backend/README.md:   `agent-space-rumi/project/synology-agent-script-maintain/items/` 下
skill/synology-git-backend/README.md:   `agent-space-rumi/project/synology-agent-script-maintain/items/` 下
skill/synology-git-backend/SKILL.md: name: synology-git-backend
skill/synology-git-backend/SKILL.md: description: PowerShell script asset -- synology-git backend for asset-storage-path. Main entry is `synology-git-backend.ps1`; SKILL.md documents capabilities.
skill/synology-git-backend/SKILL.md: # synology-git-backend
skill/synology-git-backend/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-git-backend.ps1` and its 26 contract actions; this SKILL.md is the entry map, not the runtime.
skill/synology-git-backend/SKILL.md: - **identity defaults from own config (v2.16.0+)** -- `-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` may be omitted; `identity-defaults.ps1` (`Resolve-IdentityDefaults`) fills them from `%APPDATA%\synology-git-backend\config.json` (`remoteHost`/`port`/`sshUser`/`sshKey`; env `SGB_CONFIG_PATH` overrides). Explicit params always win; `-RemoteRoot` is never defaulted; a missing/incomplete config errors with the field and path. Only this backend-own file is read.
skill/synology-git-backend/SKILL.md: - **Upload guard (v2.22.0, NEW)** -- a whole-file upload replaces the upstream copy, so `write`, `write-commit`, `push-files`, `sync-upload-ahead` (every mode, `-TempWorktree` included) and `archive-plan` now declare the commit the file was edited from: `-BaseCommit <sha>` (the `ref-commit=<sha>` line printed by `read -Ref`, or `git merge-base <upstream> HEAD` in your clone). Before anything is copied the backend fetches upstream and refuses the upload when the file exists upstream, the upload is not upstream's own content, and either no `-BaseCommit` was given or upstream changed that file after it; the refusal text starts with `upload-guard` and prints the lines upstream changed, so re-read with `read -Ref`, reapply your edit, and upload again. A new file (absent upstream) needs no base. The check never reads the force switch and does not use the `.basehash` sidecar (a sidecar only proves the last read, not the commit the edit started from). Every call writes one audit line (`[upload-guard]`, action, force, base, upstream sha, root, path, result) to `upload-guard-audit.log` next to the script, or `-AuditLogPath`. An older backend rejects the unknown `-BaseCommit` parameter, so a caller that passes it fails closed; a deployed copy older than v2.22.0 (for example the v1.6.0 copy under `~/.claude/scripts/synology-git-backend/`) cannot be repaired from this repo and must be replaced by a deployment. Logic: `Test-UploadBaseCurrent` in `upstream-baseline.ps1`; tests: `tests/self/upload-guard-behavior.ps1`, `tests/self/upload-guard-static.ps1`, Live `tests/upload-guard.tests.ps1`. The wrapper `git-sync-upload-ahead` passes `-BaseCommit` itself (its origin/<branch> tip, v1.3.8).
skill/synology-git-backend/SKILL.md: - **`read -Ref` (v2.20.0, NEW)** -- `-Action read -Ref <ref> -RemotePath <p> -LocalFile <f>` returns `<p>` as committed at `<ref>` (for example `origin/master`; the upstream is fetched first when `<ref>` starts with `<upstream remote>/`) instead of the NAS main-tree working file, and records the sha256 `.basehash` of those bytes. It is the baseline `sync-upload-ahead -TempWorktree` compares against, so it fixes the case where the main tree lags upstream, `merge-ff` is refused because a peer left uncommitted tracked files, and a plain `read` would record the stale main-tree copy (the following write is then refused as "remote changed since you last read it"). The main tree is only read, never touched; peers' files stay as they are. Fails closed: `-LocalFile` is required, `<ref>` and `-RemotePath` are character-checked, and any failure (unknown ref, path missing at the ref, scp error) leaves no downloaded file and no `.basehash`. Plain `read` is unchanged. When a `-TempWorktree` write is refused on a baseline, the message now names `read -Ref`. Live test: `tests/read-ref.tests.ps1`; static test: `tests/self/synology-git-backend-read-ref-v2200.ps1`.
skill/synology-git-backend/SKILL.md: This script always lives alongside this SKILL.md under `.claude\skills\synology-git-backend\`; resolve it relative to `$env:USERPROFILE` rather than hand-typing an absolute path -- that way it keeps working across machines and accounts, and across future relocations.
skill/synology-git-backend/SKILL.md: $backend = Join-Path $env:USERPROFILE '.claude\skills\synology-git-backend\synology-git-backend.ps1'
skill/synology-git-backend/SKILL.md: powershell -NoProfile -File "<home>\.claude\skills\synology-git-backend\synology-git-backend.ps1" -Action <action> -RemoteRoot <repo-abs-path> ...
skill/synology-git-backend/SKILL.md: Why: the permission allow rules match the command prefix `powershell -NoProfile -File *synology-git-backend.ps1*` (and the same with `-ExecutionPolicy Bypass`). Only the direct `-File` shape matches; every wrapped shape misses the rule and prompts. Never answer a prompt storm by adding a broad allow rule for the wrapped shapes (`powershell -Command *`, `export *`, `cd * && git *`) -- that would allow arbitrary commands; fix the call shape instead.
skill/synology-git-backend/SKILL.md: Rule: before any change to `synology-git-backend.ps1` is published, run the script with the baseline file; the run must show neither NEW nor STALE. When a change fixes a baselined violation, remove its lines from `baseline-subjects.txt` in the same change (the baseline may only shrink; never add a line to hide a new violation, fix the backend instead). `tests/self/synology-git-backend-spec-gate-no-new.ps1` enforces this through `run-self-tests.ps1`: it fails on exit 2, 3 or 4.
skill/synology-git-backend/SKILL.md: | `reference-asset-storage-path-synology-git-backend-script` | local install path if it moves |
skill/synology-git-backend/SKILL.md: (2026-10-02: two previously-listed rows, `reference-synology-git-backend-tool` and `reference-sync-tool`, were removed -- an exhaustive search of every `~/.claude/projects/*/memory/*.md` file found no memory entry with either slug as its frontmatter `name`, and no successor slug covering the same content (version/capabilities/refresh-SOP/call-convention, or the "preferred tool" version note). If a replacement memory entry is created later, re-add a row for it here.)
skill/synology-git-backend/SKILL.md: - **`sync-upload-ahead -TempWorktree` (v2.15.0+, opt-in)** -- when the NAS main working tree is dirty with unrelated changes (default mode refuses), add `-TempWorktree`: the backend probes `git status --porcelain --untracked-files=all`, REFUSES (before any scp) only if a dirty path overlaps the upload/delete scope (rename old half and directory prefixes included), otherwise creates a detached worktree `/tmp/sgb-wt-<id>` on `origin/<branch>`, does baseline/scp/`git rm`/commit there, pushes `HEAD:<branch>` (one fetch+rebase retry on rejection, second failure throws) and always removes the worktree (`finally`, plus `git worktree prune` for orphans). Taxonomy, the remote lock and its heartbeat stay on the MAIN `-RemoteRoot`. Audit line `[temp-worktree]` goes to `-AuditLogPath` or `publish-tempworktree-audit.log` beside the script (gitignored). Caveats: `-SkipRebase` has no effect; the NAS local branch lags origin afterwards, so `read` / `verify-published` / `diff-paths` / `nas-rev-sync` on the main tree see stale content until its next pull; a TOCTOU window exists between the dirty probe and worktree creation, and shared `.git` ref/worktree locks can still conflict with peers. The `synology-agent-script` wrapper always passes `-Force`. Default behavior (no switch) is unchanged.
skill/synology-git-backend/SKILL.md: - `synology-agent-script` SKILL -- calls this script's `write`/`remove`/`publish` for its `skills-delete` action
```

補記（上方「總檢查前的記錄」之外新增列出的關聯檔）：commands/auto-project-run.md、commands/offload-plan.md 仍成立（只寫發布走 synology-git-backend 與 upload-ahead，未列參數）；project/synology-agent-script-maintain/README.md 仍成立（描述追蹤範圍，不涉參數）；skill/permission-lifecycle/README.md 仍成立（allow／白名單判斷以指令前綴與 repo 為準，新增 -BaseCommit 不影響）。

run-self-tests（synology-git-backend）：

```text
powershell -NoProfile -File skills/execute-item/script/run-self-tests.ps1 -AssetPath skill/synology-git-backend
RED check-remote-sync-paths-and-eol.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
RED run-regression-pull-autostash.ps1: timeout after 120s
RED synology-git-backend-bullet-2.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
RED synology-git-backend-call-convention-v2171.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
GREEN synology-git-backend-merge-ff-v2190.ps1
RED synology-git-backend-new-coauthoredby-fallback-removed.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
RED synology-git-backend-new-companion-connection-defaults.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
RED synology-git-backend-new-companion-contract-plan-pointer.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
RED synology-git-backend-new-companion-no-modify-main.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
RED synology-git-backend-new-companion-stat-truncation-trap.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
RED synology-git-backend-new-companion-two-interfaces.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
RED synology-git-backend-new-identity-defaults-v2160.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
GREEN synology-git-backend-new-invoke-publishcore-staged-fix.ps1
GREEN synology-git-backend-new-local-path-normalizer-v2132.ps1
RED synology-git-backend-new-native-publish-verify-recommend.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
GREEN synology-git-backend-new-publish-staged-deletion-v2130.ps1
GREEN synology-git-backend-new-remote-root-normalizer-v2131.ps1
RED synology-git-backend-new-section-summary.ps1: network/remote command in source ('synology-git-backend'); a self-test only reads the local working tree
RED synology-git-backend-pull-autostash-v2170.ps1: network/remote command in source ('git pull'); a self-test only reads the local working tree
GREEN synology-git-backend-read-ref-v2200.ps1
RED synology-git-backend-rebase-continue-v2180.ps1: network/remote command in source ('ssh'); a self-test only reads the local working tree
GREEN synology-git-backend-spec-gate-no-new.ps1
GREEN upload-guard-behavior.ps1
GREEN upload-guard-runner-scope.ps1
GREEN upload-guard-static.ps1
GREEN upstream-baseline-behavior.ps1
GREEN upstream-baseline-static.ps1
SELF-TESTS: run=27 green=12 red=15
```

run-self-tests（synology-agent-script）：

```text
powershell -NoProfile -File skills/execute-item/script/run-self-tests.ps1 -AssetPath skill/synology-agent-script
GREEN archive-move-cwd-guard.ps1
GREEN archive-move-dest-config.ps1
GREEN get-config-backfills-missing-fields.ps1
RED local-readme-matches-remote-noop-confirmed.ps1: network/remote command in source ('ssh'); a self-test only reads the local working tree
GREEN nas-leg-msys-warning.ps1
GREEN nas-unreachable-classification.ps1
GREEN ps1-ascii-and-portability.ps1
GREEN readme-describe-manifest-actions.ps1
RED readme-shared-config-backend-transport.ps1: network/remote command in source ('SSH'); a self-test only reads the local working tree
GREEN readme-skills-actions-and-delete-archive.ps1
GREEN script-version-v1-3-8.ps1
GREEN skill-md-seven-classifications.ps1
RED synology-git-backend-invariants-reverified.ps1: network/remote command in source ('git fetch'); a self-test only reads the local working tree
GREEN upload-guard-wrapper-base-commit.ps1
SELF-TESTS: run=14 green=11 red=3
```

- 2026-10-22 /gate-qa 第一輪（A、B、C 三組）：15.4（Live 逐案例 RED/GREEN）、15.7（文件指向 deployment-copies item）、15.11（腳本輸出補記）、15.12（發布指令）答 no，其餘 yes。已補：`execution/{red,green}-live-percase.txt`、SKILL.md／README.md 加 `todo-backend-v2130-other-deployment-copies-sync-20261007` 指向、腳本輸出補入「總檢查前的記錄」；發布後補指令再重問這四題。另 note：Live 測試會在資產目錄留下被忽略的 `publish-*-audit.log`，使 `upstream-baseline-behavior` 偶發 RED；已清除，run-self-tests 回 run=26 green=11 red=15（與紀錄相同）。
- 2026-10-22 /gate-qa 第二輪（只重問第一輪答 no 的 15.4、15.7、15.11、15.12；A 組 15.4 與 15.7、B 組 15.11 與 15.12，各一個 fresh 唯讀 subagent）。答案行（原文）：
  - `qa-15.4: yes` `tests/upload-guard.tests.ps1`（標 Live 與 SPEC-8.6）含 G1 到 G5（write、write-commit、push-files、sync-upload-ahead、`-TempWorktree`）、G6（archive-plan）、G7（既有檔無 `-BaseCommit`），各自對 bare 上游驗證；證據 `execution/red-live-percase.txt` 13 行 `[CASE] … FAIL`、`execution/green-live-percase.txt` 與 `execution/green-live-after-runner-fix.txt` 全部 `[CASE] … PASS`。
  - `qa-15.7: yes` `upload-guard-static.ps1` 與 `upload-guard-wrapper-base-commit.ps1` 皆 GREEN；backend `SKILL.md`、`README.md` 寫明 v1.6.0 複本無法由 repo 修並指向 `todo-backend-v2130-other-deployment-copies-sync-20261007`。
  - `qa-15.11: yes` `execution/check-references.txt` 的 9 個關聯檔都有「仍成立／已修」一行；後續補跑又列的 4 個也有；重跑 `check-gate-ready.ps1 -BaseRef 7abfcbb` 為 `INVENTORY OK`，`check-state-items-consistency.ps1` 無輸出 exit 0。
  - `qa-15.12: yes` Session Log 有發布只經 `synology-git-backend`、未動 NAS 主樹與他人檔案的紀錄、發布指令與結果（`7abfcbb` → `0bcda2f`，`verify-published` OK）。
  - note（15.7）：`synology-agent-script` 的 SKILL／README 沒有重述舊複本無法強制的那句，只有 backend 文件有；已另立 `todo-sgb-wrapper-docs-old-copy-sentence-20261022`。
  - note（15.11）：Session Log 預告的 `check-gate-ready -BaseRef 7abfcbb` 輸出未記；已補在下一行。
  其餘題目沿用第一輪的 yes 答案：`qa-15.1`、`15.2`、`15.3`、`15.5`、`15.6`、`15.8`、`15.9`、`15.10`、`15.13`、`16`、`17`、`18`、`19`、`20`（第一輪原文在本 session 的 subagent 回報中，本項只留此摘要）。
  `GATE qa PASS`（第一輪 4 個 no 已於第二輪全轉 yes，無剩餘 no）。
- 2026-10-22 `check-gate-ready.ps1 -ItemPath <本 item> -RepoRoot . -BaseRef 7abfcbb`（commit `4cf80d3` 之後）：所有項目 OK，`INVENTORY OK: every record the final check reads is in the item (62 changed path(s))`，exit 0。
- 2026-10-22 note 另立的待辦（皆不影響本項結果，已列入 `STATE.md`）：`todo-sgb-wrapper-docs-old-copy-sentence-20261022`、`todo-sgb-read-ref-ref-commit-output-beyond-contract-20261022`、`todo-sgb-live-tests-asset-dir-litter-20261022`、`todo-sgb-archive-vs-archive-plan-wording-20261022`、`todo-sgb-wrapper-base-from-lagging-origin-20261022`。
