---
kind: project
---

# memory-consolidate

## 目標

- 四台電腦各自的 MEMORY 內容都已歸位到會同步的資產（SKILL、專案、wiki），各機行為不再因 MEMORY 不同步而有落差
- MEMORY 只留真正的個人偏好與機器專屬事實，每一條都有明確理由留下
- 每一條 MEMORY 的歸類決定都有一個 item 可追蹤，從提出到歸位／保留／刪除都查得到

## 範圍

- 以 `/memory-consolidate` 收集各機快照（`machines/<電腦名>/`），並把每一條 MEMORY 開成一個 item 逐件分類
- 把歸位內容寫進目標 SKILL／專案；改動目標資產本體的細節歸該資產自己的專案
- `/memory-consolidate` 指令本身（`commands/memory-consolidate.md`）的維護
- `backup/`：使用者指定要備份進 repo 的個人 MEMORY 條目全文快照（原 `personal-memory` 專案，已併入）。每則存成 `backup/<slug>.md`，開頭記錄來源出處與存檔日期，本體逐字保留原文；僅供跨機／跨 session 查閱，不是 MEMORY 的權威本體，來源更新後不會自動同步，需使用者再次要求存檔才更新。
