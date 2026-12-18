# 舊 TODO.md 第 688 行（待辦）

- 來源：舊備份 repo 的 `TODO.md` 第 688–693 行，2026-12-19 依性質分到本專案；原文如下，個資已換成佔位符。

---

- [ ] **[maintenance][Claude] 行為規範失去自動載入強制力，需決定替代機制** <opus>
  Notes:
  memory 資料夾 2026-08-27 退場後，原本 26 份 feedback/workflow 類行為規範（每次對話自動注入 context）改為只存在於 llm-wiki，而 wiki 是「要主動查」的庫，等於失去強制力。
  使用者當下決定本次不處理、之後另議。候選方向：併進 settings/CLAUDE.md（保持自動載入，代價是 CLAUDE.md 變長）、改寫成自動載入的 skill 或 hook（工作量最大）、或接受降級。
  完整清單見 llm-wiki/inbox/session-20260827-2058-memory-full-archive.md 的 common/ 與 home/ 段落。
