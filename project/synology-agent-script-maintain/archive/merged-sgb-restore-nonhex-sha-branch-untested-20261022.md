---
status: todo
original_date: 2026-10-22
source: project-run todo-sgb-publish-recipe-leaves-local-clone-dirty-20261022 的 /gate-qa 第 1 輪 note
---

# Restore-PublishedLocalCopies 在 sync-upload-ahead 遇到非 40 位 hex sha 時略過還原的分支沒有測試

## 觀察到的現象

- synology-git-backend.ps1 約第 2083 行：發布 sha 不是 40 位 hex 時略過還原並印 NOTE。行為安全，但 tests/self/publish-restore-local-copy.ps1 沒有涵蓋這個分支。

## 讓問題不再出現的方向（待 Plan 決定）

- 在 T 補一個案例，證明非 hex sha 時不呼叫還原、印出 NOTE。

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-restore-nonhex-sha-branch-untested-20261022.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-sgb-restore-nonhex-sha-branch-untested | `delegate/ts-cls-sasm-sgb-restore-nonhex-sha-branch-untested/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-sgb-restore-nonhex-sha-branch-untested executor=mac-mini reason=same failure: [C2] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |

## State Tracker

- 本地佇列：已回收 0、待回收 0、BLOCKED 1、取消 0；下一步：處理 BLOCKED

## Session Log

- 2026-10-28 collect ts-cls-sasm-sgb-restore-nonhex-sha-branch-untested BLOCKED secs=242 model=ollama/qwen3.5-9b-16k J=0

## 2026-10-28 /auto-project-run：併入

本項內容已併入 [todo-sgb-untested-probes-20261028](../items/todo-sgb-untested-probes-20261028.md)：還原分支遇非 hex sha（'published commit sha unknown'，synology-git-backend.ps1:2194-2197）未測。
