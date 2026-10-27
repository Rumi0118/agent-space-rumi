---
source: done-sgb-upload-guard-upstream-baseline-20261022 /gate-qa note（2026-10-22）
original_date: 2026-10-22
status: todo
---

## git-sync-upload-ahead 在本機 clone 的 origin 落後上游時，BaseCommit 是落後的 tip

本項發布時發現：本機 clone 的 `origin` 指向 NAS 主樹（可能落後真上游），包裝層 v1.3.8 傳的 `-BaseCommit` 就是那個落後的 tip。守門仍 fail-closed（上游在該 tip 之後改過且內容不同的檔會被拒），但會多拒、也無法在發布後用 `fetch-upstream-ref` 取得新上游 commit 當下一次的基底（本項改以 `execution/publish.ps1 -Since -Base` 增量發布）。評估由 backend 提供「取得真上游 tip」的動作，供包裝層使用。

Linked mechanism item: [done-sgb-upload-guard-upstream-baseline-20261022](../archive/done-sgb-upload-guard-upstream-baseline-20261022/item.md).

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-sgb-wrapper-base-from-lagging-origin-20261022.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-sgb-wrapper-base-from-lagging-origin | `delegate/ts-cls-sasm-sgb-wrapper-base-from-lagging-origin/out/classify.tsv` | 待回收 |

## State Tracker

- 本地佇列：已回收 0、待回收 1、BLOCKED 0、取消 0；下一步：等佇列回收
