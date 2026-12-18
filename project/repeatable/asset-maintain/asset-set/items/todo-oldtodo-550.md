# 舊 TODO.md 第 550 行（待辦）

- 來源：舊備份 repo 的 `TODO.md` 第 550–555 行，2026-12-19 依性質分到本專案；原文如下，個資已換成佔位符。

---

- [ ] **[maintenance][Claude] workflow-backup-git.ps1 NAS index.lock 卡死無自動復原**（sonnet）
  背景：`Update-NasWorkTree` 函式（NAS bare repo worktree 同步步驟，約 131-149 行）用 `git checkout -f` 更新 `<NAS-WORK-SHARE>\claude-workflow-backup`，若前次操作中斷留下 git 原生 `.git/index.lock`，目前撞到只會印 WARN 放著不管，不會自動處理。2026-08-12、2026-08-13 兩輪對話都手動撞到同一個 stale lock（mtime 已超過一天），得手動確認無 process 佔用後刪除再重跑才修好。
  參考現有 `.push-owner` 協調鎖已有的 TTL 過期自動判斷（10 分鐘）邏輯，可比照。
  建議設計：checkout 失敗時，檢查 `index.lock` 是否存在且 mtime 超過安全門檻（例如 5-10 分鐘），超過則自動刪除後重試一次 checkout；仍失敗才印 WARN。
  對應檔案：<WORK-SCRIPT>\scripts\workflow-backup-git\workflow-backup-git.ps1（函式 Update-NasWorkTree）
