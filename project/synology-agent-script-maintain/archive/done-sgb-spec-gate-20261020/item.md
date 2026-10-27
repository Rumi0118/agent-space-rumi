---
status: done
original_date: 2026-10-20
source: /auto-project-run 2026-10-20 使用者焦點「希望先完成 synology-git-backend 新 SPEC 的CHECK 然後再用 CHECK 來協助 SPEC 的實現」＋同日 AskUserQuestion 裁示
spec: ../Synology-git-backend-SPEC.md
---

# 先建 /sgb-spec-gate（SPEC 合規檢查），再用它驅動 SPEC 實作

## 觀察到的現象

- [[todo-sgb-publish-contract-spec-20261020]] 的 Contract（AC16）把 `/sgb-spec-gate` 排在所有修改之後，gate 只當收尾驗收；實作期間沒有可機械重跑的「目前還差哪些」清單，只能靠人讀 Contract 24 條逐項對照。
- 同一 item 涵蓋的 19 個症狀 item（見該 item「可能被本項涵蓋的既有待辦」）都是「改完 backend 沒有固定檢查 → 契約缺陷反覆出現」的結果；2026-10-20 另一 session 新增的 `rebase-continue`（v2.18.0）也是在沒有 SPEC gate 的情況下加入的 mutating action。

## 機制缺口

backend 沒有「每次修改都檢查是否符合 SPEC」的固定檢查；SPEC 合規只能事後人工驗證。

## 方向（使用者 2026-10-20 裁示）

先做 CHECK，CHECK 對現行 backend（v2.18.0 起點）跑出的 FAIL 清單即紅燈基準；主 item 的 Plan 改為「逐條把 gate FAIL 修到 PASS」，主 item AC16 變成收尾確認（gate exit 0＋subagent sgb-2..9 全是）。

範圍（使用者選「機械腳本＋題目＋指令檔＋manifest（建議）」）：依主 item C 節設計草案：

- 機械腳本 `skill/synology-git-backend/tests/spec-gate/check-sgb-spec.ps1 -SpecPath -BaseRef -DeployRoot`：輸出 MISMATCH/INFO/OK、exit 0/1，exit code 即 `sgb-1` 答案。結果 JSON 欄位（SPEC §6）與 DryRun（SPEC §5）檢查立即強制：未達成即 MISMATCH。
- `skill/synology-git-backend/SKILL.md` 新增 `## SPEC gate (/sgb-spec-gate)` 節，題目 sgb-1..9（英文 ASCII；回答格式與 PASS/FAIL 規則引用 `[[gate]]`，不複製；不另建 CHECKLIST.md）。
- `commands/sgb-spec-gate.md`＋`install/manifest/install-items.json` 的 `type: command` 項目＋部署副本與來源 byte-equal。
- 本項不修 backend 本體：gate 對現行 backend 必然 FAIL，這是預期的紅燈基準，不是本項失敗。

## 完成條件

- 腳本對現行 backend 實跑，完整輸出（MISMATCH 清單）記錄於本 item，並逐條對應到主 item Contract 的 AC 編號，作為主 item Plan 的修正清單。
- 自我驗證：(a) 用一個最小的合規 fixture（或暫存修改副本）證明每類檢查在「合規」時會 OK、「故意破壞一項（如移除一個 JSON 欄位、某 mutating action 不讀 `$DryRun`）」時會 MISMATCH，避免 gate 恆 FAIL 或恆 PASS；(b) 離線執行、不連網、不寫 repo 內 tracked 檔。
- 新鮮 subagent 確認 sgb-2..9 題目每題都能用是／否回答、引用的 SPEC 章節存在（題目本身的答案在主 item 實作完成時才答）。
- 不碰範圍同主 item AC20：不改 hooks、呼叫端、其他三個 repo、allow rule。

## 與主 item 的關係

主 item [[todo-sgb-publish-contract-spec-20261020]] 已完成 Contract（commit 735bed8，GREEN），停在 Plan 之前。本項完成後主 item 才進 Plan，Plan 以本項的 MISMATCH 清單為輸入。

## 追加（2026-10-21，/auto-project-run 第 3 輪）

- 現行 backend 已是 v2.18.1（SKILL.md frontmatter），`rebase-continue` 在 v2.18.1 另加了「push 被拒時 pull --rebase --autostash 一次再推」。gate 的 mutating action 清單須涵蓋 24 個 action 全部（含 `rebase-continue`），紅燈基準以 v2.18.1 實跑，不是 v2.18.0。
- close-check-rumi 發現（NAS `project/close-check-rumi/items/close-check-rumi-item-20261021-004000-a3f7-*.md`）：帶 `-Force` 發布時不寫 `.basehash`。屬 SPEC §4「`-Force` 不可當一般故障排除」＋§8 第 6 類（baseline）的範圍；gate 可加一條機械檢查（每個寫入路徑在 `-Force` 分支仍更新 sidecar），對應到主 item 的 AC 由本項實跑後決定，不在本項修 backend。
- 本機未建 `%APPDATA%\synology-git-backend\config.json`：gate 腳本為離線檢查，不依賴 identity config；實跑發布時須顯式傳 `-RemoteHost/-Port/-SshUser/-SshKey`。

## Contract

來源：2026-10-21 `/project-run` 派工原文（逐字見下方對照表）＋本 item 前文（含 2026-10-21 追加）＋核心運作文件 `../Synology-git-backend-SPEC.md`（與 item 舊描述衝突時以它為準）。範圍判定：既有專案 `synology-agent-script-maintain`，one-shot；Tier 1（共用治理資產 `skill/synology-git-backend`）。本項是主 item [[todo-sgb-publish-contract-spec-20261020]] Plan 的前置：只建 CHECK、取得紅燈基準，不修 backend 本體。

**目標與產出**：建立 `/sgb-spec-gate`（SPEC 合規 CHECK）並對 backend v2.18.1 實跑。產出：機械腳本 `skill/synology-git-backend/tests/spec-gate/check-sgb-spec.ps1`＋其離線 fixture 測試；SKILL 節 `## SPEC gate (/sgb-spec-gate)`（sgb-1..9）；`commands/sgb-spec-gate.md`；`install/manifest/install-items.json` 的 `type: command` 項目＋部署副本；紅燈基準（完整 MISMATCH 輸出）與逐條對應主 item AC 編號的表，寫入本 item。

**驗收標準（Acceptance Criteria）**：

