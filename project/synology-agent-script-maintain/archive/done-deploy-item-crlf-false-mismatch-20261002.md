# 2026-10-02 新增待辦：`deploy-item.ps1 -Op check` 對 `type: command` 的內容比對未正規化換行符號，CRLF/LF 差異被誤判 MISMATCH

**狀態**：待辦（僅記錄，未實作）
**發現場景**：`/close-check-rumi` 本輪執行 `/framework-verify` 步驟 2（部署層檢查）

## 現象

對 `agent-framework` manifest 全部 16 個項目逐一執行 `deploy-item.ps1 -Op check`，`project-run-command`
（`type: command`）回報 `MISMATCH`，但實際 `diff` 來源檔（`agent-framework/commands/project-run.md`，
CRLF 換行）與已部署檔（`~/.claude/commands/project-run.md`，LF 換行）去除 `\r` 後逐字元完全相同——
純粹是換行符號風格差異，不是真正的部署落差。`file` 指令確認兩者分別為 `CRLF line terminators` 與
無此標示（LF）。

## 為什麼是「不需要 LLM 介入的固定動作」

`deploy-item.ps1` 對 `type: command`/`type: hook` 的內容比對邏輯目前顯然是逐位元組比對（或等價的
未正規化雜湊比對），只要本機工作目錄的 `core.autocrlf` 設定與部署目標的換行符號風格不一致，就會
系統性地對每一個實際內容相同的檔案誤報 `MISMATCH`——這是比對方法本身的機械缺陷，不需要 LLM
介入判斷「這次是不是真的不一樣」，修法是比對前先正規化換行符號（例如都轉成 LF 再比對內容或雜湊）。

## 建議下一步

- 修改 `agent-framework/skills/framework-lifecycle/script/deploy-item.ps1` 的 `-Op check` 對
  `type: command`/`type: hook` 的內容比對步驟，加入換行符號正規化（兩邊都先轉 LF 再比對），避免
  純 CRLF/LF 風格差異被誤判成需要重新部署。
- 這屬於資產維護（`framework-lifecycle` script 本身的邏輯調整），依現行治理規範應走 `/asset-set` →
  `execute-division`／`execute-item`，不可直接 Edit `agent-framework` 下的治理資產；本項僅記錄觀察，
  不代為執行修改。
- 與既有 [[todo-deploy-item-batch-check-20260930]]（批次模式缺口）是同一支 script 的不同面向問題，
  若之後排進維護排程可一併處理，不必分兩次改動同一支 script。

## 結案紀錄（2026-10-07，無需修改）

已於 2026-10-04 由 agent-framework commit `05377d9`（deploy-item.ps1: normalize line endings before SHA256 comparison）修復：`Get-NormalizedHash` 比對前將 CRLF/CR 轉 LF。驗證：以 LF 版 `project-run.md` 當部署目標、CRLF 版為來源執行 `deploy-item.ps1 -Op check -ItemId project-run-command`，回 `OK`（不再誤報 MISMATCH）。本項建議步驟已完成，未改任何檔案。
