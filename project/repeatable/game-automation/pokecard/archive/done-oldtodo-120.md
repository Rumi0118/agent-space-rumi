# 舊 TODO.md 第 120 行（已完成）

- 來源：舊備份 repo 的 `TODO.md` 第 120–126 行，2026-12-19 依性質分到本專案；原文如下，個資已換成佔位符。

---

- [x] **[遊戲點擊][Claude] 修正 game-sikulix-index PokeCard 描述錯誤**（已完成 2026-10-15：SKILL.md 第 52 行已更正並 bump v1.3.5，見 plans/skill-index-pokecard-desc-fix；Notes 中「並行化（selfpvp_s1~s4）」為舊描述，現行 PokeCard.py 已無 handle_selfpvp_s*，未採用）
  原文：
  SKILL.md 裡 PokeCard 那行寫「含 limit 限時功能（LimitEndDate 守衛）」，該功能從未實作。
  正確描述：RunSelfPVP 雙帳號互打收感謝，navigation 已並行化（selfpvp_s1~s4）。
  需依 asset-set 規範更新（asset-governance 已退役；PURPOSE.md 先修正描述，SKILL.md 版本號 bump，不再用 CHANGELOG.md）。
