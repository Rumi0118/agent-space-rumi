# 把「在 maintain 專案記錄 item」流程寫成腳本

## 現象

2026-11-24 的 session 兩次手動走了同一套流程：在 `agent-workspace-maintain`（NAS 上）寫 `items/todo-<slug>-<yyyymmdd>.md`、在 `STATE.md` 待辦索引加一列、再用 backend `write`／`publish -Paths` 發布。每次都要重新讀 STATE.md 找插入位置、手寫 item 骨架、處理 baseline guard（先 `read` 到同一個本機路徑再 `write`），耗掉不少來回。

## 為什麼 agent 不能直接處理

這是 Intent 2 的固定動作（不需要 LLM 判斷內容，只有骨架與索引列是機械的），應該寫成腳本或 `synology-agent-script` 的 action。新增 action 屬 synology-agent-script 的維護工作，收尾中不動手改腳本。

## 建議下一步

在 `synology-agent-script` 加 `record-item` action：參數 `-Project <維護專案路徑>`、`-Slug`、`-Title`、`-BodyFile`；動作為依命名規則建立 item 檔、在 STATE.md 待辦索引表第一列插入索引列（冪等）、經 backend 的 baseline-guard 流程發布，結果列出 commit。內容三段（現象／為什麼 agent 不能直接處理／建議下一步）由 `-BodyFile` 提供，腳本不產生內容。

```reverify
check: ls C:/Users/rumilu/.claude/skills/synology-agent-script/script/synology-agent-script.ps1
still-true-if: exit0
check: grep -c record-item C:/Users/rumilu/.claude/skills/synology-agent-script/script/synology-agent-script.ps1
still-true-if: exit-nonzero
```

## 本地佇列

執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-script-record-maintain-item-flow-20261124.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| todo-script-record-maintain-item-flow-20261124-split | `delegate/todo-script-record-maintain-item-flow-20261124-split/out/` | 待回收 |

## 執行指示

（2026-11-27，/auto-project-run review-5）

# 第 1 段：腳本維護記錄的 item 流程固定下來

- 目標：腳本維護記錄的 item 流程固定下來。
- 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。
- 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa。
- 已裁決：（無）

## State Tracker

- 本地佇列：已回收 0、待回收 1、BLOCKED 0、取消 0；下一步：等佇列回收 todo-script-record-maintain-item-flow-20261124-split
- 回收前不要自行製作
