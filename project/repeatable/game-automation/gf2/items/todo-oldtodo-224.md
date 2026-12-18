# 舊 TODO.md 第 224 行（待辦）

- 來源：舊備份 repo 的 `TODO.md` 第 224–229 行，2026-12-19 依性質分到本專案；原文如下，個資已換成佔位符。

---

- [ ] **[遊戲點擊][Claude] GF2: LivingRoom() 移除多餘 BackTitle** <sonnet>
  Notes:
  LivingRoom()（line 190）在 EnterRewardPage() 呼叫之間插了額外 BackTitle()（lines 196/229/238）。
  EnterPage() 已有狀態確認（while not exists: BackTitle + navigate），這些額外 BackTitle 可能多餘。
  需逐一確認每個 BackTitle 是否真正需要，先看 line 229（收派遣次數前）和 line 238（收休息室好感度前）是否仍在 reward page。
