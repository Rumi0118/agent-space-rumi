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

## State Tracker

- 目前階段：已記錄，待 /project-run。
