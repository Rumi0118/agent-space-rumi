# 舊 TODO.md 第 221 行（已完成）

- 來源：舊備份 repo 的 `TODO.md` 第 221–223 行，2026-12-19 依性質分到本專案；原文如下，個資已換成佔位符。

---

- [x] **[遊戲點擊][Claude] Nikke: MoneyBuyStep 連續 3 次 BackTitle 優化**（2026-08-24 commit `df35731`，2026-09-27 查 GF2 log 時順便核對補勾）
  commit `df35731`：`MoneyBuyStep()` 開頭加 `exists(Pattern("1722240339630.png").similar(0.90), 0)`，已在商店頁則跳過 `BackTitle()`+進商店+點 tab，連續三次呼叫只有第一次需要完整導航。
