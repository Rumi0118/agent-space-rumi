---
name: feedback-dont-editorialize-simple-save-requests
description: 使用者說「存一個檔案+加一個 ref」時，不要自行加狀態欄位/備註/交叉比對分析
metadata:
  node_type: memory
  type: feedback
  originSessionId: f0412556-03fe-49b4-ad3e-be2f226a8753
  modified: 2026-10-02T02:00:05.188Z
---

使用者明確要求「存成一個檔案，STATE 加一個參照」這種最小動作時，只照字面做：逐字存檔 + 一行連結，不要額外加「狀態：待辦（...待使用者裁決...）」欄位、不要加「備註」區塊去分析這份內容跟既有其他檔案的關係/是否取代/是否需要回頭核對別的東西。

**Why**：使用者兩次在 [[feedback_close_one_shot_ambiguity_ask_before_acting]] 類似情境之前就已經要求「別把流程搞大」，這次具體點出「你把事情搞複雜了，我只有要一個檔案跟一個 ref，怎麼把事情搞這麼大」——即使底層治理流程判斷（要不要走 asset-set/execute-item）是對的，單一檔案內容裡自行加的分析性備註/未決欄位本身就是多餘的複雜化，使用者沒有要求也不想要這些。

**How to apply**：收到「存檔+加 ref」這類最小化指令時，交付內容本身只含使用者原文（或要求存的內容）+ 必要的 metadata（狀態/日期一行即可，不展開成分析段落）。若真的發現有值得一提的疑慮（例如與既有檔案可能重複/取代），用一句話口頭跟使用者說，不要寫進檔案裡變成「待裁決」的正式記錄。治理流程（要不要走 /asset-set 等）該怎麼做還是照做，但不代表要在內容裡加這些額外包袱。
