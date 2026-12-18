# friend_click()佇列780秒不清空——今晚新log的精確帳號歸屬量化

**狀態**：已完成
**完成日期**：2026-09-21

## 內容

「Tier 1待辦」（使用者要求排序後最優先處理的項目）：`todo-friendclick-stuck-on-correct-page.md`記錄
的根本問題（佇列780秒內不清空），趁同一支函式的FLOW結構bug剛修完（`pokecard-friendclick-flow-
simplify-and-comment-cleanup`），用今晚21:41-22:00的新log重新量化F2/F5候選解釋的權重。

Contract：`plans/pokecard-friendclick-queue-drain-live-evidence-refresh`（2輪計畫審核通過）。刻意
採最保守範圍——今天同一支函式已經歷三輪自行引入又修復的regression，本次**完全不碰PokeCard.py**，
純粹是log量化分析+todo文件更新。

QA計畫審核第一輪抓到一個關鍵方法論漏洞：`click_all`log行完全不含帳號標記，若用「account1進入時間戳
到account1逾時時間戳」這種粗略時間範圍grep，會把單執行緒round-robin下兩帳號交錯的chunk混在一起算。
第二輪補上「用chunk邊界的帳號標記行當分段錨點」的正確方法後核准。

- **O1**：重新精確計算得account1總計118（3個chunk、24次迭代）、account2總計122（2個chunk、
  16次迭代）——修正了執行前用錯誤方法算出的213/185。額外發現account1自己3個chunk內出現「低N值→
  高N值」的regime shift，是新的、之前沒記錄過的觀察。
- **O2**：唯一finding disposition=defer（性質上是已知現象的新一次量化觀察，非新因果機制，沒有足以
  支持安全修法的A/B級證據）。todo檔案已更新查證清單，加入這次的量化數字＋新的「chunk邊界前後畫面
  內容是否真的改變」這個查證重點。

## 驗證

O1能排除的：F2最強版本（恆定不變）。O1不能排除的：F2弱化版（冪等捲動落在同一固定池子的不同區段）、
F5(i)大但有限、F5(iii)本質無限——三者仍然三足鼎立，根本問題**仍未解決**，需要下次現場查證。完整
量化表格、帳號歸屬方法論、逐chunk的N值序列見Contract Evidence。

## 已搬至（2026-12-05 領域規則掃描）

- runtime/OPERATION-DETAILS.md §4
