---
status: todo
priority: high
original_date: 2026-10-29
source: /project-run 2026-10-29（git-sync-upload-ahead v1.4.0 的設計限制）
---

# 【高優先權】git-sync-upload-ahead 仍把本機 clone 的 origin（NAS 主樹）當真實上游的代理，主樹一壞整串流程就沒有出路

## 現象

v1.4.0 能處理「主樹落後」（`merge-ff` 追上），但主樹 ahead 或分岔時，`Assert-UploadBaseIsRealTip` 回 `NOT PUSHED TO UPSTREAM` 就停，訊息只有「run verify-published」，沒有可走的下一步。2026-10-29 收尾發布時只能手動呼叫 backend `sync-upload-ahead -TempWorktree -BaseCommit <上游已含的 commit>` 走過去（只上傳自己專案的檔案）。

## 根因與要補的機制

- 上傳基底與本機對齊都取自 `origin/<branch>`，也就是主樹，所以依賴主樹健康。
- 該改成：基底取真實上游 tip（backend 的 `fetch-upstream-ref` 私有 ref），對齊本機也用它；發布因此不依賴主樹。不新增 backend 動作，只改 wrapper 的取值來源。
- 拒絕若是確定性的（主樹 ahead／分岔）就不是可重試的錯誤：訊息要照 SPEC §6 給唯一的 `safe_next_action`，並標明不要重試（SPEC §2.3）。同日我重跑 wrapper 加 sleep 等待好幾次，就是訊息沒說清楚造成的。

## 建議下一步

改 wrapper 與 `tests/git-sync-upload-ahead.tests.ps1`（夾具加「主樹 ahead／分岔」案例，先紅再綠），版本 v1.5.0。走 `/project-run` 前先過 simply-check。

## 處理前要先過 simply-check

使用者 2026-10-29 指示：處理本項之前，要先經 `/home/jenkins/agent-framework/commands/simply-check.md`（`/simply-check`）檢查：由 fresh 唯讀 subagent 回答「本項提的每個限制或機制是否都指向 SPEC 章節或使用者原話、且不能用刪除、合併或『不檢查』註明來取代」。`no` 的部分先刪掉或補出處，不新增機制補償（`[[simply-check]]` Fixing a no）。檢查結果記進本 item 的 Session Log，再走 `/project-run`。

## 本地佇列

執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-wrapper-trusts-origin-as-upstream-20261029.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| todo-sgb-wrapper-trusts-origin-as-upstream-20261029-split | `delegate/todo-sgb-wrapper-trusts-origin-as-upstream-20261029-split/out/` | 待回收 |

## State Tracker

- 本地佇列：已回收 0、待回收 1、BLOCKED 0、取消 0；下一步：等佇列回收 todo-sgb-wrapper-trusts-origin-as-upstream-20261029-split
- 回收前不要自行製作

## 合併（2026-11-27，/auto-project-run review-7）

- merged：併入 [items/todo-sgb-fetch-upstream-ref-stale-when-clone-origin-is-nas-main-tree-20261025/item.md](../items/todo-sgb-fetch-upstream-ref-stale-when-clone-origin-is-nas-main-tree-20261025/item.md)；理由：同一個根因：把 NAS 主工作樹（origin）當成真正上游 git.synology.inc。
- 使用者 2026-11-27 AskUserQuestion 回答「合併成一項
並且可以參考 /git-fix 做修復方向」。