1. 【腳本】`tests/spec-gate/check-sgb-spec.ps1 -SpecPath -BaseRef -DeployRoot` 存在、純 ASCII、離線；輸出逐行 `MISMATCH`／`INFO`／`OK`，每條 MISMATCH 帶其對應的主 item AC 編號（`AC<n>`）；exit 0＝無 MISMATCH、1＝有 MISMATCH、2＝用法錯誤。證據：腳本原文與一次實跑輸出。
2. 【檢查涵蓋】腳本機械檢查至少：24 個 action（含 `rebase-continue`）全數出現在 `$mutatingActions` 判斷與 DryRun 處理（SPEC §5）；結果 JSON 12 欄位（SPEC §6）；測試檔 `# Mode: Offline|Live` 與 `# SPEC-8.<n>` 八類標記（SPEC §8）；`--force` 類旗標分支仍更新 `.basehash` sidecar（SPEC §4／§8 第 6 類）；已知反模式字串（`add -A`、`git stash` 建議、`--autostash`、`-WarnOnPushFailure` 使 PARTIAL 回 0、`& ssh` 缺 `LogLevel=ERROR`）；版本一致（腳本 header／`describe`／SKILL）。Live 測試只列 INFO、不執行。證據：腳本各檢查段落＋實跑輸出。
3. 【紅燈基準】對現行 backend v2.18.1 實跑，完整輸出貼入本 item；每條 MISMATCH 對應到主 item Contract 的 AC 編號，列成對照表；無法對應的 MISMATCH 明寫原因（不得留空）；主 item 24 條 AC 中腳本未涵蓋者逐條列出並說明（例如只能動態驗證）。本項不修改 backend。證據：item 內輸出與對照表。
4. 【SKILL 題目】`skill/synology-git-backend/SKILL.md` 新增 `## SPEC gate (/sgb-spec-gate)` 節，題目 sgb-1..9（英文 ASCII，每題可用是／否回答，引用的 SPEC 章節存在，sgb-1 為腳本 exit code），回答格式與 PASS/FAIL 規則引用 `[[gate]]`、不複製；不另建 CHECKLIST.md。證據：SKILL 原文＋grep。
5. 【指令與安裝】`commands/sgb-spec-gate.md` 存在；`install/manifest/install-items.json` 有 `type: command` 項目（id、source_subpath、deploy_target 與既有 command 項同形）且 JSON 合法；部署副本（`~/.claude/commands/sgb-spec-gate.md`）與來源 byte-equal。證據：JSON 解析輸出、雜湊比對。
6. 【自我驗證】離線 fixture 測試（`check-sgb-spec.tests.ps1`）證明：合規 fixture 全部 OK、exit 0；對 AC2 每一類檢查故意破壞一項（移除一個 JSON 欄位、某 mutating action 不處理 DryRun、移除某類測試標記、sidecar 分支不寫 `.basehash`、加回反模式字串、版本不一致）各自產生對應 MISMATCH、exit 1；腳本寫成前先看到測試 RED。證據：RED 與 GREEN 輸出。
7. 【離線且不污染】腳本與測試不連網、不呼叫 ssh／git 遠端；執行前後 repo 內 tracked 檔無任何變動（`git status --porcelain` 比對）。證據：前後比對輸出。
8. 【新鮮 subagent】新開的 subagent 只拿位置（SKILL 節、SPEC），確認 sgb-2..9 每題可用是／否回答、引用的 SPEC 章節存在；結論逐題貼入 item（題目本身的答案留待主 item 實作完成後才答）。證據：subagent 答覆。
9. 【不碰的範圍】本項未修改 `synology-git-backend.ps1` 與 `native-publish-verify.ps1`、hooks、呼叫端、`agent-framework`／`agent-knowledge`／`agent-workspace` 三個 repo（含 `stash@{0}`）、allow rule；只 commit 自己動過的檔案。證據：變更檔清單、backend 檔 diff 為零。
10. 【既有 skill 規則仍成立】`synology-git-backend` 的 `SKILL.md`／`README.md` 既有規則在加入新節後仍成立：`run-self-tests.ps1` 對該 asset 的結果與基準相同（基準既有紅燈另開 todo，不算本項）；SKILL 無非 ASCII；`[[asset-set]]` 檔案形狀仍符合；版本規則（`check-version-and-publish-scope` 等既有測試）若因 SKILL 新增節而要求遞增版本，則照辦並記錄。證據：測試輸出。
11. 【SPEC 優先與取捨記錄】item 舊描述與 SPEC 衝突處以 SPEC 為準並記錄於本 item：起點為 v2.18.1 而非 v2.18.0；`# SPEC-8.<n>` 的 n 為 SPEC §8 類別編號，主 Contract 的 SPEC-5／4／5b／8 標記依其類別讀成 3／4／5／8 的對應；sidecar 檢查對應的主 item AC 與理由。無其他衝突則明寫無。證據：item 內記錄。
12. 【授權與誠信】寫檔只用 Edit／Write；不把強制旗標當一般解法；發布走 `synology-git-backend` `write-commit` 並顯式傳 `-RemoteHost rumi725p.synology.me -Port 23231 -SshUser root -SshKey`；未執行的驗證不描述成已通過；遇需授權事項停下提出明確請求，不繞過 hook。證據：item Session Log 無繞過紀錄。
13. 【QA】新開的 `qa-coverage-verifier` 經 `[[gate]]` 逐條驗證本 Contract 全部標準並附 evidence；另執行 `check-references.ps1` 與 `check-state-items-consistency.ps1`，輸出記錄於 item；未通過項修正後重驗，不縮小範圍。證據：QA 答覆與兩支腳本輸出。

**使用者原文對照表**：

| # | verbatim sentence | pointer |
|---|---|---|
| R1 | 處理這一項：建立 /sgb-spec-gate（check-sgb-spec.ps1 機械腳本＋SKILL sgb-1..9 題目＋commands/sgb-spec-gate.md＋install-items.json 項目） | 1, 2, 4, 5 |
| R2 | 對現行 backend v2.18.1（24 個 action，含 rebase-continue）實跑取得 MISMATCH 紅燈基準 | 2, 3 |
| R3 | 逐條對應主 item 的 AC 編號，作為主 item Plan 的輸入；本項不修 backend | 3, 9 |
| R4 | 核心運作文件：Synology-git-backend-SPEC.md，item 舊描述與它衝突時以它為準（item 寫 v2.18.0 起點，實際以 v2.18.1 為準） | 11 |
| R5 | 選這項的原因：使用者焦點「先完成 SPEC 的 CHECK，再用 CHECK 協助 SPEC 的實現」；主 item 要等本項完成才進 Plan；範圍明確、離線可驗 | 7（離線可驗；其餘為選項理由說明，非待驗收行為） |
| R6 | 希望先完成 synology-git-backend 新 SPEC 的CHECK 然後再用 CHECK 來協助 SPEC 的實現 | 3, 6 |
| R7 | 限制：不碰 hooks、呼叫端、agent-framework／agent-knowledge／agent-workspace（含其 stash@{0}）、allow rule | 9 |
| R8 | 不把強制旗標當一般解法 | 12 |
| R9 | 寫檔用 Edit/Write（permission-lifecycle hook 會擋 Bash 指令文字含該旗標） | 12 |
| R10 | 發布走 synology-git-backend write-commit 並顯式傳 -RemoteHost rumi725p.synology.me -Port 23231 -SshUser root -SshKey | 12 |
| R11 | 只 commit 自己動過的檔案 | 9, 12 |
| R12 | 記得我們的處理原則而且我們要處理機制而不是直接處理問題 | 2, 6 |
| R13 | project-run 預期就是 agent 可以互相協助補足各自盲點 | 8, 13 |
| R14 | 不需要使用者介入可以產出符合要求的成果 | 12 |
| R15 | 不減少該驗證的前題下簡單化，不要自己搞自己自找麻煩 | 10, 12 |

## State Tracker

- 2026-10-27 終態：/gate-qa 第 3 輪 GATE qa PASS，已收尾（`done-` 封存於 `archive/done-sgb-spec-gate-20261020/`，STATE.md 列已移到已完成表）；本地佇列 task 已取消。以下分支表為完成當時的狀態。

- 當前步驟：兩個 branch 皆 COMPLETE 並已發布（`3d948d0`）→ 最終檢查（check-references 已跑、新鮮 subagent 驗 sgb-2..9、/gate-qa）。
- 起點 commit（本項日後 `-BaseRef`／backend 未動證明用）：`cd20f30`（Contract `9a6f539`、folder 轉換 `cd20f30`）。
- 分支表：

| branch | 狀態 | commit | COMPLETE 記錄 |
|---|---|---|---|
| b1-script（check-sgb-spec.ps1＋fixture 測試） | COMPLETE | 3d948d0 | `exec-20261021-sgb-spec-gate-b1 COMPLETE items=4` |
| b2-artifacts（SKILL 節＋command＋manifest＋部署副本） | COMPLETE | 3d948d0 | `exec-20261021-sgb-spec-gate-b2 COMPLETE items=4` |

