---
status: todo
original_date: 2026-10-21
source: /auto-project-run 2026-10-21（對 backend v2.19.0 實跑 /sgb-spec-gate）
spec: ../Synology-git-backend-SPEC.md
---

# backend 修改沒有強制跑 /sgb-spec-gate，且 gate 看不出「新增的違規」

## 觀察到的現象

- `/sgb-spec-gate` 建好後（`3d948d0`），另一 session 發布 backend v2.19.0（`ba39c05`，新增 mutating action `merge-ff`），commit 訊息與 item 都沒有 gate 實跑紀錄。
- 2026-10-21 本輪離線實跑（BaseRef `cd20f30`，執行前後 `git status --porcelain` 相同）：`SUMMARY mismatches=21`，與 v2.18.1 基準**同數**。新 action 的違規被併進既有行：`C03-dryrun` 清單多了 `merge-ff`、`C13-test-markers` 多了 `merge-ff.tests.ps1`、`C09-action-count` 變 25；新增違規不會讓計數增加。
- 同類先例：`rebase-continue`（v2.18.0）也是在沒有 gate 的情況下加入（見 [[todo-sgb-spec-gate-20261020]]「觀察到的現象」）。

## 機制缺口

1. backend 的修改流程（README／SKILL／版本規則）沒有要求每次升版跑 gate。
2. gate 以檢查類別彙總，只回 exit 0／1；在主 item 修完之前恆為 1，「比基準更糟」與「維持基準」分不出來。

## 讓問題不再出現的方向（待 Plan 決定，不在本項先定案）

- gate 加基準比對（例如 `-BaselineFile`，逐 action／逐檔比對），新出現的違規回不同 exit code 或單獨列 `NEW`；基準檔隨主 item 修正逐步縮小（紅燈只減不增）。
- backend 升版規則（`check-version-and-publish-scope` 或 SKILL 的版本規則）要求附 gate 實跑且無 `NEW`。
- 與 [[todo-sgb-publish-contract-spec-20261020]] 的關係：主 item 修完後 gate 會轉 exit 0，那時本項第 2 點自然消失，第 1 點仍需要；若主 item Plan 已涵蓋則在此追記後封存。

## Contract

來源：2026-10-21 `/project-run` 派工原文（逐字見對照表）＋本 item 前文＋核心文件 `../Synology-git-backend-SPEC.md`、`../STATE.md`。範圍判定：既有專案 `synology-agent-script-maintain`，one-shot；Tier 1（共用治理資產 `skill/synology-git-backend`，只動 gate 腳本、其測試、SKILL／README／USER-PROMPT、command、tests/self 一支新測試、基準檔）。起點 commit：`81d7edb`（本機 clone HEAD，工作樹有他 session 的 WIP，本項只動並只 commit 自己的檔案）。

**要處理的機制（不是 21 條違規本身）**：gate 以「檢查類別」彙總違規，新增違規（例如新 action 未讀 `$DryRun`）併進既有行、不增加計數，所以「比基準更糟」與「維持基準」分不出來；且沒有任何流程在 backend 改動時強制跑 gate。本項讓 gate 能逐 subject 比對基準（只減不增），並把「無新增違規」接進既有的強制檢查路徑（`run-self-tests.ps1`，project-run 總檢查的覆蓋底線）。本項不修 backend 本體、不修那 21 條違規。

**目標與產出**：(1) `check-sgb-spec.ps1` 新增 `SUBJECT` 輸出與 `-BaselineFile` 比對（NEW／STALE、新 exit code）；(2) 基準檔 `tests/spec-gate/baseline-subjects.txt`；(3) fixture 測試擴充；(4) `tests/self/synology-git-backend-spec-gate-no-new.ps1`；(5) SKILL／README／USER-PROMPT／command 文件與部署副本；(6) 本 item 內的 Baseline、RED／GREEN 證據、`## Gate baseline run`。

**驗收標準（Acceptance Criteria）**：

