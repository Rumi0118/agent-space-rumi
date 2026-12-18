# 舊 TODO.md 第 49 行（已完成）

- 來源：舊備份 repo 的 `TODO.md` 第 49–56 行，2026-12-19 依性質分到本專案；原文如下，個資已換成佔位符。

---

- [x] **[遊戲點擊][Claude] RebootV4 排程責任拆分（主計畫）**
  計畫文件：workflow-backup/plans/glittery-hopping-forest.md
  子任務：Step0(game-sikulix-index更新) + #1(Ankulua.sikuli) + #2(Bahamut.sikuli) + #3(game-scheduler.ps1) + #4(Task Scheduler) + #5(RebootV4縮減)
  執行順序：#1 ∥ #2 → #3 → #4 → 觀察期 → #5
  原文：
  RebootV4 的「排程/觸發」和「點擊/執行」兩種責任分開。
  排程改 PS Task Scheduler，點擊還是 SikuliX，Ankulua/Bahamut 各自拆出成獨立 sikuli 專案。
