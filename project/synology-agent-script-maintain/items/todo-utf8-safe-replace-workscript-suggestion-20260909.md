---
source: STATE.md
source_heading: "待辦 / 工具化建議（2026-09-09，從上一段踩雷記錄衍生）"
original_date: 2026-09-09
status: todo
---

## 待辦 / 工具化建議（2026-09-09，從上一段踩雷記錄衍生）

- **建議：把「PowerShell 對含中文的 UTF-8 內容做字串處理會產生亂碼，改用 python io.open + 寫檔案再用 Read 工具核對」這個本 session 多次手動繞過的操作模式，固化成一個小型共用 work-script**（例如 `synology-git-tools` 底下一個 `utf8-safe-replace` 類型的共用腳本），減少每次臨時寫 python 腳本的重複勞動。
  **狀態**：尚未執行，屬於「要不要新增共用資產」的判斷，不自動執行，留待使用者決定是否要做。若日後決定要做，可依 [[feedback-ps-replace-backreference-utf8-mojibake]]（本機制 MEMORY）與本檔上方 2026-09-09 那條踩雷記錄作為需求依據。

