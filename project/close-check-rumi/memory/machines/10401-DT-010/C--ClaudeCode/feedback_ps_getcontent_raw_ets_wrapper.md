---
name: feedback-ps-getcontent-raw-ets-wrapper
description: "PowerShell Get-Content -Raw 回傳的字串仍帶 ETS 附加屬性，直接餵給 ConvertTo-Json 會序列化成 {\"value\":\"...\"} 而非純字串，需顯式 cast [string](...) 才乾淨"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 1110c53a-50ca-4148-a296-fdf0c63b46d8
  modified: 2026-08-07T02:31:32.678Z
---

`Get-Content <path> -Raw` 回傳值的 `.GetType().FullName` 顯示是 `System.String`，但直接把它塞進 hashtable 再 `ConvertTo-Json`，會被序列化成 `{"key": {"value": "實際內容"}}` 這種帶 `value` 屬性的物件包裝，而不是預期的 `{"key": "實際內容"}` 純字串。原因是 `Get-Content` 這類 provider cmdlet 回傳的字串物件上還掛著 ETS（Extended Type System）附加的 NoteProperty（例如 PSPath 之類的 provider 中繼資訊），`ConvertTo-Json` 偵測到物件有除了基底型別以外的可列舉屬性，就改用物件序列化路徑。

**Why**：2026-08-07 組 asset-governance Step 10 的 draft evidence 時，`@{skill_md = (Get-Content $path -Raw)} | ConvertTo-Json` 產出 `"skill_md": {"value": "---\nname: ..."}`，導致 director script 的 schema 檢查讀到 `.drafts.skill_md` 是物件而非字串、`.Length` 拿到空值，直接被拒絕（`Got length .`）。改成 `[string](Get-Content $path -Raw)` 顯式轉型後，`ConvertTo-Json` 就正確輸出純字串。

**How to apply**：
- 任何要把 `Get-Content -Raw` 的結果放進要 `ConvertTo-Json` 的 hashtable/物件時，一律先 `[string](...)` 顯式轉型，不要相信 `.GetType()` 顯示 `System.String` 就代表序列化行為正常。
- 看到 `ConvertTo-Json` 輸出裡某個預期是純字串的欄位變成 `{"value": ...}` 包裝物件時，直接懷疑是 ETS 附加屬性造成，不用深究其他可能性。
- 與 [[feedback-ps-convertto-json-depth-hang]] 常在同一情境出現（組 asset-governance step evidence 時）——两個問題可能同時踩到，建議都檢查。
