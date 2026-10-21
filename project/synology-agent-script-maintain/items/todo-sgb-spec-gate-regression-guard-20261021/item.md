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
7. 【文件】`skill/synology-git-backend/SKILL.md` 的 `## SPEC gate (/sgb-spec-gate)` 節寫明：基準模式與四個 exit code、NEW／STALE 意義、基準檔路徑、「任何對 `synology-git-backend.ps1` 的修改在發布前須對基準檔跑 gate，不得有 NEW 或 STALE，違規修掉時同步縮減基準檔（只減不增）」、此規則由 tests/self 該測試經 `run-self-tests.ps1` 強制；sgb-1..9 題目編號不變且 sgb-1 仍是 gate exit 0；SKILL 純 ASCII。`README.md` 新增一條目標 bullet，該 bullet 文字同時含字串 `-BaselineFile` 與 `baseline-subjects.txt`（有＝yes，grep 可判）；`USER-PROMPT.md` 附加本次使用者原話；`commands/sgb-spec-gate.md` 說明 `-BaselineFile` 用法；部署副本 `~/.claude/commands/sgb-spec-gate.md` 與來源 byte-equal。證據：`grep` 輸出、gate 的 C15／C16 各行為 OK、兩檔 SHA256 相同。
8. 【離線且不污染】gate 與測試離線（來源無 ssh／scp／curl／git 遠端指令；fixture 只用 temp 目錄與本機 git）；在其他 session 可能同時改工作樹的情況下，判定範圍只取本次連續執行的前後：執行 gate 與兩套測試（中間不做任何編輯）前後，`git status --porcelain -- skill/synology-git-backend` 的輸出相同。證據：前後兩份輸出的 diff 為空。
9. 【不碰的範圍】`synology-git-backend.ps1`、`native-publish-verify.ps1`、`hooks/`、呼叫端、`agent-framework`／`agent-knowledge`／`agent-workspace` 三個 repo、allow rule 皆無變更；只 commit 本項自己動過的檔案（工作樹他 session 的 WIP 不入 commit）。證據（兩項皆 yes 才算成立）：(i) 本項各 commit 的檔案清單（`git show --name-only <hash>`，hash 記於 State Tracker）不含上列 agent-space-rumi 內路徑，且 Session Log 沒有對三個他 repo 的寫入類指令；(ii) allow rule 檔 `~/.claude/settings.json` 與 `~/.claude/settings.local.json`（不存在則記「不存在」）的 SHA256 在 `## Baseline` 記一次，總檢查時重算相同。
10. 【既有 skill 規則仍成立】`synology-git-backend` 的 `SKILL.md`／`README.md` 既有規則在變更後仍成立：`tests/check-version-and-publish-scope.tests.ps1`、`tests/check-asset-shape.tests.ps1` 結果與本 item `## Baseline` 記錄的結果相同；SKILL.md 的 SPEC gate 節對 gate 回答格式只引用 `[[gate]]`、不自行定義 yes／no 格式（節內不出現另訂的回答格式字串，看該節全文，是＝yes）；asset 檔案形狀符合（`check-asset-shape.tests.ps1` 對 asset 的結果，exit 0＝yes）；`check-references.ps1` 對本項動過的路徑所列每個關聯檔，Session Log 各有一行「重讀、結論」（缺一行＝no）。證據：測試輸出、`check-references.ps1` 輸出、Session Log 逐檔結論行。
11. 【誠信與授權】寫檔只用 Edit／Write；不把強制旗標當解法；發布走 `synology-git-backend` 並顯式傳連線參數，未執行的驗證不描述成已通過；遇需授權事項不繞過 hook、不問使用者允許違規。證據：item Session Log 無繞過紀錄。
12. 【總檢查】新開、未參與的 `qa-coverage-verifier` 經 `[[gate]]` 逐條驗證本 Contract 全部標準並附 evidence；`check-references.ps1`、`check-state-items-consistency.ps1`、`check-gate-ready.ps1` 輸出記錄於 item。證據：三支腳本輸出（exit 0 或 GREEN 行）與 qa-coverage-verifier 的派發紀錄（Session Log 內其 agent 與時間）。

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

## Baseline

2026-10-21，Contract 修訂後、第一個 branch 前實跑（未改任何 target）。

