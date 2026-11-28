# synology-git-backend 沒有「在 NAS 上執行命令」的動作，專案內的 NAS 端工具只能靠手動或另寫流程跑

來源：2026-10-26 project-run `synocam/synocam-web-ui-autotest` 的 `todo-archive-tooling-runtime-items-layout`（封存工具與一致性檢查支援 runtime/items 結構）分支 6 規劃時發現；該 item 的 Contract 準則 16 要求把這類缺口登記成 item。

現象：本專案的 `STATE.md` 與 item 在 NAS 的 agent-workspace 上，`archive_item.py` 這類工具要對「遠端的專案目錄」執行（改檔、移檔、重寫連結）。目前 `synology-git-backend` 只有 read / write / publish / sync 等檔案與 git 動作，沒有「在 NAS 上執行一條命令並取回輸出」的動作，也沒有「把遠端專案樹取成本機暫存副本、在副本上跑工具、再把變更逐檔寫回」的一條龍動作。agent 只能自己用 read 取檔、本機跑、再逐檔 write，每次都要重組一次流程；NAS 沒有 pwsh，本機沒有該專案的 clone，這條路線沒有被固化。

要做：由規則審查者決定補哪一種：(a) 後端新增「在 NAS 專案樹上執行允許清單內的命令」動作，並限定可執行的腳本與路徑；(b) 新增「取回專案副本、執行工具、寫回差異」的固化腳本，讓一致性檢查與封存工具走同一條路。補上後，`todo-archive-tooling-runtime-items-layout` 驗收實跑時手動組的流程可改用它。

範圍外：不在本次 `todo-archive-tooling-runtime-items-layout` 內修改 `synology-git-backend`；那個 item 只用現有動作（read、write、publish）完成實跑並記錄流程。相關：agent-workspace 的 `synocam/synocam-web-ui-autotest/runtime/items/todo-archive-tooling-runtime-items-layout/item.md`。

## 2026-10-27 移出（/auto-project-run）

原專案：project-running-maintain。本項要修改的是 synology-git-backend（新增 NAS 端命令執行動作或固化流程），屬 synology-agent-script-maintain 的範圍（synology-git-backend 是該專案維護的 asset），移往 `/home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/`。

## 簡化檢查（2026-10-27，/auto-project-run 第 14 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/todo-backend-lacks-nas-command-exec-action.md | simply-1 | no | evidence: item:7; STATE.md:213, STATE.md:255 | deviation: The rule "the rule reviewer decides between (a) and (b)" has no source, and option (b) duplicates the open items for the NAS consistency-check wrapper and the remote item archive, so it should be merged into them.
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

## 本地佇列

2026-10-27 `/auto-project-run` 第 14 輪步驟 4 上佇列（Split 分列）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-backend-lacks-nas-command-exec-action.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| sp-sasm-backend-lacks-nas-command-exec-action | `delegate/sp-sasm-backend-lacks-nas-command-exec-action/out/split.tsv` | 已回收 |
| todo-backend-lacks-nas-command-exec-action-split | `delegate/todo-backend-lacks-nas-command-exec-action-split/out/` | 撤下（取消，2026-11-29 handoff） |

## 執行指示

（2026-11-27，/auto-project-run review-5）

# 第 1 段：讓需要在 NAS 端執行指令的呼叫者有受控的入口，不必繞過 backend

- 目標：讓需要在 NAS 端執行指令的呼叫者有受控的入口，不必繞過 backend。
- 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。
- 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa。
- 做法：(a)(b) 兩種做法依 SPEC §邊界與 fail-closed 規則自行選一種，並寫明依據。
- 已裁決：（無）

## Contract

目標：synology-git-backend 新增唯讀動作 `nas-exec`，讓呼叫者在 NAS 上執行「允許清單內」的命令並取回輸出，不必繞過 backend。

做法選擇：選 (a)。依據：SPEC 的 Single Source of Truth（用既有 `synology-git-backend.ps1` 的動作，不另寫平行腳本）、Fail Closed（命令只能來自程式內的允許清單，不接受呼叫者字串）、Minimal Change（(b) 的取回副本流程與已合併的兩個 item 重複，不在本次新增）；`TARGET.md` 也把「需要 git／ssh 對遠端做事」歸 backend。本次只放唯讀命令 `consistency`（`check_state_items_consistency.py`）；會改檔的命令（例如封存）不在本次範圍，另開 item。

