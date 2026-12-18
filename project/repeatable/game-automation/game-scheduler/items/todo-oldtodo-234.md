# 舊 TODO.md 第 234 行（待辦）

- 來源：舊備份 repo 的 `TODO.md` 第 234–241 行，2026-12-19 依性質分到本專案；原文如下，個資已換成佔位符。

---

- [ ] **[遊戲點擊][Claude] 確認 Q3 自動壓縮觸發（2026-10-01）** <sonnet>
  Notes:
  2026-10-01 game-scheduler 季初應觸發 compress-game-logs.ps1。確認項目：
  1. game-scheduler log 含 "Quarterly compress: triggering"
  2. log 含 "CompressGameLogs job started"
  3. NAS `<NAS-SMB>\OldData\00 Old Game Log\2026\2607-09.exe` 已生成
  4. NAS Record\、Record\Detail\ Q3（月份 07-09）原始 log 已刪除
