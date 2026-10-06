# item 69：permission-lifecycle 的 `update-watermark` 只算 user-wide 規則數，SessionStart hook 卻算 user-wide＋專案層級聯集，導致每個 session 都誤報 audit flag

來源：`/close-check-rumi` 本輪（2026-10-06 第二次呼叫）步驟 6 `/permissions-organize`。

## 現象

- 步驟 6 第一輪：`update-watermark` 寫入 `watermark.json = {"count":40}`，並 `clear-audit-flag`。
- 同日 17:07 新 session 啟動後，SessionStart hook 又重新寫出 `pending-audit.json`：
  `{"currentCount":3049,"watermark":40,"delta":3009,"threshold":30}`。
- 原因對照原始碼：
  - `hooks/hook-session-start.ps1`（`$LOCAL_SETTINGS = 'C:\ClaudeCode\.claude\settings.local.json'`，第 26 行）算 `currentCount` 時取 **user-wide ∪ 專案層級** 規則，所以專案層級 `settings.local.json` 約 3000 條規則全被計入。
  - `script/permission-lifecycle-clean.ps1 -Action update-watermark`（第 142 行起）寫入的 `count` 只是 **user-wide** 的 40 條。
  - 兩邊口徑不同，`delta = currentCount - watermark` 在每次 session 啟動都 ≈ 專案層級規則數（>30），audit flag 永遠重新出現，`/permissions-organize` 的「clear-audit-flag」只能清到下一個 session 開始。
- 本輪已實際處理的相關動作（不屬待辦，僅記錄）：用 `clean-project-rules` 把專案層級 `settings.local.json` 由 3014 條降到 2133 條（移除 user-wide 已涵蓋的 881 條，備份 `C:\ClaudeCode\.claude\settings.local.json.bak-20261006-171539`）；新增 user-wide `Bash(scp -P 23231 -i ~/.ssh/id_ed25519 *)`。

## 為什麼 agent 不能直接處理

這是 hook 腳本與 CLI 腳本兩份治理資產之間的**語意不一致**，修法有兩個方向且各有取捨，屬於資產治理決策，不是稽核動作能解決的：

1. 讓 `update-watermark` 也取聯集（與 hook 同口徑）→ audit flag 不再誤報，但 watermark 會變成約 2100，之後「增長 30 條」的門檻對 user-wide 規則實質上失去敏感度（專案層級本來就會每天長）。
2. 讓 hook 只計 user-wide（依 SKILL §D「清理一律寫 user-wide」，專案層級只作偵測）→ 與 SKILL Limitations 第一條「聯集計數是刻意設計」衝突，需先決定是否推翻該設計。

兩邊 `.ps1` 另有「skills 與 hooks 兩份實體副本需同步更新」的限制（SKILL Limitations），改動需走 asset-governance 流程升版，超出本次 close-check 的能力範圍。

## 建議下一步

1. 先決定採上述哪個方向（建議方向 2 的變體：hook 另外只對 user-wide 規則數觸發 audit flag，專案層級另設較大的獨立門檻，因為專案層級是 session 暫存性質，與 §D 一致）。
2. 在 `agent-framework`／`agent-space-rumi` 中承載 `permission-lifecycle` 的資產內修改 `hook-session-start.ps1`（或 `update-watermark`），兩份實體副本同步更新並升版。
3. 修好前，每次 `/permissions-organize` 在 `clear-audit-flag` 後，新 session 會再次看到 audit flag 提醒；可忽略，不代表真有 30 條新增規則。

相關：[[close-check-rumi-item-68-agent-workspace-nas-tree-concurrent-session-wip-uncommitted]]（同輪另一項）；記憶 `project_permission_bloat_source_project_local_json`（規則暴增真兇是專案層級 settings.local.json）。
