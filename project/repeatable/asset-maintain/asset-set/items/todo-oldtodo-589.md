# 舊 TODO.md 第 589 行（待辦）

- 來源：舊備份 repo 的 `TODO.md` 第 589–595 行，2026-12-19 依性質分到本專案；原文如下，個資已換成佔位符。

---

- [ ] **[maintenance][Claude] NAS bare repo push 失敗 SOP 固化到 Backup System wiki** <haiku>
  Notes:
  2026-08-23 診斷 NAS bare repo `unpack-objects abnormal exit`，花多輪 tool call 才找到根因（stale `tmp_objdir-incoming-*`）。
  inbox 已有 `session-20260823-0000-wiki-ingest-nas-push-repair.md`，下次 ingest 會更新 `[[Backup System]]`。
  額外動作：在 `[[Backup System]]` wiki 頁新增「## NAS Bare Repo 修復 SOP」段落（可等 ingest 時一併完成，或提前手動加）。
  路徑：`<LEGACY-BACKUP-REPO>\llm-wiki\wiki\backup-system.md`
