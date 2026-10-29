---
name: feedback-ps-convertto-json-depth-hang
description: Windows PowerShell 5.1 的 ConvertTo-Json -Depth N（N 較大，如 10）在巢狀 hashtable + 長字串值組合下會異常掛住，跟內容無關；拿掉 -Depth 或用預設深度就正常
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 1110c53a-50ca-4148-a296-fdf0c63b46d8
  modified: 2026-08-07T02:31:17.416Z
---

在 PowerShell 5.1 用 `ConvertTo-Json -Depth 10`（或其他偏大的 `-Depth` 值）序列化一個「巢狀 hashtable、裡面塞長字串（例如整份 .md 檔內容）」的物件時，會異常掛住、逾時進背景，即使拿掉 `-Depth` 用預設值（或 `-Depth` 2-3）序列化完全相同的內容卻是瞬間完成。已用二分法排除是內容問題（CJK 亂碼字元、超長字串都個別測過沒事），問題就是 `-Depth` 數值本身。

**Why**：2026-08-07 補 `asset-governance` Step 10 的 draft evidence（四份 .md 檔內容包進一個 JSON）時，帶 `-Depth 10` 的版本連續兩次跑進背景（120s timeout）且無法完成；拿掉 `-Depth`（讓 PowerShell 用預設深度，物件實際巢狀深度只有 2 層）之後，同樣的資料瞬間序列化完成。命中 [[feedback-avoid-background-ps1-builder-scripts]] 描述的症狀（逾時進背景、無可靠通知），但根因不是「不該寫 builder script」，而是 `-Depth` 參數本身的效能陷阱。

**How to apply**：
- 用 `ConvertTo-Json` 組 JSON（尤其是 asset-governance 每個 step 的 evidence 檔）時，**先確認實際巢狀深度，只給剛好夠用的 `-Depth`**（通常 2-3），不要圖方便給一個大數字如 10 當保險。
- 若某次 `ConvertTo-Json` 呼叫在合理時間內沒完成、被系統移進背景，第一個該懷疑的對象是 `-Depth` 參數，而不是急著假設是內容編碼問題或該放棄用 builder script 這條路。
- 疑似卡住時可以先用最小重現（單一 key、單一長字串）分別測有無 `-Depth`，快速定位。
