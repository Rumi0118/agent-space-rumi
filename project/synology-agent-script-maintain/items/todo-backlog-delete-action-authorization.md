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
| todo-backlog-delete-action-authorization-split | `delegate/todo-backlog-delete-action-authorization-split/out/` | 待回收 |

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

## State Tracker

- 本地佇列：已回收 1、待回收 1、BLOCKED 2、取消 0；下一步：等佇列回收 todo-backlog-delete-action-authorization-split
- 回收前不要自行製作

## Session Log

- 2026-10-27 collect ts-cls-sasm-backlog-delete-action-authorization BLOCKED secs=181 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 collect sp-sasm-backlog-delete-action-authorization BLOCKED secs=139 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 /auto-project-run 第 15 輪：sp-sasm-backlog-delete-action-authorization BLOCKED（[C4] 連兩輪 piece 非逐字或超出 6–120 字），加失敗原因與 input/lines.txt 後以 sp2-sasm-backlog-delete-action-authorization 重上佇列
- 2026-10-28 collect sp2-sasm-backlog-delete-action-authorization 已回收 secs=248 model=opencode/big-pickle J=187
- 2026-10-28 /auto-project-run 步驟 4：review sp2-sasm-backlog-delete-action-authorization：1 列接受（Claude），不切

## 2026-10-28 /auto-project-run 合併

下列 item 與本項可一起處理，已併入本項（原 item 封存為 `merged-`）：
- [todo-backlog-local-file-delete-capability](../archive/merged-backlog-local-file-delete-capability.md)：本機刪除能力（新 action 與守門清單）；與一次性授權同一個 delete-guard 缺口
