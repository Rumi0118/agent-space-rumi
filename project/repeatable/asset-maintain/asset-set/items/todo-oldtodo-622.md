# 舊 TODO.md 第 622 行（待辦）

- 來源：舊備份 repo 的 `TODO.md` 第 622–628 行，2026-12-19 依性質分到本專案；原文如下，個資已換成佔位符。

---

- [ ] **[maintenance][Claude] 4 個 skill frontmatter 損壞，停放在 _inbox 待修** <sonnet>
  Notes:
  game-automation-ops、game-sikulix-gf2、game-sikulix-nikke：frontmatter 只有 version，缺 name 與 description。
  game-scheduler：SKILL.md 本身就是 PowerShell 原始碼（deploy.ps1 會把它產生成 ps1），結構特殊。
  現況：已移到 skills 的 _inbox，registry 卡片已移除，Skill 工具叫不到（兩層深不被掃描）。game-sikulix-index 的工具表已標示為 Parked、改用路徑讀取。
  修好後要重新 promote 回正式區並加回 registry 卡片。
