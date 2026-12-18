# 舊 TODO.md 第 596 行（待辦）

- 來源：舊備份 repo 的 `TODO.md` 第 596–602 行，2026-12-19 依性質分到本專案；原文如下，個資已換成佔位符。

---

- [ ] **[maintenance][Human] 手動加 Write(hooks\**) rule 到 user-wide settings.json** <haiku>
  Notes:
  permission-lifecycle 稽核（2026-08-23）Edit/Write cluster 建議加此 rule（7x/5 files）。
  auto-mode self-modification 政策擋下自動寫入。
  手動在 ~/.claude/settings.json permissions.allow 加入：
  Write(<USER-HOME>\.claude\hooks\**)
