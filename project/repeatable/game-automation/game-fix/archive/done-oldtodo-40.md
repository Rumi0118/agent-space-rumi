# 舊 TODO.md 第 40 行（已完成）

- 來源：舊備份 repo 的 `TODO.md` 第 40–48 行，2026-12-19 依性質分到本專案；原文如下，個資已換成佔位符。

---

- [x] **[遊戲點擊][Claude] 建立 game-automation-ops SKILL**（2026-08-20）
  涵蓋：排程未啟動診斷 SOP、finish semaphore 機制、bat 修復 checklist
  診斷 SOP：D:\GF2.txt 判讀（1 秒完成 = SikuliX 未啟動）；bat 修復：cd /d + 完整路徑（Dropbox Smart Sync 路徑短名問題）
  Finish semaphore：Detail\<Project>_<Project>_<date>_Log.txt，ONLY 在 session 完整跑完時建立，RebootV4 / game-scheduler 公式一致
  與現有 game-sikulix-skl-deploy 分工：後者管打包/部署，本 SKILL 管診斷/修復
  背景：2026-08-04 事故（Nikke/GF2/Bahamut 全未啟動）整理出的 SOP；詳見 project_sikulix_game_automation.md § game-scheduler bat 修復 + finish semaphore 機制
  同時整合 #18（SikuliX 截圖命名 SOP）：SKILL.md + KNOWLEDGE.md 均已收錄