產出：`synology-git-backend.ps1` 的 `nas-exec` 動作、`tests/nas-exec-action.tests.ps1`、SPEC §4、SKILL、README、USER-PROMPT 同步、版本 v2.37.0。

驗收標準：

1. `nas-exec` 登記在 `-Action` 的 ValidateSet、`describe` 的 capabilities、主 switch 三處，且不在 `$mutatingActions`；`tests/nas-exec-action.tests.ps1` 的靜態檢查結果為 GREEN（exit 0）。
2. 遠端命令只由程式內的允許清單表組成；`-ExecName` 為 `consistency` 時接受，為空、`rm`、`consistency;id` 或其他任何不在清單內的值時，動作以非 0 結束且 ssh stub 收到 0 次呼叫；該測試 GREEN。
3. `-RemotePath` 必填，含 `..`、以 `/` 開頭、或含 `[A-Za-z0-9._/@+=-]` 以外字元時，動作以非 0 結束且 ssh stub 收到 0 次呼叫；該測試 GREEN。
4. 送到 ssh 的遠端命令不含雙引號、不含換行，且不含來自呼叫者輸入的 shell 特殊字元；該測試檢查 ssh stub 收到的命令文字，GREEN。
5. 遠端命令結束碼非 0 時，動作以非 0 結束並印出遠端輸出；該測試用 ssh stub 回傳非 0，GREEN。
6. 對 NAS 上 `project/synology-agent-script-maintain` 實跑 `-Action nas-exec -ExecName consistency`，該次命令、輸出與結束碼用 `record-command.ps1` 記在本 item 的 Session Log，標籤 `live-nas-exec`。判定只看兩個字面條件，兩者都成立才算是：(1) 標籤內 exit code 等於 0；(2) 標籤內輸出 `grep -c -E "command not found|No such file|Permission denied|Connection"` 的結果等於 0。
7. SPEC §4 動作表有 `nas-exec` 一列，`tests/spec-gate/check-sgb-spec.ps1`（帶 `-BaselineFile tests/spec-gate/baseline-subjects.txt`）結果為 GREEN（exit 0）且輸出沒有 NEW、沒有 STALE；baseline 檔只減不增：結果用 `record-command.ps1` 記在 Session Log 標籤 `sgb-spec-gate`（含完整輸出與 exit code），另以 `git diff --numstat BASE..HEAD -- skill/synology-git-backend/tests/spec-gate/baseline-subjects.txt`（BASE 見準則 11） 記在標籤 `baseline-diff`，新增行數必須為 0。
8. 下列五個命令的輸出用 `record-command.ps1` 記在 Session Log 標籤 `sync-check`，判定全部成立：(a) `grep -c "nas-exec" skill/synology-git-backend/SKILL.md` 大於 0，且 `grep -c "42 contract actions" skill/synology-git-backend/SKILL.md` 等於 1；(b) `grep -c "42 個契約動作" skill/synology-git-backend/README.md` 等於 1，且 `grep -c "nas-exec" skill/synology-git-backend/README.md` 大於 0；(c) 腳本標頭、`describe` 的 `version`、SKILL.md frontmatter 三處都含 `2.37.0`（`grep -c "2.37.0"` 各檔大於 0）；(d) 以本 item `## 執行指示` 中「- 目標：」那一行冒號後、句號前的文字（讓需要在 NAS 端執行指令的呼叫者有受控的入口，不必繞過 backend）為字串 X，`grep -c -F "X" skill/synology-git-backend/USER-PROMPT.md` 等於 1；(e) README.md 版本說明那一行（`grep -n "v2.37.0"`）有輸出。
9. 既有後端測試 `tests/run-offline.ps1` 結果為 GREEN（exit 0），且 `tests/self/*.ps1` 沒有比 baseline 多出的 RED：baseline 是改動前先跑一次 run-self-tests，用 `record-command.ps1` 記在 Session Log 標籤 `baseline-self-tests`；改動後再記一次標籤 `after-self-tests`，run-self-tests 的完整指令是 `powershell -NoProfile -File ~/.claude/skills/execute-item/script/run-self-tests.ps1 -AssetPath skill/synology-git-backend`，輸出每個測試一行 `GREEN <name>` 或 `RED <name>: <reason>`。判定：對 baseline 與 after 兩次輸出各執行 `grep -E "^RED " <輸出檔> | sed -E "s/^RED ([^:]*):.*//" | sort -u > <名單檔>`，再執行 `comm -13 <baseline 名單檔> <after 名單檔> | wc -l`，結果等於 0；該 comm 命令與結果記在標籤 `after-self-tests`。
10. 本次新增或修改的 `script/`、`hooks/`、`tests/` 與後端 `.ps1` 檔全為純 ASCII（逐檔 `grep -P '[\x80-\xff]'` 無輸出）。 該 grep 的輸出（無輸出即為是）與檔案清單記在 Session Log 標籤 `ascii-check`。
11. 本 item 的 `## Contract` 「做法選擇」段寫明選 (a) 與依據（上方已寫），且沒有新增取回副本、執行、寫回差異的獨立腳本（`skill/synology-git-backend/` 下新增的檔案只能是 `tests/` 內的測試檔）；`git diff --name-status BASE..HEAD` 範圍只含 `skill/synology-git-backend/`、`project/synology-agent-script-maintain/` 兩處。 BASE 是 `start` 記號當下的 `git rev-parse HEAD`，記在 Session Log 標籤 `base-commit`（改動全部 commit 後比較，所以不用工作樹 diff）；`git diff --name-status BASE..HEAD` 的完整輸出記在 Session Log 標籤 `diff-scope`，狀態為 A 的路徑都必須在 `skill/synology-git-backend/tests/` 或 `project/synology-agent-script-maintain/` 之下，以標籤內輸出判定。
12. 改動已經由 synology-git-backend 發布到 NAS，`verify-published` 結果為 GREEN（exit 0）；本機部署副本 `~/.claude/skills/synology-git-backend/` 的 `describe` 輸出 `version` 為 `2.37.0` 且 capabilities 含 `nas-exec`，部署副本 `describe` 的完整輸出與 `verify-published` 輸出（含 exit code）用 `record-command.ps1` 記在 Session Log 標籤 `deploy-describe` 與 `verify-published`，以標籤內的輸出判定。