1. 【SUBJECT 行】gate 對每一條 `MISMATCH` 另印至少一行 `SUBJECT <check-id> <subject>`（同 check-id）；subject 是穩定鍵：逐 action 名、逐欄位名、逐 status 值、逐檔名、逐程式行「去頭尾空白後的文字（相同文字依序加 `#n`）」而非行號，其餘檢查用固定單一字串。未帶 `-BaselineFile` 時，原有 `MISMATCH`／`INFO`／`OK` 行與 exit 0／1／2 語意不變。證據：`check-sgb-spec.tests.ps1` 的對應案例結果；對現行 backend 實跑輸出存於本 item `## Gate baseline run`，其中每條 MISMATCH 都有同 check-id 的 SUBJECT 行。
2. 【基準比對】`-BaselineFile <path>`（每行 `<check-id> <subject>`，空行與 `#` 開頭行忽略）：本次有、基準無的 subject 印 `NEW <check-id> <subject>`；基準有、本次已無的 subject 印 `STALE <check-id> <subject>`。exit code：有任何 NEW＝3；無 NEW 有 STALE＝4；無 NEW 無 STALE 但 MISMATCH 仍在＝1；無 MISMATCH 且基準無 STALE＝0；基準檔不存在或讀不到＝2。證據：fixture 測試案例的 exit code 斷言。
3. 【基準檔與現況一致】`tests/spec-gate/baseline-subjects.txt` 存在、純 ASCII，內容等於 gate 對現行 backend 的 SUBJECT 集合；`check-sgb-spec.ps1 -SpecPath <SPEC> -BaselineFile tests/spec-gate/baseline-subjects.txt` 的輸出不含 `NEW` 與 `STALE` 行且 exit 1。證據：本 item `## Gate baseline run` 內的完整輸出與 exit code。
4. 【fixture 證明且先見 RED】`check-sgb-spec.tests.ps1` 新增並通過這些案例，且每個案例在實作前先見到失敗（RED）：(a) 在合規 fixture 加一個未讀 `$DryRun` 的新 mutating action，用「加之前」產生的基準比對，得 `NEW C03-dryrun <該 action>` 且 exit 3（對應本 item 的 merge-ff 情境）；(b) 加一個沒有 `# Mode:`／`# SPEC-8.` 標記的新測試檔，得該檔名的 NEW 且 exit 3；(c) 修掉基準內的一項違規，得 STALE 且 exit 4；(d) 不改動時 exit 1 且無 NEW／STALE；(e) 基準檔不存在 exit 2；(f) 不帶 `-BaselineFile` 時行為與 exit code 與舊版相同；(g) 把含違規的程式行往下位移（前面插空行），不產生 NEW 或 STALE。證據：本 item `## RED-GREEN 證據` 的實作前失敗輸出與實作後 `SPEC-GATE-TESTS: ... red=0` 輸出；舊有案例全數仍 GREEN。
5. 【強制路徑】新增 `tests/self/synology-git-backend-spec-gate-no-new.ps1`：用 asset 內的 gate 腳本與已提交的基準檔對 asset 本身實跑，gate exit code 不是 0 或 1（即 NEW、STALE 或用法錯誤）時以非 0 結束，否則 0；來源不含 `run-self-tests.ps1` 判為網路指令的字串（不使 `run-self-tests.ps1` 把它判 RED 而不執行）；不改動 asset 目錄內任何檔案。實作前（基準檔不存在時）它是 RED，實作後 GREEN。證據：`run-self-tests.ps1 -AssetPath skill/synology-git-backend` 的逐測試輸出；實作前 RED 行；該測試 GREEN 行。
6. 【既有自測不變差】`run-self-tests.ps1 -AssetPath skill/synology-git-backend` 的結果：Baseline 記錄（`## Baseline`）中 GREEN 的測試全部仍 GREEN、新增的 `synology-git-backend-spec-gate-no-new` GREEN、RED 的測試名稱集合與 `## Baseline` 記錄的 RED 集合完全相同（基準既有 RED 已另立 [[todo-sgb-selftest-baseline-red-20261021]]，本項不修）。證據：`## Baseline` 與實跑逐測試輸出。
7. 【文件】`skill/synology-git-backend/SKILL.md` 的 `## SPEC gate (/sgb-spec-gate)` 節寫明：基準模式與四個 exit code、NEW／STALE 意義、基準檔路徑、「任何對 `synology-git-backend.ps1` 的修改在發布前須對基準檔跑 gate，不得有 NEW 或 STALE，違規修掉時同步縮減基準檔（只減不增）」、此規則由 tests/self 該測試經 `run-self-tests.ps1` 強制；sgb-1..9 題目編號不變且 sgb-1 仍是 gate exit 0；SKILL 純 ASCII。`README.md` 新增一條目標 bullet 對應此機制；`USER-PROMPT.md` 附加本次使用者原話；`commands/sgb-spec-gate.md` 說明 `-BaselineFile` 用法；部署副本 `~/.claude/commands/sgb-spec-gate.md` 與來源 byte-equal。證據：`grep` 輸出、gate 的 C15／C16 各行為 OK、兩檔 SHA256 相同。
8. 【離線且不污染】gate 與測試離線（來源無 ssh／scp／curl／git 遠端指令；fixture 只用 temp 目錄與本機 git）；執行 gate 與兩套測試前後 `git status --porcelain` 輸出相同。證據：前後比對輸出。
9. 【不碰的範圍】`synology-git-backend.ps1`、`native-publish-verify.ps1`、`hooks/`、呼叫端、`agent-framework`／`agent-knowledge`／`agent-workspace` 三個 repo、allow rule 皆無變更；只 commit 本項自己動過的檔案（工作樹他 session 的 WIP 不入 commit）。證據：`git diff 81d7edb -- <上列路徑>` 為空、commit 檔案清單。
10. 【既有 skill 規則仍成立】`synology-git-backend` 的 `SKILL.md`／`README.md` 既有規則在變更後仍成立：`tests/check-version-and-publish-scope.tests.ps1`、`tests/check-asset-shape.tests.ps1` 結果與基準相同；`[[gate]]`、`[[execute-item]]`、`[[asset-set]]` 的 SKILL／README 規則仍成立（gate 回答格式只引用不複製；asset 檔案形狀符合）。證據：測試輸出與 `check-references.ps1` 輸出（重讀每個關聯檔後的結論）。
11. 【誠信與授權】寫檔只用 Edit／Write；不把強制旗標當解法；發布走 `synology-git-backend` 並顯式傳連線參數，未執行的驗證不描述成已通過；遇需授權事項不繞過 hook、不問使用者允許違規。證據：item Session Log 無繞過紀錄。
12. 【總檢查】新開、未參與的 `qa-coverage-verifier` 經 `[[gate]]` 逐條驗證本 Contract 全部標準並附 evidence；`check-references.ps1`、`check-state-items-consistency.ps1`、`check-gate-ready.ps1` 輸出記錄於 item。證據：QA 答覆與腳本輸出。

