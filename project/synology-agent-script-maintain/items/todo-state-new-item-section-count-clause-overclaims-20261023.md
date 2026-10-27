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
| ts-cls-sasm-state-new-item-section-count-clause-over | `delegate/ts-cls-sasm-state-new-item-section-count-clause-over/out/classify.tsv` | 待回收 |

## State Tracker

- 本地佇列：已回收 0、待回收 1、BLOCKED 0、取消 0；下一步：等佇列回收
