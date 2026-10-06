# item 72：`check-state-items-consistency.ps1` 與以反引號列路徑的 STATE.md 格式不相容，`asset-maintenance` 專案恆 exit 1

來源：`/close-check-rumi` 2026-10-06 步驟 5，本 session `/project-run` QA（C8）實測。與 [[close-check-rumi-item-47-item-numbering-race-no-lock]] 註記的 close-check-rumi 專案問題同源（正則只認 `](items|archive/(todo|done)-*.md)` 連結）。

## 現象

對 `agent-workspace/asset-maintain/asset-maintenance` 執行該腳本：exit 1，77 個 ORPHANED（含 39 個既有 archive 項）、0 DANGLING。原因：該專案 STATE.md 全部以反引號列路徑（`` `items/todo-x.md` ``），沒有任何 `](items/…)` 連結，腳本無從匹配。把反引號轉成連結的副本重跑則無 ORPHANED（另有 7 個既有 DANGLING 與本次無關，其中 `items/todo-skill-save-boundary-confusion.md` 實檔不存在）。結果使 `/project-run` 的 QA C8「exit 0」在該專案永遠無法達成。

## 為什麼 agent 不能直接處理

腳本是跨專案共用的 `project-run` 資產，要改成同時接受反引號格式或改 77 列既有索引，都是共用慣例變更，需要使用者裁示並走 asset-set 流程；本 item 當輪也不在授權範圍內。

## 建議下一步

1. 裁示方向：(a) 腳本改成同時抽取反引號與連結兩種路徑；或 (b) 統一各專案 STATE.md 為連結格式。建議 (a)，成本較低且不動既有文件。
2. 實作後對 `asset-maintenance` 重跑，並順手處理既有 DANGLING `todo-skill-save-boundary-confusion.md`（應為已完成項，核對 archive 是否有 `done-` 版本）。