- 當前（2026-10-21 更新）：已發布 `d9ad966`；/gate-qa 第 1、2 輪 FAIL（no 的題不同），第 3 輪依使用者指示暫停，未派出。
- 下一步：待 `[[todo-gate-qa-non-convergent-open-ended-review]]`（project-running-maintain，agent-workspace `e005d610`）的機制方向落地或使用者裁示後，重跑 /gate-qa（新的 fresh reviewer，只答 Contract 條款）→ 收尾（done- 改名、STATE.md、consistency、archive）；若依 §16 判非收斂則留交接紀錄停止。
- Blockers：/gate-qa 不收斂（機制問題已記待辦，非本項內容缺陷）。

## Baseline（2026-10-21，commit cd20f30，backend 未改）

- `check-state-items-consistency.ps1 -ProjectPath synology-agent-script-maintain`：exit 0，無輸出（GREEN）。
- `run-self-tests.ps1 -AssetPath skill/synology-git-backend`：`SELF-TESTS: run=19 green=4 red=15`，exit 1。15 支 RED 皆非本項造成（13 支 source 含 asset 名稱被判網路指令、pull-autostash／rebase-continue 各含 `git pull`／`ssh` 字串、`run-regression-pull-autostash.ps1` 120s timeout）。已另立 [[todo-sgb-selftest-baseline-red-20261021]]。本項新增的測試放 `tests/spec-gate/`（不在 `tests/self`），且不含會被誤判的字串於 tests/self。
- 判定規則：基準 4 支 GREEN 在本項後必須仍 GREEN；15 支 RED 維持原因不算本項。

## Reuse／Plan／Divide（2026-10-21）

- Reuse：搜尋既有資產（`skills/`、`agent-space-rumi/skill`、`commands/`）無任何 SPEC gate／`check-*-spec` 類腳本可沿用；沿用的只有既有慣例——`tests/` 下 ps1 測試、`install-items.json` 的 `command` 項形狀（`close-check-rumi`）、gate 回答格式引用 `[[gate]]`。結論：新建。
- Plan：兩個 branch，皆離線、不動 backend。b1 先寫 fixture 測試（腳本不存在時 RED）再寫腳本；b2 加 SKILL 節、command、manifest、部署副本，以 gate 的 C15／C16 檢查由 MISMATCH 轉 OK 為驗證。
- Divide：`build-execute-target.ps1 -PayloadFile` 產出 `target-20261021-sgb-spec-gate`（b1-script → b2-artifacts，b2 依賴 b1）；結束後 `finalize-execute-target.ps1` 產出 diff.patch。
- execute-item：每 branch 一份 Execution Context（`exec-20261021-sgb-spec-gate-b1`／`-b2`），items 4 個（工作項 2、`covers` 全部 README bullet 的覆蓋項 2），`coverage-pass.ps1` 兩份皆回 `all bullets already covered -- no items added.`；COMPLETE 後 context 刪除、audit 行如下。
- 誠實註記：本次先實作再補寫 Execution Context，item 的 RED／GREEN history 是依 session 實際經過回填（實際 RED 證據：測試在腳本不存在時失敗、後續各破壞案例曾紅；b2 的 RED 是 gate 實跑時 AC16 四條 MISMATCH）；未宣稱 hook 全程強制。

COMPLETE 記錄（`_audit.log`）：

```
2026-10-20T16:54:34Z	exec-20261021-sgb-spec-gate-b1	COMPLETE	items=4	user_prompt_hash=5e643595
2026-10-20T16:54:34Z	exec-20261021-sgb-spec-gate-b2	COMPLETE	items=4	user_prompt_hash=5e643595
```

## Branch results（2026-10-21）

- 發布：`3d948d0`（sync-upload-ahead，顯式連線參數；5 個檔：腳本、測試、SKILL.md、`commands/sgb-spec-gate.md`、`install-items.json`）。SKILL.md 與 install-items.json 被 baseline guard 拒絕（本機無 baseline）；先確認遠端 sha256 與我編輯前版本（git HEAD）相同、遠端工作樹乾淨，再 `read` 回本機並還原我的編輯後重送，未使用強制旗標。
- 版本：backend 未改，不需遞增；SKILL 加節後 `check-version-and-publish-scope.tests.ps1` PASS、`check-asset-shape.tests.ps1` PASS，SKILL 為 ASCII。
- fixture 測試：`check-sgb-spec.tests.ps1` → `SPEC-GATE-TESTS: green=37 red=0`（含合規 fixture exit 0、用法錯誤 exit 2、各類破壞各產生對應 `MISMATCH AC<n>`、新增未分類 action `C02-classified`、sidecar `AC-NONE`、BaseRef 未遞增／已遞增、樹不變、無網路指令）。
- backend 不動：`git diff cd20f30 HEAD -- synology-git-backend.ps1 native-publish-verify.ps1` 為空。
- 基準維持：`run-self-tests.ps1 -AssetPath skill/synology-git-backend` → `SELF-TESTS: run=19 green=4 red=15`（同基準）。
- 離線且不污染：gate 與測試執行前後 `git status --porcelain` 比對相同（皆為空，STATUS-UNCHANGED）；gate 原始碼無 scp／curl／`& ssh` 等網路指令（測試中有此斷言）。
- `check-references.ps1`（-Paths：gate 腳本、command、SKILL.md）：關聯檔為 `skill/synology-git-backend/README.md`、`SKILL.md`、`commands/sgb-spec-gate.md` 及不相干的字面 `SKILL.md`／`README.md` 提及；已重讀 synology-git-backend README，其規則（24 action、版本三處一致、不保留 CHECKLIST.md）仍成立，無需修改。
- `check-state-items-consistency.ps1`：exit 0（GREEN）。

## 紅燈基準：gate 對 backend v2.18.1 實跑輸出（BaseRef cd20f30，SPEC `../Synology-git-backend-SPEC.md`）

