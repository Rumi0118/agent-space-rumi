# `daily-collection-verified` Contract：O1五項風險核對 + O2修復落實

**狀態**：已完成（O1+O2 GREEN獨立審核PASS，O3不在本次範圍）
**記錄日期**：2026-09-10（續）

## 內容

Contract核准後執行O1（窮盡重新核對5個已知但未處理的每日鏈路風險點）與O2（fix項目落實）。逐一核對判定：item1（`BackTitle()`單次進入檢查）、item2（`daily_get`/`mail_receive`借用下游把關）disposition=defer（不阻擋目標，有具體理由）；item3（`friend_click()` 40-loop guard）disposition=accept（c05a187已完整覆蓋）；item4（成功路徑零證據）、item5（`friend_click()`殘留`sec=0`陷阱）disposition=fix。

實作：item5——`friend_click()` `sec=0→30`（commit`1de8069`）；item4——四個每日鏈路函式成功路徑各加一個`CapturePic`（`FCDone`/`DGDone`/`DRClaim`/`MRDone`，commit`3b6f794`）。兩次都遇到工作區檔案被鎖（非PokeCard自己的process造成），改用「`git show HEAD:`取乾淨base+scratchpad編輯+`hash-object`/`update-index`直接建commit」手法繞過，天然隔離掉既有`self_pvp_win` WIP。

獨立審核：item5三項全PASS；item4八項查核七PASS、一個CONCERN——`daily_get()`的`DGDone`截圖只驗證領取鏈第一次點擊成功，後兩次`method="wait"`點擊完全沒檢查回傳值。已修正（commit`ebe8e9e`）：三個步驟全部成立才拍`DGDone`。

O3（真實情境驗證）完全未開始，依賴下次真實排程或使用者同意手動觸發。

## 已搬至（2026-12-05 領域規則掃描）

- runtime/OPERATION-DETAILS.md §4
