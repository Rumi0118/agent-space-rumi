---
status: todo
original_date: 2026-10-23
source: /project-run 2026-10-23 todo-state-table-header-count-not-maintained-20261022 gate qa round 3 note
---

# STATE.md「新項目記錄方式」段的計數句比實際保證多

gate qa 第 3 輪 note（不影響結果）：`STATE.md` 的 `## 新項目記錄方式` 在 -FixOrphan 那一條結尾寫「所以搬列、補列後不必手改表頭計數」。這句對「搬列」只有在走 `archive_item.py`（它會改計數）或事後被 `COUNT-MISMATCH` 抓到時才成立；手動搬列仍要靠一致性檢查／-FixOrphan 補正。
處理方向：把句子改成只描述腳本實際保證的部分（補列與 -FixOrphan 會改計數、手動搬列由檢查抓到）。

## 本地佇列

2026-10-27 `/auto-project-run` 第 13 輪步驟 4 上佇列（分類剩餘工作）。執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-state-new-item-section-count-clause-overclaims-20261023.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ts-cls-sasm-state-new-item-section-count-clause-over | `delegate/ts-cls-sasm-state-new-item-section-count-clause-over/out/classify.tsv` | BLOCKED（PRL BLOCKED task=ts-cls-sasm-state-new-item-section-count-clause-over executor=mac-mini reason=same failure: [C5] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |
| sp3-sasm-state-new-item-section-count-clause-over | `delegate/sp3-sasm-state-new-item-section-count-clause-over/out/split.tsv` | BLOCKED（PRL BLOCKED task=sp3-sasm-state-new-item-section-count-clause-over executor=mac-mini reason=same failure: [C4] failed in two rounds in a row with an unchanged task; add the failure reason to task.md (see .prl/mac-mini/round-2/), rewrite or split the task and put it back on the queue） |

## State Tracker

- 本地佇列：已回收 0、待回收 0、BLOCKED 2、取消 0；下一步：處理 BLOCKED ts-cls-sasm-state-new-item-section-count-clause-over,sp3-sasm-state-new-item-section-count-clause-over

## Session Log

- 2026-10-28 collect ts-cls-sasm-state-new-item-section-count-clause-over BLOCKED secs=160 model=ollama/qwen3.5-9b-16k J=0
- 2026-10-28 /auto-project-run 步驟 4：上佇列 sp3-sasm-state-new-item-section-count-clause-over
- 2026-11-27 collect sp3-sasm-state-new-item-section-count-clause-over BLOCKED secs=204 model=ollama/qwen3.5-9b-16k J=