對應表：

| # | verbatim sentence | pointer |
|---|---|---|
| 1 | 目標：讓需要在 NAS 端執行指令的呼叫者有受控的入口，不必繞過 backend。 | 1 to 6 |
| 2 | 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。 | out of scope: 只規定文件優先順序，是流程規則，不是產品要求 |
| 3 | 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa。 | 7 to 10, 12 |
| 4 | 做法：(a)(b) 兩種做法依 SPEC §邊界與 fail-closed 規則自行選一種，並寫明依據。 | 11 |
| 5 | 已裁決：（無） | out of scope: 沒有裁決內容 |

## State Tracker

- 本地佇列：已回收 1、待回收 1、BLOCKED 0、取消 0；下一步：等 project-running-maintain 的 todo-check-contract-review-no-resume-after-blocked-20261129，之後從 Contract 審查重跑
- 回收前不要自行製作

## Session Log

- 2026-11-28 contract-ready: `GREEN: Contract is ready (12 acceptance criteria, 5 correspondence rows)` exit=0
- 2026-10-28 collect sp-sasm-backend-lacks-nas-command-exec-action 已回收 secs=133 model=ollama/qwen3.5-9b-16k J=710
- PROJECT-RUN-MARK: end kind=BLOCKED at=2026-11-28T13:43:31+08:00
- PROJECT-RUN-MARK: end kind=BLOCKED at=2026-11-29T02:17:00+08:00

## 分類檢查（2026-10-28，/auto-project-run 第 15 輪）

sp-sasm-backend-lacks-nas-command-exec-action 的 split.tsv 8 列，Claude 逐列對照原文，全部退回（review.tsv：`delegate/sp-sasm-backend-lacks-nas-command-exec-action/review.tsv`，review-check OK accepted=0 rejected=8）：第 1–4 列要改 backend 動作並依 SPEC 設計，是判斷工作，應為 Claude；第 5 列只說明補上後的用途；第 6–8 列是 simply-check 修正原則。本項無可切的本地列。

## 2026-10-28 /auto-project-run 合併

下列 item 與本項可一起處理，已併入本項（原 item 封存為 `merged-`）：
- [todo-remote-item-archive-one-command-via-backend-20261025](../archive/merged-remote-item-archive-one-command-via-backend-20261025.md)：遠端專案 item 封存一指令（拉樹→跑 archive_item.py→寫回）
- [todo-remote-run-workscript-nonbare-push-20260911](../archive/merged-remote-run-workscript-nonbare-push-20260911.md)：待辦 1 remote-run 腳本（待辦 2 non-bare push 限制已記於 sgb README.md:44）

## 2026-10-28 /auto-project-run 簡化檢查（simply-check）

