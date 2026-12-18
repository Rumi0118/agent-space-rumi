# 舊 TODO.md 第 90 行（待辦）

- 來源：舊備份 repo 的 `TODO.md` 第 90–96 行，2026-12-19 依性質分到本專案；原文如下，個資已換成佔位符。

---

- [ ] **[遊戲點擊][Claude] PokeCard selfpvp Phase4：代碼修正（s2 handler + 日期 dialog 防呆）**
  前提：Phase 3 完成
  更新 handle_selfpvp_s2：舊圖 1780299266720.png → 新 s2 圖，timeout 45s → 120s
  清理 handle_selfpvp_s1：移除診斷用 wait(1.5) + CapturePic "_s1click_diag"
  BackTitle() 加「日期已變更」dialog 防呆（若 Phase3-B 圖備好）
  更新 CHANGELOG.md
