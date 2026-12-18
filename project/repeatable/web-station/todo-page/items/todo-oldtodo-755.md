# 舊 TODO.md 第 755 行（待辦）

- 來源：舊備份 repo 的 `TODO.md` 第 755–759 行，2026-12-19 依性質分到本專案；原文如下，個資已換成佔位符。

---

- [ ] **[家用][Claude] iPad 2 相容型極簡 Todo List 系統（FastAPI+SQLite+Docker，Synology NAS 部署）**：使用者提供完整規格書，目標打造私有部署、類似 Google Tasks 操作體驗的 Web Todo List，主終端是 iPad 2（iOS 9.3.5 Safari），前端須嚴格限定 ES5（禁用 fetch/let/const/箭頭函式/CSS Grid）。
  完整規格書：workflow-backup/plans/ipad2-todo-app-spec.md
  四階段：(1) FastAPI+SQLite REST API，PATCH 標記完成時若為重複任務要自動算下次 due_date 並建立新任務 (2) iPad 2/iOS 9 相容前端（原生 ES5 JS + XMLHttpRequest，Google Tasks 風格 UI）(3) Dockerfile + docker-compose 部署到 Synology NAS (4) README 附外部 AI Agent 直接呼叫 API / 讀寫 SQLite 的說明
  尚未開始，待後續排程實作