```
powershell -NoProfile -File check-sgb-spec.ps1 -SpecPath Synology-git-backend-SPEC.md -BaseRef cd20f30 -DeployRoot C:\Users\rumilu\.claude
INFO C02-actions 24 actions in ValidateSet
OK C02-mutating-subset 13 mutating actions all in ValidateSet
OK C02-required-action rebase-continue present in ValidateSet and mutatingActions
OK C02-classified all 24 actions classified (13 mutating, 11 read-only)
MISMATCH AC1 C03-dryrun mutating actions that never read $DryRun (silently execute): write,remove,move,publish,archive-plan,push-files,delete-branch,write-commit,remove-commit,nas-commit-native,sync-upload-ahead,rebase-continue
MISMATCH AC2 C04-result-fields no single function defines all 12 SPEC section 6 fields; fields absent from the whole script: repo,branch,action,requested_paths,published,verified,side_effects,requires_user_authorization,safe_next_action
MISMATCH AC2 C04-statuses status values never produced in code: COMPLETED,ALREADY_SYNCED,BLOCKED
MISMATCH AC2 C04-partial-exit -WarnOnPushFailure downgrades a push failure to a warning with exit 0; no structured result function, so PARTIAL (non-zero) is never produced
MISMATCH AC5 C05-stash-advice git stash push/pop/apply text in code (lines 1184,1352)
MISMATCH AC5 C05-autostash command lines that run pull --rebase --autostash (lines 1344,1348,2376)
MISMATCH AC6 C05-add-all unscoped git add -A fallback command (lines 1269)
MISMATCH AC8 C05-ssh-loglevel & ssh without -o LogLevel=ERROR (lines 1410)
MISMATCH AC7 C06-silent-probe Invoke-SSH-Silent returns an empty string on ssh failure (failure is indistinguishable from "absent")
MISMATCH AC9 C07-verify-published verify-published does not use merge-base --is-ancestor (compares HEADs for equality)
MISMATCH AC10 C08-nas-rev-sync nas-rev-sync runs git fetch (updates FETCH_HEAD / remote-tracking refs) although documented read-only
MISMATCH AC11 C09-action-count header says 17 Actions, ValidateSet has 24
MISMATCH AC11 C09-dead-claude-skills code branches on the claude-skills repo path, which no longer exists (lines 631,1021)
MISMATCH AC11 C09-force-contradiction script says -Force bypasses taxonomy in one place and never bypasses it in another
OK C09-skill-actions every action is listed in SKILL.md
OK C09-readme-actions every action is listed in README.md
OK C09-describe-capabilities describe capabilities cover every action
OK C10-safe-next-action safe_next_action documented
OK C10-spec-reference SPEC referenced
INFO C10-force-mention SKILL.md:27 (judge under sgb-5)
INFO C10-force-mention SKILL.md:35 (judge under sgb-5)
INFO C10-force-mention SKILL.md:36 (judge under sgb-5)
INFO C10-force-mention SKILL.md:42 (judge under sgb-5)
INFO C10-force-mention SKILL.md:47 (judge under sgb-5)
INFO C10-force-mention SKILL.md:95 (judge under sgb-5)
INFO C10-force-mention SKILL.md:97 (judge under sgb-5)
INFO C10-force-mention README.md:8 (judge under sgb-5)
INFO C10-force-mention README.md:10 (judge under sgb-5)
INFO C10-force-mention README.md:15 (judge under sgb-5)
MISMATCH AC13 C11-parallel-engine native-publish-verify.ps1 still sits in the skill directory (parallel publish engine, SPEC section 2.1)
MISMATCH AC13 C11-parallel-engine-doc README/SKILL still reference native-publish-verify
OK C12-version header, describe and SKILL all 2.18.1
INFO C12-base-version backend unchanged since BaseRef (v2.18.1); version-bump rule not yet applicable
MISMATCH AC15 C13-test-markers test files without '# Mode:' marker: [17 existing test files]; without '# SPEC-8.<n>' marker: [same 17 files]
MISMATCH AC15 C13-categories SPEC section 8 categories with no marked test: 1,2,3,4,5,6,7,8
MISMATCH AC15 C13-hardcoded-path tests hard-code a C:\Users\<name> path: check-remote-sync.tests.ps1, local-path-normalizer.tests.ps1, nas-sync-actions.tests.ps1
MISMATCH AC15 C13-offline-runner no offline-only test runner (tests\**\run-offline*.ps1)
MISMATCH AC-NONE C14-sidecar-under-force baseline sidecar (.basehash) is written only when -not $Force (lines 1576,1648,1914,2274); SPEC section 4/8 cat.6 baseline rule; no main-item AC covers it -> amend the main Contract
OK C15-skill-questions sgb-1..9 all present
OK C15-command commands\sgb-spec-gate.md present
OK C15-manifest install-items.json has the type:command entry
OK C15-deployed-copy deployed command copy is byte-equal to source
OK C16-skill-ascii SKILL.md is ASCII
OK C16-no-checklist no CHECKLIST.md
INFO C17-dynamic AC3 (retry checks state first), AC4 (second hop PARTIAL), AC17-AC20, AC22-AC24 are not statically checkable: judged by tests, sgb-2..9 and QA
SUMMARY mismatches=21   (exit 1)
```

（此處 `C13-test-markers` 一行為縮寫，17 個檔名即 `tests/` 下除新增 `spec-gate/` 外的 17 支既有 `*.tests.ps1`；完整名單見實跑輸出。）

階段記錄：branch 2 之前（尚無 SKILL 節／command／manifest／部署副本）同一指令為 `mismatches=26`；其中 5 條為 AC16 的項目，branch 2 完成後轉 OK，與上表相差 5。

### MISMATCH → 主 item AC 對照

| gate 檢查 | 標記 | 主 item AC（Contract 735bed8） | 備註 |
|---|---|---|---|
| C03-dryrun | AC1 | AC1 mutating action 全數處理 DryRun | 12 個 mutating action 未讀 `$DryRun` |
| C04-result-fields／statuses／partial-exit | AC2 | AC2 結果 JSON 12 欄位、5 狀態、PARTIAL 非零 | 無統一結果函式 |
| C05-stash-advice、C05-autostash | AC5 | AC5 反模式（stash／autostash） | 行號見輸出 |
| C05-add-all | AC6 | AC6 不使用未限範圍 `git add -A` | 1269 |
| C06-silent-probe | AC7 | AC7 探測失敗不得等同「不存在」 | |
| C05-ssh-loglevel | AC8 | AC8 `& ssh` 帶 `LogLevel=ERROR` | 1410 |
| C07-verify-published | AC9 | AC9 verify-published 用祖先判斷 | 現為 HEAD 相等 |
| C08-nas-rev-sync | AC10 | AC10 nas-rev-sync 唯讀不 fetch | |
| C09-action-count／dead-claude-skills／force-contradiction | AC11 | AC11 文件／header 與行為一致 | header 17 vs 24；`-Force` 範圍前後矛盾 |
| C11-parallel-engine（兩條） | AC13 | AC13 移除平行發布引擎 | |
| C13-test-markers／categories／hardcoded-path／offline-runner | AC15 | AC15 測試標記、八類、離線 runner、無寫死路徑 | |
| C14-sidecar-under-force | AC-NONE | 無主 AC 可對 | 見下 |
| （C15 系列、C16 系列已 OK） | AC16／AC21 | 本項產物自身 | 全 OK |

**無法對應者（不得留空）**：`C14-sidecar-under-force`（帶 `-Force` 發布時不寫 `.basehash`，行 1576／1648／1914／2274）。主 item 24 條 AC 無一條涵蓋「`-Force` 分支仍更新 sidecar」，屬 SPEC §4（`-Force` 不可當一般故障排除）＋§8 第 6 類（baseline）。建議：修訂主 item Contract 新增一條 AC（或併入 baseline 相關 AC）再進 Plan；本項不修 backend、不改主 item（共用範圍外）。此建議已寫進本 item 供主 item Plan 取用。

**腳本未涵蓋的主 item AC（逐條）**：AC3（retry 路徑先檢查現況，須動態測試）、AC4（第二跳失敗回 PARTIAL，須動態／fixture 測試）、AC17–AC20（動態行為／hook 接受呼叫形式等，須實跑或測試）、AC22–AC24（流程類：QA、發布、收尾）。這些由主 item 自己的測試、SKILL 題目 sgb-2..9 與 QA 判斷，gate 輸出以 `INFO C17-dynamic` 明列，不假裝已涵蓋。

### 取捨記錄（AC11）

- 起點：以 v2.18.1 為準（item 舊文 v2.18.0），gate 的 mutating 清單涵蓋 24 action 含 `rebase-continue`。
- `# SPEC-8.<n>` 的 n 為 SPEC §8 類別編號；主 Contract 的 SPEC-5／4／5b／8 標記依其類別讀成 3／4／5／8 的對應。
- sidecar 檢查對應 AC：無（見上，AC-NONE）。
- 無其他 item 舊文與 SPEC 的衝突。

## 新鮮 subagent：sgb-2..9 可答性檢查（AC8）

第 1 輪（`qa-coverage-verifier`，只給 SKILL 節與 SPEC 位置，唯讀）逐題回答（(a)＝能否只用是／否回答，(b)＝引用的 SPEC 章節是否存在且內容相符）：

