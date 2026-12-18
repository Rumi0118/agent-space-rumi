# 舊 TODO.md 第 694 行（待辦）

- 來源：舊備份 repo 的 `TODO.md` 第 694–698 行，2026-12-19 依性質分到本專案；原文如下，個資已換成佔位符。

---

- [ ] **[maintenance][Claude] SKILL 內殘留 memory 前置步驟，載入後無法照做** <sonnet>
  Notes:
  2026-08-27 memory 退場當下實測：todo-management SKILL 的「Sync Target Setup」要求先讀 MEMORY reference_todo_sync_target.md 才能操作，該檔已隨 memory 刪除，SKILL 的前置步驟直接斷掉（本次靠 session context 裡殘留的 MEMORY.md 索引才知道是 local-folder 指向 workflow-backup/TODO.md）。
  要做的事：盤點所有 SKILL 裡「先讀 MEMORY xxx」型的前置步驟，改成直接寫入 SKILL 或指向 knowledge asset。todo-management 是已確認的一個，其他未盤點。
