# /auto-project-run 撤下本地佇列的標記沒有失效條件，BLOCKED task 被永久當成「已交 /project-run」而不再上佇列（機制）

- 建立：2026-10-30（使用者在 agent-workspace-maintain 的 /auto-project-run review 結語後指示）
- 類型：一次性（修既有機制）
- 對象：`agent-space-rumi/commands/auto-project-run.md`（run-3、run-5、review-4）；`agent-framework/skills/local-queue/SKILL.md` 的 Handoff 段（另一個 repo，見建議下一步 3）

## 使用者原話（2026-10-30）

> 10 個 item 的 task 收回時都是 BLOCKED，已經從佇列撤下（purge）。這 10 個 item 都已交給 /project-run 自己做，所以沒有重新上佇列，也沒有切新的 task。各 task 的狀態寫在各 item 的 Session Log。
>
> 這不對，還是都要上佇列，等真的 project 實作到那一項再去停止
> 機制該怎麼改

（第一段是 Claude 的結語，使用者引用後回覆）對 Claude 提出的修改方向回答：

> 對 要照這樣做
> 記錄成 ITEM
> 給我 prompt

## 現象

2026-10-30 對 `/home/jenkins/agent-workspace/asset-maintain/agent-workspace-maintain` 跑 `/auto-project-run` review。到 review-4 時，有 10 個 item 的本地 task 收回後都是 `BLOCKED`。Claude 沒有依 Stuck 再上佇列，而是用 `queue.py purge` 撤下，也沒有切新的 task。

依據是 item 內的舊標記，由 2026-10-29 run-3 寫入：
- 「不等，/project-run 自做；結果不收回本項」
- 後來補成「item 已交 /project-run 自做，不再重上佇列」

但那一輪 `/project-run` 並沒有把這 10 項做完，都停在待裁決或 BLOCKED。

現行文字其實已經要求再上佇列：
- review-4「收」：`BLOCKED` 的依 Stuck 把失敗原因加進 task.md 再上佇列，沒有次數上限。
- review-5：本地佇列的 task 在 review 不撤下，由 run-3 處理。

## 根因

run-3 寫進 item 的撤下標記沒有失效條件。`/project-run` 沒跑到 DONE 時，標記還留著，下一輪 review 讀 item 時就把它當成永久狀態而跳過。2026-10-30 的簡化檢查有 14 項答 no，裡面多數是「待回收 1」和「結果不收回本項」互相衝突，根因相同。

## 修改方向（使用者 2026-10-30 同意）

1. **run-3**：撤下只對這一次 `/project-run` 有效。段內改寫成「本輪 run 撤下（日期）」，不寫「結果不收回本項」這類沒有期限的句子。
2. **run-5**：結果不是 DONE 時（未收斂、BLOCKED、加了待裁決），刪掉本輪的撤下標記，item 回到待辦。下一輪 review-4 照常收、切；失敗的 task 依 Stuck 再上佇列。
3. **review-4**：明寫 item 內「不再重上佇列」「已交 /project-run 自做」這類字樣不是跳過的理由。只有兩種情況不切新 task：
   - prefix 已是 `contract-`／`plan-`／`execute-`／`qa-`；
   - item 已封存。
4. **local-queue SKILL 的 Handoff 段**：補上取消只對當次 `/project-run` 有效、item 沒做完就回到待辦。

效果：task 一直留在佇列上，要等 run 模式真的輪到那一項，才在 run-3 停掉。

## 建議下一步

1. 依 [[asset-set]]＋[[execute-division]] 修改 `commands/auto-project-run.md` 的 run-3、run-5、review-4，並把上面的使用者原話照原文追加到 `skill/auto-project-run/USER-PROMPT.md`。
2. 修完後跑 `/simply-check` 檢查 `auto-project-run.md`：新的句子要指向本項的使用者原話，不能新增補償機制。
3. local-queue SKILL 在 agent-framework repo。先找出維護它的專案，到那裡開 item 或以日期段追加到既有 item，再把連結寫回本項。不在 agent-space-rumi 直接改。
4. 驗收：下一輪 `/auto-project-run /home/jenkins/agent-workspace/asset-maintain/agent-workspace-maintain` review-4，要把這 10 個 item 依 Stuck 寫明失敗原因、換新 task id 重新上佇列，不因 item 內的舊標記跳過：
   - `todo-01intro-install-update-repair-triad`
   - `todo-framework-lifecycle-selftest-baseline-reds-20261029`
   - `todo-state-md-format-leftovers-20261029`
   - `todo-framework-commands-stale-background-git-pull-ref`
   - `todo-deploy-item-batch-check-20260930`
   - `todo-install-direction-item6-third-party-fetch-backup`
   - `todo-deployed-commands-drift-install-blocked-by-dirty-clone`
   - `todo-deployed-copy-orphan-detection-20261019`
   - `todo-framework-lifecycle-clone-guard-hook-not-registered`
   - `todo-project-systematize-skill-extraction-planning-command`

   Task 檔還在 agent-workspace-maintain 的 `delegate/<task-id>/`，失敗原因在各 item 的 Session Log。

