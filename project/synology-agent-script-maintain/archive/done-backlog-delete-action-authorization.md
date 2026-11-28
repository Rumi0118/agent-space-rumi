---
source: STATE.md
source_heading: "待辦 (sub-item: lines 94-102)"
original_date: n/a
status: todo
---

- [ ] **刪除動作一律需要使用者一次性授權**（適用既有的 `skills-delete` / `todo-delete`，
  以及上一條要新增的刪除動作）。
  使用者 2026-08-30 明示：**「使用者給的刪除授權都是一次性的」**——一次授權只涵蓋那一次那個標的，
  不延用到下一次、不延用到同類型的其他標的、也不因為「上次也是刪這個」而視為已授權。
  實作要求：
  1. SKILL.md 明文寫出這條規則，與其他 action 分開列
  2. 任何刪除動作在**沒有本次授權**時直接拒絕，錯誤訊息要求 agent 回頭問使用者
  3. 授權不得由參數自帶（例如 `-IAmSure`），否則 agent 可以自己填——授權必須來自 session 外部
  4. peer session 的同意**不算**授權（2026-08-30 實際發生：把 peer 的技術放行誤當使用者授權）

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-backlog-delete-action-authorization.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-backlog-delete-action-authorization | `delegate/ts-cls-sasm-backlog-delete-action-authorization/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-backlog-delete-action-authorization executor=mac-mini reason=same failure: [C2][C5] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp-sasm-backlog-delete-action-authorization | `delegate/sp-sasm-backlog-delete-action-authorization/out/split.tsv` | BLOCKED（PRL BLOCKED task=sp-sasm-backlog-delete-action-authorization executor=mac-mini reason=same failure: [C4] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp2-sasm-backlog-delete-action-authorization | `delegate/sp2-sasm-backlog-delete-action-authorization/out/split.tsv` | 已回收 |
| todo-backlog-delete-action-authorization-split | `delegate/todo-backlog-delete-action-authorization-split/out/` | 已回收 |
| todo-backlog-delete-action-authorization-split-c1 | `delegate/todo-backlog-delete-action-authorization-split-c1/out/` | 撤下（2026-11-29 handoff，由 /project-run 自己做） |
| todo-backlog-delete-action-authorization-split-c3 | `delegate/todo-backlog-delete-action-authorization-split-c3/out/` | 撤下（2026-11-29 handoff，由 /project-run 自己做） |
| todo-backlog-delete-action-authorization-split-c4 | `delegate/todo-backlog-delete-action-authorization-split-c4/out/` | 撤下（2026-11-29 handoff，由 /project-run 自己做） |
| todo-backlog-delete-action-authorization-split-c5 | `delegate/todo-backlog-delete-action-authorization-split-c5/out/` | 撤下（2026-11-29 handoff，由 /project-run 自己做） |
| todo-backlog-delete-action-authorization-split-c6 | `delegate/todo-backlog-delete-action-authorization-split-c6/out/` | 撤下（2026-11-29 handoff，由 /project-run 自己做） |
| todo-backlog-delete-action-authorization-split-c7 | `delegate/todo-backlog-delete-action-authorization-split-c7/out/` | 撤下（2026-11-29 handoff，由 /project-run 自己做） |
| todo-backlog-delete-action-authorization-split-c9 | `delegate/todo-backlog-delete-action-authorization-split-c9/out/` | 撤下（2026-11-29 handoff，由 /project-run 自己做） |

2026-10-27 第 14 輪：ts-cls-sasm-backlog-delete-action-authorization BLOCKED，依 Stuck 把失敗原因寫進 task.md，改用 Split 格式以新 id 重上佇列。

## 執行指示

（2026-11-27，/auto-project-run review-7）

# 第 1 段：刪除動作的授權規則定案並落實

- 目標：刪除動作的授權規則定案並落實。
- 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。
- 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa。
- 做法：沿用 permission-lifecycle hook：刪除動作預設擋，使用者親手打字「允許」才放行一次；AskUserQuestion 的答案不算授權；補測試並更新相關 SKILL。
- 本輪授權：使用者 2026-11-27 AskUserQuestion 回答「全部授權本輪改並發布（建議）」。
- 已裁決：
  - 使用者 2026-11-27 AskUserQuestion 回答「用你親手打「允許」（建議）」。

## Contract

目標：permission-lifecycle 的 PreToolUse hook 新增 rule (c)：刪除動作預設擋，要使用者親手打字含「允許」的訊息才放行，且一則訊息只放行一次；SKILL 明文寫出這條規則並把刪除動作與其他 action 分開列。

做法選擇：沿用既有 hook 的 rule (b) 授權判定（取 transcript 最近一則 `origin.kind=='human'` 的字串訊息、長度大於 5 且含「允許」），加上「單次使用」：放行時把該訊息的 `uuid` 記進資料夾 `delete-auth-consumed.txt`，同一個 uuid 第二次不放行。依據：使用者 2026-11-27 裁示「用你親手打「允許」」與 2026-08-30 原話「使用者給的刪除授權都是一次性的」。授權只來自 session 外部（hook 讀 transcript 的人類訊息），命令參數（如 `-IAmSure`、`-Confirm:$false`）不產生任何授權。受規則 (c) 管的動作名稱寫在 hook 內的清單 `$DeleteActions`：`skills-delete`、`todo-delete`、`local-file-delete`（後兩者目前沒有實作，先登記，日後新增即受管）。

產出：`agent-space-rumi/skill/permission-lifecycle/hooks/hook-pretooluse-block.ps1` 的 rule (c)、`tests/self/test-delete-authorization.ps1`、該 skill 的 SKILL.md（新增 B-3 節）與 README、USER-PROMPT 追加使用者原話、`skill/synology-agent-script/SKILL.md` 刪除動作獨立小節、兩個 skill 的版本號升級。

驗收標準：

1. 命令含 `-Action skills-delete`（含引號、大小寫 `-action` 形式）而 transcript 最近的人類訊息不含「允許」時，hook 輸出 `permissionDecision":"deny"` 且理由要求回頭問使用者；`tests/self/test-delete-authorization.ps1` 對此至少 3 個案例 GREEN（exit 0）。
2. 最近的人類訊息含「允許」且長度大於 5、uuid 首次出現時，hook 放行（無 deny）並把該 uuid 寫入 `delete-auth-consumed.txt`；同一個 uuid 的第二次刪除命令被 deny；換一則新的人類訊息（含「允許」、新 uuid）可再放行一次；測試 GREEN。
3. 命令自帶 `-IAmSure`、`-Confirm:$false`、`-Authorized`、`-Force`、`-Yes`、`-Approve` 其中任一參數（逐一各 1 個案例，共 6 個），而 transcript 沒有人類授權訊息時，hook 皆 deny；`tests/self/test-delete-authorization.ps1` 這 6 個案例 GREEN。
4. AskUserQuestion 的答案（transcript 裡 `tool_result` 或 `toolUseResult` 含「允許」）與 peer session 的訊息（`origin.kind` 不是 `human`，含「允許」）不算授權：兩種 transcript 夾具各 1 個案例，hook 皆 deny，測試 GREEN。
5. transcript 讀不到、或最近人類訊息沒有 `uuid` 時，rule (c) 不放行（fail closed）；測試 2 個案例 GREEN。
6. 不含刪除動作的命令不受影響：`-Action git-sync-status`、`-Action skills-show-config`、單純 `echo "skills-delete"` 這類只在引號內提到字樣的命令，不被 rule (c) deny（引號內提到字樣為已揭露的取捨：只對 `-Action <名稱>` 的真正呼叫形式生效，故此三例都應放行）；測試至少 3 個案例 GREEN。
7. `skill/permission-lifecycle/tests/self/run-all.ps1` 全部 GREEN（exit 0，輸出末行 `ALL: PASS`），且 `tests/self/test-ascii.ps1` 涵蓋本次新增的 `.ps1` 檔；`record-command.ps1` 記 `run-all` 標籤的輸出與結束碼，並且改動前先跑一次記 `baseline-permission-lifecycle`。
8. `tests/self/test-delete-authorization.ps1` 的文件檢查案例 GREEN（exit 0）：permission-lifecycle 的 SKILL.md 有「B-3」節，節內含「delete-auth-consumed」、刪除動作清單、一次性、命令參數不算授權、peer 同意與 AskUserQuestion 答案不算授權等字樣，且前置 `version` 為 v1.25.0；另 `tests/self/test-docs.ps1` GREEN（`record-command.ps1` 標籤 `test-docs`）。
9. `tests/self/test-delete-authorization.ps1` 的文件檢查案例 GREEN（exit 0）：`skill/synology-agent-script/SKILL.md` 有獨立小節「Delete actions require one-time user authorization」，列出 `skills-delete`、`todo-delete`、`local-file-delete` 並指向 permission-lifecycle B-3；該 skill 的 `tests/self` 改動前後各跑一次（`record-command.ps1` 標籤 `baseline-sas-self-tests` 與 `after-sas-self-tests`），兩者 RED 項目清單相同。
10. 本次新增或修改的 `hooks/`、`tests/` `.ps1` 檔全為純 ASCII（逐檔 `grep -P '[\x80-\xff]'` 無輸出，輸出記標籤 `ascii-check`）；「允許」在 hook 內用碼點組成（沿用 `$AUTH_KW`），不嵌入字面。
11. `tests/self/test-delete-authorization.ps1` 的程式碼檢查案例 GREEN（exit 0）：hook 檔中以 `# rule (c)` 起訖註解為界的區塊，不含 `IAmSure`、`Authorized`、`Confirm`、`-Force` 任一字樣（命令參數不產生授權）。
12. 改動已經由 synology-agent-script wrapper 發布到 NAS（發布輸出記標籤 `publish-out`，其中須有 `verified:true`），本機部署副本（junction `~/.claude/skills/permission-lifecycle`）的 SKILL.md 版本為 v1.25.0；（`grep -n "^version:"` 輸出記標籤 `deploy-version`）用既有 hook 對一個假 transcript 實跑 `skills-delete` 命令，輸出（deny）記標籤 `live-hook-deny`。

範圍外：新增 `local-file-delete` 或 `todo-delete` 動作本身（目前不存在，只在清單預登記）；`git-delete-branches`、`retire-branch`、`remove-commit` 等可由 bundle 或 git 歷史還原的動作不納入 rule (c)，理由：它們是既有發布流程的一部分且已有 bundle 還原保證，本 item 的授權原話只涵蓋 `skills-delete` / `todo-delete` 與要新增的本機刪除動作；rule (b) 的「非單回合」限制不在本 item 修。

使用者原話對應表：

| # | 原句（逐字） | 對應 |
|---|---|---|
| 1 | 目標：刪除動作的授權規則定案並落實。 | 標準 8、9（目標與 SKILL 規則） |
| 2 | 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。 | 標準 8、9、11（核心文件，以其為準） |
| 3 | 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa。 | 標準 7、9-12（走 Contract→TDD→gate-qa→wrapper 發布；asset-set 腳本純 ASCII） |
| 4 | 做法：沿用 permission-lifecycle hook：刪除動作預設擋，使用者親手打字「允許」才放行一次；AskUserQuestion 的答案不算授權；補測試並更新相關 SKILL。 | 標準 1-6、8（hook rule (c)、測試、SKILL） |
| 5 | 本輪授權：使用者 2026-11-27 AskUserQuestion 回答「全部授權本輪改並發布（建議）」。 | 標準 12（本輪授權發布） |
| 6 | 已裁決： | 標準 1、2、4（親手打字，AskUserQuestion 答案不算） |
| 7 | 使用者 2026-11-27 AskUserQuestion 回答「用你親手打「允許」（建議）」。 | 標準 1、2、4 |

## Handoff record

- Round 1: no on question 2 (criterion 11 had no script result; criterion 3 had no enumerated parameter set). Fixed by enumerating 6 parameters and a grep/diff check.
- Round 2: no on question 2 (criteria 8, 9, 12 read counts or values with no stored label). Labels were added in the commit after round 2; the no count did not drop so the cycle ended.
- Tried: enumerate parameters and add a diff-based scope check
- Tried: add record-command labels to criteria 8, 9, 12
- Suggested next step: re-check every criterion for any count, value or version read from output without a label (criteria 1-7, 10, 11) and rewrite each as the exit code of a named test or a labelled record.

## State Tracker

- 本地佇列：已回收 2、待回收 7、BLOCKED 2、取消 0；下一步：等佇列回收 todo-backlog-delete-action-authorization-split-c1,todo-backlog-delete-action-authorization-split-c3,todo-backlog-delete-action-authorization-split-c4,todo-backlog-delete-action-authorization-split-c5,todo-backlog-delete-action-authorization-split-c6,todo-backlog-delete-action-authorization-split-c7,todo-backlog-delete-action-authorization-split-c9
- 回收前不要自行製作

- 分支表：

| 分支 | 內容 | 狀態 |
|---|---|---|
| b1 | hook rule (c) + test + permission-lifecycle SKILL/README v1.25.0 + sas SKILL 小節（sas 升 v1.9.0，釘版本的 sas self-test 同步更新；gate 第 2 輪 PASS） | COMPLETE |

- 目前步驟：gate-ready 紀錄補齊，下一步 /gate-qa，再收尾與發布
- 備註：標籤 after-sas-self-tests 因版本號升級而 RED（無效），以 after-sas-self-tests-2 為準；run-self-tests-pl 的 5 個 RED 與基準同類（讀 repo 外的假路徑），run-self-tests-pl-2 為改完本測試後的結果

## Session Log

- gate round 2 prep: fixes committed (3022887e) and uploaded; publish-out-4 re-records the upload with verified:true.
- gate round 1 fixes: (1) rule (b) of the hook no longer swallows delete actions that carry the force switch, so rule (c) one-time uuid applies to them (test line added); (2) synology-agent-script bumped to v1.9.0 (SKILL.md, script header and describe version) with the version-pinning self-tests updated (wrapper-failure-record-docs, upload-ahead-binary-safe); after-sas-self-tests-4 has the same 6 REDs as baseline-sas-self-tests; run-self-tests-pl-3 has the same 5 REDs as baseline; run-all-4 exit 0. qa-16: row 3 sentence on synology-git-backend is conditional and not triggered because no synology-git-backend path changed. Earlier State Tracker note that sas stays v1.8.0 is superseded.

- 2026-10-27 collect ts-cls-sasm-backlog-delete-action-authorization BLOCKED secs=181 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 collect sp-sasm-backlog-delete-action-authorization BLOCKED secs=139 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 /auto-project-run 第 15 輪：sp-sasm-backlog-delete-action-authorization BLOCKED（[C4] 連兩輪 piece 非逐字或超出 6–120 字），加失敗原因與 input/lines.txt 後以 sp2-sasm-backlog-delete-action-authorization 重上佇列
- 2026-10-28 collect sp2-sasm-backlog-delete-action-authorization 已回收 secs=248 model=opencode/big-pickle J=187
- 2026-10-28 /auto-project-run 步驟 4：review sp2-sasm-backlog-delete-action-authorization：1 列接受（Claude），不切
- 2026-11-29 collect todo-backlog-delete-action-authorization-split 已回收 secs=662 model=ollama/gemma4:12b J=1040
- PROJECT-RUN-MARK: start at=2026-11-29T02:30:11+08:00

Label: run-all-3
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-space-rumi/skill/permission-lifecycle/tests/self/run-all.ps1
```text
== test-add-rule.ps1
  PASS: add-rule succeeds on settings.json without permissions
  PASS: rule written to permissions.allow
  PASS: existing keys preserved
  PASS: second add is idempotent
RESULT: PASS
== test-ascii.ps1
  PASS: run-all.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-add-rule.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-ascii.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-audit-closure.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-autoallow.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-data-dir.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-delete-authorization.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-deploy.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-docs.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-force-standing-auth.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-gitignore.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-layout.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-merge-content.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-project-rules.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-rule-count.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-scratch-filter.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-segments.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-uncheckable.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: _common.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: hook-pretooluse-block.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: hook-session-start.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: hook-userpromptsubmit-analysis-check.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: analyze-execution-log.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: lib-analysis.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: lib-autoallow.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: permission-lifecycle-clean.ps1: pure ASCII (0 non-ASCII bytes)
RESULT: PASS
== test-audit-closure.ps1
  PASS: leading cd segment is stripped: uncovered segment of "cd /abs/x && foo --y" is "foo --y"
  PASS: cd + covered rest has no uncovered segment
  PASS: covered command has no uncovered segment
  PASS: exact-literal export rule covers only its segment
  PASS: python -c segment open without acceptance
  PASS: accepted pattern closes the open segment
  PASS: fully covered -> ok
  PASS: window start read from watermark ts
  PASS: window start falls back to watermark date
  PASS: window keeps only the 12 post-audit entries
  PASS: no window start -> all 20 entries
  PASS: analyze exits 0
  PASS: header prints the audit window
  PASS: pre-audit batch absent from default report
  PASS: decision list section present
  PASS: rest after the leading cd counted by stem (6x, 6 variants)
  PASS: leading cd segment never reaches the decision list
  PASS: varying python -c segments aggregate by stem (6x, 6 variants)
  PASS: decision line shows an example segment
  PASS: analyze -All includes the pre-audit batch
  PASS: accept-pattern -DryRun writes nothing
  PASS: accept-pattern writes accepted-prompts.json
  PASS: accepting the same rule twice is a no-op
  PASS: exactly one accepted pattern stored
  PASS: malformed -Rule rejected
  PASS: list-accepted shows rule and reason
  PASS: four sequential accepts give four flat patterns
  PASS: accepted-prompts.json is not nested
  PASS: duplicate detected after several accepts
  PASS: list-accepted prints one line per pattern
  PASS: accept-pattern never touches settings.json
  PASS: accepted segment absent from decision list
  PASS: six entries classed [accepted]
  PASS: Get-RulelessPatterns excludes accepted entries
  PASS: Get-RulelessPatterns honours -Since
  PASS: update-watermark writes count, date and ts
  PASS: after update-watermark the old window is closed
RESULT: PASS
== test-autoallow.ps1
  PASS: allow: echo $(date)
  PASS: allow: echo `date`
  PASS: allow: S=$(cygpath C:/x); ls $S
  PASS: allow: for n in 1 2 3; do echo $n; done
  PASS: allow: while true; do ls /tmp; done
  PASS: allow: ls "$(echo /tmp)" | wc -l
  PASS: allow: echo "x $(echo y)" && ls $HOME
  PASS: allow: git status $(echo -s)
  PASS: allow: echo $(ls $(echo /tmp))
  PASS: allow: echo $((1 + 2)) $(date)
  PASS: allow: ls /tmp 2>&1 $(date)
  PASS: allow: ls $x > /dev/null
  PASS: allow: FOO=1 ls $x
  PASS: no-allow: echo $(curl http://x)
  PASS: no-allow: echo $(whoami)
  PASS: no-allow: $cmd args
  PASS: no-allow: ${cmd} args
  PASS: no-allow: ls; $(echo rm) x
  PASS: no-allow: eval "ls $x"
  PASS: no-allow: source ./x.sh
  PASS: no-allow: . ./x.sh
  PASS: no-allow: exec ls $x
  PASS: no-allow: bash -c "ls $x"
  PASS: no-allow: sh -c 'ls'
  PASS: no-allow: powershell -NoProfile -Command "ls $x"
  PASS: no-allow: for n in 1 2; do rm $n; done
  PASS: no-allow: ls $(echo a) | xargs rm
  PASS: no-allow: echo <(whoami)
  PASS: no-allow: echo $(rm -rf /tmp/x)
  PASS: no-allow: echo "$(git reset --hard)"
  PASS: no-allow: ls $x > out.txt
  PASS: no-allow: echo $(date) >> log.txt
  PASS: no-allow: PATH=/evil ls $x
  PASS: no-allow: ls $(echo a
  PASS: no-allow: cat <<EOF
  PASS: no-allow:

  PASS: no-allow: $(date)
  PASS: no-allow:

  PASS: no-allow: EOF
  PASS: no-allow: curl http://x $(date)
  PASS: no-allow: echo -Force $(date)
  PASS: hook: covered $(...) command -> allow
  PASS: hook: uncovered $(...) command -> no decision (prompt)
  PASS: hook: hard-deny unchanged
  PASS: hook: checkable command -> hook stays silent
  PASS: hook: PowerShell tool is never auto-allowed
  PASS: autoallow-log has exactly one entry per allow
  PASS: autoallow-log entry records the command
  PASS: execution-log marks the allowed entry auto=allow
  PASS: analyze reports the auto-allow count
  PASS: hook: unreadable settings -> no allow
  PASS: hook: log not writable -> no allow
RESULT: PASS
== test-data-dir.ps1
  PASS: Get-PLDataDir honours PL_DATA_DIR
  PASS: Get-PLDataDir default under USERPROFILE
  PASS: pretooluse hook defines DATA_DIR inline
  PASS: pretooluse inline default equals Get-PLDataDir
  PASS: pretooluse inline override equals Get-PLDataDir
  PASS: 7 scripts under hooks/ and script/ (found 7)
  PASS: hook-pretooluse-block.ps1: no PSScriptRoot-derived data path
  PASS: hook-session-start.ps1: no PSScriptRoot-derived data path
  PASS: hook-userpromptsubmit-analysis-check.ps1: no PSScriptRoot-derived data path
  PASS: analyze-execution-log.ps1: no PSScriptRoot-derived data path
  PASS: lib-analysis.ps1: no PSScriptRoot-derived data path
  PASS: lib-autoallow.ps1: no PSScriptRoot-derived data path
  PASS: permission-lifecycle-clean.ps1: no PSScriptRoot-derived data path
  PASS: watermark.json written under PL_DATA_DIR
  PASS: skill dir has no new or changed files after CLI run
RESULT: PASS
== test-delete-authorization.ps1
  PASS: c1 plain skills-delete denied
  PASS: c1 quoted action denied
  PASS: c1 lower -action / upper name denied
  PASS: c1 todo-delete denied
  PASS: c1 local-file-delete denied
  PASS: c3 param -IAmSure does not authorize
  PASS: c3 param -Confirm:$false does not authorize
  PASS: c3 param -Authorized does not authorize
  PASS: c3 param -Yes does not authorize
  PASS: c3 param -Approve does not authorize
  PASS: c3 param -Force does not authorize
  PASS: c2 first use with human auth allowed
  PASS: c2 uuid recorded in delete-auth-consumed.txt
  PASS: c2 same uuid second use denied
  PASS: c2 new uuid allowed once more
  PASS: c4 AskUserQuestion answer denied
  PASS: c4 non-human origin denied
  PASS: c5 unreadable transcript denied
  PASS: c5 human message without uuid denied
  PASS: c6 git-sync-status not denied
  PASS: c6 skills-show-config not denied
  PASS: c6 quoted mention not denied
  PASS: c11 rule (c) begin/end markers present
  PASS: c11 rule (c) block has no param authorization words
  PASS: c8 SKILL.md has B-3
  PASS: c8 SKILL.md names delete-auth-consumed
  PASS: c8 SKILL.md lists delete actions
  PASS: c8 SKILL.md says one-time
  PASS: c8 SKILL.md says params/peer/AskUserQuestion do not count
  PASS: c8 SKILL.md version v1.25.0
  PASS: c9 sas SKILL.md has delete-authorization section
  PASS: c9 sas section lists actions and points to B-3
RESULT: PASS
== test-deploy.ps1
  PASS: SessionStart hook uses skills hooks path
  PASS: UserPromptSubmit hook uses skills hooks path
  PASS: no hook command points into the data dir
  PASS: PreToolUse hook registered via skills hooks path (space-install hooks-to-ensure)
  PASS: no code files in data dir (found 0)
RESULT: PASS
== test-docs.ps1
  PASS: SKILL.md version v1.25.0
  PASS: report template has processed-this-run count
  PASS: report template has remaining-unprocessed count
  PASS: report template drops before->after rule counts
  PASS: report template drops the changes-in-total footer
  PASS: command defines what each count includes
  PASS: remaining line carries the unprocessed log entry count by class
  PASS: counting rules define unprocessed log entries as one-off + UNCHECKABLE
  PASS: log entry count is no longer prohibited
  PASS: SKILL.md C-3 has the closed decision table
  PASS: SKILL.md documents accepted prompts and their verbs
  PASS: SKILL.md documents the audit window and -All
  PASS: SKILL.md routes missing-script cases to one standing to-do
  PASS: SKILL.md verb count is 13
  PASS: no dual-copy limitation
  PASS: no union-count statement
  PASS: no parent-derived DATA_DIR statement
  PASS: no asset-storage-path lookup for the code dir
  PASS: SKILL.md documents PL_DATA_DIR
  PASS: SKILL.md documents Get-PLRuleCount
  PASS: SKILL.md notes PreToolUse registration fact
  PASS: SKILL.md has no control characters (corrupted escapes)
  PASS: README.md has no control characters (corrupted escapes)
RESULT: PASS
== test-force-standing-auth.ps1
  PASS: standing auth passes allowed case 1
  PASS: standing auth passes allowed case 2
  PASS: standing auth passes allowed case 3
  PASS: -Force still denied without keyword, case 1
  PASS: -Force still denied without keyword, case 2
  PASS: -Force still denied without keyword, case 3
  PASS: -Force still denied without keyword, case 4
  PASS: -Force still denied without keyword, case 5
  PASS: -Force still denied without keyword, case 6
  PASS: -Force still denied without keyword, case 7
  PASS: -Force still denied without keyword, case 8
  PASS: -Force still denied without keyword, case 9
  PASS: -Force still denied without keyword, case 10
  PASS: standing-auth passes are logged to whitelist-log
  PASS: one whitelist-log entry per allowed case (3)
  PASS: SKILL.md documents the standing-auth exemption
RESULT: PASS
== test-gitignore.ps1
  PASS: .gitignore lists watermark.json
  PASS: .gitignore lists rule-log.jsonl
  PASS: .gitignore lists execution-log.jsonl
  PASS: .gitignore lists deny-log.jsonl
  PASS: .gitignore lists whitelist-log.jsonl
  PASS: .gitignore lists pending-audit.json
  PASS: .gitignore lists analysis-check-state.json
  PASS: .gitignore lists analysis-reminded-x.flag
  PASS: git check-ignore watermark.json
  PASS: git check-ignore rule-log.jsonl
  PASS: git check-ignore execution-log.jsonl
  PASS: git check-ignore deny-log.jsonl
  PASS: git check-ignore whitelist-log.jsonl
  PASS: git check-ignore pending-audit.json
  PASS: git check-ignore analysis-check-state.json
  PASS: git check-ignore analysis-reminded-x.flag
  PASS: no runtime data file is tracked
RESULT: PASS
== test-layout.ps1
  PASS: no .ps1 at skill root (found 0)
  PASS: no data file watermark.json at skill root
  PASS: no data file rule-log.jsonl at skill root
  PASS: no data file execution-log.jsonl at skill root
  PASS: no data file deny-log.jsonl at skill root
  PASS: no data file whitelist-log.jsonl at skill root
  PASS: no data file pending-audit.json at skill root
  PASS: no data file analysis-check-state.json at skill root
  PASS: dir hooks exists
  PASS: dir script exists
  PASS: dir tests\self exists
  PASS: code file hooks\hook-pretooluse-block.ps1 exists
  PASS: code file hooks\hook-session-start.ps1 exists
  PASS: code file hooks\hook-userpromptsubmit-analysis-check.ps1 exists
  PASS: code file script\lib-analysis.ps1 exists
  PASS: code file script\permission-lifecycle-clean.ps1 exists
  PASS: code file script\analyze-execution-log.ps1 exists
RESULT: PASS
== test-merge-content.ps1
  PASS: git clean -X whitelist present in pretooluse hook
  PASS: Get-RuleConsolidation -Rules parameter present
  PASS: clean-project-rules action present
RESULT: PASS
== test-project-rules.ps1
  PASS: effective rules include project-level rule
  PASS: corrupt or missing project file contributes nothing and does not throw
  PASS: without project file: mytool reported as ruleless
  PASS: with project file: mytool no longer ruleless
  PASS: uncovered pattern still reported
  PASS: Get-PLProjectSettingsFiles honors PL_PROJECT_SETTINGS and drops missing files
  PASS: invalid wildcard rule is skipped, later rule still matches
  PASS: invalid wildcard rule alone does not throw
  PASS: Get-AllowRules stays user-wide only
  PASS: clean script still uses user-wide Get-AllowRules
RESULT: PASS
== test-rule-count.ps1
  PASS: Get-PLRuleCount = user-wide N (40)
  PASS: update-watermark count = N
  PASS: SessionStart snapshot count = N
  PASS: no audit flag when project-level rules exist but delta is 0
  PASS: audit flag currentCount = N (project-level not added)
RESULT: PASS
== test-scratch-filter.ps1
  PASS: Get-ExecEntries drops 18 scratch entries (kept 12 of 30)
  PASS: path clusters contain no scratch path
  PASS: non-scratch commands cluster still present
  PASS: no parent key inflated by scratch entries
  PASS: ruleless patterns contain no scratch Bash cmd
  PASS: non-scratch Bash pattern still reported
RESULT: PASS
== test-segments.ps1
  PASS: cd rule alone does not cover "cd /x; foo"
  PASS: both segments covered -> covered
  PASS: && and || split
  PASS: pipe tail uncovered -> not covered
  PASS: separator inside quotes does not split
  PASS: 2>&1 is not a separator
  PASS: heredoc body is not split
  PASS: single segment unchanged
  PASS: no rules -> not covered
  PASS: unterminated quote does not throw or split
  PASS: Split-CommandSegments returns 4 segments
RESULT: PASS
== test-uncheckable.ps1
  PASS: Bash uncheckable: cd /c/x/qa7; for n in 1 2 3; do echo $n; done
  PASS: PowerShell uncheckable: cd /c/x/qa7; for n in 1 2 3; do echo $n; done
  PASS: Bash uncheckable: grep -c $'\r' file
  PASS: PowerShell uncheckable: grep -c $'\r' file
  PASS: Bash uncheckable: echo $(date)
  PASS: PowerShell uncheckable: echo $(date)
  PASS: Bash uncheckable: echo `date`
  PASS: PowerShell uncheckable: echo `date`
  PASS: Bash uncheckable: echo "value is $foo"
  PASS: PowerShell uncheckable: echo "value is $foo"
  PASS: Bash uncheckable: while true; do sleep 1; done
  PASS: PowerShell uncheckable: while true; do sleep 1; done
  PASS: Bash uncheckable: cd /abs/path && git status
  PASS: PowerShell uncheckable: cd /abs/path && git status
  PASS: Bash uncheckable: cd /c/x; git log --oneline
  PASS: PowerShell uncheckable: cd /c/x; git log --oneline
  PASS: Bash uncheckable: echo $?
  PASS: PowerShell uncheckable: echo $?
  PASS: cd + git reason is cd-git
  PASS: Bash checkable: git status
  PASS: Bash checkable: grep -P '\r' file
  PASS: Bash checkable: grep '$foo' file
  PASS: Bash checkable: git -C /abs/path log
  PASS: Bash checkable: cd /c/some/dir; ls
  PASS: Bash checkable: cd /abs/path && mytool --run
  PASS: Bash checkable: ls; git status
  PASS: Bash checkable: cd /abs/path
  PASS: Bash checkable: powershell -NoProfile -File C:\x\y.ps1 arg
  PASS: strip "cd X;"
  PASS: strip quoted "cd X &&"
  PASS: bare cd unchanged
  PASS: non-leading cd unchanged
  PASS: PowerShell checkable: Get-ChildItem
  PASS: Edit entries are never uncheckable
  PASS: empty cmd is not uncheckable
  PASS: missing cmd is not uncheckable
  PASS: uncheckable entry count is 7 (expected 7)
  PASS: cd-git entries absent from Get-RulelessPatterns
  PASS: ordinary pattern still in Get-RulelessPatterns
  PASS: no Bash(cd ...) wildcard suggestion
  PASS: analyze exits 0
  PASS: class summary shows 7 uncheckable
  PASS: class counts sum to total (34 of 34)
  PASS: category cd-git listed
  PASS: no cd-prefix category any more
  PASS: cd-prefixed entries reach the decision list as their rest segment
  PASS: no cd segment in the decision list
  PASS: class counts unchanged with -TopN 1
  PASS: analyze exits 0 on empty log
  PASS: analyze exits 0 on missing log
RESULT: PASS
ALL: PASS
```
exit=0

Label: ascii-check-2
Recorded command: bash -c grep -nP '[\x80-\xff]' skill/permission-lifecycle/hooks/hook-pretooluse-block.ps1 skill/permission-lifecycle/tests/self/test-delete-authorization.ps1 skill/permission-lifecycle/tests/self/test-docs.ps1; echo GREP-EXIT=$?
```text
GREP-EXIT=1
```
exit=0

Label: publish-out
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/skills/synology-agent-script/script/synology-agent-script.ps1 -Action git-sync-upload-ahead -RepoName agent-space-rumi -ClonePath C:\Users\User\.claude\agent-space-rumi -RemoteRoot /home/jenkins/agent-space-rumi -Branch master -TempWorktree
```text
Warning: Permanently added 'git.synology.inc' (ED25519) to the list of known hosts.
Warning: Permanently added 'git.synology.inc' (ED25519) to the list of known hosts.
Warning: Permanently added 'git.synology.inc' (ED25519) to the list of known hosts.
To git.synology.inc:rumilu/agent-space-rumi.git
   d9d8e7e6..e37d2bb8  HEAD -> master
Warning: Permanently added 'git.synology.inc' (ED25519) to the list of known hosts.
Warning: Permanently added 'git.synology.inc' (ED25519) to the list of known hosts.
Warning: Permanently added 'git.synology.inc' (ED25519) to the list of known hosts.
{"ok":false,"repo_name":"agent-space-rumi","branch":"master","reason":"dirty-worktree","published_sha":"e37d2bb8c4698ff94b2d643e80c6893c9ee9b999","message":"git-sync-upload-ahead: upload to NAS succeeded, but local working tree is dirty -- stopping before local alignment, no checkout -B performed. Dirty files: ?? project/synology-agent-script-maintain/delegate/todo-backlog-delete-action-authorization-split/out/, ?? project/synology-agent-script-maintain/delegate/todo-backlog-delete-action-authorization-split/prl-run.log, ?? project/synology-agent-script-maintain/delegate/todo-backlog-delete-action-authorization-split/review.tsv","dirty_files":["?? project/synology-agent-script-maintain/delegate/todo-backlog-delete-action-authorization-split/out/","?? project/synology-agent-script-maintain/delegate/todo-backlog-delete-action-authorization-split/prl-run.log","?? project/synology-agent-script-maintain/delegate/todo-backlog-delete-action-authorization-split/review.tsv"],"upstream_tip":"e37d2bb8c4698ff94b2d643e80c6893c9ee9b999"}
```
exit=0

Label: deploy-version
Recorded command: bash -c grep -n '^version:' C:/Users/User/.claude/skills/permission-lifecycle/SKILL.md
```text
4:version: v1.25.0
```
exit=0

Label: live-hook-deny
Recorded command: python C:/tmp/apr/dab/livedeny.py
```text
{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"[permission-lifecycle] BLOCKED -- Delete actions need one-time user authorization: ask the user to type a message containing \u0027??\u0027 (more than 5 characters) for this deletion. A message authorizes one deletion only; command parameters, peer messages and AskUserQuestion answers do not count."}}
```
exit=0

Label: publish-out-2
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/skills/synology-agent-script/script/synology-agent-script.ps1 -Action git-sync-upload-ahead -RepoName agent-space-rumi -ClonePath C:\Users\User\.claude\agent-space-rumi -RemoteRoot /home/jenkins/agent-space-rumi -Branch master -TempWorktree
```text
git-sync-upload-ahead: agent-space-rumi (master) has no locally-ahead commits -- nothing to upload
```
exit=0

Label: publish-out-3
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/skills/synology-agent-script/script/synology-agent-script.ps1 -Action git-sync-upload-ahead -RepoName agent-space-rumi -ClonePath C:\Users\User\.claude\agent-space-rumi -RemoteRoot /home/jenkins/agent-space-rumi -Branch master -TempWorktree
```text
Warning: Permanently added 'git.synology.inc' (ED25519) to the list of known hosts.
Warning: Permanently added 'git.synology.inc' (ED25519) to the list of known hosts.
Warning: Permanently added 'git.synology.inc' (ED25519) to the list of known hosts.
To git.synology.inc:rumilu/agent-space-rumi.git
   1f972fb9..b39bac8c  HEAD -> master
Warning: Permanently added 'git.synology.inc' (ED25519) to the list of known hosts.
Warning: Permanently added 'git.synology.inc' (ED25519) to the list of known hosts.
Warning: Permanently added 'git.synology.inc' (ED25519) to the list of known hosts.
{"ok":true,"repo_name":"agent-space-rumi","branch":"master","uploaded":["project/synology-agent-script-maintain/items/todo-backlog-delete-action-authorization.md"],"deleted":[],"head_sha":"b39bac8c8edd69e583c15e2c52ea94ae585ec839","published_sha":"b39bac8c8edd69e583c15e2c52ea94ae585ec839","upstream_tip":"b39bac8c8edd69e583c15e2c52ea94ae585ec839","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for agent-space-rumi (master); published b39bac8c8edd69e583c15e2c52ea94ae585ec839 verified on upstream; local aligned onto origin/master (b39bac8c8edd69e583c15e2c52ea94ae585ec839)"}
```
exit=0

Label: check-references-2
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-framework/skills/project-run/script/check-references.ps1 -RepoRoot C:/Users/User/.claude/agent-space-rumi -Paths project/synology-agent-script-maintain/items/todo-backlog-delete-action-authorization.md,skill/permission-lifecycle/README.md,skill/permission-lifecycle/SKILL.md,skill/permission-lifecycle/USER-PROMPT.md,skill/permission-lifecycle/hooks/hook-pretooluse-block.ps1,skill/permission-lifecycle/tests/self/test-delete-authorization.ps1,skill/permission-lifecycle/tests/self/test-docs.ps1,skill/synology-agent-script/SKILL.md
```text
README.md: Already a pro? Just edit this README.md and make it your own. Want to make it easy? [Use the template at the bottom](#editing-this-readme)!
commands/auto-project-run.md: 1. `STATE.md`／`README.md` 明示的核心參照文件（例如 `AGENT-ENVIRONMENT-ARCHITECTURE.md`）。
commands/auto-project-run.md: 3. 專案所維護的 asset 的 `README.md`／`SKILL.md`（以及其 command 檔）。
commands/auto-project-run.md: 對每個仍待辦的項目，檢查它要修改的範圍（會動到的檔案、資產、環境）是不是本專案的負責範圍。負責範圍以 review-0 的核心文件為準（例如 `STATE.md` 的「範疇」段、`README.md`、`TARGET.md`）。
commands/auto-project-run.md: - **不在範圍內，且能確定負責的專案**（依據本專案核心文件、或對方專案 `STATE.md` 的「範疇」段／`README.md`；分列、切 task、本地佇列的機制 item 屬 token-saving，見 review-3）：移到該專案。
commands/auto-project-run.md: 3. 專案所維護的 asset 的 `README.md`／`SKILL.md`（以及其 command 檔）。
commands/auto-project-run.md: - 由沒參與本輪改動、唯讀的 fresh subagent 回答，只給位置（simply-check 的 `SKILL.md`、targets、sources），不給說明；一個 subagent 可一次答多個 item，每個 item 一行答案。主 session 不自己回答，答案行原樣帶到 review-8。
commands/auto-project-run.md: 跑 `python3 skill/auto-project-run/script/list_runnable.py <專案根目錄> [--base <資料夾>]`，它依共用「item 內的交接段」的定義逐項判定（輸出格式見 `skill/auto-project-run/SKILL.md`）。處理過的 item 會因封存或新增 `- [ ]` 待裁決而不再列入。`RUNNABLE-COUNT 0` 就跳到 run-8。輸出最後一行 `NEXT:` 直接寫出下一步：有可跑的 item 時是排在最前面的 `RUNNABLE` 路徑，沒有時是 `run-8`；照這一行接著做就是下一步（2026-10-30 使用者裁示「先改機制／提案 1 照你說的方式修改」，原文見 `skill/auto-project-run/USER-PROMPT.md`）。
commands/auto-project-run.md: - `## 待裁決`：run 寫入（run-4、run-5）。每個問題一條，格式 `- [ ] <日期> <問題：發生了什麼、卡在哪、可能的處理方式> 已試：<用過的現成工具與結果> 出處：<卡住它的 SPEC 章節或使用者原話>`，不得與該 item「已裁決」的答案矛盾（2026-11-02 使用者裁示，原文見 `skill/auto-project-run/USER-PROMPT.md`）。寫入前，理由先照 `[[project-run]]` SKILL 第 6 節過 `[[simply-check]]`，答案行附在條目下一行；答 no 的照該節不寫（2026-11-11 使用者：「agent 需要裁決的理由也要經過 /simply-check」）。review 問完後改成 `- [x]`，並在下一行縮排寫 `裁決（<日期>）：<使用者回答原文>`。
commands/auto-project-run.md: - sources：review-0 的核心運作文件，以及記錄使用者裁示原話的 `USER-PROMPT.md`／item。
commands/auto-project-run.md: - `no`：把答案行以日期標記追加到 item 文末（不改原文），照 simply-check「Fixing a no」交由該 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。
commands/auto-project-run.md: 跑 `python3 skill/auto-project-run/script/list_runnable.py <專案根目錄> [--base <資料夾>]`，它依共用「item 內的交接段」的定義逐項判定（輸出格式見 `skill/auto-project-run/SKILL.md`）。處理過的 item 會因封存或新增 `- [ ]` 待裁決而不再列入。`RUNNABLE-COUNT 0` 就跳到 run-8。輸出最後一行 `NEXT:` 直接寫出下一步：有可跑的 item 時是排在最前面的 `RUNNABLE` 路徑，沒有時是 `run-8`；照這一行接著做就是下一步（2026-10-30 使用者裁示「先改機制／提案 1 照你說的方式修改」，原文見 `skill/auto-project-run/USER-PROMPT.md`）。
commands/auto-project-run.md: 選定的 item 有 `## 本地佇列` 段時，由 `/project-run` 的 `--handoff` 步驟（`[[project-run]]` SKILL 第 2 節步驟 0）回收已 `PASS` 的 task、撤下還沒跑的 task，本模式不自己做；`/project-run` 用回收的成果寫 Contract、跑 gate，不重做本地佇列已做完的工作（2026-11-02 使用者裁示「也套用」，原文見 `skill/auto-project-run/USER-PROMPT.md`）。
commands/auto-project-run.md: 3. 專案所維護的 asset 的 `README.md`／`SKILL.md`（以及其 command 檔）。
commands/auto-project-run.md: - 由沒參與本輪改動、唯讀的 fresh subagent 回答，只給位置（simply-check 的 `SKILL.md`、targets、sources），不給說明；一個 subagent 可一次答多個 item，每個 item 一行答案。主 session 不自己回答，答案行原樣帶到 review-8。
commands/auto-project-run.md: 跑 `python3 skill/auto-project-run/script/list_runnable.py <專案根目錄> [--base <資料夾>]`，它依共用「item 內的交接段」的定義逐項判定（輸出格式見 `skill/auto-project-run/SKILL.md`）。處理過的 item 會因封存或新增 `- [ ]` 待裁決而不再列入。`RUNNABLE-COUNT 0` 就跳到 run-8。輸出最後一行 `NEXT:` 直接寫出下一步：有可跑的 item 時是排在最前面的 `RUNNABLE` 路徑，沒有時是 `run-8`；照這一行接著做就是下一步（2026-10-30 使用者裁示「先改機制／提案 1 照你說的方式修改」，原文見 `skill/auto-project-run/USER-PROMPT.md`）。
commands/close-check-rumi.md: 1. 執行 `skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath <本專案目錄> -FixOrphan`。腳本以檔名為鍵，對每個 ORPHANED 檔案補一列索引（冪等，重複執行不會重複列），並輸出 `FIXED: <path>`；排除 `README.md` 與 `_` 開頭檔案。
commands/memory-consolidate.md: | SKILL | 描述「做某件事該怎麼做／要避開什麼」，且有對應的現有 SKILL（掃 `~/.claude/skills/*/SKILL.md` 與 agent-space-rumi、agent-framework 的 `skill/`） | 併入該 SKILL 的 SKILL.md；慣例見 `asset-set` SKILL（規則放 SKILL.md、累積的踩雷放 wiki） |
commands/memory-consolidate.md: | SKILL | 描述「做某件事該怎麼做／要避開什麼」，且有對應的現有 SKILL（掃 `~/.claude/skills/*/SKILL.md` 與 agent-space-rumi、agent-framework 的 `skill/`） | 併入該 SKILL 的 SKILL.md；慣例見 `asset-set` SKILL（規則放 SKILL.md、累積的踩雷放 wiki） |
project/space-install/README.md:   `agent-workspace-maintain` 專案負責，見該專案 `README.md`）
skill/auto-project-run/README.md: - 封存機制（`archive_item.py`，含 `--base`，以及 `check_archive_prefixes.py`）屬公用機制，放在 agent-framework 的 `project-run`（`skills/project-run/script/`，SKILL 第 9 節），本資產不放（2026-11-02 使用者：機制類的應該要在 agent-framework，auto-project-run 只是個人習慣；原話見 `USER-PROMPT.md`）。
skill/auto-project-run/README.md: - `hooks/hook-stop-auto-run-guard.ps1` 是 Stop hook，只讀 transcript：最後一個人輸入是 `/auto-project-run` 且參數含 `--run`、之後最後一次執行 `list_runnable.py` 的 Bash 指令印出的 `RUNNABLE-COUNT <N>` 還沒有或不是 0，就擋下結束回合；別的指令印出的數字不算，印過 0 之後 `list_runnable.py` 又印出非 0 會重新擋（2026-11-10 使用者：他上次跑也沒有跑到0就停下來了；原話見 `USER-PROMPT.md`）並在 reason 給 NEXT（run-4、run-6、run-7）；其他情況都不擋。它和 agent-framework 的 project-run hook 互不引用（2026-11-09 使用者：可以用 hook 但是兩個不要混在一起；原話見 `USER-PROMPT.md`）。自測 `tests/self/self-test-run-mode-stop-guard.ps1` 通過。
skill/auto-project-run/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/auto-project-run/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/auto-project-run/SKILL.md: 6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
skill/close-check-rumi-scan/README.md: - 每個 item 剛好一列，格式為 `RESULT<TAB>檔名<TAB>說明`，依檔名排序；`README.md`、底線開頭的檔、非 `.md` 檔不算 item。
skill/close-check-rumi-scan/SKILL.md: 1. Read `README.md` to confirm what "done" looks like.
skill/close-check-rumi-scan/SKILL.md: - Reads every `*.md` in `<items-dir>` except `README.md` and names starting with `_`.
skill/close-check-rumi-scan/SKILL.md: - An item is enforced when its name is `close-check-rumi-item-<YYYYMMDD-HHMMSS>-<4hex>-<slug>.md` with a timestamp at or after the cutoff (default `20261021-000000`, `--from` overrides it). Every other `*.md` (legacy numbering, older timestamps, `README.md`, names starting with `_`) is skipped and only counted. `--only` limits the candidates to the named files.
skill/close-check-rumi-scan/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/close-check-rumi-scan/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/close-check-rumi-scan/SKILL.md: 6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
skill/git-fix/SKILL.md: Read `README.md` first to confirm the goal: four repos, three layers, fully synced. Deploy-layer method details belong to agent-framework's `framework-lifecycle` skill (`## Install flow`); this file records the order and the judgment calls.
skill/git-fix/SKILL.md: 1. Read `README.md`.
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
skill/permission-lifecycle/README.md: - 完整 hook 邏輯、I/O 契約、CLI 參數判準、目錄結構、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
skill/permission-lifecycle/README.md: - Destructive whitelist 是硬編碼陣列（v1.7.0），要新增條目請改 `hook-pretooluse-block.ps1` 頂端 `$Whitelist` 並走 asset-governance workflow bump minor；不做動態 UI、不做互動式編輯器。
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
skill/permission-lifecycle/README.md: - 完整 hook 邏輯、I/O 契約、CLI 參數判準、目錄結構、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for this session.
skill/permission-lifecycle/SKILL.md: 1. Read `README.md` -- confirm the goal bullets are satisfied.
skill/permission-lifecycle/SKILL.md: 5. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
skill/permission-lifecycle/SKILL.md: `hook-pretooluse-block.ps1` hard-denies these before permission evaluation as a backstop, but Claude itself should proactively avoid them rather than relying on the hook to catch the problem.
skill/permission-lifecycle/SKILL.md: Rule (c) of `hook-pretooluse-block.ps1` hard-denies `-Action skills-delete`, `-Action todo-delete` and `-Action local-file-delete` (the list lives in the hook; the last two are registered ahead of their implementation) unless the latest human-typed chat message contains the authorization keyword (more than 5 characters) and carries a `uuid` not yet spent.
skill/permission-lifecycle/SKILL.md: **Decision order** (hardcoded into the `$Whitelist` array at the top of `hook-pretooluse-block.ps1`):
skill/permission-lifecycle/SKILL.md: > **v1.17.0**: the `git-clean-gitignored-only` whitelist entry is present in `hooks/hook-pretooluse-block.ps1` (it had been dropped in v1.14.0 together with the `git clean -f` hard-deny rule, but the copy that was merged in v1.17.0 still carried it). With `git clean -f` no longer hard-denied it is effectively inert; it is kept only so the merge loses no content.
skill/permission-lifecycle/SKILL.md: 1. Append a new hashtable (Pattern + Reason) to the `$Whitelist` array at the top of `hook-pretooluse-block.ps1`
skill/permission-lifecycle/SKILL.md: `hook-pretooluse-block.ps1` logs every Bash/PowerShell request into `execution-log.jsonl`.
skill/permission-lifecycle/SKILL.md:    Criteria: if a given `whitelistReason` fires far more often than the user actually performs that kind of operation (e.g. `scratchpad-cleanup` fires hundreds of times a week but actual scratchpad cleanup is rare) -> the Pattern may be over-permissive and needs tightening back in `hook-pretooluse-block.ps1`'s `$Whitelist`; or if the `subject` field shows commands that don't match the seed entry's intent -> tighten that Pattern directly. After tightening, go through the asset-governance workflow to bump the minor version.
skill/permission-lifecycle/SKILL.md: ### Hook 2 -- `hook-pretooluse-block.ps1`
skill/permission-lifecycle/SKILL.md: | **File location** | `<permission-lifecycle-hook-script>\hooks\hook-pretooluse-block.ps1` |
skill/permission-lifecycle/SKILL.md:    - `hooks\hook-pretooluse-block.ps1`
skill/permission-lifecycle/SKILL.md:            { "type": "command", "command": "powershell -NoProfile -ExecutionPolicy Bypass -File \"<permission-lifecycle-hook-script>\\hooks\\hook-pretooluse-block.ps1\"" }
skill/permission-lifecycle/SKILL.md:   powershell -NoProfile -ExecutionPolicy Bypass -File "<permission-lifecycle-hook-script>\hooks\hook-pretooluse-block.ps1"
skill/permission-lifecycle/SKILL.md:   powershell -NoProfile -ExecutionPolicy Bypass -File "<permission-lifecycle-hook-script>\hooks\hook-pretooluse-block.ps1"
skill/permission-lifecycle/SKILL.md: - **PreToolUse registration is a deployment fact, not guaranteed by this skill**: if `hook-pretooluse-block.ps1` is not registered in `settings.json`, neither the hard-deny backstop nor `execution-log.jsonl` / `deny-log.jsonl` / `whitelist-log.jsonl` writes happen. Check the `hooks` block after install.
skill/permission-lifecycle/SKILL.md: - **The destructive whitelist is a hardcoded array, with no dynamic extension mechanism** (v1.7.0): adding a whitelist entry requires editing the `$Whitelist` array at the top of `hook-pretooluse-block.ps1` and going through the asset-governance workflow to bump the minor version; this SKILL explicitly **does not** provide a dynamic UI, an interactive editor, or ML-based automatic whitelist learning.
skill/permission-lifecycle/SKILL.md: - Regression: `tests/self/test-delete-authorization.ps1`.
skill/permission-lifecycle/archive/v1.1.0/README.md: 2. 依 SKILL.md 的「C. 稽核流程」步驟執行
skill/permission-lifecycle/archive/v1.1.0/README.md:   ├── hook-pretooluse-block.ps1         ← PreToolUse 攔截 hook
skill/permission-lifecycle/archive/v1.1.0/README.md: 2. 依 SKILL.md 的「C. 稽核流程」步驟執行
skill/permission-lifecycle/archive/v1.1.0/SKILL.md:    - `PreToolUse` → `hook-pretooluse-block.ps1`
skill/permission-lifecycle/archive/v1.1.0/SKILL.md:    - `hook-pretooluse-block.ps1`
skill/permission-lifecycle/archive/v1.1.0/SKILL.md: - `PreToolUse` → `hook-pretooluse-block.ps1`
skill/permission-lifecycle/archive/v1.1.0/SKILL.md: - `hook-pretooluse-block.ps1`：攔截危險操作 + 記錄執行 log
skill/permission-lifecycle/archive/v1.2.0/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.2.0/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.2.0/README.md:   ├── hook-pretooluse-block.ps1                ← PreToolUse hook（hard-deny + 記 log）
skill/permission-lifecycle/archive/v1.2.0/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.2.0/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.2.0/SKILL.md: `hook-pretooluse-block.ps1` 會在權限評估前硬 deny 作為保底，但 Claude 自己應主動迴避，不要依賴 hook 來發現問題。
skill/permission-lifecycle/archive/v1.2.0/SKILL.md: `hook-pretooluse-block.ps1` 把每次 Bash/PowerShell 請求記到 `execution-log.jsonl`。
skill/permission-lifecycle/archive/v1.2.0/SKILL.md: ### Hook 2 — `hook-pretooluse-block.ps1`
skill/permission-lifecycle/archive/v1.2.0/SKILL.md: | **檔案位置** | `C:\ClaudeCode\work-script\permission-lifecycle\hook-pretooluse-block.ps1` |
skill/permission-lifecycle/archive/v1.2.0/SKILL.md:    - `hook-pretooluse-block.ps1`
skill/permission-lifecycle/archive/v1.2.0/SKILL.md:          { "type": "command", "command": "powershell -NoProfile -ExecutionPolicy Bypass -File \"C:\\ClaudeCode\\work-script\\permission-lifecycle\\hook-pretooluse-block.ps1\"" }
skill/permission-lifecycle/archive/v1.2.0/SKILL.md:   powershell -NoProfile -ExecutionPolicy Bypass -File "C:\ClaudeCode\work-script\permission-lifecycle\hook-pretooluse-block.ps1"
skill/permission-lifecycle/archive/v1.2.1/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.2.1/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.2.1/README.md:   ├── hook-pretooluse-block.ps1                ← PreToolUse hook（hard-deny + 記 log）
skill/permission-lifecycle/archive/v1.2.1/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.2.1/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.2.1/SKILL.md: `hook-pretooluse-block.ps1` 會在權限評估前硬 deny 作為保底，但 Claude 自己應主動迴避，不要依賴 hook 來發現問題。
skill/permission-lifecycle/archive/v1.2.1/SKILL.md: `hook-pretooluse-block.ps1` 把每次 Bash/PowerShell 請求記到 `execution-log.jsonl`。
skill/permission-lifecycle/archive/v1.2.1/SKILL.md: ### Hook 2 — `hook-pretooluse-block.ps1`
skill/permission-lifecycle/archive/v1.2.1/SKILL.md: | **檔案位置** | `C:\ClaudeCode\work-script\permission-lifecycle\hook-pretooluse-block.ps1` |
skill/permission-lifecycle/archive/v1.2.1/SKILL.md:    - `hook-pretooluse-block.ps1`
skill/permission-lifecycle/archive/v1.2.1/SKILL.md:          { "type": "command", "command": "powershell -NoProfile -ExecutionPolicy Bypass -File \"C:\\ClaudeCode\\work-script\\permission-lifecycle\\hook-pretooluse-block.ps1\"" }
skill/permission-lifecycle/archive/v1.2.1/SKILL.md:   powershell -NoProfile -ExecutionPolicy Bypass -File "C:\ClaudeCode\work-script\permission-lifecycle\hook-pretooluse-block.ps1"
skill/permission-lifecycle/archive/v1.3.0/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.3.0/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.3.0/README.md:   ├── hook-pretooluse-block.ps1                ← PreToolUse hook（hard-deny + 記 log）
skill/permission-lifecycle/archive/v1.3.0/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.3.0/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.3.0/SKILL.md: `hook-pretooluse-block.ps1` 會在權限評估前硬 deny 作為保底，但 Claude 自己應主動迴避，不要依賴 hook 來發現問題。
skill/permission-lifecycle/archive/v1.3.0/SKILL.md: `hook-pretooluse-block.ps1` 把每次 Bash/PowerShell 請求記到 `execution-log.jsonl`。
skill/permission-lifecycle/archive/v1.3.0/SKILL.md: ### Hook 2 — `hook-pretooluse-block.ps1`
skill/permission-lifecycle/archive/v1.3.0/SKILL.md: | **檔案位置** | `C:\ClaudeCode\work-script\permission-lifecycle\hook-pretooluse-block.ps1` |
skill/permission-lifecycle/archive/v1.3.0/SKILL.md:    - `hook-pretooluse-block.ps1`
skill/permission-lifecycle/archive/v1.3.0/SKILL.md:          { "type": "command", "command": "powershell -NoProfile -ExecutionPolicy Bypass -File \"C:\\ClaudeCode\\work-script\\permission-lifecycle\\hook-pretooluse-block.ps1\"" }
skill/permission-lifecycle/archive/v1.3.0/SKILL.md:   powershell -NoProfile -ExecutionPolicy Bypass -File "C:\ClaudeCode\work-script\permission-lifecycle\hook-pretooluse-block.ps1"
skill/permission-lifecycle/archive/v1.6.2/README.md: > v1.6.0 起原「Script Gateway」子系統（把重複操作包成 script）遷出至 [[asset-governance]] create-flow——那才是資產化的自然發生地。SKILL.md §A 保留為 pointer。
skill/permission-lifecycle/archive/v1.6.2/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.6.2/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.6.2/README.md:   ├── hook-pretooluse-block.ps1                ← PreToolUse hook（hard-deny + 記 log）
skill/permission-lifecycle/archive/v1.6.2/README.md: > v1.6.0 起原「Script Gateway」子系統（把重複操作包成 script）遷出至 [[asset-governance]] create-flow——那才是資產化的自然發生地。SKILL.md §A 保留為 pointer。
skill/permission-lifecycle/archive/v1.6.2/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.6.2/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.6.2/SKILL.md: `hook-pretooluse-block.ps1` 會在權限評估前硬 deny 作為保底，但 Claude 自己應主動迴避，不要依賴 hook 來發現問題。
skill/permission-lifecycle/archive/v1.6.2/SKILL.md: `hook-pretooluse-block.ps1` 把每次 Bash/PowerShell 請求記到 `execution-log.jsonl`。
skill/permission-lifecycle/archive/v1.6.2/SKILL.md: ### Hook 2 — `hook-pretooluse-block.ps1`
skill/permission-lifecycle/archive/v1.6.2/SKILL.md: | **檔案位置** | `<permission-lifecycle-hook-script>\hook-pretooluse-block.ps1` |
skill/permission-lifecycle/archive/v1.6.2/SKILL.md:    - `hook-pretooluse-block.ps1`
skill/permission-lifecycle/archive/v1.6.2/SKILL.md:            { "type": "command", "command": "powershell -NoProfile -ExecutionPolicy Bypass -File \"<permission-lifecycle-hook-script>\\hook-pretooluse-block.ps1\"" }
skill/permission-lifecycle/archive/v1.6.2/SKILL.md:   powershell -NoProfile -ExecutionPolicy Bypass -File "<permission-lifecycle-hook-script>\hook-pretooluse-block.ps1"
skill/permission-lifecycle/archive/v1.7.0/README.md: > v1.6.0 起原「Script Gateway」子系統（把重複操作包成 script）遷出至 [[asset-governance]] create-flow——那才是資產化的自然發生地。SKILL.md §A 保留為 pointer。
skill/permission-lifecycle/archive/v1.7.0/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.7.0/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.7.0/README.md:   ├── hook-pretooluse-block.ps1                ← PreToolUse hook（hard-deny + whitelist 放行 + 記 log）
skill/permission-lifecycle/archive/v1.7.0/README.md: - **Destructive whitelist 是硬編碼陣列**（v1.7.0），要新增條目請改 `hook-pretooluse-block.ps1` 頂端 `$Whitelist` 並走 asset-governance workflow bump minor；不做動態 UI、不做互動式編輯器。
skill/permission-lifecycle/archive/v1.7.0/README.md: > v1.6.0 起原「Script Gateway」子系統（把重複操作包成 script）遷出至 [[asset-governance]] create-flow——那才是資產化的自然發生地。SKILL.md §A 保留為 pointer。
skill/permission-lifecycle/archive/v1.7.0/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.7.0/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.7.0/SKILL.md: `hook-pretooluse-block.ps1` 會在權限評估前硬 deny 作為保底，但 Claude 自己應主動迴避，不要依賴 hook 來發現問題。
skill/permission-lifecycle/archive/v1.7.0/SKILL.md: **判斷順序**（hook 硬編碼於 `hook-pretooluse-block.ps1` 頂端 `$Whitelist` 陣列）：
skill/permission-lifecycle/archive/v1.7.0/SKILL.md: 1. 在 `hook-pretooluse-block.ps1` 頂端 `$Whitelist` 陣列 append 新 hashtable（Pattern + Reason）
skill/permission-lifecycle/archive/v1.7.0/SKILL.md: `hook-pretooluse-block.ps1` 把每次 Bash/PowerShell 請求記到 `execution-log.jsonl`。
skill/permission-lifecycle/archive/v1.7.0/SKILL.md:    判準：若某條 `whitelistReason` 出現頻率遠高於使用者實際做該類操作的頻率（例：`scratchpad-cleanup` 一週上百次但實際 scratchpad 清理不常）→ Pattern 可能誤放行、需回 `hook-pretooluse-block.ps1` `$Whitelist` 收緊；或 `subject` 欄位看到不符合種子條目意圖的命令 → 直接收緊該條 Pattern。收緊完走本 workflow bump minor。
skill/permission-lifecycle/archive/v1.7.0/SKILL.md: ### Hook 2 — `hook-pretooluse-block.ps1`
skill/permission-lifecycle/archive/v1.7.0/SKILL.md: | **檔案位置** | `<permission-lifecycle-hook-script>\hook-pretooluse-block.ps1` |
skill/permission-lifecycle/archive/v1.7.0/SKILL.md:    - `hook-pretooluse-block.ps1`
skill/permission-lifecycle/archive/v1.7.0/SKILL.md:            { "type": "command", "command": "powershell -NoProfile -ExecutionPolicy Bypass -File \"<permission-lifecycle-hook-script>\\hook-pretooluse-block.ps1\"" }
skill/permission-lifecycle/archive/v1.7.0/SKILL.md:   powershell -NoProfile -ExecutionPolicy Bypass -File "<permission-lifecycle-hook-script>\hook-pretooluse-block.ps1"
skill/permission-lifecycle/archive/v1.7.0/SKILL.md:   powershell -NoProfile -ExecutionPolicy Bypass -File "<permission-lifecycle-hook-script>\hook-pretooluse-block.ps1"
skill/permission-lifecycle/archive/v1.7.0/SKILL.md: - **Destructive whitelist 是硬編碼陣列，不做動態擴充**（v1.7.0）：新增 whitelist 條目要改 `hook-pretooluse-block.ps1` 頂端 `$Whitelist` 陣列並走 asset-governance workflow bump minor；本 SKILL 明確**不做**動態 UI、不做互動式編輯器、不做 ML 自動學習 whitelist。
skill/synology-agent-script/README.md: - skills-delete performs the asset-set-mandated archive flow (remote tar.gz to 08-archive/skill/, original path removed, committed, pushed) through synology-git-backend.ps1's `write` (archive upload, independent call) + `remove-commit` (original path removal and commit+push, atomic within a single remote-lock hold) actions -- see SKILL.md "skills-delete implementation note" for why write stays a separate call and what the prior three-step (write/remove/publish) design's failure gap was
skill/synology-agent-script/README.md: - skills-delete performs the asset-set-mandated archive flow (remote tar.gz to 08-archive/skill/, original path removed, committed, pushed) through synology-git-backend.ps1's `write` (archive upload, independent call) + `remove-commit` (original path removal and commit+push, atomic within a single remote-lock hold) actions -- see SKILL.md "skills-delete implementation note" for why write stays a separate call and what the prior three-step (write/remove/publish) design's failure gap was
skill/synology-agent-script/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for the current session.
skill/synology-agent-script/SKILL.md: 2. If the current task conflicts with `README.md` bullets, stop and clarify with the user before proceeding.
skill/synology-agent-script/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/synology-agent-script/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/synology-agent-script/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-agent-script.ps1` and its actions below; this SKILL.md is the entry map, not the runtime.
skill/synology-agent-script/SKILL.md: 6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/README.md: - `synology-git-backend.ps1` 提供 41 個契約動作（status / read / write / list / remove / move / publish / describe / rev-parse / diff-paths / find / grep / log / archive-plan / revert-and-sync / push-files / verify-published / delete-branch / write-commit / remove-commit / nas-rev-sync / nas-commit-native / sync-upload-ahead / rebase-continue / merge-ff / fetch-upstream-ref / realign-main-tree / reclaim-uploads / branch-heads / push-branch / snapshot-backup / archive-branch / bundle-branch / retire-branch / queue-hold / queue-release / sync-local-clone / record-note / stash-list / stash-show / stash-drop），寫入類動作全部帶 baseline-guard（`remove`/`remove-commit`/`nas-commit-native` 除外——刪除操作、以及直接 commit 既有 dirty 內容的操作，沒有單一「新內容」blob 可比對雜湊，語意由 SKILL.md 定義）
skill/synology-git-backend/README.md: - Header 版本、`describe` 輸出的 `version`、SKILL.md frontmatter `version` 三處必須一致；三者目前已一併收斂到 v2.36.0（v2.36.0：`record-note` 新增 `-Result FAIL:<CODE>`，失敗寫成 `FAIL:<CODE>` 列、不給時仍是 NOTE，其他值一律 ARGUMENT_INVALID 不寫列，表不可用時進 backlog 結果不變；）v2.35.0（v2.35.0：新增唯讀 `stash-list`／`stash-show` 與受保護的 `stash-drop`；`stash-show` 逐檔比對 stash（含 `stash^3` 未追蹤檔）與 NAS 工作樹、上游 tip，新內容相同或刪除型已不存在就算已存在，輸出每檔 `present` 與整份 `all_present`；`stash-drop -Ref <完整 sha>` 重新比對，只有 `all_present` 為 true 才丟，其餘 BLOCKED 不動 stash；）v2.34.0（v2.34.0：新增 `sync-local-clone`（realign → 驗證發布 sha 在 origin/master → 建 backup branch → 才 reset 本機 clone，任一步失敗不動 clone 並寫「git 排隊」表）與 `record-note`（`-Summary`／`-Detail` 寫一列 NOTE，密碼類字串先遮掉），測試 `tests/sync-local-clone-record-note.tests.ps1`；v2.33.0：git 排隊分頁加 I..M 欄，見下方 v2.33.0 條；v2.32.0：新增 git 排隊試算表（`git-queue-sheet.ps1`，見下一條）與 `queue-hold`／`queue-release` 兩個動作，測試 `tests/git-queue-sheet.tests.ps1`、`tests/self/git-queue-sheet-v2320.ps1`；v2.31.0：新增 `bundle-branch`（把 NAS 分支存成可還原驗證過的 git bundle 到 `/home/jenkins/git-bundles/<repo>/`）與 `retire-branch`（不 force、tip 必須吻合，在上游與 NAS 一起刪分支）；測試 `tests/bundle-retire.tests.ps1`；v2.30.0：新增 `snapshot-backup`（把 NAS 工作樹未 commit 的內容以暫存 index 備份成 `backup/pre-sync-<ts>` 分支並推上游驗證，`-Align` 另存 tar 後把工作樹清乾淨）與 `archive-branch`（不會 merge 的分支在 NAS 與上游改名為 `archive/<b>`，驗證後才刪舊名，內容不丟）；git-fix 不再需要原生 ssh；測試 `tests/snapshot-archive.tests.ps1`；v2.29.0：新增唯讀 `branch-heads`（列出 NAS 工作樹與上游的 `refs/heads`）與 `push-branch`（不 force，把指定分支在 NAS 與上游補成同一個 SHA，分歧、缺漏、被 secret scanner 擋都失敗且不動兩邊）；測試 `tests/branch-sync.tests.ps1`；v2.28.0：新增 `reclaim-uploads`——`push-files` 留在 NAS 主樹的自己的殘留，僅在工作副本與呼叫端本機檔逐位元相同時才還原／移除，任何一條無法證明是自己的就整批 BLOCKED 不動；測試 `tests/self/reclaim-uploads-behavior.ps1`、`tests/reclaim-uploads.tests.ps1`；v2.27.0：新增 `realign-main-tree`——分歧的 NAS 主工作樹，逐 commit 逐檔證明本地獨有 commit 的內容上游已有同一份 blob 才對齊到上游 tip，否則停下並列出差異，測試 `tests/self/realign-main-tree-behavior.ps1`、`tests/realign-main-tree.tests.ps1`；v2.26.0：帶 `-BaseCommit` 時上傳守門只看上游、不再看 `.basehash` sidecar，缺 sidecar、sidecar 過時或殘留舊 sidecar 都不再被拒，新測試 `tests/sidecar-free-upload.tests.ps1`；前一版 v2.25.0 讓 `fetch-upstream-ref` 與 `merge-ff` 取得真正的上游 tip：NAS 主工作樹落後時報 `MAIN TREE LAGS UPSTREAM`，`merge-ff` 以 HEAD 實測核對；前一版 v2.24.1 為 SPEC gate 最終修正：所有重試路徑先查狀態再動作（revert-and-sync、rebase-continue、merge-ff、delete-branch 無事可做回 ALREADY_SYNCED，detached push 與 temp-worktree 建立重試先探測），push 後探測未確認上游 tip 的發布回 PARTIAL / PUBLISHED_UNVERIFIED 而非 COMPLETED，SKILL.md 的 `-Force` 與 COMPLETED 敘述更正，新增 permission hook 呼叫形式測試；v2.24.0 為文件與死碼清理：移除只作用於舊 claude-skills repo 的 taxonomy rule engine 與 auto-skill-sync 死碼、companion 腳本退役移入 `archive/`、SKILL.md 新增 action 選擇表，各 action 行為不變；publish 的 pull 步驟自 AC5 起不再使用 `--autostash`（下列 v2.17.0／v2.18.1 為當時的歷史描述）；v2.23.0 在 `sync-upload-ahead` 發布成功後，對 FileMap 的 `local` 若是本機 clone 內該已發布路徑的工作副本且 blob 與發布 commit 相同就還原（印 `RESTORED:`），blob 不同只印 `LEFT:` 不動，發布流程不再在 clone 留下已發布檔的未提交副本，測試 `tests/self/publish-restore-local-copy.ps1`；v2.22.1 修正 `fetch-upstream-ref` 在沒有 config.json、不帶身分參數時仍先讀身分設定而失敗：local-only 判斷移到讀 config 之前，其他 action 行為不變，測試 `tests/self/fetch-upstream-ref-no-identity-config.ps1`；v2.22.0 新增 Upload guard（見下一條）；v2.21.0 新增 Upstream baseline rule（見下一條）；v2.20.0 新增 `read -Ref`：`-Action read -Ref <ref>` 讀取該 ref 已 commit 的內容並登記同一基準的 baseline，詳見下一條；v2.19.0 新增 `merge-ff`：NAS 主工作樹乾淨時，用 `git merge --ff-only` 把 NAS 側分支（裸名稱）或剛 fetch 的上游（`origin/<目前分支>`）快轉進目前分支，不 push；髒樹、detached HEAD、分支不存在、非 HEAD 後代一律拒絕；`delete-branch` 遇到上游沒有的 NAS 專屬分支時略過第二跳、仍刪本地；測試 `tests/merge-ff.tests.ps1`（live NAS 拋棄式 repo）；v2.18.1 為 `rebase-continue` 推送補強：卡住期間上游前進導致 push 被拒時，照 publish 的 pull 步驟（`pull --rebase --autostash`）整合一次再推，整合又衝突就停在 rebase 中並列出未合併檔，改好後再跑一次；已無 rebase 但有未推 commit 時直接走推送段、不需 `-Paths`；測試 `tests/rebase-continue.tests.ps1` R5／R6；v2.18.0 新增 `rebase-continue`：NAS 主工作樹停在 rebase 衝突時，先用 `write` 把衝突檔改好，再用本動作收尾；`-Paths` 必須剛好等於未合併檔清單、檔內不得殘留衝突標記，才會 `git add`＋`rebase --continue`＋依分支名 push，取代「請使用者允許原生 ssh」；測試 `tests/rebase-continue.tests.ps1`（live NAS 拋棄式 repo）；v2.17.1 為純文件：SKILL.md 新增 Bash 工具呼叫慣例——一律以 `powershell -NoProfile -File "<入口>" -Action ...` 直接呼叫入口，不用變數前綴＋`-Command "& $backend"`、不加 `export MSYS_NO_PATHCONV` 前綴，才會命中既有 `-File` allow rule，不新增任何 allow rule；測試 `tests/self/synology-git-backend-call-convention-v2171.ps1`；v2.17.0 為 publish 的 pull 步驟改成 `git pull --rebase --autostash origin <目前分支>`：peer session 的 unstaged／staged 髒檔不再造成 `cannot pull with rebase: You have unstaged changes`，多值 `branch.<n>.merge` 不再出現 `Cannot rebase onto multiple branches`；push 同樣指定分支名（含 `-SkipRebase`／staged 殘留而跳過 rebase 時，只要分支存在於 origin）；detached HEAD 或分支不在 origin 時退回不帶分支名的 `--autostash` 並印 WARNING；autostash 無法乾淨還原時保留 stash 並印 WARNING、commit 仍會推送；peer 原本已 staged 的變更經 autostash 還原後變成 unstaged（內容與刪除都保留，只是 index 狀態需重新 add）；`-SkipRebase` 不跑 pull 的行為不變；測試 `tests/publish-pull-autostash.tests.ps1`（live NAS 拋棄式 repo）；v2.16.0 新增連線參數預設身分：`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` 省略時由 `identity-defaults.ps1` 的 `Resolve-IdentityDefaults` 從 backend 自己的 `%APPDATA%\synology-git-backend\config.json`（`remoteHost`/`port`/`sshUser`/`sshKey`；環境變數 `SGB_CONFIG_PATH` 可覆寫路徑）補齊，只讀這一份檔、不讀其他資產的 config；顯式參數永遠優先；`-RemoteRoot` 永遠不從 config 補、仍須明示；config 不存在或缺欄位時報錯並點名欄位與預期路徑；測試 `tests/identity-defaults.tests.ps1`（離線）與 `tests/identity-defaults-live.tests.ps1`（live，在 NAS 的 /tmp/sgb-* 拋棄式 repo 內執行、結束即移除，NAS 不可達時 SKIP）；v2.15.0（v2.15.0 新增 opt-in `sync-upload-ahead -TempWorktree`：NAS 主工作樹有無關髒改動時改走一次性 detached worktree 發布；僅在髒檔與上傳/刪除範圍重疊時拒絕；`-SkipRebase` 在此模式無效、NAS 本地分支會落後 origin 直到下次 pull（`read`/`verify-published`/`diff-paths`/`nas-rev-sync` 在此之前看到舊內容）、dirty probe 與建 worktree 之間有 TOCTOU 視窗、與 peer 共用 `.git` 的 ref/worktree 鎖仍可能衝突；稽核寫入 `publish-tempworktree-audit.log` 或 `-AuditLogPath`；wrapper 一律傳 `-Force`；預設行為不變；v2.14.1 為 publish 大量 `-Paths` 分塊；v2.14.0 為 `remove`/`remove-commit` 順手清掉變空的父目錄、`write`/`write-commit` 上傳後驗證遠端檔案大小；v2.12.0 新增 `nas-rev-sync`/`nas-commit-native`/`sync-upload-ahead` 三個動作時 bump；v2.13.0 為 publish 已 staged 刪除／rename 舊路徑修復；v2.13.1 為 Git Bash `-RemoteRoot` 路徑被 MSYS 改寫的自動還原；v2.13.2 為 Git Bash 本機路徑參數 `/c/...` 自動轉 `C:\...`）
skill/synology-git-backend/README.md: - MEMORY `[[reference-asset-storage-path-synology-git-backend-script]]` 是本機安裝路徑的權威來源；原本記載在此的兩筆舊 MEMORY slug 經 2026-10-02 全文搜尋確認已不存在、已從 SKILL.md 的 Related MEMORY slugs 表移除（細節見 SKILL.md 同表下方附註）；呼叫慣例請見本檔下方「呼叫慣例與已知陷阱」一節
skill/synology-git-backend/README.md: - Action 選擇與阻擋處理（SPEC 第 4 節；表格與完整規則在 SKILL.md「Action selection」）：單檔更新用 `write`、單檔上傳＋提交＋發布用 `write-commit`、單路徑刪除並發布用 `remove-commit`、多檔批次發布用 `push-files`、多檔上傳 NAS 成單一 commit 用 `sync-upload-ahead`、提交遠端既有的指定路徑用 `publish -Paths`、驗證第二跳用 `verify-published`、檢查 NAS 工作樹用 `nas-rev-sync`；範圍外 dirty files 預設停止，`-IgnoreNoise` 與 `-Force` 是不同的旗標、都不是一般故障排除手段，失敗時只照結果的 `safe_next_action` 做下一步，不改用 `-Force`、盲目重試、換 action 或加寬 allow rule；呼叫端只在結果 `published: true` 且 `verified: true`、並且 `verify-published`（NAS 工作樹用 `nas-rev-sync`）通過後才可回報任務完成；後端結果的 `status: COMPLETED` 是 action status（該 action 自己的步驟做完），不是呼叫端的 completion claim：`COMPLETED` 且 `published: false` 表示什麼都沒發布（dry-run rehearsal、`merge-ff`、`write` 等），push 後探測未確認上游 tip 則回 `PARTIAL` / `PUBLISHED_UNVERIFIED`；`-Force` 只跳過三個拒絕（`.basehash` 基準檢查、`move` 目的地已存在、`archive-plan` 同日碰撞），不豁免 upload-guard
skill/synology-git-backend/README.md: - Git Bash 呼叫本工具不需要 `export MSYS_NO_PATHCONV=1`／`MSYS2_ARG_CONV_EXCL='*'` 前綴（SKILL.md「呼叫慣例」）：`-RemoteRoot` 被 MSYS 改寫時由 `Resolve-RemoteRoot` 自動還原（v2.13.1+），本機路徑參數 `-LocalFile`/`-MessageFile`/`-SshKey`/`-FileMapFile`/`-AuditLogPath` 若收到 `/c/...` 由 `Resolve-LocalPath` 自動轉成 `C:\...`（v2.13.2+）；只有 `/tmp` 開頭的 `-RemoteRoot` 要寫成 `//tmp/...`
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/README.md: - `synology-git-backend.ps1` 提供 41 個契約動作（status / read / write / list / remove / move / publish / describe / rev-parse / diff-paths / find / grep / log / archive-plan / revert-and-sync / push-files / verify-published / delete-branch / write-commit / remove-commit / nas-rev-sync / nas-commit-native / sync-upload-ahead / rebase-continue / merge-ff / fetch-upstream-ref / realign-main-tree / reclaim-uploads / branch-heads / push-branch / snapshot-backup / archive-branch / bundle-branch / retire-branch / queue-hold / queue-release / sync-local-clone / record-note / stash-list / stash-show / stash-drop），寫入類動作全部帶 baseline-guard（`remove`/`remove-commit`/`nas-commit-native` 除外——刪除操作、以及直接 commit 既有 dirty 內容的操作，沒有單一「新內容」blob 可比對雜湊，語意由 SKILL.md 定義）
skill/synology-git-backend/README.md: - Header 版本、`describe` 輸出的 `version`、SKILL.md frontmatter `version` 三處必須一致；三者目前已一併收斂到 v2.36.0（v2.36.0：`record-note` 新增 `-Result FAIL:<CODE>`，失敗寫成 `FAIL:<CODE>` 列、不給時仍是 NOTE，其他值一律 ARGUMENT_INVALID 不寫列，表不可用時進 backlog 結果不變；）v2.35.0（v2.35.0：新增唯讀 `stash-list`／`stash-show` 與受保護的 `stash-drop`；`stash-show` 逐檔比對 stash（含 `stash^3` 未追蹤檔）與 NAS 工作樹、上游 tip，新內容相同或刪除型已不存在就算已存在，輸出每檔 `present` 與整份 `all_present`；`stash-drop -Ref <完整 sha>` 重新比對，只有 `all_present` 為 true 才丟，其餘 BLOCKED 不動 stash；）v2.34.0（v2.34.0：新增 `sync-local-clone`（realign → 驗證發布 sha 在 origin/master → 建 backup branch → 才 reset 本機 clone，任一步失敗不動 clone 並寫「git 排隊」表）與 `record-note`（`-Summary`／`-Detail` 寫一列 NOTE，密碼類字串先遮掉），測試 `tests/sync-local-clone-record-note.tests.ps1`；v2.33.0：git 排隊分頁加 I..M 欄，見下方 v2.33.0 條；v2.32.0：新增 git 排隊試算表（`git-queue-sheet.ps1`，見下一條）與 `queue-hold`／`queue-release` 兩個動作，測試 `tests/git-queue-sheet.tests.ps1`、`tests/self/git-queue-sheet-v2320.ps1`；v2.31.0：新增 `bundle-branch`（把 NAS 分支存成可還原驗證過的 git bundle 到 `/home/jenkins/git-bundles/<repo>/`）與 `retire-branch`（不 force、tip 必須吻合，在上游與 NAS 一起刪分支）；測試 `tests/bundle-retire.tests.ps1`；v2.30.0：新增 `snapshot-backup`（把 NAS 工作樹未 commit 的內容以暫存 index 備份成 `backup/pre-sync-<ts>` 分支並推上游驗證，`-Align` 另存 tar 後把工作樹清乾淨）與 `archive-branch`（不會 merge 的分支在 NAS 與上游改名為 `archive/<b>`，驗證後才刪舊名，內容不丟）；git-fix 不再需要原生 ssh；測試 `tests/snapshot-archive.tests.ps1`；v2.29.0：新增唯讀 `branch-heads`（列出 NAS 工作樹與上游的 `refs/heads`）與 `push-branch`（不 force，把指定分支在 NAS 與上游補成同一個 SHA，分歧、缺漏、被 secret scanner 擋都失敗且不動兩邊）；測試 `tests/branch-sync.tests.ps1`；v2.28.0：新增 `reclaim-uploads`——`push-files` 留在 NAS 主樹的自己的殘留，僅在工作副本與呼叫端本機檔逐位元相同時才還原／移除，任何一條無法證明是自己的就整批 BLOCKED 不動；測試 `tests/self/reclaim-uploads-behavior.ps1`、`tests/reclaim-uploads.tests.ps1`；v2.27.0：新增 `realign-main-tree`——分歧的 NAS 主工作樹，逐 commit 逐檔證明本地獨有 commit 的內容上游已有同一份 blob 才對齊到上游 tip，否則停下並列出差異，測試 `tests/self/realign-main-tree-behavior.ps1`、`tests/realign-main-tree.tests.ps1`；v2.26.0：帶 `-BaseCommit` 時上傳守門只看上游、不再看 `.basehash` sidecar，缺 sidecar、sidecar 過時或殘留舊 sidecar 都不再被拒，新測試 `tests/sidecar-free-upload.tests.ps1`；前一版 v2.25.0 讓 `fetch-upstream-ref` 與 `merge-ff` 取得真正的上游 tip：NAS 主工作樹落後時報 `MAIN TREE LAGS UPSTREAM`，`merge-ff` 以 HEAD 實測核對；前一版 v2.24.1 為 SPEC gate 最終修正：所有重試路徑先查狀態再動作（revert-and-sync、rebase-continue、merge-ff、delete-branch 無事可做回 ALREADY_SYNCED，detached push 與 temp-worktree 建立重試先探測），push 後探測未確認上游 tip 的發布回 PARTIAL / PUBLISHED_UNVERIFIED 而非 COMPLETED，SKILL.md 的 `-Force` 與 COMPLETED 敘述更正，新增 permission hook 呼叫形式測試；v2.24.0 為文件與死碼清理：移除只作用於舊 claude-skills repo 的 taxonomy rule engine 與 auto-skill-sync 死碼、companion 腳本退役移入 `archive/`、SKILL.md 新增 action 選擇表，各 action 行為不變；publish 的 pull 步驟自 AC5 起不再使用 `--autostash`（下列 v2.17.0／v2.18.1 為當時的歷史描述）；v2.23.0 在 `sync-upload-ahead` 發布成功後，對 FileMap 的 `local` 若是本機 clone 內該已發布路徑的工作副本且 blob 與發布 commit 相同就還原（印 `RESTORED:`），blob 不同只印 `LEFT:` 不動，發布流程不再在 clone 留下已發布檔的未提交副本，測試 `tests/self/publish-restore-local-copy.ps1`；v2.22.1 修正 `fetch-upstream-ref` 在沒有 config.json、不帶身分參數時仍先讀身分設定而失敗：local-only 判斷移到讀 config 之前，其他 action 行為不變，測試 `tests/self/fetch-upstream-ref-no-identity-config.ps1`；v2.22.0 新增 Upload guard（見下一條）；v2.21.0 新增 Upstream baseline rule（見下一條）；v2.20.0 新增 `read -Ref`：`-Action read -Ref <ref>` 讀取該 ref 已 commit 的內容並登記同一基準的 baseline，詳見下一條；v2.19.0 新增 `merge-ff`：NAS 主工作樹乾淨時，用 `git merge --ff-only` 把 NAS 側分支（裸名稱）或剛 fetch 的上游（`origin/<目前分支>`）快轉進目前分支，不 push；髒樹、detached HEAD、分支不存在、非 HEAD 後代一律拒絕；`delete-branch` 遇到上游沒有的 NAS 專屬分支時略過第二跳、仍刪本地；測試 `tests/merge-ff.tests.ps1`（live NAS 拋棄式 repo）；v2.18.1 為 `rebase-continue` 推送補強：卡住期間上游前進導致 push 被拒時，照 publish 的 pull 步驟（`pull --rebase --autostash`）整合一次再推，整合又衝突就停在 rebase 中並列出未合併檔，改好後再跑一次；已無 rebase 但有未推 commit 時直接走推送段、不需 `-Paths`；測試 `tests/rebase-continue.tests.ps1` R5／R6；v2.18.0 新增 `rebase-continue`：NAS 主工作樹停在 rebase 衝突時，先用 `write` 把衝突檔改好，再用本動作收尾；`-Paths` 必須剛好等於未合併檔清單、檔內不得殘留衝突標記，才會 `git add`＋`rebase --continue`＋依分支名 push，取代「請使用者允許原生 ssh」；測試 `tests/rebase-continue.tests.ps1`（live NAS 拋棄式 repo）；v2.17.1 為純文件：SKILL.md 新增 Bash 工具呼叫慣例——一律以 `powershell -NoProfile -File "<入口>" -Action ...` 直接呼叫入口，不用變數前綴＋`-Command "& $backend"`、不加 `export MSYS_NO_PATHCONV` 前綴，才會命中既有 `-File` allow rule，不新增任何 allow rule；測試 `tests/self/synology-git-backend-call-convention-v2171.ps1`；v2.17.0 為 publish 的 pull 步驟改成 `git pull --rebase --autostash origin <目前分支>`：peer session 的 unstaged／staged 髒檔不再造成 `cannot pull with rebase: You have unstaged changes`，多值 `branch.<n>.merge` 不再出現 `Cannot rebase onto multiple branches`；push 同樣指定分支名（含 `-SkipRebase`／staged 殘留而跳過 rebase 時，只要分支存在於 origin）；detached HEAD 或分支不在 origin 時退回不帶分支名的 `--autostash` 並印 WARNING；autostash 無法乾淨還原時保留 stash 並印 WARNING、commit 仍會推送；peer 原本已 staged 的變更經 autostash 還原後變成 unstaged（內容與刪除都保留，只是 index 狀態需重新 add）；`-SkipRebase` 不跑 pull 的行為不變；測試 `tests/publish-pull-autostash.tests.ps1`（live NAS 拋棄式 repo）；v2.16.0 新增連線參數預設身分：`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` 省略時由 `identity-defaults.ps1` 的 `Resolve-IdentityDefaults` 從 backend 自己的 `%APPDATA%\synology-git-backend\config.json`（`remoteHost`/`port`/`sshUser`/`sshKey`；環境變數 `SGB_CONFIG_PATH` 可覆寫路徑）補齊，只讀這一份檔、不讀其他資產的 config；顯式參數永遠優先；`-RemoteRoot` 永遠不從 config 補、仍須明示；config 不存在或缺欄位時報錯並點名欄位與預期路徑；測試 `tests/identity-defaults.tests.ps1`（離線）與 `tests/identity-defaults-live.tests.ps1`（live，在 NAS 的 /tmp/sgb-* 拋棄式 repo 內執行、結束即移除，NAS 不可達時 SKIP）；v2.15.0（v2.15.0 新增 opt-in `sync-upload-ahead -TempWorktree`：NAS 主工作樹有無關髒改動時改走一次性 detached worktree 發布；僅在髒檔與上傳/刪除範圍重疊時拒絕；`-SkipRebase` 在此模式無效、NAS 本地分支會落後 origin 直到下次 pull（`read`/`verify-published`/`diff-paths`/`nas-rev-sync` 在此之前看到舊內容）、dirty probe 與建 worktree 之間有 TOCTOU 視窗、與 peer 共用 `.git` 的 ref/worktree 鎖仍可能衝突；稽核寫入 `publish-tempworktree-audit.log` 或 `-AuditLogPath`；wrapper 一律傳 `-Force`；預設行為不變；v2.14.1 為 publish 大量 `-Paths` 分塊；v2.14.0 為 `remove`/`remove-commit` 順手清掉變空的父目錄、`write`/`write-commit` 上傳後驗證遠端檔案大小；v2.12.0 新增 `nas-rev-sync`/`nas-commit-native`/`sync-upload-ahead` 三個動作時 bump；v2.13.0 為 publish 已 staged 刪除／rename 舊路徑修復；v2.13.1 為 Git Bash `-RemoteRoot` 路徑被 MSYS 改寫的自動還原；v2.13.2 為 Git Bash 本機路徑參數 `/c/...` 自動轉 `C:\...`）
skill/synology-git-backend/README.md: - MEMORY `[[reference-asset-storage-path-synology-git-backend-script]]` 是本機安裝路徑的權威來源；原本記載在此的兩筆舊 MEMORY slug 經 2026-10-02 全文搜尋確認已不存在、已從 SKILL.md 的 Related MEMORY slugs 表移除（細節見 SKILL.md 同表下方附註）；呼叫慣例請見本檔下方「呼叫慣例與已知陷阱」一節
skill/synology-git-backend/README.md: - Action 選擇與阻擋處理（SPEC 第 4 節；表格與完整規則在 SKILL.md「Action selection」）：單檔更新用 `write`、單檔上傳＋提交＋發布用 `write-commit`、單路徑刪除並發布用 `remove-commit`、多檔批次發布用 `push-files`、多檔上傳 NAS 成單一 commit 用 `sync-upload-ahead`、提交遠端既有的指定路徑用 `publish -Paths`、驗證第二跳用 `verify-published`、檢查 NAS 工作樹用 `nas-rev-sync`；範圍外 dirty files 預設停止，`-IgnoreNoise` 與 `-Force` 是不同的旗標、都不是一般故障排除手段，失敗時只照結果的 `safe_next_action` 做下一步，不改用 `-Force`、盲目重試、換 action 或加寬 allow rule；呼叫端只在結果 `published: true` 且 `verified: true`、並且 `verify-published`（NAS 工作樹用 `nas-rev-sync`）通過後才可回報任務完成；後端結果的 `status: COMPLETED` 是 action status（該 action 自己的步驟做完），不是呼叫端的 completion claim：`COMPLETED` 且 `published: false` 表示什麼都沒發布（dry-run rehearsal、`merge-ff`、`write` 等），push 後探測未確認上游 tip 則回 `PARTIAL` / `PUBLISHED_UNVERIFIED`；`-Force` 只跳過三個拒絕（`.basehash` 基準檢查、`move` 目的地已存在、`archive-plan` 同日碰撞），不豁免 upload-guard
skill/synology-git-backend/README.md: - Git Bash 呼叫本工具不需要 `export MSYS_NO_PATHCONV=1`／`MSYS2_ARG_CONV_EXCL='*'` 前綴（SKILL.md「呼叫慣例」）：`-RemoteRoot` 被 MSYS 改寫時由 `Resolve-RemoteRoot` 自動還原（v2.13.1+），本機路徑參數 `-LocalFile`/`-MessageFile`/`-SshKey`/`-FileMapFile`/`-AuditLogPath` 若收到 `/c/...` 由 `Resolve-LocalPath` 自動轉成 `C:\...`（v2.13.2+）；只有 `/tmp` 開頭的 `-RemoteRoot` 要寫成 `//tmp/...`
skill/synology-git-backend/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for the current session.
skill/synology-git-backend/SKILL.md: 2. If the current task conflicts with `README.md` bullets, stop and clarify with the user before proceeding.
skill/synology-git-backend/SKILL.md: 1. Read `README.md` -- understand the intended outcome for this session.
skill/synology-git-backend/SKILL.md: 3. Self-review against `README.md`'s goal bullets before declaring done.
skill/synology-git-backend/SKILL.md: description: PowerShell script asset -- synology-git backend for asset-storage-path. Main entry is `synology-git-backend.ps1`; SKILL.md documents capabilities.
skill/synology-git-backend/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-git-backend.ps1` and its 41 contract actions; this SKILL.md is the entry map, not the runtime.
skill/synology-git-backend/SKILL.md: This script always lives alongside this SKILL.md under `.claude\skills\synology-git-backend\`; resolve it relative to `$env:USERPROFILE` rather than hand-typing an absolute path -- that way it keeps working across machines and accounts, and across future relocations.
skill/synology-git-backend/SKILL.md: 5. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
skill/synology-git-backend/SKILL.md: description: PowerShell script asset -- synology-git backend for asset-storage-path. Main entry is `synology-git-backend.ps1`; SKILL.md documents capabilities.
skill/synology-git-backend/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-git-backend.ps1` and its 41 contract actions; this SKILL.md is the entry map, not the runtime.
skill/synology-git-backend/SKILL.md: This script always lives alongside this SKILL.md under `.claude\skills\synology-git-backend\`; resolve it relative to `$env:USERPROFILE` rather than hand-typing an absolute path -- that way it keeps working across machines and accounts, and across future relocations.
REFERENCED-FILES:
commands/auto-project-run.md
commands/close-check-rumi.md
commands/memory-consolidate.md
project/space-install/README.md
README.md
skill/auto-project-run/README.md
skill/auto-project-run/SKILL.md
skill/close-check-rumi-scan/README.md
skill/close-check-rumi-scan/SKILL.md
skill/git-fix/SKILL.md
skill/permission-lifecycle/archive/v1.1.0/README.md
skill/permission-lifecycle/archive/v1.1.0/SKILL.md
skill/permission-lifecycle/archive/v1.2.0/README.md
skill/permission-lifecycle/archive/v1.2.0/SKILL.md
skill/permission-lifecycle/archive/v1.2.1/README.md
skill/permission-lifecycle/archive/v1.2.1/SKILL.md
skill/permission-lifecycle/archive/v1.3.0/README.md
skill/permission-lifecycle/archive/v1.3.0/SKILL.md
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
CHECK-REFERENCES: exit=0 paths=8 files=28
```
exit=0

Label: after-sas-self-tests-3
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-framework/skills/execute-item/script/run-self-tests.ps1 -AssetPath C:/Users/User/.claude/agent-space-rumi/skill/synology-agent-script
```text
GREEN archive-move-cwd-guard.ps1
GREEN archive-move-dest-config.ps1
GREEN get-config-backfills-missing-fields.ps1
RED local-readme-matches-remote-noop-confirmed.ps1: reads outside the repo ('C:\ClaudeCode\tmp\item51-merge-draft\remote-check'); a self-test only reads files committed inside the repo
RED nas-leg-msys-warning.ps1: reads outside the repo ('C:/Program'); a self-test only reads files committed inside the repo
GREEN nas-unreachable-classification.ps1
RED ps1-ascii-and-portability.ps1: reads outside the repo ('C:\\\\Users\\\\[A-Za-z0-9_'); a self-test only reads files committed inside the repo
GREEN readme-describe-manifest-actions.ps1
GREEN readme-shared-config-backend-transport.ps1
GREEN readme-skills-actions-and-delete-archive.ps1
RED script-version-v1-3-8.ps1: exit code 1: [FAIL] 1 issue(s):
RED skill-md-seven-classifications.ps1: reads outside the repo ('C:\\\\Users\\\\[A-Za-z0-9_'); a self-test only reads files committed inside the repo
RED synology-git-backend-invariants-reverified.ps1: reads outside the repo ('C:\Users\Synology\.claude\skills\synology-git-backend'); a self-test only reads files committed inside the repo
RED upload-ahead-binary-safe.ps1: exit code 1: FAIL: SKILL.md frontmatter version is not v1.7.1 or later
RED upload-ahead-publish-chain.ps1: exit code 1: FAIL: describe actions differ from the v1.3.9 list: [describe,skills-drift,skills-sync-folder,skills-add,skills-delete,skills-init,skills-show-config,memory-rea
GREEN upload-base-real-tip.ps1
GREEN upload-guard-wrapper-base-commit.ps1
GREEN wrapper-failure-record-docs.ps1
SELF-TESTS: run=18 green=10 red=8
SELF-TESTS-EXIT: 1
```
exit=1

Label: run-self-tests-pl-3
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-framework/skills/execute-item/script/run-self-tests.ps1 -AssetPath C:/Users/User/.claude/agent-space-rumi/skill/permission-lifecycle
```text
GREEN _common.ps1
GREEN run-all.ps1
GREEN test-add-rule.ps1
GREEN test-ascii.ps1
GREEN test-audit-closure.ps1
RED test-autoallow.ps1: reads outside the repo ('C:/x'); a self-test only reads files committed inside the repo
RED test-data-dir.ps1: reads outside the repo ('C:\fake-home'); a self-test only reads files committed inside the repo
GREEN test-delete-authorization.ps1
GREEN test-deploy.ps1
GREEN test-docs.ps1
RED test-force-standing-auth.ps1: reads outside the repo ('C:/x/skills/synology-git-backend/synology-git-backend.ps1'); a self-test only reads files committed inside the repo
GREEN test-gitignore.ps1
GREEN test-layout.ps1
GREEN test-merge-content.ps1
GREEN test-project-rules.ps1
GREEN test-rule-count.ps1
RED test-scratch-filter.ps1: reads outside the repo ('C:\ClaudeCode\tmp\d$_\f$_.md'); a self-test only reads files committed inside the repo
GREEN test-segments.ps1
RED test-uncheckable.ps1: reads outside the repo ('C:\x\y.ps1'); a self-test only reads files committed inside the repo
SELF-TESTS: run=19 green=14 red=5
SELF-TESTS-EXIT: 1
```
exit=1

Label: after-sas-self-tests-4
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-framework/skills/execute-item/script/run-self-tests.ps1 -AssetPath C:/Users/User/.claude/agent-space-rumi/skill/synology-agent-script
```text
GREEN archive-move-cwd-guard.ps1
GREEN archive-move-dest-config.ps1
GREEN get-config-backfills-missing-fields.ps1
RED local-readme-matches-remote-noop-confirmed.ps1: reads outside the repo ('C:\ClaudeCode\tmp\item51-merge-draft\remote-check'); a self-test only reads files committed inside the repo
RED nas-leg-msys-warning.ps1: reads outside the repo ('C:/Program'); a self-test only reads files committed inside the repo
GREEN nas-unreachable-classification.ps1
RED ps1-ascii-and-portability.ps1: reads outside the repo ('C:\\\\Users\\\\[A-Za-z0-9_'); a self-test only reads files committed inside the repo
GREEN readme-describe-manifest-actions.ps1
GREEN readme-shared-config-backend-transport.ps1
GREEN readme-skills-actions-and-delete-archive.ps1
GREEN script-version-v1-3-8.ps1
RED skill-md-seven-classifications.ps1: reads outside the repo ('C:\\\\Users\\\\[A-Za-z0-9_'); a self-test only reads files committed inside the repo
RED synology-git-backend-invariants-reverified.ps1: reads outside the repo ('C:\Users\Synology\.claude\skills\synology-git-backend'); a self-test only reads files committed inside the repo
GREEN upload-ahead-binary-safe.ps1
RED upload-ahead-publish-chain.ps1: exit code 1: FAIL: describe actions differ from the v1.3.9 list: [describe,skills-drift,skills-sync-folder,skills-add,skills-delete,skills-init,skills-show-config,memory-rea
GREEN upload-base-real-tip.ps1
GREEN upload-guard-wrapper-base-commit.ps1
GREEN wrapper-failure-record-docs.ps1
SELF-TESTS: run=18 green=12 red=6
SELF-TESTS-EXIT: 1
```
exit=1

Label: run-all-4
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-space-rumi/skill/permission-lifecycle/tests/self/run-all.ps1
```text
== test-add-rule.ps1
  PASS: add-rule succeeds on settings.json without permissions
  PASS: rule written to permissions.allow
  PASS: existing keys preserved
  PASS: second add is idempotent
RESULT: PASS
== test-ascii.ps1
  PASS: run-all.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-add-rule.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-ascii.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-audit-closure.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-autoallow.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-data-dir.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-delete-authorization.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-deploy.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-docs.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-force-standing-auth.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-gitignore.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-layout.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-merge-content.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-project-rules.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-rule-count.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-scratch-filter.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-segments.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-uncheckable.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: _common.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: hook-pretooluse-block.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: hook-session-start.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: hook-userpromptsubmit-analysis-check.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: analyze-execution-log.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: lib-analysis.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: lib-autoallow.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: permission-lifecycle-clean.ps1: pure ASCII (0 non-ASCII bytes)
RESULT: PASS
== test-audit-closure.ps1
  PASS: leading cd segment is stripped: uncovered segment of "cd /abs/x && foo --y" is "foo --y"
  PASS: cd + covered rest has no uncovered segment
  PASS: covered command has no uncovered segment
  PASS: exact-literal export rule covers only its segment
  PASS: python -c segment open without acceptance
  PASS: accepted pattern closes the open segment
  PASS: fully covered -> ok
  PASS: window start read from watermark ts
  PASS: window start falls back to watermark date
  PASS: window keeps only the 12 post-audit entries
  PASS: no window start -> all 20 entries
  PASS: analyze exits 0
  PASS: header prints the audit window
  PASS: pre-audit batch absent from default report
  PASS: decision list section present
  PASS: rest after the leading cd counted by stem (6x, 6 variants)
  PASS: leading cd segment never reaches the decision list
  PASS: varying python -c segments aggregate by stem (6x, 6 variants)
  PASS: decision line shows an example segment
  PASS: analyze -All includes the pre-audit batch
  PASS: accept-pattern -DryRun writes nothing
  PASS: accept-pattern writes accepted-prompts.json
  PASS: accepting the same rule twice is a no-op
  PASS: exactly one accepted pattern stored
  PASS: malformed -Rule rejected
  PASS: list-accepted shows rule and reason
  PASS: four sequential accepts give four flat patterns
  PASS: accepted-prompts.json is not nested
  PASS: duplicate detected after several accepts
  PASS: list-accepted prints one line per pattern
  PASS: accept-pattern never touches settings.json
  PASS: accepted segment absent from decision list
  PASS: six entries classed [accepted]
  PASS: Get-RulelessPatterns excludes accepted entries
  PASS: Get-RulelessPatterns honours -Since
  PASS: update-watermark writes count, date and ts
  PASS: after update-watermark the old window is closed
RESULT: PASS
== test-autoallow.ps1
  PASS: allow: echo $(date)
  PASS: allow: echo `date`
  PASS: allow: S=$(cygpath C:/x); ls $S
  PASS: allow: for n in 1 2 3; do echo $n; done
  PASS: allow: while true; do ls /tmp; done
  PASS: allow: ls "$(echo /tmp)" | wc -l
  PASS: allow: echo "x $(echo y)" && ls $HOME
  PASS: allow: git status $(echo -s)
  PASS: allow: echo $(ls $(echo /tmp))
  PASS: allow: echo $((1 + 2)) $(date)
  PASS: allow: ls /tmp 2>&1 $(date)
  PASS: allow: ls $x > /dev/null
  PASS: allow: FOO=1 ls $x
  PASS: no-allow: echo $(curl http://x)
  PASS: no-allow: echo $(whoami)
  PASS: no-allow: $cmd args
  PASS: no-allow: ${cmd} args
  PASS: no-allow: ls; $(echo rm) x
  PASS: no-allow: eval "ls $x"
  PASS: no-allow: source ./x.sh
  PASS: no-allow: . ./x.sh
  PASS: no-allow: exec ls $x
  PASS: no-allow: bash -c "ls $x"
  PASS: no-allow: sh -c 'ls'
  PASS: no-allow: powershell -NoProfile -Command "ls $x"
  PASS: no-allow: for n in 1 2; do rm $n; done
  PASS: no-allow: ls $(echo a) | xargs rm
  PASS: no-allow: echo <(whoami)
  PASS: no-allow: echo $(rm -rf /tmp/x)
  PASS: no-allow: echo "$(git reset --hard)"
  PASS: no-allow: ls $x > out.txt
  PASS: no-allow: echo $(date) >> log.txt
  PASS: no-allow: PATH=/evil ls $x
  PASS: no-allow: ls $(echo a
  PASS: no-allow: cat <<EOF
  PASS: no-allow:

  PASS: no-allow: $(date)
  PASS: no-allow:

  PASS: no-allow: EOF
  PASS: no-allow: curl http://x $(date)
  PASS: no-allow: echo -Force $(date)
  PASS: hook: covered $(...) command -> allow
  PASS: hook: uncovered $(...) command -> no decision (prompt)
  PASS: hook: hard-deny unchanged
  PASS: hook: checkable command -> hook stays silent
  PASS: hook: PowerShell tool is never auto-allowed
  PASS: autoallow-log has exactly one entry per allow
  PASS: autoallow-log entry records the command
  PASS: execution-log marks the allowed entry auto=allow
  PASS: analyze reports the auto-allow count
  PASS: hook: unreadable settings -> no allow
  PASS: hook: log not writable -> no allow
RESULT: PASS
== test-data-dir.ps1
  PASS: Get-PLDataDir honours PL_DATA_DIR
  PASS: Get-PLDataDir default under USERPROFILE
  PASS: pretooluse hook defines DATA_DIR inline
  PASS: pretooluse inline default equals Get-PLDataDir
  PASS: pretooluse inline override equals Get-PLDataDir
  PASS: 7 scripts under hooks/ and script/ (found 7)
  PASS: hook-pretooluse-block.ps1: no PSScriptRoot-derived data path
  PASS: hook-session-start.ps1: no PSScriptRoot-derived data path
  PASS: hook-userpromptsubmit-analysis-check.ps1: no PSScriptRoot-derived data path
  PASS: analyze-execution-log.ps1: no PSScriptRoot-derived data path
  PASS: lib-analysis.ps1: no PSScriptRoot-derived data path
  PASS: lib-autoallow.ps1: no PSScriptRoot-derived data path
  PASS: permission-lifecycle-clean.ps1: no PSScriptRoot-derived data path
  PASS: watermark.json written under PL_DATA_DIR
  PASS: skill dir has no new or changed files after CLI run
RESULT: PASS
== test-delete-authorization.ps1
  PASS: c1 plain skills-delete denied
  PASS: c1 quoted action denied
  PASS: c1 lower -action / upper name denied
  PASS: c1 todo-delete denied
  PASS: c1 local-file-delete denied
  PASS: c3 param -IAmSure does not authorize
  PASS: c3 param -Confirm:$false does not authorize
  PASS: c3 param -Authorized does not authorize
  PASS: c3 param -Yes does not authorize
  PASS: c3 param -Approve does not authorize
  PASS: c3 param -Force does not authorize
  PASS: c2 first use with human auth allowed
  PASS: c2 uuid recorded in delete-auth-consumed.txt
  PASS: c2 same uuid second use denied
  PASS: c2 same uuid second use with force switch denied
  PASS: c2 new uuid allowed once more
  PASS: c4 AskUserQuestion answer denied
  PASS: c4 non-human origin denied
  PASS: c5 unreadable transcript denied
  PASS: c5 human message without uuid denied
  PASS: c6 git-sync-status not denied
  PASS: c6 skills-show-config not denied
  PASS: c6 quoted mention not denied
  PASS: c11 rule (c) begin/end markers present
  PASS: c11 rule (c) block has no param authorization words
  PASS: c8 SKILL.md has B-3
  PASS: c8 SKILL.md names delete-auth-consumed
  PASS: c8 SKILL.md lists delete actions
  PASS: c8 SKILL.md says one-time
  PASS: c8 SKILL.md says params/peer/AskUserQuestion do not count
  PASS: c8 SKILL.md version v1.25.0
  PASS: c9 sas SKILL.md has delete-authorization section
  PASS: c9 sas section lists actions and points to B-3
RESULT: PASS
== test-deploy.ps1
  PASS: SessionStart hook uses skills hooks path
  PASS: UserPromptSubmit hook uses skills hooks path
  PASS: no hook command points into the data dir
  PASS: PreToolUse hook registered via skills hooks path (space-install hooks-to-ensure)
  PASS: no code files in data dir (found 0)
RESULT: PASS
== test-docs.ps1
  PASS: SKILL.md version v1.25.0
  PASS: report template has processed-this-run count
  PASS: report template has remaining-unprocessed count
  PASS: report template drops before->after rule counts
  PASS: report template drops the changes-in-total footer
  PASS: command defines what each count includes
  PASS: remaining line carries the unprocessed log entry count by class
  PASS: counting rules define unprocessed log entries as one-off + UNCHECKABLE
  PASS: log entry count is no longer prohibited
  PASS: SKILL.md C-3 has the closed decision table
  PASS: SKILL.md documents accepted prompts and their verbs
  PASS: SKILL.md documents the audit window and -All
  PASS: SKILL.md routes missing-script cases to one standing to-do
  PASS: SKILL.md verb count is 13
  PASS: no dual-copy limitation
  PASS: no union-count statement
  PASS: no parent-derived DATA_DIR statement
  PASS: no asset-storage-path lookup for the code dir
  PASS: SKILL.md documents PL_DATA_DIR
  PASS: SKILL.md documents Get-PLRuleCount
  PASS: SKILL.md notes PreToolUse registration fact
  PASS: SKILL.md has no control characters (corrupted escapes)
  PASS: README.md has no control characters (corrupted escapes)
RESULT: PASS
== test-force-standing-auth.ps1
  PASS: standing auth passes allowed case 1
  PASS: standing auth passes allowed case 2
  PASS: standing auth passes allowed case 3
  PASS: -Force still denied without keyword, case 1
  PASS: -Force still denied without keyword, case 2
  PASS: -Force still denied without keyword, case 3
  PASS: -Force still denied without keyword, case 4
  PASS: -Force still denied without keyword, case 5
  PASS: -Force still denied without keyword, case 6
  PASS: -Force still denied without keyword, case 7
  PASS: -Force still denied without keyword, case 8
  PASS: -Force still denied without keyword, case 9
  PASS: -Force still denied without keyword, case 10
  PASS: standing-auth passes are logged to whitelist-log
  PASS: one whitelist-log entry per allowed case (3)
  PASS: SKILL.md documents the standing-auth exemption
RESULT: PASS
== test-gitignore.ps1
  PASS: .gitignore lists watermark.json
  PASS: .gitignore lists rule-log.jsonl
  PASS: .gitignore lists execution-log.jsonl
  PASS: .gitignore lists deny-log.jsonl
  PASS: .gitignore lists whitelist-log.jsonl
  PASS: .gitignore lists pending-audit.json
  PASS: .gitignore lists analysis-check-state.json
  PASS: .gitignore lists analysis-reminded-x.flag
  PASS: git check-ignore watermark.json
  PASS: git check-ignore rule-log.jsonl
  PASS: git check-ignore execution-log.jsonl
  PASS: git check-ignore deny-log.jsonl
  PASS: git check-ignore whitelist-log.jsonl
  PASS: git check-ignore pending-audit.json
  PASS: git check-ignore analysis-check-state.json
  PASS: git check-ignore analysis-reminded-x.flag
  PASS: no runtime data file is tracked
RESULT: PASS
== test-layout.ps1
  PASS: no .ps1 at skill root (found 0)
  PASS: no data file watermark.json at skill root
  PASS: no data file rule-log.jsonl at skill root
  PASS: no data file execution-log.jsonl at skill root
  PASS: no data file deny-log.jsonl at skill root
  PASS: no data file whitelist-log.jsonl at skill root
  PASS: no data file pending-audit.json at skill root
  PASS: no data file analysis-check-state.json at skill root
  PASS: dir hooks exists
  PASS: dir script exists
  PASS: dir tests\self exists
  PASS: code file hooks\hook-pretooluse-block.ps1 exists
  PASS: code file hooks\hook-session-start.ps1 exists
  PASS: code file hooks\hook-userpromptsubmit-analysis-check.ps1 exists
  PASS: code file script\lib-analysis.ps1 exists
  PASS: code file script\permission-lifecycle-clean.ps1 exists
  PASS: code file script\analyze-execution-log.ps1 exists
RESULT: PASS
== test-merge-content.ps1
  PASS: git clean -X whitelist present in pretooluse hook
  PASS: Get-RuleConsolidation -Rules parameter present
  PASS: clean-project-rules action present
RESULT: PASS
== test-project-rules.ps1
  PASS: effective rules include project-level rule
  PASS: corrupt or missing project file contributes nothing and does not throw
  PASS: without project file: mytool reported as ruleless
  PASS: with project file: mytool no longer ruleless
  PASS: uncovered pattern still reported
  PASS: Get-PLProjectSettingsFiles honors PL_PROJECT_SETTINGS and drops missing files
  PASS: invalid wildcard rule is skipped, later rule still matches
  PASS: invalid wildcard rule alone does not throw
  PASS: Get-AllowRules stays user-wide only
  PASS: clean script still uses user-wide Get-AllowRules
RESULT: PASS
== test-rule-count.ps1
  PASS: Get-PLRuleCount = user-wide N (40)
  PASS: update-watermark count = N
  PASS: SessionStart snapshot count = N
  PASS: no audit flag when project-level rules exist but delta is 0
  PASS: audit flag currentCount = N (project-level not added)
RESULT: PASS
== test-scratch-filter.ps1
  PASS: Get-ExecEntries drops 18 scratch entries (kept 12 of 30)
  PASS: path clusters contain no scratch path
  PASS: non-scratch commands cluster still present
  PASS: no parent key inflated by scratch entries
  PASS: ruleless patterns contain no scratch Bash cmd
  PASS: non-scratch Bash pattern still reported
RESULT: PASS
== test-segments.ps1
  PASS: cd rule alone does not cover "cd /x; foo"
  PASS: both segments covered -> covered
  PASS: && and || split
  PASS: pipe tail uncovered -> not covered
  PASS: separator inside quotes does not split
  PASS: 2>&1 is not a separator
  PASS: heredoc body is not split
  PASS: single segment unchanged
  PASS: no rules -> not covered
  PASS: unterminated quote does not throw or split
  PASS: Split-CommandSegments returns 4 segments
RESULT: PASS
== test-uncheckable.ps1
  PASS: Bash uncheckable: cd /c/x/qa7; for n in 1 2 3; do echo $n; done
  PASS: PowerShell uncheckable: cd /c/x/qa7; for n in 1 2 3; do echo $n; done
  PASS: Bash uncheckable: grep -c $'\r' file
  PASS: PowerShell uncheckable: grep -c $'\r' file
  PASS: Bash uncheckable: echo $(date)
  PASS: PowerShell uncheckable: echo $(date)
  PASS: Bash uncheckable: echo `date`
  PASS: PowerShell uncheckable: echo `date`
  PASS: Bash uncheckable: echo "value is $foo"
  PASS: PowerShell uncheckable: echo "value is $foo"
  PASS: Bash uncheckable: while true; do sleep 1; done
  PASS: PowerShell uncheckable: while true; do sleep 1; done
  PASS: Bash uncheckable: cd /abs/path && git status
  PASS: PowerShell uncheckable: cd /abs/path && git status
  PASS: Bash uncheckable: cd /c/x; git log --oneline
  PASS: PowerShell uncheckable: cd /c/x; git log --oneline
  PASS: Bash uncheckable: echo $?
  PASS: PowerShell uncheckable: echo $?
  PASS: cd + git reason is cd-git
  PASS: Bash checkable: git status
  PASS: Bash checkable: grep -P '\r' file
  PASS: Bash checkable: grep '$foo' file
  PASS: Bash checkable: git -C /abs/path log
  PASS: Bash checkable: cd /c/some/dir; ls
  PASS: Bash checkable: cd /abs/path && mytool --run
  PASS: Bash checkable: ls; git status
  PASS: Bash checkable: cd /abs/path
  PASS: Bash checkable: powershell -NoProfile -File C:\x\y.ps1 arg
  PASS: strip "cd X;"
  PASS: strip quoted "cd X &&"
  PASS: bare cd unchanged
  PASS: non-leading cd unchanged
  PASS: PowerShell checkable: Get-ChildItem
  PASS: Edit entries are never uncheckable
  PASS: empty cmd is not uncheckable
  PASS: missing cmd is not uncheckable
  PASS: uncheckable entry count is 7 (expected 7)
  PASS: cd-git entries absent from Get-RulelessPatterns
  PASS: ordinary pattern still in Get-RulelessPatterns
  PASS: no Bash(cd ...) wildcard suggestion
  PASS: analyze exits 0
  PASS: class summary shows 7 uncheckable
  PASS: class counts sum to total (34 of 34)
  PASS: category cd-git listed
  PASS: no cd-prefix category any more
  PASS: cd-prefixed entries reach the decision list as their rest segment
  PASS: no cd segment in the decision list
  PASS: class counts unchanged with -TopN 1
  PASS: analyze exits 0 on empty log
  PASS: analyze exits 0 on missing log
RESULT: PASS
ALL: PASS
```
exit=0

Label: publish-out-4
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/skills/synology-agent-script/script/synology-agent-script.ps1 -Action git-sync-upload-ahead -RepoName agent-space-rumi -ClonePath C:\Users\User\.claude\agent-space-rumi -RemoteRoot /home/jenkins/agent-space-rumi -Branch master -TempWorktree
```text
Warning: Permanently added 'git.synology.inc' (ED25519) to the list of known hosts.
Warning: Permanently added 'git.synology.inc' (ED25519) to the list of known hosts.
Warning: Permanently added 'git.synology.inc' (ED25519) to the list of known hosts.
To git.synology.inc:rumilu/agent-space-rumi.git
   75e28a1e..4ba31cdb  HEAD -> master
Warning: Permanently added 'git.synology.inc' (ED25519) to the list of known hosts.
Warning: Permanently added 'git.synology.inc' (ED25519) to the list of known hosts.
Warning: Permanently added 'git.synology.inc' (ED25519) to the list of known hosts.
{"ok":true,"repo_name":"agent-space-rumi","branch":"master","uploaded":["project/synology-agent-script-maintain/items/todo-backlog-delete-action-authorization.md"],"deleted":[],"head_sha":"4ba31cdb7d67d023550dc38b81997b1fd6d25316","published_sha":"4ba31cdb7d67d023550dc38b81997b1fd6d25316","upstream_tip":"4ba31cdb7d67d023550dc38b81997b1fd6d25316","verified":true,"message":"git-sync-upload-ahead: uploaded 1 file(s), deleted 0 file(s) for agent-space-rumi (master); published 4ba31cdb7d67d023550dc38b81997b1fd6d25316 verified on upstream; local aligned onto origin/master (4ba31cdb7d67d023550dc38b81997b1fd6d25316)"}
```
exit=0

Label: check-references-3
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-framework/skills/project-run/script/check-references.ps1 -RepoRoot C:/Users/User/.claude/agent-space-rumi -Paths project/synology-agent-script-maintain/items/todo-backlog-delete-action-authorization.md,skill/permission-lifecycle/README.md,skill/permission-lifecycle/SKILL.md,skill/permission-lifecycle/USER-PROMPT.md,skill/permission-lifecycle/hooks/hook-pretooluse-block.ps1,skill/permission-lifecycle/tests/self/test-delete-authorization.ps1,skill/permission-lifecycle/tests/self/test-docs.ps1,skill/synology-agent-script/SKILL.md,skill/synology-agent-script/script/synology-agent-script.ps1,skill/synology-agent-script/tests/self/upload-ahead-binary-safe.ps1,skill/synology-agent-script/tests/self/wrapper-failure-record-docs.ps1
```text
README.md: Already a pro? Just edit this README.md and make it your own. Want to make it easy? [Use the template at the bottom](#editing-this-readme)!
commands/auto-project-run.md: 1. `STATE.md`／`README.md` 明示的核心參照文件（例如 `AGENT-ENVIRONMENT-ARCHITECTURE.md`）。
commands/auto-project-run.md: 3. 專案所維護的 asset 的 `README.md`／`SKILL.md`（以及其 command 檔）。
commands/auto-project-run.md: 對每個仍待辦的項目，檢查它要修改的範圍（會動到的檔案、資產、環境）是不是本專案的負責範圍。負責範圍以 review-0 的核心文件為準（例如 `STATE.md` 的「範疇」段、`README.md`、`TARGET.md`）。
commands/auto-project-run.md: - **不在範圍內，且能確定負責的專案**（依據本專案核心文件、或對方專案 `STATE.md` 的「範疇」段／`README.md`；分列、切 task、本地佇列的機制 item 屬 token-saving，見 review-3）：移到該專案。
commands/auto-project-run.md: 3. 專案所維護的 asset 的 `README.md`／`SKILL.md`（以及其 command 檔）。
commands/auto-project-run.md: - 由沒參與本輪改動、唯讀的 fresh subagent 回答，只給位置（simply-check 的 `SKILL.md`、targets、sources），不給說明；一個 subagent 可一次答多個 item，每個 item 一行答案。主 session 不自己回答，答案行原樣帶到 review-8。
commands/auto-project-run.md: 跑 `python3 skill/auto-project-run/script/list_runnable.py <專案根目錄> [--base <資料夾>]`，它依共用「item 內的交接段」的定義逐項判定（輸出格式見 `skill/auto-project-run/SKILL.md`）。處理過的 item 會因封存或新增 `- [ ]` 待裁決而不再列入。`RUNNABLE-COUNT 0` 就跳到 run-8。輸出最後一行 `NEXT:` 直接寫出下一步：有可跑的 item 時是排在最前面的 `RUNNABLE` 路徑，沒有時是 `run-8`；照這一行接著做就是下一步（2026-10-30 使用者裁示「先改機制／提案 1 照你說的方式修改」，原文見 `skill/auto-project-run/USER-PROMPT.md`）。
commands/auto-project-run.md: - `## 待裁決`：run 寫入（run-4、run-5）。每個問題一條，格式 `- [ ] <日期> <問題：發生了什麼、卡在哪、可能的處理方式> 已試：<用過的現成工具與結果> 出處：<卡住它的 SPEC 章節或使用者原話>`，不得與該 item「已裁決」的答案矛盾（2026-11-02 使用者裁示，原文見 `skill/auto-project-run/USER-PROMPT.md`）。寫入前，理由先照 `[[project-run]]` SKILL 第 6 節過 `[[simply-check]]`，答案行附在條目下一行；答 no 的照該節不寫（2026-11-11 使用者：「agent 需要裁決的理由也要經過 /simply-check」）。review 問完後改成 `- [x]`，並在下一行縮排寫 `裁決（<日期>）：<使用者回答原文>`。
commands/auto-project-run.md: - sources：review-0 的核心運作文件，以及記錄使用者裁示原話的 `USER-PROMPT.md`／item。
commands/auto-project-run.md: - `no`：把答案行以日期標記追加到 item 文末（不改原文），照 simply-check「Fixing a no」交由該 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。
commands/auto-project-run.md: 跑 `python3 skill/auto-project-run/script/list_runnable.py <專案根目錄> [--base <資料夾>]`，它依共用「item 內的交接段」的定義逐項判定（輸出格式見 `skill/auto-project-run/SKILL.md`）。處理過的 item 會因封存或新增 `- [ ]` 待裁決而不再列入。`RUNNABLE-COUNT 0` 就跳到 run-8。輸出最後一行 `NEXT:` 直接寫出下一步：有可跑的 item 時是排在最前面的 `RUNNABLE` 路徑，沒有時是 `run-8`；照這一行接著做就是下一步（2026-10-30 使用者裁示「先改機制／提案 1 照你說的方式修改」，原文見 `skill/auto-project-run/USER-PROMPT.md`）。
commands/auto-project-run.md: 選定的 item 有 `## 本地佇列` 段時，由 `/project-run` 的 `--handoff` 步驟（`[[project-run]]` SKILL 第 2 節步驟 0）回收已 `PASS` 的 task、撤下還沒跑的 task，本模式不自己做；`/project-run` 用回收的成果寫 Contract、跑 gate，不重做本地佇列已做完的工作（2026-11-02 使用者裁示「也套用」，原文見 `skill/auto-project-run/USER-PROMPT.md`）。
commands/auto-project-run.md: 3. 專案所維護的 asset 的 `README.md`／`SKILL.md`（以及其 command 檔）。
commands/auto-project-run.md: - 由沒參與本輪改動、唯讀的 fresh subagent 回答，只給位置（simply-check 的 `SKILL.md`、targets、sources），不給說明；一個 subagent 可一次答多個 item，每個 item 一行答案。主 session 不自己回答，答案行原樣帶到 review-8。
commands/auto-project-run.md: 跑 `python3 skill/auto-project-run/script/list_runnable.py <專案根目錄> [--base <資料夾>]`，它依共用「item 內的交接段」的定義逐項判定（輸出格式見 `skill/auto-project-run/SKILL.md`）。處理過的 item 會因封存或新增 `- [ ]` 待裁決而不再列入。`RUNNABLE-COUNT 0` 就跳到 run-8。輸出最後一行 `NEXT:` 直接寫出下一步：有可跑的 item 時是排在最前面的 `RUNNABLE` 路徑，沒有時是 `run-8`；照這一行接著做就是下一步（2026-10-30 使用者裁示「先改機制／提案 1 照你說的方式修改」，原文見 `skill/auto-project-run/USER-PROMPT.md`）。
commands/close-check-rumi.md: 1. 執行 `skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath <本專案目錄> -FixOrphan`。腳本以檔名為鍵，對每個 ORPHANED 檔案補一列索引（冪等，重複執行不會重複列），並輸出 `FIXED: <path>`；排除 `README.md` 與 `_` 開頭檔案。
commands/memory-consolidate.md: | SKILL | 描述「做某件事該怎麼做／要避開什麼」，且有對應的現有 SKILL（掃 `~/.claude/skills/*/SKILL.md` 與 agent-space-rumi、agent-framework 的 `skill/`） | 併入該 SKILL 的 SKILL.md；慣例見 `asset-set` SKILL（規則放 SKILL.md、累積的踩雷放 wiki） |
commands/memory-consolidate.md: | SKILL | 描述「做某件事該怎麼做／要避開什麼」，且有對應的現有 SKILL（掃 `~/.claude/skills/*/SKILL.md` 與 agent-space-rumi、agent-framework 的 `skill/`） | 併入該 SKILL 的 SKILL.md；慣例見 `asset-set` SKILL（規則放 SKILL.md、累積的踩雷放 wiki） |
project/space-install/README.md:   `agent-workspace-maintain` 專案負責，見該專案 `README.md`）
skill/auto-project-run/README.md: - 封存機制（`archive_item.py`，含 `--base`，以及 `check_archive_prefixes.py`）屬公用機制，放在 agent-framework 的 `project-run`（`skills/project-run/script/`，SKILL 第 9 節），本資產不放（2026-11-02 使用者：機制類的應該要在 agent-framework，auto-project-run 只是個人習慣；原話見 `USER-PROMPT.md`）。
skill/auto-project-run/README.md: - `hooks/hook-stop-auto-run-guard.ps1` 是 Stop hook，只讀 transcript：最後一個人輸入是 `/auto-project-run` 且參數含 `--run`、之後最後一次執行 `list_runnable.py` 的 Bash 指令印出的 `RUNNABLE-COUNT <N>` 還沒有或不是 0，就擋下結束回合；別的指令印出的數字不算，印過 0 之後 `list_runnable.py` 又印出非 0 會重新擋（2026-11-10 使用者：他上次跑也沒有跑到0就停下來了；原話見 `USER-PROMPT.md`）並在 reason 給 NEXT（run-4、run-6、run-7）；其他情況都不擋。它和 agent-framework 的 project-run hook 互不引用（2026-11-09 使用者：可以用 hook 但是兩個不要混在一起；原話見 `USER-PROMPT.md`）。自測 `tests/self/self-test-run-mode-stop-guard.ps1` 通過。
skill/auto-project-run/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/auto-project-run/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/auto-project-run/SKILL.md: 6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
skill/close-check-rumi-scan/README.md: - 每個 item 剛好一列，格式為 `RESULT<TAB>檔名<TAB>說明`，依檔名排序；`README.md`、底線開頭的檔、非 `.md` 檔不算 item。
skill/close-check-rumi-scan/SKILL.md: 1. Read `README.md` to confirm what "done" looks like.
skill/close-check-rumi-scan/SKILL.md: - Reads every `*.md` in `<items-dir>` except `README.md` and names starting with `_`.
skill/close-check-rumi-scan/SKILL.md: - An item is enforced when its name is `close-check-rumi-item-<YYYYMMDD-HHMMSS>-<4hex>-<slug>.md` with a timestamp at or after the cutoff (default `20261021-000000`, `--from` overrides it). Every other `*.md` (legacy numbering, older timestamps, `README.md`, names starting with `_`) is skipped and only counted. `--only` limits the candidates to the named files.
skill/close-check-rumi-scan/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/close-check-rumi-scan/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/close-check-rumi-scan/SKILL.md: 6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
skill/git-fix/SKILL.md: Read `README.md` first to confirm the goal: four repos, three layers, fully synced. Deploy-layer method details belong to agent-framework's `framework-lifecycle` skill (`## Install flow`); this file records the order and the judgment calls.
skill/git-fix/SKILL.md: 1. Read `README.md`.
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
skill/permission-lifecycle/README.md: - 完整 hook 邏輯、I/O 契約、CLI 參數判準、目錄結構、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
skill/permission-lifecycle/README.md: - Destructive whitelist 是硬編碼陣列（v1.7.0），要新增條目請改 `hook-pretooluse-block.ps1` 頂端 `$Whitelist` 並走 asset-governance workflow bump minor；不做動態 UI、不做互動式編輯器。
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
skill/permission-lifecycle/README.md: - 完整 hook 邏輯、I/O 契約、CLI 參數判準、目錄結構、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for this session.
skill/permission-lifecycle/SKILL.md: 1. Read `README.md` -- confirm the goal bullets are satisfied.
skill/permission-lifecycle/SKILL.md: 5. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
skill/permission-lifecycle/SKILL.md: `hook-pretooluse-block.ps1` hard-denies these before permission evaluation as a backstop, but Claude itself should proactively avoid them rather than relying on the hook to catch the problem.
skill/permission-lifecycle/SKILL.md: Rule (c) of `hook-pretooluse-block.ps1` hard-denies `-Action skills-delete`, `-Action todo-delete` and `-Action local-file-delete` (the list lives in the hook; the last two are registered ahead of their implementation) unless the latest human-typed chat message contains the authorization keyword (more than 5 characters) and carries a `uuid` not yet spent.
skill/permission-lifecycle/SKILL.md: **Decision order** (hardcoded into the `$Whitelist` array at the top of `hook-pretooluse-block.ps1`):
skill/permission-lifecycle/SKILL.md: > **v1.17.0**: the `git-clean-gitignored-only` whitelist entry is present in `hooks/hook-pretooluse-block.ps1` (it had been dropped in v1.14.0 together with the `git clean -f` hard-deny rule, but the copy that was merged in v1.17.0 still carried it). With `git clean -f` no longer hard-denied it is effectively inert; it is kept only so the merge loses no content.
skill/permission-lifecycle/SKILL.md: 1. Append a new hashtable (Pattern + Reason) to the `$Whitelist` array at the top of `hook-pretooluse-block.ps1`
skill/permission-lifecycle/SKILL.md: `hook-pretooluse-block.ps1` logs every Bash/PowerShell request into `execution-log.jsonl`.
skill/permission-lifecycle/SKILL.md:    Criteria: if a given `whitelistReason` fires far more often than the user actually performs that kind of operation (e.g. `scratchpad-cleanup` fires hundreds of times a week but actual scratchpad cleanup is rare) -> the Pattern may be over-permissive and needs tightening back in `hook-pretooluse-block.ps1`'s `$Whitelist`; or if the `subject` field shows commands that don't match the seed entry's intent -> tighten that Pattern directly. After tightening, go through the asset-governance workflow to bump the minor version.
skill/permission-lifecycle/SKILL.md: ### Hook 2 -- `hook-pretooluse-block.ps1`
skill/permission-lifecycle/SKILL.md: | **File location** | `<permission-lifecycle-hook-script>\hooks\hook-pretooluse-block.ps1` |
skill/permission-lifecycle/SKILL.md:    - `hooks\hook-pretooluse-block.ps1`
skill/permission-lifecycle/SKILL.md:            { "type": "command", "command": "powershell -NoProfile -ExecutionPolicy Bypass -File \"<permission-lifecycle-hook-script>\\hooks\\hook-pretooluse-block.ps1\"" }
skill/permission-lifecycle/SKILL.md:   powershell -NoProfile -ExecutionPolicy Bypass -File "<permission-lifecycle-hook-script>\hooks\hook-pretooluse-block.ps1"
skill/permission-lifecycle/SKILL.md:   powershell -NoProfile -ExecutionPolicy Bypass -File "<permission-lifecycle-hook-script>\hooks\hook-pretooluse-block.ps1"
skill/permission-lifecycle/SKILL.md: - **PreToolUse registration is a deployment fact, not guaranteed by this skill**: if `hook-pretooluse-block.ps1` is not registered in `settings.json`, neither the hard-deny backstop nor `execution-log.jsonl` / `deny-log.jsonl` / `whitelist-log.jsonl` writes happen. Check the `hooks` block after install.
skill/permission-lifecycle/SKILL.md: - **The destructive whitelist is a hardcoded array, with no dynamic extension mechanism** (v1.7.0): adding a whitelist entry requires editing the `$Whitelist` array at the top of `hook-pretooluse-block.ps1` and going through the asset-governance workflow to bump the minor version; this SKILL explicitly **does not** provide a dynamic UI, an interactive editor, or ML-based automatic whitelist learning.
skill/permission-lifecycle/SKILL.md: - Regression: `tests/self/test-delete-authorization.ps1`.
skill/permission-lifecycle/archive/v1.1.0/README.md: 2. 依 SKILL.md 的「C. 稽核流程」步驟執行
skill/permission-lifecycle/archive/v1.1.0/README.md:   ├── hook-pretooluse-block.ps1         ← PreToolUse 攔截 hook
skill/permission-lifecycle/archive/v1.1.0/README.md: 2. 依 SKILL.md 的「C. 稽核流程」步驟執行
skill/permission-lifecycle/archive/v1.1.0/SKILL.md:    - `PreToolUse` → `hook-pretooluse-block.ps1`
skill/permission-lifecycle/archive/v1.1.0/SKILL.md:    - `hook-pretooluse-block.ps1`
skill/permission-lifecycle/archive/v1.1.0/SKILL.md: - `PreToolUse` → `hook-pretooluse-block.ps1`
skill/permission-lifecycle/archive/v1.1.0/SKILL.md: - `hook-pretooluse-block.ps1`：攔截危險操作 + 記錄執行 log
skill/permission-lifecycle/archive/v1.2.0/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.2.0/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.2.0/README.md:   ├── hook-pretooluse-block.ps1                ← PreToolUse hook（hard-deny + 記 log）
skill/permission-lifecycle/archive/v1.2.0/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.2.0/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.2.0/SKILL.md: `hook-pretooluse-block.ps1` 會在權限評估前硬 deny 作為保底，但 Claude 自己應主動迴避，不要依賴 hook 來發現問題。
skill/permission-lifecycle/archive/v1.2.0/SKILL.md: `hook-pretooluse-block.ps1` 把每次 Bash/PowerShell 請求記到 `execution-log.jsonl`。
skill/permission-lifecycle/archive/v1.2.0/SKILL.md: ### Hook 2 — `hook-pretooluse-block.ps1`
skill/permission-lifecycle/archive/v1.2.0/SKILL.md: | **檔案位置** | `C:\ClaudeCode\work-script\permission-lifecycle\hook-pretooluse-block.ps1` |
skill/permission-lifecycle/archive/v1.2.0/SKILL.md:    - `hook-pretooluse-block.ps1`
skill/permission-lifecycle/archive/v1.2.0/SKILL.md:          { "type": "command", "command": "powershell -NoProfile -ExecutionPolicy Bypass -File \"C:\\ClaudeCode\\work-script\\permission-lifecycle\\hook-pretooluse-block.ps1\"" }
skill/permission-lifecycle/archive/v1.2.0/SKILL.md:   powershell -NoProfile -ExecutionPolicy Bypass -File "C:\ClaudeCode\work-script\permission-lifecycle\hook-pretooluse-block.ps1"
skill/permission-lifecycle/archive/v1.2.1/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.2.1/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.2.1/README.md:   ├── hook-pretooluse-block.ps1                ← PreToolUse hook（hard-deny + 記 log）
skill/permission-lifecycle/archive/v1.2.1/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.2.1/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.2.1/SKILL.md: `hook-pretooluse-block.ps1` 會在權限評估前硬 deny 作為保底，但 Claude 自己應主動迴避，不要依賴 hook 來發現問題。
skill/permission-lifecycle/archive/v1.2.1/SKILL.md: `hook-pretooluse-block.ps1` 把每次 Bash/PowerShell 請求記到 `execution-log.jsonl`。
skill/permission-lifecycle/archive/v1.2.1/SKILL.md: ### Hook 2 — `hook-pretooluse-block.ps1`
skill/permission-lifecycle/archive/v1.2.1/SKILL.md: | **檔案位置** | `C:\ClaudeCode\work-script\permission-lifecycle\hook-pretooluse-block.ps1` |
skill/permission-lifecycle/archive/v1.2.1/SKILL.md:    - `hook-pretooluse-block.ps1`
skill/permission-lifecycle/archive/v1.2.1/SKILL.md:          { "type": "command", "command": "powershell -NoProfile -ExecutionPolicy Bypass -File \"C:\\ClaudeCode\\work-script\\permission-lifecycle\\hook-pretooluse-block.ps1\"" }
skill/permission-lifecycle/archive/v1.2.1/SKILL.md:   powershell -NoProfile -ExecutionPolicy Bypass -File "C:\ClaudeCode\work-script\permission-lifecycle\hook-pretooluse-block.ps1"
skill/permission-lifecycle/archive/v1.3.0/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.3.0/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.3.0/README.md:   ├── hook-pretooluse-block.ps1                ← PreToolUse hook（hard-deny + 記 log）
skill/permission-lifecycle/archive/v1.3.0/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.3.0/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.3.0/SKILL.md: `hook-pretooluse-block.ps1` 會在權限評估前硬 deny 作為保底，但 Claude 自己應主動迴避，不要依賴 hook 來發現問題。
skill/permission-lifecycle/archive/v1.3.0/SKILL.md: `hook-pretooluse-block.ps1` 把每次 Bash/PowerShell 請求記到 `execution-log.jsonl`。
skill/permission-lifecycle/archive/v1.3.0/SKILL.md: ### Hook 2 — `hook-pretooluse-block.ps1`
skill/permission-lifecycle/archive/v1.3.0/SKILL.md: | **檔案位置** | `C:\ClaudeCode\work-script\permission-lifecycle\hook-pretooluse-block.ps1` |
skill/permission-lifecycle/archive/v1.3.0/SKILL.md:    - `hook-pretooluse-block.ps1`
skill/permission-lifecycle/archive/v1.3.0/SKILL.md:          { "type": "command", "command": "powershell -NoProfile -ExecutionPolicy Bypass -File \"C:\\ClaudeCode\\work-script\\permission-lifecycle\\hook-pretooluse-block.ps1\"" }
skill/permission-lifecycle/archive/v1.3.0/SKILL.md:   powershell -NoProfile -ExecutionPolicy Bypass -File "C:\ClaudeCode\work-script\permission-lifecycle\hook-pretooluse-block.ps1"
skill/permission-lifecycle/archive/v1.6.2/README.md: > v1.6.0 起原「Script Gateway」子系統（把重複操作包成 script）遷出至 [[asset-governance]] create-flow——那才是資產化的自然發生地。SKILL.md §A 保留為 pointer。
skill/permission-lifecycle/archive/v1.6.2/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.6.2/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.6.2/README.md:   ├── hook-pretooluse-block.ps1                ← PreToolUse hook（hard-deny + 記 log）
skill/permission-lifecycle/archive/v1.6.2/README.md: > v1.6.0 起原「Script Gateway」子系統（把重複操作包成 script）遷出至 [[asset-governance]] create-flow——那才是資產化的自然發生地。SKILL.md §A 保留為 pointer。
skill/permission-lifecycle/archive/v1.6.2/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.6.2/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.6.2/SKILL.md: `hook-pretooluse-block.ps1` 會在權限評估前硬 deny 作為保底，但 Claude 自己應主動迴避，不要依賴 hook 來發現問題。
skill/permission-lifecycle/archive/v1.6.2/SKILL.md: `hook-pretooluse-block.ps1` 把每次 Bash/PowerShell 請求記到 `execution-log.jsonl`。
skill/permission-lifecycle/archive/v1.6.2/SKILL.md: ### Hook 2 — `hook-pretooluse-block.ps1`
skill/permission-lifecycle/archive/v1.6.2/SKILL.md: | **檔案位置** | `<permission-lifecycle-hook-script>\hook-pretooluse-block.ps1` |
skill/permission-lifecycle/archive/v1.6.2/SKILL.md:    - `hook-pretooluse-block.ps1`
skill/permission-lifecycle/archive/v1.6.2/SKILL.md:            { "type": "command", "command": "powershell -NoProfile -ExecutionPolicy Bypass -File \"<permission-lifecycle-hook-script>\\hook-pretooluse-block.ps1\"" }
skill/permission-lifecycle/archive/v1.6.2/SKILL.md:   powershell -NoProfile -ExecutionPolicy Bypass -File "<permission-lifecycle-hook-script>\hook-pretooluse-block.ps1"
skill/permission-lifecycle/archive/v1.7.0/README.md: > v1.6.0 起原「Script Gateway」子系統（把重複操作包成 script）遷出至 [[asset-governance]] create-flow——那才是資產化的自然發生地。SKILL.md §A 保留為 pointer。
skill/permission-lifecycle/archive/v1.7.0/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.7.0/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.7.0/README.md:   ├── hook-pretooluse-block.ps1                ← PreToolUse hook（hard-deny + whitelist 放行 + 記 log）
skill/permission-lifecycle/archive/v1.7.0/README.md: - **Destructive whitelist 是硬編碼陣列**（v1.7.0），要新增條目請改 `hook-pretooluse-block.ps1` 頂端 `$Whitelist` 並走 asset-governance workflow bump minor；不做動態 UI、不做互動式編輯器。
skill/permission-lifecycle/archive/v1.7.0/README.md: > v1.6.0 起原「Script Gateway」子系統（把重複操作包成 script）遷出至 [[asset-governance]] create-flow——那才是資產化的自然發生地。SKILL.md §A 保留為 pointer。
skill/permission-lifecycle/archive/v1.7.0/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.7.0/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.7.0/SKILL.md: `hook-pretooluse-block.ps1` 會在權限評估前硬 deny 作為保底，但 Claude 自己應主動迴避，不要依賴 hook 來發現問題。
skill/permission-lifecycle/archive/v1.7.0/SKILL.md: **判斷順序**（hook 硬編碼於 `hook-pretooluse-block.ps1` 頂端 `$Whitelist` 陣列）：
skill/permission-lifecycle/archive/v1.7.0/SKILL.md: 1. 在 `hook-pretooluse-block.ps1` 頂端 `$Whitelist` 陣列 append 新 hashtable（Pattern + Reason）
skill/permission-lifecycle/archive/v1.7.0/SKILL.md: `hook-pretooluse-block.ps1` 把每次 Bash/PowerShell 請求記到 `execution-log.jsonl`。
skill/permission-lifecycle/archive/v1.7.0/SKILL.md:    判準：若某條 `whitelistReason` 出現頻率遠高於使用者實際做該類操作的頻率（例：`scratchpad-cleanup` 一週上百次但實際 scratchpad 清理不常）→ Pattern 可能誤放行、需回 `hook-pretooluse-block.ps1` `$Whitelist` 收緊；或 `subject` 欄位看到不符合種子條目意圖的命令 → 直接收緊該條 Pattern。收緊完走本 workflow bump minor。
skill/permission-lifecycle/archive/v1.7.0/SKILL.md: ### Hook 2 — `hook-pretooluse-block.ps1`
skill/permission-lifecycle/archive/v1.7.0/SKILL.md: | **檔案位置** | `<permission-lifecycle-hook-script>\hook-pretooluse-block.ps1` |
skill/permission-lifecycle/archive/v1.7.0/SKILL.md:    - `hook-pretooluse-block.ps1`
skill/permission-lifecycle/archive/v1.7.0/SKILL.md:            { "type": "command", "command": "powershell -NoProfile -ExecutionPolicy Bypass -File \"<permission-lifecycle-hook-script>\\hook-pretooluse-block.ps1\"" }
skill/permission-lifecycle/archive/v1.7.0/SKILL.md:   powershell -NoProfile -ExecutionPolicy Bypass -File "<permission-lifecycle-hook-script>\hook-pretooluse-block.ps1"
skill/permission-lifecycle/archive/v1.7.0/SKILL.md:   powershell -NoProfile -ExecutionPolicy Bypass -File "<permission-lifecycle-hook-script>\hook-pretooluse-block.ps1"
skill/permission-lifecycle/archive/v1.7.0/SKILL.md: - **Destructive whitelist 是硬編碼陣列，不做動態擴充**（v1.7.0）：新增 whitelist 條目要改 `hook-pretooluse-block.ps1` 頂端 `$Whitelist` 陣列並走 asset-governance workflow bump minor；本 SKILL 明確**不做**動態 UI、不做互動式編輯器、不做 ML 自動學習 whitelist。
skill/synology-agent-script/README.md: - skills-delete performs the asset-set-mandated archive flow (remote tar.gz to 08-archive/skill/, original path removed, committed, pushed) through synology-git-backend.ps1's `write` (archive upload, independent call) + `remove-commit` (original path removal and commit+push, atomic within a single remote-lock hold) actions -- see SKILL.md "skills-delete implementation note" for why write stays a separate call and what the prior three-step (write/remove/publish) design's failure gap was
skill/synology-agent-script/README.md: - skills-delete performs the asset-set-mandated archive flow (remote tar.gz to 08-archive/skill/, original path removed, committed, pushed) through synology-git-backend.ps1's `write` (archive upload, independent call) + `remove-commit` (original path removal and commit+push, atomic within a single remote-lock hold) actions -- see SKILL.md "skills-delete implementation note" for why write stays a separate call and what the prior three-step (write/remove/publish) design's failure gap was
skill/synology-agent-script/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for the current session.
skill/synology-agent-script/SKILL.md: 2. If the current task conflicts with `README.md` bullets, stop and clarify with the user before proceeding.
skill/synology-agent-script/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/synology-agent-script/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/synology-agent-script/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-agent-script.ps1` and its actions below; this SKILL.md is the entry map, not the runtime.
skill/synology-agent-script/SKILL.md: 6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
skill/synology-agent-script/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-agent-script.ps1` and its actions below; this SKILL.md is the entry map, not the runtime.
skill/synology-agent-script/SKILL.md: All actions are invoked via `synology-agent-script.ps1 -Action <name>`.
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/README.md: - `synology-git-backend.ps1` 提供 41 個契約動作（status / read / write / list / remove / move / publish / describe / rev-parse / diff-paths / find / grep / log / archive-plan / revert-and-sync / push-files / verify-published / delete-branch / write-commit / remove-commit / nas-rev-sync / nas-commit-native / sync-upload-ahead / rebase-continue / merge-ff / fetch-upstream-ref / realign-main-tree / reclaim-uploads / branch-heads / push-branch / snapshot-backup / archive-branch / bundle-branch / retire-branch / queue-hold / queue-release / sync-local-clone / record-note / stash-list / stash-show / stash-drop），寫入類動作全部帶 baseline-guard（`remove`/`remove-commit`/`nas-commit-native` 除外——刪除操作、以及直接 commit 既有 dirty 內容的操作，沒有單一「新內容」blob 可比對雜湊，語意由 SKILL.md 定義）
skill/synology-git-backend/README.md: - Header 版本、`describe` 輸出的 `version`、SKILL.md frontmatter `version` 三處必須一致；三者目前已一併收斂到 v2.36.0（v2.36.0：`record-note` 新增 `-Result FAIL:<CODE>`，失敗寫成 `FAIL:<CODE>` 列、不給時仍是 NOTE，其他值一律 ARGUMENT_INVALID 不寫列，表不可用時進 backlog 結果不變；）v2.35.0（v2.35.0：新增唯讀 `stash-list`／`stash-show` 與受保護的 `stash-drop`；`stash-show` 逐檔比對 stash（含 `stash^3` 未追蹤檔）與 NAS 工作樹、上游 tip，新內容相同或刪除型已不存在就算已存在，輸出每檔 `present` 與整份 `all_present`；`stash-drop -Ref <完整 sha>` 重新比對，只有 `all_present` 為 true 才丟，其餘 BLOCKED 不動 stash；）v2.34.0（v2.34.0：新增 `sync-local-clone`（realign → 驗證發布 sha 在 origin/master → 建 backup branch → 才 reset 本機 clone，任一步失敗不動 clone 並寫「git 排隊」表）與 `record-note`（`-Summary`／`-Detail` 寫一列 NOTE，密碼類字串先遮掉），測試 `tests/sync-local-clone-record-note.tests.ps1`；v2.33.0：git 排隊分頁加 I..M 欄，見下方 v2.33.0 條；v2.32.0：新增 git 排隊試算表（`git-queue-sheet.ps1`，見下一條）與 `queue-hold`／`queue-release` 兩個動作，測試 `tests/git-queue-sheet.tests.ps1`、`tests/self/git-queue-sheet-v2320.ps1`；v2.31.0：新增 `bundle-branch`（把 NAS 分支存成可還原驗證過的 git bundle 到 `/home/jenkins/git-bundles/<repo>/`）與 `retire-branch`（不 force、tip 必須吻合，在上游與 NAS 一起刪分支）；測試 `tests/bundle-retire.tests.ps1`；v2.30.0：新增 `snapshot-backup`（把 NAS 工作樹未 commit 的內容以暫存 index 備份成 `backup/pre-sync-<ts>` 分支並推上游驗證，`-Align` 另存 tar 後把工作樹清乾淨）與 `archive-branch`（不會 merge 的分支在 NAS 與上游改名為 `archive/<b>`，驗證後才刪舊名，內容不丟）；git-fix 不再需要原生 ssh；測試 `tests/snapshot-archive.tests.ps1`；v2.29.0：新增唯讀 `branch-heads`（列出 NAS 工作樹與上游的 `refs/heads`）與 `push-branch`（不 force，把指定分支在 NAS 與上游補成同一個 SHA，分歧、缺漏、被 secret scanner 擋都失敗且不動兩邊）；測試 `tests/branch-sync.tests.ps1`；v2.28.0：新增 `reclaim-uploads`——`push-files` 留在 NAS 主樹的自己的殘留，僅在工作副本與呼叫端本機檔逐位元相同時才還原／移除，任何一條無法證明是自己的就整批 BLOCKED 不動；測試 `tests/self/reclaim-uploads-behavior.ps1`、`tests/reclaim-uploads.tests.ps1`；v2.27.0：新增 `realign-main-tree`——分歧的 NAS 主工作樹，逐 commit 逐檔證明本地獨有 commit 的內容上游已有同一份 blob 才對齊到上游 tip，否則停下並列出差異，測試 `tests/self/realign-main-tree-behavior.ps1`、`tests/realign-main-tree.tests.ps1`；v2.26.0：帶 `-BaseCommit` 時上傳守門只看上游、不再看 `.basehash` sidecar，缺 sidecar、sidecar 過時或殘留舊 sidecar 都不再被拒，新測試 `tests/sidecar-free-upload.tests.ps1`；前一版 v2.25.0 讓 `fetch-upstream-ref` 與 `merge-ff` 取得真正的上游 tip：NAS 主工作樹落後時報 `MAIN TREE LAGS UPSTREAM`，`merge-ff` 以 HEAD 實測核對；前一版 v2.24.1 為 SPEC gate 最終修正：所有重試路徑先查狀態再動作（revert-and-sync、rebase-continue、merge-ff、delete-branch 無事可做回 ALREADY_SYNCED，detached push 與 temp-worktree 建立重試先探測），push 後探測未確認上游 tip 的發布回 PARTIAL / PUBLISHED_UNVERIFIED 而非 COMPLETED，SKILL.md 的 `-Force` 與 COMPLETED 敘述更正，新增 permission hook 呼叫形式測試；v2.24.0 為文件與死碼清理：移除只作用於舊 claude-skills repo 的 taxonomy rule engine 與 auto-skill-sync 死碼、companion 腳本退役移入 `archive/`、SKILL.md 新增 action 選擇表，各 action 行為不變；publish 的 pull 步驟自 AC5 起不再使用 `--autostash`（下列 v2.17.0／v2.18.1 為當時的歷史描述）；v2.23.0 在 `sync-upload-ahead` 發布成功後，對 FileMap 的 `local` 若是本機 clone 內該已發布路徑的工作副本且 blob 與發布 commit 相同就還原（印 `RESTORED:`），blob 不同只印 `LEFT:` 不動，發布流程不再在 clone 留下已發布檔的未提交副本，測試 `tests/self/publish-restore-local-copy.ps1`；v2.22.1 修正 `fetch-upstream-ref` 在沒有 config.json、不帶身分參數時仍先讀身分設定而失敗：local-only 判斷移到讀 config 之前，其他 action 行為不變，測試 `tests/self/fetch-upstream-ref-no-identity-config.ps1`；v2.22.0 新增 Upload guard（見下一條）；v2.21.0 新增 Upstream baseline rule（見下一條）；v2.20.0 新增 `read -Ref`：`-Action read -Ref <ref>` 讀取該 ref 已 commit 的內容並登記同一基準的 baseline，詳見下一條；v2.19.0 新增 `merge-ff`：NAS 主工作樹乾淨時，用 `git merge --ff-only` 把 NAS 側分支（裸名稱）或剛 fetch 的上游（`origin/<目前分支>`）快轉進目前分支，不 push；髒樹、detached HEAD、分支不存在、非 HEAD 後代一律拒絕；`delete-branch` 遇到上游沒有的 NAS 專屬分支時略過第二跳、仍刪本地；測試 `tests/merge-ff.tests.ps1`（live NAS 拋棄式 repo）；v2.18.1 為 `rebase-continue` 推送補強：卡住期間上游前進導致 push 被拒時，照 publish 的 pull 步驟（`pull --rebase --autostash`）整合一次再推，整合又衝突就停在 rebase 中並列出未合併檔，改好後再跑一次；已無 rebase 但有未推 commit 時直接走推送段、不需 `-Paths`；測試 `tests/rebase-continue.tests.ps1` R5／R6；v2.18.0 新增 `rebase-continue`：NAS 主工作樹停在 rebase 衝突時，先用 `write` 把衝突檔改好，再用本動作收尾；`-Paths` 必須剛好等於未合併檔清單、檔內不得殘留衝突標記，才會 `git add`＋`rebase --continue`＋依分支名 push，取代「請使用者允許原生 ssh」；測試 `tests/rebase-continue.tests.ps1`（live NAS 拋棄式 repo）；v2.17.1 為純文件：SKILL.md 新增 Bash 工具呼叫慣例——一律以 `powershell -NoProfile -File "<入口>" -Action ...` 直接呼叫入口，不用變數前綴＋`-Command "& $backend"`、不加 `export MSYS_NO_PATHCONV` 前綴，才會命中既有 `-File` allow rule，不新增任何 allow rule；測試 `tests/self/synology-git-backend-call-convention-v2171.ps1`；v2.17.0 為 publish 的 pull 步驟改成 `git pull --rebase --autostash origin <目前分支>`：peer session 的 unstaged／staged 髒檔不再造成 `cannot pull with rebase: You have unstaged changes`，多值 `branch.<n>.merge` 不再出現 `Cannot rebase onto multiple branches`；push 同樣指定分支名（含 `-SkipRebase`／staged 殘留而跳過 rebase 時，只要分支存在於 origin）；detached HEAD 或分支不在 origin 時退回不帶分支名的 `--autostash` 並印 WARNING；autostash 無法乾淨還原時保留 stash 並印 WARNING、commit 仍會推送；peer 原本已 staged 的變更經 autostash 還原後變成 unstaged（內容與刪除都保留，只是 index 狀態需重新 add）；`-SkipRebase` 不跑 pull 的行為不變；測試 `tests/publish-pull-autostash.tests.ps1`（live NAS 拋棄式 repo）；v2.16.0 新增連線參數預設身分：`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` 省略時由 `identity-defaults.ps1` 的 `Resolve-IdentityDefaults` 從 backend 自己的 `%APPDATA%\synology-git-backend\config.json`（`remoteHost`/`port`/`sshUser`/`sshKey`；環境變數 `SGB_CONFIG_PATH` 可覆寫路徑）補齊，只讀這一份檔、不讀其他資產的 config；顯式參數永遠優先；`-RemoteRoot` 永遠不從 config 補、仍須明示；config 不存在或缺欄位時報錯並點名欄位與預期路徑；測試 `tests/identity-defaults.tests.ps1`（離線）與 `tests/identity-defaults-live.tests.ps1`（live，在 NAS 的 /tmp/sgb-* 拋棄式 repo 內執行、結束即移除，NAS 不可達時 SKIP）；v2.15.0（v2.15.0 新增 opt-in `sync-upload-ahead -TempWorktree`：NAS 主工作樹有無關髒改動時改走一次性 detached worktree 發布；僅在髒檔與上傳/刪除範圍重疊時拒絕；`-SkipRebase` 在此模式無效、NAS 本地分支會落後 origin 直到下次 pull（`read`/`verify-published`/`diff-paths`/`nas-rev-sync` 在此之前看到舊內容）、dirty probe 與建 worktree 之間有 TOCTOU 視窗、與 peer 共用 `.git` 的 ref/worktree 鎖仍可能衝突；稽核寫入 `publish-tempworktree-audit.log` 或 `-AuditLogPath`；wrapper 一律傳 `-Force`；預設行為不變；v2.14.1 為 publish 大量 `-Paths` 分塊；v2.14.0 為 `remove`/`remove-commit` 順手清掉變空的父目錄、`write`/`write-commit` 上傳後驗證遠端檔案大小；v2.12.0 新增 `nas-rev-sync`/`nas-commit-native`/`sync-upload-ahead` 三個動作時 bump；v2.13.0 為 publish 已 staged 刪除／rename 舊路徑修復；v2.13.1 為 Git Bash `-RemoteRoot` 路徑被 MSYS 改寫的自動還原；v2.13.2 為 Git Bash 本機路徑參數 `/c/...` 自動轉 `C:\...`）
skill/synology-git-backend/README.md: - MEMORY `[[reference-asset-storage-path-synology-git-backend-script]]` 是本機安裝路徑的權威來源；原本記載在此的兩筆舊 MEMORY slug 經 2026-10-02 全文搜尋確認已不存在、已從 SKILL.md 的 Related MEMORY slugs 表移除（細節見 SKILL.md 同表下方附註）；呼叫慣例請見本檔下方「呼叫慣例與已知陷阱」一節
skill/synology-git-backend/README.md: - Action 選擇與阻擋處理（SPEC 第 4 節；表格與完整規則在 SKILL.md「Action selection」）：單檔更新用 `write`、單檔上傳＋提交＋發布用 `write-commit`、單路徑刪除並發布用 `remove-commit`、多檔批次發布用 `push-files`、多檔上傳 NAS 成單一 commit 用 `sync-upload-ahead`、提交遠端既有的指定路徑用 `publish -Paths`、驗證第二跳用 `verify-published`、檢查 NAS 工作樹用 `nas-rev-sync`；範圍外 dirty files 預設停止，`-IgnoreNoise` 與 `-Force` 是不同的旗標、都不是一般故障排除手段，失敗時只照結果的 `safe_next_action` 做下一步，不改用 `-Force`、盲目重試、換 action 或加寬 allow rule；呼叫端只在結果 `published: true` 且 `verified: true`、並且 `verify-published`（NAS 工作樹用 `nas-rev-sync`）通過後才可回報任務完成；後端結果的 `status: COMPLETED` 是 action status（該 action 自己的步驟做完），不是呼叫端的 completion claim：`COMPLETED` 且 `published: false` 表示什麼都沒發布（dry-run rehearsal、`merge-ff`、`write` 等），push 後探測未確認上游 tip 則回 `PARTIAL` / `PUBLISHED_UNVERIFIED`；`-Force` 只跳過三個拒絕（`.basehash` 基準檢查、`move` 目的地已存在、`archive-plan` 同日碰撞），不豁免 upload-guard
skill/synology-git-backend/README.md: - Git Bash 呼叫本工具不需要 `export MSYS_NO_PATHCONV=1`／`MSYS2_ARG_CONV_EXCL='*'` 前綴（SKILL.md「呼叫慣例」）：`-RemoteRoot` 被 MSYS 改寫時由 `Resolve-RemoteRoot` 自動還原（v2.13.1+），本機路徑參數 `-LocalFile`/`-MessageFile`/`-SshKey`/`-FileMapFile`/`-AuditLogPath` 若收到 `/c/...` 由 `Resolve-LocalPath` 自動轉成 `C:\...`（v2.13.2+）；只有 `/tmp` 開頭的 `-RemoteRoot` 要寫成 `//tmp/...`
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/README.md: - `synology-git-backend.ps1` 提供 41 個契約動作（status / read / write / list / remove / move / publish / describe / rev-parse / diff-paths / find / grep / log / archive-plan / revert-and-sync / push-files / verify-published / delete-branch / write-commit / remove-commit / nas-rev-sync / nas-commit-native / sync-upload-ahead / rebase-continue / merge-ff / fetch-upstream-ref / realign-main-tree / reclaim-uploads / branch-heads / push-branch / snapshot-backup / archive-branch / bundle-branch / retire-branch / queue-hold / queue-release / sync-local-clone / record-note / stash-list / stash-show / stash-drop），寫入類動作全部帶 baseline-guard（`remove`/`remove-commit`/`nas-commit-native` 除外——刪除操作、以及直接 commit 既有 dirty 內容的操作，沒有單一「新內容」blob 可比對雜湊，語意由 SKILL.md 定義）
skill/synology-git-backend/README.md: - Header 版本、`describe` 輸出的 `version`、SKILL.md frontmatter `version` 三處必須一致；三者目前已一併收斂到 v2.36.0（v2.36.0：`record-note` 新增 `-Result FAIL:<CODE>`，失敗寫成 `FAIL:<CODE>` 列、不給時仍是 NOTE，其他值一律 ARGUMENT_INVALID 不寫列，表不可用時進 backlog 結果不變；）v2.35.0（v2.35.0：新增唯讀 `stash-list`／`stash-show` 與受保護的 `stash-drop`；`stash-show` 逐檔比對 stash（含 `stash^3` 未追蹤檔）與 NAS 工作樹、上游 tip，新內容相同或刪除型已不存在就算已存在，輸出每檔 `present` 與整份 `all_present`；`stash-drop -Ref <完整 sha>` 重新比對，只有 `all_present` 為 true 才丟，其餘 BLOCKED 不動 stash；）v2.34.0（v2.34.0：新增 `sync-local-clone`（realign → 驗證發布 sha 在 origin/master → 建 backup branch → 才 reset 本機 clone，任一步失敗不動 clone 並寫「git 排隊」表）與 `record-note`（`-Summary`／`-Detail` 寫一列 NOTE，密碼類字串先遮掉），測試 `tests/sync-local-clone-record-note.tests.ps1`；v2.33.0：git 排隊分頁加 I..M 欄，見下方 v2.33.0 條；v2.32.0：新增 git 排隊試算表（`git-queue-sheet.ps1`，見下一條）與 `queue-hold`／`queue-release` 兩個動作，測試 `tests/git-queue-sheet.tests.ps1`、`tests/self/git-queue-sheet-v2320.ps1`；v2.31.0：新增 `bundle-branch`（把 NAS 分支存成可還原驗證過的 git bundle 到 `/home/jenkins/git-bundles/<repo>/`）與 `retire-branch`（不 force、tip 必須吻合，在上游與 NAS 一起刪分支）；測試 `tests/bundle-retire.tests.ps1`；v2.30.0：新增 `snapshot-backup`（把 NAS 工作樹未 commit 的內容以暫存 index 備份成 `backup/pre-sync-<ts>` 分支並推上游驗證，`-Align` 另存 tar 後把工作樹清乾淨）與 `archive-branch`（不會 merge 的分支在 NAS 與上游改名為 `archive/<b>`，驗證後才刪舊名，內容不丟）；git-fix 不再需要原生 ssh；測試 `tests/snapshot-archive.tests.ps1`；v2.29.0：新增唯讀 `branch-heads`（列出 NAS 工作樹與上游的 `refs/heads`）與 `push-branch`（不 force，把指定分支在 NAS 與上游補成同一個 SHA，分歧、缺漏、被 secret scanner 擋都失敗且不動兩邊）；測試 `tests/branch-sync.tests.ps1`；v2.28.0：新增 `reclaim-uploads`——`push-files` 留在 NAS 主樹的自己的殘留，僅在工作副本與呼叫端本機檔逐位元相同時才還原／移除，任何一條無法證明是自己的就整批 BLOCKED 不動；測試 `tests/self/reclaim-uploads-behavior.ps1`、`tests/reclaim-uploads.tests.ps1`；v2.27.0：新增 `realign-main-tree`——分歧的 NAS 主工作樹，逐 commit 逐檔證明本地獨有 commit 的內容上游已有同一份 blob 才對齊到上游 tip，否則停下並列出差異，測試 `tests/self/realign-main-tree-behavior.ps1`、`tests/realign-main-tree.tests.ps1`；v2.26.0：帶 `-BaseCommit` 時上傳守門只看上游、不再看 `.basehash` sidecar，缺 sidecar、sidecar 過時或殘留舊 sidecar 都不再被拒，新測試 `tests/sidecar-free-upload.tests.ps1`；前一版 v2.25.0 讓 `fetch-upstream-ref` 與 `merge-ff` 取得真正的上游 tip：NAS 主工作樹落後時報 `MAIN TREE LAGS UPSTREAM`，`merge-ff` 以 HEAD 實測核對；前一版 v2.24.1 為 SPEC gate 最終修正：所有重試路徑先查狀態再動作（revert-and-sync、rebase-continue、merge-ff、delete-branch 無事可做回 ALREADY_SYNCED，detached push 與 temp-worktree 建立重試先探測），push 後探測未確認上游 tip 的發布回 PARTIAL / PUBLISHED_UNVERIFIED 而非 COMPLETED，SKILL.md 的 `-Force` 與 COMPLETED 敘述更正，新增 permission hook 呼叫形式測試；v2.24.0 為文件與死碼清理：移除只作用於舊 claude-skills repo 的 taxonomy rule engine 與 auto-skill-sync 死碼、companion 腳本退役移入 `archive/`、SKILL.md 新增 action 選擇表，各 action 行為不變；publish 的 pull 步驟自 AC5 起不再使用 `--autostash`（下列 v2.17.0／v2.18.1 為當時的歷史描述）；v2.23.0 在 `sync-upload-ahead` 發布成功後，對 FileMap 的 `local` 若是本機 clone 內該已發布路徑的工作副本且 blob 與發布 commit 相同就還原（印 `RESTORED:`），blob 不同只印 `LEFT:` 不動，發布流程不再在 clone 留下已發布檔的未提交副本，測試 `tests/self/publish-restore-local-copy.ps1`；v2.22.1 修正 `fetch-upstream-ref` 在沒有 config.json、不帶身分參數時仍先讀身分設定而失敗：local-only 判斷移到讀 config 之前，其他 action 行為不變，測試 `tests/self/fetch-upstream-ref-no-identity-config.ps1`；v2.22.0 新增 Upload guard（見下一條）；v2.21.0 新增 Upstream baseline rule（見下一條）；v2.20.0 新增 `read -Ref`：`-Action read -Ref <ref>` 讀取該 ref 已 commit 的內容並登記同一基準的 baseline，詳見下一條；v2.19.0 新增 `merge-ff`：NAS 主工作樹乾淨時，用 `git merge --ff-only` 把 NAS 側分支（裸名稱）或剛 fetch 的上游（`origin/<目前分支>`）快轉進目前分支，不 push；髒樹、detached HEAD、分支不存在、非 HEAD 後代一律拒絕；`delete-branch` 遇到上游沒有的 NAS 專屬分支時略過第二跳、仍刪本地；測試 `tests/merge-ff.tests.ps1`（live NAS 拋棄式 repo）；v2.18.1 為 `rebase-continue` 推送補強：卡住期間上游前進導致 push 被拒時，照 publish 的 pull 步驟（`pull --rebase --autostash`）整合一次再推，整合又衝突就停在 rebase 中並列出未合併檔，改好後再跑一次；已無 rebase 但有未推 commit 時直接走推送段、不需 `-Paths`；測試 `tests/rebase-continue.tests.ps1` R5／R6；v2.18.0 新增 `rebase-continue`：NAS 主工作樹停在 rebase 衝突時，先用 `write` 把衝突檔改好，再用本動作收尾；`-Paths` 必須剛好等於未合併檔清單、檔內不得殘留衝突標記，才會 `git add`＋`rebase --continue`＋依分支名 push，取代「請使用者允許原生 ssh」；測試 `tests/rebase-continue.tests.ps1`（live NAS 拋棄式 repo）；v2.17.1 為純文件：SKILL.md 新增 Bash 工具呼叫慣例——一律以 `powershell -NoProfile -File "<入口>" -Action ...` 直接呼叫入口，不用變數前綴＋`-Command "& $backend"`、不加 `export MSYS_NO_PATHCONV` 前綴，才會命中既有 `-File` allow rule，不新增任何 allow rule；測試 `tests/self/synology-git-backend-call-convention-v2171.ps1`；v2.17.0 為 publish 的 pull 步驟改成 `git pull --rebase --autostash origin <目前分支>`：peer session 的 unstaged／staged 髒檔不再造成 `cannot pull with rebase: You have unstaged changes`，多值 `branch.<n>.merge` 不再出現 `Cannot rebase onto multiple branches`；push 同樣指定分支名（含 `-SkipRebase`／staged 殘留而跳過 rebase 時，只要分支存在於 origin）；detached HEAD 或分支不在 origin 時退回不帶分支名的 `--autostash` 並印 WARNING；autostash 無法乾淨還原時保留 stash 並印 WARNING、commit 仍會推送；peer 原本已 staged 的變更經 autostash 還原後變成 unstaged（內容與刪除都保留，只是 index 狀態需重新 add）；`-SkipRebase` 不跑 pull 的行為不變；測試 `tests/publish-pull-autostash.tests.ps1`（live NAS 拋棄式 repo）；v2.16.0 新增連線參數預設身分：`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` 省略時由 `identity-defaults.ps1` 的 `Resolve-IdentityDefaults` 從 backend 自己的 `%APPDATA%\synology-git-backend\config.json`（`remoteHost`/`port`/`sshUser`/`sshKey`；環境變數 `SGB_CONFIG_PATH` 可覆寫路徑）補齊，只讀這一份檔、不讀其他資產的 config；顯式參數永遠優先；`-RemoteRoot` 永遠不從 config 補、仍須明示；config 不存在或缺欄位時報錯並點名欄位與預期路徑；測試 `tests/identity-defaults.tests.ps1`（離線）與 `tests/identity-defaults-live.tests.ps1`（live，在 NAS 的 /tmp/sgb-* 拋棄式 repo 內執行、結束即移除，NAS 不可達時 SKIP）；v2.15.0（v2.15.0 新增 opt-in `sync-upload-ahead -TempWorktree`：NAS 主工作樹有無關髒改動時改走一次性 detached worktree 發布；僅在髒檔與上傳/刪除範圍重疊時拒絕；`-SkipRebase` 在此模式無效、NAS 本地分支會落後 origin 直到下次 pull（`read`/`verify-published`/`diff-paths`/`nas-rev-sync` 在此之前看到舊內容）、dirty probe 與建 worktree 之間有 TOCTOU 視窗、與 peer 共用 `.git` 的 ref/worktree 鎖仍可能衝突；稽核寫入 `publish-tempworktree-audit.log` 或 `-AuditLogPath`；wrapper 一律傳 `-Force`；預設行為不變；v2.14.1 為 publish 大量 `-Paths` 分塊；v2.14.0 為 `remove`/`remove-commit` 順手清掉變空的父目錄、`write`/`write-commit` 上傳後驗證遠端檔案大小；v2.12.0 新增 `nas-rev-sync`/`nas-commit-native`/`sync-upload-ahead` 三個動作時 bump；v2.13.0 為 publish 已 staged 刪除／rename 舊路徑修復；v2.13.1 為 Git Bash `-RemoteRoot` 路徑被 MSYS 改寫的自動還原；v2.13.2 為 Git Bash 本機路徑參數 `/c/...` 自動轉 `C:\...`）
skill/synology-git-backend/README.md: - MEMORY `[[reference-asset-storage-path-synology-git-backend-script]]` 是本機安裝路徑的權威來源；原本記載在此的兩筆舊 MEMORY slug 經 2026-10-02 全文搜尋確認已不存在、已從 SKILL.md 的 Related MEMORY slugs 表移除（細節見 SKILL.md 同表下方附註）；呼叫慣例請見本檔下方「呼叫慣例與已知陷阱」一節
skill/synology-git-backend/README.md: - Action 選擇與阻擋處理（SPEC 第 4 節；表格與完整規則在 SKILL.md「Action selection」）：單檔更新用 `write`、單檔上傳＋提交＋發布用 `write-commit`、單路徑刪除並發布用 `remove-commit`、多檔批次發布用 `push-files`、多檔上傳 NAS 成單一 commit 用 `sync-upload-ahead`、提交遠端既有的指定路徑用 `publish -Paths`、驗證第二跳用 `verify-published`、檢查 NAS 工作樹用 `nas-rev-sync`；範圍外 dirty files 預設停止，`-IgnoreNoise` 與 `-Force` 是不同的旗標、都不是一般故障排除手段，失敗時只照結果的 `safe_next_action` 做下一步，不改用 `-Force`、盲目重試、換 action 或加寬 allow rule；呼叫端只在結果 `published: true` 且 `verified: true`、並且 `verify-published`（NAS 工作樹用 `nas-rev-sync`）通過後才可回報任務完成；後端結果的 `status: COMPLETED` 是 action status（該 action 自己的步驟做完），不是呼叫端的 completion claim：`COMPLETED` 且 `published: false` 表示什麼都沒發布（dry-run rehearsal、`merge-ff`、`write` 等），push 後探測未確認上游 tip 則回 `PARTIAL` / `PUBLISHED_UNVERIFIED`；`-Force` 只跳過三個拒絕（`.basehash` 基準檢查、`move` 目的地已存在、`archive-plan` 同日碰撞），不豁免 upload-guard
skill/synology-git-backend/README.md: - Git Bash 呼叫本工具不需要 `export MSYS_NO_PATHCONV=1`／`MSYS2_ARG_CONV_EXCL='*'` 前綴（SKILL.md「呼叫慣例」）：`-RemoteRoot` 被 MSYS 改寫時由 `Resolve-RemoteRoot` 自動還原（v2.13.1+），本機路徑參數 `-LocalFile`/`-MessageFile`/`-SshKey`/`-FileMapFile`/`-AuditLogPath` 若收到 `/c/...` 由 `Resolve-LocalPath` 自動轉成 `C:\...`（v2.13.2+）；只有 `/tmp` 開頭的 `-RemoteRoot` 要寫成 `//tmp/...`
skill/synology-git-backend/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for the current session.
skill/synology-git-backend/SKILL.md: 2. If the current task conflicts with `README.md` bullets, stop and clarify with the user before proceeding.
skill/synology-git-backend/SKILL.md: 1. Read `README.md` -- understand the intended outcome for this session.
skill/synology-git-backend/SKILL.md: 3. Self-review against `README.md`'s goal bullets before declaring done.
skill/synology-git-backend/SKILL.md: description: PowerShell script asset -- synology-git backend for asset-storage-path. Main entry is `synology-git-backend.ps1`; SKILL.md documents capabilities.
skill/synology-git-backend/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-git-backend.ps1` and its 41 contract actions; this SKILL.md is the entry map, not the runtime.
skill/synology-git-backend/SKILL.md: This script always lives alongside this SKILL.md under `.claude\skills\synology-git-backend\`; resolve it relative to `$env:USERPROFILE` rather than hand-typing an absolute path -- that way it keeps working across machines and accounts, and across future relocations.
skill/synology-git-backend/SKILL.md: 5. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
skill/synology-git-backend/SKILL.md: description: PowerShell script asset -- synology-git backend for asset-storage-path. Main entry is `synology-git-backend.ps1`; SKILL.md documents capabilities.
skill/synology-git-backend/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-git-backend.ps1` and its 41 contract actions; this SKILL.md is the entry map, not the runtime.
skill/synology-git-backend/SKILL.md: This script always lives alongside this SKILL.md under `.claude\skills\synology-git-backend\`; resolve it relative to `$env:USERPROFILE` rather than hand-typing an absolute path -- that way it keeps working across machines and accounts, and across future relocations.
REFERENCED-FILES:
commands/auto-project-run.md
commands/close-check-rumi.md
commands/memory-consolidate.md
project/space-install/README.md
README.md
skill/auto-project-run/README.md
skill/auto-project-run/SKILL.md
skill/close-check-rumi-scan/README.md
skill/close-check-rumi-scan/SKILL.md
skill/git-fix/SKILL.md
skill/permission-lifecycle/archive/v1.1.0/README.md
skill/permission-lifecycle/archive/v1.1.0/SKILL.md
skill/permission-lifecycle/archive/v1.2.0/README.md
skill/permission-lifecycle/archive/v1.2.0/SKILL.md
skill/permission-lifecycle/archive/v1.2.1/README.md
skill/permission-lifecycle/archive/v1.2.1/SKILL.md
skill/permission-lifecycle/archive/v1.3.0/README.md
skill/permission-lifecycle/archive/v1.3.0/SKILL.md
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
CHECK-REFERENCES: exit=0 paths=11 files=28
```
exit=0















## Baseline 結果

Baseline：permission-lifecycle 開工前 run-all exit 0；run-self-tests 有 SELF-TESTS: red=5 屬既有（test-autoallow、test-data-dir、test-force-standing-auth、test-scratch-filter、test-uncheckable 讀 repo 外假路徑），非本次造成。

Label: baseline-permission-lifecycle
Recorded command: powershell -NoProfile -File C:\Users\User\.claude\agent-space-rumi\skill\permission-lifecycle\tests\self\run-all.ps1
```text
== test-add-rule.ps1
  PASS: add-rule succeeds on settings.json without permissions
  PASS: rule written to permissions.allow
  PASS: existing keys preserved
  PASS: second add is idempotent
RESULT: PASS
== test-ascii.ps1
  PASS: run-all.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-add-rule.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-ascii.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-audit-closure.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-autoallow.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-data-dir.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-deploy.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-docs.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-force-standing-auth.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-gitignore.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-layout.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-merge-content.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-project-rules.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-rule-count.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-scratch-filter.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-segments.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-uncheckable.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: _common.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: hook-pretooluse-block.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: hook-session-start.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: hook-userpromptsubmit-analysis-check.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: analyze-execution-log.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: lib-analysis.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: lib-autoallow.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: permission-lifecycle-clean.ps1: pure ASCII (0 non-ASCII bytes)
RESULT: PASS
== test-audit-closure.ps1
  PASS: leading cd segment is stripped: uncovered segment of "cd /abs/x && foo --y" is "foo --y"
  PASS: cd + covered rest has no uncovered segment
  PASS: covered command has no uncovered segment
  PASS: exact-literal export rule covers only its segment
  PASS: python -c segment open without acceptance
  PASS: accepted pattern closes the open segment
  PASS: fully covered -> ok
  PASS: window start read from watermark ts
  PASS: window start falls back to watermark date
  PASS: window keeps only the 12 post-audit entries
  PASS: no window start -> all 20 entries
  PASS: analyze exits 0
  PASS: header prints the audit window
  PASS: pre-audit batch absent from default report
  PASS: decision list section present
  PASS: rest after the leading cd counted by stem (6x, 6 variants)
  PASS: leading cd segment never reaches the decision list
  PASS: varying python -c segments aggregate by stem (6x, 6 variants)
  PASS: decision line shows an example segment
  PASS: analyze -All includes the pre-audit batch
  PASS: accept-pattern -DryRun writes nothing
  PASS: accept-pattern writes accepted-prompts.json
  PASS: accepting the same rule twice is a no-op
  PASS: exactly one accepted pattern stored
  PASS: malformed -Rule rejected
  PASS: list-accepted shows rule and reason
  PASS: four sequential accepts give four flat patterns
  PASS: accepted-prompts.json is not nested
  PASS: duplicate detected after several accepts
  PASS: list-accepted prints one line per pattern
  PASS: accept-pattern never touches settings.json
  PASS: accepted segment absent from decision list
  PASS: six entries classed [accepted]
  PASS: Get-RulelessPatterns excludes accepted entries
  PASS: Get-RulelessPatterns honours -Since
  PASS: update-watermark writes count, date and ts
  PASS: after update-watermark the old window is closed
RESULT: PASS
== test-autoallow.ps1
  PASS: allow: echo $(date)
  PASS: allow: echo `date`
  PASS: allow: S=$(cygpath C:/x); ls $S
  PASS: allow: for n in 1 2 3; do echo $n; done
  PASS: allow: while true; do ls /tmp; done
  PASS: allow: ls "$(echo /tmp)" | wc -l
  PASS: allow: echo "x $(echo y)" && ls $HOME
  PASS: allow: git status $(echo -s)
  PASS: allow: echo $(ls $(echo /tmp))
  PASS: allow: echo $((1 + 2)) $(date)
  PASS: allow: ls /tmp 2>&1 $(date)
  PASS: allow: ls $x > /dev/null
  PASS: allow: FOO=1 ls $x
  PASS: no-allow: echo $(curl http://x)
  PASS: no-allow: echo $(whoami)
  PASS: no-allow: $cmd args
  PASS: no-allow: ${cmd} args
  PASS: no-allow: ls; $(echo rm) x
  PASS: no-allow: eval "ls $x"
  PASS: no-allow: source ./x.sh
  PASS: no-allow: . ./x.sh
  PASS: no-allow: exec ls $x
  PASS: no-allow: bash -c "ls $x"
  PASS: no-allow: sh -c 'ls'
  PASS: no-allow: powershell -NoProfile -Command "ls $x"
  PASS: no-allow: for n in 1 2; do rm $n; done
  PASS: no-allow: ls $(echo a) | xargs rm
  PASS: no-allow: echo <(whoami)
  PASS: no-allow: echo $(rm -rf /tmp/x)
  PASS: no-allow: echo "$(git reset --hard)"
  PASS: no-allow: ls $x > out.txt
  PASS: no-allow: echo $(date) >> log.txt
  PASS: no-allow: PATH=/evil ls $x
  PASS: no-allow: ls $(echo a
  PASS: no-allow: cat <<EOF
  PASS: no-allow:

  PASS: no-allow: $(date)
  PASS: no-allow:

  PASS: no-allow: EOF
  PASS: no-allow: curl http://x $(date)
  PASS: no-allow: echo -Force $(date)
  PASS: hook: covered $(...) command -> allow
  PASS: hook: uncovered $(...) command -> no decision (prompt)
  PASS: hook: hard-deny unchanged
  PASS: hook: checkable command -> hook stays silent
  PASS: hook: PowerShell tool is never auto-allowed
  PASS: autoallow-log has exactly one entry per allow
  PASS: autoallow-log entry records the command
  PASS: execution-log marks the allowed entry auto=allow
  PASS: analyze reports the auto-allow count
  PASS: hook: unreadable settings -> no allow
  PASS: hook: log not writable -> no allow
RESULT: PASS
== test-data-dir.ps1
  PASS: Get-PLDataDir honours PL_DATA_DIR
  PASS: Get-PLDataDir default under USERPROFILE
  PASS: pretooluse hook defines DATA_DIR inline
  PASS: pretooluse inline default equals Get-PLDataDir
  PASS: pretooluse inline override equals Get-PLDataDir
  PASS: 7 scripts under hooks/ and script/ (found 7)
  PASS: hook-pretooluse-block.ps1: no PSScriptRoot-derived data path
  PASS: hook-session-start.ps1: no PSScriptRoot-derived data path
  PASS: hook-userpromptsubmit-analysis-check.ps1: no PSScriptRoot-derived data path
  PASS: analyze-execution-log.ps1: no PSScriptRoot-derived data path
  PASS: lib-analysis.ps1: no PSScriptRoot-derived data path
  PASS: lib-autoallow.ps1: no PSScriptRoot-derived data path
  PASS: permission-lifecycle-clean.ps1: no PSScriptRoot-derived data path
  PASS: watermark.json written under PL_DATA_DIR
  PASS: skill dir has no new or changed files after CLI run
RESULT: PASS
== test-deploy.ps1
  PASS: SessionStart hook uses skills hooks path
  PASS: UserPromptSubmit hook uses skills hooks path
  PASS: no hook command points into the data dir
  PASS: PreToolUse hook registered via skills hooks path (space-install hooks-to-ensure)
  PASS: no code files in data dir (found 0)
RESULT: PASS
== test-docs.ps1
  PASS: SKILL.md version v1.24.0
  PASS: report template has processed-this-run count
  PASS: report template has remaining-unprocessed count
  PASS: report template drops before->after rule counts
  PASS: report template drops the changes-in-total footer
  PASS: command defines what each count includes
  PASS: remaining line carries the unprocessed log entry count by class
  PASS: counting rules define unprocessed log entries as one-off + UNCHECKABLE
  PASS: log entry count is no longer prohibited
  PASS: SKILL.md C-3 has the closed decision table
  PASS: SKILL.md documents accepted prompts and their verbs
  PASS: SKILL.md documents the audit window and -All
  PASS: SKILL.md routes missing-script cases to one standing to-do
  PASS: SKILL.md verb count is 13
  PASS: no dual-copy limitation
  PASS: no union-count statement
  PASS: no parent-derived DATA_DIR statement
  PASS: no asset-storage-path lookup for the code dir
  PASS: SKILL.md documents PL_DATA_DIR
  PASS: SKILL.md documents Get-PLRuleCount
  PASS: SKILL.md notes PreToolUse registration fact
  PASS: SKILL.md has no control characters (corrupted escapes)
  PASS: README.md has no control characters (corrupted escapes)
RESULT: PASS
== test-force-standing-auth.ps1
  PASS: standing auth passes allowed case 1
  PASS: standing auth passes allowed case 2
  PASS: standing auth passes allowed case 3
  PASS: -Force still denied without keyword, case 1
  PASS: -Force still denied without keyword, case 2
  PASS: -Force still denied without keyword, case 3
  PASS: -Force still denied without keyword, case 4
  PASS: -Force still denied without keyword, case 5
  PASS: -Force still denied without keyword, case 6
  PASS: -Force still denied without keyword, case 7
  PASS: -Force still denied without keyword, case 8
  PASS: -Force still denied without keyword, case 9
  PASS: -Force still denied without keyword, case 10
  PASS: standing-auth passes are logged to whitelist-log
  PASS: one whitelist-log entry per allowed case (3)
  PASS: SKILL.md documents the standing-auth exemption
RESULT: PASS
== test-gitignore.ps1
  PASS: .gitignore lists watermark.json
  PASS: .gitignore lists rule-log.jsonl
  PASS: .gitignore lists execution-log.jsonl
  PASS: .gitignore lists deny-log.jsonl
  PASS: .gitignore lists whitelist-log.jsonl
  PASS: .gitignore lists pending-audit.json
  PASS: .gitignore lists analysis-check-state.json
  PASS: .gitignore lists analysis-reminded-x.flag
  PASS: git check-ignore watermark.json
  PASS: git check-ignore rule-log.jsonl
  PASS: git check-ignore execution-log.jsonl
  PASS: git check-ignore deny-log.jsonl
  PASS: git check-ignore whitelist-log.jsonl
  PASS: git check-ignore pending-audit.json
  PASS: git check-ignore analysis-check-state.json
  PASS: git check-ignore analysis-reminded-x.flag
  PASS: no runtime data file is tracked
RESULT: PASS
== test-layout.ps1
  PASS: no .ps1 at skill root (found 0)
  PASS: no data file watermark.json at skill root
  PASS: no data file rule-log.jsonl at skill root
  PASS: no data file execution-log.jsonl at skill root
  PASS: no data file deny-log.jsonl at skill root
  PASS: no data file whitelist-log.jsonl at skill root
  PASS: no data file pending-audit.json at skill root
  PASS: no data file analysis-check-state.json at skill root
  PASS: dir hooks exists
  PASS: dir script exists
  PASS: dir tests\self exists
  PASS: code file hooks\hook-pretooluse-block.ps1 exists
  PASS: code file hooks\hook-session-start.ps1 exists
  PASS: code file hooks\hook-userpromptsubmit-analysis-check.ps1 exists
  PASS: code file script\lib-analysis.ps1 exists
  PASS: code file script\permission-lifecycle-clean.ps1 exists
  PASS: code file script\analyze-execution-log.ps1 exists
RESULT: PASS
== test-merge-content.ps1
  PASS: git clean -X whitelist present in pretooluse hook
  PASS: Get-RuleConsolidation -Rules parameter present
  PASS: clean-project-rules action present
RESULT: PASS
== test-project-rules.ps1
  PASS: effective rules include project-level rule
  PASS: corrupt or missing project file contributes nothing and does not throw
  PASS: without project file: mytool reported as ruleless
  PASS: with project file: mytool no longer ruleless
  PASS: uncovered pattern still reported
  PASS: Get-PLProjectSettingsFiles honors PL_PROJECT_SETTINGS and drops missing files
  PASS: invalid wildcard rule is skipped, later rule still matches
  PASS: invalid wildcard rule alone does not throw
  PASS: Get-AllowRules stays user-wide only
  PASS: clean script still uses user-wide Get-AllowRules
RESULT: PASS
== test-rule-count.ps1
  PASS: Get-PLRuleCount = user-wide N (40)
  PASS: update-watermark count = N
  PASS: SessionStart snapshot count = N
  PASS: no audit flag when project-level rules exist but delta is 0
  PASS: audit flag currentCount = N (project-level not added)
RESULT: PASS
== test-scratch-filter.ps1
  PASS: Get-ExecEntries drops 18 scratch entries (kept 12 of 30)
  PASS: path clusters contain no scratch path
  PASS: non-scratch commands cluster still present
  PASS: no parent key inflated by scratch entries
  PASS: ruleless patterns contain no scratch Bash cmd
  PASS: non-scratch Bash pattern still reported
RESULT: PASS
== test-segments.ps1
  PASS: cd rule alone does not cover "cd /x; foo"
  PASS: both segments covered -> covered
  PASS: && and || split
  PASS: pipe tail uncovered -> not covered
  PASS: separator inside quotes does not split
  PASS: 2>&1 is not a separator
  PASS: heredoc body is not split
  PASS: single segment unchanged
  PASS: no rules -> not covered
  PASS: unterminated quote does not throw or split
  PASS: Split-CommandSegments returns 4 segments
RESULT: PASS
== test-uncheckable.ps1
  PASS: Bash uncheckable: cd /c/x/qa7; for n in 1 2 3; do echo $n; done
  PASS: PowerShell uncheckable: cd /c/x/qa7; for n in 1 2 3; do echo $n; done
  PASS: Bash uncheckable: grep -c $'\r' file
  PASS: PowerShell uncheckable: grep -c $'\r' file
  PASS: Bash uncheckable: echo $(date)
  PASS: PowerShell uncheckable: echo $(date)
  PASS: Bash uncheckable: echo `date`
  PASS: PowerShell uncheckable: echo `date`
  PASS: Bash uncheckable: echo "value is $foo"
  PASS: PowerShell uncheckable: echo "value is $foo"
  PASS: Bash uncheckable: while true; do sleep 1; done
  PASS: PowerShell uncheckable: while true; do sleep 1; done
  PASS: Bash uncheckable: cd /abs/path && git status
  PASS: PowerShell uncheckable: cd /abs/path && git status
  PASS: Bash uncheckable: cd /c/x; git log --oneline
  PASS: PowerShell uncheckable: cd /c/x; git log --oneline
  PASS: Bash uncheckable: echo $?
  PASS: PowerShell uncheckable: echo $?
  PASS: cd + git reason is cd-git
  PASS: Bash checkable: git status
  PASS: Bash checkable: grep -P '\r' file
  PASS: Bash checkable: grep '$foo' file
  PASS: Bash checkable: git -C /abs/path log
  PASS: Bash checkable: cd /c/some/dir; ls
  PASS: Bash checkable: cd /abs/path && mytool --run
  PASS: Bash checkable: ls; git status
  PASS: Bash checkable: cd /abs/path
  PASS: Bash checkable: powershell -NoProfile -File C:\x\y.ps1 arg
  PASS: strip "cd X;"
  PASS: strip quoted "cd X &&"
  PASS: bare cd unchanged
  PASS: non-leading cd unchanged
  PASS: PowerShell checkable: Get-ChildItem
  PASS: Edit entries are never uncheckable
  PASS: empty cmd is not uncheckable
  PASS: missing cmd is not uncheckable
  PASS: uncheckable entry count is 7 (expected 7)
  PASS: cd-git entries absent from Get-RulelessPatterns
  PASS: ordinary pattern still in Get-RulelessPatterns
  PASS: no Bash(cd ...) wildcard suggestion
  PASS: analyze exits 0
  PASS: class summary shows 7 uncheckable
  PASS: class counts sum to total (34 of 34)
  PASS: category cd-git listed
  PASS: no cd-prefix category any more
  PASS: cd-prefixed entries reach the decision list as their rest segment
  PASS: no cd segment in the decision list
  PASS: class counts unchanged with -TopN 1
  PASS: analyze exits 0 on empty log
  PASS: analyze exits 0 on missing log
RESULT: PASS
ALL: PASS
```
exit=0

Label: baseline-sas-self-tests
Recorded command: powershell -NoProfile -File C:\Users\User\.claude\agent-framework\skills\execute-item\script\run-self-tests.ps1 -AssetPath C:\Users\User\.claude\agent-space-rumi\skill\synology-agent-script
```text
GREEN archive-move-cwd-guard.ps1
GREEN archive-move-dest-config.ps1
GREEN get-config-backfills-missing-fields.ps1
RED local-readme-matches-remote-noop-confirmed.ps1: reads outside the repo ('C:\ClaudeCode\tmp\item51-merge-draft\remote-check'); a self-test only reads files committed inside the repo
RED nas-leg-msys-warning.ps1: reads outside the repo ('C:/Program'); a self-test only reads files committed inside the repo
GREEN nas-unreachable-classification.ps1
RED ps1-ascii-and-portability.ps1: reads outside the repo ('C:\\\\Users\\\\[A-Za-z0-9_'); a self-test only reads files committed inside the repo
GREEN readme-describe-manifest-actions.ps1
GREEN readme-shared-config-backend-transport.ps1
GREEN readme-skills-actions-and-delete-archive.ps1
GREEN script-version-v1-3-8.ps1
RED skill-md-seven-classifications.ps1: reads outside the repo ('C:\\\\Users\\\\[A-Za-z0-9_'); a self-test only reads files committed inside the repo
RED synology-git-backend-invariants-reverified.ps1: reads outside the repo ('C:\Users\Synology\.claude\skills\synology-git-backend'); a self-test only reads files committed inside the repo
GREEN upload-ahead-binary-safe.ps1
RED upload-ahead-publish-chain.ps1: exit code 1: FAIL: describe actions differ from the v1.3.9 list: [describe,skills-drift,skills-sync-folder,skills-add,skills-delete,skills-init,skills-show-config,memory-rea
GREEN upload-base-real-tip.ps1
GREEN upload-guard-wrapper-base-commit.ps1
GREEN wrapper-failure-record-docs.ps1
SELF-TESTS: run=18 green=12 red=6
SELF-TESTS-EXIT: 1
```
exit=1

Label: run-all
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-space-rumi/skill/permission-lifecycle/tests/self/run-all.ps1
```text
== test-add-rule.ps1
  PASS: add-rule succeeds on settings.json without permissions
  PASS: rule written to permissions.allow
  PASS: existing keys preserved
  PASS: second add is idempotent
RESULT: PASS
== test-ascii.ps1
  PASS: run-all.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-add-rule.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-ascii.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-audit-closure.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-autoallow.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-data-dir.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-delete-authorization.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-deploy.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-docs.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-force-standing-auth.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-gitignore.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-layout.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-merge-content.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-project-rules.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-rule-count.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-scratch-filter.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-segments.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-uncheckable.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: _common.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: hook-pretooluse-block.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: hook-session-start.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: hook-userpromptsubmit-analysis-check.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: analyze-execution-log.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: lib-analysis.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: lib-autoallow.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: permission-lifecycle-clean.ps1: pure ASCII (0 non-ASCII bytes)
RESULT: PASS
== test-audit-closure.ps1
  PASS: leading cd segment is stripped: uncovered segment of "cd /abs/x && foo --y" is "foo --y"
  PASS: cd + covered rest has no uncovered segment
  PASS: covered command has no uncovered segment
  PASS: exact-literal export rule covers only its segment
  PASS: python -c segment open without acceptance
  PASS: accepted pattern closes the open segment
  PASS: fully covered -> ok
  PASS: window start read from watermark ts
  PASS: window start falls back to watermark date
  PASS: window keeps only the 12 post-audit entries
  PASS: no window start -> all 20 entries
  PASS: analyze exits 0
  PASS: header prints the audit window
  PASS: pre-audit batch absent from default report
  PASS: decision list section present
  PASS: rest after the leading cd counted by stem (6x, 6 variants)
  PASS: leading cd segment never reaches the decision list
  PASS: varying python -c segments aggregate by stem (6x, 6 variants)
  PASS: decision line shows an example segment
  PASS: analyze -All includes the pre-audit batch
  PASS: accept-pattern -DryRun writes nothing
  PASS: accept-pattern writes accepted-prompts.json
  PASS: accepting the same rule twice is a no-op
  PASS: exactly one accepted pattern stored
  PASS: malformed -Rule rejected
  PASS: list-accepted shows rule and reason
  PASS: four sequential accepts give four flat patterns
  PASS: accepted-prompts.json is not nested
  PASS: duplicate detected after several accepts
  PASS: list-accepted prints one line per pattern
  PASS: accept-pattern never touches settings.json
  PASS: accepted segment absent from decision list
  PASS: six entries classed [accepted]
  PASS: Get-RulelessPatterns excludes accepted entries
  PASS: Get-RulelessPatterns honours -Since
  PASS: update-watermark writes count, date and ts
  PASS: after update-watermark the old window is closed
RESULT: PASS
== test-autoallow.ps1
  PASS: allow: echo $(date)
  PASS: allow: echo `date`
  PASS: allow: S=$(cygpath C:/x); ls $S
  PASS: allow: for n in 1 2 3; do echo $n; done
  PASS: allow: while true; do ls /tmp; done
  PASS: allow: ls "$(echo /tmp)" | wc -l
  PASS: allow: echo "x $(echo y)" && ls $HOME
  PASS: allow: git status $(echo -s)
  PASS: allow: echo $(ls $(echo /tmp))
  PASS: allow: echo $((1 + 2)) $(date)
  PASS: allow: ls /tmp 2>&1 $(date)
  PASS: allow: ls $x > /dev/null
  PASS: allow: FOO=1 ls $x
  PASS: no-allow: echo $(curl http://x)
  PASS: no-allow: echo $(whoami)
  PASS: no-allow: $cmd args
  PASS: no-allow: ${cmd} args
  PASS: no-allow: ls; $(echo rm) x
  PASS: no-allow: eval "ls $x"
  PASS: no-allow: source ./x.sh
  PASS: no-allow: . ./x.sh
  PASS: no-allow: exec ls $x
  PASS: no-allow: bash -c "ls $x"
  PASS: no-allow: sh -c 'ls'
  PASS: no-allow: powershell -NoProfile -Command "ls $x"
  PASS: no-allow: for n in 1 2; do rm $n; done
  PASS: no-allow: ls $(echo a) | xargs rm
  PASS: no-allow: echo <(whoami)
  PASS: no-allow: echo $(rm -rf /tmp/x)
  PASS: no-allow: echo "$(git reset --hard)"
  PASS: no-allow: ls $x > out.txt
  PASS: no-allow: echo $(date) >> log.txt
  PASS: no-allow: PATH=/evil ls $x
  PASS: no-allow: ls $(echo a
  PASS: no-allow: cat <<EOF
  PASS: no-allow:

  PASS: no-allow: $(date)
  PASS: no-allow:

  PASS: no-allow: EOF
  PASS: no-allow: curl http://x $(date)
  PASS: no-allow: echo -Force $(date)
  PASS: hook: covered $(...) command -> allow
  PASS: hook: uncovered $(...) command -> no decision (prompt)
  PASS: hook: hard-deny unchanged
  PASS: hook: checkable command -> hook stays silent
  PASS: hook: PowerShell tool is never auto-allowed
  PASS: autoallow-log has exactly one entry per allow
  PASS: autoallow-log entry records the command
  PASS: execution-log marks the allowed entry auto=allow
  PASS: analyze reports the auto-allow count
  PASS: hook: unreadable settings -> no allow
  PASS: hook: log not writable -> no allow
RESULT: PASS
== test-data-dir.ps1
  PASS: Get-PLDataDir honours PL_DATA_DIR
  PASS: Get-PLDataDir default under USERPROFILE
  PASS: pretooluse hook defines DATA_DIR inline
  PASS: pretooluse inline default equals Get-PLDataDir
  PASS: pretooluse inline override equals Get-PLDataDir
  PASS: 7 scripts under hooks/ and script/ (found 7)
  PASS: hook-pretooluse-block.ps1: no PSScriptRoot-derived data path
  PASS: hook-session-start.ps1: no PSScriptRoot-derived data path
  PASS: hook-userpromptsubmit-analysis-check.ps1: no PSScriptRoot-derived data path
  PASS: analyze-execution-log.ps1: no PSScriptRoot-derived data path
  PASS: lib-analysis.ps1: no PSScriptRoot-derived data path
  PASS: lib-autoallow.ps1: no PSScriptRoot-derived data path
  PASS: permission-lifecycle-clean.ps1: no PSScriptRoot-derived data path
  PASS: watermark.json written under PL_DATA_DIR
  PASS: skill dir has no new or changed files after CLI run
RESULT: PASS
== test-delete-authorization.ps1
  PASS: c1 plain skills-delete denied
  PASS: c1 quoted action denied
  PASS: c1 lower -action / upper name denied
  PASS: c1 todo-delete denied
  PASS: c1 local-file-delete denied
  PASS: c3 param -IAmSure does not authorize
  PASS: c3 param -Confirm:$false does not authorize
  PASS: c3 param -Authorized does not authorize
  PASS: c3 param -Yes does not authorize
  PASS: c3 param -Approve does not authorize
  PASS: c3 param -Force does not authorize
  PASS: c2 first use with human auth allowed
  PASS: c2 uuid recorded in delete-auth-consumed.txt
  PASS: c2 same uuid second use denied
  PASS: c2 new uuid allowed once more
  PASS: c4 AskUserQuestion answer denied
  PASS: c4 non-human origin denied
  PASS: c5 unreadable transcript denied
  PASS: c5 human message without uuid denied
  PASS: c6 git-sync-status not denied
  PASS: c6 skills-show-config not denied
  PASS: c6 quoted mention not denied
  PASS: c11 rule (c) begin/end markers present
  PASS: c11 rule (c) block has no param authorization words
  PASS: c8 SKILL.md has B-3
  PASS: c8 SKILL.md names delete-auth-consumed
  PASS: c8 SKILL.md lists delete actions
  PASS: c8 SKILL.md says one-time
  PASS: c8 SKILL.md says params/peer/AskUserQuestion do not count
  PASS: c8 SKILL.md version v1.25.0
  PASS: c9 sas SKILL.md has delete-authorization section
  PASS: c9 sas section lists actions and points to B-3
RESULT: PASS
== test-deploy.ps1
  PASS: SessionStart hook uses skills hooks path
  PASS: UserPromptSubmit hook uses skills hooks path
  PASS: no hook command points into the data dir
  PASS: PreToolUse hook registered via skills hooks path (space-install hooks-to-ensure)
  PASS: no code files in data dir (found 0)
RESULT: PASS
== test-docs.ps1
  FAIL: SKILL.md version v1.24.0
  PASS: report template has processed-this-run count
  PASS: report template has remaining-unprocessed count
  PASS: report template drops before->after rule counts
  PASS: report template drops the changes-in-total footer
  PASS: command defines what each count includes
  PASS: remaining line carries the unprocessed log entry count by class
  PASS: counting rules define unprocessed log entries as one-off + UNCHECKABLE
  PASS: log entry count is no longer prohibited
  PASS: SKILL.md C-3 has the closed decision table
  PASS: SKILL.md documents accepted prompts and their verbs
  PASS: SKILL.md documents the audit window and -All
  PASS: SKILL.md routes missing-script cases to one standing to-do
  PASS: SKILL.md verb count is 13
  PASS: no dual-copy limitation
  PASS: no union-count statement
  PASS: no parent-derived DATA_DIR statement
  PASS: no asset-storage-path lookup for the code dir
  PASS: SKILL.md documents PL_DATA_DIR
  PASS: SKILL.md documents Get-PLRuleCount
  PASS: SKILL.md notes PreToolUse registration fact
  PASS: SKILL.md has no control characters (corrupted escapes)
  PASS: README.md has no control characters (corrupted escapes)
RESULT: FAIL (1)
== test-force-standing-auth.ps1
  PASS: standing auth passes allowed case 1
  PASS: standing auth passes allowed case 2
  PASS: standing auth passes allowed case 3
  PASS: -Force still denied without keyword, case 1
  PASS: -Force still denied without keyword, case 2
  PASS: -Force still denied without keyword, case 3
  PASS: -Force still denied without keyword, case 4
  PASS: -Force still denied without keyword, case 5
  PASS: -Force still denied without keyword, case 6
  PASS: -Force still denied without keyword, case 7
  PASS: -Force still denied without keyword, case 8
  PASS: -Force still denied without keyword, case 9
  PASS: -Force still denied without keyword, case 10
  PASS: standing-auth passes are logged to whitelist-log
  PASS: one whitelist-log entry per allowed case (3)
  PASS: SKILL.md documents the standing-auth exemption
RESULT: PASS
== test-gitignore.ps1
  PASS: .gitignore lists watermark.json
  PASS: .gitignore lists rule-log.jsonl
  PASS: .gitignore lists execution-log.jsonl
  PASS: .gitignore lists deny-log.jsonl
  PASS: .gitignore lists whitelist-log.jsonl
  PASS: .gitignore lists pending-audit.json
  PASS: .gitignore lists analysis-check-state.json
  PASS: .gitignore lists analysis-reminded-x.flag
  PASS: git check-ignore watermark.json
  PASS: git check-ignore rule-log.jsonl
  PASS: git check-ignore execution-log.jsonl
  PASS: git check-ignore deny-log.jsonl
  PASS: git check-ignore whitelist-log.jsonl
  PASS: git check-ignore pending-audit.json
  PASS: git check-ignore analysis-check-state.json
  PASS: git check-ignore analysis-reminded-x.flag
  PASS: no runtime data file is tracked
RESULT: PASS
== test-layout.ps1
  PASS: no .ps1 at skill root (found 0)
  PASS: no data file watermark.json at skill root
  PASS: no data file rule-log.jsonl at skill root
  PASS: no data file execution-log.jsonl at skill root
  PASS: no data file deny-log.jsonl at skill root
  PASS: no data file whitelist-log.jsonl at skill root
  PASS: no data file pending-audit.json at skill root
  PASS: no data file analysis-check-state.json at skill root
  PASS: dir hooks exists
  PASS: dir script exists
  PASS: dir tests\self exists
  PASS: code file hooks\hook-pretooluse-block.ps1 exists
  PASS: code file hooks\hook-session-start.ps1 exists
  PASS: code file hooks\hook-userpromptsubmit-analysis-check.ps1 exists
  PASS: code file script\lib-analysis.ps1 exists
  PASS: code file script\permission-lifecycle-clean.ps1 exists
  PASS: code file script\analyze-execution-log.ps1 exists
RESULT: PASS
== test-merge-content.ps1
  PASS: git clean -X whitelist present in pretooluse hook
  PASS: Get-RuleConsolidation -Rules parameter present
  PASS: clean-project-rules action present
RESULT: PASS
== test-project-rules.ps1
  PASS: effective rules include project-level rule
  PASS: corrupt or missing project file contributes nothing and does not throw
  PASS: without project file: mytool reported as ruleless
  PASS: with project file: mytool no longer ruleless
  PASS: uncovered pattern still reported
  PASS: Get-PLProjectSettingsFiles honors PL_PROJECT_SETTINGS and drops missing files
  PASS: invalid wildcard rule is skipped, later rule still matches
  PASS: invalid wildcard rule alone does not throw
  PASS: Get-AllowRules stays user-wide only
  PASS: clean script still uses user-wide Get-AllowRules
RESULT: PASS
== test-rule-count.ps1
  PASS: Get-PLRuleCount = user-wide N (40)
  PASS: update-watermark count = N
  PASS: SessionStart snapshot count = N
  PASS: no audit flag when project-level rules exist but delta is 0
  PASS: audit flag currentCount = N (project-level not added)
RESULT: PASS
== test-scratch-filter.ps1
  PASS: Get-ExecEntries drops 18 scratch entries (kept 12 of 30)
  PASS: path clusters contain no scratch path
  PASS: non-scratch commands cluster still present
  PASS: no parent key inflated by scratch entries
  PASS: ruleless patterns contain no scratch Bash cmd
  PASS: non-scratch Bash pattern still reported
RESULT: PASS
== test-segments.ps1
  PASS: cd rule alone does not cover "cd /x; foo"
  PASS: both segments covered -> covered
  PASS: && and || split
  PASS: pipe tail uncovered -> not covered
  PASS: separator inside quotes does not split
  PASS: 2>&1 is not a separator
  PASS: heredoc body is not split
  PASS: single segment unchanged
  PASS: no rules -> not covered
  PASS: unterminated quote does not throw or split
  PASS: Split-CommandSegments returns 4 segments
RESULT: PASS
== test-uncheckable.ps1
  PASS: Bash uncheckable: cd /c/x/qa7; for n in 1 2 3; do echo $n; done
  PASS: PowerShell uncheckable: cd /c/x/qa7; for n in 1 2 3; do echo $n; done
  PASS: Bash uncheckable: grep -c $'\r' file
  PASS: PowerShell uncheckable: grep -c $'\r' file
  PASS: Bash uncheckable: echo $(date)
  PASS: PowerShell uncheckable: echo $(date)
  PASS: Bash uncheckable: echo `date`
  PASS: PowerShell uncheckable: echo `date`
  PASS: Bash uncheckable: echo "value is $foo"
  PASS: PowerShell uncheckable: echo "value is $foo"
  PASS: Bash uncheckable: while true; do sleep 1; done
  PASS: PowerShell uncheckable: while true; do sleep 1; done
  PASS: Bash uncheckable: cd /abs/path && git status
  PASS: PowerShell uncheckable: cd /abs/path && git status
  PASS: Bash uncheckable: cd /c/x; git log --oneline
  PASS: PowerShell uncheckable: cd /c/x; git log --oneline
  PASS: Bash uncheckable: echo $?
  PASS: PowerShell uncheckable: echo $?
  PASS: cd + git reason is cd-git
  PASS: Bash checkable: git status
  PASS: Bash checkable: grep -P '\r' file
  PASS: Bash checkable: grep '$foo' file
  PASS: Bash checkable: git -C /abs/path log
  PASS: Bash checkable: cd /c/some/dir; ls
  PASS: Bash checkable: cd /abs/path && mytool --run
  PASS: Bash checkable: ls; git status
  PASS: Bash checkable: cd /abs/path
  PASS: Bash checkable: powershell -NoProfile -File C:\x\y.ps1 arg
  PASS: strip "cd X;"
  PASS: strip quoted "cd X &&"
  PASS: bare cd unchanged
  PASS: non-leading cd unchanged
  PASS: PowerShell checkable: Get-ChildItem
  PASS: Edit entries are never uncheckable
  PASS: empty cmd is not uncheckable
  PASS: missing cmd is not uncheckable
  PASS: uncheckable entry count is 7 (expected 7)
  PASS: cd-git entries absent from Get-RulelessPatterns
  PASS: ordinary pattern still in Get-RulelessPatterns
  PASS: no Bash(cd ...) wildcard suggestion
  PASS: analyze exits 0
  PASS: class summary shows 7 uncheckable
  PASS: class counts sum to total (34 of 34)
  PASS: category cd-git listed
  PASS: no cd-prefix category any more
  PASS: cd-prefixed entries reach the decision list as their rest segment
  PASS: no cd segment in the decision list
  PASS: class counts unchanged with -TopN 1
  PASS: analyze exits 0 on empty log
  PASS: analyze exits 0 on missing log
RESULT: PASS
ALL: 1 test file(s) FAILED
```
exit=1

Label: test-docs
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-space-rumi/skill/permission-lifecycle/tests/self/test-docs.ps1
```text
  FAIL: SKILL.md version v1.24.0
  PASS: report template has processed-this-run count
  PASS: report template has remaining-unprocessed count
  PASS: report template drops before->after rule counts
  PASS: report template drops the changes-in-total footer
  PASS: command defines what each count includes
  PASS: remaining line carries the unprocessed log entry count by class
  PASS: counting rules define unprocessed log entries as one-off + UNCHECKABLE
  PASS: log entry count is no longer prohibited
  PASS: SKILL.md C-3 has the closed decision table
  PASS: SKILL.md documents accepted prompts and their verbs
  PASS: SKILL.md documents the audit window and -All
  PASS: SKILL.md routes missing-script cases to one standing to-do
  PASS: SKILL.md verb count is 13
  PASS: no dual-copy limitation
  PASS: no union-count statement
  PASS: no parent-derived DATA_DIR statement
  PASS: no asset-storage-path lookup for the code dir
  PASS: SKILL.md documents PL_DATA_DIR
  PASS: SKILL.md documents Get-PLRuleCount
  PASS: SKILL.md notes PreToolUse registration fact
  PASS: SKILL.md has no control characters (corrupted escapes)
  PASS: README.md has no control characters (corrupted escapes)
RESULT: FAIL (1)
```
exit=1

Label: run-all
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-space-rumi/skill/permission-lifecycle/tests/self/run-all.ps1
```text
== test-add-rule.ps1
  PASS: add-rule succeeds on settings.json without permissions
  PASS: rule written to permissions.allow
  PASS: existing keys preserved
  PASS: second add is idempotent
RESULT: PASS
== test-ascii.ps1
  PASS: run-all.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-add-rule.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-ascii.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-audit-closure.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-autoallow.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-data-dir.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-delete-authorization.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-deploy.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-docs.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-force-standing-auth.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-gitignore.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-layout.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-merge-content.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-project-rules.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-rule-count.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-scratch-filter.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-segments.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: test-uncheckable.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: _common.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: hook-pretooluse-block.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: hook-session-start.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: hook-userpromptsubmit-analysis-check.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: analyze-execution-log.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: lib-analysis.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: lib-autoallow.ps1: pure ASCII (0 non-ASCII bytes)
  PASS: permission-lifecycle-clean.ps1: pure ASCII (0 non-ASCII bytes)
RESULT: PASS
== test-audit-closure.ps1
  PASS: leading cd segment is stripped: uncovered segment of "cd /abs/x && foo --y" is "foo --y"
  PASS: cd + covered rest has no uncovered segment
  PASS: covered command has no uncovered segment
  PASS: exact-literal export rule covers only its segment
  PASS: python -c segment open without acceptance
  PASS: accepted pattern closes the open segment
  PASS: fully covered -> ok
  PASS: window start read from watermark ts
  PASS: window start falls back to watermark date
  PASS: window keeps only the 12 post-audit entries
  PASS: no window start -> all 20 entries
  PASS: analyze exits 0
  PASS: header prints the audit window
  PASS: pre-audit batch absent from default report
  PASS: decision list section present
  PASS: rest after the leading cd counted by stem (6x, 6 variants)
  PASS: leading cd segment never reaches the decision list
  PASS: varying python -c segments aggregate by stem (6x, 6 variants)
  PASS: decision line shows an example segment
  PASS: analyze -All includes the pre-audit batch
  PASS: accept-pattern -DryRun writes nothing
  PASS: accept-pattern writes accepted-prompts.json
  PASS: accepting the same rule twice is a no-op
  PASS: exactly one accepted pattern stored
  PASS: malformed -Rule rejected
  PASS: list-accepted shows rule and reason
  PASS: four sequential accepts give four flat patterns
  PASS: accepted-prompts.json is not nested
  PASS: duplicate detected after several accepts
  PASS: list-accepted prints one line per pattern
  PASS: accept-pattern never touches settings.json
  PASS: accepted segment absent from decision list
  PASS: six entries classed [accepted]
  PASS: Get-RulelessPatterns excludes accepted entries
  PASS: Get-RulelessPatterns honours -Since
  PASS: update-watermark writes count, date and ts
  PASS: after update-watermark the old window is closed
RESULT: PASS
== test-autoallow.ps1
  PASS: allow: echo $(date)
  PASS: allow: echo `date`
  PASS: allow: S=$(cygpath C:/x); ls $S
  PASS: allow: for n in 1 2 3; do echo $n; done
  PASS: allow: while true; do ls /tmp; done
  PASS: allow: ls "$(echo /tmp)" | wc -l
  PASS: allow: echo "x $(echo y)" && ls $HOME
  PASS: allow: git status $(echo -s)
  PASS: allow: echo $(ls $(echo /tmp))
  PASS: allow: echo $((1 + 2)) $(date)
  PASS: allow: ls /tmp 2>&1 $(date)
  PASS: allow: ls $x > /dev/null
  PASS: allow: FOO=1 ls $x
  PASS: no-allow: echo $(curl http://x)
  PASS: no-allow: echo $(whoami)
  PASS: no-allow: $cmd args
  PASS: no-allow: ${cmd} args
  PASS: no-allow: ls; $(echo rm) x
  PASS: no-allow: eval "ls $x"
  PASS: no-allow: source ./x.sh
  PASS: no-allow: . ./x.sh
  PASS: no-allow: exec ls $x
  PASS: no-allow: bash -c "ls $x"
  PASS: no-allow: sh -c 'ls'
  PASS: no-allow: powershell -NoProfile -Command "ls $x"
  PASS: no-allow: for n in 1 2; do rm $n; done
  PASS: no-allow: ls $(echo a) | xargs rm
  PASS: no-allow: echo <(whoami)
  PASS: no-allow: echo $(rm -rf /tmp/x)
  PASS: no-allow: echo "$(git reset --hard)"
  PASS: no-allow: ls $x > out.txt
  PASS: no-allow: echo $(date) >> log.txt
  PASS: no-allow: PATH=/evil ls $x
  PASS: no-allow: ls $(echo a
  PASS: no-allow: cat <<EOF
  PASS: no-allow:

  PASS: no-allow: $(date)
  PASS: no-allow:

  PASS: no-allow: EOF
  PASS: no-allow: curl http://x $(date)
  PASS: no-allow: echo -Force $(date)
  PASS: hook: covered $(...) command -> allow
  PASS: hook: uncovered $(...) command -> no decision (prompt)
  PASS: hook: hard-deny unchanged
  PASS: hook: checkable command -> hook stays silent
  PASS: hook: PowerShell tool is never auto-allowed
  PASS: autoallow-log has exactly one entry per allow
  PASS: autoallow-log entry records the command
  PASS: execution-log marks the allowed entry auto=allow
  PASS: analyze reports the auto-allow count
  PASS: hook: unreadable settings -> no allow
  PASS: hook: log not writable -> no allow
RESULT: PASS
== test-data-dir.ps1
  PASS: Get-PLDataDir honours PL_DATA_DIR
  PASS: Get-PLDataDir default under USERPROFILE
  PASS: pretooluse hook defines DATA_DIR inline
  PASS: pretooluse inline default equals Get-PLDataDir
  PASS: pretooluse inline override equals Get-PLDataDir
  PASS: 7 scripts under hooks/ and script/ (found 7)
  PASS: hook-pretooluse-block.ps1: no PSScriptRoot-derived data path
  PASS: hook-session-start.ps1: no PSScriptRoot-derived data path
  PASS: hook-userpromptsubmit-analysis-check.ps1: no PSScriptRoot-derived data path
  PASS: analyze-execution-log.ps1: no PSScriptRoot-derived data path
  PASS: lib-analysis.ps1: no PSScriptRoot-derived data path
  PASS: lib-autoallow.ps1: no PSScriptRoot-derived data path
  PASS: permission-lifecycle-clean.ps1: no PSScriptRoot-derived data path
  PASS: watermark.json written under PL_DATA_DIR
  PASS: skill dir has no new or changed files after CLI run
RESULT: PASS
== test-delete-authorization.ps1
  PASS: c1 plain skills-delete denied
  PASS: c1 quoted action denied
  PASS: c1 lower -action / upper name denied
  PASS: c1 todo-delete denied
  PASS: c1 local-file-delete denied
  PASS: c3 param -IAmSure does not authorize
  PASS: c3 param -Confirm:$false does not authorize
  PASS: c3 param -Authorized does not authorize
  PASS: c3 param -Yes does not authorize
  PASS: c3 param -Approve does not authorize
  PASS: c3 param -Force does not authorize
  PASS: c2 first use with human auth allowed
  PASS: c2 uuid recorded in delete-auth-consumed.txt
  PASS: c2 same uuid second use denied
  PASS: c2 new uuid allowed once more
  PASS: c4 AskUserQuestion answer denied
  PASS: c4 non-human origin denied
  PASS: c5 unreadable transcript denied
  PASS: c5 human message without uuid denied
  PASS: c6 git-sync-status not denied
  PASS: c6 skills-show-config not denied
  PASS: c6 quoted mention not denied
  PASS: c11 rule (c) begin/end markers present
  PASS: c11 rule (c) block has no param authorization words
  PASS: c8 SKILL.md has B-3
  PASS: c8 SKILL.md names delete-auth-consumed
  PASS: c8 SKILL.md lists delete actions
  PASS: c8 SKILL.md says one-time
  PASS: c8 SKILL.md says params/peer/AskUserQuestion do not count
  PASS: c8 SKILL.md version v1.25.0
  PASS: c9 sas SKILL.md has delete-authorization section
  PASS: c9 sas section lists actions and points to B-3
RESULT: PASS
== test-deploy.ps1
  PASS: SessionStart hook uses skills hooks path
  PASS: UserPromptSubmit hook uses skills hooks path
  PASS: no hook command points into the data dir
  PASS: PreToolUse hook registered via skills hooks path (space-install hooks-to-ensure)
  PASS: no code files in data dir (found 0)
RESULT: PASS
== test-docs.ps1
  PASS: SKILL.md version v1.25.0
  PASS: report template has processed-this-run count
  PASS: report template has remaining-unprocessed count
  PASS: report template drops before->after rule counts
  PASS: report template drops the changes-in-total footer
  PASS: command defines what each count includes
  PASS: remaining line carries the unprocessed log entry count by class
  PASS: counting rules define unprocessed log entries as one-off + UNCHECKABLE
  PASS: log entry count is no longer prohibited
  PASS: SKILL.md C-3 has the closed decision table
  PASS: SKILL.md documents accepted prompts and their verbs
  PASS: SKILL.md documents the audit window and -All
  PASS: SKILL.md routes missing-script cases to one standing to-do
  PASS: SKILL.md verb count is 13
  PASS: no dual-copy limitation
  PASS: no union-count statement
  PASS: no parent-derived DATA_DIR statement
  PASS: no asset-storage-path lookup for the code dir
  PASS: SKILL.md documents PL_DATA_DIR
  PASS: SKILL.md documents Get-PLRuleCount
  PASS: SKILL.md notes PreToolUse registration fact
  PASS: SKILL.md has no control characters (corrupted escapes)
  PASS: README.md has no control characters (corrupted escapes)
RESULT: PASS
== test-force-standing-auth.ps1
  PASS: standing auth passes allowed case 1
  PASS: standing auth passes allowed case 2
  PASS: standing auth passes allowed case 3
  PASS: -Force still denied without keyword, case 1
  PASS: -Force still denied without keyword, case 2
  PASS: -Force still denied without keyword, case 3
  PASS: -Force still denied without keyword, case 4
  PASS: -Force still denied without keyword, case 5
  PASS: -Force still denied without keyword, case 6
  PASS: -Force still denied without keyword, case 7
  PASS: -Force still denied without keyword, case 8
  PASS: -Force still denied without keyword, case 9
  PASS: -Force still denied without keyword, case 10
  PASS: standing-auth passes are logged to whitelist-log
  PASS: one whitelist-log entry per allowed case (3)
  PASS: SKILL.md documents the standing-auth exemption
RESULT: PASS
== test-gitignore.ps1
  PASS: .gitignore lists watermark.json
  PASS: .gitignore lists rule-log.jsonl
  PASS: .gitignore lists execution-log.jsonl
  PASS: .gitignore lists deny-log.jsonl
  PASS: .gitignore lists whitelist-log.jsonl
  PASS: .gitignore lists pending-audit.json
  PASS: .gitignore lists analysis-check-state.json
  PASS: .gitignore lists analysis-reminded-x.flag
  PASS: git check-ignore watermark.json
  PASS: git check-ignore rule-log.jsonl
  PASS: git check-ignore execution-log.jsonl
  PASS: git check-ignore deny-log.jsonl
  PASS: git check-ignore whitelist-log.jsonl
  PASS: git check-ignore pending-audit.json
  PASS: git check-ignore analysis-check-state.json
  PASS: git check-ignore analysis-reminded-x.flag
  PASS: no runtime data file is tracked
RESULT: PASS
== test-layout.ps1
  PASS: no .ps1 at skill root (found 0)
  PASS: no data file watermark.json at skill root
  PASS: no data file rule-log.jsonl at skill root
  PASS: no data file execution-log.jsonl at skill root
  PASS: no data file deny-log.jsonl at skill root
  PASS: no data file whitelist-log.jsonl at skill root
  PASS: no data file pending-audit.json at skill root
  PASS: no data file analysis-check-state.json at skill root
  PASS: dir hooks exists
  PASS: dir script exists
  PASS: dir tests\self exists
  PASS: code file hooks\hook-pretooluse-block.ps1 exists
  PASS: code file hooks\hook-session-start.ps1 exists
  PASS: code file hooks\hook-userpromptsubmit-analysis-check.ps1 exists
  PASS: code file script\lib-analysis.ps1 exists
  PASS: code file script\permission-lifecycle-clean.ps1 exists
  PASS: code file script\analyze-execution-log.ps1 exists
RESULT: PASS
== test-merge-content.ps1
  PASS: git clean -X whitelist present in pretooluse hook
  PASS: Get-RuleConsolidation -Rules parameter present
  PASS: clean-project-rules action present
RESULT: PASS
== test-project-rules.ps1
  PASS: effective rules include project-level rule
  PASS: corrupt or missing project file contributes nothing and does not throw
  PASS: without project file: mytool reported as ruleless
  PASS: with project file: mytool no longer ruleless
  PASS: uncovered pattern still reported
  PASS: Get-PLProjectSettingsFiles honors PL_PROJECT_SETTINGS and drops missing files
  PASS: invalid wildcard rule is skipped, later rule still matches
  PASS: invalid wildcard rule alone does not throw
  PASS: Get-AllowRules stays user-wide only
  PASS: clean script still uses user-wide Get-AllowRules
RESULT: PASS
== test-rule-count.ps1
  PASS: Get-PLRuleCount = user-wide N (40)
  PASS: update-watermark count = N
  PASS: SessionStart snapshot count = N
  PASS: no audit flag when project-level rules exist but delta is 0
  PASS: audit flag currentCount = N (project-level not added)
RESULT: PASS
== test-scratch-filter.ps1
  PASS: Get-ExecEntries drops 18 scratch entries (kept 12 of 30)
  PASS: path clusters contain no scratch path
  PASS: non-scratch commands cluster still present
  PASS: no parent key inflated by scratch entries
  PASS: ruleless patterns contain no scratch Bash cmd
  PASS: non-scratch Bash pattern still reported
RESULT: PASS
== test-segments.ps1
  PASS: cd rule alone does not cover "cd /x; foo"
  PASS: both segments covered -> covered
  PASS: && and || split
  PASS: pipe tail uncovered -> not covered
  PASS: separator inside quotes does not split
  PASS: 2>&1 is not a separator
  PASS: heredoc body is not split
  PASS: single segment unchanged
  PASS: no rules -> not covered
  PASS: unterminated quote does not throw or split
  PASS: Split-CommandSegments returns 4 segments
RESULT: PASS
== test-uncheckable.ps1
  PASS: Bash uncheckable: cd /c/x/qa7; for n in 1 2 3; do echo $n; done
  PASS: PowerShell uncheckable: cd /c/x/qa7; for n in 1 2 3; do echo $n; done
  PASS: Bash uncheckable: grep -c $'\r' file
  PASS: PowerShell uncheckable: grep -c $'\r' file
  PASS: Bash uncheckable: echo $(date)
  PASS: PowerShell uncheckable: echo $(date)
  PASS: Bash uncheckable: echo `date`
  PASS: PowerShell uncheckable: echo `date`
  PASS: Bash uncheckable: echo "value is $foo"
  PASS: PowerShell uncheckable: echo "value is $foo"
  PASS: Bash uncheckable: while true; do sleep 1; done
  PASS: PowerShell uncheckable: while true; do sleep 1; done
  PASS: Bash uncheckable: cd /abs/path && git status
  PASS: PowerShell uncheckable: cd /abs/path && git status
  PASS: Bash uncheckable: cd /c/x; git log --oneline
  PASS: PowerShell uncheckable: cd /c/x; git log --oneline
  PASS: Bash uncheckable: echo $?
  PASS: PowerShell uncheckable: echo $?
  PASS: cd + git reason is cd-git
  PASS: Bash checkable: git status
  PASS: Bash checkable: grep -P '\r' file
  PASS: Bash checkable: grep '$foo' file
  PASS: Bash checkable: git -C /abs/path log
  PASS: Bash checkable: cd /c/some/dir; ls
  PASS: Bash checkable: cd /abs/path && mytool --run
  PASS: Bash checkable: ls; git status
  PASS: Bash checkable: cd /abs/path
  PASS: Bash checkable: powershell -NoProfile -File C:\x\y.ps1 arg
  PASS: strip "cd X;"
  PASS: strip quoted "cd X &&"
  PASS: bare cd unchanged
  PASS: non-leading cd unchanged
  PASS: PowerShell checkable: Get-ChildItem
  PASS: Edit entries are never uncheckable
  PASS: empty cmd is not uncheckable
  PASS: missing cmd is not uncheckable
  PASS: uncheckable entry count is 7 (expected 7)
  PASS: cd-git entries absent from Get-RulelessPatterns
  PASS: ordinary pattern still in Get-RulelessPatterns
  PASS: no Bash(cd ...) wildcard suggestion
  PASS: analyze exits 0
  PASS: class summary shows 7 uncheckable
  PASS: class counts sum to total (34 of 34)
  PASS: category cd-git listed
  PASS: no cd-prefix category any more
  PASS: cd-prefixed entries reach the decision list as their rest segment
  PASS: no cd segment in the decision list
  PASS: class counts unchanged with -TopN 1
  PASS: analyze exits 0 on empty log
  PASS: analyze exits 0 on missing log
RESULT: PASS
ALL: PASS
```
exit=0

Label: test-docs
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-space-rumi/skill/permission-lifecycle/tests/self/test-docs.ps1
```text
  PASS: SKILL.md version v1.25.0
  PASS: report template has processed-this-run count
  PASS: report template has remaining-unprocessed count
  PASS: report template drops before->after rule counts
  PASS: report template drops the changes-in-total footer
  PASS: command defines what each count includes
  PASS: remaining line carries the unprocessed log entry count by class
  PASS: counting rules define unprocessed log entries as one-off + UNCHECKABLE
  PASS: log entry count is no longer prohibited
  PASS: SKILL.md C-3 has the closed decision table
  PASS: SKILL.md documents accepted prompts and their verbs
  PASS: SKILL.md documents the audit window and -All
  PASS: SKILL.md routes missing-script cases to one standing to-do
  PASS: SKILL.md verb count is 13
  PASS: no dual-copy limitation
  PASS: no union-count statement
  PASS: no parent-derived DATA_DIR statement
  PASS: no asset-storage-path lookup for the code dir
  PASS: SKILL.md documents PL_DATA_DIR
  PASS: SKILL.md documents Get-PLRuleCount
  PASS: SKILL.md notes PreToolUse registration fact
  PASS: SKILL.md has no control characters (corrupted escapes)
  PASS: README.md has no control characters (corrupted escapes)
RESULT: PASS
```
exit=0

Label: ascii-check
Recorded command: bash -c grep -P '[\x80-\xff]' permission-lifecycle/hooks/hook-pretooluse-block.ps1 permission-lifecycle/tests/self/test-delete-authorization.ps1; echo ascii-clean-rc-$?
```text
ascii-clean-rc-1
```
exit=0

Label: after-sas-self-tests
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-framework/skills/execute-item/script/run-self-tests.ps1 -AssetPath C:/Users/User/.claude/agent-space-rumi/skill/synology-agent-script
```text
GREEN archive-move-cwd-guard.ps1
GREEN archive-move-dest-config.ps1
GREEN get-config-backfills-missing-fields.ps1
RED local-readme-matches-remote-noop-confirmed.ps1: reads outside the repo ('C:\ClaudeCode\tmp\item51-merge-draft\remote-check'); a self-test only reads files committed inside the repo
RED nas-leg-msys-warning.ps1: reads outside the repo ('C:/Program'); a self-test only reads files committed inside the repo
GREEN nas-unreachable-classification.ps1
RED ps1-ascii-and-portability.ps1: reads outside the repo ('C:\\\\Users\\\\[A-Za-z0-9_'); a self-test only reads files committed inside the repo
GREEN readme-describe-manifest-actions.ps1
GREEN readme-shared-config-backend-transport.ps1
GREEN readme-skills-actions-and-delete-archive.ps1
RED script-version-v1-3-8.ps1: exit code 1: [FAIL] 1 issue(s):
RED skill-md-seven-classifications.ps1: reads outside the repo ('C:\\\\Users\\\\[A-Za-z0-9_'); a self-test only reads files committed inside the repo
RED synology-git-backend-invariants-reverified.ps1: reads outside the repo ('C:\Users\Synology\.claude\skills\synology-git-backend'); a self-test only reads files committed inside the repo
RED upload-ahead-binary-safe.ps1: exit code 1: FAIL: SKILL.md frontmatter version is not v1.7.1 or later
RED upload-ahead-publish-chain.ps1: exit code 1: FAIL: describe actions differ from the v1.3.9 list: [describe,skills-drift,skills-sync-folder,skills-add,skills-delete,skills-init,skills-show-config,memory-rea
GREEN upload-base-real-tip.ps1
GREEN upload-guard-wrapper-base-commit.ps1
RED wrapper-failure-record-docs.ps1: exit code 1: FAIL: SKILL.md frontmatter version is not v1.8.0
SELF-TESTS: run=18 green=9 red=9
SELF-TESTS-EXIT: 1
```
exit=1

Label: after-sas-self-tests-2
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-framework/skills/execute-item/script/run-self-tests.ps1 -AssetPath C:/Users/User/.claude/agent-space-rumi/skill/synology-agent-script
```text
GREEN archive-move-cwd-guard.ps1
GREEN archive-move-dest-config.ps1
GREEN get-config-backfills-missing-fields.ps1
RED local-readme-matches-remote-noop-confirmed.ps1: reads outside the repo ('C:\ClaudeCode\tmp\item51-merge-draft\remote-check'); a self-test only reads files committed inside the repo
RED nas-leg-msys-warning.ps1: reads outside the repo ('C:/Program'); a self-test only reads files committed inside the repo
GREEN nas-unreachable-classification.ps1
RED ps1-ascii-and-portability.ps1: reads outside the repo ('C:\\\\Users\\\\[A-Za-z0-9_'); a self-test only reads files committed inside the repo
GREEN readme-describe-manifest-actions.ps1
GREEN readme-shared-config-backend-transport.ps1
GREEN readme-skills-actions-and-delete-archive.ps1
GREEN script-version-v1-3-8.ps1
RED skill-md-seven-classifications.ps1: reads outside the repo ('C:\\\\Users\\\\[A-Za-z0-9_'); a self-test only reads files committed inside the repo
RED synology-git-backend-invariants-reverified.ps1: reads outside the repo ('C:\Users\Synology\.claude\skills\synology-git-backend'); a self-test only reads files committed inside the repo
GREEN upload-ahead-binary-safe.ps1
RED upload-ahead-publish-chain.ps1: exit code 1: FAIL: describe actions differ from the v1.3.9 list: [describe,skills-drift,skills-sync-folder,skills-add,skills-delete,skills-init,skills-show-config,memory-rea
GREEN upload-base-real-tip.ps1
GREEN upload-guard-wrapper-base-commit.ps1
GREEN wrapper-failure-record-docs.ps1
SELF-TESTS: run=18 green=12 red=6
SELF-TESTS-EXIT: 1
```
exit=1

Label: check-references
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-framework/skills/project-run/script/check-references.ps1 -RepoRoot C:/Users/User/.claude/agent-space-rumi -Paths skill/permission-lifecycle/hooks/hook-pretooluse-block.ps1,skill/synology-agent-script/SKILL.md
```text
commands/auto-project-run.md: 3. 專案所維護的 asset 的 `README.md`／`SKILL.md`（以及其 command 檔）。
commands/auto-project-run.md: - 由沒參與本輪改動、唯讀的 fresh subagent 回答，只給位置（simply-check 的 `SKILL.md`、targets、sources），不給說明；一個 subagent 可一次答多個 item，每個 item 一行答案。主 session 不自己回答，答案行原樣帶到 review-8。
commands/auto-project-run.md: 跑 `python3 skill/auto-project-run/script/list_runnable.py <專案根目錄> [--base <資料夾>]`，它依共用「item 內的交接段」的定義逐項判定（輸出格式見 `skill/auto-project-run/SKILL.md`）。處理過的 item 會因封存或新增 `- [ ]` 待裁決而不再列入。`RUNNABLE-COUNT 0` 就跳到 run-8。輸出最後一行 `NEXT:` 直接寫出下一步：有可跑的 item 時是排在最前面的 `RUNNABLE` 路徑，沒有時是 `run-8`；照這一行接著做就是下一步（2026-10-30 使用者裁示「先改機制／提案 1 照你說的方式修改」，原文見 `skill/auto-project-run/USER-PROMPT.md`）。
commands/memory-consolidate.md: | SKILL | 描述「做某件事該怎麼做／要避開什麼」，且有對應的現有 SKILL（掃 `~/.claude/skills/*/SKILL.md` 與 agent-space-rumi、agent-framework 的 `skill/`） | 併入該 SKILL 的 SKILL.md；慣例見 `asset-set` SKILL（規則放 SKILL.md、累積的踩雷放 wiki） |
skill/permission-lifecycle/README.md: - Destructive whitelist 是硬編碼陣列（v1.7.0），要新增條目請改 `hook-pretooluse-block.ps1` 頂端 `$Whitelist` 並走 asset-governance workflow bump minor；不做動態 UI、不做互動式編輯器。
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
skill/permission-lifecycle/README.md: - 完整 hook 邏輯、I/O 契約、CLI 參數判準、目錄結構、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/SKILL.md: `hook-pretooluse-block.ps1` hard-denies these before permission evaluation as a backstop, but Claude itself should proactively avoid them rather than relying on the hook to catch the problem.
skill/permission-lifecycle/SKILL.md: Rule (c) of `hook-pretooluse-block.ps1` hard-denies `-Action skills-delete`, `-Action todo-delete` and `-Action local-file-delete` (the list lives in the hook; the last two are registered ahead of their implementation) unless the latest human-typed chat message contains the authorization keyword (more than 5 characters) and carries a `uuid` not yet spent.
skill/permission-lifecycle/SKILL.md: **Decision order** (hardcoded into the `$Whitelist` array at the top of `hook-pretooluse-block.ps1`):
skill/permission-lifecycle/SKILL.md: > **v1.17.0**: the `git-clean-gitignored-only` whitelist entry is present in `hooks/hook-pretooluse-block.ps1` (it had been dropped in v1.14.0 together with the `git clean -f` hard-deny rule, but the copy that was merged in v1.17.0 still carried it). With `git clean -f` no longer hard-denied it is effectively inert; it is kept only so the merge loses no content.
skill/permission-lifecycle/SKILL.md: 1. Append a new hashtable (Pattern + Reason) to the `$Whitelist` array at the top of `hook-pretooluse-block.ps1`
skill/permission-lifecycle/SKILL.md: `hook-pretooluse-block.ps1` logs every Bash/PowerShell request into `execution-log.jsonl`.
skill/permission-lifecycle/SKILL.md:    Criteria: if a given `whitelistReason` fires far more often than the user actually performs that kind of operation (e.g. `scratchpad-cleanup` fires hundreds of times a week but actual scratchpad cleanup is rare) -> the Pattern may be over-permissive and needs tightening back in `hook-pretooluse-block.ps1`'s `$Whitelist`; or if the `subject` field shows commands that don't match the seed entry's intent -> tighten that Pattern directly. After tightening, go through the asset-governance workflow to bump the minor version.
skill/permission-lifecycle/SKILL.md: ### Hook 2 -- `hook-pretooluse-block.ps1`
skill/permission-lifecycle/SKILL.md: | **File location** | `<permission-lifecycle-hook-script>\hooks\hook-pretooluse-block.ps1` |
skill/permission-lifecycle/SKILL.md:    - `hooks\hook-pretooluse-block.ps1`
skill/permission-lifecycle/SKILL.md:            { "type": "command", "command": "powershell -NoProfile -ExecutionPolicy Bypass -File \"<permission-lifecycle-hook-script>\\hooks\\hook-pretooluse-block.ps1\"" }
skill/permission-lifecycle/SKILL.md:   powershell -NoProfile -ExecutionPolicy Bypass -File "<permission-lifecycle-hook-script>\hooks\hook-pretooluse-block.ps1"
skill/permission-lifecycle/SKILL.md:   powershell -NoProfile -ExecutionPolicy Bypass -File "<permission-lifecycle-hook-script>\hooks\hook-pretooluse-block.ps1"
skill/permission-lifecycle/SKILL.md: - **PreToolUse registration is a deployment fact, not guaranteed by this skill**: if `hook-pretooluse-block.ps1` is not registered in `settings.json`, neither the hard-deny backstop nor `execution-log.jsonl` / `deny-log.jsonl` / `whitelist-log.jsonl` writes happen. Check the `hooks` block after install.
skill/permission-lifecycle/SKILL.md: - **The destructive whitelist is a hardcoded array, with no dynamic extension mechanism** (v1.7.0): adding a whitelist entry requires editing the `$Whitelist` array at the top of `hook-pretooluse-block.ps1` and going through the asset-governance workflow to bump the minor version; this SKILL explicitly **does not** provide a dynamic UI, an interactive editor, or ML-based automatic whitelist learning.
skill/permission-lifecycle/archive/v1.1.0/README.md:   ├── hook-pretooluse-block.ps1         ← PreToolUse 攔截 hook
skill/permission-lifecycle/archive/v1.1.0/README.md: 2. 依 SKILL.md 的「C. 稽核流程」步驟執行
skill/permission-lifecycle/archive/v1.1.0/SKILL.md:    - `PreToolUse` → `hook-pretooluse-block.ps1`
skill/permission-lifecycle/archive/v1.1.0/SKILL.md:    - `hook-pretooluse-block.ps1`
skill/permission-lifecycle/archive/v1.1.0/SKILL.md: - `PreToolUse` → `hook-pretooluse-block.ps1`
skill/permission-lifecycle/archive/v1.1.0/SKILL.md: - `hook-pretooluse-block.ps1`：攔截危險操作 + 記錄執行 log
skill/permission-lifecycle/archive/v1.2.0/README.md:   ├── hook-pretooluse-block.ps1                ← PreToolUse hook（hard-deny + 記 log）
skill/permission-lifecycle/archive/v1.2.0/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.2.0/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.2.0/SKILL.md: `hook-pretooluse-block.ps1` 會在權限評估前硬 deny 作為保底，但 Claude 自己應主動迴避，不要依賴 hook 來發現問題。
skill/permission-lifecycle/archive/v1.2.0/SKILL.md: `hook-pretooluse-block.ps1` 把每次 Bash/PowerShell 請求記到 `execution-log.jsonl`。
skill/permission-lifecycle/archive/v1.2.0/SKILL.md: ### Hook 2 — `hook-pretooluse-block.ps1`
skill/permission-lifecycle/archive/v1.2.0/SKILL.md: | **檔案位置** | `C:\ClaudeCode\work-script\permission-lifecycle\hook-pretooluse-block.ps1` |
skill/permission-lifecycle/archive/v1.2.0/SKILL.md:    - `hook-pretooluse-block.ps1`
skill/permission-lifecycle/archive/v1.2.0/SKILL.md:          { "type": "command", "command": "powershell -NoProfile -ExecutionPolicy Bypass -File \"C:\\ClaudeCode\\work-script\\permission-lifecycle\\hook-pretooluse-block.ps1\"" }
skill/permission-lifecycle/archive/v1.2.0/SKILL.md:   powershell -NoProfile -ExecutionPolicy Bypass -File "C:\ClaudeCode\work-script\permission-lifecycle\hook-pretooluse-block.ps1"
skill/permission-lifecycle/archive/v1.2.1/README.md:   ├── hook-pretooluse-block.ps1                ← PreToolUse hook（hard-deny + 記 log）
skill/permission-lifecycle/archive/v1.2.1/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.2.1/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.2.1/SKILL.md: `hook-pretooluse-block.ps1` 會在權限評估前硬 deny 作為保底，但 Claude 自己應主動迴避，不要依賴 hook 來發現問題。
skill/permission-lifecycle/archive/v1.2.1/SKILL.md: `hook-pretooluse-block.ps1` 把每次 Bash/PowerShell 請求記到 `execution-log.jsonl`。
skill/permission-lifecycle/archive/v1.2.1/SKILL.md: ### Hook 2 — `hook-pretooluse-block.ps1`
skill/permission-lifecycle/archive/v1.2.1/SKILL.md: | **檔案位置** | `C:\ClaudeCode\work-script\permission-lifecycle\hook-pretooluse-block.ps1` |
skill/permission-lifecycle/archive/v1.2.1/SKILL.md:    - `hook-pretooluse-block.ps1`
skill/permission-lifecycle/archive/v1.2.1/SKILL.md:          { "type": "command", "command": "powershell -NoProfile -ExecutionPolicy Bypass -File \"C:\\ClaudeCode\\work-script\\permission-lifecycle\\hook-pretooluse-block.ps1\"" }
skill/permission-lifecycle/archive/v1.2.1/SKILL.md:   powershell -NoProfile -ExecutionPolicy Bypass -File "C:\ClaudeCode\work-script\permission-lifecycle\hook-pretooluse-block.ps1"
skill/permission-lifecycle/archive/v1.3.0/README.md:   ├── hook-pretooluse-block.ps1                ← PreToolUse hook（hard-deny + 記 log）
skill/permission-lifecycle/archive/v1.3.0/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.3.0/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.3.0/SKILL.md: `hook-pretooluse-block.ps1` 會在權限評估前硬 deny 作為保底，但 Claude 自己應主動迴避，不要依賴 hook 來發現問題。
skill/permission-lifecycle/archive/v1.3.0/SKILL.md: `hook-pretooluse-block.ps1` 把每次 Bash/PowerShell 請求記到 `execution-log.jsonl`。
skill/permission-lifecycle/archive/v1.3.0/SKILL.md: ### Hook 2 — `hook-pretooluse-block.ps1`
skill/permission-lifecycle/archive/v1.3.0/SKILL.md: | **檔案位置** | `C:\ClaudeCode\work-script\permission-lifecycle\hook-pretooluse-block.ps1` |
skill/permission-lifecycle/archive/v1.3.0/SKILL.md:    - `hook-pretooluse-block.ps1`
skill/permission-lifecycle/archive/v1.3.0/SKILL.md:          { "type": "command", "command": "powershell -NoProfile -ExecutionPolicy Bypass -File \"C:\\ClaudeCode\\work-script\\permission-lifecycle\\hook-pretooluse-block.ps1\"" }
skill/permission-lifecycle/archive/v1.3.0/SKILL.md:   powershell -NoProfile -ExecutionPolicy Bypass -File "C:\ClaudeCode\work-script\permission-lifecycle\hook-pretooluse-block.ps1"
skill/permission-lifecycle/archive/v1.6.2/README.md:   ├── hook-pretooluse-block.ps1                ← PreToolUse hook（hard-deny + 記 log）
skill/permission-lifecycle/archive/v1.6.2/README.md: > v1.6.0 起原「Script Gateway」子系統（把重複操作包成 script）遷出至 [[asset-governance]] create-flow——那才是資產化的自然發生地。SKILL.md §A 保留為 pointer。
skill/permission-lifecycle/archive/v1.6.2/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.6.2/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.6.2/SKILL.md: `hook-pretooluse-block.ps1` 會在權限評估前硬 deny 作為保底，但 Claude 自己應主動迴避，不要依賴 hook 來發現問題。
skill/permission-lifecycle/archive/v1.6.2/SKILL.md: `hook-pretooluse-block.ps1` 把每次 Bash/PowerShell 請求記到 `execution-log.jsonl`。
skill/permission-lifecycle/archive/v1.6.2/SKILL.md: ### Hook 2 — `hook-pretooluse-block.ps1`
skill/permission-lifecycle/archive/v1.6.2/SKILL.md: | **檔案位置** | `<permission-lifecycle-hook-script>\hook-pretooluse-block.ps1` |
skill/permission-lifecycle/archive/v1.6.2/SKILL.md:    - `hook-pretooluse-block.ps1`
skill/permission-lifecycle/archive/v1.6.2/SKILL.md:            { "type": "command", "command": "powershell -NoProfile -ExecutionPolicy Bypass -File \"<permission-lifecycle-hook-script>\\hook-pretooluse-block.ps1\"" }
skill/permission-lifecycle/archive/v1.6.2/SKILL.md:   powershell -NoProfile -ExecutionPolicy Bypass -File "<permission-lifecycle-hook-script>\hook-pretooluse-block.ps1"
skill/permission-lifecycle/archive/v1.7.0/README.md:   ├── hook-pretooluse-block.ps1                ← PreToolUse hook（hard-deny + whitelist 放行 + 記 log）
skill/permission-lifecycle/archive/v1.7.0/README.md: - **Destructive whitelist 是硬編碼陣列**（v1.7.0），要新增條目請改 `hook-pretooluse-block.ps1` 頂端 `$Whitelist` 並走 asset-governance workflow bump minor；不做動態 UI、不做互動式編輯器。
skill/permission-lifecycle/archive/v1.7.0/README.md: > v1.6.0 起原「Script Gateway」子系統（把重複操作包成 script）遷出至 [[asset-governance]] create-flow——那才是資產化的自然發生地。SKILL.md §A 保留為 pointer。
skill/permission-lifecycle/archive/v1.7.0/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.7.0/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.7.0/SKILL.md: `hook-pretooluse-block.ps1` 會在權限評估前硬 deny 作為保底，但 Claude 自己應主動迴避，不要依賴 hook 來發現問題。
skill/permission-lifecycle/archive/v1.7.0/SKILL.md: **判斷順序**（hook 硬編碼於 `hook-pretooluse-block.ps1` 頂端 `$Whitelist` 陣列）：
skill/permission-lifecycle/archive/v1.7.0/SKILL.md: 1. 在 `hook-pretooluse-block.ps1` 頂端 `$Whitelist` 陣列 append 新 hashtable（Pattern + Reason）
skill/permission-lifecycle/archive/v1.7.0/SKILL.md: `hook-pretooluse-block.ps1` 把每次 Bash/PowerShell 請求記到 `execution-log.jsonl`。
skill/permission-lifecycle/archive/v1.7.0/SKILL.md:    判準：若某條 `whitelistReason` 出現頻率遠高於使用者實際做該類操作的頻率（例：`scratchpad-cleanup` 一週上百次但實際 scratchpad 清理不常）→ Pattern 可能誤放行、需回 `hook-pretooluse-block.ps1` `$Whitelist` 收緊；或 `subject` 欄位看到不符合種子條目意圖的命令 → 直接收緊該條 Pattern。收緊完走本 workflow bump minor。
skill/permission-lifecycle/archive/v1.7.0/SKILL.md: ### Hook 2 — `hook-pretooluse-block.ps1`
skill/permission-lifecycle/archive/v1.7.0/SKILL.md: | **檔案位置** | `<permission-lifecycle-hook-script>\hook-pretooluse-block.ps1` |
skill/permission-lifecycle/archive/v1.7.0/SKILL.md:    - `hook-pretooluse-block.ps1`
skill/permission-lifecycle/archive/v1.7.0/SKILL.md:            { "type": "command", "command": "powershell -NoProfile -ExecutionPolicy Bypass -File \"<permission-lifecycle-hook-script>\\hook-pretooluse-block.ps1\"" }
skill/permission-lifecycle/archive/v1.7.0/SKILL.md:   powershell -NoProfile -ExecutionPolicy Bypass -File "<permission-lifecycle-hook-script>\hook-pretooluse-block.ps1"
skill/permission-lifecycle/archive/v1.7.0/SKILL.md:   powershell -NoProfile -ExecutionPolicy Bypass -File "<permission-lifecycle-hook-script>\hook-pretooluse-block.ps1"
skill/permission-lifecycle/archive/v1.7.0/SKILL.md: - **Destructive whitelist 是硬編碼陣列，不做動態擴充**（v1.7.0）：新增 whitelist 條目要改 `hook-pretooluse-block.ps1` 頂端 `$Whitelist` 陣列並走 asset-governance workflow bump minor；本 SKILL 明確**不做**動態 UI、不做互動式編輯器、不做 ML 自動學習 whitelist。
skill/synology-agent-script/README.md: - skills-delete performs the asset-set-mandated archive flow (remote tar.gz to 08-archive/skill/, original path removed, committed, pushed) through synology-git-backend.ps1's `write` (archive upload, independent call) + `remove-commit` (original path removal and commit+push, atomic within a single remote-lock hold) actions -- see SKILL.md "skills-delete implementation note" for why write stays a separate call and what the prior three-step (write/remove/publish) design's failure gap was
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/README.md: - `synology-git-backend.ps1` 提供 41 個契約動作（status / read / write / list / remove / move / publish / describe / rev-parse / diff-paths / find / grep / log / archive-plan / revert-and-sync / push-files / verify-published / delete-branch / write-commit / remove-commit / nas-rev-sync / nas-commit-native / sync-upload-ahead / rebase-continue / merge-ff / fetch-upstream-ref / realign-main-tree / reclaim-uploads / branch-heads / push-branch / snapshot-backup / archive-branch / bundle-branch / retire-branch / queue-hold / queue-release / sync-local-clone / record-note / stash-list / stash-show / stash-drop），寫入類動作全部帶 baseline-guard（`remove`/`remove-commit`/`nas-commit-native` 除外——刪除操作、以及直接 commit 既有 dirty 內容的操作，沒有單一「新內容」blob 可比對雜湊，語意由 SKILL.md 定義）
skill/synology-git-backend/README.md: - Header 版本、`describe` 輸出的 `version`、SKILL.md frontmatter `version` 三處必須一致；三者目前已一併收斂到 v2.36.0（v2.36.0：`record-note` 新增 `-Result FAIL:<CODE>`，失敗寫成 `FAIL:<CODE>` 列、不給時仍是 NOTE，其他值一律 ARGUMENT_INVALID 不寫列，表不可用時進 backlog 結果不變；）v2.35.0（v2.35.0：新增唯讀 `stash-list`／`stash-show` 與受保護的 `stash-drop`；`stash-show` 逐檔比對 stash（含 `stash^3` 未追蹤檔）與 NAS 工作樹、上游 tip，新內容相同或刪除型已不存在就算已存在，輸出每檔 `present` 與整份 `all_present`；`stash-drop -Ref <完整 sha>` 重新比對，只有 `all_present` 為 true 才丟，其餘 BLOCKED 不動 stash；）v2.34.0（v2.34.0：新增 `sync-local-clone`（realign → 驗證發布 sha 在 origin/master → 建 backup branch → 才 reset 本機 clone，任一步失敗不動 clone 並寫「git 排隊」表）與 `record-note`（`-Summary`／`-Detail` 寫一列 NOTE，密碼類字串先遮掉），測試 `tests/sync-local-clone-record-note.tests.ps1`；v2.33.0：git 排隊分頁加 I..M 欄，見下方 v2.33.0 條；v2.32.0：新增 git 排隊試算表（`git-queue-sheet.ps1`，見下一條）與 `queue-hold`／`queue-release` 兩個動作，測試 `tests/git-queue-sheet.tests.ps1`、`tests/self/git-queue-sheet-v2320.ps1`；v2.31.0：新增 `bundle-branch`（把 NAS 分支存成可還原驗證過的 git bundle 到 `/home/jenkins/git-bundles/<repo>/`）與 `retire-branch`（不 force、tip 必須吻合，在上游與 NAS 一起刪分支）；測試 `tests/bundle-retire.tests.ps1`；v2.30.0：新增 `snapshot-backup`（把 NAS 工作樹未 commit 的內容以暫存 index 備份成 `backup/pre-sync-<ts>` 分支並推上游驗證，`-Align` 另存 tar 後把工作樹清乾淨）與 `archive-branch`（不會 merge 的分支在 NAS 與上游改名為 `archive/<b>`，驗證後才刪舊名，內容不丟）；git-fix 不再需要原生 ssh；測試 `tests/snapshot-archive.tests.ps1`；v2.29.0：新增唯讀 `branch-heads`（列出 NAS 工作樹與上游的 `refs/heads`）與 `push-branch`（不 force，把指定分支在 NAS 與上游補成同一個 SHA，分歧、缺漏、被 secret scanner 擋都失敗且不動兩邊）；測試 `tests/branch-sync.tests.ps1`；v2.28.0：新增 `reclaim-uploads`——`push-files` 留在 NAS 主樹的自己的殘留，僅在工作副本與呼叫端本機檔逐位元相同時才還原／移除，任何一條無法證明是自己的就整批 BLOCKED 不動；測試 `tests/self/reclaim-uploads-behavior.ps1`、`tests/reclaim-uploads.tests.ps1`；v2.27.0：新增 `realign-main-tree`——分歧的 NAS 主工作樹，逐 commit 逐檔證明本地獨有 commit 的內容上游已有同一份 blob 才對齊到上游 tip，否則停下並列出差異，測試 `tests/self/realign-main-tree-behavior.ps1`、`tests/realign-main-tree.tests.ps1`；v2.26.0：帶 `-BaseCommit` 時上傳守門只看上游、不再看 `.basehash` sidecar，缺 sidecar、sidecar 過時或殘留舊 sidecar 都不再被拒，新測試 `tests/sidecar-free-upload.tests.ps1`；前一版 v2.25.0 讓 `fetch-upstream-ref` 與 `merge-ff` 取得真正的上游 tip：NAS 主工作樹落後時報 `MAIN TREE LAGS UPSTREAM`，`merge-ff` 以 HEAD 實測核對；前一版 v2.24.1 為 SPEC gate 最終修正：所有重試路徑先查狀態再動作（revert-and-sync、rebase-continue、merge-ff、delete-branch 無事可做回 ALREADY_SYNCED，detached push 與 temp-worktree 建立重試先探測），push 後探測未確認上游 tip 的發布回 PARTIAL / PUBLISHED_UNVERIFIED 而非 COMPLETED，SKILL.md 的 `-Force` 與 COMPLETED 敘述更正，新增 permission hook 呼叫形式測試；v2.24.0 為文件與死碼清理：移除只作用於舊 claude-skills repo 的 taxonomy rule engine 與 auto-skill-sync 死碼、companion 腳本退役移入 `archive/`、SKILL.md 新增 action 選擇表，各 action 行為不變；publish 的 pull 步驟自 AC5 起不再使用 `--autostash`（下列 v2.17.0／v2.18.1 為當時的歷史描述）；v2.23.0 在 `sync-upload-ahead` 發布成功後，對 FileMap 的 `local` 若是本機 clone 內該已發布路徑的工作副本且 blob 與發布 commit 相同就還原（印 `RESTORED:`），blob 不同只印 `LEFT:` 不動，發布流程不再在 clone 留下已發布檔的未提交副本，測試 `tests/self/publish-restore-local-copy.ps1`；v2.22.1 修正 `fetch-upstream-ref` 在沒有 config.json、不帶身分參數時仍先讀身分設定而失敗：local-only 判斷移到讀 config 之前，其他 action 行為不變，測試 `tests/self/fetch-upstream-ref-no-identity-config.ps1`；v2.22.0 新增 Upload guard（見下一條）；v2.21.0 新增 Upstream baseline rule（見下一條）；v2.20.0 新增 `read -Ref`：`-Action read -Ref <ref>` 讀取該 ref 已 commit 的內容並登記同一基準的 baseline，詳見下一條；v2.19.0 新增 `merge-ff`：NAS 主工作樹乾淨時，用 `git merge --ff-only` 把 NAS 側分支（裸名稱）或剛 fetch 的上游（`origin/<目前分支>`）快轉進目前分支，不 push；髒樹、detached HEAD、分支不存在、非 HEAD 後代一律拒絕；`delete-branch` 遇到上游沒有的 NAS 專屬分支時略過第二跳、仍刪本地；測試 `tests/merge-ff.tests.ps1`（live NAS 拋棄式 repo）；v2.18.1 為 `rebase-continue` 推送補強：卡住期間上游前進導致 push 被拒時，照 publish 的 pull 步驟（`pull --rebase --autostash`）整合一次再推，整合又衝突就停在 rebase 中並列出未合併檔，改好後再跑一次；已無 rebase 但有未推 commit 時直接走推送段、不需 `-Paths`；測試 `tests/rebase-continue.tests.ps1` R5／R6；v2.18.0 新增 `rebase-continue`：NAS 主工作樹停在 rebase 衝突時，先用 `write` 把衝突檔改好，再用本動作收尾；`-Paths` 必須剛好等於未合併檔清單、檔內不得殘留衝突標記，才會 `git add`＋`rebase --continue`＋依分支名 push，取代「請使用者允許原生 ssh」；測試 `tests/rebase-continue.tests.ps1`（live NAS 拋棄式 repo）；v2.17.1 為純文件：SKILL.md 新增 Bash 工具呼叫慣例——一律以 `powershell -NoProfile -File "<入口>" -Action ...` 直接呼叫入口，不用變數前綴＋`-Command "& $backend"`、不加 `export MSYS_NO_PATHCONV` 前綴，才會命中既有 `-File` allow rule，不新增任何 allow rule；測試 `tests/self/synology-git-backend-call-convention-v2171.ps1`；v2.17.0 為 publish 的 pull 步驟改成 `git pull --rebase --autostash origin <目前分支>`：peer session 的 unstaged／staged 髒檔不再造成 `cannot pull with rebase: You have unstaged changes`，多值 `branch.<n>.merge` 不再出現 `Cannot rebase onto multiple branches`；push 同樣指定分支名（含 `-SkipRebase`／staged 殘留而跳過 rebase 時，只要分支存在於 origin）；detached HEAD 或分支不在 origin 時退回不帶分支名的 `--autostash` 並印 WARNING；autostash 無法乾淨還原時保留 stash 並印 WARNING、commit 仍會推送；peer 原本已 staged 的變更經 autostash 還原後變成 unstaged（內容與刪除都保留，只是 index 狀態需重新 add）；`-SkipRebase` 不跑 pull 的行為不變；測試 `tests/publish-pull-autostash.tests.ps1`（live NAS 拋棄式 repo）；v2.16.0 新增連線參數預設身分：`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` 省略時由 `identity-defaults.ps1` 的 `Resolve-IdentityDefaults` 從 backend 自己的 `%APPDATA%\synology-git-backend\config.json`（`remoteHost`/`port`/`sshUser`/`sshKey`；環境變數 `SGB_CONFIG_PATH` 可覆寫路徑）補齊，只讀這一份檔、不讀其他資產的 config；顯式參數永遠優先；`-RemoteRoot` 永遠不從 config 補、仍須明示；config 不存在或缺欄位時報錯並點名欄位與預期路徑；測試 `tests/identity-defaults.tests.ps1`（離線）與 `tests/identity-defaults-live.tests.ps1`（live，在 NAS 的 /tmp/sgb-* 拋棄式 repo 內執行、結束即移除，NAS 不可達時 SKIP）；v2.15.0（v2.15.0 新增 opt-in `sync-upload-ahead -TempWorktree`：NAS 主工作樹有無關髒改動時改走一次性 detached worktree 發布；僅在髒檔與上傳/刪除範圍重疊時拒絕；`-SkipRebase` 在此模式無效、NAS 本地分支會落後 origin 直到下次 pull（`read`/`verify-published`/`diff-paths`/`nas-rev-sync` 在此之前看到舊內容）、dirty probe 與建 worktree 之間有 TOCTOU 視窗、與 peer 共用 `.git` 的 ref/worktree 鎖仍可能衝突；稽核寫入 `publish-tempworktree-audit.log` 或 `-AuditLogPath`；wrapper 一律傳 `-Force`；預設行為不變；v2.14.1 為 publish 大量 `-Paths` 分塊；v2.14.0 為 `remove`/`remove-commit` 順手清掉變空的父目錄、`write`/`write-commit` 上傳後驗證遠端檔案大小；v2.12.0 新增 `nas-rev-sync`/`nas-commit-native`/`sync-upload-ahead` 三個動作時 bump；v2.13.0 為 publish 已 staged 刪除／rename 舊路徑修復；v2.13.1 為 Git Bash `-RemoteRoot` 路徑被 MSYS 改寫的自動還原；v2.13.2 為 Git Bash 本機路徑參數 `/c/...` 自動轉 `C:\...`）
skill/synology-git-backend/README.md: - MEMORY `[[reference-asset-storage-path-synology-git-backend-script]]` 是本機安裝路徑的權威來源；原本記載在此的兩筆舊 MEMORY slug 經 2026-10-02 全文搜尋確認已不存在、已從 SKILL.md 的 Related MEMORY slugs 表移除（細節見 SKILL.md 同表下方附註）；呼叫慣例請見本檔下方「呼叫慣例與已知陷阱」一節
skill/synology-git-backend/README.md: - Action 選擇與阻擋處理（SPEC 第 4 節；表格與完整規則在 SKILL.md「Action selection」）：單檔更新用 `write`、單檔上傳＋提交＋發布用 `write-commit`、單路徑刪除並發布用 `remove-commit`、多檔批次發布用 `push-files`、多檔上傳 NAS 成單一 commit 用 `sync-upload-ahead`、提交遠端既有的指定路徑用 `publish -Paths`、驗證第二跳用 `verify-published`、檢查 NAS 工作樹用 `nas-rev-sync`；範圍外 dirty files 預設停止，`-IgnoreNoise` 與 `-Force` 是不同的旗標、都不是一般故障排除手段，失敗時只照結果的 `safe_next_action` 做下一步，不改用 `-Force`、盲目重試、換 action 或加寬 allow rule；呼叫端只在結果 `published: true` 且 `verified: true`、並且 `verify-published`（NAS 工作樹用 `nas-rev-sync`）通過後才可回報任務完成；後端結果的 `status: COMPLETED` 是 action status（該 action 自己的步驟做完），不是呼叫端的 completion claim：`COMPLETED` 且 `published: false` 表示什麼都沒發布（dry-run rehearsal、`merge-ff`、`write` 等），push 後探測未確認上游 tip 則回 `PARTIAL` / `PUBLISHED_UNVERIFIED`；`-Force` 只跳過三個拒絕（`.basehash` 基準檢查、`move` 目的地已存在、`archive-plan` 同日碰撞），不豁免 upload-guard
skill/synology-git-backend/README.md: - Git Bash 呼叫本工具不需要 `export MSYS_NO_PATHCONV=1`／`MSYS2_ARG_CONV_EXCL='*'` 前綴（SKILL.md「呼叫慣例」）：`-RemoteRoot` 被 MSYS 改寫時由 `Resolve-RemoteRoot` 自動還原（v2.13.1+），本機路徑參數 `-LocalFile`/`-MessageFile`/`-SshKey`/`-FileMapFile`/`-AuditLogPath` 若收到 `/c/...` 由 `Resolve-LocalPath` 自動轉成 `C:\...`（v2.13.2+）；只有 `/tmp` 開頭的 `-RemoteRoot` 要寫成 `//tmp/...`
skill/synology-git-backend/SKILL.md: description: PowerShell script asset -- synology-git backend for asset-storage-path. Main entry is `synology-git-backend.ps1`; SKILL.md documents capabilities.
skill/synology-git-backend/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-git-backend.ps1` and its 41 contract actions; this SKILL.md is the entry map, not the runtime.
skill/synology-git-backend/SKILL.md: This script always lives alongside this SKILL.md under `.claude\skills\synology-git-backend\`; resolve it relative to `$env:USERPROFILE` rather than hand-typing an absolute path -- that way it keeps working across machines and accounts, and across future relocations.
REFERENCED-FILES:
commands/auto-project-run.md
commands/memory-consolidate.md
skill/permission-lifecycle/archive/v1.1.0/README.md
skill/permission-lifecycle/archive/v1.1.0/SKILL.md
skill/permission-lifecycle/archive/v1.2.0/README.md
skill/permission-lifecycle/archive/v1.2.0/SKILL.md
skill/permission-lifecycle/archive/v1.2.1/README.md
skill/permission-lifecycle/archive/v1.2.1/SKILL.md
skill/permission-lifecycle/archive/v1.3.0/README.md
skill/permission-lifecycle/archive/v1.3.0/SKILL.md
skill/permission-lifecycle/archive/v1.6.2/README.md
skill/permission-lifecycle/archive/v1.6.2/SKILL.md
skill/permission-lifecycle/archive/v1.7.0/README.md
skill/permission-lifecycle/archive/v1.7.0/SKILL.md
skill/permission-lifecycle/README.md
skill/permission-lifecycle/SKILL.md
skill/synology-agent-script/README.md
skill/synology-git-backend/README.md
skill/synology-git-backend/SKILL.md
CHECK-REFERENCES: exit=0 paths=2 files=19
```
exit=0

Label: contract-ready
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-framework/skills/project-run/script/check-contract-ready.ps1 -ItemPath C:/Users/User/.claude/agent-space-rumi/project/synology-agent-script-maintain/items/todo-backlog-delete-action-authorization.md
```text
GREEN: Contract is ready (12 acceptance criteria, 7 correspondence rows)
```
exit=0

Label: check-references-all
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-framework/skills/project-run/script/check-references.ps1 -RepoRoot C:/Users/User/.claude/agent-space-rumi -Paths skill/permission-lifecycle/hooks/hook-pretooluse-block.ps1,skill/permission-lifecycle/README.md,skill/permission-lifecycle/SKILL.md,skill/permission-lifecycle/USER-PROMPT.md,skill/permission-lifecycle/tests/self/test-delete-authorization.ps1,skill/permission-lifecycle/tests/self/test-docs.ps1,skill/synology-agent-script/SKILL.md
```text
README.md: Already a pro? Just edit this README.md and make it your own. Want to make it easy? [Use the template at the bottom](#editing-this-readme)!
commands/auto-project-run.md: 1. `STATE.md`／`README.md` 明示的核心參照文件（例如 `AGENT-ENVIRONMENT-ARCHITECTURE.md`）。
commands/auto-project-run.md: 3. 專案所維護的 asset 的 `README.md`／`SKILL.md`（以及其 command 檔）。
commands/auto-project-run.md: 對每個仍待辦的項目，檢查它要修改的範圍（會動到的檔案、資產、環境）是不是本專案的負責範圍。負責範圍以 review-0 的核心文件為準（例如 `STATE.md` 的「範疇」段、`README.md`、`TARGET.md`）。
commands/auto-project-run.md: - **不在範圍內，且能確定負責的專案**（依據本專案核心文件、或對方專案 `STATE.md` 的「範疇」段／`README.md`；分列、切 task、本地佇列的機制 item 屬 token-saving，見 review-3）：移到該專案。
commands/auto-project-run.md: 3. 專案所維護的 asset 的 `README.md`／`SKILL.md`（以及其 command 檔）。
commands/auto-project-run.md: - 由沒參與本輪改動、唯讀的 fresh subagent 回答，只給位置（simply-check 的 `SKILL.md`、targets、sources），不給說明；一個 subagent 可一次答多個 item，每個 item 一行答案。主 session 不自己回答，答案行原樣帶到 review-8。
commands/auto-project-run.md: 跑 `python3 skill/auto-project-run/script/list_runnable.py <專案根目錄> [--base <資料夾>]`，它依共用「item 內的交接段」的定義逐項判定（輸出格式見 `skill/auto-project-run/SKILL.md`）。處理過的 item 會因封存或新增 `- [ ]` 待裁決而不再列入。`RUNNABLE-COUNT 0` 就跳到 run-8。輸出最後一行 `NEXT:` 直接寫出下一步：有可跑的 item 時是排在最前面的 `RUNNABLE` 路徑，沒有時是 `run-8`；照這一行接著做就是下一步（2026-10-30 使用者裁示「先改機制／提案 1 照你說的方式修改」，原文見 `skill/auto-project-run/USER-PROMPT.md`）。
commands/auto-project-run.md: - `## 待裁決`：run 寫入（run-4、run-5）。每個問題一條，格式 `- [ ] <日期> <問題：發生了什麼、卡在哪、可能的處理方式> 已試：<用過的現成工具與結果> 出處：<卡住它的 SPEC 章節或使用者原話>`，不得與該 item「已裁決」的答案矛盾（2026-11-02 使用者裁示，原文見 `skill/auto-project-run/USER-PROMPT.md`）。寫入前，理由先照 `[[project-run]]` SKILL 第 6 節過 `[[simply-check]]`，答案行附在條目下一行；答 no 的照該節不寫（2026-11-11 使用者：「agent 需要裁決的理由也要經過 /simply-check」）。review 問完後改成 `- [x]`，並在下一行縮排寫 `裁決（<日期>）：<使用者回答原文>`。
commands/auto-project-run.md: - sources：review-0 的核心運作文件，以及記錄使用者裁示原話的 `USER-PROMPT.md`／item。
commands/auto-project-run.md: - `no`：把答案行以日期標記追加到 item 文末（不改原文），照 simply-check「Fixing a no」交由該 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。
commands/auto-project-run.md: 跑 `python3 skill/auto-project-run/script/list_runnable.py <專案根目錄> [--base <資料夾>]`，它依共用「item 內的交接段」的定義逐項判定（輸出格式見 `skill/auto-project-run/SKILL.md`）。處理過的 item 會因封存或新增 `- [ ]` 待裁決而不再列入。`RUNNABLE-COUNT 0` 就跳到 run-8。輸出最後一行 `NEXT:` 直接寫出下一步：有可跑的 item 時是排在最前面的 `RUNNABLE` 路徑，沒有時是 `run-8`；照這一行接著做就是下一步（2026-10-30 使用者裁示「先改機制／提案 1 照你說的方式修改」，原文見 `skill/auto-project-run/USER-PROMPT.md`）。
commands/auto-project-run.md: 選定的 item 有 `## 本地佇列` 段時，由 `/project-run` 的 `--handoff` 步驟（`[[project-run]]` SKILL 第 2 節步驟 0）回收已 `PASS` 的 task、撤下還沒跑的 task，本模式不自己做；`/project-run` 用回收的成果寫 Contract、跑 gate，不重做本地佇列已做完的工作（2026-11-02 使用者裁示「也套用」，原文見 `skill/auto-project-run/USER-PROMPT.md`）。
commands/auto-project-run.md: 3. 專案所維護的 asset 的 `README.md`／`SKILL.md`（以及其 command 檔）。
commands/auto-project-run.md: - 由沒參與本輪改動、唯讀的 fresh subagent 回答，只給位置（simply-check 的 `SKILL.md`、targets、sources），不給說明；一個 subagent 可一次答多個 item，每個 item 一行答案。主 session 不自己回答，答案行原樣帶到 review-8。
commands/auto-project-run.md: 跑 `python3 skill/auto-project-run/script/list_runnable.py <專案根目錄> [--base <資料夾>]`，它依共用「item 內的交接段」的定義逐項判定（輸出格式見 `skill/auto-project-run/SKILL.md`）。處理過的 item 會因封存或新增 `- [ ]` 待裁決而不再列入。`RUNNABLE-COUNT 0` 就跳到 run-8。輸出最後一行 `NEXT:` 直接寫出下一步：有可跑的 item 時是排在最前面的 `RUNNABLE` 路徑，沒有時是 `run-8`；照這一行接著做就是下一步（2026-10-30 使用者裁示「先改機制／提案 1 照你說的方式修改」，原文見 `skill/auto-project-run/USER-PROMPT.md`）。
commands/close-check-rumi.md: 1. 執行 `skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath <本專案目錄> -FixOrphan`。腳本以檔名為鍵，對每個 ORPHANED 檔案補一列索引（冪等，重複執行不會重複列），並輸出 `FIXED: <path>`；排除 `README.md` 與 `_` 開頭檔案。
commands/memory-consolidate.md: | SKILL | 描述「做某件事該怎麼做／要避開什麼」，且有對應的現有 SKILL（掃 `~/.claude/skills/*/SKILL.md` 與 agent-space-rumi、agent-framework 的 `skill/`） | 併入該 SKILL 的 SKILL.md；慣例見 `asset-set` SKILL（規則放 SKILL.md、累積的踩雷放 wiki） |
commands/memory-consolidate.md: | SKILL | 描述「做某件事該怎麼做／要避開什麼」，且有對應的現有 SKILL（掃 `~/.claude/skills/*/SKILL.md` 與 agent-space-rumi、agent-framework 的 `skill/`） | 併入該 SKILL 的 SKILL.md；慣例見 `asset-set` SKILL（規則放 SKILL.md、累積的踩雷放 wiki） |
project/space-install/README.md:   `agent-workspace-maintain` 專案負責，見該專案 `README.md`）
skill/auto-project-run/README.md: - 封存機制（`archive_item.py`，含 `--base`，以及 `check_archive_prefixes.py`）屬公用機制，放在 agent-framework 的 `project-run`（`skills/project-run/script/`，SKILL 第 9 節），本資產不放（2026-11-02 使用者：機制類的應該要在 agent-framework，auto-project-run 只是個人習慣；原話見 `USER-PROMPT.md`）。
skill/auto-project-run/README.md: - `hooks/hook-stop-auto-run-guard.ps1` 是 Stop hook，只讀 transcript：最後一個人輸入是 `/auto-project-run` 且參數含 `--run`、之後最後一次執行 `list_runnable.py` 的 Bash 指令印出的 `RUNNABLE-COUNT <N>` 還沒有或不是 0，就擋下結束回合；別的指令印出的數字不算，印過 0 之後 `list_runnable.py` 又印出非 0 會重新擋（2026-11-10 使用者：他上次跑也沒有跑到0就停下來了；原話見 `USER-PROMPT.md`）並在 reason 給 NEXT（run-4、run-6、run-7）；其他情況都不擋。它和 agent-framework 的 project-run hook 互不引用（2026-11-09 使用者：可以用 hook 但是兩個不要混在一起；原話見 `USER-PROMPT.md`）。自測 `tests/self/self-test-run-mode-stop-guard.ps1` 通過。
skill/auto-project-run/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/auto-project-run/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/auto-project-run/SKILL.md: 6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
skill/close-check-rumi-scan/README.md: - 每個 item 剛好一列，格式為 `RESULT<TAB>檔名<TAB>說明`，依檔名排序；`README.md`、底線開頭的檔、非 `.md` 檔不算 item。
skill/close-check-rumi-scan/SKILL.md: 1. Read `README.md` to confirm what "done" looks like.
skill/close-check-rumi-scan/SKILL.md: - Reads every `*.md` in `<items-dir>` except `README.md` and names starting with `_`.
skill/close-check-rumi-scan/SKILL.md: - An item is enforced when its name is `close-check-rumi-item-<YYYYMMDD-HHMMSS>-<4hex>-<slug>.md` with a timestamp at or after the cutoff (default `20261021-000000`, `--from` overrides it). Every other `*.md` (legacy numbering, older timestamps, `README.md`, names starting with `_`) is skipped and only counted. `--only` limits the candidates to the named files.
skill/close-check-rumi-scan/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/close-check-rumi-scan/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/close-check-rumi-scan/SKILL.md: 6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
skill/git-fix/SKILL.md: Read `README.md` first to confirm the goal: four repos, three layers, fully synced. Deploy-layer method details belong to agent-framework's `framework-lifecycle` skill (`## Install flow`); this file records the order and the judgment calls.
skill/git-fix/SKILL.md: 1. Read `README.md`.
skill/permission-lifecycle/README.md: - Destructive whitelist 是硬編碼陣列（v1.7.0），要新增條目請改 `hook-pretooluse-block.ps1` 頂端 `$Whitelist` 並走 asset-governance workflow bump minor；不做動態 UI、不做互動式編輯器。
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
skill/permission-lifecycle/README.md: - 完整 hook 邏輯、I/O 契約、CLI 參數判準、目錄結構、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
skill/permission-lifecycle/README.md: - 本 asset 依 asset-set 規範屬 functional kind，正式必要檔案為 `README.md`／`USER-PROMPT.md`／`SKILL.md`（2026-09-30 結構補齊）；舊式 `CHANGELOG.md`／`PURPOSE.md` 已整份刪除（2026-09-30），版本紀錄一律看 `SKILL.md` frontmatter + git history，不設獨立 CHANGELOG；使用者原文一律寫進 `USER-PROMPT.md`。刪除前已確認其設計決策/背景敘述絕大多數已重複記載於現行 `SKILL.md`，唯一不重複的操作性踩雷（PS 輸出檔案 CJK 編碼需用 `WriteAllText`+UTF8 no BOM，避免 `Set-Content` 走 CP950 產生 mojibake）已另存個人 LLM wiki `inbox/session-20260930-162258-permission-lifecycle-encoding-caveat.md`。
skill/permission-lifecycle/README.md: - 完整 hook 邏輯、I/O 契約、CLI 參數判準、目錄結構、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/SKILL.md: `hook-pretooluse-block.ps1` hard-denies these before permission evaluation as a backstop, but Claude itself should proactively avoid them rather than relying on the hook to catch the problem.
skill/permission-lifecycle/SKILL.md: Rule (c) of `hook-pretooluse-block.ps1` hard-denies `-Action skills-delete`, `-Action todo-delete` and `-Action local-file-delete` (the list lives in the hook; the last two are registered ahead of their implementation) unless the latest human-typed chat message contains the authorization keyword (more than 5 characters) and carries a `uuid` not yet spent.
skill/permission-lifecycle/SKILL.md: **Decision order** (hardcoded into the `$Whitelist` array at the top of `hook-pretooluse-block.ps1`):
skill/permission-lifecycle/SKILL.md: > **v1.17.0**: the `git-clean-gitignored-only` whitelist entry is present in `hooks/hook-pretooluse-block.ps1` (it had been dropped in v1.14.0 together with the `git clean -f` hard-deny rule, but the copy that was merged in v1.17.0 still carried it). With `git clean -f` no longer hard-denied it is effectively inert; it is kept only so the merge loses no content.
skill/permission-lifecycle/SKILL.md: 1. Append a new hashtable (Pattern + Reason) to the `$Whitelist` array at the top of `hook-pretooluse-block.ps1`
skill/permission-lifecycle/SKILL.md: `hook-pretooluse-block.ps1` logs every Bash/PowerShell request into `execution-log.jsonl`.
skill/permission-lifecycle/SKILL.md:    Criteria: if a given `whitelistReason` fires far more often than the user actually performs that kind of operation (e.g. `scratchpad-cleanup` fires hundreds of times a week but actual scratchpad cleanup is rare) -> the Pattern may be over-permissive and needs tightening back in `hook-pretooluse-block.ps1`'s `$Whitelist`; or if the `subject` field shows commands that don't match the seed entry's intent -> tighten that Pattern directly. After tightening, go through the asset-governance workflow to bump the minor version.
skill/permission-lifecycle/SKILL.md: ### Hook 2 -- `hook-pretooluse-block.ps1`
skill/permission-lifecycle/SKILL.md: | **File location** | `<permission-lifecycle-hook-script>\hooks\hook-pretooluse-block.ps1` |
skill/permission-lifecycle/SKILL.md:    - `hooks\hook-pretooluse-block.ps1`
skill/permission-lifecycle/SKILL.md:            { "type": "command", "command": "powershell -NoProfile -ExecutionPolicy Bypass -File \"<permission-lifecycle-hook-script>\\hooks\\hook-pretooluse-block.ps1\"" }
skill/permission-lifecycle/SKILL.md:   powershell -NoProfile -ExecutionPolicy Bypass -File "<permission-lifecycle-hook-script>\hooks\hook-pretooluse-block.ps1"
skill/permission-lifecycle/SKILL.md:   powershell -NoProfile -ExecutionPolicy Bypass -File "<permission-lifecycle-hook-script>\hooks\hook-pretooluse-block.ps1"
skill/permission-lifecycle/SKILL.md: - **PreToolUse registration is a deployment fact, not guaranteed by this skill**: if `hook-pretooluse-block.ps1` is not registered in `settings.json`, neither the hard-deny backstop nor `execution-log.jsonl` / `deny-log.jsonl` / `whitelist-log.jsonl` writes happen. Check the `hooks` block after install.
skill/permission-lifecycle/SKILL.md: - **The destructive whitelist is a hardcoded array, with no dynamic extension mechanism** (v1.7.0): adding a whitelist entry requires editing the `$Whitelist` array at the top of `hook-pretooluse-block.ps1` and going through the asset-governance workflow to bump the minor version; this SKILL explicitly **does not** provide a dynamic UI, an interactive editor, or ML-based automatic whitelist learning.
skill/permission-lifecycle/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for this session.
skill/permission-lifecycle/SKILL.md: 1. Read `README.md` -- confirm the goal bullets are satisfied.
skill/permission-lifecycle/SKILL.md: 5. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
skill/permission-lifecycle/SKILL.md: - Regression: `tests/self/test-delete-authorization.ps1`.
skill/permission-lifecycle/archive/v1.1.0/README.md:   ├── hook-pretooluse-block.ps1         ← PreToolUse 攔截 hook
skill/permission-lifecycle/archive/v1.1.0/README.md: 2. 依 SKILL.md 的「C. 稽核流程」步驟執行
skill/permission-lifecycle/archive/v1.1.0/README.md: 2. 依 SKILL.md 的「C. 稽核流程」步驟執行
skill/permission-lifecycle/archive/v1.1.0/SKILL.md:    - `PreToolUse` → `hook-pretooluse-block.ps1`
skill/permission-lifecycle/archive/v1.1.0/SKILL.md:    - `hook-pretooluse-block.ps1`
skill/permission-lifecycle/archive/v1.1.0/SKILL.md: - `PreToolUse` → `hook-pretooluse-block.ps1`
skill/permission-lifecycle/archive/v1.1.0/SKILL.md: - `hook-pretooluse-block.ps1`：攔截危險操作 + 記錄執行 log
skill/permission-lifecycle/archive/v1.2.0/README.md:   ├── hook-pretooluse-block.ps1                ← PreToolUse hook（hard-deny + 記 log）
skill/permission-lifecycle/archive/v1.2.0/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.2.0/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.2.0/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.2.0/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.2.0/SKILL.md: `hook-pretooluse-block.ps1` 會在權限評估前硬 deny 作為保底，但 Claude 自己應主動迴避，不要依賴 hook 來發現問題。
skill/permission-lifecycle/archive/v1.2.0/SKILL.md: `hook-pretooluse-block.ps1` 把每次 Bash/PowerShell 請求記到 `execution-log.jsonl`。
skill/permission-lifecycle/archive/v1.2.0/SKILL.md: ### Hook 2 — `hook-pretooluse-block.ps1`
skill/permission-lifecycle/archive/v1.2.0/SKILL.md: | **檔案位置** | `C:\ClaudeCode\work-script\permission-lifecycle\hook-pretooluse-block.ps1` |
skill/permission-lifecycle/archive/v1.2.0/SKILL.md:    - `hook-pretooluse-block.ps1`
skill/permission-lifecycle/archive/v1.2.0/SKILL.md:          { "type": "command", "command": "powershell -NoProfile -ExecutionPolicy Bypass -File \"C:\\ClaudeCode\\work-script\\permission-lifecycle\\hook-pretooluse-block.ps1\"" }
skill/permission-lifecycle/archive/v1.2.0/SKILL.md:   powershell -NoProfile -ExecutionPolicy Bypass -File "C:\ClaudeCode\work-script\permission-lifecycle\hook-pretooluse-block.ps1"
skill/permission-lifecycle/archive/v1.2.1/README.md:   ├── hook-pretooluse-block.ps1                ← PreToolUse hook（hard-deny + 記 log）
skill/permission-lifecycle/archive/v1.2.1/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.2.1/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.2.1/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.2.1/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.2.1/SKILL.md: `hook-pretooluse-block.ps1` 會在權限評估前硬 deny 作為保底，但 Claude 自己應主動迴避，不要依賴 hook 來發現問題。
skill/permission-lifecycle/archive/v1.2.1/SKILL.md: `hook-pretooluse-block.ps1` 把每次 Bash/PowerShell 請求記到 `execution-log.jsonl`。
skill/permission-lifecycle/archive/v1.2.1/SKILL.md: ### Hook 2 — `hook-pretooluse-block.ps1`
skill/permission-lifecycle/archive/v1.2.1/SKILL.md: | **檔案位置** | `C:\ClaudeCode\work-script\permission-lifecycle\hook-pretooluse-block.ps1` |
skill/permission-lifecycle/archive/v1.2.1/SKILL.md:    - `hook-pretooluse-block.ps1`
skill/permission-lifecycle/archive/v1.2.1/SKILL.md:          { "type": "command", "command": "powershell -NoProfile -ExecutionPolicy Bypass -File \"C:\\ClaudeCode\\work-script\\permission-lifecycle\\hook-pretooluse-block.ps1\"" }
skill/permission-lifecycle/archive/v1.2.1/SKILL.md:   powershell -NoProfile -ExecutionPolicy Bypass -File "C:\ClaudeCode\work-script\permission-lifecycle\hook-pretooluse-block.ps1"
skill/permission-lifecycle/archive/v1.3.0/README.md:   ├── hook-pretooluse-block.ps1                ← PreToolUse hook（hard-deny + 記 log）
skill/permission-lifecycle/archive/v1.3.0/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.3.0/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.3.0/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.3.0/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.3.0/SKILL.md: `hook-pretooluse-block.ps1` 會在權限評估前硬 deny 作為保底，但 Claude 自己應主動迴避，不要依賴 hook 來發現問題。
skill/permission-lifecycle/archive/v1.3.0/SKILL.md: `hook-pretooluse-block.ps1` 把每次 Bash/PowerShell 請求記到 `execution-log.jsonl`。
skill/permission-lifecycle/archive/v1.3.0/SKILL.md: ### Hook 2 — `hook-pretooluse-block.ps1`
skill/permission-lifecycle/archive/v1.3.0/SKILL.md: | **檔案位置** | `C:\ClaudeCode\work-script\permission-lifecycle\hook-pretooluse-block.ps1` |
skill/permission-lifecycle/archive/v1.3.0/SKILL.md:    - `hook-pretooluse-block.ps1`
skill/permission-lifecycle/archive/v1.3.0/SKILL.md:          { "type": "command", "command": "powershell -NoProfile -ExecutionPolicy Bypass -File \"C:\\ClaudeCode\\work-script\\permission-lifecycle\\hook-pretooluse-block.ps1\"" }
skill/permission-lifecycle/archive/v1.3.0/SKILL.md:   powershell -NoProfile -ExecutionPolicy Bypass -File "C:\ClaudeCode\work-script\permission-lifecycle\hook-pretooluse-block.ps1"
skill/permission-lifecycle/archive/v1.6.2/README.md:   ├── hook-pretooluse-block.ps1                ← PreToolUse hook（hard-deny + 記 log）
skill/permission-lifecycle/archive/v1.6.2/README.md: > v1.6.0 起原「Script Gateway」子系統（把重複操作包成 script）遷出至 [[asset-governance]] create-flow——那才是資產化的自然發生地。SKILL.md §A 保留為 pointer。
skill/permission-lifecycle/archive/v1.6.2/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.6.2/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.6.2/README.md: > v1.6.0 起原「Script Gateway」子系統（把重複操作包成 script）遷出至 [[asset-governance]] create-flow——那才是資產化的自然發生地。SKILL.md §A 保留為 pointer。
skill/permission-lifecycle/archive/v1.6.2/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.6.2/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.6.2/SKILL.md: `hook-pretooluse-block.ps1` 會在權限評估前硬 deny 作為保底，但 Claude 自己應主動迴避，不要依賴 hook 來發現問題。
skill/permission-lifecycle/archive/v1.6.2/SKILL.md: `hook-pretooluse-block.ps1` 把每次 Bash/PowerShell 請求記到 `execution-log.jsonl`。
skill/permission-lifecycle/archive/v1.6.2/SKILL.md: ### Hook 2 — `hook-pretooluse-block.ps1`
skill/permission-lifecycle/archive/v1.6.2/SKILL.md: | **檔案位置** | `<permission-lifecycle-hook-script>\hook-pretooluse-block.ps1` |
skill/permission-lifecycle/archive/v1.6.2/SKILL.md:    - `hook-pretooluse-block.ps1`
skill/permission-lifecycle/archive/v1.6.2/SKILL.md:            { "type": "command", "command": "powershell -NoProfile -ExecutionPolicy Bypass -File \"<permission-lifecycle-hook-script>\\hook-pretooluse-block.ps1\"" }
skill/permission-lifecycle/archive/v1.6.2/SKILL.md:   powershell -NoProfile -ExecutionPolicy Bypass -File "<permission-lifecycle-hook-script>\hook-pretooluse-block.ps1"
skill/permission-lifecycle/archive/v1.7.0/README.md:   ├── hook-pretooluse-block.ps1                ← PreToolUse hook（hard-deny + whitelist 放行 + 記 log）
skill/permission-lifecycle/archive/v1.7.0/README.md: - **Destructive whitelist 是硬編碼陣列**（v1.7.0），要新增條目請改 `hook-pretooluse-block.ps1` 頂端 `$Whitelist` 並走 asset-governance workflow bump minor；不做動態 UI、不做互動式編輯器。
skill/permission-lifecycle/archive/v1.7.0/README.md: > v1.6.0 起原「Script Gateway」子系統（把重複操作包成 script）遷出至 [[asset-governance]] create-flow——那才是資產化的自然發生地。SKILL.md §A 保留為 pointer。
skill/permission-lifecycle/archive/v1.7.0/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.7.0/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.7.0/README.md: > v1.6.0 起原「Script Gateway」子系統（把重複操作包成 script）遷出至 [[asset-governance]] create-flow——那才是資產化的自然發生地。SKILL.md §A 保留為 pointer。
skill/permission-lifecycle/archive/v1.7.0/README.md: 1. 呼叫 `permission-lifecycle` SKILL，依 SKILL.md「§C 稽核流程」執行
skill/permission-lifecycle/archive/v1.7.0/README.md: 完整 hook 邏輯、I/O 契約、從零安裝步驟見 `SKILL.md`。
skill/permission-lifecycle/archive/v1.7.0/SKILL.md: `hook-pretooluse-block.ps1` 會在權限評估前硬 deny 作為保底，但 Claude 自己應主動迴避，不要依賴 hook 來發現問題。
skill/permission-lifecycle/archive/v1.7.0/SKILL.md: **判斷順序**（hook 硬編碼於 `hook-pretooluse-block.ps1` 頂端 `$Whitelist` 陣列）：
skill/permission-lifecycle/archive/v1.7.0/SKILL.md: 1. 在 `hook-pretooluse-block.ps1` 頂端 `$Whitelist` 陣列 append 新 hashtable（Pattern + Reason）
skill/permission-lifecycle/archive/v1.7.0/SKILL.md: `hook-pretooluse-block.ps1` 把每次 Bash/PowerShell 請求記到 `execution-log.jsonl`。
skill/permission-lifecycle/archive/v1.7.0/SKILL.md:    判準：若某條 `whitelistReason` 出現頻率遠高於使用者實際做該類操作的頻率（例：`scratchpad-cleanup` 一週上百次但實際 scratchpad 清理不常）→ Pattern 可能誤放行、需回 `hook-pretooluse-block.ps1` `$Whitelist` 收緊；或 `subject` 欄位看到不符合種子條目意圖的命令 → 直接收緊該條 Pattern。收緊完走本 workflow bump minor。
skill/permission-lifecycle/archive/v1.7.0/SKILL.md: ### Hook 2 — `hook-pretooluse-block.ps1`
skill/permission-lifecycle/archive/v1.7.0/SKILL.md: | **檔案位置** | `<permission-lifecycle-hook-script>\hook-pretooluse-block.ps1` |
skill/permission-lifecycle/archive/v1.7.0/SKILL.md:    - `hook-pretooluse-block.ps1`
skill/permission-lifecycle/archive/v1.7.0/SKILL.md:            { "type": "command", "command": "powershell -NoProfile -ExecutionPolicy Bypass -File \"<permission-lifecycle-hook-script>\\hook-pretooluse-block.ps1\"" }
skill/permission-lifecycle/archive/v1.7.0/SKILL.md:   powershell -NoProfile -ExecutionPolicy Bypass -File "<permission-lifecycle-hook-script>\hook-pretooluse-block.ps1"
skill/permission-lifecycle/archive/v1.7.0/SKILL.md:   powershell -NoProfile -ExecutionPolicy Bypass -File "<permission-lifecycle-hook-script>\hook-pretooluse-block.ps1"
skill/permission-lifecycle/archive/v1.7.0/SKILL.md: - **Destructive whitelist 是硬編碼陣列，不做動態擴充**（v1.7.0）：新增 whitelist 條目要改 `hook-pretooluse-block.ps1` 頂端 `$Whitelist` 陣列並走 asset-governance workflow bump minor；本 SKILL 明確**不做**動態 UI、不做互動式編輯器、不做 ML 自動學習 whitelist。
skill/synology-agent-script/README.md: - skills-delete performs the asset-set-mandated archive flow (remote tar.gz to 08-archive/skill/, original path removed, committed, pushed) through synology-git-backend.ps1's `write` (archive upload, independent call) + `remove-commit` (original path removal and commit+push, atomic within a single remote-lock hold) actions -- see SKILL.md "skills-delete implementation note" for why write stays a separate call and what the prior three-step (write/remove/publish) design's failure gap was
skill/synology-agent-script/README.md: - skills-delete performs the asset-set-mandated archive flow (remote tar.gz to 08-archive/skill/, original path removed, committed, pushed) through synology-git-backend.ps1's `write` (archive upload, independent call) + `remove-commit` (original path removal and commit+push, atomic within a single remote-lock hold) actions -- see SKILL.md "skills-delete implementation note" for why write stays a separate call and what the prior three-step (write/remove/publish) design's failure gap was
skill/synology-agent-script/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for the current session.
skill/synology-agent-script/SKILL.md: 2. If the current task conflicts with `README.md` bullets, stop and clarify with the user before proceeding.
skill/synology-agent-script/SKILL.md: 1. Read `README.md` -- understand the intended outcome.
skill/synology-agent-script/SKILL.md: 4. Self-review against `README.md`'s goal bullets before declaring done.
skill/synology-agent-script/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-agent-script.ps1` and its actions below; this SKILL.md is the entry map, not the runtime.
skill/synology-agent-script/SKILL.md: 6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/README.md: - `synology-git-backend.ps1` 提供 41 個契約動作（status / read / write / list / remove / move / publish / describe / rev-parse / diff-paths / find / grep / log / archive-plan / revert-and-sync / push-files / verify-published / delete-branch / write-commit / remove-commit / nas-rev-sync / nas-commit-native / sync-upload-ahead / rebase-continue / merge-ff / fetch-upstream-ref / realign-main-tree / reclaim-uploads / branch-heads / push-branch / snapshot-backup / archive-branch / bundle-branch / retire-branch / queue-hold / queue-release / sync-local-clone / record-note / stash-list / stash-show / stash-drop），寫入類動作全部帶 baseline-guard（`remove`/`remove-commit`/`nas-commit-native` 除外——刪除操作、以及直接 commit 既有 dirty 內容的操作，沒有單一「新內容」blob 可比對雜湊，語意由 SKILL.md 定義）
skill/synology-git-backend/README.md: - Header 版本、`describe` 輸出的 `version`、SKILL.md frontmatter `version` 三處必須一致；三者目前已一併收斂到 v2.36.0（v2.36.0：`record-note` 新增 `-Result FAIL:<CODE>`，失敗寫成 `FAIL:<CODE>` 列、不給時仍是 NOTE，其他值一律 ARGUMENT_INVALID 不寫列，表不可用時進 backlog 結果不變；）v2.35.0（v2.35.0：新增唯讀 `stash-list`／`stash-show` 與受保護的 `stash-drop`；`stash-show` 逐檔比對 stash（含 `stash^3` 未追蹤檔）與 NAS 工作樹、上游 tip，新內容相同或刪除型已不存在就算已存在，輸出每檔 `present` 與整份 `all_present`；`stash-drop -Ref <完整 sha>` 重新比對，只有 `all_present` 為 true 才丟，其餘 BLOCKED 不動 stash；）v2.34.0（v2.34.0：新增 `sync-local-clone`（realign → 驗證發布 sha 在 origin/master → 建 backup branch → 才 reset 本機 clone，任一步失敗不動 clone 並寫「git 排隊」表）與 `record-note`（`-Summary`／`-Detail` 寫一列 NOTE，密碼類字串先遮掉），測試 `tests/sync-local-clone-record-note.tests.ps1`；v2.33.0：git 排隊分頁加 I..M 欄，見下方 v2.33.0 條；v2.32.0：新增 git 排隊試算表（`git-queue-sheet.ps1`，見下一條）與 `queue-hold`／`queue-release` 兩個動作，測試 `tests/git-queue-sheet.tests.ps1`、`tests/self/git-queue-sheet-v2320.ps1`；v2.31.0：新增 `bundle-branch`（把 NAS 分支存成可還原驗證過的 git bundle 到 `/home/jenkins/git-bundles/<repo>/`）與 `retire-branch`（不 force、tip 必須吻合，在上游與 NAS 一起刪分支）；測試 `tests/bundle-retire.tests.ps1`；v2.30.0：新增 `snapshot-backup`（把 NAS 工作樹未 commit 的內容以暫存 index 備份成 `backup/pre-sync-<ts>` 分支並推上游驗證，`-Align` 另存 tar 後把工作樹清乾淨）與 `archive-branch`（不會 merge 的分支在 NAS 與上游改名為 `archive/<b>`，驗證後才刪舊名，內容不丟）；git-fix 不再需要原生 ssh；測試 `tests/snapshot-archive.tests.ps1`；v2.29.0：新增唯讀 `branch-heads`（列出 NAS 工作樹與上游的 `refs/heads`）與 `push-branch`（不 force，把指定分支在 NAS 與上游補成同一個 SHA，分歧、缺漏、被 secret scanner 擋都失敗且不動兩邊）；測試 `tests/branch-sync.tests.ps1`；v2.28.0：新增 `reclaim-uploads`——`push-files` 留在 NAS 主樹的自己的殘留，僅在工作副本與呼叫端本機檔逐位元相同時才還原／移除，任何一條無法證明是自己的就整批 BLOCKED 不動；測試 `tests/self/reclaim-uploads-behavior.ps1`、`tests/reclaim-uploads.tests.ps1`；v2.27.0：新增 `realign-main-tree`——分歧的 NAS 主工作樹，逐 commit 逐檔證明本地獨有 commit 的內容上游已有同一份 blob 才對齊到上游 tip，否則停下並列出差異，測試 `tests/self/realign-main-tree-behavior.ps1`、`tests/realign-main-tree.tests.ps1`；v2.26.0：帶 `-BaseCommit` 時上傳守門只看上游、不再看 `.basehash` sidecar，缺 sidecar、sidecar 過時或殘留舊 sidecar 都不再被拒，新測試 `tests/sidecar-free-upload.tests.ps1`；前一版 v2.25.0 讓 `fetch-upstream-ref` 與 `merge-ff` 取得真正的上游 tip：NAS 主工作樹落後時報 `MAIN TREE LAGS UPSTREAM`，`merge-ff` 以 HEAD 實測核對；前一版 v2.24.1 為 SPEC gate 最終修正：所有重試路徑先查狀態再動作（revert-and-sync、rebase-continue、merge-ff、delete-branch 無事可做回 ALREADY_SYNCED，detached push 與 temp-worktree 建立重試先探測），push 後探測未確認上游 tip 的發布回 PARTIAL / PUBLISHED_UNVERIFIED 而非 COMPLETED，SKILL.md 的 `-Force` 與 COMPLETED 敘述更正，新增 permission hook 呼叫形式測試；v2.24.0 為文件與死碼清理：移除只作用於舊 claude-skills repo 的 taxonomy rule engine 與 auto-skill-sync 死碼、companion 腳本退役移入 `archive/`、SKILL.md 新增 action 選擇表，各 action 行為不變；publish 的 pull 步驟自 AC5 起不再使用 `--autostash`（下列 v2.17.0／v2.18.1 為當時的歷史描述）；v2.23.0 在 `sync-upload-ahead` 發布成功後，對 FileMap 的 `local` 若是本機 clone 內該已發布路徑的工作副本且 blob 與發布 commit 相同就還原（印 `RESTORED:`），blob 不同只印 `LEFT:` 不動，發布流程不再在 clone 留下已發布檔的未提交副本，測試 `tests/self/publish-restore-local-copy.ps1`；v2.22.1 修正 `fetch-upstream-ref` 在沒有 config.json、不帶身分參數時仍先讀身分設定而失敗：local-only 判斷移到讀 config 之前，其他 action 行為不變，測試 `tests/self/fetch-upstream-ref-no-identity-config.ps1`；v2.22.0 新增 Upload guard（見下一條）；v2.21.0 新增 Upstream baseline rule（見下一條）；v2.20.0 新增 `read -Ref`：`-Action read -Ref <ref>` 讀取該 ref 已 commit 的內容並登記同一基準的 baseline，詳見下一條；v2.19.0 新增 `merge-ff`：NAS 主工作樹乾淨時，用 `git merge --ff-only` 把 NAS 側分支（裸名稱）或剛 fetch 的上游（`origin/<目前分支>`）快轉進目前分支，不 push；髒樹、detached HEAD、分支不存在、非 HEAD 後代一律拒絕；`delete-branch` 遇到上游沒有的 NAS 專屬分支時略過第二跳、仍刪本地；測試 `tests/merge-ff.tests.ps1`（live NAS 拋棄式 repo）；v2.18.1 為 `rebase-continue` 推送補強：卡住期間上游前進導致 push 被拒時，照 publish 的 pull 步驟（`pull --rebase --autostash`）整合一次再推，整合又衝突就停在 rebase 中並列出未合併檔，改好後再跑一次；已無 rebase 但有未推 commit 時直接走推送段、不需 `-Paths`；測試 `tests/rebase-continue.tests.ps1` R5／R6；v2.18.0 新增 `rebase-continue`：NAS 主工作樹停在 rebase 衝突時，先用 `write` 把衝突檔改好，再用本動作收尾；`-Paths` 必須剛好等於未合併檔清單、檔內不得殘留衝突標記，才會 `git add`＋`rebase --continue`＋依分支名 push，取代「請使用者允許原生 ssh」；測試 `tests/rebase-continue.tests.ps1`（live NAS 拋棄式 repo）；v2.17.1 為純文件：SKILL.md 新增 Bash 工具呼叫慣例——一律以 `powershell -NoProfile -File "<入口>" -Action ...` 直接呼叫入口，不用變數前綴＋`-Command "& $backend"`、不加 `export MSYS_NO_PATHCONV` 前綴，才會命中既有 `-File` allow rule，不新增任何 allow rule；測試 `tests/self/synology-git-backend-call-convention-v2171.ps1`；v2.17.0 為 publish 的 pull 步驟改成 `git pull --rebase --autostash origin <目前分支>`：peer session 的 unstaged／staged 髒檔不再造成 `cannot pull with rebase: You have unstaged changes`，多值 `branch.<n>.merge` 不再出現 `Cannot rebase onto multiple branches`；push 同樣指定分支名（含 `-SkipRebase`／staged 殘留而跳過 rebase 時，只要分支存在於 origin）；detached HEAD 或分支不在 origin 時退回不帶分支名的 `--autostash` 並印 WARNING；autostash 無法乾淨還原時保留 stash 並印 WARNING、commit 仍會推送；peer 原本已 staged 的變更經 autostash 還原後變成 unstaged（內容與刪除都保留，只是 index 狀態需重新 add）；`-SkipRebase` 不跑 pull 的行為不變；測試 `tests/publish-pull-autostash.tests.ps1`（live NAS 拋棄式 repo）；v2.16.0 新增連線參數預設身分：`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` 省略時由 `identity-defaults.ps1` 的 `Resolve-IdentityDefaults` 從 backend 自己的 `%APPDATA%\synology-git-backend\config.json`（`remoteHost`/`port`/`sshUser`/`sshKey`；環境變數 `SGB_CONFIG_PATH` 可覆寫路徑）補齊，只讀這一份檔、不讀其他資產的 config；顯式參數永遠優先；`-RemoteRoot` 永遠不從 config 補、仍須明示；config 不存在或缺欄位時報錯並點名欄位與預期路徑；測試 `tests/identity-defaults.tests.ps1`（離線）與 `tests/identity-defaults-live.tests.ps1`（live，在 NAS 的 /tmp/sgb-* 拋棄式 repo 內執行、結束即移除，NAS 不可達時 SKIP）；v2.15.0（v2.15.0 新增 opt-in `sync-upload-ahead -TempWorktree`：NAS 主工作樹有無關髒改動時改走一次性 detached worktree 發布；僅在髒檔與上傳/刪除範圍重疊時拒絕；`-SkipRebase` 在此模式無效、NAS 本地分支會落後 origin 直到下次 pull（`read`/`verify-published`/`diff-paths`/`nas-rev-sync` 在此之前看到舊內容）、dirty probe 與建 worktree 之間有 TOCTOU 視窗、與 peer 共用 `.git` 的 ref/worktree 鎖仍可能衝突；稽核寫入 `publish-tempworktree-audit.log` 或 `-AuditLogPath`；wrapper 一律傳 `-Force`；預設行為不變；v2.14.1 為 publish 大量 `-Paths` 分塊；v2.14.0 為 `remove`/`remove-commit` 順手清掉變空的父目錄、`write`/`write-commit` 上傳後驗證遠端檔案大小；v2.12.0 新增 `nas-rev-sync`/`nas-commit-native`/`sync-upload-ahead` 三個動作時 bump；v2.13.0 為 publish 已 staged 刪除／rename 舊路徑修復；v2.13.1 為 Git Bash `-RemoteRoot` 路徑被 MSYS 改寫的自動還原；v2.13.2 為 Git Bash 本機路徑參數 `/c/...` 自動轉 `C:\...`）
skill/synology-git-backend/README.md: - MEMORY `[[reference-asset-storage-path-synology-git-backend-script]]` 是本機安裝路徑的權威來源；原本記載在此的兩筆舊 MEMORY slug 經 2026-10-02 全文搜尋確認已不存在、已從 SKILL.md 的 Related MEMORY slugs 表移除（細節見 SKILL.md 同表下方附註）；呼叫慣例請見本檔下方「呼叫慣例與已知陷阱」一節
skill/synology-git-backend/README.md: - Action 選擇與阻擋處理（SPEC 第 4 節；表格與完整規則在 SKILL.md「Action selection」）：單檔更新用 `write`、單檔上傳＋提交＋發布用 `write-commit`、單路徑刪除並發布用 `remove-commit`、多檔批次發布用 `push-files`、多檔上傳 NAS 成單一 commit 用 `sync-upload-ahead`、提交遠端既有的指定路徑用 `publish -Paths`、驗證第二跳用 `verify-published`、檢查 NAS 工作樹用 `nas-rev-sync`；範圍外 dirty files 預設停止，`-IgnoreNoise` 與 `-Force` 是不同的旗標、都不是一般故障排除手段，失敗時只照結果的 `safe_next_action` 做下一步，不改用 `-Force`、盲目重試、換 action 或加寬 allow rule；呼叫端只在結果 `published: true` 且 `verified: true`、並且 `verify-published`（NAS 工作樹用 `nas-rev-sync`）通過後才可回報任務完成；後端結果的 `status: COMPLETED` 是 action status（該 action 自己的步驟做完），不是呼叫端的 completion claim：`COMPLETED` 且 `published: false` 表示什麼都沒發布（dry-run rehearsal、`merge-ff`、`write` 等），push 後探測未確認上游 tip 則回 `PARTIAL` / `PUBLISHED_UNVERIFIED`；`-Force` 只跳過三個拒絕（`.basehash` 基準檢查、`move` 目的地已存在、`archive-plan` 同日碰撞），不豁免 upload-guard
skill/synology-git-backend/README.md: - Git Bash 呼叫本工具不需要 `export MSYS_NO_PATHCONV=1`／`MSYS2_ARG_CONV_EXCL='*'` 前綴（SKILL.md「呼叫慣例」）：`-RemoteRoot` 被 MSYS 改寫時由 `Resolve-RemoteRoot` 自動還原（v2.13.1+），本機路徑參數 `-LocalFile`/`-MessageFile`/`-SshKey`/`-FileMapFile`/`-AuditLogPath` 若收到 `/c/...` 由 `Resolve-LocalPath` 自動轉成 `C:\...`（v2.13.2+）；只有 `/tmp` 開頭的 `-RemoteRoot` 要寫成 `//tmp/...`
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/README.md: - 資產骨架符合 [[asset-set]] v0.9+ functional-kind 三檔（README.md / USER-PROMPT.md / SKILL.md），不保留 CHANGELOG.md / CHECKLIST.md / PURPOSE.md / KNOWLEDGE.md（git history 是 audit trail；caveat 一律進個人 LLM wiki，asset-set v0.8.0 起 KNOWLEDGE.md 退役）
skill/synology-git-backend/README.md: - `synology-git-backend.ps1` 提供 41 個契約動作（status / read / write / list / remove / move / publish / describe / rev-parse / diff-paths / find / grep / log / archive-plan / revert-and-sync / push-files / verify-published / delete-branch / write-commit / remove-commit / nas-rev-sync / nas-commit-native / sync-upload-ahead / rebase-continue / merge-ff / fetch-upstream-ref / realign-main-tree / reclaim-uploads / branch-heads / push-branch / snapshot-backup / archive-branch / bundle-branch / retire-branch / queue-hold / queue-release / sync-local-clone / record-note / stash-list / stash-show / stash-drop），寫入類動作全部帶 baseline-guard（`remove`/`remove-commit`/`nas-commit-native` 除外——刪除操作、以及直接 commit 既有 dirty 內容的操作，沒有單一「新內容」blob 可比對雜湊，語意由 SKILL.md 定義）
skill/synology-git-backend/README.md: - Header 版本、`describe` 輸出的 `version`、SKILL.md frontmatter `version` 三處必須一致；三者目前已一併收斂到 v2.36.0（v2.36.0：`record-note` 新增 `-Result FAIL:<CODE>`，失敗寫成 `FAIL:<CODE>` 列、不給時仍是 NOTE，其他值一律 ARGUMENT_INVALID 不寫列，表不可用時進 backlog 結果不變；）v2.35.0（v2.35.0：新增唯讀 `stash-list`／`stash-show` 與受保護的 `stash-drop`；`stash-show` 逐檔比對 stash（含 `stash^3` 未追蹤檔）與 NAS 工作樹、上游 tip，新內容相同或刪除型已不存在就算已存在，輸出每檔 `present` 與整份 `all_present`；`stash-drop -Ref <完整 sha>` 重新比對，只有 `all_present` 為 true 才丟，其餘 BLOCKED 不動 stash；）v2.34.0（v2.34.0：新增 `sync-local-clone`（realign → 驗證發布 sha 在 origin/master → 建 backup branch → 才 reset 本機 clone，任一步失敗不動 clone 並寫「git 排隊」表）與 `record-note`（`-Summary`／`-Detail` 寫一列 NOTE，密碼類字串先遮掉），測試 `tests/sync-local-clone-record-note.tests.ps1`；v2.33.0：git 排隊分頁加 I..M 欄，見下方 v2.33.0 條；v2.32.0：新增 git 排隊試算表（`git-queue-sheet.ps1`，見下一條）與 `queue-hold`／`queue-release` 兩個動作，測試 `tests/git-queue-sheet.tests.ps1`、`tests/self/git-queue-sheet-v2320.ps1`；v2.31.0：新增 `bundle-branch`（把 NAS 分支存成可還原驗證過的 git bundle 到 `/home/jenkins/git-bundles/<repo>/`）與 `retire-branch`（不 force、tip 必須吻合，在上游與 NAS 一起刪分支）；測試 `tests/bundle-retire.tests.ps1`；v2.30.0：新增 `snapshot-backup`（把 NAS 工作樹未 commit 的內容以暫存 index 備份成 `backup/pre-sync-<ts>` 分支並推上游驗證，`-Align` 另存 tar 後把工作樹清乾淨）與 `archive-branch`（不會 merge 的分支在 NAS 與上游改名為 `archive/<b>`，驗證後才刪舊名，內容不丟）；git-fix 不再需要原生 ssh；測試 `tests/snapshot-archive.tests.ps1`；v2.29.0：新增唯讀 `branch-heads`（列出 NAS 工作樹與上游的 `refs/heads`）與 `push-branch`（不 force，把指定分支在 NAS 與上游補成同一個 SHA，分歧、缺漏、被 secret scanner 擋都失敗且不動兩邊）；測試 `tests/branch-sync.tests.ps1`；v2.28.0：新增 `reclaim-uploads`——`push-files` 留在 NAS 主樹的自己的殘留，僅在工作副本與呼叫端本機檔逐位元相同時才還原／移除，任何一條無法證明是自己的就整批 BLOCKED 不動；測試 `tests/self/reclaim-uploads-behavior.ps1`、`tests/reclaim-uploads.tests.ps1`；v2.27.0：新增 `realign-main-tree`——分歧的 NAS 主工作樹，逐 commit 逐檔證明本地獨有 commit 的內容上游已有同一份 blob 才對齊到上游 tip，否則停下並列出差異，測試 `tests/self/realign-main-tree-behavior.ps1`、`tests/realign-main-tree.tests.ps1`；v2.26.0：帶 `-BaseCommit` 時上傳守門只看上游、不再看 `.basehash` sidecar，缺 sidecar、sidecar 過時或殘留舊 sidecar 都不再被拒，新測試 `tests/sidecar-free-upload.tests.ps1`；前一版 v2.25.0 讓 `fetch-upstream-ref` 與 `merge-ff` 取得真正的上游 tip：NAS 主工作樹落後時報 `MAIN TREE LAGS UPSTREAM`，`merge-ff` 以 HEAD 實測核對；前一版 v2.24.1 為 SPEC gate 最終修正：所有重試路徑先查狀態再動作（revert-and-sync、rebase-continue、merge-ff、delete-branch 無事可做回 ALREADY_SYNCED，detached push 與 temp-worktree 建立重試先探測），push 後探測未確認上游 tip 的發布回 PARTIAL / PUBLISHED_UNVERIFIED 而非 COMPLETED，SKILL.md 的 `-Force` 與 COMPLETED 敘述更正，新增 permission hook 呼叫形式測試；v2.24.0 為文件與死碼清理：移除只作用於舊 claude-skills repo 的 taxonomy rule engine 與 auto-skill-sync 死碼、companion 腳本退役移入 `archive/`、SKILL.md 新增 action 選擇表，各 action 行為不變；publish 的 pull 步驟自 AC5 起不再使用 `--autostash`（下列 v2.17.0／v2.18.1 為當時的歷史描述）；v2.23.0 在 `sync-upload-ahead` 發布成功後，對 FileMap 的 `local` 若是本機 clone 內該已發布路徑的工作副本且 blob 與發布 commit 相同就還原（印 `RESTORED:`），blob 不同只印 `LEFT:` 不動，發布流程不再在 clone 留下已發布檔的未提交副本，測試 `tests/self/publish-restore-local-copy.ps1`；v2.22.1 修正 `fetch-upstream-ref` 在沒有 config.json、不帶身分參數時仍先讀身分設定而失敗：local-only 判斷移到讀 config 之前，其他 action 行為不變，測試 `tests/self/fetch-upstream-ref-no-identity-config.ps1`；v2.22.0 新增 Upload guard（見下一條）；v2.21.0 新增 Upstream baseline rule（見下一條）；v2.20.0 新增 `read -Ref`：`-Action read -Ref <ref>` 讀取該 ref 已 commit 的內容並登記同一基準的 baseline，詳見下一條；v2.19.0 新增 `merge-ff`：NAS 主工作樹乾淨時，用 `git merge --ff-only` 把 NAS 側分支（裸名稱）或剛 fetch 的上游（`origin/<目前分支>`）快轉進目前分支，不 push；髒樹、detached HEAD、分支不存在、非 HEAD 後代一律拒絕；`delete-branch` 遇到上游沒有的 NAS 專屬分支時略過第二跳、仍刪本地；測試 `tests/merge-ff.tests.ps1`（live NAS 拋棄式 repo）；v2.18.1 為 `rebase-continue` 推送補強：卡住期間上游前進導致 push 被拒時，照 publish 的 pull 步驟（`pull --rebase --autostash`）整合一次再推，整合又衝突就停在 rebase 中並列出未合併檔，改好後再跑一次；已無 rebase 但有未推 commit 時直接走推送段、不需 `-Paths`；測試 `tests/rebase-continue.tests.ps1` R5／R6；v2.18.0 新增 `rebase-continue`：NAS 主工作樹停在 rebase 衝突時，先用 `write` 把衝突檔改好，再用本動作收尾；`-Paths` 必須剛好等於未合併檔清單、檔內不得殘留衝突標記，才會 `git add`＋`rebase --continue`＋依分支名 push，取代「請使用者允許原生 ssh」；測試 `tests/rebase-continue.tests.ps1`（live NAS 拋棄式 repo）；v2.17.1 為純文件：SKILL.md 新增 Bash 工具呼叫慣例——一律以 `powershell -NoProfile -File "<入口>" -Action ...` 直接呼叫入口，不用變數前綴＋`-Command "& $backend"`、不加 `export MSYS_NO_PATHCONV` 前綴，才會命中既有 `-File` allow rule，不新增任何 allow rule；測試 `tests/self/synology-git-backend-call-convention-v2171.ps1`；v2.17.0 為 publish 的 pull 步驟改成 `git pull --rebase --autostash origin <目前分支>`：peer session 的 unstaged／staged 髒檔不再造成 `cannot pull with rebase: You have unstaged changes`，多值 `branch.<n>.merge` 不再出現 `Cannot rebase onto multiple branches`；push 同樣指定分支名（含 `-SkipRebase`／staged 殘留而跳過 rebase 時，只要分支存在於 origin）；detached HEAD 或分支不在 origin 時退回不帶分支名的 `--autostash` 並印 WARNING；autostash 無法乾淨還原時保留 stash 並印 WARNING、commit 仍會推送；peer 原本已 staged 的變更經 autostash 還原後變成 unstaged（內容與刪除都保留，只是 index 狀態需重新 add）；`-SkipRebase` 不跑 pull 的行為不變；測試 `tests/publish-pull-autostash.tests.ps1`（live NAS 拋棄式 repo）；v2.16.0 新增連線參數預設身分：`-RemoteHost`/`-Port`/`-SshUser`/`-SshKey` 省略時由 `identity-defaults.ps1` 的 `Resolve-IdentityDefaults` 從 backend 自己的 `%APPDATA%\synology-git-backend\config.json`（`remoteHost`/`port`/`sshUser`/`sshKey`；環境變數 `SGB_CONFIG_PATH` 可覆寫路徑）補齊，只讀這一份檔、不讀其他資產的 config；顯式參數永遠優先；`-RemoteRoot` 永遠不從 config 補、仍須明示；config 不存在或缺欄位時報錯並點名欄位與預期路徑；測試 `tests/identity-defaults.tests.ps1`（離線）與 `tests/identity-defaults-live.tests.ps1`（live，在 NAS 的 /tmp/sgb-* 拋棄式 repo 內執行、結束即移除，NAS 不可達時 SKIP）；v2.15.0（v2.15.0 新增 opt-in `sync-upload-ahead -TempWorktree`：NAS 主工作樹有無關髒改動時改走一次性 detached worktree 發布；僅在髒檔與上傳/刪除範圍重疊時拒絕；`-SkipRebase` 在此模式無效、NAS 本地分支會落後 origin 直到下次 pull（`read`/`verify-published`/`diff-paths`/`nas-rev-sync` 在此之前看到舊內容）、dirty probe 與建 worktree 之間有 TOCTOU 視窗、與 peer 共用 `.git` 的 ref/worktree 鎖仍可能衝突；稽核寫入 `publish-tempworktree-audit.log` 或 `-AuditLogPath`；wrapper 一律傳 `-Force`；預設行為不變；v2.14.1 為 publish 大量 `-Paths` 分塊；v2.14.0 為 `remove`/`remove-commit` 順手清掉變空的父目錄、`write`/`write-commit` 上傳後驗證遠端檔案大小；v2.12.0 新增 `nas-rev-sync`/`nas-commit-native`/`sync-upload-ahead` 三個動作時 bump；v2.13.0 為 publish 已 staged 刪除／rename 舊路徑修復；v2.13.1 為 Git Bash `-RemoteRoot` 路徑被 MSYS 改寫的自動還原；v2.13.2 為 Git Bash 本機路徑參數 `/c/...` 自動轉 `C:\...`）
skill/synology-git-backend/README.md: - MEMORY `[[reference-asset-storage-path-synology-git-backend-script]]` 是本機安裝路徑的權威來源；原本記載在此的兩筆舊 MEMORY slug 經 2026-10-02 全文搜尋確認已不存在、已從 SKILL.md 的 Related MEMORY slugs 表移除（細節見 SKILL.md 同表下方附註）；呼叫慣例請見本檔下方「呼叫慣例與已知陷阱」一節
skill/synology-git-backend/README.md: - Action 選擇與阻擋處理（SPEC 第 4 節；表格與完整規則在 SKILL.md「Action selection」）：單檔更新用 `write`、單檔上傳＋提交＋發布用 `write-commit`、單路徑刪除並發布用 `remove-commit`、多檔批次發布用 `push-files`、多檔上傳 NAS 成單一 commit 用 `sync-upload-ahead`、提交遠端既有的指定路徑用 `publish -Paths`、驗證第二跳用 `verify-published`、檢查 NAS 工作樹用 `nas-rev-sync`；範圍外 dirty files 預設停止，`-IgnoreNoise` 與 `-Force` 是不同的旗標、都不是一般故障排除手段，失敗時只照結果的 `safe_next_action` 做下一步，不改用 `-Force`、盲目重試、換 action 或加寬 allow rule；呼叫端只在結果 `published: true` 且 `verified: true`、並且 `verify-published`（NAS 工作樹用 `nas-rev-sync`）通過後才可回報任務完成；後端結果的 `status: COMPLETED` 是 action status（該 action 自己的步驟做完），不是呼叫端的 completion claim：`COMPLETED` 且 `published: false` 表示什麼都沒發布（dry-run rehearsal、`merge-ff`、`write` 等），push 後探測未確認上游 tip 則回 `PARTIAL` / `PUBLISHED_UNVERIFIED`；`-Force` 只跳過三個拒絕（`.basehash` 基準檢查、`move` 目的地已存在、`archive-plan` 同日碰撞），不豁免 upload-guard
skill/synology-git-backend/README.md: - Git Bash 呼叫本工具不需要 `export MSYS_NO_PATHCONV=1`／`MSYS2_ARG_CONV_EXCL='*'` 前綴（SKILL.md「呼叫慣例」）：`-RemoteRoot` 被 MSYS 改寫時由 `Resolve-RemoteRoot` 自動還原（v2.13.1+），本機路徑參數 `-LocalFile`/`-MessageFile`/`-SshKey`/`-FileMapFile`/`-AuditLogPath` 若收到 `/c/...` 由 `Resolve-LocalPath` 自動轉成 `C:\...`（v2.13.2+）；只有 `/tmp` 開頭的 `-RemoteRoot` 要寫成 `//tmp/...`
skill/synology-git-backend/SKILL.md: 1. Read `README.md` to confirm what "done" looks like for the current session.
skill/synology-git-backend/SKILL.md: 2. If the current task conflicts with `README.md` bullets, stop and clarify with the user before proceeding.
skill/synology-git-backend/SKILL.md: 1. Read `README.md` -- understand the intended outcome for this session.
skill/synology-git-backend/SKILL.md: 3. Self-review against `README.md`'s goal bullets before declaring done.
skill/synology-git-backend/SKILL.md: description: PowerShell script asset -- synology-git backend for asset-storage-path. Main entry is `synology-git-backend.ps1`; SKILL.md documents capabilities.
skill/synology-git-backend/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-git-backend.ps1` and its 41 contract actions; this SKILL.md is the entry map, not the runtime.
skill/synology-git-backend/SKILL.md: This script always lives alongside this SKILL.md under `.claude\skills\synology-git-backend\`; resolve it relative to `$env:USERPROFILE` rather than hand-typing an absolute path -- that way it keeps working across machines and accounts, and across future relocations.
skill/synology-git-backend/SKILL.md: 5. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
skill/synology-git-backend/SKILL.md: description: PowerShell script asset -- synology-git backend for asset-storage-path. Main entry is `synology-git-backend.ps1`; SKILL.md documents capabilities.
skill/synology-git-backend/SKILL.md: This asset is a script bundle. The AI-facing capability is `synology-git-backend.ps1` and its 41 contract actions; this SKILL.md is the entry map, not the runtime.
skill/synology-git-backend/SKILL.md: This script always lives alongside this SKILL.md under `.claude\skills\synology-git-backend\`; resolve it relative to `$env:USERPROFILE` rather than hand-typing an absolute path -- that way it keeps working across machines and accounts, and across future relocations.
REFERENCED-FILES:
commands/auto-project-run.md
commands/close-check-rumi.md
commands/memory-consolidate.md
project/space-install/README.md
README.md
skill/auto-project-run/README.md
skill/auto-project-run/SKILL.md
skill/close-check-rumi-scan/README.md
skill/close-check-rumi-scan/SKILL.md
skill/git-fix/SKILL.md
skill/permission-lifecycle/archive/v1.1.0/README.md
skill/permission-lifecycle/archive/v1.1.0/SKILL.md
skill/permission-lifecycle/archive/v1.2.0/README.md
skill/permission-lifecycle/archive/v1.2.0/SKILL.md
skill/permission-lifecycle/archive/v1.2.1/README.md
skill/permission-lifecycle/archive/v1.2.1/SKILL.md
skill/permission-lifecycle/archive/v1.3.0/README.md
skill/permission-lifecycle/archive/v1.3.0/SKILL.md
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
CHECK-REFERENCES: exit=0 paths=7 files=28
```
exit=0

Label: run-self-tests-pl
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-framework/skills/execute-item/script/run-self-tests.ps1 -AssetPath C:/Users/User/.claude/agent-space-rumi/skill/permission-lifecycle
```text
GREEN _common.ps1
GREEN run-all.ps1
GREEN test-add-rule.ps1
GREEN test-ascii.ps1
GREEN test-audit-closure.ps1
RED test-autoallow.ps1: reads outside the repo ('C:/x'); a self-test only reads files committed inside the repo
RED test-data-dir.ps1: reads outside the repo ('C:\fake-home'); a self-test only reads files committed inside the repo
RED test-delete-authorization.ps1: reads outside the repo ('C:/x/skills/synology-agent-script/synology-agent-script.ps1'); a self-test only reads files committed inside the repo
GREEN test-deploy.ps1
GREEN test-docs.ps1
RED test-force-standing-auth.ps1: reads outside the repo ('C:/x/skills/synology-git-backend/synology-git-backend.ps1'); a self-test only reads files committed inside the repo
GREEN test-gitignore.ps1
GREEN test-layout.ps1
GREEN test-merge-content.ps1
GREEN test-project-rules.ps1
GREEN test-rule-count.ps1
RED test-scratch-filter.ps1: reads outside the repo ('C:\ClaudeCode\tmp\d$_\f$_.md'); a self-test only reads files committed inside the repo
GREEN test-segments.ps1
RED test-uncheckable.ps1: reads outside the repo ('C:\x\y.ps1'); a self-test only reads files committed inside the repo
SELF-TESTS: run=19 green=13 red=6
SELF-TESTS-EXIT: 1
```
exit=1

Label: run-self-tests-pl-2
Recorded command: powershell -NoProfile -File C:/Users/User/.claude/agent-framework/skills/execute-item/script/run-self-tests.ps1 -AssetPath C:/Users/User/.claude/agent-space-rumi/skill/permission-lifecycle
```text
GREEN _common.ps1
GREEN run-all.ps1
GREEN test-add-rule.ps1
GREEN test-ascii.ps1
GREEN test-audit-closure.ps1
RED test-autoallow.ps1: reads outside the repo ('C:/x'); a self-test only reads files committed inside the repo
RED test-data-dir.ps1: reads outside the repo ('C:\fake-home'); a self-test only reads files committed inside the repo
GREEN test-delete-authorization.ps1
GREEN test-deploy.ps1
GREEN test-docs.ps1
RED test-force-standing-auth.ps1: reads outside the repo ('C:/x/skills/synology-git-backend/synology-git-backend.ps1'); a self-test only reads files committed inside the repo
GREEN test-gitignore.ps1
GREEN test-layout.ps1
GREEN test-merge-content.ps1
GREEN test-project-rules.ps1
GREEN test-rule-count.ps1
RED test-scratch-filter.ps1: reads outside the repo ('C:\ClaudeCode\tmp\d$_\f$_.md'); a self-test only reads files committed inside the repo
GREEN test-segments.ps1
RED test-uncheckable.ps1: reads outside the repo ('C:\x\y.ps1'); a self-test only reads files committed inside the repo
SELF-TESTS: run=19 green=14 red=5
SELF-TESTS-EXIT: 1
```
exit=1















## 2026-10-28 /auto-project-run 合併

下列 item 與本項可一起處理，已併入本項（原 item 封存為 `merged-`）：
- [todo-backlog-local-file-delete-capability](../archive/merged-backlog-local-file-delete-capability.md)：本機刪除能力（新 action 與守門清單）；與一次性授權同一個 delete-guard 缺口

## Contract review log

Dispatch issued for round 1.

### Contract review round 1

```text
contract-review-1 | yes | evidence: todo-backlog-delete-action-authorization.md:42-50 against the correspondence table at :77-87, scope exclusions at :75 | deviation:
contract-review-2 | no | evidence: todo-backlog-delete-action-authorization.md:72 (criterion 11), :64 (criterion 3) | deviation: Criterion 11 first half names no script or test result and no exit code; criterion 3 has no enumerated set of parameters to test.
contract-review-3 | yes | evidence: todo-backlog-delete-action-authorization.md:62-73 | deviation:
```

Verdict: CONTINUE (round 1, no on question 2)
Script output (exit 1): CONTINUE: round 1, no on question 2; amend the Contract (SKILL section 15 point 6), run check-contract-ready.ps1, commit, then -Dispatch for a new fresh reviewer

Dispatch issued for round 2.

### Contract review round 2

```text
contract-review-1 | yes | evidence: todo-backlog-delete-action-authorization.md:42-50 against :77-87, :75 | deviation:
contract-review-2 | no | evidence: todo-backlog-delete-action-authorization.md:69-70 (criteria 8, 9), :73 (criterion 12), :72 (criterion 11) | deviation: Criteria 8, 9 and 12 make the reviewer read a count or a value from output without a stored per-item label.
contract-review-3 | yes | evidence: todo-backlog-delete-action-authorization.md:62-73 | deviation:
```

Verdict: CYCLE-END (round 2, no on question 2; (a) the no count (1) is not lower than the previous round's (1))
Script output (exit 4): CYCLE-END: round 2, no on question 2; (a) the no count (1) is not lower than the previous round's (1); this cycle has ended (SPEC section 5)
NEXT: write a non-empty '## Handoff record' section in the item (each round's result and reason, one 'Tried: <approach>' line per approach tried, the suggested next step); then a new agent runs -Dispatch -Approach <an approach not tried yet> to start the next cycle; do not judge this rule not applicable

Takeover cycle 1 started. Approach: relabel every output-read criterion with a stored record-command label, reviewer reads labels only

Dispatch issued for round 1.

### Contract review round 1

```text
contract-review-1 | yes | evidence: todo-backlog-delete-action-authorization.md:42-50 against :77-87, :75 | deviation:
contract-review-2 | no | evidence: todo-backlog-delete-action-authorization.md:69 (criterion 8), :70 (criterion 9), :72 (criterion 11) | deviation: Criteria 8, 9 and 11 read a grep count tied only to a label; each could be the exit code of a named test.
contract-review-3 | yes | evidence: todo-backlog-delete-action-authorization.md:62-73 | deviation:
```

Verdict: CONTINUE (round 1, no on question 2)
Script output (exit 1): CONTINUE: round 1, no on question 2; amend the Contract (SKILL section 15 point 6), run check-contract-ready.ps1, commit, then -Dispatch for a new fresh reviewer

Dispatch issued for round 2.

### Contract review round 2

```text
contract-review-1 | yes | evidence: todo-backlog-delete-action-authorization.md:42-50 against :77-87, :75 | deviation:
contract-review-2 | yes | evidence: todo-backlog-delete-action-authorization.md:62-73; criteria 1-6, 8, 9, 11 by test exit code, 7 by run-all exit code, 9 RED lists, 10, 12 by record-command labels | deviation:
contract-review-3 | yes | evidence: todo-backlog-delete-action-authorization.md:62-73 | deviation:
```

Verdict: PASS (round 2, all three questions yes)
Script output (exit 0): PASS: round 2, all three questions yes; the Contract is fixed for the run
Contract hash at PASS: 7c7db0f3cc257cbd

- b1 execute-item COMPLETE record (exec-20261129-delete-action-authorization):
2026-11-28T19:03:02Z	exec-20261129-delete-action-authorization	COMPLETE	items=83	user_prompt_hash=21aba29b

## Final check log

### Final check round 1

```text
qa-15.1 | yes | evidence: hook rule (c) lines 201-236; test c1 cases PASS | deviation:
qa-15.2 | yes | evidence: hook rule (c) uuid once-only; test c2 cases PASS | deviation:
qa-15.3 | yes | evidence: test c3 six parameter cases PASS | deviation:
qa-15.4 | yes | evidence: test c4 AskUserQuestion and non-human origin denied | deviation:
qa-15.5 | yes | evidence: test c5 fail-closed cases PASS | deviation:
qa-15.6 | yes | evidence: test-delete-authorization.ps1 lines 68-70, c6 cases PASS | deviation:
qa-15.7 | yes | evidence: run-all ALL: PASS, baseline-permission-lifecycle ALL: PASS, test-ascii PASS | deviation:
qa-15.8 | yes | evidence: test-delete-authorization c8 PASS, test-docs PASS, SKILL.md v1.25.0 | deviation:
qa-15.9 | yes | evidence: sas SKILL.md line 323 section; after-sas-self-tests-4 REDs equal baseline-sas-self-tests | deviation:
qa-15.10 | yes | evidence: ascii-check and ascii-check-2 no non-ASCII bytes | deviation:
qa-15.11 | yes | evidence: rule (c) markers lines 201-236, c11 PASS | deviation:
qa-15.12 | yes | evidence: publish-out-3 and publish-out-4 verified:true, deploy-version v1.25.0, live-hook-deny deny | deviation:
qa-16 | yes | evidence: correspondence table item lines 77-87, contract-ready GREEN | deviation:
qa-17 | yes | evidence: branch b1 COMPLETE, _audit.log line 347 | deviation:
qa-18 | yes | evidence: versions bumped, run-all-4 PASS, after-sas-self-tests-4 same REDs as baseline, check-references-3 exit 0 | deviation:
qa-19 | yes | evidence: 11 changed paths all inside Contract scope | deviation:
qa-20 | yes | evidence: STATE.md line 294 row links to the item, todo- prefix | deviation:
qa-21 | yes | evidence: no mechanism added that replaces a check; pinned tests only widened | deviation:
note | State Tracker line still says sas stays v1.8.0; superseded by Session Log, not a product defect | evidence: item line 106
note | first publish-out lacks verified:true; later publish-out-3 and publish-out-4 have it | evidence: item lines 503, 550, 1222
note | run-self-tests-pl-3 REDs are reads-outside-repo tests not in the diff | evidence: item run-self-tests-pl-3
```

Verdict: PASS (round 1, all 18 questions yes)
Script output (exit 0): PASS: round 1, all 18 questions yes; go on to the closeout (project-run SKILL section 9)
