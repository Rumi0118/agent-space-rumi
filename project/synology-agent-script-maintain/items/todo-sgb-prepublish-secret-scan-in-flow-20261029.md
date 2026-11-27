---
status: todo
priority: high
original_date: 2026-10-29
source: /project-run 2026-10-29（另一個 agent 的 commit 被上游 secret 掃描擋下）
---

# 【高優先權】發布前沒有本機 secret 字樣檢查，commit 被上游擋下後才改寫歷史，造成主樹分岔

## 現象

另一個 agent 的 `project-run` commit 含 secret-like 字樣，上游掃描擋下，該 agent 連改 3 次 commit 重寫歷史（`3c55a02`、`0e2bfdd` 等），NAS 主樹因此與上游分岔（見 `[[todo-sgb-no-action-to-realign-diverged-main-tree-20261029]]`）。

## 根因與要補的機制

- PREFLIGHT（SPEC §3）沒有「上傳內容是否會被上游掃描擋下」的檢查，錯誤到了 push 才發生，且發生在已經 commit 的主樹上。
- 該在 `sync-upload-ahead`／wrapper 的上傳前，對要上傳的內容跑與上游相同的 secret 規則（先查上游掃描器實際用什麼規則），命中就在上傳前停下並列出行號，不 commit、不 push。

## 建議下一步

先查上游 secret 掃描的規則來源；能取得才做，取不到就只記錄、不憑猜測寫規則（不新增沒有出處的限制）。走 `/project-run` 前先過 simply-check。

## 處理前要先過 simply-check

使用者 2026-10-29 指示：處理本項之前，要先經 `/home/jenkins/agent-framework/commands/simply-check.md`（`/simply-check`）檢查：由 fresh 唯讀 subagent 回答「本項提的每個限制或機制是否都指向 SPEC 章節或使用者原話、且不能用刪除、合併或『不檢查』註明來取代」。`no` 的部分先刪掉或補出處，不新增機制補償（`[[simply-check]]` Fixing a no）。檢查結果記進本 item 的 Session Log，再走 `/project-run`。

## 本地佇列

執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-prepublish-secret-scan-in-flow-20261029.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| todo-sgb-prepublish-secret-scan-in-flow-20261029-split | `delegate/todo-sgb-prepublish-secret-scan-in-flow-20261029-split/out/` | 待回收 |

## 執行指示

（2026-11-27，/auto-project-run review-5）

# 第 1 段：發布前在流程內做與上游相同的 secret 掃描

- 目標：發布前在流程內做與上游相同的 secret 掃描。
- 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。
- 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa。
- 做法：動手前先依 `[[simply-check]]`「Fixing a no」刪掉 item 裡沒有出處的限制，再依剩下的內容做。 先取得上游掃描規則來源；取不到就只在 item 記錄、不實作。
- 已裁決：（無）

## State Tracker

- 本地佇列：已回收 0、待回收 1、BLOCKED 0、取消 0；下一步：等佇列回收 todo-sgb-prepublish-secret-scan-in-flow-20261029-split
- 回收前不要自行製作
