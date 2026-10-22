---
status: todo
original_date: 2026-10-22
source: /auto-project-run 2026-10-22 第 11 輪（盤點時比對待辦索引表表頭計數與實際列數）
---

# STATE.md 表頭「（N 項）」計數靠人手維護，補列／封存的 helper 都不更新，一致性檢查也不比對

## 觀察到的現象

- 2026-10-22 NAS `8685e12`：`## 待辦索引表（89 項）`，但表內連到 `items/` 的列有 90 列。
- 回溯：`3daebab` 表頭 86、實際 86；`4ec203a`（close-check-rumi 新增 `todo-script-jenkins-build-result-summary-20261022` 索引列）加了一列，表頭沒改（86 vs 87）；之後 `8685e12` 照增減改了表頭（+5−1→89），落差 1 一直帶著。
- `## 已完成索引表（132 項）` 目前與實際 132 列一致。
- 第 11 輪新增本項時，已順手把表頭改成實際列數（91 = 原 90 列 + 本項）；落差的證據留在上面的 commit 裡。

## 機制缺口

- `check-state-items-consistency.ps1`（agent-framework `skills/project-run/script/`）只比對連結與表格位置，不比對表頭計數；`-FixOrphan` 補列時也不更新計數。
- auto-project-run 的 `script/archive_item.py` 搬列時同樣不改兩張表的計數。
- 計數只能靠每個寫入者記得手動 ±1，漏一次就一直錯下去；盤點與人工檢視會依表頭判斷規模。

## 讓問題不再出現的方向（待 Plan 決定）

- 一致性檢查加一項：表頭含「（N 項）」的表，N 與表內 item 列數不同時回報（例如 `COUNT-MISMATCH: <表頭> header=N rows=M`，exit 1）；`-FixOrphan` 補列後同步改 N。
- `archive_item.py` 搬列時同步改兩張表的 N（照它的規則，修 task 後重新產生，不手改函式）。
- 或者：拿掉表頭計數，改由腳本輸出；擇一由 Plan 決定。
- 相關：[[todo-archive-item-helper-header-mismatch-20261021]]（helper 不認本專案表頭）、`archive/done-state-pending-rows-outside-pending-table-20261022/`（同一支腳本的上一個機制修正）。
