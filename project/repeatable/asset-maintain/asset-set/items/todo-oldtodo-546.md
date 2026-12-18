# 舊 TODO.md 第 546 行（待辦）

- 來源：舊備份 repo 的 `TODO.md` 第 546–549 行，2026-12-19 依性質分到本專案；原文如下，個資已換成佔位符。

---

- [ ] **[maintenance][Claude] PowerShell危險操作未列入hook硬擋**
  原文：
  permission-lifecycle hook（hook-pretooluse-block.ps1）的硬擋危險樣式檢查（rm -rf/del force/git reset --hard 等）目前只掛在 `if ($toolName -eq 'Bash')` 這個分支上。PowerShell 工具呼叫 Remove-Item -Recurse -Force 等遞迴刪除指令不會被同樣攔下，只會走一般權限提示（PowerShell 分支目前只做 log，沒做 deny）。要評估是否把同一組危險樣式檢查也套用到 PowerShell 工具路徑。
