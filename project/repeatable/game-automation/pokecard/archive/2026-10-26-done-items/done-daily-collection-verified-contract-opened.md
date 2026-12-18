# `pokecard-daily-collection-verified` Contract起草——使用者原始總目標正式立案

**狀態**：已完成（Contract起草，執行見後續項目）
**記錄日期**：2026-09-10（續）

## 內容

Nikke、GF2回覆各自的`sec=0`稽核結果（GF2：18處，13低風險、5中高風險；Nikke：F15）後，使用者用`/project-run 處理每日任務收取失敗的問題 兩個帳號都確認收取成功才算完成`正式觸發，把「真的驗證過」的標準提到Contract層級。

起草Contract（`plans/pokecard-daily-collection-verified/`）：O1 audit 4個已知風險點（含新發現的第4點——現行腳本只有失敗路徑有`CapturePic`，成功路徑完全沒有畫面證據機制，直接擋住「確認收取成功」判準本身）、O2 fix落實、O3真實情境驗證（誠實設計成可以合法維持RED直到真的有一輪真實資料）。commit`c04127b`（Contract-only）。

第一輪QA計畫審核因session rate limit中途失敗，未拿到審核意見。使用者要求「把你現在的狀況都存到專案裡面」。

這是本專案「兩個帳號都確認收取成功」總目標的正式起點，後續多份子Contract都對照這份總目標判定。
