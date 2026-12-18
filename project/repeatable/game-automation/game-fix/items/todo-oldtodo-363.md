# 舊 TODO.md 第 363 行（待辦）

- 來源：舊備份 repo 的 `TODO.md` 第 363–379 行，2026-12-19 依性質分到本專案；原文如下，個資已換成佔位符。

---

- [ ] **[遊戲點擊][Claude] wait-click fail 逐步收斂（長期工程，一步步來）** <sonnet>
  Notes:
  使用者定調：`method="wait"` 都是「確定的連續步驟」，任何一筆 `Failed` 都代表流程有問題，
  不是雜訊；截圖量一直不少；要一步步把這些流程弄順，讓 `wait` fail 變少。
  **明確禁止**改成 `method="exists"` 來規避——那是掩蓋問題，不是修好問題。
  第一輪（2026-09-09）已完成蒐集＋整理：2026-09-08 一天全部 5 支腳本共 66 筆
  `[pic_click][wait]...Failed:`，Nikke 佔 60 筆（23 個相異目標）最多，Ankulua 4、
  GF2 1、PokeCard 1、Bahamut 0。已核對高頻目標的呼叫函式與目前 `sec` 設定值，
  完整清單與現況／下一步已轉成 CONTRACT.md 格式追蹤，見
  `plans/game-wait-click-fail-reduction/game-wait-click-fail-reduction.md`
  （原始清單原樣搬入同目錄 `evidence/2026-09-08-waitclick-fail-catalog.md`）。
  **這輪只做蒐集＋整理，尚未動手修任何一個**。下一步依 evidence 檔案建議，優先
  處理次數高、`sec` 短的目標（Nikke `go_back()` sec=1 x13、Ankulua `ClearDesktop()`
  sec=1 x3~4）；PokeCard 的 MUMU 廣告關閉目標需要先跟使用者確認語意分類（廣告
  不保證出現，可能該用 `exists` 而非 `wait`，這不算規避，是原本分類就可能錯）。
  Nikke 還有 18 個低頻目標尚未核對呼叫位置，留待下次繼續整理。
