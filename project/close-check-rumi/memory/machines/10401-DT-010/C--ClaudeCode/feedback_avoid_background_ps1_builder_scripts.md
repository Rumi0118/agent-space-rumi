---
name: feedback-avoid-background-ps1-builder-scripts
description: 不要寫獨立 .ps1 builder script 再用 PowerShell 工具呼叫來組 JSON evidence——容易卡超過 120s 被丟到背景，且背景完成通知不可靠
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 50177dd2-df5e-493b-8046-cb6f1aaae896
  modified: 2026-07-31T17:37:13.134Z
---

在這台機器上,寫一支獨立的 `.ps1` script(例如專門用來讀幾個 .txt 檔、組 hashtable、`ConvertTo-Json` 後寫檔)再透過 PowerShell 工具呼叫執行,曾兩次超過 120 秒逾時、被自動移到背景執行,且背景完成後**沒有收到可靠的通知**(使用者明確回報「他沒有通知你」)。

**Why**：使用者明確要求「以後不要用這個方法」——不確定是 script 啟動開銷、防毒掃描、還是這台機器特有的 PowerShell 冷啟動延遲,但不管原因為何,這個模式已經證實不可靠,不要再用、也不要在背景完成後乾等通知。

**How to apply**：
- 需要組 JSON evidence（例如 asset-governance workflow 的 step evidence）時,內容不複雜的話直接用 Write 工具把 JSON 檔寫出來,把文字內容用我自己組好、直接內嵌，不要透過 PowerShell 讀多個暫存檔再組 JSON。
- 真的需要 PowerShell 處理（例如要精確操作既有 JSON 結構、或呼叫遠端 script）時,盡量用單一行內命令直接在 PowerShell 工具呼叫裡執行,不要另外寫一支 .ps1 檔案再呼叫它。
- 如果一個 PowerShell 呼叫真的逾時進了背景,不要假設會有通知——之後可以用 Read 工具直接讀它的 output 檔案確認結果，但不要用 ScheduleWakeup 或乾等的方式依賴通知本身。