simply-1 | no | evidence: item:7; STATE.md:262 (todo-remote-item-archive-one-command-via-backend-20261025); items/todo-fresh-project-copy-fetch-and-baseline-reread-20261022.md | deviation: "由規則審查者決定補哪一種" has no source and was overridden by the 2026-10-27 ruling 「依照 SPEC 處理」 recorded in sibling items. Option (b) duplicates the remote-item-archive and fresh-project-copy items, so merging replaces it. The earlier no was never fixed.

## 2026-11-13 連結（todo-archive-tooling-runtime-items-layout 總檢查）

本項是 `todo-archive-tooling-runtime-items-layout` Contract 準則 13 要求登記的缺口，由擁有 synology-git-backend 的本專案承接。該 item 的位置：`asset-maintain/asset-maintenance/items/todo-archive-tooling-runtime-items-layout/item.md`（agent-workspace，`## 驗收實跑紀錄` 記有它用現有 read／write／publish 動作手動組出的實跑流程）。「相關」行裡的 `synocam/.../runtime/items/...` 是 2026-10 的舊路徑，以本段為準。

## Contract review log

Dispatch issued for round 1.

### Contract review round 1

```text
contract-review-1 | yes | evidence: item.md 對應表第 1 至 5 列對照「## 執行指示」的 4 句原話，第 2、5 列標範圍外並附理由 | deviation:
contract-review-2 | no | evidence: item.md Contract 驗收標準第 9、11 條 | deviation: 準則 9 沒有指出 baseline 記在哪裡；準則 11 的 (b) 路徑沒有列出檔案
contract-review-3 | yes | evidence: item.md 驗收標準第 6、8、11 條，已寫明 Session Log live-nas-exec 標籤、版本與動作數、git diff --name-only 範圍 | deviation:
```

Verdict: CONTINUE (round 1, no on question 2)
Script output (exit 1): CONTINUE: round 1, no on question 2; amend the Contract (SKILL section 15 point 6), run check-contract-ready.ps1, commit, then -Dispatch for a new fresh reviewer

Dispatch issued for round 2.

### Contract review round 2

```text
contract-review-1 | yes | evidence: item.md 執行指示 5 句對應表 1 至 5 列 | deviation:
contract-review-2 | no | evidence: item.md 準則 7、12 | deviation: 準則 7、12 未釘到 Session Log 標籤，baseline 只減不增沒寫比對方式
contract-review-3 | yes | evidence: item.md 準則 6、8、11 | deviation:
```