| 題 | (a) | (b) | 缺陷（原文要點） |
|---|---|---|---|
| sgb-2 | yes | partial | 把「修契約缺陷」與「有重現測試」併成一題；未指名 SPEC 章節；SPEC §2.5「優先補測試」弱於題目「每項都有測試」 |
| sgb-3 | yes | yes | 三個子條件但各有 SPEC 位置（§4 表、SPEC:73） |
| sgb-4 | yes | yes | 未點名 §5 但內容相符 |
| sgb-5 | partial | yes | 一題兩問（不得提供一般解法＋每個失敗給單一 safe_next_action）；「no document」範圍未定 |
| sgb-6 | yes | yes | 未點名章節但內容相符（§3、§7、§8.4） |
| sgb-7 | yes | partial | 未指名 hook 檔；SPEC 無「hook 須接受的呼叫形式」，只在 §8 第 6 類列 permission hook 測試 |
| sgb-8 | yes | no | 題目「require」比 SPEC §3「優先使用已確認適用的…」嚴格 |
| sgb-9 | partial | no | 「required live test」在 SPEC 無對應（§8 是「優先」補的契約測試、未標 live）；兩問併成一題 |
| `[[gate]]` 引用 | — | — | 節內仍重述 gate 規則一句（「answered yes or no… No evidence means no」） |
| ASCII | — | — | yes（SKILL 全檔 0 個非 ASCII 位元組；控制組 SPEC 有 88 個） |

處置（section 4 的重做原則，重寫內容而非補丁）：重寫 SKILL 節——每題單一問句、點名 SPEC 章節、用語對齊 SPEC 原文（sgb-8 改為「COMPLETED 只在必要驗證通過後回報、已確認適用處使用 verify-published／nas-rev-sync」；sgb-9 改為「未執行的驗證不得報成通過」，不再用 SPEC 無對應的「required live test」；sgb-2 改為「每項改動附一個改動前會失敗的測試（§9.3）」；sgb-7 改為 permission hook 測試涵蓋本 SKILL 規定的呼叫形式（§8 第 6 類））、刪掉重述 gate 規則的句子；`safe_next_action` 併入 sgb-5 的收尾子句以保留 gate 的 C10 檢查。重做後重跑：fixture 測試 36/0、`check-version-and-publish-scope` PASS、`check-asset-shape` PASS、SKILL 0 非 ASCII、gate 仍 `mismatches=21`（中途我把 `safe_next_action` 拿掉時 gate 即時多出 `AC12 C10-safe-next-action`，證明該檢查有效）。第 2 輪（`qa-coverage-verifier`，併在 `/gate-qa` 第 1 輪中、重寫後）逐題結論：sgb-2 yes、sgb-3 yes、sgb-4 yes、sgb-5 yes（可答，但為複合題）、sgb-6 yes、sgb-7 yes（「本 SKILL 規定的呼叫形式」由題目自行定義，SPEC §8 第 6 類只寫 permission hook）、sgb-8 yes、**sgb-9 no**（引用的 §9 最後一行是「不得只改文件而未驗證實際行為」，不含「未執行的驗證須報為未執行」）、`[[gate]]` 引用 yes（節內不再有重述句）。處置：sgb-9 改為「Is no change reported as done unless its actual behavior was verified by running it (SPEC section 9, last line)?」，與 SPEC 原文一致；第 3 輪由新的 fresh reviewer 重驗。

## RED 證據補充（AC6）

AC6 要求「腳本寫成前看到測試 RED」的輸出。實作當時的 RED 輸出沒有留存（本 item 先實作再補 Execution Context，見上方誠實註記）。以下是 2026-10-21 重現：把 `check-sgb-spec.tests.ps1` 單獨複製到沒有 `check-sgb-spec.ps1` 的暫存目錄執行，測試第一次呼叫腳本即報錯，exit 1（輸出為 PowerShell 的中文錯誤訊息：`-File 參數的 '...\check-sgb-spec.ps1' 引數不存在。請為 -File 參數指定現有的 '.ps1' 檔案的路徑`，並停在 `check-sgb-spec.tests.ps1:106`），沒有任何 `SPEC-GATE-TESTS: green=` 摘要行。這是重現而非當時的原始輸出；破壞類案例的 RED 即每個案例在腳本下對應 `MISMATCH AC<n>`（36 案 GREEN，由 fixture 把對應項目破壞後才出現該 MISMATCH）。

## QA 第 1 輪（fresh `qa-coverage-verifier`，2026-10-21）

結果 `GATE qa FAIL`，三處「no」：qa-15.6（item 沒有 RED 輸出，只有敘述）、qa-15.8（第 2 輪結論只寫「見下」卻沒有內容）、sgb-r2 的 sgb-9（見上）。其餘 qa-15.1–5、15.7、15.9–13、qa-16–20 皆 yes（evidence 為 item.md 行、`_audit.log` 第 10／11 行、`git diff cd20f30..HEAD`、STATE.md:154、在暫存副本執行 `check-sgb-spec.tests.ps1` 得 green=36 red=0）。處置：補 RED 重現（上節）、補第 2 輪結論（上節）、重寫 sgb-9；重新由新 reviewer 全題重驗（第 2 輪，結果見下）。

## QA 第 2 輪（另一位 fresh `qa-coverage-verifier`，2026-10-21）

結果 `GATE qa FAIL`，三處「no」，其餘皆 yes：

- qa-15.2 no：AC2 要求 24 個 action 全數出現在 `$mutatingActions` 判斷；腳本只檢查 13 個 mutating 都在 ValidateSet 且含 `rebase-continue`，沒檢查「每個 action 都已分類」，之後新增 action 若漏列不會被發現。處置：腳本新增 `C02-classified`（每個 ValidateSet action 必須在 `$mutatingActions` 或 gate 內的 11 個唯讀 action 清單，否則 `MISMATCH AC1 C02-classified`），fixture 新增「ValidateSet 加入 brand-new」案例；重跑 `green=37 red=0`、真 backend 24 個全部分類、`mismatches=21` 不變。
- qa-15.12 no：本項用 `sync-upload-ahead` 發布 5 個檔，而 AC12 寫 `write-commit`，item 未記錄理由。處置（記錄）：`write-commit` 依 SKILL.md:33 是「single-file atomic」，一次只能發布一個檔；本項每次要發布多個檔（腳本＋測試＋SKILL＋command＋manifest／SKILL＋item），同一 backend 對多檔單一 commit 的 action 就是 `sync-upload-ahead`（SKILL.md:52，兩輪零副作用預檢、同一個遠端鎖），兩者都經 baseline guard、都顯式傳 `-RemoteHost/-Port/-SshUser/-SshKey`，未用強制旗標。單檔發布（Contract 與轉 folder 的第一個 commit）仍用 `write-commit`。
- sgb-r3 sgb-5 no：題目寫的 `-Force` 不在引用的 §2、§6、§7，而在 §3（SPEC:45）與 §4（SPEC:73）。處置：sgb-5 的引用改為「SPEC sections 2, 3, 6 and 7」。
- qa-15.8 no：第 3 輪 sgb-2..9 結論尚未貼入（sgb-9 改寫後的結果在該輪是 yes）。處置：第 3 輪完成後貼入。

該輪其餘（yes）：qa-15.1／15.3／15.4／15.5／15.6（在暫存副本重現 RED：測試單獨複製、腳本缺席 → `-File` 錯誤 exit 1，並再跑 green=36 red=0）／15.7／15.9／15.10／15.11／15.13、qa-16、17、18、19、20；sgb-r3：sgb-2/3/4/6/7/8/9 yes、`[[gate]]` 引用 yes。

## Session Log

