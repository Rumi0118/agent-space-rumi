---
source: done-sgb-upload-guard-upstream-baseline-20261022 /gate-qa note（2026-10-22）
original_date: 2026-10-22
status: todo
---

## Live 測試在 asset 目錄留下 gitignored 的稽核檔

gate-qa 第一輪 note：Live 測試（`publish-temp-worktree`、`upload-guard`）執行後在 `skill/synology-git-backend/` 留下 `publish-ignorenoise-audit.log`、`publish-tempworktree-audit.log`、`upload-guard-audit.log`（皆 gitignored）。其中前兩個存在時會讓 `upstream-baseline-behavior` 變 RED。評估讓測試把稽核檔導向暫存目錄（`-AuditLogPath`）或測後清除。

Linked mechanism item: [done-sgb-upload-guard-upstream-baseline-20261022](../archive/done-sgb-upload-guard-upstream-baseline-20261022/item.md).

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-live-tests-asset-dir-litter-20261022.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-sgb-live-tests-asset-dir-litter | `delegate/ts-cls-sasm-sgb-live-tests-asset-dir-litter/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-sgb-live-tests-asset-dir-litter executor=mac-mini reason=same failure: [C5] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |

## State Tracker

- 本地佇列：已回收 0、待回收 0、BLOCKED 1、取消 0；下一步：處理 BLOCKED

## 簡化檢查（2026-10-27，/auto-project-run 第 14 輪）

依 [[simply-check]] 由 fresh 唯讀 subagent 回答，答案行原樣：

```
items/todo-sgb-live-tests-asset-dir-litter-20261022.md | simply-1 | no | evidence: item:9; items/todo-reliability-enhancements-cache-log-path-20260911.md:16-20 | deviation: Redirecting test audit logs is the same `$PSScriptRoot` audit-log path fix that the reliability item already proposes, so it can be merged there.
```

照 simply-check「Fixing a no」交由本 item 的 `/project-run` 處理：刪掉沒有出處的限制，或把使用者確實說過的原話補進對應的 `USER-PROMPT.md`，不新增機制補償。

## Session Log

- 2026-10-28 collect ts-cls-sasm-sgb-live-tests-asset-dir-litter BLOCKED secs=167 model=ollama/qwen3.5-9b-16k J=0

## 封存（2026-10-28，/auto-project-run 第 15 輪）

已完成：archive/done-sgb-publish-contract-spec-20261020 /gate-qa PASS（第 3 輪，product tip 01a9539）：b12 audit 隔離，qa-18 實測 asset 目錄前後不變
