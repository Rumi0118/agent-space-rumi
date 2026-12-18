# 舊 TODO.md 第 196 行（已完成）

- 來源：舊備份 repo 的 `TODO.md` 第 196–200 行，2026-12-19 依性質分到本專案；原文如下，個資已換成佔位符。

---

- [x] **[遊戲點擊][Claude] SikuliX截圖預設數字檔名難以辨識，想解決命名問題（家用機）**（2026-08-20）
  命名規則定案：`<game>-<element>.png`（全小寫，連字號，不含 flow 名稱）；不一次性批量改名，維護時摸到哪個 .sikuli 就順手改。
  SOP 已整合進 game-automation-ops SKILL.md / KNOWLEDGE.md（`screenshot-naming-convention` slug）；同步更新 game-sikulix-index index SKILL（v1.3.3）。
  原文：SikuliX IDE 截圖抓圖片時，預設會用一串數字(時間戳，例如`1756267837785-1.png`)當檔名，沒有實際打開圖片看內容，完全不知道這張圖是畫面上的什麼元素。累積下來的大量圖片資源(`.sikuli`資料夾裡)都是這種無意義命名，難以維護、難以判斷是否還在使用、也難以在做「清查封存用不到的圖片資源」那項TODO時人工比對。