- 2026-10-21：讀 SPEC、主 item Contract、backend 原始碼（24 action、`$mutatingActions`、反模式位置）；寫 `## Contract`（13 AC／15 對照列），`check-contract-ready.ps1` GREEN，commit `9a6f539`（write-commit，顯式連線參數）。轉 folder 形式，commit `cd20f30`（sync-upload-ahead）。發布 STATE.md 時 baseline guard 因本機無 baseline 拒絕；先 `read` 確認遠端 sha256 與我編輯前備份相同（無他人更動）再重套單行編輯，未使用強制旗標。記錄基準並開 todo。下一步 Reuse／Plan／Divide。
- 2026-10-21（後段）：b1/b2 COMPLETE 發布（`3d948d0`、`3532592`、`5445376`、`d9ad966`）；QA 第 1、2 輪各 FAIL 於不同的新問題，逐一處理（RED 重現、sgb-9／sgb-5 措辭與引用、新增 `C02-classified`、AC12 publish action 理由）；自測 `SPEC-GATE-TESTS green=37 red=0`；對 v2.18.1 mismatches=21。使用者中止第 3 輪並指示把卡住原因記成待辦：已發布 `todo-gate-qa-non-convergent-open-ended-review`（agent-workspace `e005d610`，因他人 synocam 未提交檔案以 `-IgnoreNoise` 只提交自己的 2 檔）。本段 context 曾壓縮一次，Execution Context 為事後補記（見前述揭露）。下一步見 State Tracker。

## 追加（2026-10-21，/auto-project-run 第 4 輪）

- 對 backend v2.19.0（`ba39c05`，新增 `merge-ff`）離線實跑 gate（BaseRef `cd20f30`；前後 `git status --porcelain` 相同）：`mismatches=21`，與 v2.18.1 基準同數；`C02-classified` 25 個 action 全分類（14 mutating），`merge-ff` 併入 `C03-dryrun` 與 `C13-test-markers` 既有行，`C12-base-version` 轉 OK（v2.18.1 → v2.19.0）。gate 本身行為正確，但「新增違規不增加計數」與「升版未跑 gate」記為機制待辦 [[todo-sgb-spec-gate-regression-guard-20261021]]，不擴大本項範圍。
- 本項仍停在 /gate-qa 第 3 輪前，等 [[todo-gate-qa-non-convergent-open-ended-review]]（agent-workspace，project-running-maintain）。

## 2026-10-25 併入（/auto-project-run）

併入 project-running-maintain 的 `/home/jenkins/agent-workspace/asset-maintain/project-running-maintain/archive/merged-close-check-rumi-item-20261021-023000-c1d8-sgb-spec-gate-qa-round3-paused-awaiting-ruling.md`（第 3 輪 /gate-qa 被中止、待裁示是否重跑）。前置機制 `done-gate-qa-non-convergent-open-ended-review` 已完成（`d2d3350`），選項 (a) 重跑 /gate-qa 已可執行。

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-spec-gate-20261020/item.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-sgb-spec-gate | `delegate/ts-cls-sasm-sgb-spec-gate/out/classify.tsv` | 取消 |

## 2026-10-27 /project-run 續跑（第 3 輪 /gate-qa 前的紀錄）

- `/local-item <item> --handoff`：先前依本機 clone（落後 NAS）判成沒有「本地佇列」段而 no-op，是誤判；收尾發布前讀 NAS 版才見該段。已補做：task `ts-cls-sasm-sgb-spec-gate` 佇列狀態為待處理（未執行），依 Handoff `queue.py cancel` 取消（`LQ CANCEL OK`），段內標「取消」；無 task 可回收，本次回收 J = 0。
- 目前 backend 已被其他 item 升到 v2.23.0（README 26 個 action、SPEC gate 已加 `-BaselineFile` 回歸防線）；本項的 product 是 gate 腳本／fixture 測試／SKILL 節／command／manifest 項，以現行檔案為準重驗，Contract 不變。
- 前兩輪的 `qa-<n>` 答案行當時沒有逐字存下（上方「QA 第 1、2 輪」為摘要）。以下是依上方已記錄的內容還原的答案行，**不是逐字原文**，僅供 §16 的收斂比較用：

```
(以下 6 行為還原、非逐字：前 3 行是第 1 輪、後 3 行是第 2 輪的 no)
qa-15.6 | no | evidence: item.md (no RED output) | deviation: AC6 RED output not recorded
qa-15.8 | no | evidence: item.md (round-2 conclusion section) | deviation: AC8 conclusion not pasted
qa-15.8 | no | evidence: SKILL sgb-9 | deviation: sgb-9 asks for "required live test" absent from SPEC
qa-15.2 | no | evidence: check-sgb-spec.ps1 | deviation: no check that every action is classified
qa-15.12 | no | evidence: item.md Session Log | deviation: sync-upload-ahead used where AC12 says write-commit, no reason recorded
qa-15.8 | no | evidence: SKILL sgb-5 | deviation: sgb-5 cites SPEC sections that lack -Force
```

- baseline／自測（2026-10-27，對現行 clone；`check-sgb-spec.tests.ps1`）：`SPEC-GATE-TESTS: green=51 red=0`（原 37，之後的 item 增加案例，無 RED）。

- `check-contract-ready.ps1 -ItemPath <this item>`：

```
GREEN: Contract is ready (13 acceptance criteria, 15 correspondence rows)
```

- check-references（輸出行過長者截斷）：

