---
kind: project
---

# close-check-rumi

## 目標

- 個人化收尾指令 `/close-check-rumi`（`/close-session-check` + 4 個 host repo 乾淨度檢查 + `/framework-verify` + `/space-verify` + 回報）本身的維護狀態、待改進項有固定歸屬可追蹤，不再散落在 `.tmp-wiki`/單次 session 回顧裡
- 指令執行過程中發現的既有環境問題（非指令本身造成）能被記錄、索引，直到使用者裁決或處理完成
- 四台電腦各自的 MEMORY 內容都已歸位到會同步的資產（SKILL、專案、wiki），各機行為不再因 MEMORY 不同步而有落差；MEMORY 只留真正的個人偏好與機器專屬事實，每一條都有明確理由留下
- 每一條 MEMORY 的歸類決定都列在計畫表（`memory/PLAN.md`），從提出到歸位／保留／刪除都查得到（原 `memory-consolidate` 專案已併入，2026-10-29）

## 範圍

- `commands/close-check-rumi.md` 本身的規則調整、待驗證項目
- 執行 `/close-check-rumi` 過程中固化、且歸本專案負責的待辦之索引與追蹤：收尾流程本身的摩擦點，以及三層同步、本機 clone 狀態、他人未發布 WIP、`backup/pre-sync-*` 分支與 bundle 待比對、本機暫存待清理等收尾環境現況
- 不包含收尾中發現、但要修改其他專案所維護資產的待辦——那些依指令步驟 6 寫到負責專案的 `items/`
- `/memory-consolidate` 指令本身（`commands/memory-consolidate.md`）的維護，以及它在 `memory/` 下的產出：各機快照（`memory/machines/<電腦名>/`）、計畫表（`memory/PLAN.md`，每次覆寫）、`memory/backup/`
- `memory/backup/`：使用者指定要備份進 repo 的個人 MEMORY 條目全文快照（原 `personal-memory` 專案）。每則存成 `backup/<slug>.md`，開頭記錄來源出處與存檔日期，本體逐字保留原文；僅供跨機／跨 session 查閱，不是 MEMORY 的權威本體，來源更新後不會自動同步，需使用者再次要求存檔才更新
- 把歸位內容寫進目標 SKILL／專案；改動目標資產本體的細節歸該資產自己的專案
- 不包含 `close-session-check`／`framework-verify`／`space-verify` 這些共用資產本體的維護——那些各自有自己的歸屬專案
