# 舊 TODO.md 第 675 行（待辦）

- 來源：舊備份 repo 的 `TODO.md` 第 675–681 行，2026-12-19 依性質分到本專案；原文如下，個資已換成佔位符。

---

- [ ] **[maintenance][Claude] repo 自身的 git index.lock 逾時殘留無自動復原** <sonnet>
  Notes:
  2026-08-27 本輪兩次因指令逾時被砍，留下 workflow-backup 的 .git 目錄下 index.lock，導致後續 add 與 commit 全部失敗，每次都要手動確認沒有 git 行程在跑、再清掉。
  TODO 既有那項「workflow-backup-git.ps1 NAS index.lock 卡死無自動復原」處理的是 NAS worktree 那一份，**不含 repo 自己這一份**，兩者是不同路徑。
  建議比照既有 push-owner 鎖的 TTL 過期判斷邏輯：偵測到 lock 存在且 mtime 超過安全門檻（例如 5 到 10 分鐘）就自動清除後重試一次，仍失敗才報錯。
  安全前提：清除前必須先確認沒有 git 行程存在，且查詢時要排除自身 PID（見 feedback-ciminstance-self-match-filter）。
