---
status: todo
original_date: 2026-10-21
source: /auto-project-run 2026-10-21（封存 todo-backend-merge-ff-action-20261015 時 helper 報錯）
---

# auto-project-run 的 archive_item.py 不認得本專案的已完成表表頭，每次結案都得手動封存

## 觀察到的現象

- 2026-10-21 `/auto-project-run` 封存 `todo-backend-merge-ff-action-20261015` 時，`python3 skill/auto-project-run/script/archive_item.py <project-root> backend-merge-ff-action-20261015 <basis>` 丟出 `ValueError: header not found`，沒有寫入任何檔案；改為手動 `git mv` 到 `archive/done-…`、手動搬 STATE.md 列（`13ee948`）。
- 原因：helper 只認已完成表表頭 `| 項目 | 完成日期 | 說明 |`；本專案 STATE.md 已完成表是 `| 日期 | 摘要 | 檔案 |`（125 列）。
- 本專案每次結案都會遇到同一錯誤，helper 想消除的「手改 STATE.md 出錯」風險在這裡仍在。

## 機制缺口

helper 綁死單一表頭格式，各專案 STATE.md 的已完成表格式沒有統一規範，也沒有在 helper 使用前檢查相容性。

## 讓問題不再出現的方向（待 Plan 決定）

- helper 支援兩種表頭（依表頭決定欄位順序），並補測試；或
- 訂定 STATE.md 已完成表的標準表頭，提供一次性轉換，各專案改用標準格式。
- helper 屬 /project-run-local 產出（README 規定不得手改函式，要改 task 重新產生），修改需走該流程。
- 與 [[todo-item-created-without-state-row-20261021]] 的「建 item＋加 STATE 列 helper」方向相關，可一起設計。
- 使用者 2026-10-21 裁示：記成待辦，之後處理。
