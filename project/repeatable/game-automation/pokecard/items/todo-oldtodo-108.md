# 舊 TODO.md 第 108 行（待辦）

- 來源：舊備份 repo 的 `TODO.md` 第 108–119 行，2026-12-19 依性質分到本專案；原文如下，個資已換成佔位符。

---

- [ ] **[遊戲點擊][Claude] 驗證 PokeCard RunSelfPVP 並行化效果**
  原文：
  RunSelfPVP navigation 並行化（selfpvp_s1~s4）已 commit，尚未實際跑過驗證。
  計畫：workflow-backup/plans/pokecard-selfpvp-optimization.md
  **2026-07-31 更新**：v1（c6e6cc9）測試失敗，原因是 handle_selfpvp_s1~s4 有 retry-click else 分支，
  在畫面過渡中重複點擊造成中斷。v2（dcda82e）已移除 else 分支，改為純被動等待，待下次跑時驗證。
  **2026-08-01 更新**：`game-sikulix-run-validate` SKILL 建立，情境 B（PokeCard 直接執行 SOP）及 RunSelfPVP 驗證標準已固化，下次執行時直接參照該 SKILL 進行。
  驗證重點：
  1. log 裡兩帳號的「selfpvp s1->s2」是否交錯出現（並行有效）
  2. BattleSurrender 後 defeat 畫面是否比 wait(14) 更快觸發
  3. 全程順跑到 friend_click → daily_get → exit
