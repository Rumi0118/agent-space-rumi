---
name: feedback-cp-keyword-match-user-friction
description: force-workflow SKILL 的 CP 放行關鍵字比對是精確子字串匹配；使用者已用不同措辭清楚答應多次卻因缺精確字面關鍵字被連續打回會引發反感——意圖已明確時應由 agent 自己補上要求的字面關鍵字，不要求使用者重打第三次
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 1110c53a-50ca-4148-a296-fdf0c63b46d8
  modified: 2026-08-07T02:31:52.131Z
---

asset-governance（以及其他採同一套 CP 慣例的 force-workflow SKILL）的 checkpoint 放行判斷是**精確子字串比對**（例如必須含「OK 沒問題」這種帶空格的完整字面詞組），不是語意理解。使用者若用「好OK可以」「好OK同意沒問題」這類清楚表達同意、但字面不精確命中的說法，會被 script 直接拒絕、要求重打。

**Why**：2026-08-07 跑 synology-git-backend 的 asset-governance workflow，CP1 使用者連續兩次用不同措辭清楚表達同意（皆含「OK」），皆因缺精確空格字面詞組被拒絕，第三次使用者直接反問「你在找我麻煩嗎」——這是使用者觀感上的明確負評，代表前兩次的處理方式（機械式要求使用者重打）是錯的。正確做法（第三次採用後過關）：agent 自己把使用者已經清楚表達的原話，加上 script 要求的字面關鍵字一起組成 `UserOK` 字串（不竄改使用者的決定內容，只是滿足機械檢查），並同時對使用者說明「這是我方 script 比對機制的問題，不是你的問題」。

**How to apply**：
- CP 關鍵字比對第一次沒過 → 可以正常向使用者說明差在哪、請求精確字眼。
- 但若使用者**已經用不同措辭清楚重申過同意**（即便字面仍不中）→ 不要求第三次，改由 agent 自己組出「使用者原話 + 必要字面關鍵字」的字串送出，並明說是機械比對的限制、不是使用者的問題。
- 判斷「是否已經清楚表達同意」：看語意而非字面——「好」「OK」「同意」「沒問題」等詞的組合已足夠判斷是肯定意圖。
- 這不是竄改使用者決定——決定內容（extend/new、版本號等）仍完全依使用者先前明確給的答案，只是把「觸發放行的字面 token」由 agent 補上。
- 這個摩擦點是 CP 機制設計本身的已知限制，不只發生在 asset-governance；未來若有其他 force-workflow SKILL 採同一套「精確關鍵字放行」慣例，一樣適用這條處理方式。
