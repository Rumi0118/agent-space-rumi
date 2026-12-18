# 舊 TODO.md 第 712 行（待辦）

- 來源：舊備份 repo 的 `TODO.md` 第 712–722 行，2026-12-19 依性質分到本專案；原文如下，個資已換成佔位符。

---

- [ ] **[maintenance][Claude] todo-management SKILL 解析鏈斷裂** <sonnet>
  Notes:
  2026-08-30 發現：SKILL 規定 sync target 與 asset script 路徑一律從 MEMORY 解析、明令不可硬編，但這條鏈上每一環都不存在。
  - memory 目錄 <USER-HOME>\.claude\projects\C--ClaudeCode\memory\ 是空的（2026-08-28 由另一 session 連同 MEMORY.md 一起刪除）
  - reference_todo_sync_target.md 與 reference_asset_storage_path_asset_script 兩份 MEMORY 都不存在
  - SKILL 的 KNOWLEDGE INDEX 指名的現役工具 script-steward 全機搜尋不到
  - skills\todo-management\script\todo-manager.ps1 存在（v4.0.0，2026-08-03 重寫），但 SKILL 自己的 KNOWLEDGE 已標為 retired
  後果：SKILL 的 remote-git 路徑目前不可執行。2026-08-30 這次改 TODO.md 是經使用者當場裁示，改走 local-folder 直寫 <LEGACY-BACKUP-REPO>\TODO.md ＋ workflow-backup-git.ps1 commit。
  待決（三選一，需使用者決定）：補回 MEMORY 兩份 reference；或建 script-steward 讓 SKILL 回到可執行；或直接改寫 SKILL 成「TODO.md 就在 workflow-backup repo 內，走 workflow-backup-git.ps1」，移除 MEMORY 解析與 SSH backend 那整套。
  相關：llm-wiki\inbox\session-20260830-1040-git-asset-audit.md 記錄了同日的固化 script 稽核。