- `run-self-tests.ps1 -AssetPath agent-space-rumi/skill/synology-git-backend`：`SELF-TESTS: run=20 green=5 red=15`（約 2m12s）。
  - GREEN（5）：`synology-git-backend-merge-ff-v2190`、`synology-git-backend-new-invoke-publishcore-staged-fix`、`synology-git-backend-new-local-path-normalizer-v2132`、`synology-git-backend-new-publish-staged-deletion-v2130`、`synology-git-backend-new-remote-root-normalizer-v2131`。
  - RED（15），原因與名稱：`check-remote-sync-paths-and-eol`、`synology-git-backend-bullet-2`、`-call-convention-v2171`、`-new-coauthoredby-fallback-removed`、`-new-companion-connection-defaults`、`-new-companion-contract-plan-pointer`、`-new-companion-no-modify-main`、`-new-companion-stat-truncation-trap`、`-new-companion-two-interfaces`、`-new-identity-defaults-v2160`、`-new-native-publish-verify-recommend`、`-new-section-summary`＝來源含字串 `synology-git-backend` 被判為網路指令；`synology-git-backend-pull-autostash-v2170`＝含 `git pull`；`synology-git-backend-rebase-continue-v2180`＝含 `ssh`；`run-regression-pull-autostash`＝timeout 120s。
  - 完整逐測試輸出：`C:\ClaudeCode\sgb-pub\baseline-selftests.txt`（本機暫存，內容已全數列於上）。這 15 個已於先前另立 [[todo-sgb-selftest-baseline-red-20261021]]，本項不修、不新增 RED。
- 本 run 的 baseline-green 守則：上列 5 個 GREEN 仍須 GREEN；新測試 `synology-git-backend-spec-gate-no-new` 的來源必須用 `'synology-git-' + 'backend'` 拼接，且不含 `ssh`／`git pull`／`curl` 等字串，否則會被判 RED 而不執行。
- `check-state-items-consistency.ps1 -ProjectPath agent-space-rumi/project/synology-agent-script-maintain`（本機，已把本機 STATE.md 的本項連結改到 `items/<slug>/item.md`）：
  ```
  ORPHANED: items/todo-publish-paths-dirty-tree-fallback-20261021.md
  ORPHANED: items/todo-sgb-sync-upload-ahead-auto-read-baseline-20261021.md
  DANGLING: items/todo-claude-allow-click-add-button-image-script-20261021.md
  ```
  三行皆為他 session 的 WIP（本機工作樹未提交的 item／STATE 列），非本項造成；同類機制缺口已有他 session 的 `todo-item-created-without-state-row-20261021`，不重複立項。本項收尾時只要求本項造成的 ORPHANED／DANGLING 為零。
- allow rule 檔 SHA256（criterion 9 (ii) 的基準）：`~/.claude/settings.json` = `aa6029ab78476d6cdb8baf558fcc437e861f9e9c75f9e4184ef4373068b4fe46`；`~/.claude/settings.local.json` = `c5fb019f12ec404823cddf26a69ee9427e1c5ff7af884d7a998d304925fa1f64`。
- 修訂前的 gate 實跑：`SUMMARY mismatches=21`（v2.19.0，C03-dryrun、C04×3、C05×4、C06、C07、C08、C09×3、C11×2、C13×4、C14），與使用者原話一致。

## State Tracker

- 當前步驟：Contract review round 2 PASS、Baseline 已記錄 → Reuse/Plan/Divide（Plan 與分支切分已在上表）→ 產 execute-target → 驅動 b1。
- 起點 commit：`81d7edb`（本機 clone）；NAS 上本項 commit：`7a0619f`（Contract）、`582736a`（轉資料夾）、`567b7df`（Contract 修訂）。
- 本機 clone 與 NAS 歷史分岔（本機 `abff579`；本項走 `sync-upload-ahead -TempWorktree` 發布，不動 NAS 主工作樹）。
- 分支表：

| branch | 狀態 | commit | COMPLETE 記錄 |
|---|---|---|---|
| b1-gate-baseline-mode（腳本＋fixture 測試＋基準檔） | COMPLETE | 見 Session Log（本機 commit 後記） | `2026-10-21T08:20:28Z	exec-20261021-sgb-gate-baseline-b1	COMPLETE	items=3	user_prompt_hash=3e913922` |
| b2-enforcement-docs（tests/self 測試＋SKILL／README／USER-PROMPT／command／部署副本） | COMPLETE | 見 Session Log | `2026-10-21T08:38:25Z	exec-20261021-sgb-gate-baseline-b2	COMPLETE	items=3	user_prompt_hash=162d870f` |

- 下一步：發布 b2 → 最終檢查（check-references、check-gate-ready、/gate-qa 由全新 agent）→ 收尾。
- Blockers：無。

