# 舊 TODO.md 第 667 行（待辦）

- 來源：舊備份 repo 的 `TODO.md` 第 667–674 行，2026-12-19 依性質分到本專案；原文如下，個資已換成佔位符。

---

- [ ] **[maintenance][Claude] llm-wiki lint 固化成腳本** <sonnet>
  Notes:
  2026-08-27 這輪跑了兩次 lint，兩次都是臨時寫的 inline PowerShell，跑完就沒了。下次還要再重寫一遍。
  TODO 既有項目「llm-wiki ingest SOP 加強制 lint 語氣」只處理語氣，但沒有腳本的話，語氣再強每次都還是要重寫，實際上不會被執行。
  要涵蓋 llm-wiki CLAUDE.md 定義的六項檢查：孤兒頁、死索引項、斷交叉引用、無來源引用的 claim 段落、矛盾標記、過期 stub。
  已知要處理的細節：交叉引用掃描要排除 code span，否則 wiki-save-skill 說明語法用的那個雙括號範例會被誤報成斷引用（本輪實際踩到）。
  落點建議 llm-wiki 底下的 scripts 資料夾，走 meta-crystallize-workflow 方法論。
