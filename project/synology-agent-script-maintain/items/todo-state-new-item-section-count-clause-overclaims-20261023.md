---
status: todo
original_date: 2026-10-23
source: /project-run 2026-10-23 todo-state-table-header-count-not-maintained-20261022 gate qa round 3 note
---

# STATE.md「新項目記錄方式」段的計數句比實際保證多

gate qa 第 3 輪 note（不影響結果）：`STATE.md` 的 `## 新項目記錄方式` 在 -FixOrphan 那一條結尾寫「所以搬列、補列後不必手改表頭計數」。這句對「搬列」只有在走 `archive_item.py`（它會改計數）或事後被 `COUNT-MISMATCH` 抓到時才成立；手動搬列仍要靠一致性檢查／-FixOrphan 補正。
處理方向：把句子改成只描述腳本實際保證的部分（補列與 -FixOrphan 會改計數、手動搬列由檢查抓到）。
