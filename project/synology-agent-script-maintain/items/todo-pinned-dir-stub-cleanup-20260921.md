---
status: todo
---

# 2026-09-21 新增待辦：本 session 的 pinned working directory 造成整批本機暫存目錄無法完整刪除

- 本 session 結束前清理本機暫存檔時發現：`C:\ClaudeCode\tmp_project_run\` 及其子目錄
  `branch3-artifacts\items-staging\` 是本 session 的「Additional working directories」
  （pinned），即使目錄內容已全數搬移到 `C:\ClaudeCode\tmp\.trash\20260921\`（逐檔 `mv`，
  非整目錄 `mv`，因整目錄層級的 `mv`/`rmdir` 一律回報 `Device or resource busy`／
  `Permission denied`），這兩層目錄本身（已清空、僅剩空殼）仍無法移除。
- 這不是 `permission-lifecycle` hook 攔截（沒有 BLOCKED 訊息），是作業系統層級的目錄佔用鎖，
  推測隨 session 結束、pinned working directory 釋放後才會解除。
- 建議（機械式後續動作，不需要 LLM 判斷）：下個 session 檢查
  `C:\ClaudeCode\tmp_project_run\`（含 `branch3-artifacts\items-staging\`）是否仍為空殼目錄，
  若是且確認無新內容寫入，直接 `rmdir` 清掉即可，不需要重新走一次搬移流程。
- 實際內容已全數搬到 `C:\ClaudeCode\tmp\.trash\20260921\`（`items-staging\` 118 檔、
  `tmp_project_run-rest\` 其餘所有頂層項目、`wiki-inbox-scratch\`），供之後確認無需保留時
  一併清掉。