## Session Log

- 2026-10-21：本機路徑對應——使用者給的 `/home/jenkins/agent-space-rumi/...` 是 NAS 上的路徑，本機 clone 在 `~/.claude/agent-space-rumi`；本機 HEAD `81d7edb`，落後 origin 4 個 commit、工作樹有他 session 的 WIP（STATE.md 與數個 item 已修改），本項只動、只 commit 自己的檔案。
- 2026-10-21：Contract 起草，`check-contract-ready.ps1` GREEN。決策記錄：(1) 「升版要附 gate 實跑」不新增 hook／共享治理檔，改用既有強制路徑（tests/self 經 `run-self-tests.ps1`，project-run §13 point 4 的覆蓋底線）；(2) STALE 也算失敗（exit 4），這是「紅燈只減不增」的棘輪，否則修好再被重新引入的違規會被基準檔默默放行；(3) subject 用內容鍵而非行號，避免無關的行位移造成假 NEW。

### 2026-10-21 Contract review round 1 (fresh qa-coverage-verifier, locations only)
```
contract-review-1 | yes | evidence: item.md:54-64 (R1-R9 each map to criteria; 62 is R7->12, 60 is R5->11), item.md:52 | deviation: none
contract-review-2 | no | evidence: item.md:45 (criterion 9), item.md:44 (criterion 8), item.md:46 (criterion 10) | deviation: criterion 9 names `git diff 81d7edb -- <paths>` as only evidence; cannot decide three of its claims (separate repos, allow rule lives in settings files, other sessions' WIP makes diff unstable). Criterion 8 `git status --porcelain` identical has the same flakiness. Criterion 10 "same result as the baseline" does not name where the baseline is stored.
contract-review-3 | no | evidence: item.md:46 (criterion 10), item.md:43 (criterion 7) | deviation: criterion 10 "rules still hold" does not say which rules or what counts as yes. README half of criterion 7 has a location but no test for "corresponds".
note: criterion 12 uses "the QA answer" as its own evidence. note: criterion 1 does not say which check-id uses which subject key (the committed baseline file fixes it in practice; not filed). note: "fixed single string" for other checks unspecified (same).
verdict: FAIL
```
Decision: amended criteria 7 (README bullet = contains `-BaselineFile` and `baseline-subjects.txt`), 8 (status scoped to `skill/synology-git-backend`, before/after one continuous run), 9 (commit file lists + settings.json/settings.local.json SHA256 in `## Baseline`), 10 (baseline pinned to `## Baseline`, rules named with yes conditions), 12 (evidence = script outputs + dispatch record). Superseded text appended to `history.md`. Next: rerun check-contract-ready, commit, publish, new fresh reviewer reruns the whole review (round 2).

