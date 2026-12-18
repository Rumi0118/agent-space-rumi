# 舊 TODO.md 第 97 行（待辦）

- 來源：舊備份 repo 的 `TODO.md` 第 97–102 行，2026-12-19 依性質分到本專案；原文如下，個資已換成佔位符。

---

- [ ] **[遊戲點擊][Claude] PokeCard selfpvp Phase5：打包部署 + selfpvp 完整流程驗證**
  前提：Phase 4 完成
  打包 .skl + git commit（game-sikulix-skl-deploy SOP，git add 只加 PokeCard.py + 新圖）
  啟動腳本，監控 log（game-sikulix-run-validate SKILL 情境 B）
  驗收：log 出現 selfpvp s1->s2->s3->s4->Self_pvp_password->battle self start->daily_reward
