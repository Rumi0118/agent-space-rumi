# 舊 TODO.md 第 267 行（待辦）

- 來源：舊備份 repo 的 `TODO.md` 第 267–273 行，2026-12-19 依性質分到本專案；原文如下，個資已換成佔位符。

---

- [ ] **[遊戲點擊][Claude] game-scheduler 運行中是舊碼，需重跑 deploy.ps1** <sonnet>
  Notes:
  2026-08-27 查證：運行中的 PID 5148 啟動於 08-26 01:22:05，但 SKILL.md 與 game-scheduler.ps1 的 mtime 是 01:43。PowerShell 只在啟動時讀一次腳本，所以該 process 跑的是編輯前的版本。
  成因：另一個 session 直接改了兩個檔（commit ad1adb9）但沒跑 deploy.ps1。符合 feedback-game-scheduler-deploy-missing 描述的失效模式。
  處理：跑 game-scheduler 資料夾下的 deploy.ps1，它會 parse 驗證、停掉舊 process、啟動新的、再驗 log。
  風險：重啟會打斷正在跑的遊戲腳本，需挑無排程執行的時段。