## Contract

目標：`/auto-project-run` run 模式 run-3 寫進 item 的撤下標記只對當次 `/project-run` 有效；沒做到 DONE 時標記被清掉、item 回到待辦，下一輪 review-4 照常收、切、把 BLOCKED 的 task 依 Stuck 再上佇列（使用者 2026-10-30 原話：「這不對，還是都要上佇列，等真的 project 實作到那一項再去停止」）。

必須存在的成果：

- `commands/auto-project-run.md` 的 run-3、run-5、review-4 三段改完。
- `skill/auto-project-run/USER-PROMPT.md` 追加本項使用者原話。
- local-queue SKILL Handoff 段的修改需求，已在維護它的專案（`token-saving`，agent-workspace）另開 item，連結寫回本項。

驗收標準：

1. `commands/auto-project-run.md` 的 run-3 段（`## run-3` 到下一個 `## `）含「本輪 run 撤下」且不含「不收回」；證據：對該段的 `grep` 結束碼，記在 `## Session Log`。
2. run-5 段寫明：結果不是 DONE（未收斂停止、BLOCKED、加了待裁決）時，刪掉「本輪 run 撤下」標記、item 回到待辦；證據：run-5 段含「刪掉」「本輪 run 撤下」「回到待辦」三詞，由總檢查 agent 讀 run-5 段判斷是否說的是這件事。
3. review-4 段寫明：item 內「不再重上佇列」「已交 /project-run 自做」這類字樣不是跳過的理由，且「只做收、不切」的情況除既有的「等使用者裁示」外，只有 prefix 為 `contract-`／`plan-`／`execute-`／`qa-` 與 item 已封存兩種；證據：review-4 段含「不是跳過的理由」與「已封存」兩詞，由總檢查 agent 讀該段判斷。
4. `skill/auto-project-run/USER-PROMPT.md` 末段以 2026-10-30 日期標記追加，且本項「使用者原話」段每一行引文都逐字出現在該檔；證據：逐行 `grep -F` 結束碼全為 0，記在 `## Session Log`。
5. 對 `commands/auto-project-run.md` 跑 `/simply-check`，run-3、run-5、review-4 三段本次新增或改寫的句子：每句都指向本項「使用者原話」段，且沒有新增補償機制；證據：simply-check 的逐題答案行記在 `## Session Log`，只評這三段。
6. 在 agent-workspace 的 `asset-maintain/token-saving/items/` 有一個 todo item 寫明 local-queue SKILL Handoff 段要補「取消只對當次 `/project-run` 有效、item 沒做完就回到待辦」，`STATE.md` 有它的索引列，且本項 `## 範圍外另開 item` 段有指向它的連結；證據：`check-state-items-consistency.ps1 -ProjectPath <token-saving 根目錄>` 的輸出沒有任何一行 ORPHANED、DANGLING、MISPLACED、COUNT-MISMATCH 點名這個新 item（以 `grep` 該 item 檔名的結束碼 1 判定，輸出記在 `## Session Log`），且本項 `## 範圍外另開 item` 段有指向它的連結。

使用者原話對照表：

| # | verbatim sentence | pointer |
|---|---|---|
| 1 | 10 個 item 的 task 收回時都是 BLOCKED，已經從佇列撤下（purge）。 | 範圍外：當輪的現況陳述，本項不改任何 task；那些 item 實際重新上佇列要等下一輪 review，見收尾後驗證 |
| 2 | 這 10 個 item 都已交給 /project-run 自己做，所以沒有重新上佇列，也沒有切新的 task。 | 範圍外：現況陳述；造成它的機制由本項的修改修掉，實際重新上佇列見收尾後驗證 |
| 3 | 各 task 的狀態寫在各 item 的 Session Log。 | 範圍外：現況陳述，不要求任何改動 |
| 4 | 這不對，還是都要上佇列，等真的 project 實作到那一項再去停止 | 1 to 3 |
| 5 | 機制該怎麼改 | 1 to 6 |
| 6 | 對 要照這樣做 | 1 to 6 |
| 7 | 記錄成 ITEM | 範圍外：本 item 在 /project-run 開跑前已建立；local-queue 部分的另開 item 見驗收標準 6 |
| 8 | 給我 prompt | 範圍外：該 prompt 在開跑前已給出，是本 run 的輸入 |

收尾後驗證（不是驗收標準；收尾後由主 session 執行並記進 item）：下一輪 `/auto-project-run /home/jenkins/agent-workspace/asset-maintain/agent-workspace-maintain` 的 review-4 要把本項「建議下一步」第 4 點列的 10 個 item 依 Stuck 寫明失敗原因、換新 task id 重新上佇列，不因 item 內舊標記跳過。理由：要等下一輪 run 才成立。

## 範圍外另開 item

（待 local-queue SKILL Handoff 段的 item 建好後寫入連結。）

## State Tracker