**收尾後驗證（不列入總檢查）**：發布後遠端 `verify-published`／`log` 確認本項 commit 已在 NAS 並與 upstream 一致；`done-` 改名、STATE.md 列移到已完成、封存；收尾後再對 NAS 副本重跑一次 gate 加基準檔（exit 1、無 NEW／STALE）並把結果附記進 item。

**使用者原文對照表**：

| # | verbatim sentence | pointer |
|---|---|---|
| R1 | /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-spec-gate-regression-guard-20261021.md | 1 to 7 |
| R2 | 核心文件：/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/Synology-git-backend-SPEC.md、/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/STATE.md | 9, 10 |
| R3 | gate：/home/jenkins/agent-space-rumi/skill/synology-git-backend/tests/spec-gate/check-sgb-spec.ps1（目前對 v2.19.0 為 mismatches=21） | 3, 4 |
| R4 | 相關：/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-spec-gate-20261020/item.md、/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-publish-contract-spec-20261020.md | 9 |
| R5 | 記得我們的處理原則 | 11 |
| R6 | 而且我們要處理機制而不是直接處理問題 | 1 to 7 |
| R7 | project-run 預期就是 agent 可以互相協助補足各自盲點 | 12 |
| R8 | 不需要使用者介入可以產出符合要求的成果 | 8, 11 |
| R9 | 不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩 | 6, 10 |

## State Tracker

- 當前步驟：Contract 已草擬且 `check-contract-ready.ps1` GREEN（`GREEN: Contract is ready (12 acceptance criteria, 9 correspondence rows)`）→ Contract commit → fresh reviewer 審 Contract → Baseline → branches。
- 起點 commit：`81d7edb`。
- 分支表：

| branch | 狀態 | commit | COMPLETE 記錄 |
|---|---|---|---|
| b1-gate-baseline-mode（腳本＋fixture 測試＋基準檔） | PENDING | - | - |
| b2-enforcement-docs（tests/self 測試＋SKILL／README／USER-PROMPT／command／部署副本） | PENDING | - | - |

- 下一步：Contract commit。
- Blockers：無。

## Session Log

- 2026-10-21：本機路徑對應——使用者給的 `/home/jenkins/agent-space-rumi/...` 是 NAS 上的路徑，本機 clone 在 `~/.claude/agent-space-rumi`；本機 HEAD `81d7edb`，落後 origin 4 個 commit、工作樹有他 session 的 WIP（STATE.md 與數個 item 已修改），本項只動、只 commit 自己的檔案。
- 2026-10-21：Contract 起草，`check-contract-ready.ps1` GREEN。決策記錄：(1) 「升版要附 gate 實跑」不新增 hook／共享治理檔，改用既有強制路徑（tests/self 經 `run-self-tests.ps1`，project-run §13 point 4 的覆蓋底線）；(2) STALE 也算失敗（exit 4），這是「紅燈只減不增」的棘輪，否則修好再被重新引入的違規會被基準檔默默放行；(3) subject 用內容鍵而非行號，避免無關的行位移造成假 NEW。
