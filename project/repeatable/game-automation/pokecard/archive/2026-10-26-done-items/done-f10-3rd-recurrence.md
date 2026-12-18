# F10 第3次重現：account1 friend_click卡住收取失敗

**狀態**：已完成（本節為查證記錄，根因見後續項目）
**記錄日期**：2026-09-08

## 內容

使用者回報「今天account1的獎勵收取還是沒有點到」。查log確認跟前兩天（09-06、09-07）訊號序列完全一致：`WIN TARGET REACHED`後多次friend_click嘗試，最終`friend_click timeout -> STATUS_EXIT`。確認是account1特有、可重現三次的問題，根因仍未查出（log看不到畫面實況）。

使用者要求先跟Nikke/GF2確認「手動觸發+人工監看+截圖」這個做法對不對，不要自己埋頭做——兩邊都指出人工監看是已知雷（會搶Detail資料夾寫入鎖、易切走CRD焦點截到本機桌面）。改為讓腳本自己在`SECONDARY_TIMEOUT`觸發時呼叫`CapturePic`自動截圖（commit`44b2ae7`），改成被動等，不用人力監看。

教訓：涉及共用環境即時操作前，先問相關session應該當成標準動作，這次確認翻出了一個原本沒想到的風險。

## 已搬至（2026-12-05 領域規則掃描）

- runtime/OPERATION-DETAILS.md §4