- 目前階段：Dispatch；branch 1、2 COMPLETE，branch 3 未開始。
- Reuse 決定（2026-10-30）：延伸既有 `commands/auto-project-run.md` 與 `skill/auto-project-run/USER-PROMPT.md`，不新增 asset。
- Plan／切法：3 個 branch（execute-target `target-20261030-auto-project-run-withdraw`，baseline ref a7264ac）。
- 分支表：

| branch | 內容 | 狀態 |
|---|---|---|
| cmd-run3-run5-review4 | 改 run-3、run-5、review-4（標準 1、2、3、5） | COMPLETE |
| user-prompt-append | USER-PROMPT.md 追加原話（標準 4） | COMPLETE |
| file-token-saving-item | token-saving 另開 item（標準 6） | 待做 |
- 下一步：commit + publish branch 1、2，再做 branch 3。

## Session Log

Label: contract-ready
Recorded command: powershell -NoProfile -ExecutionPolicy Bypass -File C:/Users/Synology/.claude/skills/project-run/script/check-contract-ready.ps1 -ItemPath C:/Users/Synology/.claude/agent-space-rumi/project/space-install/items/todo-auto-project-run-queue-withdraw-only-for-current-run-20261030.md
```text
GREEN: Contract is ready (6 acceptance criteria, 8 correspondence rows)
```
exit=0
- PROJECT-RUN-MARK: start at=2026-10-30T15:55:56+08:00

Label: baseline-self-tests
Recorded command: powershell -NoProfile -ExecutionPolicy Bypass -File C:/Users/Synology/.claude/skills/execute-item/script/run-self-tests.ps1 -AssetPath C:/Users/Synology/.claude/agent-space-rumi/skill/auto-project-run
```text
GREEN self-test-item-scope-ownership.ps1
GREEN self-test-no-ask-allow-violation.ps1
GREEN self-test-simply-check-in-inventory.ps1
GREEN self-test-spec-change-asked-one-by-one.ps1
SELF-TESTS: run=4 green=4 red=0
SELF-TESTS-EXIT: 0
```
exit=0

Label: baseline-consistency
Recorded command: powershell -NoProfile -ExecutionPolicy Bypass -File C:/Users/Synology/.claude/skills/project-run/script/check-state-items-consistency.ps1 -ProjectPath C:/Users/Synology/.claude/agent-space-rumi/project/space-install
```text
ORPHANED: items/README.md
ORPHANED: archive/20260930-space-verify-install-publish-session.md
ORPHANED: archive/README.md
```
exit=1

Label: crit-1-and-4-greps
Recorded command: bash -- C:/ClaudeCode/work-pr/crit.sh
```text
== criterion 1 (run-3 section)
2
grep 本輪 run 撤下 exit=0
grep 不收回 exit=1 (expect 1)
== criterion 4 (per-line grep -F)
exit=0 | 10 個 item 的 task 收回時
exit=0 | 這不對，還是都要上佇
exit=0 | 機制該怎麼改
exit=0 | 對 要照這樣做
exit=0 | 記錄成 ITEM
exit=0 | 給我 prompt
```
exit=0


Label: branch-complete-lines
```text
2026-10-30T08:02:21Z	exec-20261030-withdraw-cmd-run3-run5-review4	COMPLETE	items=1	user_prompt_hash=cdf8c472
2026-10-30T08:03:55Z	exec-20261030-withdraw-user-prompt-append	COMPLETE	items=1	user_prompt_hash=cdf8c472
```

Label: simply-check (criterion 5, fresh read-only agent)
```text
simply-1 | yes | evidence: item.md:11-17 (使用者原話) 加上 item.md:38-47 (修改方向 1-3)，USER-PROMPT.md:154-167 | deviation: 無（agent 註記：review-4「item 已封存」項可能多餘，判為有出處）
```

## Contract review log

Dispatch issued for round 1.

### Contract review round 1

```text
contract-review-1 | yes | evidence: item file, 使用者原話 section against the 對照表 | deviation:
contract-review-2 | no | evidence: item file, 驗收標準 6 | deviation: criterion 6 cannot be decided objectively: the clause about no ORPHANED/DANGLING caused by this change names no baseline and not the script exit code
contract-review-3 | yes | evidence: item file, 驗收標準 2, 3 and 5 | deviation:
```

Verdict: CONTINUE (round 1, no on question 2)
Script output (exit 1): CONTINUE: round 1, no on question 2; amend the Contract (SKILL section 15 point 6), run check-contract-ready.ps1, commit, then -Dispatch for a new fresh reviewer

Dispatch issued for round 2.

### Contract review round 2

```text
contract-review-1 | yes | evidence: item file, 使用者原話 section against 對照表 rows 1-8 | deviation:
contract-review-2 | yes | evidence: item file, 驗收標準 1, 4, 6 grep exit codes; 2, 3, 5 named section and words | deviation:
contract-review-3 | yes | evidence: item file, 驗收標準 2, 3, 5 name the section to read and what counts as yes | deviation:
```

Verdict: PASS (round 2, all three questions yes)
Script output (exit 0): PASS: round 2, all three questions yes; the Contract is fixed for the run
