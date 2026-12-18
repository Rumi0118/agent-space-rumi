# 舊 TODO.md 第 212 行（待辦）

- 來源：舊備份 repo 的 `TODO.md` 第 212–217 行，2026-12-19 依性質分到本專案；原文如下，個資已換成佔位符。

---

- [ ] **[遊戲點擊][Claude] GF2: MissionPVPEnter() 加頁面狀態確認，減少 BackTitle 次數** <sonnet>
  Notes:
  MissionPVPEnter()（line 519）每次都先 BackTitle()，在 MissionPVP() 內被呼叫 4 次（lines 553/577/600/604）。
  若已在 PVP 任務頁可直接跳過 BackTitle()，仿 OpenBoxEnter() 模式加 exists(page_marker, 0)。
  需確認「已在 PVP 任務列表頁」的唯一識別圖（1753845447163.png 似乎是其中一個候選）。