Verdict: CYCLE-END (round 2, no on question 2; (a) the no count (1) is not lower than the previous round's (1))
Script output (exit 4): CYCLE-END: round 2, no on question 2; (a) the no count (1) is not lower than the previous round's (1); this cycle has ended (SPEC section 5)
NEXT: write a non-empty '## Handoff record' section in the item (each round's result and reason, one 'Tried: <approach>' line per approach tried, the suggested next step); then a new agent runs -Dispatch -Approach <an approach not tried yet> to start the next cycle; do not judge this rule not applicable

Takeover cycle 1 started. Approach: audit all 12 criteria for output-reading judgments and pin each to a Session Log label before review

Dispatch issued for round 1.

Dispatch issued for round 1.

### Contract review round 1

```text
contract-review-1 | yes | evidence: item.md 執行指示五句對應表 | deviation:
contract-review-2 | no | evidence: item.md 準則 11、7 | deviation: git diff 沒寫比較基準
contract-review-3 | yes | evidence: item.md 準則 6、8、9、10、12 | deviation:
```

Verdict: CONTINUE (round 1, no on question 2)
Script output (exit 1): CONTINUE: round 1, no on question 2; amend the Contract (SKILL section 15 point 6), run check-contract-ready.ps1, commit, then -Dispatch for a new fresh reviewer

Dispatch issued for round 2.

### Contract review round 2

```text
contract-review-1 | yes | evidence: item.md 對應表 | deviation:
contract-review-2 | no | evidence: item.md 準則 6、8 | deviation: 準則 8 的 grep 沒寫指令；準則 6 結論文字未明列
contract-review-3 | yes | evidence: item.md 準則 6、8、11、12 | deviation:
```

Verdict: CYCLE-END (round 2, no on question 2; (a) the no count (1) is not lower than the previous round's (1))
Script output (exit 4): CYCLE-END: round 2, no on question 2; (a) the no count (1) is not lower than the previous round's (1); this cycle has ended (SPEC section 5)
NEXT: write a non-empty '## Handoff record' section in the item (each round's result and reason, one 'Tried: <approach>' line per approach tried, the suggested next step); then a new agent runs -Dispatch -Approach <an approach not tried yet> to start the next cycle; do not judge this rule not applicable

Takeover cycle 2 started. Approach: rewrite every criterion as one literal command plus one literal pass condition (count equals N or fixed string present), removing every judgment word

Dispatch issued for round 1.

Dispatch issued for round 1.

### Contract review round 1

```text
contract-review-1 | yes | evidence: item.md 對應表 | deviation:
contract-review-2 | no | evidence: item.md 準則 9 | deviation: 準則 9 沒寫擷取 RED 名稱的字面指令與 run-self-tests 完整指令
contract-review-3 | yes | evidence: item.md 準則 6、7、8、11、12 | deviation:
```

Verdict: CONTINUE (round 1, no on question 2)
Script output (exit 1): CONTINUE: round 1, no on question 2; amend the Contract (SKILL section 15 point 6), run check-contract-ready.ps1, commit, then -Dispatch for a new fresh reviewer

Dispatch issued for round 2.

### Contract review round 2

```text
contract-review-1 | yes | evidence: item.md 對應表 | deviation:
contract-review-2 | no | evidence: item.md 準則 9、8(d) | deviation: 準則 9 的 sed 沒保留測試名；準則 8(d) 的 X 指到日期行
contract-review-3 | yes | evidence: item.md 準則 6、7、8、10、11、12 | deviation:
```

Verdict: BLOCKED (round 2, no on question 2; (a) the no count (1) is not lower than the previous round's (1); (b) question 2 is no two rounds in a row for the same reason; cycle 3 in a row that did not converge)
Script output (exit 5): BLOCKED: round 2, no on question 2; (a) the no count (1) is not lower than the previous round's (1); (b) question 2 is no two rounds in a row for the same reason; cycle 3 in a row that did not converge; the run ends BLOCKED (SPEC section 5)
NEXT: run run-mark.ps1 -Event end -Kind BLOCKED -ItemPath <item>; write in the item the approaches tried in the 3 cycles, and file an item for what is waited for with its STATE.md row

## Handoff record

Round 1: no on question 2 (criteria 9, 11 lacked objective basis); amended in d4ccb5a.
Round 2: no on question 2 (criteria 7, 12 not pinned to Session Log labels); amended in 1e4269c (labels sgb-spec-gate, baseline-diff, deploy-describe, verify-published).
Tried: fill each named gap one round at a time.
Suggested next step: audit every criterion at once for output-reading judgments and pin each to a Session Log label, then dispatch a fresh reviewer.
Cycle 2 (approach: audit all 12 criteria for output-reading judgments and pin each to a Session Log label before review):
Round 1: no on question 2 (criteria 11, 7: git diff had no comparison base); amended in 35558b8 and 7490e0d (BASE commit pin).
Round 2: no on question 2 (criterion 8 grep commands not written; criterion 6 conclusion text not listed); amended in 0c21741.
Tried: audit all 12 criteria for output-reading judgments and pin each to a Session Log label before review
Suggested next step: have every criterion state one literal command plus one literal pass condition (a count equal to N, or a fixed string present) in a single line, so no criterion needs the reviewer to read or interpret output; check criteria 1-5 and 9-12 for any remaining words like "clear", "no problem" or "matches".

## Block record

2026-11-28 previous run ended BLOCKED at Contract review cycle 3 (gaps in criteria 9 and 8(d) command text, fixed in the Contract afterwards). This run (2026-11-29) re-reviews the fixed Contract.

This run: `check-contract-review.ps1 -Dispatch` printed `BLOCKED: ... nothing was recorded` (the script treats BLOCKED as final, no resume). Per project-run section 16 (tool limit): gap filed as agent-workspace `project-running-maintain/items/todo-check-contract-review-no-resume-after-blocked-20261129.md` (published b1c9a222). Waiting for that item; the Contract text here is already fixed and needs no edit.

## 待裁決

- [ ] 2026-11-29 BLOCKED：Contract review 腳本 check-contract-review.ps1 三輪未收斂即定案、無 resume 機制，無法重跑審查。已試：從 backup 分支還原 Contract 並跑 -Dispatch，仍 BLOCKED；已另開 project-running-maintain 的 todo-check-contract-review-no-resume-after-blocked-20261129。出處：project-run SKILL 第 16 節、第 6 節（用現成工具先試）。
