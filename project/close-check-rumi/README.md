---
kind: project
---

# close-check-rumi

## 目標

- 個人化收尾指令 `/close-check-rumi`（`/close-session-check` + 4 個 host repo 乾淨度檢查 + `/framework-verify` + `/space-verify` + 回報）本身的維護狀態、待改進項有固定歸屬可追蹤，不再散落在 `.tmp-wiki`/單次 session 回顧裡
- 指令執行過程中發現的既有環境問題（非指令本身造成）能被記錄、索引，直到使用者裁決或處理完成

## 範圍

- `commands/close-check-rumi.md` 本身的規則調整、待驗證項目
- 執行 `/close-check-rumi` 過程中固化的待辦（例如與 `close-session-check`、`framework-verify`、`space-verify` 互動時發現的環境現況、流程摩擦點）之索引與追蹤
- 不包含 `close-session-check`／`framework-verify`／`space-verify` 這些共用資產本體的維護——那些各自有自己的歸屬專案