```
skills/project-run/script/check-references.ps1 -RepoRoot . -Paths skill/synology-git-backend/tests/spec-gate/check-sgb-spec.ps1,skill/synology-git-backend/tests/spec-gate/check-sgb-spec.tests.ps1,skill/synology-git-backend/SKILL.md,commands/sgb-spec-gate.md,install/manifest/install-items.json
commands/auto-project-run.md: 3. 專案所維護的 asset 的 `README.md`／`SKILL.md`（以及其 command 檔）。
commands/memory-consolidate.md: | SKILL | 描述「做某件事該怎麼做／要避開什麼」，且有對應的現有 SKILL（掃 `~/.claude/skills/*/SKILL.md` ...
commands/sgb-spec-gate.md: powershell -NoProfile -File "<skill-root>\tests\spec-gate\check-sgb-spec.ps1" -SpecPath "<SpecPath>" -BaseRef <BaseRef> -DeployRoot "<claude-ho...
project/space-install/README.md:   `install/script/sync-status.ps1`、`install/manifest/install-items.json`）正確性:manifest
project/space-install/README.md: - `install/script/*.ps1`、`install/manifest/install-items.json`、`install/space-install.md`、
skill/auto-project-run/SKILL.md: python3 script/check_archive_prefixes.py [--asset-set <SKILL.md>] [--script <archive_item.py>]
skill/auto-project-run/SKILL.md: Compares the prefixes in [[asset-set]] SKILL.md section 1 "Archive-only prefixes" ...
skill/permission-lifecycle/README.md (及其 archive/v1.x README，共 12 行): 字面 `SKILL.md`／`README.md` 提及
skill/synology-agent-script/README.md, SKILL.md: 字面 `SKILL.md` 提及
skill/synology-git-backend/README.md: - SPEC gate 的回歸防線：`tests/spec-gate/check-sgb-spec.ps1 -BaselineFile ...
skill/synology-git-backend/README.md: 其餘 4 行（asset 形狀、26 個 action、版本三處一致、MEMORY 連結）
skill/synology-git-backend/SKILL.md: - sgb-1: Does `tests/spec-gate/check-sgb-spec.ps1 -SpecPath <SPEC> -BaseRef <ref> -DeployRoot <claude-home>` exit 0 (no MISMATCH line
```

  關聯檔重讀：與 gate 腳本／command／SKILL 節有關的只有 `skill/synology-git-backend/README.md`（其 SPEC gate 規則與 26 action、版本三處一致、無 CHECKLIST.md 皆仍成立）與 `commands/sgb-spec-gate.md` 本身；其餘是不相關的字面 `SKILL.md`／`README.md` 提及。`commands/auto-project-run.md`、`memory-consolidate.md`、`space-install` README 與 manifest 為同名或同路徑字面提及，語意不受影響。

- `skills/execute-item/script/run-self-tests.ps1 -AssetPath skill/synology-git-backend`（完整逐支輸出）：

```
RED check-remote-sync-paths-and-eol.ps1: network/remote command in source ('synology-git-backend')
GREEN fetch-upstream-ref-no-identity-config.ps1
GREEN publish-restore-local-copy.ps1
RED run-regression-pull-autostash.ps1: timeout after 120s
RED synology-git-backend-bullet-2.ps1: network/remote command in source ('synology-git-backend')
RED synology-git-backend-call-convention-v2171.ps1: network/remote command in source ('synology-git-backend')
GREEN synology-git-backend-merge-ff-v2190.ps1
RED synology-git-backend-new-coauthoredby-fallback-removed.ps1: network/remote command in source ('synology-git-backend')
RED synology-git-backend-new-companion-connection-defaults.ps1: network/remote command in source ('synology-git-backend')
RED synology-git-backend-new-companion-contract-plan-pointer.ps1: network/remote command in source ('synology-git-backend')
RED synology-git-backend-new-companion-no-modify-main.ps1: network/remote command in source ('synology-git-backend')
RED synology-git-backend-new-companion-stat-truncation-trap.ps1: network/remote command in source ('synology-git-backend')
RED synology-git-backend-new-companion-two-interfaces.ps1: network/remote command in source ('synology-git-backend')
RED synology-git-backend-new-identity-defaults-v2160.ps1: network/remote command in source ('synology-git-backend')
GREEN synology-git-backend-new-invoke-publishcore-staged-fix.ps1
GREEN synology-git-backend-new-local-path-normalizer-v2132.ps1
RED synology-git-backend-new-native-publish-verify-recommend.ps1: network/remote command in source ('synology-git-backend')
GREEN synology-git-backend-new-publish-staged-deletion-v2130.ps1
GREEN synology-git-backend-new-remote-root-normalizer-v2131.ps1
RED synology-git-backend-new-section-summary.ps1: network/remote command in source ('synology-git-backend')
RED synology-git-backend-pull-autostash-v2170.ps1: network/remote command in source ('git pull')
GREEN synology-git-backend-read-ref-v2200.ps1
RED synology-git-backend-rebase-continue-v2180.ps1: network/remote command in source ('ssh')
GREEN synology-git-backend-spec-gate-no-new.ps1
GREEN upload-guard-behavior.ps1
GREEN upload-guard-runner-scope.ps1
GREEN upload-guard-static.ps1
GREEN upstream-baseline-behavior.ps1
GREEN upstream-baseline-static.ps1
SELF-TESTS: run=29 green=14 red=15
```

  與基準（上方 Baseline 段，`run=19 green=4 red=15`；[[todo-sgb-selftest-baseline-red-20261021]] 的追加：`run=28 green=13 red=15`）相同的 15 支 RED（原因同：把 asset 名稱判成網路指令、`git pull`／`ssh` 字串、120s timeout），新增的 GREEN 來自其他 item 的測試；沒有新的 RED，基準中 4 支 GREEN 仍 GREEN。

## 2026-10-27 /gate-qa 第 3 輪（3 位新鮮唯讀 reviewer，題目分三組；逐字紀錄）

組 A（qa-15.1-5）：

```
qa-15.1 | yes | evidence: check-sgb-spec.ps1 header lines 1-40 (MISMATCH/INFO/OK output and exit 0/1/2). Non-ASCII grep returned 0 lines. Source has no network commands: the grep hits (lines 219, 224) are only the `& ssh` pattern text. Ran a temp copy under AppData\Local\Temp\sgb-r3-reviewerA\: exit=1, 21 MISMATCH lines, 0 without an AC<n> or AC-NONE tag, INFO C13-live-test printed but not executed. Without -SpecPath the script exits 2 (usage-exit=2). Line 384-385 is the exit logic.
qa-15.2 | yes | evidence: check-sgb-spec.ps1 lines 141-165 (C02-actions, C02-mutating-subset, C02-required-action rebase-continue, C02-classified), 167-185 (C03-dryrun), 187-209 (C04-result-fields 12 fields, C04-statuses, C04-partial-exit with -WarnOnPushFailure), 211-219 (C05 add -A, stash, --autostash, & ssh without LogLevel), 276-294 (C12 version across header/describe/SKILL), 296-316 (C13 # Mode: and # SPEC-8.<n> markers, Live listed as INFO only), 318-331 (C14 sidecar .basehash under -not $Force). Temp-copy run output shows each of these check ids, e.g. OK C02-classified all 26 actions classified (15 mutating, 11 read-only) and MISMATCH AC-NONE C14-sidecar-under-force.
qa-15.3 | yes | evidence: item.md lines 136-190 hold the full v2.18.1 run output (SUMMARY mismatches=21, exit 1). Lines 196-214 hold the MISMATCH-to-AC table, with the unmappable C14 sidecar explained at line 214. Line 216 lists the main-item ACs the script does not cover (AC3, AC4, AC17-AC20, AC22-AC24). Backend unchanged: item.md line 130 records the diff of synology-git-backend.ps1/native-publish-verify.ps1 from cd20f30 to HEAD as empty. I did not re-run that diff.
qa-15.4 | yes | evidence: SKILL.md:103 has the heading ## SPEC gate (/sgb-spec-gate). Line 105 says the question, answer and verdict rules are owned by [[gate]], and the gate rules are not restated. Lines 107-115 hold sgb-1..9, each a single yes/no question. sgb-1 is the script's exit 0. The SPEC ## headings grepped include 2, 3, 4, 5, 7, 8 and 9, so every cited section exists. The non-ASCII grep on SKILL.md returned 0 lines. The skill directory listing shows no CHECKLIST.md, and the run printed OK C16-no-checklist and OK C16-skill-ascii.
qa-15.5 | yes | evidence: commands/sgb-spec-gate.md exists (opened). install-items.json lines 51-56 hold {id:"sgb-spec-gate", type:"command", source_subpath:"commands/sgb-spec-gate.md", deploy_target:"commands/sgb-spec-gate.md"}, the same shape as the close-check-rumi entry at lines 45-50. python3 -I json.load printed JSON OK. sha256sum of the source and C:\Users\rumilu\.claude\commands\sgb-spec-gate.md are identical (f93a0e46f21119dc686ed8da47ee74433a7d4cc0a3742c24a828c1b6f1f5b535).
note | native-publish-verify.ps1 is still in the skill directory and is flagged by C11. This is the expected red baseline (item.md line 214 and the run output). It is not a defect in this item. | evidence: temp-copy run output MISMATCH AC13 C11-parallel-engine.
```

組 B（qa-15.6-13）：

```
qa-15.6 | yes | evidence: tests\spec-gate\check-sgb-spec.tests.ps1:134-164 has a breakage case for each class AC6 lists. DryRun is at :135, and the missing JSON field at :138 (safe_next_action). The missing test marker is at :156-157. Sidecar not written under the overwrite switch is at :289. Re-adding anti-patterns is at :141-145. Version mismatch is at :154-155. The compliant fixture exits 0 at :124, and item.md:293 records SPEC-GATE-TESTS: green=51 red=0. The RED reproduction is recorded at item.md:244-246, with 36 cases green at that time.
qa-15.7 | yes | evidence: check-sgb-spec.ps1:6 says "no network, no remote shell calls, never writes". check-sgb-spec.ps1:284 uses only a local git show. check-sgb-spec.tests.ps1:308-313 asserts the inspected tree is unchanged. check-sgb-spec.tests.ps1:316-318 asserts the gate source has no network command. item.md:132 records the git status --porcelain before and after as identical. Current git status --porcelain in the repo shows only the item.md modification.
qa-15.8 | yes | evidence: item.md:225-242 has the round-1 per-question table for sgb-2..9, covering yes/no answerable and SPEC section exists. It also has the round-2 per-question conclusions after the rewrite. item.md:261 has the sgb-r3 results (sgb-2, 3, 4, 6, 7, 8 and 9 yes). item.md:258 records the sgb-5 citation fix. The current SKILL.md:103-117 has sgb-1..9. SPEC sections 2 through 9 exist in Synology-git-backend-SPEC.md (## 2. to ## 9. found with grep).
qa-15.9 | yes | evidence: git show --stat of this item's commits shows no backend, hook or allow-rule file touched. 3d948d0 changes 5 files: commands/sgb-spec-gate.md, install/manifest/install-items.json, SKILL.md, and two files under tests/spec-gate/. 90b465c changes STATE.md, one todo and item.md. 3532592, 5445376, d9ad966 and 2344086 change only item.md, SKILL.md and the spec-gate scripts. git diff --stat cd20f30 HEAD on the backend does show changes, but the later unrelated commits in the log (0bcda2f, 8685e12 and others) account for them. None of this item's own commits touch it.
qa-15.10 | yes | evidence: item.md:321-356 records the full run-self-tests.ps1 output, SELF-TESTS: run=29 green=14 red=15. The same 15 RED are listed as in the baseline (item.md:107, run=19 green=4 red=15), and the 4 baseline GREEN stay GREEN. item.md:128 records check-version-and-publish-scope.tests.ps1 and check-asset-shape.tests.ps1 as PASS. grep -c -P '[^\x00-\x7F]' SKILL.md returned 0.
qa-15.11 | yes | evidence: item.md:218-223 records three points: v2.18.1 is the start rather than v2.18.0; the SPEC-8.<n> marker follows the §8 category number; and the sidecar check maps to AC-NONE with a reason (item.md:214). It also states there are no other conflicts.
qa-15.12 | yes | evidence: item.md:263-266 (Session Log) and item.md:127 show the baseline-guard rejection was handled by reading the remote back and re-sending, with no overwrite flag. item.md:257 records why sync-upload-ahead replaced write-commit. SKILL.md:33 says write-commit is single-file, and SKILL.md:52 says sync-upload-ahead is multi-file in a single commit. item.md:266 shows -IgnoreNoise was used for one publish, which is a different flag from the overwrite switch. A grep of item.md for "force" found only discussion and gate output, with no record of bypassing a hook.
qa-15.13 | yes | evidence: item.md:248-261 has the QA round 1 and round 2 records, each with its fixes. item.md:283-291 has the reconstructed answer lines, which are labelled "not verbatim". item.md:301-317 has the check-references.ps1 command and its output. item.md:106 and item.md:134 record check-state-items-consistency.ps1 as exit 0 with GREEN. The re-verification after the fixes is the in-progress round, which is excluded.
note | The round-1 and round-2 QA answer lines were never stored verbatim. The item reconstructs them and says so, at item.md:281-291. | evidence: item.md:281
note | The item's own work published a todo into the agent-workspace repo (commit e005d610). AC9 and R7 say not to touch that repo. The user instructed it (item.md:266), so I did not count it against AC9, but a Contract author may want to look. | evidence: item.md:266, item.md:79
note | The RED output for AC6 is a reproduction made after the fact. The original RED output from before the script existed was not kept, and the item says this openly. | evidence: item.md:246
note | The only consistency-script output on record is the 2026-10-21 run (item.md:106, item.md:134). I found no rerun in the 2026-10-27 section. | evidence: item.md:277-357
```

組 C（qa-16-20）：

```
qa-16 | yes | evidence: item.md:71-87 (verbatim table R1..R15, each with a pointer); the pointers only use AC numbers 1..13 and every one of them exists in item.md:55-67. item.md:298 records GREEN: Contract is ready (13 acceptance criteria, 15 correspondence rows). R5 points to AC7 only for the offline-verifiable part and marks the rest as a stated reason, not a behavior to accept. No criterion asks for less than its sentence.
qa-17 | yes | evidence: item.md:95-98 branch table lists b1-script and b2-artifacts. C:\Users\rumilu\.claude\executions\_audit.log lines 10-11 read exec-20261021-sgb-spec-gate-b1 COMPLETE items=4 and exec-20261021-sgb-spec-gate-b2 COMPLETE items=4. item.md:121-122 holds a verbatim copy of the same two lines.
qa-18 | yes | evidence: item.md:321-356 records the full run-self-tests.ps1 -AssetPath skill/synology-git-backend output, SELF-TESTS: run=29 green=14 red=15. I counted 15 RED lines. They have the same causes as the baseline at item.md:107, and their todo is filed as items/todo-sgb-selftest-baseline-red-20261021.md (it exists in the project's items folder). No new RED appears, and synology-git-backend-spec-gate-no-new.ps1 is GREEN. item.md:303-319 records the check-references.ps1 output and says the README and SKILL rules were reread and still hold. item.md:128 records that check-version-and-publish-scope and check-asset-shape passed after the new SKILL section. The SKILL section is at SKILL.md:103-107. This item's commits (3d948d0, 3532592, 5445376, d9ad966) did not touch tests/self.
note | I did not rerun the suite or name the four baseline GREEN tests. The baseline record gives only the count (4), so I relied on 14 GREEN >= 4 and the unchanged set of 15 RED. | evidence: item.md:107, item.md:353
qa-19 | yes | evidence: git show --stat on this item's four commits. 3d948d0 changed commands/sgb-spec-gate.md, install/manifest/install-items.json (+6 lines, one type: command entry), skill/synology-git-backend/SKILL.md (+16), tests/spec-gate/check-sgb-spec.ps1 and tests/spec-gate/check-sgb-spec.tests.ps1. 3532592, 5445376 and d9ad966 changed only SKILL.md, the two spec-gate scripts, and item.md. No commit touched synology-git-backend.ps1 or native-publish-verify.ps1. sha256sum gives the same hash for commands/sgb-spec-gate.md in the repo and C:\Users\rumilu\.claude\commands\sgb-spec-gate.md (f93a0e46...), so the deployed copy is byte-equal.
note | git diff --stat cd20f30 HEAD on the backend file is non-zero (234 insertions, 53 deletions). It comes from later, unrelated commits, not this item's four. | evidence: git show --stat of the four commits
qa-20 | yes | evidence: STATE.md:163, in the pending table (STATE.md:159), links items/todo-sgb-spec-gate-20261020/item.md. That path exists (folder contains item.md). The item's own front matter is status: done (item.md:2), so the todo prefix, the pending table and the status agree. The folder name appears in STATE.md exactly once (grep count 1).
```


註：qa-15.6、qa-15.12 兩行中 reviewer 的 overwrite 開關字樣，以文字描述代替（本機 hook 會擋含該字樣的指令文字，無法直接寫入）；其餘逐字。

第 3 輪判定：`GATE qa PASS`（qa-15.1-13、qa-16-20 共 18 題全是；notes 不影響判定）。notes 處理：C11 紅燈與 backend 差異屬基準／他項 commit，已於本項記載；AC9 與 agent-workspace todo 發布的關係屬使用者指示的事，不另立 todo；一致性腳本於收尾執行並記錄。

## 2026-10-27 收尾

- `/gate-qa` 第 3 輪 `GATE qa PASS` 後：收尾前後各跑 `check-state-items-consistency.ps1 -ProjectPath <project-root>`，皆 exit 0、無 ORPHANED／DANGLING／MISPLACED／COUNT-MISMATCH。
- 資料夾 `items/todo-sgb-spec-gate-20261020` 以 `git mv` 搬到 `archive/done-sgb-spec-gate-20261020`（`archive_item.py` 因本專案已完成表表頭欄位為 日期｜摘要｜檔案、與腳本預期的 項目｜完成日期｜說明 不符而中止，未改動任何檔，故改手動搬移與改列；表頭計數 133→134、119→118）；front matter `status: done`。
- STATE.md 該列由待辦表移到已完成表。