### 2026-10-21 Contract review round 2 (new fresh qa-coverage-verifier, locations only; whole review rerun after amendment)
```
contract-review-1 | yes | evidence: item.md:52-64 (R1-R9 each carry a pointer) ; item.md:50 post-closeout checks under their own bold line | deviation: none
contract-review-2 | yes | evidence: item.md:37-48 (script-decidable criteria 2,3,4,5,6,8,10 written as exit codes / test results; no count of output lacks stored text; C15/C16 ids in criterion 7 exist in the gate) | deviation: none
contract-review-3 | yes | evidence: item.md:43 (7), 45 (9), 46 (10), 47 (11), 48 (12) each judgment clause names a location and a yes condition | deviation: none
note: criterion 3 requires baseline-subjects.txt pure ASCII but names no check for it (C16-skill-ascii covers SKILL.md only). note: criterion 1 subject keys per check-id unspecified (baseline file fixes it). note: criterion 7 USER-PROMPT.md has no concrete string to look for.
verdict: PASS
```
Decision on notes (non-blocking, not filed as separate items, handled inside this run's own scope): ASCII check of baseline-subjects.txt is added as a fixture/self-test assertion in b1/b2 (inside Contract criterion 3); the per-check-id subject key table is written into the gate script header and SKILL section (criterion 1/7); USER-PROMPT.md gets R1-R9 text appended. Contract is now fixed for the run.

### 2026-10-21 b1 execute-item（gate 基準模式）RED -> GREEN -> COMPLETE

Plan／Divide：b1 = gate 腳本（SUBJECT／`-BaselineFile`／NEW／STALE／exit 3,4,1,0,2）＋ fixture 測試 a-g ＋ 基準檔；3 個 item：w1 fixture 行為、w2 基準檔與現況一致、w3 離線／不污染／不碰範圍／既有規則。Reuse：沿用既有 gate 與其 fixture 測試，不另起新 gate。

- w1 RED（實作前）：`MISSING GREEN case: baseline (a)`，且各 MISMATCH 無對應 SUBJECT 行（exit 1）。
- w1 GREEN：`SPEC-GATE-TESTS: green=48 red=0`、`w1 GREEN`（含 baseline (a)-(g) 與 SUBJECT 配對斷言）。
- gate 對真實 backend v2.19.0 實跑：`SUMMARY mismatches=21`，產出 78 行基準（2 行註解＋76 個 SUBJECT 鍵），純 ASCII，寫入 `tests/spec-gate/baseline-subjects.txt`。
- w2 RED：基準檔暫時移開 -> `RED baseline file missing`（exit 1）；放回後 GREEN：`SUMMARY mismatches=21 new=0 stale=0`、`w2 GREEN`（gate 帶 `-BaselineFile` exit 1）。
- w3 RED：在 gate 末尾暫時注入一行 `ssh root@host true` -> `RED check-sgb-spec.ps1 line 387 runs a remote command`（已還原）；GREEN：前後 `git status --porcelain -- skill/synology-git-backend` 相同、受保護檔無變更、settings.json／settings.local.json SHA256 等於 Baseline、`check-version-and-publish-scope.tests.ps1`／`check-asset-shape.tests.ps1` 皆 `[PASS]`（與 Baseline 相同：exit 0）、run-self-tests 5 個基準 GREEN 仍 GREEN、無新增 RED，`w3 GREEN`。
- COMPLETE 記錄：`2026-10-21T08:20:28Z	exec-20261021-sgb-gate-baseline-b1	COMPLETE	items=3	user_prompt_hash=3e913922`
- Target diff（agent-space-rumi 本機 clone，本項動過的檔）：`skill/synology-git-backend/tests/spec-gate/check-sgb-spec.ps1`、`.../check-sgb-spec.tests.ps1`、`.../baseline-subjects.txt`（新）；無部署副本。
- 工具缺口（尚未立項）：temp-worktree 發布時 baseline guard 看不到 origin 獨有檔；b1 收尾後與 `todo-sgb-sync-upload-ahead-auto-read-baseline-20261021` 併案處理。

### 2026-10-21 b2 execute-item（強制路徑與文件）RED -> GREEN -> COMPLETE

Plan／Divide：b2 = 新 `tests/self` 測試（讓 `run-self-tests.ps1` 在 backend 有 NEW 違規時紅燈）＋ SKILL／README／USER-PROMPT／command 文件＋部署副本；3 個 item：w1 測試行為、w2 文件（Contract criterion 7）、w3 離線／不污染／不碰範圍／既有規則／self-tests 與 Baseline 一致。

- w1 RED（實作前）：`RED test missing: ...tests\self\synology-git-backend-spec-gate-no-new.ps1`。GREEN：測試存在；暫存副本版面帶基準檔 exit 0、不帶基準檔非 0；`run-self-tests.ps1` 回報 `GREEN synology-git-backend-spec-gate-no-new`。
- w2 RED（文件前）：`RED SPEC gate section lacks '-BaselineFile'`（另缺 `baseline-subjects.txt`、NEW、STALE、exit 3/4/1、`synology-git-backend.ps1`…）。GREEN：SKILL 段、README bullet、USER-PROMPT R1-R9（逐列自 Contract 表解析）、command 說明皆在；部署副本與來源 SHA256 相同 `F93A0E46F21119DC686ED8DA47EE74433A7D4CC0A3742C24A828C1B6F1F5B535`；gate C15/C16 OK、`SUMMARY mismatches=21 new=0 stale=0`。
- w3 RED：暫時移開新測試 -> 驗證腳本 exit 1（FileNotFoundException），放回後逐位元組相同。GREEN：前後 `git status` 相同、受保護檔無變更、settings.json／settings.local.json SHA256 等於 Baseline、兩個既有測試 `[PASS]`、`SELF-TESTS: run=21 green=6 red=15`（紅集合與 Baseline 的 15 個完全相同，5 個基準 GREEN 仍 GREEN，新增 1 個 GREEN），`w3 GREEN`。
- COMPLETE 記錄：`2026-10-21T08:38:25Z	exec-20261021-sgb-gate-baseline-b2	COMPLETE	items=3	user_prompt_hash=162d870f`
- 事故記錄：b2 w1 開發中，自寫的暫存函式名 `Rd` 是 `Remove-Item` 的別名，誤刪本機 `SKILL.md`；以 `git checkout` 還原後重做本項對 SKILL.md 的兩段編輯，內容經 w2 驗證。已避免再用別名命名函式。
- Target diff（agent-space-rumi 本機 clone）：`skill/synology-git-backend/tests/self/synology-git-backend-spec-gate-no-new.ps1`（新）、`skill/synology-git-backend/SKILL.md`、`README.md`、`USER-PROMPT.md`、`commands/sgb-spec-gate.md`；部署副本 `~/.claude/commands/sgb-spec-gate.md`（SHA256 與來源相同）。

## Gate baseline run

`check-sgb-spec.ps1 -SpecPath <SPEC> -BaselineFile tests/spec-gate/baseline-subjects.txt` 對 v2.19.0 實跑（exit 1，只剩已列入基準的違規）：結尾 `SUMMARY mismatches=21 new=0 stale=0`；完整輸出 126 行（C02 OK … C15/C16 OK、21 個 MISMATCH 各附 SUBJECT 行）留存於 `C:\ClaudeCode\sgb-pub\gate-baseline-run.txt`（本機暫存）。

## RED-GREEN 證據

- b1：見上節 b1 log。
- b2 w1 RED：`RED test missing: ...synology-git-backend-spec-gate-no-new.ps1`。
- b2 w2 RED：`RED SPEC gate section lacks '-BaselineFile'` 等 8 行以上。
- b2 w3 RED：新測試移開 -> FileNotFoundException、exit 1。
- GREEN 輸出：`b2-w1-green`／`b2-w2-green`／`b2-w3-green`（本機 `C:\ClaudeCode\sgb-pub\`），w3 末尾 `SELF-TESTS: run=21 green=6 red=15`、`OK red set equals baseline (15)`、`w3 GREEN`。

### 2026-10-21 b2 發布時與 origin v2.20.0 合併、守門第一次實戰

- 發布 b2 時 backend 擋下 `SKILL.md`（remote changed since you last read it）：另一個 session 已發布 v2.20.0（`read -Ref`），改了 `synology-git-backend.ps1`、`SKILL.md`、`README.md`、`USER-PROMPT.md`。未使用任何強制旗標；用 `read -Ref origin/master` 取回 origin 版本，以 `git merge-file`（本機 b2 前版本為 base）三向合併我的段落，USER-PROMPT 兩段都在末尾追加，手動保留兩者；合併結果與 origin 的差異只有本項新增的段落（README／SKILL 無衝突）。`commands/sgb-spec-gate.md` 在 origin 未變。gate、基準檔、fixture 測試在 origin 與本機 b1 版相同。
- 在「本機整棵 skill／commands／install ＋ origin v2.20.0 backend ＋ 合併後文件」的暫存版面（`C:\ClaudeCode\sgb-pub\t20b`，不碰本機 clone）實跑 gate 帶基準檔：先以只換 backend 的版面確認 v2.19.0 到 v2.20.0 的 21 個違規逐一對得上基準（只有行號位移，`SUMMARY mismatches=21 new=0 stale=0`、exit 1，驗證 subject 內容鍵不受行位移影響）；再補上 v2.20.0 新增的 `tests/read-ref.tests.ps1` 與 `tests/self/...read-ref-v2200.ps1` 後：`NEW C13-test-markers read-ref.tests.ps1`、`SUMMARY mismatches=21 new=1 stale=0`、exit 3。完整輸出 `C:\ClaudeCode\sgb-pub\gate-v2200.txt`。這個 NEW 是 v2.20.0 作者帶進來的新違規（該測試沒有 `# Mode:`／`# SPEC-8.<n>`），也是守門機制第一次在實戰抓到新增違規。處置：不替別人改測試、不把它加進基準（基準只減不增），另立 [[todo-sgb-read-ref-test-spec-markers-20261021]]。連帶：在 origin 合併後 `synology-git-backend-spec-gate-no-new` 會是 RED，直到該項處理；本機 clone 尚未含 v2.20.0（落後 origin），本項的 Baseline 比對（本機 v2.19.0）仍是 GREEN。同一暫存版面的 self-tests：`run=22 green=6 red=16`＝Baseline 的 15 個紅＋`spec-gate-no-new`，6 個綠＝Baseline 的 5 個＋他人的 `read-ref-v2200`；`check-version-and-publish-scope`、`check-asset-shape` 皆 `[PASS]`，C12 版本三處皆 2.20.0。
