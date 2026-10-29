---
name: feedback-gui-verify-end-to-end-not-screenshot
description: GUI 驗收要一次跑完所有按鈕/流程，程式化按主按鈕、驗證後續狀態、每個功能都測；不要「開起來截個空畫面」就交件，也不要每一步都問使用者「要不要繼續」。
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 08260e2d-40c1-4bcf-bf3a-f3e4fc85157c
  modified: 2026-08-17T18:43:07.420Z
---

GUI 驗收不能只是「把視窗開起來截張圖交件」。頂級 agent 該有的自覺是——**該檢查的功能全部檢查完，一次做到位**。

**Why:** 使用者原話（2026-08-17）：「你驗收這麼草率的嗎」「不要我說一個動作才做一個動作 / 該檢查的功能都要檢查阿」「身為一個頂級 agent 該有的驕傲跟自覺呢」。事件：skills-manager GUI 建好後我只 `Start-Process` 開視窗、截空白截圖、寫「Ready」，然後問使用者「要不要跑 init + refresh 抓真實資料」。這在使用者眼中就是把驗收工作丟回給他。

**How to apply:**
- 建完 GUI 就自己跑完整驗收流程：init/config 前置 → 程式化按每一顆主按鈕 → 等 async 完成 → 檢查後續狀態（Grid 有沒有資料、Dialog 有沒有跳、Status bar 有沒有更新）→ 截圖每個關鍵狀態 → 交件時附上所有截圖 + 清單「XX 按鈕：跑了、結果 = ...」。
- 用 UIAutomation（`System.Windows.Automation`, UIAutomationClient + UIAutomationTypes assemblies）找 button by `AutomationId` 或 `Name`，取 `InvokePattern` 然後 `.Invoke()`。等 async 完成用 poll status-bar 文字變化 or `Start-Sleep` 保守值。
- 不要一步一問「接下來要跑 X 嗎」。驗收自己該做完的清單一次做完，全部通過或全部失敗都直接報告。使用者要打斷會打斷。
- 對於危險操作（真的動遠端 / 真的刪本地 / 真的 sync 蓋檔案）才需要事先確認；純讀取類、開對話框後立刻取消類的驗收動作不需要問。
