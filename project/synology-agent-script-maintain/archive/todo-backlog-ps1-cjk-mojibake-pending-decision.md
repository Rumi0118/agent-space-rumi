---
source: STATE.md
source_heading: "待辦 (sub-item: lines 449-457)"
original_date: n/a
status: todo
---

- [ ] **PS1 CJK mojibake 這類問題本 session 前段又踩到一次**：根因/修法其實已經有一則 memory
  （`feedback_ps1_utf8_bom_required.md`，記錄含 CJK 的 `.ps1` 檔在 CP950 機器上必須寫 UTF-8
  BOM，否則 PowerShell 5.1 用系統 codepage 解碼會亂碼、進而在 string literal / heredoc 邊界炸
  parse），只是它存在 `C--Users-Synology` 這個 Claude Code 專案命名空間下，不會被目前
  `C--ClaudeCode` 專案的 session 自動載入，導致同一個坑本專案這邊反覆重踩、每次都要重新用
  「外部 .txt 資料檔」這種變通法繞過，沒有直接套用既有的 BOM 修法。**待裁決**：要不要在
  `C--ClaudeCode` 專案這邊也加一條輕量指標 memory（純指向既有那條，不重複內容），或是更根本地
  考慮這套 memory 系統要不要改成跨專案共用而非依 cwd 分隔——本輪只記錄問題，未執行任何修法。
  （2026-09-03 `/close` 掃描發現）
