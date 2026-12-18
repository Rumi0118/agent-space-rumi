# 舊 TODO.md 第 583 行（已完成）

- 來源：舊備份 repo 的 `TODO.md` 第 583–588 行，2026-12-19 依性質分到本專案；原文如下，個資已換成佔位符。

---

- [x] **[maintenance][Claude] llm-wiki ingest SOP 加強制 lint 語氣**（已完成 2026-10-15：已在 llm-wiki/.claude/CLAUDE.md 的 Ingest 段 Step 3 與 Step 4 之間加入強制 Lint 說明，commit 4ce54e6；文字已加入，尚未在實際 ingest 觀察是否被遵守；審計與證據見 plans/llm-wiki-ingest-lint-mandatory；下列 Notes 為 2026-08 撰寫時的原始描述） <haiku>
  Notes:
  2026-08-22 ingest 後 wiki-save-skill.md 成為孤兒頁（建立頁面但漏加 index），原因是 ingest SOP 有 lint 步驟但語氣非強制。
  修法：在 `<LEGACY-BACKUP-REPO>\llm-wiki\.claude\CLAUDE.md` Ingest SOP 第 3 步後加 note：
  「每次 ingest 完成後必須立即執行 Lint（Step 3.f 之後），確認無孤兒頁再回報。」
